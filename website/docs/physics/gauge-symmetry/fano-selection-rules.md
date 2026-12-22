---
sidebar_position: 3
title: "Selection in a Fano basis"
description: "Support of the octonionic three-form and a conditional interaction vertex"
---

# Selection in a Fano basis

## Support of the trilinear form {#теорема-фано-отбор-fijk}

Choose the orthonormal octonionic frame of the [multiplication table](./g2-structure#октонионное-умножение-и-g2). The tensor $f_{ijk}=\langle e_i e_j,e_k\rangle$ has entries $\pm1$ on ordered Fano triples and zero elsewhere. Mark $E=5$ and $U=6$. The line $(5,6,1)$ gives $f_{1EU}=1$ and $f_{kEU}=0$ for $k\ne1$. Another pair can select the same index. For example, $(7,1,3)$ gives $f_{137}=1$. Each index completes three pairs.

Orthonormality alone is insufficient. Keep $E,U$ fixed and rotate $e_1,e_2$ by $45^\circ$. The original product $e_Ee_U=e_1$ now has two nonzero components in the new frame.

## From a component to an interaction {#каппа-по-подавленным}

A model may declare $y_k=c\,f_{kEU}$ for a particular vertex. Given the marked axes this fixes the zero pattern of that vertex and leaves $c$ free. The calculation requires the marked frame. Under a change of frame the tensor, the external states and the measurement of the vertex must transform together.

To infer a physical mass hierarchy, specify which fields carry each index, their gauge quantum numbers, the Higgs vacuum and all other allowed terms in the interaction. An additional invariant coupling can alter the mass matrix without changing the chosen Fano table. A loop estimate also needs propagators, vertex normalizations and a perturbative regime. [Yukawa matrices](../particle-physics/yukawa-hierarchy).

## Symmetries of the incidence table {#psl2-7-fano-bridge}

Regard the seven points as nonzero binary three-vectors. Every line has the form $\{u,v,u+v\}$. Invertible binary matrices preserve these triples. Conversely a permutation preserving the triples extends by fixing zero to an additive map. Choosing three independent columns gives $(8-1)(8-2)(8-4)=168$ maps. The group is $\mathrm{GL}(3,\mathbb F_2)\simeq\mathrm{PSL}(2,\mathbb F_7)$.

Incidence fixes the support of the tensor. Preserving the signs of its oriented components and acting on physical flavour states are additional requirements. [Family assignments](../particle-physics/fermion-generations#modular-uniqueness-m7)
