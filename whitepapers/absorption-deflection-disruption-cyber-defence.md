---
title: "Absorption, Deflection and Disruption: Impact Regimes for Red Team Attacks and Blue Team Defence"
authors: ["Francisco Javier Jiménez Gómez"]
affiliation: "Brisecom / LAIA Project"
date: 2026-12-17
version: "1.0"
status: "Draft"
order: 29
topic: "Cyber defence, intrusion tolerance, resilience, impact regimes, red team / blue team"
tags: ["cybersecurity", "red team", "blue team", "resilience", "intrusion tolerance", "incident response", "terminology"]
keywords: ["attack absorption", "deflection", "disruption", "intrusion tolerance", "absorptive capacity", "resilience", "defence in depth", "incident response", "impact regimes"]
doi: "10.5281/zenodo.25324792"
license: "CC BY-NC-SA 4.0"
---

# Absorption, Deflection and Disruption: Impact Regimes for Red Team Attacks and Blue Team Defence

<!-- doi:start -->
> **DOI:** [10.5281/zenodo.25324792](https://doi.org/10.5281/zenodo.25324792) · Zenodo · cite this version
<!-- doi:end -->

**Author:** Francisco Javier Jiménez Gómez

**Organization:** BRISECOM SL

> **What this paper is and is not.** This is a **terminology and framing paper**.
> It borrows the outcome-regime structure of impact physics (hit-and-run,
> accretion, assimilation, disruption) and applies it to the encounter between an
> attacker (red team) and a defender (blue team). It reports no new measurements and
> no new tooling, and it does **not** claim to invent intrusion tolerance, resilience
> engineering, defence in depth or absorptive capacity — all of these exist and are
> named in §5. What it proposes is a **single ordering variable** — the strength of
> the defender relative to the cost of an attack — and four named outcomes with
> boundary conditions, so that a security practitioner can classify an incident and
> argue about what would have had to change to move it to another outcome. The
> companion paper *Meteoectasis in Practice* applies the same structure to planetary
> impacts; this one applies it to security operations. If the vocabulary already
> exists under another name, the right outcome is to adopt the existing word.

## Abstract

Security incidents are described with words borrowed from medicine and warfare —
breach, compromise, containment, eradication — but the vocabulary does not separate
the **state of the defender after the attack** from the amount of damage suffered. A
phishing campaign that is blocked is "an incident" in the same sense as a ransomware
outbreak that takes the company offline: both are logged, both consume the same
response runbook, and neither name says whether the defender was unchanged, changed,
or destroyed.

This paper proposes to borrow the outcome regimes of impact physics for that
distinction. An attack encounters a defender with a finite capacity. Depending on the
ratio between the **attack's effective energy** and the defender's **two thresholds**
(the cost of fully assimilating the attack, and the point of mission-breaking
disruption), four outcomes follow:

| Regime | Physics analogue | Security outcome |
|:---|:---|:---|
| **Deflection** | Hit-and-run | The attack is blocked before it is absorbed; the attacker retains capability and withdraws; the defender is unchanged |
| **Simple accretion** | Accretionary impact | The attacker's code or access survives as a **distinguishable** component (implant, backdoor, dormant account); the defender survives but has not digested it |
| **Absorption** | Meteoectasis | The attack is detected, contained and dissolved; no persistent foothold remains, and the defender's **composition changes** — new detections, rules, patches and playbooks derived from the attack |
| **Disruption** | Catastrophic disruption | The defender's critical function breaks; loss exceeds the recovery threshold; the defender is fragmented and reconstruction starts from backups |

The paper states the quantities operationally (what is measured, from which
telemetry), lists what is genuinely new (the single ratio and the explicit boundary
between assimilation and mere survival), credits the established literature on
intrusion tolerance, resilience and fault-tolerance regimes, and states how the
classification could be shown wrong.

## 1. The missing distinction

Consider two incidents at the same company, reported the same month.

**Incident A.** A credential-stuffing campaign hits the login endpoint. The blue team
has rate limiting, MFA and a log pipeline. Hundreds of attempts are seen, none
succeeds. The endpoint blocks the source range. The team writes two new detection
rules, adds the IP ranges to the watchlist, and confirms that no account was touched.

**Incident B.** The same campaign gets one password before MFA was rolled out.
The attacker installs a remote-access bolt-on, reads files for three weeks, and is
found when a lateral movement alert fires. The host is rebuilt, credentials are
rotated, and a detection is written for the bolt-on.

A report that says "two intrusion attempts, both contained" treats A and B as the
same event. They are not. In A the defender **never had to digest anything**; the
attack bounced and the defender's state is the same as before. In B the attack was
inside, was absorbed only through a rebuild, and the defender's state — its
detections, its credentials, its trust in the log stream — changed. A third incident,
**C**, would be the one that cannot be recovered from within the incident window: a
ransomware deployment that encrypts the production database, or an insider that takes
the customer list. The same word — *contained*, *breach*, *incident* — is used for
all three.

The distinction proposed here is not about severity scoring. It is about **what
happened to the defender**: whether it was unchanged (deflection), survived with
foreign material embedded (simple accretion / persistence), survived by transforming
the attack into defensive capability (absorption), or failed (disruption).

## 2. The four regimes

### 2.1 Deflection (hit-and-run)

The attack is blocked at the boundary: firewall, auth layer, patched service, spam
filter. It consumes responder time and it produces telemetry, but it does not enter
the defender's trust boundary and it does not require a change to the defender's
configuration to end. The attacker retains the capability (the exploit or the
credentials are not destroyed) and can return.

Boundary condition: the effective attack strength entering the defender is below
the cost of assimilation. The attack is a probe, not an ingestion.

### 2.2 Simple accretion (persistence without assimilation)

The attack establishes a foothold but remains a **distinguishable** object inside
the defender: a web shell, a scheduled task, a dormant account, an implant. The
defender survives, and the foreign material is still identifiable as foreign — it has
not been converted into the defender's own defence and has not changed the defender's
operating model. This is the security analogue of an impactor embedded as an
inclusion in the target: mass moved, the target lives, the two remain distinguishable.

This regime is easy to mistake for absorption because the defender "survived". The
test is: **can the foreign object be pointed at?** If yes, it is an inclusion, not an
assimilated constituent.

### 2.3 Absorption (meteoectasis)

The attack is fully engaged: it is detected, contained, herded into a monitored
channel or a honeypot, attributed as far as possible, neutralised, and — the defining
part — **converted**. The defender comes out with new detection signatures, new
blocking rules, a patched control, an updated runbook, a rotated credential set, or
all of them. The attacker's technique loses its identity as an effective attack: it
is dissolved into the defender's knowledge and rules. The defender's composition has
changed, and its capability is higher than before.

Absorption is not the same as "we survived". The defining test is: **did the
defender change, and did the change cost less than the attack would have cost if it
had been allowed to act unopposed?**

### 2.4 Disruption (catastrophic)

The attack's energy exceeds the defender's disruption threshold: the critical function
is down, the loss exceeds the recovery point, or the cost of reconstruction exceeds
what the defender can absorb within its recovery time objective. The defender is
fragmented; recovery from backups or a clean rebuild creates a new body, not a healed
one.

Disruption is not the same as "a successful attack". A successful intrusion that is
contained before mission failure is absorption or simple accretion depending on the
tests above; disruption names the regime where the mission broke.

### 2.5 Regime map

| Regime | Attack enters? | Persistence remains? | Defender's capability after | Physics analogue |
|:---|:---|:---|:---|:---|
| Deflection | No | No | Unchanged | Hit-and-run |
| Simple accretion | Yes | Yes (distinguishable) | Changed only by cleanup | Accretionary impact |
| Absorption | Yes | No | Increased (new detections/rules/patches) | Meteoectasis |
| Disruption | Yes | Yes or no | Rebuilt from backup | Catastrophic disruption |

## 3. The quantities, stated operationally

An analogy is only useful if its variables can be given a meaning in the target
domain. The quantities below are **proxies**, not a physical measurement; the point is
that each one can be estimated from data the blue team already keeps.

| Physics quantity | Security proxy | How it is estimated |
|:---|:---|:---|
| Attack specific energy $Q_s$ | Effective attack strength: resources spent, number of TTPs used, dwell time attempted, privilege reached, blast radius | Campaign telemetry, threat-intel estimate of attacker cost, MITRE ATT&CK technique count and criticality |
| Latent heat of fusion $L_f$ | Cost to **fully assimilate**: detect, contain, eradicate, rotate, and convert the attack into new defensive capability | Incident cost: staff hours + rebuild + rotation + new detection work |
| Disruption threshold $Q^{*}_{RD}$ | Maximum loss the mission can absorb before failure: financial, availability, data loss beyond RPO, regulatory | Business impact analysis, RTO/RPO, critical-service inventory |
| Absorption window | $L_f \ll Q_s \lesssim Q^{*}_{RD}$ | Both conditions tested after the incident |

Two cautions are mandatory.

1. **The security quantities are not comparable on one scale.** Attack strength in
   hours and defender cost in euros do not add; the inequality is an **ordering test**
   — "is this attack big enough that the defender had to digest it", "is it big enough
   to break the mission" — not an arithmetic identity. Using the regime word without
   the ordering test is just a metaphor.
2. **Attribution is not required.** Absorption does not require knowing who the
   attacker is; it requires knowing what the technique was and converting it. This is
   a deliberate difference from the physics, where the "identity" of the impactor is
   geochemical; in security the identity is the technique and the intrusion artefact.

## 4. Applying the classification: a worked incident

An illustrative case, using a hypothetical mid-size company, shows the procedure.

**Incident A (credential stuffing, above).** $Q_s$ small (attempts only), $L_f$ small
(add rate limits + detections), $Q^{*}_{RD}$ far away. The attack enters the border
but not the trust boundary. Classification: **deflection** (it was blocked before
assimilation). Note that the defender did add two rules; if the rule-writing was the
substance of the response, the event is closer to absorption — the classification
depends on whether the attack was **inside** and had to be digested.

**Incident B (stolen password + RAT).** $Q_s$ medium (one credential, one implant,
three weeks of access), $L_f$ medium (host rebuild, credential rotation, detection
engineering), $Q^{*}_{RD}$ far away (no mission failure). The defender survived, the
foreign object existed and was pointed at, and the defender's capability changed only
through cleanup. Classification: **simple accretion** (persistence that was
eventually removed) leaning to absorption once the detection for the RAT is deployed
and the credential is rotated. This is exactly the case where the regime word clarifies
what a severity score does not: the event is not a disruption, and calling it
"contained" hides whether the defender converted it.

**Incident C (ransomware on production).** $Q_s$ large, $L_f$ large, $Q^{*}_{RD}$
crossed: the mission fails, recovery is from backup. Classification: **disruption**.

## 5. What is already known, and what this paper adds

The paper is a framing proposal, so the honest thing is to list the existing
literature it draws on:

- **Dependability and security taxonomy.** Avizienis, Laprie, Randell & Landwehr
  (2004) already separate *faults*, *errors* and *failures*, and define
  dependability attributes including *availability*, *integrity*,
  *confidentiality*, *safety* and *maintainability*. The regime map here is
  orthogonal to that taxonomy: it classifies the **outcome of an encounter**, not the
  properties of a system.
- **Intrusion tolerance.** The intrusion-tolerance community has long distinguished
  "prevent, detect, contain, recover" and treats continued correct service under
  attacks as a design goal (Veríssimo, Neves & Correia 2003; see also the Byzantine
  and intrusion-tolerant consensus work cited in §References). "Absorbing an attack"
  is not a new idea; what is proposed here is to place it as a **regime between
  deflection and disruption** with explicit tests.
- **Resilience and absorptive capacity.** The resilience literature distinguishes
  far more than the word "resilience" (absorptive, adaptive and restorative
  capacities; Béné et al. 2012; resilience engineering, Hollnagel et al. 2006). In
  security, NIST SP 800-160 Vol. 2 treats cyber-resilient systems with *anticipate,
  withstand, recover, adapt*. The four regimes here are a simplified, testable subset
  of that framework; they are not a replacement.
- **Fault-tolerance regimes.** The automotive taxonomy of *fail-safe*,
  *fail-operational* and *fail-degraded* is another existing regime vocabulary. The
  closest analogue is *fail-degraded* (defender survives, capability reduced) versus
  *fail-safe* (mission stops) versus *fail-operational* (keeps working). The
  absorption regime corresponds to a defender that not only keeps working but
  improves.
- **Incident response and MITRE ATT&CK.** The descriptive vocabulary (containment,
  eradication, recovery; technique IDs) already exists and should be used for the
  **what**; the regime classification is a candidate for the **outcome state**.

**What this paper adds** is narrow: a single ordering test ($L_f \ll Q_s \lesssim
Q^{*}_{RD}$), four named outcome regimes with operational tests, and a way to talk
about an incident without treating "survived" as one thing. If the reader finds
that intrusion tolerance already names these outcomes, the honest response is to use
that vocabulary instead.

## 6. What would make this framework unnecessary

A terminology proposal states its own defeat conditions.

1. **The regime is not observable.** If two incidents with the same $Q_s$, $L_f$ and
   $Q^{*}_{RD}$ estimates still cannot be classified consistently by experienced
   analysts, the ordering test adds nothing and should be dropped.
2. **The terms are misleading.** If "absorption" is read by practitioners as
   "compromise" or "we lost but we survived", the word causes more confusion than it
   removes. In that case use the existing intrusion-tolerance vocabulary.
3. **The classification has no consequence.** If the four regimes predict no
   difference in future outcome — for example, the probability of a repeat incident,
   the time to detect, or the marginal value of a defensive investment — then the
   distinction is decorative. The claim that it can predict a difference is testable
   with incident histories: absorption should be followed by lower repeat-incident
   rate for the same technique than simple accretion, which should be worse than
   deflection only if the technique was not converted.

## 7. Relationship to the companion paper

The companion paper *Meteoectasis in Practice* applies the outcome-regime structure
to impacts of planetary bodies — deflection (hit-and-run), simple accretion,
absorption (meteoectasis) and disruption — and gives the boundary tests in terms of
specific impact energy, latent heat of fusion and the disruption threshold. The two
papers share the structure and keep the domains separate. Physics is used here as a
source of a classification, not as an authority: a security decision must stand on
security evidence, and the physics inequality must not be presented as a law of
security.

## 8. Conclusion

The vocabulary of security treats every incident that is survived as a success and
every incident that is not as a failure. That collapses three different states of the
defender: unchanged (deflection), survived with foreign material still inside (simple
accretion), and survived by converting the attack into new defensive capability
(absorption). The fourth state, disruption, is the one where the mission breaks. This
paper names the four regimes, gives operational tests for each, and states how the
classification can be shown to be useless. It does not claim new security concepts —
intrusion tolerance, resilience and fault-tolerance regimes already exist — and it is
explicit that if an established term covers a regime, that term should be used.

## References

- Avizienis, A., Laprie, J.-C., Randell, B., & Landwehr, C. (2004), *Basic Concepts
  and Taxonomy of Dependable and Secure Computing*, IEEE Transactions on Dependable
  and Secure Computing, 1(1), 11–33. DOI 10.1109/TDSC.2004.2.
- Veríssimo, P., Neves, N. F., & Correia, M. (2003), *Intrusion-Tolerant
  Architectures: Concepts and Design*, in Architecting Dependable Systems, LNCS 2677.
- Béné, C., Wood, R. G., Newsham, A., & Davies, M. (2012), *Resilience: New Utopia or
  New Tyranny? Reflection about the Potentials and Limits of the Concept of
  Resilience in Relation to Vulnerability Reduction Programmes*, IDS Working Paper
  405; and the absorptive/adaptive/restorative capacities distinction.
- Hollnagel, E., Woods, D. D., & Leveson, N. (2006), *Resilience Engineering:
  Concepts and Precepts*, Ashgate.
- NIST SP 800-160 Vol. 2 (2021), *Developing Cyber-Resilient Systems: A Systems
  Security Engineering Approach*.
- Gordon, L. A., & Loeb, M. P. (2002), *The Economics of Information Security
  Investment*, ACM Transactions on Information and System Security, 5(4), 438–457.
- Anderson, R. (2001), *Why Information Security Is Hard — An Economic View*, Annual
  Computer Security Applications Conference (ACSAC).
- MITRE ATT&CK — adversarial tactics and techniques knowledge base,
  <https://attack.mitre.org>.
- Brisecom / LAIA, *Meteoectasis: A Terminological Framework for Total Impact-Induced
  Assimilation and Dilatation in Planetary Accretion* (WP 21),
  <https://laia.brisecom.org/whitepapers/meteoectasis-impact-induced-assimilation/>.
- Brisecom / LAIA, *Meteoectasis in Practice: Operational Tests for the Assimilation
  Regime in Planetary Impacts* (WP 28), companion paper.
