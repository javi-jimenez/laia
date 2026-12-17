---
title: "Meteoectasis in Practice: Operational Tests for the Assimilation Regime in Planetary Impacts"
authors: ["Francisco Javier Jiménez Gómez"]
affiliation: "Brisecom / LAIA Project"
date: 2026-12-17
version: "1.0"
status: "Draft"
order: 28
topic: "Impact physics, outcome regimes, operational tests, planetary accretion, Earth–Moon"
tags: ["planetary science", "impact physics", "accretion", "outcome regimes", "Earth-Moon", "isotopic homogenisation", "terminology"]
keywords: ["meteoectasis", "specific impact energy", "disruption threshold", "latent heat of fusion", "hit-and-run", "accretionary impact", "perfect merger", "synestia", "Theia"]
doi: "10.5281/zenodo.25324757"
license: "CC BY-NC-SA 4.0"
---

# Meteoectasis in Practice: Operational Tests for the Assimilation Regime in Planetary Impacts

<!-- doi:start -->
> **DOI:** [10.5281/zenodo.25324757](https://doi.org/10.5281/zenodo.25324757) · Zenodo · cite this version
<!-- doi:end -->

**Author:** Francisco Javier Jiménez Gómez

**Organization:** BRISECOM SL

> **What this paper is and is not.** This is an **application paper**, companion to
> *Meteoectasis: A Terminological Framework for Total Impact-Induced Assimilation and
> Dilatation in Planetary Accretion* (WP 21). WP 21 proposed a name — *meteoectasis* —
> for the impact regime in which an impactor is completely melted and diluted into a
> larger target that survives. This paper does the next thing: it turns the name into
> a **procedure with numbers and tests**, so that the term can be applied to a real
> collision and can be criticized. It reports no new simulations and no new
> measurements. The physics it uses — outcome regimes, the reduced-mass specific
> impact energy $Q_R$, the disruption threshold $Q^{*}_{RD}$ and its scaling with mass —
> is the standard framework of Leinhardt & Stewart (2012), Stewart & Leinhardt (2012)
> and subsequent work. The contribution here is **operational**: a decision rule, two
> worked cases, and a list of observations that would prove the classification either
> useful or empty.

## Abstract

WP 21 defined **meteoectasis** as the impact regime between simple accretion and
catastrophic disruption: an impactor whose material is completely melted, thermally
expanded and diluted into a larger target which survives. A definition of that kind is
only worth keeping if it can be **applied** to an actual collision and if applying it
changes something — a model, a measurement, or a question. This paper builds the
operational apparatus the definition still lacked.

First, it states the decision rule in the standard energetics: the reduced-mass
specific impact energy $Q_R$ is compared with the impactor's latent heat of fusion
$L_f$ (lower bound) and with the target's disruption threshold $Q^{*}_{RD}$ (upper
bound). The meteoectasis window is the interval $L_f \ll Q_R \lesssim Q^{*}_{RD}$,
with the caveat that the bounds are order-of-magnitude and that a single collision can
straddle regimes for different portions of the impactor. Second, it translates the
rule into a step-by-step procedure a modeller can run before or after a hydrocode
simulation, and applies it to the Earth–Moon-forming impact and to the survival of
Vesta after the Rheasilvia event. Third, it lists the **observable consequences** that
distinguish assimilation from inclusion: isotopic homogeneity between two bodies,
siderophile-element budgets in the surviving mantle, and the absence of a preserved
impactor signature in the target's deep interior. Fourth, it states what is **already
known** — the outcome-regime taxonomy, hit-and-run collisions, perfect mergers and
synestia models all predate this text — and what the term adds, which is only a
checkable boundary between "the impactor was absorbed" and "the impactor was mixed".
Finally, it gives the defeat conditions: if the window is empty, or if existing
vocabulary already carries the distinction, the term should be dropped rather than
defended.

## 1. Why a definition needs an operational test

WP 21 introduced *meteoectasis* as a word for a state: the impactor no longer exists
as a distinguishable body; its material has been melted, expanded and mixed into the
target's reservoir. The word was deliberately placed between *accretion* (a quantity
of mass moved) and *impact-induced mixing* (a redistribution of material), and its
boundary conditions were stated as an interval between two thresholds.

A word that cannot be tested is a preference. Three questions must be answerable
before the term is used in a model or a paper:

1. **Is the window non-empty?** For the bodies and impact speeds of interest, does an
   interval exist in which the impactor is completely melted while the target
   survives?
