---
title: "An IPv6 Island Inside a Single /64: NDP Proxying and Stateful NAT66 for Routable Internal Networks When the ISP Delegates No Prefix"
authors: ["Francisco Javier Jiménez Gómez"]
affiliation: "Brisecom / LAIA Project"
date: 2026-12-15
version: "1.0"
status: "Draft"
order: 27
topic: "IPv6, NDP proxying, NAT66, CPE, SLAAC, no DHCPv6-PD, overlay networks"
tags: ["IPv6", "NDP proxy", "NAT66", "SLAAC", "CPE", "ISP", "WireGuard", "self-hosting", "network architecture"]
keywords: ["IPv6 /64", "SLAAC", "DHCPv6-PD", "Neighbor Discovery", "NDP proxy", "NAT66", "MASQUERADE", "stateful firewall", "WireGuard", "overlay network", "carrier-grade NAT"]
doi: "10.5281/zenodo.25229085"
license: "CC BY-NC-SA 4.0"
---

# An IPv6 Island Inside a Single /64: NDP Proxying and Stateful NAT66 for Routable Internal Networks When the ISP Delegates No Prefix

<!-- doi:start -->
> **DOI:** [10.5281/zenodo.25229085](https://doi.org/10.5281/zenodo.25229085) · Zenodo · cite this version
<!-- doi:end -->

**Author:** Francisco Javier Jiménez Gómez

**Organization:** BRISECOM SL

## Abstract

Many residential IPv6 deployments stop halfway: the ISP hands the router a single
`/128` on its WAN link (for example over PPPoE), the Customer Premises Equipment
(CPE) is configured to derive one `/64` and advertise it on-link via SLAAC, and
nothing else is delegated. There is no DHCPv6 prefix delegation, no static route
for a second prefix, and the CPE's management UI offers no bridge mode that would
let the customer use the `/64` differently. The customer gets IPv6 addresses and
Internet egress for the devices on the CPE's LAN, and that is all.

This paper describes an architecture that extracts more from that same `/64`
without changing the ISP contract, the CPE firmware, or the CPE configuration: a
sub-range of the on-link `/64` is carved out, advertised by Neighbour Discovery
Proxying (NDP proxy) from a border node, routed over an internal overlay
(WireGuard), and given outbound Internet connectivity through stateful NAT66. The
result is a set of valid global IPv6 addresses that are fully routable inside the
private network, reachable from the CPE's LAN, conditionally reachable from the
Internet where the CPE's own IPv6 firewall allows it, and able to initiate
outbound connections exactly like a host behind classic NAT44.

The paper states what was measured on a real deployment, the three traps that made
the first attempts fail (firewall rule ordering against Neighbour Discovery, a
WireGuard MTU below the IPv6 minimum disabling IPv6 on the tunnel, and an overlay
recursion between Tailscale and Calico/WireGuard), and the boundary conditions
under which the scheme is useful and under which it is not.

> **What this paper is and is not.** This is an **engineering case report**, not a
> standards proposal. NDP proxying (RFC 4389) and NAT66 are existing techniques
> and the text does not claim them. What is claimed — and reproducible — is the
> combination that makes it work behind a CPE that delegates no prefix at all:
> which address range to take, who answers Neighbour Solicitations for it, how
> packets get back out, how inbound is filtered the way NAT filters inbound, and
> which empirical details decide whether the deployment works or silently drops
> traffic.

## 1. The constraint, measured

The starting point is a residential fibre connection whose CPE receives IPv6 on
its WAN interface as a single `/128`. The CPE is allowed by its firmware to
advertise one `/64` on the LAN side; the LAN prefix is derived from the delegated
`/48`. Three observations were made directly on the equipment and from a host on
its LAN (addresses normalised here):

| Observation | Value measured |
|:---|:---|
| WAN IPv6 address | `2001:db8:ffff:ffff::xxxx:xxxx/128`, DHCPv6 on PPPoE |
| LAN prefix advertised | `2001:db8:0e:5a00::/64`, on-link, autonomous |
| Router Advertisement flags | `M=0`, `O=1` (SLAAC; stateless DHCPv6 for other options) |
| RA MTU | 1492 |
| DHCPv6 Solicit with `IA_PD /56` from a LAN host | **no Advertise** — no prefix delegation below the CPE |
| CPE management UI | prefix delegation from WAN selectable (`ethwan`/`ipoe`/`wwan`), assignment stateless (SLAAC) or stateful (DHCPv6, same `/64`), no bridge mode |

So the CPE behaves as a plain IPv6 CE router (RFC 7084): one prefix, SLAAC,
stateless DHCPv6, no PD. Every address in `2001:db8:0e:5a00::/64` is *on-link* to
the CPE, and the CPE resolves each of them by Neighbour Discovery on its LAN
segment. It has no reason to route that prefix anywhere: as far as it knows, all
of it lives on the wire it was told about.

That is the whole problem: **a `/64` is an L2 segment, not a routed network**.
The customer does not need more addresses — 2^64 is plenty — but needs a way to
make some of those addresses live somewhere other than the CPE's LAN cable, and
to have traffic for them delivered there.

## 2. The model: an island inside the on-link prefix

The architecture has four elements.

1. **A reserved sub-range.** Choose a slice of the CPE's `/64` that ordinary
   SLAAC clients are unlikely to claim, for example the last 32 bits inside a
   `/96`:

   ```
   PREFIX            2001:db8:0e:5a00::/64   (what the CPE advertises)
   ISLAND            2001:db8:0e:5a00:cafe::/96
   border address    2001:db8:0e:5a00:221:5dff:fe2d:57b5   (EUI-64 on the CPE link)
   spoke address     2001:db8:0e:5a00:cafe::3
   ```

   `::cafe::/96` is arbitrary; the important property is that it is a
   *deterministic* range you can write in a firewall rule and that is not where
   EUI-64 addresses end up in practice.

2. **Neighbour Discovery proxying at the border.** A border node — in the
   deployment, a server connected to the CPE's LAN — runs `ndppd` (or the kernel's
   `proxy_ndp` table) on the CPE-facing interface for `ISLAND`. When the CPE sends
   a Neighbour Solicitation for an address in the island ("who has
   `...:cafe::3`?"), the border answers a Neighbour Advertisement with its own
   MAC address, router flag set. The CPE records `cafe::3` in its neighbour table
   pointing at the border node, and from then on delivers those Ethernet frames to
   it. No change to the CPE is needed: to the CPE this is just another on-link
   neighbour.

3. **An internal routed network.** The border node routes `ISLAND` into a private
   overlay. In the deployment the overlay is a WireGuard hub-and-spoke
   (`10.10.0.0/24` for the transit and OSPF on top); a spoke holds
   `2001:db8:0e:5a00:cafe::3/128` on `wg0`, and the hub carries
   `2001:db8:0e:5a00:cafe::/96 dev wg0`. WireGuard `AllowedIPs` on the hub include
   the spoke's `/128`; the spoke routes only its island address and default
   through a dedicated policy table so as not to displace the CPE's own IPv6
   default route.

4. **NAT66 for egress.** Traffic initiated from an island address toward the
   Internet is masqueraded on the border node's CPE-facing interface:

   ```
   ip6tables -t nat -A POSTROUTING -s 2001:db8:0e:5a00:cafe::/96 \
       -o <cpe-iface> -j MASQUERADE
   ```

   The source becomes the border's own on-link IPv6 address, which the CPE
   accepts and forwards normally. The CPE sees ordinary outbound traffic from a
   host it knows. Return traffic is matched by conntrack.

This yields the exact semantics of classic IPv4 NAT for outbound connections: hosts
on the island can open connections to the Internet (TCP, UDP, ICMPv6), and no
unsolicited connection from the Internet can reach them.

## 3. Inbound: NAT-like filtering

NAT is often described as a routing trick; its security property is the stateful
filter that comes with it. With a publicly routed prefix there is no NAT — so the
filter must be written explicitly. On the border node, forwarding from the
CPE-facing interface into the island is accepted **only** for packets in
`RELATED,ESTABLISHED` state:

```
ip6tables -I FORWARD 1 -i <cpe-iface> -o wg0   -d ISLAND \
    -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
ip6tables -I FORWARD 1 -i wg0   -o <cpe-iface> -s ISLAND -j ACCEPT
```

The second rule is outbound; the first is only the return path of connections
opened from inside. Any other packet arriving from the CPE side for an island
address hits the zone's `DROP`. This is the same policy a NAT44 router applies
implicitly: no unsolicited inbound.

Two details matter in practice and cost time if ignored:

- **Rule order against Neighbour Discovery.** If the outbound allow-list in the
  CPE-facing output chain is implemented as "anything not a known outbound
  service → DROP" and placed before the ICMPv6 rules, the Neighbour Advertisements
  of the proxy itself are dropped. The symptom is bizarre: the host's neighbour
  entry resolves correctly on the CPE side once, and afterwards requests never
  complete. The fix is to keep ICMPv6 type 135/136 (NS/NA) and the rest of the
  Neighbour Discovery types ahead of the catch-all DROP, and to permit global
  unicast only *above* the final DROP with an explicit order:

  ```
  ... (DHCPv6, ND, WireGuard rules) ...
  -A ufw-cpe-out -d 2001:db8:0e:5a00::/64 -j DROP     # deny the local /64
  -A ufw-cpe-out -d 2000::/3               -j ACCEPT   # allow Internet
  -A ufw-cpe-out -j DROP
  ```

- **The CPE's own IPv6 firewall.** Whether an unsolicited connection from the
  Internet reaches an island address is still decided by the CPE: it will not
  forward inbound IPv6 to the on-link `/64` unless its firewall says so. In the
  deployment, ingress from outside was not required; the filtering above was
  validated from the CPE's own LAN. Claiming Internet-reachability of an island
  address therefore has one prerequisite outside the operator's hands.

## 4. Two prefixes, two behaviours

The same border node can also serve its own internal LAN — the one behind the
CPE, not the CPE's LAN. In the deployment a separate `/64`
(`2001:db8:0e:5a01::/64`) is announced by `radvd` on the internal bridge, hosts on
that LAN receive address and default route from the border node, and the border
NAT66s that prefix out through the CPE-facing interface exactly like the island.
The difference between the two is worth stating clearly because it is the useful
mental model:

| | Island | Internal LAN prefix |
|:---|:---|:---|
| Source of the prefix | inside the CPE's `/64` | chosen by the operator |
| CPE knows it | yes, as on-link (via NDP proxy) | no |
| Reachable from CPE LAN | yes | only via the border node |
| Reachable from Internet | conditional on CPE firewall | no (no route to it) |
| Outbound to Internet | NAT66 on the border | NAT66 on the border |
| Unsolicited inbound | filtered at the border (stateful) | impossible |

Put differently: the island is "real" IPv6 addresses that live in the delegated
`/64` and are proxied to another location; the internal LAN prefix is a NAT66
edge network that only exists on the operator's side.

## 5. Measured results

The deployment used two physical sites connected by WireGuard over an
existing underlay (Tailscale, used as a transit with its own 1280-byte MTU),
plus desktop and server nodes.

| Test | Result |
|:---|:---|
| `ping6` from the CPE's LAN (LAN host) to an island address | 0% loss, 20–40 ms |
| Neighbour entry on the LAN host for the island address | resolved to the border node's MAC, router flag |
| `curl -6 https://…/cdn-cgi/trace` from the spoke | source reported = border node's on-link IPv6 (NAT66 working) |
| `ping6`/`curl -6` from a host on the border's internal LAN | source reported = border node's on-link IPv6 |
| Forwarding of new inbound connections toward island | dropped; only `RELATED,ESTABLISHED` accepted |
| Outbound `ping6`/`curl -6` from spoke after the inbound change | unaffected (0% loss) |
| WireGuard tunnel with `MTU = 1180` | **IPv6 disappeared from the tunnel interface** |
| WireGuard tunnel with `MTU = 1280` | IPv6 present; traffic flows |

Three toil items, recorded because they are not in the manuals:

1. **MTU below 1280 disables IPv6 on the interface.** Setting the WireGuard
   device to an MTU under the IPv6 minimum makes the kernel not even expose
   `/proc/sys/net/ipv6/conf/<iface>`; adding addresses fails with
   `Invalid argument`, adding routes with `No such device`. `1280` is the floor,
   not a preference. The price is encapsulation overhead on an underlay that
   itself has a 1280 MTU; TCP MSS clamping or a smaller outer MTU is the general
   answer, not lowering the inner interface.
2. **Overlay recursion.** Tailscale was chosen as underlay for WireGuard. It then
   found the WireGuard hub's own tunnel address as a candidate path, and Calico
   VXLAN found it too; the result was a self-feeding loop of encapsulation
   traffic inside the overlay, with multi-second RTT and heavy loss. The fix is to
   drop UDP 41641 (Tailscale) on the overlay interfaces (`wg0`, `vxlan.calico`) so
   the underlay cannot route through the thing that runs on top of it.
3. **Policy routing instead of a default route.** A spoke that put its default
   route on `wg0` broke the CPE's own RA-provided default. Using
   `ip -6 rule from <island-address>/128 lookup 51820` with a default route in
   table `51820` keeps the island's traffic on the tunnel while the host's real
   IPv6 path remains untouched.

## 6. Security and boundary conditions

- **The sub-range is not a security boundary.** Anybody on the CPE's L2 segment
  could claim an address in `ISLAND`; NDP has no authentication. The NDP proxy
  answers for the range; if two devices answer for the same address, the CPE
  picks one by NDP rules. Choosing a rare range avoids accidental collisions with
  SLAAC EUI-64 addresses and with RFC 4941 temporary addresses (random 64-bit
  host identifiers make collisions negligible), not malicious ones. The border's
  stateful forwarding rules are the real boundary.
- **Address-plan fragility.** If the ISP changes the delegated `/48` or `/64`, the
  island, its firewall rules, `ndppd` configuration, routes and the host
  addresses all become stale. The mitigation is to derive them from the interface
  prefix (a timer or NetworkManager dispatcher) and to keep the border node's
  external name updated by dynamic DNS; in the deployment the WireGuard endpoints
  were already maintained by a two-minute IPv6 DDNS timer before the island
  existed.
- **Neighbour table growth.** One proxy entry per address becomes one neighbour
  entry in the CPE. For tens of addresses this is irrelevant; for thousands it
  would not be.
- **No prefix delegation semantics.** DHCPv6-only clients that do not accept SLAAC
  are not served by an on-link `/64` island at all; the island works for clients
  to which the operator assigns addresses statically or via its own RA, not for
  plug-and-play discovery across the overlay.
- **CPE UI limits.** The CPE's stateful DHCPv6 server can hand addresses from a
  chosen start/end inside the same `/64`, which looks like a way to "create a
  network" and is not one: it is a pool in the same on-link prefix. It is useful
  only if one wants to keep a range free for the proxy; it does not delegate.

## 7. Related approaches, and why not them here

| Approach | What it needs | Why it did not apply |
|:---|:---|:---|
| DHCPv6 prefix delegation | ISP/CPE support (IA_PD) | Solicit for `/56` got no Advertise |
| Static route on the CPE | a second prefix and a UI route entry | the CPE offers no such route; it only knows its one `/64` |
| Bridge mode on the CPE | firmware support | not available on the tested EX3501-T0 firmware |
| 6rd / 6in4 tunnel | a public tunnel broker endpoint | adds a third party, often blocked or rate-limited; the `/64` already gives addressable space |
| NPTv6 (RFC 6296) | a prefix to translate from | still needs something to route the translated prefix to; NAT66 with stateful filtering is what the border node can provide itself |
| NDP proxy + NAT66 (this paper) | nothing from the ISP or CPE | works with an unmodified CPE in SLAAC mode |

## 8. Reproducibility checklist

1. On the border node, confirm the CPE-facing interface has a global address from
   the delegated `/64` and a default route via the CPE's link-local.
2. Install `ndppd`; write `/etc/ndppd.conf`:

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

   Enable `net.ipv6.conf.all.proxy_ndp = 1` and
   `net.ipv6.conf.<cpe-iface>.proxy_ndp = 1`; start `ndppd`.
3. Route `2001:db8:0e:5a00:cafe::/96` to the overlay interface (`wg0`) and add
   each spoke's `/128` to `AllowedIPs` on the hub peer.
4. On the spoke: assign the `/128`, `ip -6 route replace default dev wg0 table
   51820`, `ip -6 rule add from <addr>/128 lookup 51820`.
5. On the border: `ip6tables -t nat -A POSTROUTING -s 2001:db8:0e:5a00:cafe::/96
   -o <cpe-iface> -j MASQUERADE`; permit `wg0 -> <cpe-iface>` from the island and
   `<cpe-iface> -> wg0` only with `--ctstate RELATED,ESTABLISHED`; keep ND types
   before any DROP in the CPE-facing output chain; permit `2000::/3` outbound.
6. Test: a host on the CPE's LAN pings an island address (NDP resolution shows
   the border MAC); the spoke curls an IPv6 endpoint and sees the border's
   address; a new inbound connection toward the island is dropped.

