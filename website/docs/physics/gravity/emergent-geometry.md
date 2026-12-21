---
sidebar_position: 1
title: "Emergent Geometry"
slug: /physics/gravity/emergent-geometry
description: "State distinguishability, the spectrum of three charges, and the operational conditions for a common distance."
---

# Emergent Geometry

The Frobenius and Bures metrics compare preparations. A physical distance compares locations through an operation such as timing a signal. These measurements can vary independently.

## A prediction in ticks {#probes}

Place stations A, B and C in order along a chain. Suppose the front of each detectable signal advances by one cell per tick. Calibrate both clocks on AB, where each probe takes two ticks. The first probe takes three ticks on BC. If the probes share a distance, the second must now give **three ticks on BC and five on AC**. Four ticks on BC would exclude a single conversion of units if the disagreement exceeds the calibration error.

Interference can hide an arrival. Reverse the sign of the amplitude on one arm and repeat. The leading amplitudes $a+b$ and $a-b$ can vanish together only if both paths are silent. With absolute intensity error at most $e$ and $\|a\|^2+\|b\|^2>2e$, a threshold between $e$ and $\|a\|^2+\|b\|^2-e$ separates at least one leading signal from the quiet baseline. Record every missed arrival. [Propagation and interference](../../geometry/response-metric)

With a complete catalogue of transfers, attainable finite costs and relay composition, minimum costs satisfy the directed triangle inequality. Zero cost exactly for coincident stations and reciprocity give a metric. A partial catalogue yields only upper bounds. Comparing resolutions requires testing paths from the actual entry ports and bounding cumulative error under refinement. [Change of scale](../../geometry/network-scales) · [Limiting metric](../../geometry/common-limit)

## When do two instruments agree on three directions? {#directions}

