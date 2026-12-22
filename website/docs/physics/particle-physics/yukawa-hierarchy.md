---
sidebar_position: 3
title: "Yukawa matrices and masses"
description: "Mass scales, chiral symmetry and independent inputs"
---

# Yukawa matrices and masses

## Which data give a mass? {#thm-2-1}

With one canonically normalized Higgs doublet and vacuum value $v/\sqrt2$, a Yukawa matrix $Y$ gives $M=vY/\sqrt2$ at tree level. Its singular values are the fermion masses at the stated matching scale and convention. The Fano tensor with two marked indices can specify the support of a particular interaction. Even if a leading matrix has rank one, the coefficient sets the one nonzero mass. Other interactions determine whether the two zero singular values are lifted. [Fano vertex](../gauge-symmetry/fano-selection-rules).

## What running preserves {#3-quasi-ir-fixed-point-и-масса-t-кварка}

<a id="теорема-mb-mt"></a>
<a id="c7-nonperturbative"></a>

A flow of the form $dy/d\log\mu=yF(\mu,y)$ with a locally unique solution preserves the zero coupling. In particular, a perturbative model with an exact independent right-handed down-quark symmetry cannot generate its forbidden Yukawa term by running. A nonzero bottom mass in such a construction needs a symmetry-breaking interaction. Likewise, infrared focusing can reduce sensitivity to a nonzero initial top coupling, while gauge couplings, the scale interval, $v$ and matching corrections still enter the mass.

## Interpreting a hierarchy parameter {#9-аналитическая-формула-ε}

<a id="thm-5-2"></a>

In an ansatz $Y=\sum_r\epsilon^r A_r$, powers of $\epsilon$ alone leave the ranks, singular vectors and possible cancellations in the $A_r$ free. A fit to one mass ratio can calibrate $\epsilon$. A test requires fixed matrices, a common mass convention and a different ratio or mixing observable. An example is the cross-check of a six-zero texture with $|V_{cb}|$. [Mixing test](./ckm-matrix#derivation-vus).

For a direct control choose $0<\epsilon<1$. The diagonal textures $\mathrm{diag}(1,\epsilon,\epsilon^2)$ and $\mathrm{diag}(1,\epsilon,0)$ have the same ratio of the two largest masses. Only the first gives a nonzero lightest mass. Even measuring all three singular values would still leave the relative left-handed rotation between two species free.

## A constraint on mode products {#veronese-conic-2hdm}

In the [flux model](./fermion-generations#modular-uniqueness-m7) at $M=7$, three odd modes $\chi_i$ have six symmetric products. Assume these lie in an eight-dimensional even space and that vanishing at three fixed points imposes three independent linear conditions. The products then span at most five dimensions, so some nonzero coefficients satisfy

$$
\sum_{i\le j}Q_{ij}\chi_i(z)\chi_j(z)=0.
$$

Uniqueness up to scale requires rank exactly five. Integrating against any allowed Higgs profile preserves the relation. Choosing the profile and the potential that selects it still affects the mass ratios.
