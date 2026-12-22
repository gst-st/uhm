---
sidebar_position: 2
title: "Berry Phase and Topological Protection"
slug: /physics/cosmology-phys/berry-phase
description: How to test a geometric phase and what orbit topology and Fano symmetry fix.
---

# Berry Phase and Topological Protection

Transport an isolated eigenstate around a closed loop and compare it with a reference arm. Traverse the loop again in reverse, keeping the same time spent at each parameter. In the adiabatic limit the dynamical phase is the same and the geometric phase changes sign. The difference is **twice the geometric phase modulo $2\pi$**. This comparison alone leaves a $\pi$ ambiguity. To recover the phase modulo $2\pi$ we can calibrate the dynamical phase separately.

This test needs a controlled Hamiltonian, an isolated eigenline throughout the loop, a coherent reference and a check of adiabaticity, for instance by repeating the run more slowly. An octonion multiplication table supplies none of these controls.

## 1. Berry Connection and Holonomy

Let $\lambda \in M$ parametrize a smooth family of Hamiltonians $H_{\mathrm{eff}}(\lambda)$ with an isolated, nondegenerate normalized eigenstate $|n(\lambda)\rangle$. Along a closed loop $\gamma: [0,T] \to M$, adiabatic transport accumulates the geometric Berry phase

$$
\Phi_B = \oint_\gamma \mathcal{A}(\lambda) \cdot d\lambda \pmod{2\pi}, \qquad
\mathcal{A}(\lambda) = i\langle n(\lambda)|\nabla_\lambda|n(\lambda)\rangle.
$$

Use a periodic choice of normalized eigenvector along the loop or include the endpoint phase. In a compatible gauge over a spanning surface $\Sigma$, Stokes' theorem gives $\oint_{\partial\Sigma}\mathcal A=\int_\Sigma\mathcal F\bmod 2\pi$. A contractible loop can enclose nonzero curvature. Conversely a globally constant eigenvector gives zero phase even on a noncontractible loop.


## 2. Homotopy of $G_2$ Orbits (`T-25`, `T-69`)

For any closed subgroup $H$ of the compact, simply connected 14-dimensional Lie group $G_2$, the orbit dimension is $\dim(G_2/H) = 14 - \dim H$ (`[T under a specified group action]`), giving for example $G_2/\mathrm{SU}(3) \cong S^6$ (stabilizer of a unit imaginary octonion) and the 12-dimensional flag manifold $G_2/T^2$.

**Theorem T-25 / T-69 (Homotopy of the $G_2$ flag orbit) `[T for the specified target]`.**
Use $\pi_1(G_2)=\pi_2(G_2)=0$ and connectedness of $T^2$. The long exact homotopy sequence of $T^2\to G_2\to G_2/T^2$ gives

$$
\pi_1(G_2/T^2) = 0, \qquad \pi_2(G_2/T^2) \cong \pi_1(T^2) = \mathbb{Z}^2.
$$

The two integers classify based maps $S^2\to G_2/T^2$ up to homotopy. A field model must supply a sphere, boundary data and such a map. To infer protection one also needs an energy cost for the allowed ways to change it.

---

## 3. Positivity Bounds (`T-80`) and Canonical Singer Cyclic Fano Table {#секторная-gap-граница}

### What positivity bounds {#теорема-секторная-gap-граница}

**T-80 [T].** The order-two principal minors of $\Gamma$ give $|\gamma_{ij}|^2\le\Gamma_{ii}\Gamma_{jj}$. For a nonzero entry, $\mathrm{Gap}(i,j)=|\sin\theta_{ij}|\in[0,1]$. At zero coherence the phase is undefined. The pure state $(|i\rangle+i|j\rangle)/\sqrt2$ attains both upper bounds on its pair. [Phase measurements](../dual-aspect/gap-semantics)

A numerical hierarchy between pairs involving $O$ and the remaining pairs is conditional on supplied amplitudes (SV) [C]. The real coordinate triples do not transform as the complex colour multiplets (T-48a [✗], T-45b [✗]).

### The cyclic Singer table

Use $(A,S,D,L,E,U,O)=(1,2,3,4,5,6,7)$. In the [chosen frame](../gauge-symmetry/g2-structure) the middle column gives the multiplication $e_i e_j=e_k$. The right column retains incidence only.

| # | Cyclic index triple | Canonical axis triple |
|---|---|---|
| 1 | $(1, 2, 4)$ | $\{A, S, L\}$ |
| 2 | $(2, 3, 5)$ | $\{S, D, E\}$ |
| 3 | $(3, 4, 6)$ | $\{D, L, U\}$ |
| 4 | $(4, 5, 7)$ | $\{L, E, O\}$ |
| 5 | $(5, 6, 1)$ | $\{E, U, A\}$ |
| 6 | $(6, 7, 2)$ | $\{U, O, S\}$ |
| 7 | $(7, 1, 3)$ | $\{O, A, D\}$ |

---

## 4. Flat directions and critical exponents

For a smooth $G_2$-invariant potential with a critical point on an orbit $G_2/H$, the $14 - \dim H$ directions tangent to the orbit lie in the kernel of the Hessian (`[T under a specified smooth invariant action]`). Interpreting these flat directions as physical Goldstone bosons requires a field-theoretic kinetic term and dispersion relation.

