---
sidebar_position: 4
title: "Frontier Ledger"
description: "Particle-physics hypotheses, their model inputs and observations that could distinguish them"
---

# Particle-physics hypotheses and possible tests

The operational network results establish covariance for specified link and matter actions. They leave the microscopic group, field spectrum and couplings open. Each row below therefore describes a **conditional field-model comparison**. A result can test its premise once the parameters, uncertainty and decision criterion have been fixed independently of the tested observation. [Network results](/docs/reference/network-results) · [Physical bridge premises](/docs/reference/premises).

| Observable | What the model must specify before the test | Independent observation |
|---|---|---|
| Muon magnetic anomaly $a_\mu$ | Select an SM hadronic calculation with uncertainties. A new-mediator alternative supplies its mass and muon coupling. | Compare the two calculated intervals with a withheld measurement of $a_\mu$. |
| Charged-lepton flavour violation | A model with only light massive neutrinos uses independently determined mixing and masses. A heavy-mediator alternative requires flavour couplings or effective-operator coefficients. | Predict branching fractions or a conversion rate for a specified nucleus. Compare with separate decay or conversion samples. |
| Lepton universality in $B$ decays | Fix the electron and muon Wilson coefficients, photon treatment and invariant-mass bin. The SM prediction includes lepton-mass and radiative effects. | Measure $R_K$ or $R_{K^*}$ in an unused sample or bin with the specified event definition. |
| Electron electric dipole moment | Specify CP-violating phases, interactions and masses, then calculate the dipole coefficient. Counting Higgs doublets leaves other possible sources of CP violation open. | Compare the predicted interval with an independent EDM measurement. |
| Neutrinoless double beta decay | For light Majorana exchange specify the masses, mixing, Majorana phases and nuclear matrix element. Phase cancellations affect the rate. | Compare a predicted half-life for a named isotope with an independent exposure. Sensitivity must reach the stated interval to exclude it. |
| Proton decay | Supply a baryon-number-violating operator, mediator mass, couplings, running and hadronic matrix elements. For dominant dimension-six exchange a partial lifetime scales as $M_X^4$ at fixed couplings. | Test the predicted channel ratio or partial lifetime with independent decay searches. |
| Dark-matter direct detection | A recoil model needs the species' local density, velocity distribution, mass and interaction with the target. A relic mass or axion fraction alone leaves the event rate undetermined. | Compare a predicted recoil spectrum with independent detector data after applying the specified response. |
| Higgs self-coupling | Fix the scalar potential, field normalization and electroweak inputs. A shift in the trilinear coupling also requires a separately fixed coefficient. | Compare the resulting double-Higgs rate or distribution with a withheld sample, accounting for other contributing couplings. |
| Neutrino mass ordering | Supply a mass model, for example $m_D$ and $M_R$ in a type-I seesaw, with parameters determined independently of the ordering test. | Compare the predicted sign of the atmospheric splitting, in a stated convention, with an independent oscillation spectrum. |
| Light sterile neutrinos | Specify additional singlet fields, mass splittings and active–sterile mixing. A count of three clock harmonics places no bound on gauge singlets. | Test the predicted baseline and energy dependence in an independent appearance or disappearance sample. |
| Extra gauge bosons | Choose the additional gauge sector, breaking scale, charges and widths. T-297 and T-329 concern a specified representation and its extension. | Test the resulting neutral dilepton or charged lepton–neutrino spectrum over a stated mass interval. |
| Charged Higgs boson | One electroweak doublet with the usual symmetry breaking leaves no physical charged scalar. An extension supplies the scalar spectrum and couplings. T-296 concerns the choice of field content. | Test a specified production rate times branching fraction for a charged scalar in a withheld sample. |

