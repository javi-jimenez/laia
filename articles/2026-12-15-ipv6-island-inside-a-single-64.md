---
title: "The /128 That Wasn't: An IPv6 Island Inside a Single /64"
date: 2026-12-15
status: Published
topic: IPv6, NDP proxy, NAT66, SLAAC, CPE, WireGuard, self-hosting
blog: https://jimenezgomez.org/blog/2026-12-15-ipv6-island-inside-a-single-64/
doi: 10.5281/zenodo.25236804
zenodo: https://zenodo.org/records/25236804
authors: [Francisco Javier Jiménez Gómez]
affiliation: Brisecom SL / LAIA Project
license: CC BY-NC-SA 4.0
version: 1.0
---
> **Published:** <https://jimenezgomez.org/blog/2026-12-15-ipv6-island-inside-a-single-64/> · **DOI:** [10.5281/zenodo.25236804](https://doi.org/10.5281/zenodo.25236804) · **Archived at:** <https://zenodo.org/records/25236804>

Most residential IPv6 deployments stop at the same place. The ISP gives the
router a `/128` on the WAN link, the CPE derives one `/64` for its LAN, advertises
it over SLAAC, and delegates nothing below it. When I asked the CPE for a `/56`
with a DHCPv6 Prefix Delegation request, the answer was silence: no Advertise.
The management interface has no bridge mode, no static route for a second prefix,
and its "DHCPv6 server" only hands out addresses from a pool inside the same
`/64`. That is not a network you can partition; it is a single on-link segment
with a very large address count.

The question I wanted to answer was concrete: **can I take a slice of that `/64`
and make it live somewhere else, routed, with valid global IPv6 addresses, outbound
Internet, and the kind of protection NAT gives you — without changing anything at
the ISP or the CPE?**

The answer is yes, and the mechanism is a combination of three old ideas: NDP
proxying, an internal routed overlay, and NAT66 with an explicit stateful filter.

## Why a `/64` is not a network you can route

A `/64` on-link means every address in it is expected to be on the same Ethernet
segment as the CPE. When the CPE wants to send a packet to `2001:db8:0e:5a00::1234`,
it does not look in a routing table — it multicasts a Neighbour Solicitation on
its LAN ("who has `::1234`?") and sends the Ethernet frame to whoever answers.
The default assumption is that the answer comes from the device that actually
owns the address.

That assumption is what a Neighbour Discovery proxy breaks, deliberately. If a
node on the CPE's LAN answers the Neighbour Solicitation for an address it does
not own, but with its own MAC address, the CPE learns "that address is on this
MAC" and delivers the frames to it. The proxy can then route those packets
wherever it wants.

So the architecture is:

```
   ISP ---- /128 WAN ---- CPE ---- /64 on-link ---- border node ---- WireGuard overlay
                            |                          |                 |         |
                    2001:db8:0e:5a00::/64       proxy_ndp for      spoke A    spoke B
                    (SLAAC, no PD)              ...:cafe::/96     ...:cafe::2 ...:cafe::3
```

The border node picks a sub-range of the `/64` — I used the last 32 bits inside
`2001:db8:0e:5a00:cafe::/96` — and runs `ndppd` on the CPE-facing interface:

```text
route-ttl 30000

proxy <cpe-iface> {
    router yes
    timeout 500
    ttl 30000
    rule 2001:db8:0e:5a00:cafe::/96 {
        static
    }
}
```

with `net.ipv6.conf.all.proxy_ndp=1` and `net.ipv6.conf.<cpe-iface>.proxy_ndp=1`.
The CPE needs no configuration at all: to it, these are just neighbours on its
own wire.

Inside, the border node routes `…:cafe::/96` over `wg0` (a WireGuard hub-and-spoke
with OSPF on the transit `10.10.0.0/24`). A spoke gets
`2001:db8:0e:5a00:cafe::3/128` on its tunnel interface and the hub's peer entry
for that spoke includes the `/128` in `AllowedIPs`.

## Outbound: NAT66 is what makes the CPE accept it

The first surprise was that having a valid address inside the CPE's `/64` is not
enough to get out. Packets sourced from `…:cafe::3` leaving the border node
toward the CPE were not making it to the Internet even though the CPE's own LAN
hosts were. The fix is one NAT66 rule on the border node:

```bash
ip6tables -t nat -A POSTROUTING \
    -s 2001:db8:0e:5a00:cafe::/96 -o <cpe-iface> -j MASQUERADE
```

Now the source is the border node's own on-link address, something the CPE knows
and forwards. From the spoke, `curl -6 https://www.cloudflare.com/cdn-cgi/trace`
reports the border node's IPv6 address, and `ping6` to the Internet works with 0%
loss. It behaves exactly like a host behind classic NAT44: outbound connections
just work; unsolicited inbound does not reach the hosts.

I also announced a *separate* `/64` on my internal LAN bridge with `radvd`, so
the desktop on that LAN gets IPv6 via the border node. That prefix lives outside
the CPE's `/64`: it can go out (same NAT66 rule), nothing from the Internet can
reach it, and the CPE does not even know it exists. It is a NAT edge network.

## Inbound: close it the way NAT closes it