2. **Which side of the boundary is a given event on?** Given mass ratio, impact
   velocity, impact angle and material, can the event be classified?
3. **What observation follows?** What would be measured differently in a system that
   underwent assimilation versus one that underwent simple accretion or disruption?

This paper answers the three questions as a recipe. It does not claim a new physical
result; it explicitly depends on the outcome-regime framework already in the
literature.

## 2. The quantities

The standard framework (Leinhardt & Stewart 2012, *Collisions Between Gravity-Dominated
Bodies: 1. Outcome Regimes and Scaling Laws*) classifies collisions using the
reduced-mass specific impact energy,

$$
Q_R \;=\; \frac{1}{2}\,\frac{\mu\,v_{\mathrm{imp}}^2}{M_{\mathrm{tot}}},
\qquad
\mu = \frac{M_1 M_2}{M_1+M_2},
\qquad
M_{\mathrm{tot}} = M_1 + M_2,
$$

where $M_1$ and $M_2$ are the target and impactor masses and $v_{\mathrm{imp}}$ the
impact velocity. The outcome depends on the ratio $Q_R / Q^{*}_{RD}$, where
$Q^{*}_{RD}$ is the critical specific energy for catastrophic disruption (the
energy per unit total mass at which the largest remnant retains half the total mass),
and on the impact angle, which modulates how much of the energy is actually coupled to
the target (see references in §6).

For the assimilation regime, three quantities are needed:

| Quantity | Meaning | Typical magnitude |
|:---|:---|:---|
| $Q_R$ | Specific impact energy actually available | From $10^5$ to $10^8$ J kg⁻¹ depending on $v_{\mathrm{imp}}$ and mass ratio |
| $L_f$ | Latent heat of fusion of the impactor material | ~$4\times10^{5}$ J kg⁻¹ for silicates; ~$3\times10^{4}$ J kg⁻¹ for ice |
| $Q^{*}_{RD}$ | Target's catastrophic disruption threshold | Rises with target mass in the gravity-dominated regime; of order $10^{6}$–$10^{8}$ J kg⁻¹ for planetary bodies |

The definition of meteoectasis in WP 21 becomes the inequality

$$
L_f \;\ll\; Q_R \;\lesssim\; Q^{*}_{RD}.
$$

The first inequality says the impactor is melted, not merely heated; the second says
the target is not fragmented. The double sign on the left is deliberate: the lower
bound is not a sharp edge, because melting is partial and non-uniform along the shock
path, and because a fraction of the energy is radiated or carried away in ejecta.

## 3. A decision procedure

Given a collision scenario, the procedure has five steps.

1. **Compute $Q_R$** from the two masses and the impact velocity. If the impact is
   oblique, reduce $Q_R$ by the coupling factor appropriate to the impact angle
   (Leinhardt & Stewart 2012 discuss the angular dependence).
2. **Check the lower bound.** Compare $Q_R$ with $L_f$ of the impactor. If
   $Q_R \lesssim L_f$, the event is a *simple accretionary impact*: the impactor is
   incorporated as a distinguishable body (a solid inclusion), not assimilated.
3. **Check the upper bound.** Estimate $Q^{*}_{RD}$ for the target's mass from the
   scaling laws. If $Q_R \gtrsim Q^{*}_{RD}$, the event is a *catastrophic disruption*
   (or near it, if the largest remnant is a substantial fraction of the total mass).
   At grazing geometry, the impactor may instead *escape* — a *hit-and-run* event
   (Asphaug et al. 2018; Emsenhuber & Asphaug 2019).
4. **Check the mass ratio.** The window $L_f \ll Q_R \lesssim Q^{*}_{RD}$ is not
   guaranteed to be non-empty for all mass ratios. For a very small impactor on a
   very large target, $Q_R$ can exceed $L_f$ while remaining far below $Q^{*}_{RD}$:
   the impactor is melted and mixed, and the target survives — meteoectasis in the
   literal sense. For comparable masses, the same energy that melts the impactor is
   closer to disrupting the target; the window narrows and may close.
5. **Record the uncertainty.** State whether the event sits in the middle of the
   window or near a boundary, and say which side of the boundary the uncertainty could
   move it to.

The output is not a boolean label but a position on a line: $Q_R / Q^{*}_{RD}$, with
$L_f / Q^{*}_{RD}$ marked as the lower threshold. Tables of impact outcomes in the
literature already use the same axes; the decision procedure simply makes the
intermediate regime explicit.

## 4. Worked cases

### 4.1 The Earth–Moon-forming impact

