---
sidebar_position: 2
title: "Calibration: Coherences to Qualities"
description: "Prospective protocol sketch [Pr] for calibrating proposed relations between physical measurements and independently recorded qualities, pending definition and validation of π_bio."
slug: /consciousness/empirical/calibration
---

# Calibration: Coherences to Qualities

:::info Prospective protocol sketch [Pr]
This page is a **prospective protocol sketch [Pr]** pending an explicit definition and empirical validation of the biological encoder $\pi_{\mathrm{bio}}$ and its observation model. No participant data have been collected and no biological calibration has been validated.
:::

A candidate encoder maps recorded signals to an estimated state. A separate observation model relates that estimate to a participant’s report. Both the form and the parameters of those maps require evidence. The protocols below give examples of tests. Participant data are pending. [What a phenomenal difference requires](/docs/consciousness/foundations/phenomenal-distinction)

## Two calibrations, not one {#two-calibrations}

**1. Measurement calibration.** Fix the sensor configuration, encoding $\pi$ and noise model. Different encoders can agree on all calibration observations. For example, a diagonal measurement leaves every off-diagonal phase unconstrained. A separately calibrated interference probe can test a phase assignment. [Identifiability of the observation model](/docs/applied/coherence-cybernetics/reconstruction-identifiability)

**2. The phenomenal calibration** takes $\hat\Gamma$ to named qualities. It has two parts:

