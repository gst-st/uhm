---
sidebar_position: 7
title: "07 · Roadmap and validation"
description: Independent checks for the proposed questionnaire, sensor model, group analysis and prediction of task outcomes.
---

# 07 · Roadmap and validation

> *Start with what can be validated now, and let every next layer be earned by evidence rather than ambition. Each stage ships a product and runs a study; the study is what licenses the next stage's claims.*

## §1. Principle: crawl by validatability {#принцип}

The sequence is ordered by *(validatable now × market pull × build cost)*, not by ambition. A layer is not promoted from `[design]`/`[research]` to confirmed until its validation protocol passes. This discipline is the difference between an instrument and a horoscope with a nicer UI, and it is also the fundraising story: each stage de-risks the next with data.

## §2. V0 — Crawl: the self-audit instrument {#v0}

[design] Start with the [28-item audit](/docs/applied/console/anchors#инструмент), its versioned scoring rule and a chart of reported values. Omit phase-dependent outputs and estimates of dynamical mode without the additional measurements and model inputs they require.

**Validation protocol (V0-VAL).**
- *Convergent validity:* correlate the seven populations and the block scores against Big Five, well-being (e.g. WEMWBS), and integration/differentiation instruments on a recruited sample; pre-register expected correspondences.
- *Reliability:* two-week test-retest on the 28 items; target ICC in the accepted range for trait instruments, lower for state-sensitive cells (expected and interpreted).
- **Grouping test [Pr].** The 21 pair items split into seven [Fano triples of edges](/docs/applied/coherence-cybernetics/engineering-insights#фано-паттерны). On independent participants compare mean item correlations within the proposed triples to those for triples induced by alternative node labellings. This keeps the same overlap of endpoints. Use a predeclared statistic, handle constant items explicitly and repeat any search for labels in the comparison procedure. A difference concerns the questionnaire's grouping. The questionnaire supplies no phases for a test of phase Gap.

**Success metrics.** Instrument validity thresholds met; the triad-clustering prediction confirmed at pre-registered significance; retention of the self-read loop above a set weekly-active bar. **Gate to V1:** V0-VAL passed and a user base large enough to power the neural study.

## §3. V1 — Walk: the measurement bridge {#v1}

**Deliverable.** The [measurement anchor](/docs/applied/console/anchors#измерение): consumer dry-EEG + wrist-HRV + actigraphy as a **prospective empirical proxy `[Pr]`** → candidate `GammaEstimate` with signal covariance and candidate phase-resolved Gap map; the chronobiology channel (solar/lunar entrainment) from light/sleep logs.

**Validation protocol (V1-VAL) — the corpus's sharpest test.**
- *The keystone:* confirm the [F-Neural prediction](/docs/reference/falsifiability) — that, with $\pi_{\mathrm{bio}}$ frozen on wakefulness, the verdict $\mathrm{Cons}(\widehat\Gamma)$ agrees with the independently validated PCI verdict $\mathrm{PCI}_{\max} > 0.31$ on held-out data across arousal states (wake / drowsy / sleep), Cohen's $\kappa \geq 0.8$ ([P8.4, SUB-5](/docs/applied/coherence-cybernetics/measurement-protocol#substitution-position)). This is the single result that moves the clinical case ([04 §4](/docs/applied/console/use-cases#клиника)) from `[research]` toward `[medical]`.
- *Cross-anchor agreement:* where a user has both a self-audit and a wearable, the shared sectors (populations, coherence magnitudes) should agree within their stated confidence — a direct check that the two anchors estimate the same object.
- *Chronobiology:* circadian/circalunar modulation of $P$ should be detectable and phase-locked to physical light/sleep drivers, and *absent* for any planetary index (a negative control testing the coupling-channel hypothesis [T-257 [H]](/docs/applied/coherence-cybernetics/engineering-insights#карта-прозрачности); any positive planetary signal would demand an identifiable physical coupling model).

[Pr] Apply the [P8.4 decision rule](/docs/applied/coherence-cybernetics/measurement-protocol#тестируемые-предсказания-p8) to held-out participants. Support requires a concordance interval wholly at or above $\kappa=0.8$, accounting for unresolved cases. Report cross-source agreement and negative controls separately.

## §4. V2 — Run: dyad, group, clinical, interop {#v2}

**Deliverable.** Composite-Γ synastry ([04 §2](/docs/applied/console/use-cases#диада)), org mandalagram and pathology detection ([04 §3](/docs/applied/console/use-cases#коллектив)), the regulated clinical modules ([04 §4](/docs/applied/console/use-cases#клиника)) built with clinical partners, and full symbolic interop.

**Validation protocol (V2-VAL).**
- *Dyad:* the jam pattern (two circuits sharing two themes) predicts reported recurring conflict above chance; composite synastry predicts relationship-satisfaction measures.
- *Org:* the org profile tracks team-performance/engagement metrics; a detected jam precedes an escalation.
- *Clinical:* against gold-standard DOC/anaesthesia-depth references, under a registered clinical study and the appropriate regulatory pathway ([10](/docs/applied/console/ethics-governance)).

**Success metrics.** Each domain's predictive claim confirmed under pre-registration; clinical module meeting the regulatory bar for its class.

## §5. First B2B in parallel — AI introspection {#b2b}

Not a roadmap stage but a parallel track from early on, because it reuses the kernel with a telemetry estimator and sells to a well-capitalised buyer with no consumer-scale UX needed. **Deliverable:** the [agent-introspection API](/docs/applied/console/use-cases#ии) ($P,R,\Phi$ on an agent over training/inference). **Validation:** the invariants flag known failure episodes (the hallucinating-LLM case) earlier or more reliably than existing metrics. This track can fund the consumer roadmap.

## §6. Horizon — hardware {#горизонт}

Sequenced in [08](/docs/applied/console/hardware-horizon): measurement gadgets (tighter sensors → tighter $\widehat\Gamma$) are a continuation of V1; directed modulation is a research frontier gated by the ethics of [10](/docs/applied/console/ethics-governance) and framed under the coupling-channel hypothesis as rate modulation / viability gating rather than symbolic state-writing ([T-257 [H]](/docs/applied/coherence-cybernetics/engineering-insights#карта-прозрачности), [Status registry](/docs/reference/status-registry)). No modulation claim ships without its own validation protocol, defined when the science supports writing one.

## §7. What enters a study {#данные}

Use only consented records meeting the study's eligibility criteria. Keep each participant in one split, freeze the observation model and preserve unresolved verdicts. Report product usage separately from evidence for the prediction. [Governance](/docs/applied/console/ethics-governance)

## §8. KPI summary {#kpi}

| Stage | Product KPI | Scientific KPI | Gate |
|---|---|---|---|
| V0 | Weekly return rate | Repeatability and grouping of pair items | Independent comparison complete |
| V1 | Sensor adoption | P8.4 concordance interval and negative controls | Evidence limited to the tested instruments |
| V2 | B2B seats; clinical pilots | domain predictions confirmed; regulatory bar met | per-domain pre-registration passed |
| B2B-AI | enterprise contracts | early-warning lift over baselines | — (parallel) |
| Horizon | — | modulation protocol defined only when writable | ethics + theory bound |

**Where this leads.** [08 · The hardware horizon](/docs/applied/console/hardware-horizon) specifies the sensor and modulation staging and the hard boundary the theory places on what hardware may do.