A critical exponent also depends on the potential transverse to these flat directions. The universal transition claim T-160 [✗] fails. In T-161 [T], an even scalar mean-field potential $a x^2+b x^4+c x^6$ with $b=0$, $c>0$ gives $|x|=(-a/3c)^{1/4}$ at a nonzero minimum for $a<0$. A strictly positive $b$ changes the leading exponent to $1/2$ near $a=0$. Orbit dimension alone cannot distinguish these cases.

## 5. Can the proposed terms produce a phase? {#9-опровержение-cs-вывода}

### A periodic derivative

**T-17 [T].** Write the connection on a one-dimensional base as $\mathcal A(\tau)\,d\tau$, with $\mathcal A(\tau)=\sum_a A_a(\tau)T_a$ and $\mathrm{Tr}(T_aT_b)=\kappa\delta_{ab}$. Its cubic wedge vanishes since $d\tau\wedge d\tau=0$. The proposed quadratic expression is an exact derivative

$$
CS_1[\mathcal{A}] = \frac{1}{2}\mathrm{Tr}(\mathcal{A}\,\dot{\mathcal{A}}) = \frac{\kappa}{2}\sum_{a=1}^{14} A_a \dot{A}_a = \frac{d}{d\tau}\!\left(\frac{\kappa}{4}\sum_{a=1}^{14} A_a^2\right).
$$

Its integral vanishes for periodic coefficients $A_a$. This tests that particular expression. A general connection on a circle can still have nontrivial holonomy.

### 5.2 Reality of the Keldysh trace (`T-85 [✗]`) {#теорема-l-top-кельдыш}

For positive definite density matrices $\rho_+, \rho_-$ and any Hermiticity-preserving generator $\mathcal{L}$, both $\log \rho_-$ and $\mathcal{L}(\rho_+)$ are Hermitian. Because $\overline{\mathrm{Tr}(AB)} = \mathrm{Tr}(BA) = \mathrm{Tr}(AB)$ for every pair of Hermitian matrices $A, B$,

$$
\operatorname{Im}\mathrm{Tr}\!\left[\rho_+ \log \rho_- - \mathcal{L}(\rho_+)\log \rho_-\right] \equiv 0.
$$

The proposed Keldysh term gives zero (T-85 [✗]). This calculation uses products of two Hermitian matrices in each trace. The same reasoning does not extend to arbitrary products of three or more.

---

## 6. Finite Collineation Symmetry $\mathrm{PSL}(2,7)$ and Selected Bilinear Winding Forms

Use unordered edge labels $n_{ij}=n_{ji}$ and let $x,y,z$ be the three labels on one line. The 21 edges split into seven disjoint blocks. The [incidence group](../gauge-symmetry/fano-selection-rules#psl2-7-fano-bridge) of order 168 permutes the labels. General octonion automorphisms can change coherence magnitudes, so their conjugation action does not restrict to a generic fixed-modulus phase torus.

### Ranks of three conventions [T]

| Sum | Terms | Polynomial on one line | Total Hessian rank |
|---|---|---|---|
| All permutations with alternating signs | 42 | $0$ | 0 |
| Three cyclic terms with line sign $\varepsilon_\ell=\pm1$ | 21 | $\varepsilon_\ell(xy+yz+zx)$ | 21 |
| One ordered term | 7 | $xy$ | 14 |

In the first row the even and odd sums cancel. In the second the Hessian is $\varepsilon_\ell(J_3-I_3)$, with eigenvalues $2\varepsilon_\ell,-\varepsilon_\ell,-\varepsilon_\ell$. Here $J_3$ has all entries one. With equal positive signs one recovers the multiplicities 7 and 14 of T-162. The matrix of the quadratic form is **half** this Hessian. In the last row the omitted variable supplies one null direction per line, and cycling the vertices changes the term.

### 6.3 Scope of bilinear form selection (`T-20`) {#единственность-билинейной-формы-bb}

**Theorem T-20 (`[T in the off-diagonal one-line ansatz]`).**
Permuting the three edge variables leaves exactly two independent quadratic invariants. The general $S_3$-invariant form is

$$
Q(x_1, x_2, x_3) = a(x_1^2 + x_2^2 + x_3^2) + b(x_1 x_2 + x_2 x_3 + x_3 x_1).
$$

Excluding squares ($a=0$), excluding couplings between lines and choosing equal weights leaves one coefficient. With this choice the normalized finite Gauss sum over residues modulo seven has magnitude $7^{-21/2}\approx10^{-8.87}$. The Gaussian weight at $S_0=20$ concentrates on zero winding and gives a relative reduction of only $1.34\times10^{-16}$ (T-19). The measures in these two calculations differ. [Direct comparison](../dual-aspect/zeta-regularization)

---

## Related Documents

- [Octonions and the Fano plane](/docs/physics/gauge-symmetry/g2-structure) — canonical Singer cyclic table and $G_2$
- [Noether charges](/docs/physics/gauge-symmetry/noether-charges) — exact spectrum of $F_{21}$ (`T-162`)
- [Cosmological constant](/docs/physics/gravity/cosmological-constant#7-сумма-гаусса-для-фано-фаз) — Gauss sum at $S_0 = 20$ (`T-19`)
- [Dark matter](/docs/physics/cosmology-phys/dark-matter) — refutation of $O$-parity and coordinate-triple partitions
- [Zeta regularization](/docs/physics/dual-aspect/zeta-regularization) — lattice sum and `T-20`