- **the metric map** $f$ from perceived dissimilarity to the Fubini–Study distance $d_{\mathrm{FS}}$. The [enriched Yoneda theorem](/docs/proofs/categorical/categorical-formalism#enriched-yoneda) [T] makes the quality space testable only after $f$ is fixed; with $f$ only assumed monotone, the test is ordinal and weaker;
- **the anchoring**: which ray or state label corresponds to a named quality (for example, red). Universal faithfulness of state encoders up to a finite frame group is withdrawn ([T-42a [✗]](/docs/proofs/categorical/uniqueness-theorem); [identifiability scope](/docs/consciousness/foundations/two-aspect-monism#faithful-g2-box)); observed marginals, spectra, and moduli generally have non-trivial fibres, so the correspondence between state coordinates and quality names must be measured and anchored empirically rather than derived. Whether two subjects' quality spaces are related by an inversion stays open ([relational identity](/docs/consciousness/foundations/two-aspect-monism#теорема-реляционная-определённость)).

Fit each map on separately labelled data, then test its predictions on new observations. The result measures agreement with the specified labels.

## Observables and where they enter $\Gamma$ {#observables}

| Observable | Typical measure | Component of $\Gamma$ it bears on | Source | Status of the mapping |
|---|---|---|---|---|
| Presence or absence reported | Immediate or delayed answer | Compare with $\mathrm{Cons}(\hat\Gamma)$ after prediction. Record missing answers separately. | [Controls](/docs/applied/coherence-cybernetics/measurement-protocol#substitution-position) | Comparison [Pr], phenomenal interpretation [I/H] |
| Intensity rating | magnitude estimation | spectrum $\lambda_i$ | [falsifiability, predictions 1, 3](/docs/reference/falsifiability#isospectral-discrimination) | open prediction [H] |
| Discrimination | $d'$, just-noticeable difference | $d_{\mathrm{FS}}$ between rays at fixed spectrum | [isospectral discrimination](/docs/reference/falsifiability#isospectral-discrimination) | open prediction [H] |
| Similarity judgement | pairwise dissimilarity matrix | $d_{\mathrm{FS}}$ through $f$ | [metric relations](/docs/reference/falsifiability#metric-relations); [enriched Yoneda](/docs/proofs/categorical/categorical-formalism#enriched-yoneda) | geometry [T]; identification of experiences with rays [I] |
| Metacognition | meta-$d'$, confidence calibration | reflection $R$, self-model quality $R_\varphi$ | [phenomenology map](/docs/consciousness/empirical/calibration#карта); [gate theorem T-252 [T]](/docs/proofs/categorical/formalization-phi#гейт-теорема) | bound [T]; correspondence [H] |
| Valence, arousal | rating scales, circumplex | hypothesized correspondence to $\mathrm{sign}(dP/d\tau)$, $\lvert dP/d\tau\rvert$; for a differentiable declared 30-feature readout, two trace identities bound the Jacobian rank by $\le 28$ (T-147 [T]) | [affective reports and purity change](/docs/consciousness/phenomenology/emotional-taxonomy#базовые-координаты); [T-147](/docs/proofs/consciousness/operational-closure#t-147) | rank bound [T]; affect bridge [H]/[I] |
| EEG spectral power | band power | populations $\gamma_{kk}$ | [Step 1](/docs/applied/coherence-cybernetics/measurement-protocol#шаг-1-диагональ) | [H] (C31) |
| Cross-frequency coupling | phase–amplitude coupling | moduli $\lvert\gamma_{ij}\rvert$ | [Step 2](/docs/applied/coherence-cybernetics/measurement-protocol#шаг-2-когерентности) | [H] (C31) |
| Phase locking | complex phase-locking values | phases, hence Fano holonomies $H_p$ | [Step 3](/docs/applied/coherence-cybernetics/measurement-protocol#шаг-3-фазы); SUB-3 | [H] |
| TMS-evoked complexity | $\mathrm{PCI}_{\max}$ | Separately calculated comparator $\mathrm{PCI}_{\max}>0.31$. Shared EEG inputs may correlate errors. | [Step 5](/docs/applied/coherence-cybernetics/measurement-protocol#pci-связь) | Concordance [Pr] |
| fMRI slow components | number of independent slow features | opacity rank of the Gap operator | [F-ISF](/docs/reference/falsifiability#f-isf-isf-компоненты-в-фмрт) | [H] |

If the encoder uses percentiles, publish the reference population and freeze the transformation before evaluation. Compare with predictors using the raw signals under the [same information and resource constraints](/docs/applied/coherence-cybernetics/measurement-protocol#confirmatory).

## From a report to a discriminating test {#карта}

A participant reports a richer field of experience. Before measuring anything, distinguish the variety of the report, the diversity of a sensor signal and the spectrum of a fitted state. For each preparation collect a first-person rating, a forced choice between alternatives and a separate sensor record. Keep the rating out of the state estimator. Randomize question order and repeat with a matched delay. If the effect follows the question or the delay, the [report and memory model](./practice-and-report) is a competing explanation. To test an external cause of an unusual experience, independently conceal and randomize the putative stimulus. A report alone cannot identify its cause.

**[T] A counterexample to reading purity from entropy.** For spectra $x=(1,1,1,1,0,0,0)/4$ and $y=(6,1,1,1,1,1,1)/12$,

$$
S(x)=\log4<\tfrac12\log24=S(y),\qquad P(x)=1/4<2/7<7/24=P(y).
$$

Both quantities increase. For a doubly stochastic mixing of a spectrum, Jensen's inequality applied row by row to $-x\log x$ and $x^2$, followed by the column sums, guarantees nondecreasing entropy and nonincreasing purity. This hypothesis must itself be tested. No such inequality supplies a calibration between signal complexity and a reported experience.

## The design rule: prediction data and inference data {#design-rule}

Keep signals used in $\hat\Gamma$ separate from the reports and behaviour used to evaluate it. Fitting the encoder to reports can raise agreement on the same sessions without improving prediction on new participants. The [control protocol](/docs/applied/coherence-cybernetics/measurement-protocol#substitution-position) gives a further counterexample. A sufficiently strong penalty for low purity moves even a central estimate to the boundary $P=2/7$.

[Pr] Fit $\theta$ on independent waking records. Set $\lambda_1=\lambda_2=0$ in confirmation and calibrate phases independently. Keep reports, behaviour, reaction times and PCI out of the encoder. Freeze predictions before opening comparison data. Specify the population, condition summaries, uncertainty and treatment of missing measurements in advance. Here $D_{\mathrm{nat}}$ denotes the proposed domain of adult sleep, wakefulness and specified anaesthesia conditions.

## Protocols {#protocols}

### K1. Threshold concordance — existing protocol {#k1-threshold}

**Claim.** In $D_{\mathrm{nat}}$, $P(\hat\Gamma_{\mathrm{wake}}) > 2/7$ (P8.1) and $P(\hat\Gamma_{\mathrm{NREM3}}) < 2/7$ (P8.2), and the verdict $\mathrm{Cons}(\hat\Gamma)$ agrees with $\mathrm{PCI}_{\max} > 0.31$ on the same sessions (P8.4 in concordance form, SUB-5) — [table of P8 predictions](/docs/applied/coherence-cybernetics/measurement-protocol#тестируемые-предсказания-p8).

[Pr] Separate REM sleep and ketamine sessions from the waking calibration set. Check eligibility and the availability of the required signals before including any session. A missing report during a trial and a later account of the trial are distinct observations.

As a sample-size illustration, suppose all 14 independent participants agree with the comparator and share one concordance probability. The exact one-sided 95% lower limit for that probability is $0.05^{1/14}\approx0.807$. With eight out of eight it is about $0.688$. Combining conditions requires the common-rate assumption. These are bounds on raw agreement.

For SUB-5 report the full contingency table. Bound Cohen’s $\kappa$ over all assignments to undetermined verdicts and carry this uncertainty into participant-level intervals. The [proposed decision rule](/docs/applied/coherence-cybernetics/measurement-protocol#тестируемые-предсказания-p8) supports concordance only if the entire interval lies at or above $0.8$ and rejects it only if the entire interval lies below $0.4$. An undefined coefficient or any other interval leaves the result inconclusive.

### K2. The two exits — existing protocol {#k2-two-exits}

[H] For $\mathrm{PCI}_{\max}\le0.31$ classify spatial responses independently. SUB-6 predicts $\hat\Phi<1$ for local responses and $\hat P>3/7$ for stereotyped global waves. The two inequalities can hold together and neither follows from low PCI alone.

### K3. Metric calibration of quality space — proposed here [Pr] {#k3-metric}

**Claim under test.** Perceived dissimilarities are a monotone function of $d_{\mathrm{FS}}$ between the rays assigned by a declared quality-ray readout ([prediction 4](/docs/reference/falsifiability#metric-relations)).

**Protocol.** (1) A stimulus set of $m$ items in one modality; full pairwise dissimilarity ratings from each subject, twice (test–retest). (2) In the same sessions, reconstruct per-stimulus $\hat\Gamma$ (and, where an extended experiential register $\mathcal{H}_E$ is declared, the reduced state $\hat\rho_E$) from $\pi_{\mathrm{bio}}$ with frozen $\theta$, together with a predeclared normalized stimulus-to-ray map $s \mapsto [\lvert q(s)\rangle] \in \mathbb{CP}^{n-1}$ (distinct from the mutually orthogonal eigenrays of any single matrix, whose pairwise Fubini–Study distances are trivially $\pi/2$ and which are non-unique at spectral degeneracy; if the readout yields mixed states, predeclare a mixed-state metric such as the Bures distance instead of substituting eigenrays). (3) Fit a monotone $f$ on a random half of the stimuli; predict the ordering of dissimilarities among the held-out half from the declared state distance alone.

[Pr] Possible decision thresholds are a Spearman correlation $\rho_S>0.6$, an inversion rate below 10% and MDS stress below $0.1$. Specify the pairs of distances to compare, handling of ties, embedding dimension, stress convention and uncertainty before testing.

The fitted function $f$ converts reported dissimilarities to distances for the [metric test](./structure#realisability). A rank correlation can assess the order alone. It cannot calibrate distances in radians.

**Limit.** Step (2) requires a validated biological encoder $\pi_{\mathrm{bio}}$ and an explicit stimulus-to-ray (or mixed-state) readout; until both are defined and calibrated, only the behavioural half — whether similarity data admit a complex-projective geometry at all — can be run, and it belongs to the [structure page](./structure).

### K4. Can intensity and quality vary separately? {#k4-dissociation}

[T] A native $7\times7$ state with simple spectrum has seven eigenvalues with six independent parameters. Its unitary orbit has 42 real dimensions ([T-300](/docs/consciousness/phenomenology/qualia-structure#теорема-пространство-качества)). Unitary conjugation preserves $P$ and $R$. The interpretation of those dimensions motivates two [separate tests](/docs/reference/falsifiability#isospectral-discrimination).

- [H] Match spectra within a prespecified tolerance and choose preparations with resolvably different spectral projectors. Predict a difference in reported quality at equivalent reported intensity. Specify the intensity equivalence margin independently of the quality contrast.
- [H] Fix a normalized $\rho_E$ on a [declared extension](/docs/core/structure/dimension-e#rho-e-7d-42d) and vary the complementary context. Predict which report changes even though $D_{\mathrm{diff}}=\exp S_{vN}(\rho_E)$ is fixed. The alternative seven-dimensional proxy does not supply this extension.

### K5. Affect calibration — proposed here [Pr] {#k5-affect}

**Claim under test.** A proposed empirical bridge [H]/[I] maps rated valence to $\mathrm{sign}(dP/d\tau)$ and arousal to $\lvert dP/d\tau\rvert$ ([affective reports and purity change](/docs/consciousness/phenomenology/emotional-taxonomy#базовые-координаты); purity flux $\dot P = 2\operatorname{Tr}(\Gamma\dot\Gamma)$ is purely dynamical and requires an independent outcome to test any hedonic reading, cf. [T-147 [T]](/docs/proofs/consciousness/operational-closure#t-147), where two trace identities bound the Jacobian rank of a differentiable declared 30-feature readout by $\le 28$ without establishing an emotion taxonomy).

**Proposed test.** Collect continuous valence and arousal ratings and estimate $d\hat P/d\tau$ independently with frozen $\theta$. Compare sign agreement for valence and the derivative with circular shifts within each participant. Specify zero handling, admissible shifts, the minimum excess agreement and the planned significance level ($0.01$ before multiplicity adjustment) in advance. This null requires exchangeability under the chosen shifts. An imprecise estimate cannot resolve a small effect.

### K6. Metacognition and the self-model — existing correspondence, sharpened [H] {#k6-metacognition}

The phenomenology map predicts that metacognitive sensitivity (meta-$d'$) tracks reflection $R$. The [gate theorem](/docs/proofs/categorical/formalization-phi#гейт-теорема) (T-252 [T]) gives the correspondence a form: any decision read through the self-model $\varphi$ loses at most $2\sqrt{3/7}\,\sqrt{P(1 - R_\varphi)}$ of accuracy. The testable consequence [H]: across sessions, the gap between first-order accuracy and metacognitive accuracy grows with $\sqrt{\hat P(1 - \hat R_\varphi)}$. A flat relation falsifies the correspondence, not the theorem.

### K7. Adaptation dynamics — existing criteria {#k7-adaptation}

Intensity follows $\mathcal{Q}(t) \sim \log(\lambda_{\max}(t)/\langle\lambda_{\max}\rangle_\tau)$ ([prediction 3](/docs/reference/falsifiability#adaptation-dynamics)): correlation above 0.7, slope in $[0.8, 1.2]$, adaptation period between 100 and 1000 ms. The falsifiability page lists it as "consistent" with the Weber–Fechner law; a law that many theories share does not discriminate between them, so a pass here corroborates little.

### K8. Regeneration and $E$-coherence — existing protocol, underpowered as written {#k8-regeneration}

Treat a correlation between an estimated $E$-coherence and a recovery rate as an empirical hypothesis. Freeze the estimator and the response window, estimate sample size for the smallest effect of interest and compare against a model using baseline physiology. Choosing $\kappa$ proportional to a coherence in a simulation imposes the model relation and cannot validate it in observations.

## Controls {#controls}

| Control | What it guards against | Source |
|---|---|---|
| $\theta$ frozen on wakefulness; no NREM, anaesthesia, REM or ketamine label in the fit | a verdict that reproduces its own training labels | SUB-1 |
| $\lambda_1=\lambda_2=0$ in confirmation | Dynamics and viability penalties imposing the expected result | SUB-2 |
| Independently calibrated phases and exclusion of reports, behaviour, reaction times and PCI | Reuse of comparison data in prediction | SUB-3 |
| Basis and encoder sensitivity: repeat the analysis under admissible axis permutations and alternative phase/encoder conventions | a result that is an artefact of an unidentifiable basis or encoder choice (universal finite-group faithfulness is withdrawn, T-42a [✗]) | [identifiability](/docs/applied/coherence-cybernetics/reconstruction-identifiability); [uniqueness scope](/docs/proofs/categorical/uniqueness-theorem) |
| Label-shuffle and circular-shift nulls | alignment produced by autocorrelation | standard |
| Test–retest of every behavioural matrix | an unstable ground truth | [Console V0-VAL](/docs/applied/console/roadmap-validation#v0) |
| Cross-anchor agreement (self-report against wearable on shared sectors) | two instruments estimating different objects | [Console V1-VAL](/docs/applied/console/roadmap-validation#v1) |
| Negative control: an unrelated exogenous time series or sham stimulus must not modulate $\hat P$ | a pipeline that finds spurious structure anywhere | standard |
| Blind raters for any behavioural scoring | expectation effects | [test E10](/docs/consciousness/subjects/ai-consciousness#тест-e10-ethical-threshold) |

## Statistics {#statistics}

- **Preregistration.** Before unblinding, register hypotheses, decision bounds, sample sizes, exclusions and the reference ensemble (SUB-4). Publish deviations and label additional analyses exploratory. This plan also applies to the [engineering tests](/docs/consciousness/subjects/ai-consciousness#agi-инженерные-тесты).
- **Power for correlations** (two-sided $\alpha = 0.05$, power 0.8, Fisher $z$): $r = 0.3$ needs $n = 85$; $r = 0.5$ needs $n = 29$; $r = 0.6$ needs $n = 20$.
- **Precision for concordance.** Plan for the full interval rule using the expected category frequencies, repeated sessions per participant and missingness. A sample-size calculation for raw agreement alone does not establish power for $\kappa$.
- **Dependent pairs.** A dissimilarity matrix over $m$ stimuli has $m(m-1)/2$ entries (4278 for 93 colours), but they are not independent: significance comes from permutation of stimulus labels (Mantel-type tests), not from the pair count.
- **Many channels.** Tests run over 21 channels or 7 lines form a pre-declared family, corrected by Holm or false-discovery-rate control.
- **Effect sizes.** Every result is reported with its effect size and confidence interval; paired designs use the Wilcoxon test, as the falsifiability page specifies.

## Falsification criteria {#falsification}

| Result | What it refutes | Level ([three-level system](/docs/applied/coherence-cybernetics/measurement-protocol#граница-валидации)) |
|---|---|---|
| Prespecified purity interval wholly at or below $2/7$ in waking or at or above $2/7$ in N3 with frozen $\theta$ | Corresponding directional prediction P8.1 or P8.2 for that encoder | Structural |
| Entire interval for $\kappa$ below $0.4$ after accounting for undetermined verdicts (SUB-5) | Concordance with the specified PCI comparator | Structural |
| Local low-complexity responses with $\hat\Phi \geq 1$, or global stereotyped ones with $\hat P \leq 3/7$ (SUB-6) | the two-exit reading [H] | local |
| Reproducibly different reports at identical model records, under the same protocol and beyond the specified noise allowance | [Sufficiency of the record](/docs/reference/falsifiability#refutation-criterion) jointly with the frozen encoder and report model | Catastrophic for that sufficiency claim |
| No monotone relation within the chosen tolerance between rated dissimilarity and $d_{\mathrm{FS}}$ (K3) | The calibrated metric prediction for the chosen map | Structural |
| $\hat\Gamma$ non-positive or irreproducible across sessions ([Prediction 21](/docs/applied/coherence-cybernetics/predictions#предсказание-21)) | the calibration $\pi_{\mathrm{bio}}$, not the formalism | local |

Agreement at one fitted point does not test transfer. A confirmatory failure counts against the preregistered prediction for its stated population, outcome and readout.

**Next:** [Structure →](./structure) · **Back:** [Overview](./overview)
