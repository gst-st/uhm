---
sidebar_position: 1
title: "Counting clock modes and matter families"
description: "A finite orbit calculation, real clock harmonics and the independence of family multiplicity"
---

# Counting clock modes and matter families

## Three real harmonics {#теорема-ровно-три-генерации}

<a id="поколения-t328"></a>

A cyclic shift on seven states has the complex characters $k=0,\ldots,6$. In a real signal the six nonconstant characters form three conjugate pairs $\{1,6\}$, $\{2,5\}$, $\{3,4\}$. Each gives one real two-dimensional harmonic plane. The quadratic residues $\{1,2,4\}$ select one representative per pair. Assigning one fermion family to each plane is the hypothesis (GC). For any matter representation $V$, the same internal group acts on $V^{\oplus m}$ for every positive $m$.

The planes describe the **space of possible signals**. A particular sensor can miss modes. A constant readout has no nonzero Fourier components away from $k=0$. A readout that flashes at one position has all seven coefficients nonzero. To test which modes an apparatus resolves, calibrate its position labels and sample a complete turn before comparing spectra. [Clock observations](../../core/foundations/common-history#observer)

## Pairings at a Fano point {#thm-2-1}

Fix a Fano point $O$. The four lines avoiding it are the vertices of a tetrahedron. Each of the other six points lies on two of these lines and labels the corresponding edge. The three lines through $O$ pair opposite edges. Its stabilizer $S_4$ permutes the tetrahedron vertices.

Among the 15 perfect matchings of the six edges, one contains all three opposite pairs. Six contain exactly one (three choices of opposite pair, two crossings of the rest), and eight contain none. Burnside's count shows each group is one orbit. The identity fixes 15 matchings, the six 4-cycles fix one each and the remaining 17 permutations fix three each. Thus $(15+6+51)/24=3$. The orbit sizes are **1, 6 and 8**.

## A physical family assignment {#прецеденты-три-поколения}

<a id="thm-gen-4-1"></a>
<a id="thm-gen-4-2"></a>
<a id="гипотеза-секторной-асимметрии"></a>

The octonion associator vanishes on each of the seven Fano lines, including all four lines avoiding $O$. It leaves the physical family assignment underdetermined. A candidate must identify matter fields, preserve their gauge transformations and distinguish their responses. Assigning labels by the measured mass ordering spends that information as input. Manogue and Dray studied a different assignment based on quaternionic subalgebras through one chosen unit. [Their construction](https://arxiv.org/abs/hep-th/9807044) · [Mixing as a test](./ckm-matrix#11-вкус-с-часов).

## What selects seven in a flux model? {#modular-uniqueness-m7}

On the proposed magnetized $T^2/\mathbb Z_2$ orbifold, both fluxes $M=7$ and $M=8$ give three odd modes. These modes have different support at the four fixed points. In the chosen boundary conditions the odd modes at even flux vanish at all four. At seven one point remains active. A coupling confined to that point can therefore distinguish these constructions.

Requiring the modular group $\mathrm{PSL}(2,\mathbb Z_M)$ to have the order of the [Fano symmetry group](../gauge-symmetry/fano-selection-rules#psl2-7-fano-bridge), 168, selects seven in this family. The order requirement is additional. Neither the choice of compactification nor a coupling at that point follows from counting [clock readings](../../core/foundations/common-history#observer).
