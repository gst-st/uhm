---
sidebar_position: 3
title: "03 · Anchors and estimation"
description: "How a real GammaEstimate is produced from evidence. The full 28-item self-audit instrument reproduced, the scoring model that maps responses to a coherence matrix (populations, magnitudes, and the honest phase-blindness), the measurement-bridge mathematics for the neural/physiological path with the PCI verdict comparison, and the oracle protocol — each with its estimator, its uncertainty model, and its declared loss."
---

# 03 · Anchors and estimation

> *The kernel is only as honest as the estimate it is fed. This document specifies the three estimators exactly — what each can see, what it is blind to, and how much to trust it — so that the anchor tag the kernel carries is backed by real mathematics, not a label.*

## §1. The estimation problem, restated {#задача}

An estimator turns evidence $e$ into a `GammaEstimate` — a state `gamma`, a covariance `cov`, an `anchor` tag. The three anchor classes differ in the evidence they use and, crucially, in **which sectors of Γ they can resolve**:

| Anchor | Resolves populations | Resolves coherence magnitudes | Resolves phases (Gap) | `cov` available |
|---|---|---|---|---|
| I — measured | yes | yes | partially (needs time-resolved signals) | yes |
| II — autoephemeris | yes | yes | **no** (a questionnaire is phase-blind) | via test-retest |
| III — oracle | — | — | — | none (not an estimate) |

This table is the honest core: the self-audit gives a good diagonal and good coherence *magnitudes*, but it cannot give phases, so the Gap map from Anchor II is not reported as measured. The kernel's chart-type guardrail ([02 §4](/docs/applied/console/kernel#гардрейлы)) enforces exactly this.

## §2. Anchor II — the self-audit instrument, in full {#инструмент}

The instrument is the **28-cell self-audit** `[Pr]` structured directly on the 7 populations and 21 pairwise channels of $\Gamma$ ([coherence matrix](/docs/core/dynamics/coherence-matrix), [empirical programme](/docs/consciousness/empirical/overview)). Each item is rated $0$–$3$ (almost never / sometimes / often / almost always); first responses are better data than considered ones.

**The seven population items (diagonal).**

| Axis | Item |
|---|---|
| A | I notice fine distinctions — in sensations, words, situations. |
| S | My life holds stable forms: roles, routines, orders that persist. |
| D | There is movement: processes in my life start, develop, complete. |
| L | My views assemble into a consistent whole. |
| E | My inner states are vivid and distinctly felt. |
| O | I feel a source of strength not dependent on circumstances. |
| U | My experience gathers into one whole, not fragments. |

**The twenty-one coherence items (off-diagonal), by canonical name.**

| Cell | Name | Item |
|---|---|---|
| AS | Morphogenesis | What I distinguish crystallises into stable forms — habits, works, concepts. |
| AD | Actualization | Noticing something, I set it moving: distinctions become processes. |
| AL | Predication | I can render my distinctions in precise words and judgements. |
| AE | Apperception | What I perceive genuinely touches me; it enters my inner world. |
| AO | Spontaneity | New distinctions arise in me of themselves, unprompted. |
| AU | Differentiation | I see differences without losing the sense of the whole. |
| SD | Persistence | My forms survive change: structure holds through process. |
| SL | Nomos | My structures are not arbitrary; I see why they must be as they are. |
| SE | Representation | I hold a clear inner image of the structures of my life. |
| SO | Archetype | My stable forms feel rooted in something deeper than convenience. |
| SU | Symmetry | The parts of my life mirror one order; structure expresses wholeness. |
| DL | Regulation | My processes are governed: I can correct course by understanding. |
| DE | Affection | What happens moves me: process reaches feeling. |
| DO | Genesis | My activity springs from the source, not from pressure. |
| DU | Teleology | My changes are directed: movement serves the whole. |
| LE | Evidence | What I understand I also inwardly see: thought carries lived certainty. |
| LO | Grounding | My reasoning stands on ground; it is fed by the primary, not by air. |
| LU | Consistency | Taken whole, I do not contradict myself. |
| EO | Immanence | In the depth of inner experience I meet the source itself. |
| EU | Synthesis | My experiences integrate into the whole of who I am. |
| OU | Completeness | Source and whole coincide: nothing essential is left outside. |