A Mars-sized impactor ($M_2 \approx 0.1\,M_\oplus$) striking the proto-Earth at
$v_{\mathrm{imp}} \sim 10$–$15$ km s⁻¹ has a reduced mass $\mu \approx 0.09\,M_\oplus$
and a total mass $M_{\mathrm{tot}} \approx 1.1\,M_\oplus$, giving

$$
Q_R \;\approx\; \frac{1}{2}\,\frac{0.09\,M_\oplus\,(1.2\times10^4\ \mathrm{m\,s^{-1}})^2}{1.1\,M_\oplus}
\;\approx\; 6\times10^{6}\ \mathrm{J\,kg^{-1}},
$$

which is an order of magnitude above the latent heat of fusion of silicates and,
depending on the target's scaling law, comparable to or below its disruption
threshold. The impactor is above the melting bound and the proto-Earth survives: the
event sits in the assimilation window. The geochemical consequence is the observed
near-identity of oxygen, titanium, tungsten and silicon isotope ratios between lunar
and terrestrial samples (Young et al. 2016; Herwartz et al. 2014), which requires the
impactor material to have entered a common reservoir. Naming the event meteoectasis
does not select among the proposed mechanisms (a similar-composition impactor,
post-impact equilibration in a vapour-rich disc, a terrestrial synestia; Lock &
Stewart 2017) — it states the condition they all share.

The numbers in this sub-section are order-of-magnitude estimates with the explicit
purpose of showing how the procedure is used. A quantitative claim about the
Moon-forming impact needs a hydrocode calculation with the geometry and material model
of the chosen scenario, and the literature has many such calculations (Canup 2012;
Reufer et al. 2012; Lock & Stewart 2017).

### 4.2 A case near the upper bound: Vesta and the Rheasilvia basin

The south-polar Rheasilvia basin on Vesta records a large impact on a body of
~2.5×10²⁰ kg that **survived** the event while ejecting a substantial fraction of
its volume. Depending on the assumed impactor size and velocity, $Q_R$ for that event
is estimated to be a large fraction of $Q^{*}_{RD}$ — near the disruption end of the
window rather than the centre. Under WP 21's definition it is still assimilation if
the impactor was melted and diluted while the target retained most of its mass; it is
disruption if the largest remnant was less than half the total. The example is useful
because it forces the honest answer: the classification depends on the estimated
energy and on the largest-remnant criterion, and a single event can be argued either
way until those are fixed. That is not a weakness of the terminology; it is the
precision it is meant to enforce.

### 4.3 What the procedure does not do

It does not replace a hydrocode simulation. It is a consistency check that can be run
in a paragraph to decide whether the simulation's outcome label makes sense; and it
makes explicit which input — velocity, mass ratio, angle, material — would have to
change to move the event into the neighbouring regime.

## 5. Observable consequences

The term earns its keep only if the regimes differ in something that can be measured.
Three observable classes are relevant.

1. **Isotopic homogenisation between target and impactor.** Assimilation permits
   isotopic equilibration; simple accretion does not. The observable is the isotope
   ratio of a volatile or refractory element in the target's mantle versus what
   independent formation at different heliocentric distances would predict. The
   Earth–Moon system is the canonical case.
2. **Siderophile-element budgets.** If the impactor's core merges with the target's
   core during assimilation, the target's mantle is depleted in highly siderophile
   elements by an amount that depends on the equilibration; if the impactor survives
   as a distinguishable inclusion, its core can remain separate and the budget is
   different.
3. **A preserved impactor signature.** Simple accretion leaves a compositional
   anomaly that can be fingerprinted in the target's interior; assimilation erases
   it. The absence of such an anomaly in a system where a large impactor is otherwise
   required is a positive sign for assimilation.

These are **tests of the distinction**, not predictions unique to the new word. The
claim of WP 21 is that without the distinction the interpretations are easy to
conflate; the claim of this paper is that the three observable classes are already
measured in the literature, so the distinction can be applied to real data.

## 6. What is already known, and what this paper adds

An honest placement of the term requires saying what the literature already has.

- **Outcome regimes and scaling laws.** Leinhardt & Stewart (2012) and Stewart &
  Leinhardt (2012) already distinguish outcome regimes — hit-and-run, erosion,
  accretion, catastrophic disruption — and give the scaling laws for $Q^{*}_{RD}$. The
  term *meteoectasis* does not introduce the regimes; it names the intermediate
  accretion outcome on the compositional axis.
