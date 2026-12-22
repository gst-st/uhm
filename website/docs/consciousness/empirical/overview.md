---
sidebar_position: 1
title: "The Empirical Programme: Four Tasks"
description: "How to test the state estimate, the geometry of reports and a proposed mechanism, and what each test leaves open about experience."
slug: /consciousness/empirical/overview
---

# The Empirical Programme: Four Tasks

The programme separates proofs within the declared matrix/category model from observations linking that model to a substrate and to reported experience. A model can be mathematically exact and empirically misidentified. The [typed kernel](/docs/reference/mathematical-kernel) and [reconstruction-identifiability conditions](/docs/applied/coherence-cybernetics/reconstruction-identifiability) define the relevant boundaries.

## Starting point {#starting-point}

Two-aspect monism is the interpretation **[I]** that physical and experiential descriptions refer to one underlying structure. It is not derived by existence of a topos, a density matrix or an adjunction.

For example, a density matrix specifies its purity and spectral projectors. To extract a subsystem by partial trace we must also specify a tensor factorisation. To predict an answer we need a measurement. Even the state $I/7$ has $\mathrm{Coh}_E=1/7$, so a strict lower bound above that value cannot follow from positivity and normalisation [✗, T-38a].

The same issue arises for a categorical description. The uniqueness of a reflector is relative to an inclusion. Yoneda determines an object from its full functor of relations in the chosen category. Neither result selects a numerical encoding of an episode or supplies a universal bit budget for recording it. A universal 138-bit bound [✗] does not follow. [Scope of T-213](/docs/proofs/categorical/fundamental-closures#t-213)

## Four tasks {#four-tasks}

| Task | Question | Evidence |
|---|---|---|
| Calibration | Which observations identify which state/model features? | Declared observation equations, identifiability, training/held-out data, uncertainty |
| Structure | Does a proposed geometry predict independent relations between reports? | Measured similarity/discrimination matrices and model comparisons |
| Mechanism | Can specified dynamics be implemented and its task bridge survive ablations? | State-preserving implementations plus independent functional tests |
| Phenomenal interpretation | Why identify the modelled structure with experience? | Explicit philosophical/empirical bridge, separated from the proved identities |

### Calibration {#task-calibration}

Specify $\pi_{\mathrm{bio}}$ or an artificial-substrate estimator, data distribution, reference frame, observables and latent equivalence classes. PSD and unit trace are admissibility conditions, not evidence of injectivity. Diagonals, magnitudes and pairwise absolute phase gaps can leave inequivalent states observationally indistinguishable. Fit with independently known targets; validate held-out predictions and report nonidentifiability rather than choosing a latent state silently.

A proposed quality space may use rays and the Fubini–Study metric, but neither the form of the experiential lift nor the assignment of a ray to “red” follows uniquely from CPTP compatibility. Semantic calibration must be tested independently. See [Calibration](./calibration).

### Structure {#task-structure}

A stipulated relational geometry has testable content once its metric, observations and admissible transformations are fixed. For a genuine metric space, the complete distance profile identifies a point; finite probes give controlled approximation only under stated covering hypotheses. This result does not prove that phenomenal qualities have no other properties, nor that the selected geometry is physically correct. Compare competing geometries before interpreting a successful fit. See [Structure](./structure) and [the categorical formalism](/docs/proofs/categorical/categorical-formalism#enriched-yoneda).

Canonical $\Phi=(P-Q)/Q$ depends on the matrix and frame, not on the site's topology $J$. Refining $J$ alone cannot force new coherence pairs or change that $\Phi$. A separately declared score summing over nested pair sets is nondecreasing because its summands are nonnegative **[T]**; this arithmetic must not be mistaken for a theorem linking topology refinement to experience. See [T-210](/docs/proofs/categorical/fundamental-closures#t-210).

### Mechanism {#task-engineering}

Specify channels or the nonlinear vector field, numerical model $M$, rates, gate, source terms and stability hypotheses. Fixed-input CPTP structure is different from a full state-dependent map. E-ablation, monitoring and self-reports are model/substrate hypotheses, not universal necessities from a scalar window. Test them with valid interventions, control ablations and independent targets. See [Engineering](./engineering).

### The hard problem and the bridge {#hard-problem}

A successful functional or geometric test corroborates its model at its tested scope. Calling the represented structure phenomenal is an additional interpretation **[I/H]**. This programme does not offer a mathematical solution to why structure is felt; it also proves no general impossibility of studying or internally representing that correspondence.

Lawvere's fixed-point theorem requires a weakly point-surjective evaluator $A\to B^A$. An internal map from states to reports need not enumerate even the available reporting rules. The universal prohibition on internal representation (T-214) [✗] lacks this premise. For a given instrument we can ask a narrower question. Which changes of state does its noise channel erase, and which can still change a report?

## Does a question retrieve a trace or write one? {#order-test}

**Prospective design.** A machine receives one of two equiprobable signals $m=0,1$. After a delay it receives the same two prompts in an independently randomized order $o=AB,BA$. A late query requests either the signal or the first prompt. Balance all eight combinations. Reveal the mapping to response keys only at the query. Hold out fresh trials and key assignments. The evaluator retains the source record for scoring. The machine cannot consult that archive.

| Sole surviving record at query time | Best signal accuracy | Best order accuracy |
|---|---|---|
| Signal alone, protected through both prompts | 1 | $1/2$ |
| First prompt alone, later writes blocked | $1/2$ | 1 |
| Both bits with independent readout | 1 | 1 |
| [Constant L2 proxy](../hierarchy/interiority-hierarchy#constant-encoder) | $1/2$ | $1/2$ |

[T] Each omitted bit is independent of the record, query and key assignment. A perfect decoder of the available bits attains the stated maxima. A fallible decoder can score lower. Above-chance performance on both questions rules out either pure one-source model under the stated information restrictions. It need not imply perfect storage of two bits. A device that switches which bit it stores across trials can also outperform chance on both.

A stronger prediction follows if the entire record is **one classical bit**. Each bit value determines a pair of guesses, one per possible query. At most two of the four equiprobable target pairs can match both guesses. Each other pair causes at least one mistake, so the sum of the two accuracies is at most $2-2/4=1.5$. Randomization independent of the targets merely averages deterministic bounds. Storing the signal alone attains equality. A sum above 1.5 would exclude this whole class of binary records given independent late queries and no other access.

The [checked exchange](/docs/core/foundations/first-bit#order) realizes the second row. Prepare $x$ with $x,Ax,Bx$ allowed and $ABx=BAx$ forbidden. Execute an attempt exactly when it preserves admissibility. The first command writes its own identity into the final state. Repeat the losing command to test persistence. Remove the restriction to recover the common endpoint. Verify the preparation separately and keep all intermediate readings outside the decision path.

[Pr] Include single prompts and matched silent intervals. Compare the effect of reversing order within each signal, and of changing the signal within each order. Keep raw replies, delays, omissions and invalid actions. Count only correct replies as successes on assigned trials. Before unblinding, register the allowed channels, trial counts, independent replication units, tolerances for leakage and simultaneous uncertainty intervals for both scores. An interval crossing the relevant bound leaves the comparison open. The [human report design](./practice-models#reports) has a different target. There the original experience has no external answer key.

## Scope of evidence {#non-claims}

Protocols proposed here have status **[Pr/H]** unless an explicit mathematical theorem is stated with its assumptions. A simulation of a formula checks code/model consistency; it is not independent evidence of a biological interpretation. A reconstructed threshold trained against the same behavioural threshold cannot validate that threshold. There is no universal clinical diagnosis, cognitive-depth ceiling or no-zombie conclusion from a static scalar.

These designs are prospective. A preregistration requires a dated, fixed plan available for comparison with what was run. A [published preregistered comparison](../comparative/consciousness-theories) supplies an example of that distinction. Its registration does not cover these proposals. The tables here give conditional predictions. No participant or agent scores are reported.

## Sources and dependencies {#sources}

| Source | Role |
|---|---|
| [Two-aspect monism](/docs/consciousness/foundations/two-aspect-monism) | Interpretive stance and limits of categorical claims |
| [Typed kernel](/docs/reference/mathematical-kernel) | State/channel/site/reflector distinctions |
| [Categorical formalism](/docs/proofs/categorical/categorical-formalism) | Conditional mathematical constructions |
| [Reconstruction identifiability](/docs/applied/coherence-cybernetics/reconstruction-identifiability) | Observation fibres and phase counterexamples |
| [Measurement protocol](/docs/applied/coherence-cybernetics/measurement-protocol) | Independently calibrated empirical reconstruction |
| [Canonical hierarchy](/docs/consciousness/hierarchy/interiority-hierarchy) | Four-gate capability definition and higher-order certificates |
| [CC predictions](/docs/applied/coherence-cybernetics/predictions) | Corrected status of depth and dynamical predictions |

Next: [Calibration](./calibration).