## 9. Conclusion

A CPE that advertises one `/64` and delegates nothing is not an obstacle to
having routable IPv6 inside a private network. It only means the addressing plan
has to be built *inside* the delegated prefix rather than below it: NDP proxying
moves a sub-range of the on-link `/64` to the border node's side, a tunnelled
overlay distributes it, and stateful NAT66 plus an explicit conntrack filter
supply the semantics classic NAT44 provides — outbound works from everywhere,
unsolicited inbound does not get in. What the operator gives up is real prefix
delegation and any guarantee that the ISP keeps the `/64`; what the operator gets
is a working, reproducible IPv6 island with no change to the ISP service, and
with the CPE's own LAN, its firewall, and its address plan left as they were.

## References

- RFC 4861, *Neighbor Discovery for IP version 6 (IPv6)* (S. Deering, R. Hinden, ed., 2007).
- RFC 4862, *IPv6 Stateless Address Autoconfiguration* (S. Thomson, T. Narten, T. Jinmei, 2007).
- RFC 8415, *Dynamic Host Configuration Protocol for IPv6 (DHCPv6)* (T. Mrugalski et al., 2018).
- RFC 4389, *Neighbor Discovery Proxies (ND Proxy)* (D. Thaler, M. Talwar, C. Patel, 2006).
- RFC 6296, *IPv6-to-IPv6 Network Prefix Translation* (M. Wasserman, F. Baker, 2011).
- RFC 4941, *Privacy Extensions for Stateless Address Autoconfiguration in IPv6* (T. Narten, R. Draves, S. Krishnan, 2007).
- RFC 7084, *Basic Requirements for IPv6 Customer Edge Routers* (H. Singh et al., 2013).