- **Hit-and-run.** The grazing, escaping outcome is named and modelled (Asphaug 2010;
  Reufer et al. 2012; Asphaug et al. 2018; Emsenhuber & Asphaug 2019).
- **Mergers and perfect mergers.** The Moon-forming impact has been described as a
  "perfect merger" (Canup 2012) and as producing a synestia (Lock & Stewart 2017).
  Both descriptions are compatible with the assimilation regime; this paper does not
  claim priority for the observation that the impactor material ended up in a common
  reservoir.
- **Mixing in magma oceans.** The geochemical literature on isotopic homogenisation
  already treats mixing in a molten reservoir as the mechanism (e.g., Young et al.
  2016). The term does not add a mechanism.

What this paper adds is smaller and stated plainly: **a single inequality with the
two thresholds made explicit, a procedure for applying it, and a list of observable
tests**. That is a terminological and methodological contribution, not a discovery.

## 7. What would make this term unnecessary

The defeat conditions of WP 21 are repeated here with operational content:

- **The window is empty.** If, for all mass ratios of interest, the energy needed to
  melt the impactor also disrupts the target, meteoectasis names nothing and must be
  dropped.
- **The literature already has the word.** If *perfect merger* or another existing
  term is already used with exactly this meaning, the right action is to adopt that
  term. The point of terminology is to reduce ambiguity, not to add synonyms.
- **The classification has no observable consequence.** If models that treat the
  impactor as an inclusion and models that treat it as fully diluted produce the same
  observable predictions — the same isotope ratios, the same siderophile budgets —
  then the distinction is decorative and the term should go.

## 8. Conclusion

WP 21 proposed a name for the regime in which an impactor is melted, expanded and
diluted into a surviving target. This paper makes the proposal operational: it writes
the regime as the inequality $L_f \ll Q_R \lesssim Q^{*}_{RD}$, reduces it to a
five-step procedure, applies it to two worked cases, and lists the observable
consequences that distinguish assimilation from inclusion and from disruption. It
also says what was already known — the regimes, the scaling laws, hit-and-run, perfect
mergers, mixing in magma oceans — and claims only the small thing that remains: an
explicit, checkable boundary between "the impactor was absorbed" and "the impactor was
mixed". If that boundary is not useful, the term should be replaced by whatever the
community already uses.

## References

- Leinhardt, Z. M. & Stewart, S. T. (2012), *Collisions Between Gravity-Dominated
  Bodies: 1. Outcome Regimes and Scaling Laws*, ApJ 745, 79. arXiv:1106.6084.
- Stewart, S. T. & Leinhardt, Z. M. (2012), *Collisions Between Gravity-Dominated
  Bodies: 2. The Diversity of Impact Outcomes during the End Stage of Planet
  Formation*, ApJ 751, 56. arXiv:1109.4588.
- Asphaug, E. (2010), hit-and-run planetary collisions (as cited in Reufer et al.
  2012).
- Reufer, A., Meier, M. M. M., Benz, W., & Wieler, R. (2012), *A hit-and-run Giant
  Impact scenario*, Icarus 221, 296. arXiv:1207.5224.
- Asphaug, E. et al. (2018), *Signatures of hit and run collisions*. arXiv:1810.05817.
- Emsenhuber, A. & Asphaug, E. (2019), *Fate of the runner in hit-and-run collisions*.
  arXiv:1903.08904.
- Canup, R. M. (2012), *Forming a Moon with an Earth-like composition via a giant
  impact*, Science 338, 1052.
- Lock, S. J. & Stewart, S. T. (2017), *The origin of the Moon within a terrestrial
  synestia*. arXiv:1702.02364.
- Young, E. D. et al. (2016), *Oxygen isotopic evidence for vigorous mixing during the
  Moon-forming giant impact*, Science 351, 493.
- Herwartz, D. et al. (2014), *Identification of the giant impactor Theia in lunar
  rocks*, Science 344, 1146.
- Brisecom / LAIA, *Meteoectasis: A Terminological Framework for Total Impact-Induced
  Assimilation and Dilatation in Planetary Accretion* (WP 21),
  <https://laia.brisecom.org/whitepapers/meteoectasis-impact-induced-assimilation/>.

## Note on references

The scaling-law and outcome-regime references are the standard works on the topic;
the worked-case numbers in §4 are order-of-magnitude estimates made here, not values
taken from a specific simulation. Before submission to a planetary-science venue, the
numeric estimates should be recomputed from the cited scaling laws with stated
parameters, and the reference list completed with DOIs for each item.
