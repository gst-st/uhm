---
sidebar_position: 8
title: "08 · The hardware horizon"
description: "How to test a sensor proxy, identify the effect of feedback and distinguish a proposed control channel from a verified intervention."
---

# 08 · The hardware horizon

A wearable records a signal. A fitted model may turn that signal into an estimate of a component of $\Gamma$. Showing the estimate to the wearer can itself change the signal. Each step calls for a different experiment.

## §1. Observation and intervention {#два-горизонта}

Test **measurement** on observations held out from calibration. Test **modulation** by comparing trajectories under a declared intervention and a suitable control. A useful predictor can still be useless as a control target.

## §2. Measurement gadgets — the near horizon {#измерение}

For a scalar component $x$, suppose two calibrated sensors give $y_i=x+\epsilon_i$ with unbiased errors of variance $\sigma^2$ and correlation $\rho$. The mean has error variance $\sigma^2(1+\rho)/2$. A duplicate stream ($\rho=1$) adds no precision. A shared bias survives averaging. An [estimator](/docs/applied/console/anchors#измерение) therefore needs a joint observation law and a comparison against the existing sensor set.

| Grade | Devices | Candidate use | Status |
|---|---|---|---|
| Consumer | wrist HRV, actigraphy, light logger, dry-EEG headband | prospective proxy `[Pr]` for purity, chronobiology channel, coarse coherences (not a validated physical readout of $\Gamma$) | `[Pr]` / `[research]` (V1) |
| Prosumer | multi-channel dry EEG, respiration, EDA | candidate resolved Gap map (phases), refined $\Phi$ | `[Pr]` / `[research]` |
| Research | high-density EEG, TMS-EEG (PCI) | agreement $\kappa$ of prespecified binary decisions from $\widehat P$ and PCI, with separate calibration and uncertainty | `[research]` |

Report the full contingency table. Even perfect agreement leaves the numerical scale of $P$ unidentified. The coupling hypothesis ([T-257 [H]](/docs/applied/coherence-cybernetics/engineering-insights#карта-прозрачности), [Status registry](/docs/reference/status-registry)) supplies no sensor calibration.

## §3. The theoretical boundary on modulation {#граница}

Under [T-257 [H]](/docs/applied/coherence-cybernetics/engineering-insights#карта-прозрачности) ([Status registry](/docs/reference/status-registry)), the proposed inputs change rates or gates in a specified generator. Reachability depends on the generator. For example, for pure dephasing at a controlled nonnegative rate $r(t)$,
$$
\gamma_{ij}(t)=e^{-\int_0^t r(s)\,ds}\gamma_{ij}(0),\quad i\ne j.
$$
No choice of this rate creates an absent coherence or rotates its phase. Yet an exact nonzero readout from a known nonzero input distinguishes two different integrated rates. A rate channel can thus carry information. It gives no general ability to write a chosen state. See [10 §1](/docs/applied/console/ethics-governance#из-теории).

## §4. Proposed modulation studies {#модуляция}

The [regeneration operator $\mathcal R$](/docs/core/dynamics/evolution) and [minimal-intervention protocol](/docs/applied/coherence-cybernetics/engineering-insights#коррекция) define model targets. For each proposed modality a separate experiment must identify the map from the physical input to the target parameter.

| Modality | Plausible role (gate/rate) | Status |
|---|---|---|
| Neurofeedback | response to a displayed estimate | `[speculative]` |
| tACS / tDCS | change of fitted coupling | `[speculative]` |
| Focused ultrasound (tFUS) | spatial dependence of the response | `[speculative]` |

These proposals establish neither reversibility nor a ranking of risks. A study requires an independent outcome, a comparison condition, explicit consent, stopping rules and [ethical review](/docs/applied/console/ethics-governance).

## §5. A feedback test {#гаджеты}

Compare a live display with replay of a prerecorded trace matched for display statistics. Randomize order and check for carryover. If the participant changes only the signal driving the display and the independent outcome stays unchanged, report control of the proxy. The [governance rules](/docs/applied/console/ethics-governance) require separate grounds for claiming a benefit.

## §6. Evidence by stage {#стадирование}

| Horizon | Proposal | Required test | Status |
|---|---|---|---|
| Measurement | wearable estimate | added precision on held-out observations | `[Pr]` / `[research]`, V1+ |
| Feedback | live display | independent outcome versus replay | `[speculative]` |
| Stimulation | change in a rate or gate | identified coupling and independent review | `[speculative]` |
| Out of scope | state upload / memory write / $\Gamma$ injection | unsupported under rate/gate coupling (`T-257 [H]`) and prohibited by governance ([10](/docs/applied/console/ethics-governance)) | out of scope |

**Where this leads.** [09 · Commercial model](/docs/applied/console/commercial) turns the use-case demand and this capability staging into a market, a business model, and a defensible position.