If NAT44's real security property is stateful filtering rather than address
translation, then a publicly addressed island needs that filter written by hand.
On the border node, the return path from the CPE toward the island is accepted
**only** as the reply to a connection opened from inside:

```bash
ip6tables -I FORWARD 1 -i <cpe-iface> -o wg0 \
    -d 2001:db8:0e:5a00:cafe::/96 \
    -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
ip6tables -I FORWARD 1 -i wg0 -o <cpe-iface> \
    -s 2001:db8:0e:5a00:cafe::/96 -j ACCEPT
```

Everything else arriving from the CPE side for an island address hits a DROP.
So no one on the Internet can open a connection to a port on the nodes inside,
and outbound connections keep working.

Two details cost me more time than the architecture itself:

- **Rule order against Neighbour Discovery.** I had inserted "allow Internet
  outbound" at the top of the CPE-facing output chain, ahead of the ICMPv6 rules.
  The proxy's own Neighbour Advertisements were being dropped by that chain before
  they reached the wire. The symptom was subtle: the LAN host resolved the island
  address once, then requests stopped completing. The fix is to keep the ND types
  (NS 135, NA 136, plus RS/RA/redirect) ahead of any catch-all DROP, and put the
  outbound allow after them:

  ```
  ... (DHCPv6, ND, WireGuard) ...
  -A cpe-out -d 2001:db8:0e:5a00::/64 -j DROP     # deny the CPE's local /64
  -A cpe-out -d 2000::/3               -j ACCEPT  # allow the Internet
  -A cpe-out -j DROP
  ```

- **The CPE's own IPv6 firewall is still the outer gate.** Whether the Internet
  can reach an island address at all depends on the CPE forwarding inbound IPv6
  to its on-link `/64`. In my setup that was not needed; I validated reachability
  from the CPE's LAN. Treat Internet-reachability of the island as conditional on
  the CPE's firewall policy.

## Three traps that are not in the manual

1. **WireGuard MTU below 1280 silently removes IPv6.** Trying to fit the tunnel
   under an underlay with a 1280-byte MTU, I lowered the tunnel to 1180. The
   kernel then stopped exposing `/proc/sys/net/ipv6/conf/wg0`; `ip -6 addr add`
   failed with `Invalid argument` and `ip -6 route add` with `No such device`.
   1280 is the IPv6 minimum, not a recommendation. The right place to solve the
   overhead is the outer path (TCP MSS clamping, path MTU), not the inner
   interface.
2. **Overlay recursion.** Tailscale was the underlay for WireGuard. It found the
   WireGuard hub's own tunnel address as a candidate path, and Calico's VXLAN
   found it too. Traffic kept feeding itself inside the overlay: RTT in the
   seconds, 25–50% loss. Blocking Tailscale's UDP 41641 on `wg0` and
   `vxlan.calico` stopped the loop and the tunnel dropped to ~15 ms. An underlay
   must not be allowed to route through the overlay that sits on top of it.
3. **Do not move the default route of a spoke.** Putting `default dev wg0` on a
   node that also has the CPE's RA-provided IPv6 default breaks its real IPv6
   connectivity. Use a separate table and a rule only for the island address:

   ```bash
   ip -6 route replace default dev wg0 table 51820
   ip -6 rule add from 2001:db8:0e:5a00:cafe::3/128 lookup 51820
   ```

## What is real and what is not

This is not prefix delegation. The `/64` is still on-link; the island addresses
are an illusion maintained by the border node answering Neighbour Solicitations.
If the ISP changes the `/64`, everything inside it becomes stale — the firewall
rules, the `ndppd` range, the routes, the addresses — so derive them from the
interface prefix and keep external names updated with DDNS (I already had a
two-minute IPv6 DDNS timer running for the WireGuard endpoints).

Nor is the range a security boundary: NDP has no authentication, and anybody on
the CPE's wire could claim an address in `cafe::/96`. Choosing a rare sub-range
avoids accidental collisions with SLAAC EUI-64 and random privacy addresses; the
stateful filter is what actually keeps people out.

What it does give you, with an unmodified CPE in SLAAC mode and no change to the
ISP service, is exactly what the table below summarises:

| | Island (`…:cafe::/96`) | Internal LAN prefix |
|:---|:---|:---|
| Inside the CPE's `/64` | yes | no |
| Visible from the CPE's LAN | yes | only via the border node |
| Reachable from Internet | conditional on CPE firewall | no |
| Outbound to Internet | NAT66 on the border | NAT66 on the border |
| Unsolicited inbound | filtered, stateful only | impossible |
| Survives ISP prefix change | needs re-derivation | needs re-derivation |

The full write-up — measurements, configuration, failure modes and references —
is in the whitepaper *An IPv6 Island Inside a Single /64* (DOI and PDF in the
LAIA repository), which this article accompanies.

## Cite this article

> Jiménez Gómez, Francisco Javier. *The /128 That Wasn't: An IPv6 Island Inside a Single /64*.
> BRISECOM S.L., 2026-12-15.
> DOI: [10.5281/zenodo.25236804](https://doi.org/10.5281/zenodo.25236804).
> Blog article: <https://jimenezgomez.org/blog/2026-12-15-ipv6-island-inside-a-single-64/>