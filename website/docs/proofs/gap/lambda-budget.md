---
sidebar_position: 2
title: "Can a network determine an absolute vacuum term?"
slug: /proofs/gap/lambda-budget
description: "An additive ambiguity, the measurement that could remove it, and the units of the observable."
---

# What fixes the zero of network energy?

## What a shift leaves invariant {#постановка}

<a id="механизм-1"></a>

Let $E_i$ be the energy of configuration $i$. The shift $E_i\mapsto E_i+C$ preserves differences and the set of minimizers. In a fixed finite Gibbs ensemble it also multiplies all unnormalized weights by the same positive factor $e^{-\beta C}$, which cancels on normalization. The **value** of the minimum changes by $C$. Measuring it in calibrated units would already distinguish the models.

## What would remove the ambiguity? {#структурное-замыкание-лямбда}

<a id="когомологическое-обнуление"></a>

For histories with $S=S_0+bV$ and independently calibrated $S_0,V$, a resolved action difference gives $b=(\Delta S-\Delta S_0)/\Delta V$ whenever $\Delta V\ne0$. An absolute error $\epsilon$ in the corrected contrast gives uncertainty at most $\epsilon/|\Delta V|$ for exact volumes. If all accessible volumes agree, the contrast is independent of $b$.

A phase detector returning only $e^{i\Delta S/\hbar}$ leaves every $b+2\pi n\hbar/\Delta V$ indistinguishable in this experiment. A second nonzero contrast whose volume ratio to the first is irrational removes the ambiguity for exact phases, since a common nonzero shift would make the ratio a quotient of integers. Finite precision requires separate error control and an admissible range.

## What a numerical prediction requires {#обновлённый-бюджет}

<a id="теорема-susy-компенсация"></a>

The geometric cosmological constant has units of inverse length squared. A vacuum energy **density** has different units; converting it to curvature requires a dynamical coupling and calibration. A cancellation of a signed spectral sum, equal sector counts, or multiplication of chosen attenuation factors supplies none of these. A predictive model must specify an absolute volume-coupled observable, its calibration, competitors and an independently testable value or interval. No numerical value of the physical cosmological constant follows from the present network observations.

See [cosmology](/docs/physics/gravity/cosmological-constant) and [physical correspondence](/docs/proofs/physics/physics-correspondence).

[Exact proof in calibrated integer units](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/VolumeReadout.lean).
