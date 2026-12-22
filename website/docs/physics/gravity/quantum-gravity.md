---
sidebar_position: 4
title: "The Gap Lattice Model and Quantum Gravity"
slug: /physics/gravity/quantum-gravity
description: "Finite-lattice partition integral on (S¹)²¹ (T-37, T-66), conditional spectral action on a supplied 4D spin manifold (T-65), cutoff convention, and CLPW observer-algebra reparametrization (T-348)."
---

# The Gap Lattice Model and Quantum Gravity

A finite partition integral, a curvature term in a spectral expansion and an entropy proportional to area address three different questions. Each calculation needs its own degrees of freedom, measure and limiting procedure.

## 1. A continuum model for comparison {#функциональный-интеграл}

Consider a formal Euclidean functional integral

$$
Z = \int \mathcal{D}[\theta_{ij}] \, e^{-S_{\mathrm{Gap}}[\theta]}, \qquad
S_{\mathrm{Gap}} = \int d^4x \sqrt{g[\theta]}\left[\frac{1}{2}\sum_{i<j}m_{ij}\,g^{\mu\nu}[\theta]\partial_\mu\theta_{ij}\partial_\nu\theta_{ij} + V_{\mathrm{Gap}}(\theta)\right].
$$

This expression already assumes continuous fields, their kinetic coefficients, four dimensions and a positive metric $g[\theta]$. A finite lattice gives a way to define the measure at each resolution. Connecting the models requires convergence of specified observables as the mesh shrinks. [Field equations](./einstein-equations)

