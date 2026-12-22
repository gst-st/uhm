---
sidebar_position: 4
title: "Cohesion and the Bures metric"
description: "Scope of cohesive modalities, SLD/Bures metric selection, and explicit physical/phenomenal bridge assumptions"
---

# Cohesive constructions and metric-selection scope

Which features of a quantum model can be read from the topology of its states? Fixed rank gives a geometric invariant, while distinguishability requires a family of probes or a metric selector.

## 1. T-185: modalities in a supplied environment

A **specified** cohesive or differentially cohesive topos has the corresponding adjoint functors by its definition and standard structural theorems. This uses a conditional environment; it does not prove cohesion of every density site. Embedding an object in a large cohesive environment does not make its petit sheaf topos cohesive.

Bures topology on $\mathcal D_N$ equals the ordinary finite-dimensional matrix topology. The space is convex and contracts to $I/N$. Its rank-k stratum has real dimension

$$
2Nk-k^2-1.
$$

The support projection $P_\rho$ varies continuously on the rank-$k$ stratum because the nonzero spectrum is locally separated from zero. The homotopy $(1-s)\rho+sP_\rho/k$ preserves the support and fixes every normalized projector. It retracts the stratum onto $\mathrm{Gr}_k(\mathbb C^N)$. The base contributes $2k(N-k)$ real dimensions and the positive trace-one fiber contributes $k^2-1$.

On a contractible coordinate patch a connection on the trivial complex line bundle can have form $A=i x\,dy$. Its curvature $dA=i\,dx\wedge dy$ is nonzero even though its cohomology class vanishes. Relating curvature to Gap needs a specified connection and an observable.

## 2. T-186/T-188: phenomenal and time bridges

Identifying a selected modality with a phenomenal functor is a hypothesis [H/I] requiring explicit domain, codomain and transformation. A Postnikov filtration is not automatically a consciousness hierarchy. Topos modalities do not themselves solve the hard problem.

Exact conditional Page–Wootters time needs supplied clocks, matching spectra and a nonzero physical constraint subspace. With interaction, discarding mixed clock blocks is not exact: reduction may be time-nonlocal. Universal positive free energy also does not follow from categorical structure. These bridges are listed in [premises](/docs/reference/premises).

<a id="53-closing-the-last-open-question-why-bures-t-187"></a>

## 3. T-187: exact Bures scope

In the selected normalized Petz family of monotone metrics on **full-rank** densities, the SLD metric is pointwise minimal. Its Bures normalization is one quarter of SLD information. Minimality within that family is exact mathematics; choosing the family and selecting its minimum are model inputs. CPTP contractivity permits the family, not only one metric. See [Petz–Sudár](https://www.esi.ac.at/preprints/esi204.pdf).

On compact domains with a common positive eigenvalue floor, fixed smooth metrics are uniformly comparable. This does not prove global bi-Lipschitz equivalence of every metric up to rank boundaries or make numerical thresholds and dynamics metric-independent.

The open site uses ordinary union covers of open sets. Images of balls under an arbitrary CPTP channel need not cover a ball around the center’s image; contractivity does not establish reverse surjectivity.

## 4. T-189: SLD identity and MaxEnt limits

For $\rho>0$ and Hermitian tangent $X$, SLD is the unique solution of

$$
X=\tfrac12(\rho L_X+L_X\rho).
$$

At $\rho=\mathrm{diag}(\lambda_i)$, $(L_X)_{ij}=2X_{ij}/(\lambda_i+\lambda_j)$. Thus

$$
g_B(X,Y)=\tfrac14\mathrm{Re}\mathrm{Tr}(\rho L_XL_Y).
$$

This is exact under the selected normalization. **Postulating** the right side as a selector chooses Bures by construction. It does not derive Bures from maximum entropy alone: the Hessian of relative entropy yields the different BKM geometry. The SLD definition cannot simultaneously be an independent physical mechanism and its own derived selector.

Cramér–Rao bounds need a statistical model and local-unbiasedness hypotheses. Joint multiparameter quantum attainability does not follow from the SLD identity: different parameters’ optimal measurements may be incompatible.

## 5. Pulling back a measurement

Suppose distinguishability is defined as a supremum over all POVMs of a classical distinguishability decreasing under admissible processing. For linear CPTP $\Lambda$ and POVM $\{E_i\}$, $\Lambda^*(E_i)$ is a POVM: the adjoint channel is positive and unital. Output statistics equal input statistics of that POVM. Therefore the output supremum is no larger than the input supremum [T].

For a restricted menu the proof requires each pulled-back measurement to be available. Measuring only the computational basis gives identical statistics on $|+\rangle,|-\rangle$. A Hadamard gate before the same detector distinguishes them perfectly. The missing input measurement is the conjugate basis.

See [categorical formalization](./categorical-formalism), [mathematical kernel](/docs/reference/mathematical-kernel) and [reconstruction](/docs/applied/coherence-cybernetics/reconstruction-identifiability).

<a id="t-185-ii-prime"></a>
<a id="числовой-пример-цепочка"></a>
<a id="теорема-локализация-hard-problem"></a>
<a id="теорема-аксиоматическое-замыкание"></a>
<a id="лемма-монотонность-обогащения"></a>
<a id="petz-робастность"></a>
<a id="уровни-абстракции"></a>