A value selected using a published signal or limit is a calibration for the next test. For example, a bound used to choose $M_X$ cannot independently validate the resulting lifetime. The field models and their inputs are discussed in [Neutrino masses](/docs/physics/particle-physics/neutrino-masses), [Proton decay](/docs/physics/particle-physics/proton-decay), [Dark matter](/docs/physics/cosmology-phys/dark-matter) and [Higgs sector](/docs/physics/particle-physics/higgs-sector).
## Which observations could select a physical model? {#toe-frontier-summary}

The following comparisons start with observables of the source. To claim a physical law, give an independent procedure that prepares the inputs, identifies the response and checks the predicted relation on other systems. The [network results](./network-results) give the mathematical implications.

| Question | Consequence within the model | What could break the proposed identification? |
|---|---|---|
| [Is there a common geometry?](../geometry/common-limit) | With reciprocal costs, probe agreement, controlled refinement errors and noncollapse the limiting distance is common and separates points. | After calibration on one path, ratios on held-out paths disagree, or distinct points collapse under refinement. A metric alone supplies neither causal cones nor a gravitational field equation. |
| [Is there a common time order?](../core/foundations/local-arrows) | On a finite collection of recorded precedence constraints a consistent strict ordering exists exactly in the absence of directed cycles. | A cycle of independently matched events excludes that order. Several linear orders can fit the same records. |
| [How strong can correlations be?](../core/foundations/bell-limit#bound) | For the specified response and replay law $S^2\le 8+2g/D$. A common right sequence response gives the sharp bound $2\sqrt2$. | A score exceeding the bound with independently measured gap and uncertainty rejects the joint model. Single-event no-signalling alone allows $4$. |
| [What is transported?](../core/foundations/from-action-to-physics#matter) | A conserved additive reading constrains the total before and after local replacements. | An unbalanced registered event calls for a boundary flux check. Conservation alone leaves masses, charges and particle species undetermined. |
| [What does a field calculation test?](../physics/overview) | With representations, action, scale and state supplied one can compare spectra and responses. | Fix those inputs without using the target. A failed spectral test rules out that assignment within its errors. A successful fit leaves rival assignments open. |
| [Can all 35 triple weights be recovered under noise?](../proofs/gap/triple-stability#noise) | Positive seven-site populations ($Nw=\mathbf{1}$), known rate, and the 21-setting pair-depletion protocol (`Triple*.lean`). | Covariance noise above the sharp multiplier or violations of the ordered-field two-shot ceiling ($11/800$) rule out the stated weight assignment. |

**A common source of ambiguity.** Suppose one observable fixes only a product $gL$. Replacing $(g,L)$ by $(ag,L/a)$ for $a>0$ preserves every repetition of that measurement. A second observable proportional to $g^2L$ with independently known proportionality separates the alternatives when $gL\ne0$. A measurement of $(gL)^2$ adds no such information. Apply this check before counting two successful fits as independent predictions.

## How the assumptions depend on each other {#stratified-ontology}

**Operational source.** Actions, records, admissible preparations and wiring determine what can be distinguished. The [command counterexample](../core/foundations/common-history#outcome) prevents identifying a mathematical operation with an available physical intervention.

**State representation.** Choosing $D_7$ supplies complex positive trace-one matrices. A labelled frame, Fano incidence and an oriented multiplication are further choices. A theorem about the stabilizer of a chosen multiplication uses that structure. The dimension of a density matrix alone cannot select it.

**Matter and geometry.** A Clifford action on matter, a spinor identification, a field algebra, a regulator, boundary conditions and a rule for measuring spacetime are separate [inputs](./premises). A calculation with a four-dimensional background or a four-dimensional triangulation already fixes a dimension. To derive it one needs a selection argument over alternatives. To infer gravitational dynamics one needs a law for the response to independently varied sources.

**Closure test.** If two realizations agree on all stipulated data but disagree on the target, the target is underdetermined. Identify an intervention that separates them or narrow the claim to the invariant shared by both. This test applies equally to a proposed vacuum energy, a particle spectrum and an interpretation of a record as experience.
