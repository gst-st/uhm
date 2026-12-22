---
title: Measuring Γ and testing predictions
description: An intervention protocol with partial identification, controls against circularity and separate tests on previously unseen records.
---

# Measuring Γ and testing predictions

Which prediction changes if we measure one more pair of channels? Start with a decision. If all states compatible with the current record predict the same outcome, we can test that outcome now. If they disagree, find a probe that separates them. A more precise fit of one representative can hide the ambiguity.

## A test that can fail {#confirmatory}

[Pr] Specify the allowed preparations, interventions, time unit, readout noise and target. Choose calibration, comparison methods, error margins, sample size, exclusion and stopping rules before opening the test records. Split by independent source, keeping repeated measurements of one source together.

1. **Known states.** Include pure states, mixtures, equal diagonals and [phase counterexamples](./reconstruction-identifiability#phase-counterexamples). Measure coverage of the reported uncertainty sets. Test whether an incompatible signal can be rejected.
2. **New interventions.** In [line tomography](./fano-fingerprint#measurement) infer intensities from seven slopes and predict the other fourteen. For a digital controller, randomize matched copies of a preparation between a predeclared intervention and a sham operation. Forecast the change in task outcome at a fixed lag from pre-intervention data and the assigned command.
3. **Independent scoring.** Compare paired prediction errors with raw-feature and alternative-state predictors using the same information and resource budget. For a dimensional claim compare smaller and larger models. For a claimed benefit of a specific sector, compare removal of equal capacity elsewhere. Report uncertainty, rejected observations and abstentions for every method.

### What a sensor measures {#канонические-наблюдаемые-индексы}

A Jacobian rank depends on the perturbations and tolerance. An order effect $f(g(x))-g(f(x))$ requires both compositions to be defined in a common output space. A connectivity score depends on the chosen graph. Treat these as candidate features [H]. Assigning an axis name to each feature leaves its relation to a matrix entry untested.

## How many samples before the command? {#phase-record}

[P] A clock advances by one step around four phases. Read either $1100$ or $1000$ cyclically from an unknown phase. The task is to choose the exact number of further steps modulo four to return to phase zero. Read before each advance, including the last one. For start $i$ and $n$ readings, issue $-(i+n)$ modulo four. Fix $n$ in advance. At most $e$ reported bits may be wrong, in arbitrary positions. No steps are lost or inserted.

[T] With $n$ readings write down the four possible words. Distinct starts require distinct final commands. Correction is possible precisely when the minimum Hamming distance exceeds $2e$. At smaller or equal distance split the disagreements into two sets of size at most $e$ to construct one corrupted record compatible with both starts. Above the bound at most one start is compatible.

| Readout | Shortest prefix separating all four phases without error | Minimum length for $e$ errors |
|---|---|---|
| $1100$ | $11,10,00,01$ | $4e+2$ |
| $1000$ | $100,000,001,010$ | $4e+3$ |

[T] Each complete turn contributes at least two disagreements per pair. The prefixes in the table add at least one. With one fewer reading, starts 0 and 1 for $1100$, or 1 and 2 for $1000$, differ exactly twice per turn and agree on the remaining prefix. Truncation gives the same obstruction at all shorter lengths. [Return theorem](/docs/core/foundations/common-history#return)

[Pr] With one error, try all starts and each single inversion as well as clean runs at lengths 5, 6 and 7. Use an independent phase register for scoring only. Log the received bits, command and actual final phase. If a controller succeeds on every short trial, check for a second timing signal, a reset revealing the start or additional observations. An extra signal changes the test.

### A check that counts ambiguous decisions {#ambiguous-records}

[T] At length six there are $4(1+6)=28$ start and error combinations per sensor. For $1000$ the four clean records are $100010$, $000100$, $001000$ and $010001$. Only the middle pair is within distance two. Their one-error neighbourhoods intersect in exactly $000000$ and $001100$. Each ambiguous record occurs twice. A controller that issues a command only when certain can therefore act on 24 of the 28 trials. For $1100$ it can act on all 28. These counts weight each trial once. They imply no probability of failure without a distribution on starts and errors.

## Does a stored record change who keeps running? {#memory-swap}

[P] Use the [two-device test](./introduction#objective) with full erasure of the source's output at each engagement. The separate counter $x$ starts at zero and persists. At readiness level $m$ the source keeps the connection if $x\le m$ and opens it otherwise. A completed cycle from level $i$ takes one contact and $i+1$ recovery steps. It increments $x$ once per connected threshold in the integer interval $[2,i+1]$. The [local recording rule](/docs/core/foundations/continuation-goal#switch) specifies how these increments arise.

[T] Prepare two copies and check their logs before the decision. Both reach level 4 in $2+3+4+5=14$ steps. The sequences below include the initial value.

| Connected thresholds | Counter at readiness levels 0 through 4 | Immediate output at level 4 before exchange | After exchanging counters |
|---|---|---|---|
| 2 and 3 | $0,0,1,3,5$ | 5 | 0 |
| 3 and 4 | $0,0,0,1,3$ | 0 | 5 |

[Pr] Save both preparations before contact. On all copies connect the same sensors from now on. Give each a fresh receiver with threshold 5. Compare untouched copies, copies with the counter read and written back unchanged, and copies with only the counters exchanged. Also set $x=4$ on a control copy. It must retain the connection and give output zero. Record the output immediately and test the ability of each labelled device to [answer a new input](/docs/core/foundations/continuation-goal#signal) on separate copies.

Changing the sensors alone must leave the immediate choice intact. Changing only the counter must reverse both choices. If the unchanged write has an effect, the operation itself needs checking before attributing the effect to the value. If a run with output 5 has no receiver attached, it demonstrates arrest of the source alone.

[Proof of the exchange and its limits](/docs/core/foundations/continuation-goal#proof) · [How many future delays remain possible?](./non-markovian#hidden-counter)

## Reconstructing a set of states {#алгоритм-pi-bio}

[D] For a calibrated linear observation law let $M_a(\Gamma)=\operatorname{Tr}(H_a\Gamma)$ and let $C\succ0$ be the covariance of the observed vector $y$. With an orthonormal real basis $B_j$ of the traceless Hermitian space write

$$
\Gamma(q)=I/7+\sum_{j=1}^{48}q_jB_j,\quad
A_{aj}=\operatorname{Tr}(H_a B_j),\quad
b_a=\operatorname{Tr}(H_a)/7.
$$

1. Apply $C^{-1/2}$ to $A$ and $y-b$. Publish rank and the least gain over unit directions, zero for a nontrivial kernel. Check [global identification](./reconstruction-identifiability#linear-frame) separately from numerical conditioning.
2. Minimize $d(q)=\|C^{-1/2}(Aq+b-y)\|_2$ subject to $\Gamma(q)\succeq0$. Report the solver, tolerances, primal and dual bounds. A failed computation leaves feasibility unresolved.
3. Retain every feasible state with $d(q)\le\varepsilon$. Under exactly Gaussian errors with fixed known calibration, $\varepsilon^2$ can be the desired coverage quantile of $\chi^2_m$ for $m$ observed coordinates, because the residual at the true state is a whitened noise vector. Estimated calibration, dependence and informative missingness require their own coverage analysis.
4. Report an empty set as incompatibility at the chosen tolerance. Otherwise bound each target over the set. If both answers are possible, record an undetermined verdict. For nonlinear targets certify the bounds or state that the computation was inconclusive.

[T] For two states with predicted readings $u,v$ and errors in Euclidean balls of radius $\varepsilon$ after whitening, a single probe guarantees separation iff $\|u-v\|_2>2\varepsilon$. Necessity follows from the shared midpoint when the balls touch or overlap. Sufficiency follows from the triangle inequality. For two compact sets of possible predictions minimize this distance across opposite verdicts. For irreversible probes include the cost to the source in [the action choice](./sensorimotor#selection).

## Biological observations {#протокол-pi-bio}

[Pr] $\pi_{\mathrm{bio}}$ denotes a proposed reconstruction procedure. Each mapping from physiological signals to a matrix entry is an empirical hypothesis. A seven-axis output fixes a modelling convention. It does not establish a biological dimension or identify experience.

### 1. Populations {#шаг-1-диагональ}

One candidate encoder normalizes nonnegative reference scores $S_k$ by $w_kS_k/\sum_jw_jS_j$ with positive weights and positive denominator. For heterogeneous units publish the reference population, percentile convention, handling of ties and weights. This assigns a diagonal. Setting every other entry to zero would impose $\Phi=0$ by construction.

### 2. Magnitudes {#шаг-2-когерентности}

Cross-frequency coupling may be tested as a predictor of $|\Gamma_{ij}|$. Specify the statistic, reference and noise law for each pair. The inequalities $|\Gamma_{ij}|^2\le\Gamma_{ii}\Gamma_{jj}$ follow from positivity. They cannot certify the full matrix. A three-axis block with diagonal $1/3$ and all off-diagonal entries $-1/4$ satisfies every pair bound but has eigenvalue $-1/6$ along the constant vector.

### 3. Signed phases {#шаг-3-фазы}

For phase locking keep the complex mean $\langle e^{\mathrm i(\phi_i-\phi_j)}\rangle$, its orientation and reference. Across frequencies specify the harmonic combination. A vanishing mean has no phase. A modulus or $\mathrm{Gap}_{ij}=|\sin\arg\Gamma_{ij}|$ leaves multiple branches. Never fill missing phases from behaviour.

### 4. Decision {#шаг-4-mle}

Use the [linear estimator](#алгоритм-pi-bio) only when the calibrated law permits it. For nonlinear features validate their joint likelihood separately. With $P=\operatorname{Tr}\Gamma^2$, $d=\sum_i\Gamma_{ii}^2$, $R=1/(7P)$ and $\Phi=P/d-1$, the [declared predicate](/docs/reference/mathematical-kernel#thresholds) requires

$$
P>2/7,\qquad R\ge1/3,\qquad \Phi\ge1,\qquad D_{\mathrm{diff}}\ge2.
$$

Differentiation requires its own declared register. If that measurement is missing and all other tests pass, the verdict remains undetermined. Substitution of a seven-axis proxy defines a different test.

### 5. Comparison with PCI {#pci-связь}

Use the perturbational complexity index as a separately computed comparator. The cut $\mathrm{PCI}_{\max}>0.31$ belongs to a specific measurement and benchmark protocol. It gives no conversion into purity. Measurements sharing EEG data may have correlated errors. [Casali et al.](https://pubmed.ncbi.nlm.nih.gov/23946194/) · [Casarotto et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC5132045/)

## Controls against circularity {#substitution-position}

[T] Take $\Gamma=I/7+x(J-I)$ with $J$ all ones and $0\le x\le 1/7$. Its eigenvalues are $1/7+6x$ and $1/7-x$ (six times), hence $P=1/7+42x^2$. For data at $x=0$, consider the loss

$$
420x^2+\lambda_2\max(0,2/7-P).
$$

For $\lambda_2>10$ the loss decreases up to $P=2/7$ and increases thereafter. The penalty alone has moved a subthreshold measurement to the boundary.

- **SUB-1** Freeze the encoder on independent waking records.
- **SUB-2** Set the viability penalty $\lambda_2$ and dynamics penalty $\lambda_1$ to zero in confirmation.
- **SUB-3** Exclude reports, behaviour, reaction times and PCI from the predictor. Require independent phase calibration.
- **SUB-4** Freeze predictions before disclosure, including difficult cases such as REM sleep when available.
- **SUB-5** Compare paired verdicts by Cohen’s $\kappa$, reporting the contingency table and participant-level uncertainty.
- **SUB-6** [H] For low PCI, independently classify spatial responses. Test $\Phi<1$ for local responses and $P>3/7$ for stereotyped global waves.

These controls address data reuse. They do not establish which changes to internal states are physically possible at fixed reports. [Kleiner and Hoel](https://arxiv.org/abs/2004.03541)

## Testing on new records {#replication-ready-tms-eeg}

[Pr] **Experiment II.1.** Require raw pulse-aligned TMS–EEG, timing, reference, processing code, independently adjudicated responses and every modality used by the encoder. Record versions and exclusions. A 300 ms window contains only 0.003 cycles at 0.01 Hz. A protocol requiring that band needs a separate long recording. A missing modality requires a registered partial model.

[H] At the independently defined boundary of response loss, estimate the population mean purity with calibration and participant-level uncertainty. In one proposed equivalence test require the entire 98% confidence interval strictly inside $2/7\pm0.05$. An interval wholly beyond $2/7\pm0.10$ on either side rejects the broader tolerance. Intermediate results are inconclusive. Loss of response alone cannot establish absence of experience.

### Predictions under the frozen model {#тестируемые-предсказания-p8}

[H] P8.1 and P8.2 place waking purity above $2/7$ and deep sleep purity below it. P8.3 proposes a positive rank association between PCI and $\Phi$. P8.4 concerns concordance. P8.5 links independently assessed profiles to selected phase gaps. P8.6 concerns a scaling exponent of a specific effective model. Specify population summaries and multiplicity control before testing. [Calibration](/docs/consciousness/empirical/calibration)

For P8.4 include all possible assignments to undetermined verdicts when bounding $\kappa$. Carry this ambiguity into participant-level intervals. A proposed rule requires the entire interval at or above $0.8$ for support, or strictly below $0.4$ for rejection. Crossing a boundary or an undefined coefficient leaves the test inconclusive.

### Stress classification {#stress-test}

[Pr] In experiment IV.1 independent judges code previously unseen stressors with seven binary tags and an explicit “outside the scheme” option. Record multiple tags, agreement per tag, residual rate and transfer to held-out domains. Compare with other dictionaries under the same rules. High agreement within a forced vocabulary cannot establish its completeness.

## What does failure rule out? {#граница-валидации}

1. An algebraic contradiction in a known preparation calls for a check of the implementation and premises.
2. A failed held-out prediction challenges the specified encoder, calibration and decision rule as a package. It rarely identifies a single culprit.
3. A failed scaling or relaxation prediction tests the particular effective dynamics. Agreement on a substrate without independent evidence of experience still leaves its phenomenal interpretation open.