A different experiment counts distinguishable preparations reached by programs of increasing length. Under exchange, restoration, a reachable minimum and a shared finite set of commands, dimension can still vary. Assume also that each instrument sees a nonzero direction, the same programs restore both starts and their summed signal obeys the deflection laws with a live perpendicular pair. Then [five measurements](../../core/foundations/selection-and-observers#five) on one instrument decide whether squared distances are proportional on every history and growth is cubic.

For example, weight the three squared coordinates by $(1,2,1)$ on one instrument and $(2,1,2)$ on the other. The sum weights all axes equally. The first two axes have ratios $1/2$ and $2$ between instruments. No common scale exists. Interpreting these directions as physical displacements still requires independent signal tests.

## 1. Space as a Structure of Distinctions

Two distinct stations can prepare identical matrices. Their Frobenius distance is then zero even if a signal takes several ticks to travel between them.

### 1.1 Pre-metric from Coherence

For $M$ labelled preparations, pulling back the Frobenius distance gives a pseudometric on the labels.

$$
d_{\mathcal{G}}(m, n) := \|\Gamma_m - \Gamma_n\|_F = \sqrt{\mathrm{Tr}\!\left((\Gamma_m - \Gamma_n)^2\right)}
$$

Restricting the matrix to selected coordinates defines another readout. There is no invariant real spatial triplet of the six non-clock axes (§4.3).

### 1.2 From Pre-metric to Metric: Thermodynamic Limit

**T-117.** For bounded single-site observables, the commutator of their site averages scales as $O(M^{-1})$: only the $M$ same-site terms survive the $1/M^2$ normalization. The use of a fluctuation central limit theorem for interacting dynamics separately requires clustering. [T-117](/docs/proofs/physics/emergent-manifold#теорема-коммутативность-макроалгебры)

**T-119.** Generic commutativity gives a spectrum, without fixing its dimension. Here one chooses three commuting generators of a maximal torus of $\mathrm U(3)$. Their averages fill an octahedron, their centered $\sqrt M$-scaled fluctuations fill $\mathbb R^3$, and the minimal unitization of $C_0(\mathbb R^3)$ has spectrum $S^3$. This identifies the algebra used in T-120. A metric still enters through the Dirac operator $D$. [T-119](/docs/proofs/physics/emergent-manifold#теорема-эмерджентное-пространство)

$$
d_{\text{Connes}}(x, y) = \sup\{|f(x) - f(y)| : \|[D, f]\| \leq 1, \; f \in \mathcal{A}_{\text{macro}}\}
$$

---

## 2. Pre-metric on the Space of States

### 2.1 Frobenius metric in finite dimension

:::tip Theorem 4.1 [T]
The space $\mathcal{D}(\mathcal{H})$ of density matrices with metric

$$
d_F(\rho_1, \rho_2) := \|\rho_1 - \rho_2\|_F = \sqrt{\mathrm{Tr}\!\left((\rho_1 - \rho_2)^2\right)}
$$

is a complete metric space.
:::

**Proof.** The Frobenius norm is the Hilbert–Schmidt norm, inducing a complete metric on $\mathcal{L}(\mathcal{H})$. Restriction to $\mathcal{D}(\mathcal{H})$ (a closed subset) preserves completeness. $\blacksquare$

Spatial localization would require an independently specified map from preparations to physical positions.

---

## 3. Information Geometry

### 3.1 Fisher–Rao Metric

:::tip [T] Quantum Fisher metric (standard result)
The natural Riemannian metric on $\mathcal{D}(\mathcal{H})$ is the quantum Fisher metric:

$$
g_{ij}^{(F)}(\rho) = \frac{1}{2}\mathrm{Tr}\!\left(\rho\{L_i, L_j\}\right)
$$

where $L_i$ are logarithmic derivatives: $\partial_i \rho = \frac{1}{2}\{\rho, L_i\}$.
:::

This metric defines the "distance" between quantum states and is connected to quantum estimation via the Cramér–Rao inequality:

$$
\mathrm{Var}(\hat{\theta}_i) \geq [g^{(F)}(\rho)]^{-1}_{ii}
$$

### 3.2 Minimality of the Bures metric {#единственность-метрики-бюреса}

In the **classical** case the Fisher–Rao metric is the unique (up to normalization) monotone Riemannian metric on the simplex of probability distributions (Chentsov theorem, 1982). In the **quantum** case uniqueness is broken: by the Petz theorem (1996), on $\mathcal{D}(\mathcal{H})$ there exists an entire **family** of monotone metrics, parametrized by operator-monotone functions $f$.

:::warning Theorem (Privileged status of the Bures metric) [T]
The Bures metric (Axiom A2 of UHM) is distinguished within the Petz class as the **minimal** monotone metric:

$$
g_{\text{Bures}}(\rho) \leq g_f(\rho) \quad \text{for any monotone } g_f \text{ (Petz, 1996)}
$$

Explicit formula:

$$
d_B(\rho_1, \rho_2) = \sqrt{2\left(1 - \mathrm{Tr}\sqrt{\sqrt{\rho_1}\rho_2\sqrt{\rho_1}}\right)}
$$

:::

Minimality compares normalized monotone metrics on the state space. It supplies no physical length scale.

### 3.3 From Information Geometry to the Spacetime Metric

The finite internal data used in the product triple are

$$
(\mathcal{A}_{\text{int}}, \mathcal{H}_{\text{int}}, D_{\text{int}}) = \left(\mathbb{C} \oplus M_3(\mathbb{C}) \oplus M_3(\mathbb{C}), \; \mathbb{C}^7, \; D_{\text{Gap}}\right)
$$

This finite operator triple is an abstract internal datum on $\mathbb{C}^7$, not a KO-dimension-6 Standard Model fermion bimodule (KO-dimension six is impossible on $\mathbb{C}^7$ by T-65, and the 7D Standard Model bimodule embedding T-178 is withdrawn [✗]). Computing the Connes distance on a manifold uses the **external** Dirac operator $D_M$ of its metric. The finite $D_{\rm int}$ acts on a different factor. No equality of Bures distances and physical spacetime intervals follows from forming this product.

| Level | Metric | Space | Determines |
|---------|---------|--------------|------------|
| Quantum | $d_B(\rho_1, \rho_2)$ | $\mathcal{D}(\mathbb{C}^7)$ | State distinguishability |
| Spectral | $d_{\text{Connes}}(x, y)$ | $\Sigma^3$ | Spatial distance |
| Full | $ds^2 = g_{\mu\nu}dx^\mu dx^\nu$ | $M^4$ | Spacetime metric |

---

## 4. Emergent Dimensionality

### 4.1 Charge-Fluctuation Product $\mathbb{R}\times S^3$ [C]

The macroscopic fluctuations of the three selected commuting charges fill $\mathbb R^3$. Minimal unitization gives $C(S^3)$. Two of the three charges are colour Cartan generators $\subset \mathrm{SU}(3)_C \subset G_2$, creating a direct Coleman–Mandula obstruction to identifying their joint spectrum with physical spatial coordinates; interpreting the spectrum as ordinary space is therefore an external premise `[I]`. T-118 supplies a time coordinate in the depth-clock scaling limit. [T-119 and T-120](/docs/proofs/physics/emergent-manifold#теорема-эмерджентное-пространство)

### 4.2 Inputs to the product construction

| Question | Answer | Theorem |
|--------|-------|---------|
| Why is the charge spectrum three-dimensional? | Three independent commuting charges have fluctuation spectra filling $\mathbb R^3$ (two carry colour). | T-119 [T] |
| What fixes a Lorentzian signature? | The product has a one-dimensional clock factor. A Lorentzian realization requires metric and causality data. | T-53 [C] |
| How is the four-manifold constructed? | Combine the depth clock and the minimally unitized charge algebra on a supplied Riemannian metric/spinor bundle. | T-120 [T] |

### 4.3 Sector Decomposition

With $\mathrm{SU}(3)=\mathrm{Stab}_{G_2}(e_O)$ the real representation is $\mathbb R e_O\oplus\mathbb R^6$, with irreducible complement. Only after complexification does it split as $\mathbb C e_O\oplus\mathbf3\oplus\bar{\mathbf3}$. A choice of real and imaginary coordinate axes breaks this symmetry. The colour-singlet spin factor in T-48c has a determinant of signature $(1,3)$ under its stated algebraic inputs. Its identification with physical spacetime requires the additional locality premise. [T-48c](/docs/core/foundations/spacetime#теорема-48c)

---

## 5. Connection with General Relativity

### 5.1 Spectral Action

For a supplied four-dimensional spin geometry and internal operator, the spectral action is

$$
S_{\text{spec}}[\mathcal{A}, D] = \mathrm{Tr}\!\left(f(D^2/\Lambda^2)\right) + \frac{1}{2}\langle\psi, D\psi\rangle
$$

where $f$ is a smooth cutoff function, $\Lambda$ is the scale. Expansion in a series in $\Lambda$ gives:

$$
S_{\rm grav}=\frac{1}{16\pi G}\int_{M^4}(R-2\Lambda_{\rm CC})\sqrt g\,d^4x .
$$

This is the volume and Einstein–Hilbert part of the heat-kernel expansion. Other coefficients can include curvature-squared and internal-field terms. Their content depends on the supplied triple and cutoff. A Standard Model matter action needs its fermion module, representation and couplings. The seven-dimensional register supplies none of that spectrum. [Spectral action and matter inputs](/docs/physics/gravity/quantum-gravity#теорема-полное-спектральное-действие)

### 5.2 Summary of Results

| Result | Status | Theorem |
|-----------|--------|---------|
| Product $\mathbb R\times S^3$ | **[T]** for the selected algebras on supplied Riemannian data | [T-120](/docs/proofs/physics/emergent-manifold#теорема-произведение-троек) |
| Einstein–Hilbert term from spectral action | **[T under supplied product geometry, elliptic Dirac operator and cutoff]** | [T-65](/docs/physics/gravity/quantum-gravity#теорема-полное-спектральное-действие) · [Einstein equations](/docs/physics/gravity/einstein-equations) |
| Cosmological constant $\Lambda_{\text{CC}} > 0$ | **[H]** physical bridge; positivity follows conditionally for the selected positive readout | [T-71](/docs/core/foundations/consequences#теорема-лямбда-положительна) |
| Lovelock classification | **[T]** under the four-dimensional metric and differential hypotheses | [T-121](/docs/proofs/physics/emergent-manifold#теорема-лавлок-замыкание) |
| Vacuum topology $\Sigma^3 \cong S^3$ | **[T]** for the selected spatial algebra (T-119); round metric and $k=+1$ slicing **[C at supplied field, symmetry and global conditions]** | [T-120b](/docs/proofs/physics/emergent-manifold#следствие-вакуумная-топология) |

### 5.3 What Lovelock's classification assumes

In four dimensions the classification under the stated locality, covariance, symmetry, divergence and differential conditions gives linear combinations of the Einstein tensor and the metric. It leaves the coefficients free. Higher-curvature terms can change the differential order. [Field equations and limitations](./einstein-equations#34-ограничения-аргумента-лавлока)

## 6. Operational Network Geometry and Connection with Other Sections

Whereas the spectral-triple route imports a continuum manifold metric through $D_M$, the constructive operational route builds distances directly from intervention costs, first-arrival timing, and probe calibration on finite and limiting networks ([Response Metric](/docs/geometry/response-metric), [Common Limiting Metric](/docs/geometry/common-limit), [Verified Network Results](/docs/reference/network-results)).

| Topic | Page | Connection |
|------|----------|-------|
| Response metric | [Response metric](/docs/geometry/response-metric) | Operational distances from minimal intervention cost and first-arrival timing |
| Common limiting metric | [Common limiting metric](/docs/geometry/common-limit) | Constructive scaling limits of network probe metrics |
| Emergent manifold $M^4$ | [Emergent manifold](/docs/proofs/physics/emergent-manifold) | Product-triple construction on supplied geometry and Coleman–Mandula obstruction (T-117–T-121) |
| Einstein equations | [Einstein equations](/docs/physics/gravity/einstein-equations) | Conditional Einstein–Hilbert variation on supplied 4D geometry (T-65) and exact QFI lemma (T-264) |
| Cosmological constant | [Cosmological constant](/docs/physics/gravity/cosmological-constant) | Volume-response identifiability and open sign/magnitude of $\Lambda$ |
| Berry phase | [Berry phase](/docs/physics/cosmology-phys/berry-phase) | Holonomy for a specified connection and exact no-go theorems |
| $G_2$ | [Octonionic structure](/docs/physics/gauge-symmetry/g2-structure) | Stabilizer of the chosen clock axis |
| Coherence matrix | [Coherence matrix](/docs/core/dynamics/coherence-matrix) | Definition of $\Gamma$ and coherences $\gamma_{ij}$ |

---

**Related documents:**
- [Response metric](/docs/geometry/response-metric)
- [Common limiting metric](/docs/geometry/common-limit)
- [Verified network results](/docs/reference/network-results)
- [Einstein equations](/docs/physics/gravity/einstein-equations)
- [Quantum gravity](/docs/physics/gravity/quantum-gravity)
- [Spacetime](/docs/core/foundations/spacetime)
- [Emergent manifold](/docs/proofs/physics/emergent-manifold)
