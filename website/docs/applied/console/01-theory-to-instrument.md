---
sidebar_position: 1
title: "01 · From theory to instrument"
description: What the coding theorem selects, when a state reduction is faithful and how to check each feature against its evidence.
---

# 01 · From theory to instrument

Two records produce the same chart. Must they also produce the same response to a new question? To answer, trace the chart to its input and test which differences were lost.

## §1. What the Console represents {#объект}

[D] In the selected model $\Gamma\in\mathcal D(\mathbb C^7)$ is Hermitian, positive semidefinite and of trace one. The populations $p_i=\gamma_{ii}$ contribute six independent coordinates. The 21 complex entries above the diagonal contribute 42 more. This counts coordinates of the model. How much of a person's state they can represent remains an empirical question.

The Console stores the axes in order $[A,S,D,L,E,O,U]$. In the [syndrome table](/docs/applied/coherence-cybernetics/syndrome-calculus#атом-верности) U precedes O. Assign each column by its label. Interchanging the two positions without transporting their addresses can change the result of decoding.

## §2. What the formal results allow {#теоремы}

**T-224 [T].** A binary code with disjoint radius-one balls covering the cube and more than two words has length $2^r-1$ with $r\ge3$. The minimum is seven. Length fifteen also works. Requiring every such code of the given length to be equivalent under permutation and translation singles out seven. [Proof and counterexample](/docs/applied/coherence-cybernetics/syndrome-calculus#t-224)

[design] Mapping a thresholded questionnaire to the nearest of 16 Hamming words is an additional choice. Without evidence that the responses encode a word with at most one error, the result labels the chart. It cannot identify a faulty response or a personality type.

**T-153 [D/C], T-153a [T/C], T-253 [T/C].** A [quantum readout](/docs/proofs/consciousness/substrate-closure#t-253) can recover a specified embedded seven-dimensional sector exactly. No linear CPTP readout into seven dimensions is injective on the entire state space of a higher-dimensional register. Access to the sector, calibration of classical observations and [closure under future commands](/docs/applied/coherence-cybernetics/sensorimotor#future-record) require separate checks.

**(T-256 [T]+[I]) Axis-subset orbits are finite and classified.** Under the finite Fano collineation group $\mathrm{GL}(3,2)$ ([Mathematical kernel](/docs/reference/mathematical-kernel), [Status registry](/docs/reference/status-registry)), nonempty subsets of the seven axes partition into **nine nonempty orbit types** `[T]`. Mapping legacy symbolic systems (astrology, I Ching, tarot) onto these subsets is an interpretation `[I]`. *Consequence:* the Console can *host* legacy charts as named sub-configurations with honest loss accounting — the interop feature of [04](/docs/applied/console/use-cases).

**(T-257 [H]) The coupling-channel hypothesis.** [Gap diagnostics](/docs/applied/coherence-cybernetics/engineering-insights#карта-прозрачности) and the [Status registry](/docs/reference/status-registry) frame rate modulation and viability gating as one admissible inter-holon control model rather than symbolic state-writing, while noting that any claimed external forcing (circadian/circalunar entrainment or ephemeris signals) requires an identifiable observation law and physical coupling model `[H]`. *Consequence:* the sensor layer accepts only physically modelled inputs (light, sleep timing, physiological signals), rejects planetary natal claims for lack of any identified observation bridge, and keeps the modulation horizon ([08](/docs/applied/console/hardware-horizon)) within an explicit biasing model rather than state-writing.

## §3. Link 3 — from object to observables {#наблюдаемые}

The [kernel](/docs/applied/console/kernel) specifies the following calculations and their additional inputs.

| Observable | Definition (from $\Gamma$) | Why computable / scope |
|---|---|---|
| Purity $P$ | $\operatorname{Tr}(\Gamma^2)$ | unitary-invariant matrix trace `[T]` |
| Reflection $R$ | $1/(7P)$ | unitary-invariant scalar function of $P$ `[D]` |
| Self-model quality $R_\varphi$ | $1 - \lVert\Gamma-\varphi(\Gamma)\rVert_F^2/\lVert\Gamma\rVert_F^2$ | closed form for linear anchor-mixing $\varphi_{\mathrm{lin}}$ (`T-249 [T]`) |
| Integration $\Phi$ | $(P - P_{\mathrm{diag}})/P_{\mathrm{diag}}$, $P_{\mathrm{diag}}=\sum_i\gamma_{ii}^2$ | fixed-frame ratio (`T-129 [D]/[T]`); no bipartitions in prime $d=7$ |
| Differentiation $D_{\mathrm{diff}}^{7D}$ | $1 + 6\,\mathrm{Coh}_E(\Gamma)$ | 7D native proxy `[D]` (spectral $\exp S_{vN}(\rho_E)$ requires extended $\mathcal H_E$) |
| Gap map | $\mathrm{Gap}(i,j) = \lvert\sin\theta_{ij}\rvert$ | fixed-frame phases of off-diagonal entries `[D]` |
| Mandalagram | $(p_i;\ \gamma_{ij})$ laid on the 7+21 chart | direct reshaping of $\Gamma$ `[D]` |
| Archetype | nearest $H(7,4)$ codeword of $\{p_i > \tau\}$ | syndrome decode to 16 Hamming codewords (`T-224 [T]`) |
| Mode | dominant term in chosen 3-part grouping of $\dot\Gamma$ | requires a trajectory increment and specified generator grouping `[D]` |
| Meaning | $P\cdot D_{\mathrm{diff}}^{7D}\cdot\Phi\cdot R_\varphi$ | chosen composite indicator `[D]` (not a unique canonical scalar) |
| Freedom | $\mathrm{Freedom}_V(\Gamma_*)=1+\dim\ker\operatorname{Hess}_{\Gamma_*}V$ | chosen Hessian score `[D]` for a supplied $C^2$ potential $V$ (`T-89 [T]` under Morse–Bott) |

An increment does not determine its decomposition into three terms. To report a dominant term the model must supply each contribution, the comparison rule and a test of their sum against the observed increment.

## §4. Link 4 — the estimation problem {#оценка}

The [three sources](/docs/applied/console/anchors) support different claims. A measured signal requires a frozen observation model, calibrated uncertainty and independent comparison. Repeated questionnaires measure variability of self-reports under the scoring rule. A prompt for reflection supplies no estimate of $\Gamma$.

[design] Store the source and unresolved coordinates with every estimate. If two compatible preparations yield different values of a requested output, return a bound covering both or mark the output unresolved.

## §5. Link 5 — the analytic pipeline {#конвейер}

1. Evaluate only the quantities whose model inputs and calibrated measurements are available.
2. Check the source, the unresolved coordinates and the [four formal margins](/docs/applied/coherence-cybernetics/definitions#тензор-напряжений) when applicable. Retain inconclusive results.
3. Apply the [domain model](/docs/applied/console/use-cases) within its validated scope.
4. Display the source, scoring version, assumptions and uncertainty next to the output.

## §6. Link 6 — from pipeline to product feature {#фича}

A chart of two people's separate self-reports allows comparison of those reports. Many joint states have the same marginals, so a claim about their interaction requires joint evidence. Likewise, a controller's telemetry can document a change of score. To connect it to safety, [test the scored decision](/docs/applied/coherence-cybernetics/applications#лестница-жизни).

## §7. The master traceability table {#трассируемость}

The single artifact that makes this suite a specification rather than a brochure: every product feature, traced to the theorem or definition it rests on. If a row's source is ever retracted, the feature falls with it — that is the discipline.

| Product feature | Rests on (source) | Corpus status | Spec doc |
|---|---|---|---|
| Seven-axis chart | Choice of labels [D] and minimum code length under T-224 | [D]/[T] | 02 |
| State readout (invariants) | definitions of $P,R,\Phi,D_{\mathrm{diff}}^{7D},R_\varphi$ (`T-129`, `T-249`) + thresholds | [T]/[D] | 02 |
| Mandalagram / bodygraph | 28-cell coherence chart (7 populations + 21 channels) | [D] | 02, 05 |
| Archetype & mode | 16 Hamming $H(7,4)$ codewords (`T-224 [T]`); chosen 3-part dynamical grouping `[D]` | [T]/[D] | 02 |
| Meaning & Freedom readout | Selected composite meaning indicator and Hessian score (`T-89`), with explicit potential/domain and empirical validation | [D]/[I]/[H] | 02 |
| Measured estimation | seven-channel embedding (`[Pr]`); verdict concordance with PCI ($\kappa$) | [Pr]/[C] | 03 |
| Self-audit estimation | 28-item calibrated self-audit (`[Pr]`) | [Pr]/[I] | 03 |
| Trajectory & forecast | transparency windows, bifurcations ([Gap diagnostics](/docs/applied/coherence-cybernetics/engineering-insights#карта-прозрачности)) | [H]/[C] | 03, 04 |
| Correction / practice | minimal-intervention protocol | [C]/[H] | 04 |
| Cooperation and relationship reflection | Typed joint-state data and independent outcomes; `T-77` is a pinching identity, not an empathy theorem | [D]/[H]; identity [T] | 04 |
| Alignment / knowing–doing gap | Observed commitments and actions; a phase proxy requires independent validation | [D]/[H] | 04 |
| Ethical protections and non-manipulation | Explicit normative context, consent and protection constraints; conditional preservation certificates | [I]/[D]; certificates [T] | 10 |
| Org diagnostics | 7-D org profile; structural overlap heuristics | [D]/[H] | 04 |
| Clinical (DOC/anaesthesia/meditation) | altered-states profiles; PCI verdict concordance | [C]/[Pr] | 04, 07 |
| AI introspection | Sector reduction (T-153, T-153a, T-253) and a separately tested link to behaviour | [D]/[C]/[T]/[H] | 04 |
| Symbolic interop | back-projection; 9 nonempty Fano collineation orbits (`T-256`) | [T]+[I] | 04 |
| Human "why/tasks" reading | archetype + Freedom (`T-89`) + $\Gamma^*(\tau)$; birth-refusal | [D]/[I] + refusal | 05 |
| Chronobiology anchor | external-coupling model (`T-257`) | [H]/[Pr] | 03, 08 |
| Modulation horizon | $\mathcal R$; correction; rate/gate model (`T-257`) | [speculative]/[H] | 08 |
| Every guardrail | orbit classification (`T-256`), channel hypothesis (`T-257`), and viability gate | [T]/[H]/[I] | 02, 10 |

**Where this leads.** The next document, [02 · The kernel](/docs/applied/console/kernel), turns §3's observables into exact algorithms and the internal API that every domain module calls.