Total time about seven minutes. For teams and organisations the same geometry is used with institutional items (the [σ-audit](/docs/applied/coherence-cybernetics/measurement#измерение-напряжений)).

## §3. Anchor II — the scoring model {#скоринг}

[Pr] The 28 ratings $r_i,r_{ij}\in\{0,1,2,3\}$ define a proposed scoring rule. Check its repeatability and its ability to predict independent criteria in [V0-VAL](/docs/applied/console/roadmap-validation#v0). Freeze the rule before testing.

[D] With smoothing $\alpha=0.5$ and a provisional scale $\beta=0.55$, set

$$
p_i=\frac{r_i+\alpha}{\sum_j(r_j+\alpha)},\qquad
m_{ij}=\beta\sqrt{r_{ij}/3}\sqrt{p_i p_j}.
$$

The populations sum to one and $m_{ij}^2\le p_i p_j$. These pairwise checks alone do not imply positivity of the full matrix. The questionnaire contains no phase measurements. A real completion with zero phases is one modelling choice. If it needs [projection](/docs/applied/console/kernel#представление), retain the original scores alongside the correction. Never report imputed phases as observations.

**A calibration trap [T].** If every answer equals $r$, the real completion has $p_i=1/7$ and off-diagonal entries $c/7$ with $c=\beta\sqrt{r/3}$. Its eigenvalues are $(1+6c)/7$ and $(1-c)/7$ with multiplicity six for the latter. Thus $P=(1+6c^2)/7$, $R=1/(1+6c^2)$ and $\Phi=6c^2$.

| Common answer | $P$ rounded | $\Phi$ |
|---|---|---|
| 0 | 0.143 | 0 |
| 1 | 0.229 | 0.605 |
| 2 | 0.316 | 1.210 |
| 3 | 0.402 | 1.815 |

For all threes, choosing $\beta\in(1/\sqrt6,1/\sqrt3]$ places purity inside $(2/7,3/7]$ by construction. This agreement cannot validate the threshold. At $\beta=1$ the very same responses give $P=1$. Use the table to test arithmetic. Any claim about well-being requires independent outcomes.

[Pr] Estimate repeatability from repeated sessions, retaining dependence among items. Carry the scoring version, missing inputs and any projection into the uncertainty analysis. Test–retest variability measures variation of reports under the protocol. It does not establish a physical error model for $\Gamma$.

## §4. Anchor I — the measurement bridge {#измерение}

The empirical measurement bridge `[Pr]` builds on the corpus's [seven-channel embedding](/docs/applied/coherence-cybernetics/measurement#измерение-напряжений) and [empirical programme](/docs/consciousness/empirical/overview). Evidence $e$ is time-resolved signal: EEG (consumer dry-EEG or research/clinical high-density EEG), wrist heart-rate variability (HRV), actigraphy, and light-exposure logging.

:::note Prospective proxy status [Pr]
Consumer **wrist-HRV**, actigraphy, and **dry-EEG** mappings onto $\widehat\Gamma$ are a **prospective empirical proxy `[Pr]`**, *not* a validated physical readout of $\Gamma$. Sensor noise covariances are physically measured, but the biological observation bridge $\pi_{\mathrm{bio}}$ linking peripheral/consumer signals to $\Gamma$ requires independent calibration and held-out validation (V1-VAL, [07 §3](/docs/applied/console/roadmap-validation#v1)) before any readout may be interpreted as an established physical measurement of the state.
:::

**Purity axis — the keystone.** $P$ is estimated from the reconstruction $\widehat\Gamma$ (EEG/HRV through $\pi_{\mathrm{bio}}$, parameters frozen on wakefulness, no viability penalty in the estimator), not converted from PCI. Where TMS-EEG PCI is available (clinical), it supplies an independent verdict to compare with — the concordance of $\mathrm{Cons}(\widehat\Gamma)$ with $\mathrm{PCI}_{\max} > 0.31$, Cohen's $\kappa$ ([P8.4](/docs/applied/coherence-cybernetics/measurement-protocol#тестируемые-предсказания-p8)) — never a scale anchor for $P$; where only consumer dry-EEG or wrist-HRV is available, $\widehat P$ is a prospective proxy `[Pr]` with wider bounds and no PCI comparison.

**Coherences from cross-channel structure.** The seven axes map to seven signal channels (the σ-audit assignment); the coherence magnitudes and — here, unlike Anchor II — candidate **phases** are estimated from the cross-spectral density between channels at the integration timescale. Time-resolved signals *can* carry phase, which is why the measured anchor is the prospective path toward resolving the Gap map that the questionnaire cannot.

**Chronobiology (`T-257 [H]`).** Under the [coupling-channel hypothesis T-257](/docs/applied/coherence-cybernetics/engineering-insights#карта-прозрачности) ([Status registry](/docs/reference/status-registry)), any claimed external entrainment requires an identifiable observation law and physical coupling model `[H]`. Light-exposure and sleep-timing logs feed the circadian/circalunar entrainment model as a testable physical bridge `[Pr]`; planetary/natal inputs lack any identified coupling model and are rejected at ingestion by the anchor-licence guardrail.

**Uncertainty.** `cov` comes from the estimator's signal error model (SNR, session length, sensor grade) — genuine signal-level covariance, paired with an explicit `[Pr]` bridge-validation flag until $\pi_{\mathrm{bio}}$ passes V1-VAL.

## §5. Anchor III — the oracle protocol {#оракул}

The **projective casting protocol `[I]`** is retained in full, with its epistemics stated: a draw is a **structured projective prompt**, not information about the world. Procedure: state the question in one sentence; draw one of the sixteen Hamming $H(7,4)$ signatures (or walk a three-step triadic chain from a random Fano line, e.g. *Meaning → Foundation → Action*); contemplate strictly inside the drawn frame for a fixed interval. The Console renders the frame and the contemplation scaffold, and stamps the output `anchor = ORACLE, std = null` — never a measurement, never a forecast. The value is the lens, and the lens is honest because its grammar matches the derived state space.

## §6. Fusion and the autoephemeris {#слияние}

[Pr] Before combining measurements, check that both estimate the same quantity in the same frame and interval. Inverse-variance weighting applies directly to uncorrelated unbiased scalar estimates with known positive variances. Shared data, systematic error and matrix constraints need a joint model. Until it is validated, show the two records separately. A prompt never enters this calculation.

[design] Four observations can trigger display of a time series. Their count cannot establish a bifurcation or identify a feedback law. Compare forecasts on later records with persistence of the last observation. A [hidden counter](/docs/applied/coherence-cybernetics/non-markovian#hidden-counter) can make even an exact visible history insufficient for a unique prediction.

**Where this leads.** [04 · The use-case catalogue](/docs/applied/console/use-cases) configures these estimators and the kernel into named product features across every domain the instrument serves.
