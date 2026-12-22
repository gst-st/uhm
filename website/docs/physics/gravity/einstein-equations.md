---
sidebar_position: 2
title: "Einstein Equations in a Supplied Four-Dimensional Geometry"
slug: /physics/gravity/einstein-equations
description: Which geometry enters the spectral action, which field equations follow, and what a network can measure.
---

# Einstein Equations in a Supplied Four-Dimensional Geometry

Varying the Einstein–Hilbert action gives a field equation for the metric. To predict this equation from UHM we would need to identify the metric measured by independent probes, obtain an action for its changes and determine how matter couples to it. The spectral calculation starts with a metric already present in the Dirac operator. [What two probes can test](./emergent-geometry#probes)

<a id="1-эмерджентная-метрика-из-когерентностей"></a>

## 1. A trial metric and its reference frame {#1-emergent-metric-from-coherences}

Fix a unit imaginary octonion $e_O$. Its stabilizer $\mathrm{SU}(3)$ acts irreducibly on the orthogonal real six-plane. Only the complexification splits as $\mathbf{3}\oplus\bar{\mathbf{3}}$. Choosing three real axes alongside $e_O$ thus fixes an extra frame. The proposed invariant coordinate split fails (T-48a [✗]). [Representation](../../core/foundations/spacetime#теорема-секторная-декомпозиция)

Consider a proposed readout [H] with four groups of indices and background $\eta=\mathrm{diag}(+1,-1,-1,-1)$

$$
g_{\mu\nu}(x) = \eta_{\mu\nu} + h_{\mu\nu}(x), \qquad
h_{\mu\nu}(x) = \sum_{i \in \mu,\, j \in \nu} |\gamma_{ij}|^2\,\mathrm{Gap}(i,j)^2.
$$

Each summand extends to zero coherence as $(\operatorname{Im}\gamma_{ij})^2$. Rephase one basis vector to make a nonzero coherence real. That summand vanishes although the physical state is unchanged. The formula thus needs a [phase reference](../dual-aspect/gap-semantics) and a transformation law for comparing sites. Even with these inputs it assumes the coordinates $x$. For symmetric $h$ with $\|h\|_{\rm op}<1$ the signature follows from the background by continuity. The [spectral distance](./emergent-geometry) also uses a metric already present in the manifold Dirac operator.

<a id="2-проекция-gap-действия-на-4d"></a>

## 2. What a spin-two field requires {#2-projection-of-the-gap-action-onto-4d}

The standard four-dimensional Einstein–Hilbert action with matter,

$$
S_{\mathrm{eff}} = \frac{1}{16\pi G}\int (R - 2\Lambda)\sqrt{-g}\,d^4x + S_{\mathrm{matter}}[g, \phi],
$$

already assumes a four-dimensional smooth manifold, a Lorentzian metric $g_{\mu\nu}$, and matter fields $\phi$. Partitioning the 21 internal pairs of $\mathbb{C}^7$ into 6 and 15 after choosing four axes is an index count that yields neither local spin-2 gauge symmetry nor a physical matter action.

<a id="21-цепочка-вывода-проекции-т"></a>

### 2.1 The missing spin-2 symmetry {#21-derivation-chain-for-the-projection-t}

Test a constant perturbation. The linearized curvature vanishes because every second derivative vanishes. An algebraic potential $V_2(\theta)$ can stay nonzero. This rules out the proposed universal identification (T-74 [✗]). Replacing a time derivative by four spacetime derivatives would itself require a field theory.

<a id="лемма-линеаризованный-мост"></a>

Setting $h_{\mu\nu}=2\,\mathrm{Re}\,\delta\gamma_{\mu\nu}/\varepsilon_0$ on the six off-diagonal pairs gives six real numbers for a tensor with ten independent entries. To treat this as a gauge choice one would need the symmetry $h_{\mu\nu}\mapsto h_{\mu\nu}+\partial_\mu\xi_\nu+\partial_\nu\xi_\mu$. Independent scalar kinetic terms lack the trace and mixed derivatives that give the Fierz–Pauli action this symmetry.

Using the desired field equation to supply the missing matter coupling would assume the result. We can still test the proposed normalization $G_N^{(\mathrm{ST})}=4\pi\mu^2/\varepsilon_0^2$ as a separate hypothesis. For dimensionless $\varepsilon_0$, this $\mu$ has units of inverse energy in natural units.

<a id="3-уравнения-эйнштейна-из-gap-вариации"></a>

## 3. Conditional Einstein–Hilbert Variation on a Supplied 4D Spin Manifold {#3-einstein-equations-from-gap-variation}

**T-65 [T].** Take the product of the spin Dirac operator on a closed four-dimensional Riemannian spin manifold with a constant finite Hermitian operator on $\mathbb C^7$. For a smooth rapidly decreasing cutoff with moment $f_2>0$, the leading curvature term in the expansion of $\mathrm{Tr}\,f(D^2/\Lambda_{\rm cut}^2)$ is $-7 f_2\Lambda_{\rm cut}^2\int R\sqrt g\,d^4x/(48\pi^2)$. Matching the [Euclidean coefficient](./quantum-gravity#теорема-полное-спектральное-действие) to $-1/(16\pi G_N)$ gives

$$
G_N = \frac{3\pi}{7 f_2 \Lambda_{\mathrm{cut}}^2}.
$$

Only the multiplicity seven of the internal register enters this leading curvature coefficient. The term proportional to $\mathrm{Tr}\,D_{\rm int}^2$ in the same heat coefficient multiplies volume.

For a Lorentzian Einstein–Hilbert action with matter on a supplied 4-manifold, varying with respect to $g^{\mu\nu}$ (with standard Gibbons–Hawking–York boundary terms) gives

$$
G_{\mu\nu} + \Lambda g_{\mu\nu} = 8\pi G\,T_{\mu\nu}, \qquad
T_{\mu\nu} = -\frac{2}{\sqrt{-g}}\frac{\delta S_{\mathrm{matter}}}{\delta g^{\mu\nu}}.
$$

On a solution with constant $G,\Lambda$ and $G\ne0$, the contracted Bianchi identity implies $\nabla_\mu T^{\mu\nu}=0$. Varying higher-curvature terms of the full spectral expansion can modify this second-order field equation.

### 3.0 Comparison with the Connes–Chamseddine spectral action {#сравнение-connes-chamseddine}

The common curvature term comes from the four-dimensional Dirac operator. Compare the real internal algebras $\mathbb C\oplus\mathbb H\oplus M_3(\mathbb C)$ and $\mathbb C\oplus M_3(\mathbb C)\oplus M_3(\mathbb C)$. Their centres have real dimensions five and six, precluding Morita equivalence (T-175a [✗]). The seven-dimensional space cannot support the required KO-dimension-six bimodule (T-178 [✗]). A [separate matter module](../../proofs/physics/bimodule-construction#бимодульная-конструкция) supplies the representations and Yukawa matrices.

### 3.1 Exact Quantum Fisher Information Pair Lemma (`T-264`) {#взаимность-обучаемость-гравитация}

Consider measuring a phase in a seven-level register. The Fisher information for this experiment can be calculated without gravitational assumptions.

#### Theorem T-264 (QFI pair lemma and eigenvalue sandwich) {#теорема-информационно-гравитационная-взаимность}

**(a) Exact pair lemma `[T]`.** For any state $\Gamma \in \mathcal{D}(\mathbb{C}^7)$ whose $(i,j)$-block is decoupled (arbitrary populations $p = \Gamma_{ii} > 0$, $q = \Gamma_{jj} > 0$, coherence $g = \gamma_{ij}$ up to the PSD boundary $|g|^2 \le pq$), the quantum Fisher information along the phase-shift tangent $X_{ij} = \partial\Gamma/\partial\theta_{ij} = i[\Pi_i, \Gamma]$ (a passport-charge generator, `T-260`) is **exactly**

$$
\mathrm{QFI}(\theta_{ij}) = \frac{4\,|\gamma_{ij}|^2}{\Gamma_{ii} + \Gamma_{jj}}, \qquad
g_{\mathrm{Bures}}(\partial_{\theta_{ij}}, \partial_{\theta_{ij}}) = \frac{1}{4}\,\mathrm{QFI}(\theta_{ij}),
$$

independently of population imbalance at fixed sum $p+q$ and fixed $|g|$. If $g=0$, the phase rotation leaves the block unchanged and the information is zero. Otherwise $R>0$ in the calculation below. Terms with $\lambda_m+\lambda_n=0$ are omitted in the spectral formula.

*Proof.* Diagonalizing the decoupled $2\times 2$ block yields eigenvalues $\lambda_\pm = \frac{p+q}{2} \pm R$ with $R = \sqrt{(p-q)^2/4 + |g|^2}$. In the eigenbasis, $X = i[\Pi_i, \Gamma]$ is purely off-diagonal with $|X_{+-}|^2 = (\lambda_+ - \lambda_-)^2 |\langle +|\Pi_i|-\rangle|^2 = 4R^2 \cdot \frac{|g|^2}{4R^2} = |g|^2$. Substituting into the SLD formula $\mathrm{QFI}_\Gamma(X) = 2\sum_{m,n} |X_{mn}|^2 / (\lambda_m + \lambda_n)$ gives

$$
\mathrm{QFI}(\theta_{ij}) = 2 \cdot \frac{2\,|g|^2}{\lambda_+ + \lambda_-} = \frac{4\,|g|^2}{p + q},
$$

with $R$ cancelling identically. $\blacksquare$

**(a′) Unconditional eigenvalue sandwich `[T]`.** For every full-rank $\Gamma \in \mathcal{D}(\mathbb{C}^7)$ and Hermitian tangent $X$, the spectral formula $\mathrm{QFI}_\Gamma(X) = 2\sum_{m,n} |X_{mn}|^2 / (\lambda_m + \lambda_n)$ immediately yields

$$
\frac{\|X\|_{\mathrm{HS}}^2}{\lambda_{\max}(\Gamma)}
\;\le\; \mathrm{QFI}_\Gamma(X) \;\le\;
\frac{\|X\|_{\mathrm{HS}}^2}{\lambda_{\min}(\Gamma)}.
$$

On a coupled $7\times 7$ state, the **pair-only** tangent ($X_{ij} = i\gamma_{ij}$, $X_{ji} = -i\gamma_{ji}$, $\|X\|_{\mathrm{HS}}^2 = 2|\gamma_{ij}|^2$) and the **full passport charge** ($X_i = i[\Pi_i, \Gamma]$, $\|X_i\|_{\mathrm{HS}}^2 = 2\sum_{k\ne i}|\gamma_{ik}|^2$) coincide only when row $i$ carries no other coherences (for example, $\Gamma = I_3/3 + (E_{02}+E_{20})/12$ has $\gamma_{01}=0$ yet $\mathrm{QFI}(X_0)=1/24 > 0$). If $\delta = \max_i\bigl(|\Gamma_{ii} - 1/7| + \sum_{j\ne i}|\gamma_{ij}|\bigr) < 1/7$, Gershgorin's theorem gives $|\lambda_k - 1/7| \le \delta$, so for any $X \neq 0$ the relative deviation of $\mathrm{QFI}_\Gamma(X)$ from $7\|X\|_{\mathrm{HS}}^2$ is bounded by $7\delta/(1 - 7\delta)$.

**T-264(b) [C].** Prepare a separate isolated block for each tested pair with $p=q=1/7$. Average the squared moduli over these trials, $\varepsilon_0^2=\langle|g|^2\rangle>0$. Then $\langle\mathrm{QFI}\rangle=14\varepsilon_0^2$. Multiplying by the assumed $4\pi\mu^2/\varepsilon_0^2$ gives $56\pi\mu^2$. The cancellation tests the algebra of the two formulas. It supplies no measurement of $G_N$. Equal populations in a single coupled state would not justify averaging the isolated-block formula.

<a id="33-согласованность-двух-определений-g-т"></a>

### 3.2 Independence of candidate $G_N$ normalizations {#33-consistency-of-the-two-definitions-of-g-t}

Equating the assumed bridge normalization $4\pi\mu^2/\varepsilon_0^2$ with the spectral-action coefficient $3\pi/(7 f_2 \Lambda_{\mathrm{cut}}^2)$ merely imposes a constraint on independent input parameters $(\mu, \varepsilon_0, f_2, \Lambda_{\mathrm{cut}})$. No derived matching expansion or $O(\mathrm{Gap}^4)$ error bound exists.

### 3.3 Limitations of Lovelock's theorem {#34-ограничения-аргумента-лавлока}

Lovelock's theorem (`T-121`) classifies local, diffeomorphism-covariant, symmetric, divergence-free tensors constructed from a metric and at most its second derivatives on an *externally supplied* 4-manifold (`T-120`). It singles out $G_{\mu\nu}$ and $g_{\mu\nu}$ in four dimensions without fixing $G_N$, $\Lambda$, or $S_{\mathrm{matter}}$. No nontrivial $\mathrm{SU}(3) \to \mathrm{SO}(3)$ projection exists to transfer Lovelock's theorem to internal phases ([Emergent Manifold](/docs/proofs/physics/emergent-manifold#теорема-лавлок-замыкание)).

---

<a id="4-тензор-энергии-импульса-из-gap"></a>

## 4. Stress–Energy Tensor and Non-Perturbative Spectral Scope {#4-energy-momentum-tensor-from-gap}

For a *supplied* homogeneous scalar matter action $S_{\mathrm{matter}}[g,\theta]$ on a 4D FLRW background with kinetic energy $K = \sum \frac{m_{ij}}{2}\dot\theta_{ij}^2$ and potential $V(\theta)$, standard variation gives $\rho = T_{00} = K + V$, $p = K - V$, equation of state $w = (K-V)/(K+V)$ (approaching $w \to -1$ when $K \ll V$), and covariant conservation $\nabla_\mu T^{\mu\nu} = 0$.

For an energy scale $E_*=10^{-3}\,\mathrm{eV}$ one has $E_*^4=10^{-48}\,\mathrm{GeV}^4$. Matching the example density $2.6\times10^{-47}\,\mathrm{GeV}^4$ would require a factor of 26 at that scale. A mean $\langle\mathrm{Gap}^2\rangle=0.1$ has no units and requires its own normalization and phase reference. Choosing parameters to match the density calibrates the [cosmological readout](./cosmological-constant#теорема-стадия-вселенной) (T-266 [H]).

### Scope of non-perturbative spectral evaluation (`T-184`) {#непертурбативная-извлекаемость}

**Theorem T-184 (`[T under supplied finite Hermitian matrix or compact elliptic Dirac operator, geometry and cutoff]`).**
For a supplied finite Hermitian matrix $D$, exact matrix diagonalization evaluates $\mathrm{Tr}\,f(D^2/\Lambda^2)$ without perturbative loop expansion. For a supplied elliptic Dirac operator on a compact Riemannian manifold with smooth cutoff $f$, heat-kernel asymptotics determine the large-$\Lambda$ expansion under standard analytic hypotheses.

The finite trace is a sum over the supplied eigenvalues. A large-cutoff asymptotic expansion instead controls successive orders as the cutoff grows. Removing it requires [uniform estimates](./quantum-gravity#уф-конечность) for a specified family.

---

## 5. Testing induced gravity in a specified model {#induced-4d-gravity}

A second calculation starts with a four-dimensional Dirac field, a background metric perturbation $h$, a spin connection and Pauli–Villars regularization. Set the bare Einstein–Hilbert term to zero. Compare induced coefficients with the expansion of the Einstein–Hilbert action in the same variables. These are numerical comparisons at selected inputs in model units.

| Quantity | Calculation | Reference |
|---|---|---|
| Quadratic coefficient $1/(64\pi G_N)$ | $0.005885$ | $0.005889$ |
| Cubic variation at momenta $(1,2,-3)$ | $0.001751923-0.001751910$ | $0$ |
| Mixed quartic term $h_+h_\times h_{13}h_{02}$ | $0.00021892$ | $0.00021900$ |

Changing the connection coefficient from $-1/4$ to zero changes a quartic symmetry residual from $-2.61\times10^{-8}$ to $-0.00226$. This control detects sensitivity to the chosen coupling. Tests at selected momenta and polarizations cannot establish a tensor identity for arbitrary fields, a continuum limit or the physical value of $G_N$. [Regulator and area coefficient](./quantum-gravity#microscopic-area-law)

## 6. What a network can establish

Vary the matter preparation after calibrating the probes. A physical field equation would have to predict how the travel times change with the source. The network results establish the conditions for comparing those measurements.

- [Response Metric](/docs/geometry/response-metric) — directed and symmetric distances from minimal intervention cost and first-arrival timing
- [Common Limiting Metric](/docs/geometry/common-limit) — scaling limits of network probe metrics (rings and asynchronous products)
- [Verified Network Results](/docs/reference/network-results) — machine-checked Lean and Verum theorems on operational distances, gauge transport, and foundational bounds
