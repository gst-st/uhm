---
sidebar_position: 6
slug: /physics/gauge-symmetry/rg-flow
title: "Scale dependence of a model"
description: "A sign check for a proposed flow and the data needed for physical matching"
---

# Scale dependence of a model

## Defining a flow {#постановка}

A Wilsonian model specifies its fields, kinetic terms, interactions and regulator. Eliminating a momentum shell generates an effective action. Extracting a few running couplings from it requires a declared projection onto operators. The 21 unordered edges and seven lines of a Fano plane count possible indices. A loop coefficient also depends on the propagator, vertex normalization, dimension and contractions of those indices.

## An exact sign check {#rg-подавление}

Consider a scalar truncation whose equation on a scale interval is $d\lambda/d\log\mu=-\Delta\lambda$ with fixed $\Delta>0$. The solution for a nonzero initial coupling is

$$
\frac{\lambda(\mu)}{\lambda(\mu_0)}
=\left(\frac{\mu}{\mu_0}\right)^{-\Delta}.
$$

Taking $\Delta=5/42$ and $\mu/\mu_0=10^{-61}$ gives a factor $10^{305/42}$, about $10^{7.26}$. The magnitude grows towards the infrared under the stated equation. Whether a scalar truncation describes a measured coupling requires matching its running and boundary value to independent observables.

An independent third scale tests the constant-exponent assumption (T-12 [C]). Choose $\mu_2^2=\mu_1\mu_3$ inside the interval. The solution requires $\lambda(\mu_2)^2=\lambda(\mu_1)\lambda(\mu_3)$, irrespective of the unknown normalization. A violation beyond the uncertainties rules out this power law on the interval. A [correlation length](../cosmology-phys/dark-matter#t-14) has its own scaling equation.

## Comparing two scales {#стандартная-модель}

For a positive constant rescaling $\alpha=c\lambda$, the beta functions obey $\beta_\alpha=c\beta_\lambda$. A positive quadratic beta function in four dimensions cannot reproduce the negative one-loop beta function of asymptotically free QCD by this rescaling. A test must specify gauge and matter dynamics and compare the coupling at a scale withheld from calibration. A different scale comparison is already defined for transport times on networks. Its observables are the measured times of multiple probes. [Network scale tests](../../geometry/network-scales).

## A two-loop comparison {#spin10-two-loop-rg}

Assume a $\mathrm{Spin}(10)$ model with an intermediate $SU(4)_C\times SU(2)_L\times SU(2)_R$ stage. Starting with electroweak inputs and retaining the same right-handed scalar $\Delta_R$, compare the nominal matching scales in two spectra. The values are model calculations in GeV.

| Bidoublet | $M_{\mathrm{PS}}$ | $M_{\mathrm{GUT}}$ |
|---|---|---|
| Real | $9.19\times10^{10}$ | $1.20\times10^{16}$ |
| Complex | $1.45\times10^{11}$ | $7.89\times10^{15}$ |

A change in the matter content moves the two scales in opposite directions in this example. Threshold corrections can move both again. A crossing under these assumptions leaves the choice of spectrum open. A [decay channel](../particle-physics/proton-decay) provides a separate test once the mediator and couplings are fixed.

### The finite operator {#ccvs-pati-salam-rge}

In the Pati–Salam spectral model the finite operator acts on a supplied 32-dimensional space. Unitary conjugation $D_F\mapsto UD_FU^\dagger$ preserves its spectrum. Introducing scalar fluctuations or placing extra multiplets at high thresholds requires specifying additional fields and their dynamics. Neither the seven-level register nor the conjugation selects those masses.