At fixed populations and nonzero coherence magnitudes there are 21 angles. General $G_2$ conjugation can change the populations and magnitudes, so it does not restrict to this torus in general. For a density-matrix interpretation we must also enforce positivity. The [three-axis test](../cosmology-phys/dark-matter#теорема-11-2) changes only phases and violates it.

---

## 2. Finiteness at Fixed Lattice Size and the Spectral Action {#определённость}

### 2.1 Finite-lattice partition integral (`T-37 [T]`)

**Theorem T-37 (Well-definedness of the finite-lattice integral) `[T]`.**
On a finite lattice of $N$ sites with compact phase domain $(S^1)^{21N}$ and normalized Haar measure,

$$
Z_N = \int_{(S^1)^{21N}} \prod_{x=1}^{N} \prod_{i<j} \frac{d\theta_{ij}(x)}{2\pi} \, e^{-S_N[\theta]},
$$

any continuous real action $S_N[\theta]$ is bounded below on $(S^1)^{21N}$, so $e^{-S_N[\theta]}$ is bounded and integrable and $0 < Z_N < \infty$ for every fixed finite $N$.

The estimate depends on $N$. For example, $S_N=-N$ gives $Z_N=e^N$ with the same normalized measure. Even the partition function can therefore grow without bound while every normalized expectation is unchanged by this additive shift.

### 2.2 Spectral action on a supplied 4D spin manifold (`T-65`) {#теорема-полное-спектральное-действие}

**Theorem T-65 (Conditional Einstein–Hilbert coefficient from the product spectral action) `[T under supplied product geometry, elliptic Dirac operator and cutoff]`.**
Let $(M^4, g, S, D_{M^4})$ be an **externally supplied** closed four-dimensional Riemannian spin manifold with spinor bundle $S$ ($\mathrm{rank}\,S = 4$) and spin Dirac operator $D_{M^4}$, tensored with a finite internal space $H_{\mathrm{int}} = \mathbb{C}^7$ carrying a Hermitian operator $D_{\mathrm{int}}$. Define the product Dirac operator

$$
D = D_{M^4} \otimes I_{\mathbb{C}^7} + \gamma_5 \otimes D_{\mathrm{int}},
$$

with constant $D_{\rm int}$ and no additional fluctuations. For the smooth cutoff below with $f_2>0$ the **leading** curvature term fixes the Euclidean normalization $G_N=3\pi/(7f_2\Lambda^2)$.

**Proof.**

**Step 1 (Product spectral triple).** Because $M^4$ is closed and $H_{\mathrm{int}} = \mathbb{C}^7$ is finite-dimensional, $D$ is self-adjoint with compact resolvent and bounded commutators with $C^\infty(M^4)\otimes \mathcal{A}_{\mathrm{int}}$. Since $\{D_{M^4}, \gamma_5\} = 0$ and $\gamma_5^2 = I_S$,

$$
D^2 = D_{M^4}^2 \otimes I_{\mathbb{C}^7} + I_S \otimes D_{\mathrm{int}}^2.
$$

By Lichnerowicz's formula, $D_{M^4}^2 = \nabla^*\nabla + \frac{1}{4} R\, I_S$, so $D^2 = \Delta - E$ is a Laplace-type operator on the rank-$28$ bundle $V = S \otimes \mathbb{C}^7$ with endomorphism

$$
E = -\frac{1}{4} R\, I_S \otimes I_{\mathbb{C}^7} - I_S \otimes D_{\mathrm{int}}^2.
$$

**Step 2.** A smooth rapidly decreasing nonnegative cutoff $f$ applied to the **squared** operator gives the asymptotic expansion

$$
S_{\mathrm{spec}}[D, \Lambda] = \mathrm{Tr}\,f\!\left(\frac{D^2}{\Lambda^2}\right)
\;\sim\; f_0 \Lambda^4 a_0(D^2) + f_2 \Lambda^2 a_2(D^2) + f_4 a_4(D^2) + \mathcal{O}(\Lambda^{-2}),
$$

with moments $f_0 = \int_0^\infty u\,f(u)\,du$, $f_2 = \int_0^\infty f(u)\,du$, and $f_4 = f(0)$.

**Step 3 (Exact Lichnerowicz–Gilkey $a_2$ coefficient).** For any Laplace-type operator $\Delta - E$ on a rank-$r$ bundle $V$ over a closed 4D Riemannian manifold, Gilkey's theorem gives $a_2 = \frac{1}{16\pi^2}\int_{M^4} \mathrm{Tr}_V\!\left(\frac{R}{6} I_V + E\right)\sqrt{g}\,d^4x$. Since $\mathrm{Tr}_S(I_S) = 4$ and $\mathrm{Tr}_{\mathbb{C}^7}(I_{\mathbb{C}^7}) = 7$ (so $\mathrm{Tr}_V(I_V) = 28$),

$$
\mathrm{Tr}_V\!\left(\frac{R}{6} I_V + E\right)
= 28\left(\frac{1}{6} - \frac{1}{4}\right) R - 4\,\mathrm{Tr}_{\mathbb{C}^7}(D_{\mathrm{int}}^2)
= -\frac{7}{3} R - 4\,\mathrm{Tr}(D_{\mathrm{int}}^2),
$$

yielding the exact coefficient

$$
a_2(D^2) = \frac{1}{16\pi^2} \int_{M^4} \left(-\frac{7}{3} R - 4\,\mathrm{Tr}\,D_{\mathrm{int}}^2\right)\sqrt{g}\,d^4x.
$$

Matching the gravitational term $f_2 \Lambda^2 \cdot \left(-\frac{7}{48\pi^2}\right)\int R\sqrt{g}\,d^4x$ to the Euclidean Einstein–Hilbert action $-\frac{1}{16\pi G_N}\int R\sqrt{g}\,d^4x$ gives

$$
G_N = \frac{3\pi}{7 f_2 \Lambda^2}, \qquad \frac{3\pi}{7} \approx 1.346.
$$

The leading curvature coefficient counts the internal multiplicity. For an internal space of dimension $d$ the same trace replaces 7 by $d$. Terms at lower powers of the cutoff can also depend on internal eigenvalues. Adding matter requires a [specified module](../../proofs/physics/bimodule-construction#бимодульная-конструкция). The proposed KO-dimension-six module on $\mathbb C^7$ is excluded by odd dimension (T-178 [✗]).

The calculation uses a closed Riemannian manifold. On $\mathbb R\times S^3$ one must provide trace or localization hypotheses. Lorentzian evolution requires its own causal and matter assumptions. [Metric variation](./einstein-equations#3-einstein-equations-from-gap-variation)

### 2.3 Cutoff function convention {#canonical-f}

The index of $f_{2k}$ refers to $a_{2k}$. Thus $f_0$ weights volume at order $\Lambda^4$, $f_2$ weights $a_2$ at order $\Lambda^2$ and $f_4=f(0)$. For a numerical example choose [D]

$$
f(u) = e^{-u},
$$

giving $(f_0,f_2,f_4)=(1,1,1)$. At $\Lambda=M_P$ the coefficient gives $G_N\simeq1.346/M_P^2$. Conversely, matching $G_N=M_P^{-2}$ fixes $\Lambda_{\rm eff}=\sqrt{3\pi/7}\,M_P\simeq1.160\,M_P$. This uses the measured coupling as a calibration.

| Choice | $f(u)$ | $f_0$ | $f_2$ | $f_4$ | $f_0/f_2^2$ |
|---|---|---|---|---|---|
| Exponential (convention) | $e^{-u}$ | $1$ | $1$ | $1$ | $1$ |
| Gaussian | $e^{-u^2}$ | $1/2$ | $\sqrt{\pi}/2$ | $1$ | $2/\pi$ |
| Sharp cutoff | $\Theta(1-u)$ | $1/2$ | $1$ | $1$ | $1/2$ |

#### Scope of cutoff independence {#f-independence}

At fixed $f_2\Lambda^2$ the leading volume coefficient varies as $f_0/f_2^2$. The table already shows that fixing $G_N$ leaves this ratio free. The sharp cutoff row compares moments only. Its discontinuity puts it outside the smooth expansion used above. [Volume response](./cosmological-constant#теорема-спектральная-лямбда)

---

## 3. Power Counting for Polynomial Scalar Truncations {#степенной-счёт}

On an externally supplied flat 4D background, canonically normalized scalar fields have mass dimension $1$, so local polynomial interaction operators up to degree $4$ have nonnegative mass-dimension couplings (`[T for the polynomial truncation]`). This standard scalar power-counting fact does **not** prove that a nonlinear periodic phase theory, a composite metric, or four-dimensional gravity ($[G_N] = M^{-2}$) possesses a finite continuum limit.

---

## 4. Open Continuum Limit (`T-66`) {#уф-конечность}

### Which bound must survive refinement? {#теорема-уф-конечность}

**T-66 [T].** For each fixed $N$, a bounded measurable integrand on the finite torus has a finite integral. To remove the cutoff, specify the family of actions, how couplings vary with the spacing, and how the same measurable quantities are reconstructed at successive resolutions. Uniform control in this limit remains open [Pr]. A Ward identity would require a symmetry of both action and measure. The phase coordinates alone do not supply one.

---

## 5. Degrees-of-Freedom Count vs. Horizon Scaling {#степени-свободы}

On an arbitrary finite lattice of $N$ sites where each site carries $21$ phase angles on $(S^1)^{21}$, the kinematic phase-variable count is $21N$ (scaling linearly with the number of sites, i.e., with spatial volume if sites are assigned to a 3D mesh). Neither supersymmetric partners nor a Planck-scale spatial lattice are derived from UHM from the phase torus alone.

### 5.1 Comparing two area coefficients {#microscopic-area-law}

For a specified Dirac field with a common four-term Pauli–Villars regulator, let $L=\sum_i c_i m_i^2\ln m_i^2>0$ in fixed units. The continuum calculation gives the same coefficient for induced gravity and entanglement.

$$
\frac{1}{4G_{\mathrm{Sak}}}
=\frac{4\pi L}{96\pi^2}
=\frac{L}{24\pi}
=\frac{1}{4G_{\mathrm{EE}}}.
$$

For $c=(7,-14,9,-2)/7$ and $m=(1,2,3,4)$ the value is about $0.02201618$. A separate lattice calculation gives $0.022231$ and $0.022069$ at spacings $0.050$ and $0.025$. Two resolutions alone cannot establish convergence. The choice of field, regulator and geometry remains part of the model. [Perturbative checks](./einstein-equations#induced-4d-gravity)

A lost reply is insufficient evidence of a horizon. Where each successful displacement can be undone by repeating the command, every such edge has a return. A horizon claim needs a region from which no allowed future signal path reaches a specified exterior. [Return law](../../core/foundations/action-origin#transport) · [Limiting distances](../../geometry/common-limit)

## 6. Horizons, Wald Entropy, and the de Sitter Observer Algebra (`T-348`) {#информационный-парадокс}

A black-hole horizon is a global causal property of a spacetime solution. Bounded internal matrix entries $\mathrm{Gap}(i,j) \in [0,1]$ construct neither a black-hole metric, nor a singularity bound, nor a microscopic Page curve. Any information-recovery claim or opacity-to-area ansatz $S_{\mathrm{BH}} = \sum \int \mathrm{Gap}^2\,d^2\sigma$ (`[H]`) remains an unproved research program (`[Pr]`).

### 6.1 Wald entropy and exact internal trace identity {#коэффициент-gap-поправки}

For an externally supplied diffeomorphism-invariant gravitational Lagrangian $L(g_{ab}, R_{abcd})$ (depending on curvature without its derivatives) and a stationary black hole with a regular bifurcate Killing horizon $\Sigma$, [Wald's entropy formula](https://arxiv.org/abs/gr-qc/9307038) gives

$$
S_{\mathrm{Wald}} = -2\pi \int_\Sigma \frac{\partial L}{\partial R_{abcd}}\,\epsilon_{ab}\epsilon_{cd}\,dA,
$$

reducing to $A/(4G_N)$ for $L_{\mathrm{EH}} = R/(16\pi G_N)$ (`[T under supplied gravitational action and horizon solution]`). A purely internal potential or constant spectral moment with **no explicit curvature coupling** contributes zero directly to $\partial L/\partial R_{abcd}$ and does not generate $\int_\Sigma \mathrm{Gap}_{ij}^2\,dA$.

For the antisymmetric imaginary part $G = \operatorname{Im}\Gamma$ with eigenvalues $\{0, \pm i\lambda_1, \pm i\lambda_2, \pm i\lambda_3\}$ and $D = i\omega_0 G$, the exact finite-matrix trace identity is

$$
\mathrm{Tr}\,D^4 = 2\omega_0^4 \sum_{k=1}^3 \lambda_k^4,
$$

which includes closed four-step matrix walks and does **not** reduce to a sum of fourth powers of individual off-diagonal entries. Positing a direct Weyl-squared coupling $L = L_{\mathrm{EH}} + a(\Gamma) C_{abcd}C^{abcd}$ (`[H]`) with independent field coefficient $a(\Gamma)$ would yield $\Delta S = -4\pi \int_\Sigma a(\Gamma) C^{abcd}\epsilon_{ab}\epsilon_{cd}\,dA$, whose sign and magnitude depend entirely on the supplied coupling and solution.

### 6.2 Temperature in a specified background {#теорема-температура-хокинга}

On an asymptotically flat Schwarzschild background semiclassical field theory gives $T_H=\hbar c^3/(8\pi G_N M k_B)$. Substituting the T-65 normalization after converting units expresses this temperature through cutoff parameters. The background, mass and semiclassical calculation remain independent inputs. Predicting the records of evaporation would also require dynamics for the outgoing field.

### 6.3 The de Sitter observer algebra and the holon tower (`T-348 [T]+[I]`) {#алгебра-наблюдателя-де-ситтера}

In Chandrasekaran–Longo–Penington–Witten ([CLPW](https://arxiv.org/abs/2206.10780)), the dressed algebra of observables in the static patch of de Sitter space with an observer is a Type $\mathrm{II}_1$ factor whose normalized trace corresponds to the maximal-entropy empty de Sitter state.

**T-348 [T].** The infinite tensor product of $(M_7(\mathbb C),\mathrm{tr}_7)$ in the GNS representation of the product trace generates the hyperfinite type $\mathrm{II}_1$ factor. Under the split property of the matter net and the CLPW assumption $\mathcal A^H=\mathbb C$, the observer algebra is isomorphic to this factor. The normalized trace corresponds to $I/7$ on each register. In a normal state only finitely many registers can exceed purity $2/7$. Each such register contributes more than $0.344$ nat to the entropy deficit.

The same factor arises for any fixed matrix size $d\ge2$. Identifying registers with physical systems remains an interpretation [I]. Matching $M\ln7=S_{\rm dS}$ at the assumed $S_{\rm dS}=3.263\times10^{122}$ gives $M\simeq1.677\times10^{122}$. This simply expresses the input cosmological constant in register units. [Full conditions](../../proofs/dynamics/emergent-time#t-348)

For a finite register of $M$ sites the matrix size is $7^M$, always odd. A full matrix algebra of even size therefore cannot be isomorphic to this register algebra. Matching an entropy alone leaves the physical meaning of its observables undetermined.

## 7. Open problems {#открытые-проблемы}

A physical theory still needs a controlled continuum limit, causal dynamics for the measured geometry and a matter coupling that predicts responses beyond the calibration set. Restrictions found for one regulator, one lattice or one spectral action apply to that construction. [Required measurements](./emergent-geometry#probes)

## Related Documents

- [Einstein Equations](/docs/physics/gravity/einstein-equations) — conditional variation on supplied 4D geometry (`T-65`) and failure of the Gap metric bridge
- [Emergent Geometry](/docs/physics/gravity/emergent-geometry) — state distinguishability, charge spectra, and operational distance
- [Cosmological Constant](/docs/physics/gravity/cosmological-constant) — volume-response identifiability and open sign/magnitude of $\Lambda$ (`T-70`, `T-254`)
- [$\Lambda$ Budget](/docs/proofs/gap/lambda-budget) — identifiability proof and conditional spectral bounds
- [Emergent Manifold](/docs/proofs/physics/emergent-manifold) — product triple (`T-120`) and its supplied-geometry assumptions
- [Emergent Time §11.5](/docs/proofs/dynamics/emergent-time#t-348) — de Sitter observer algebra and the holon tower (`T-348`)
- [Common Limiting Metric](/docs/geometry/common-limit) — constructive operational scaling limits on networks
