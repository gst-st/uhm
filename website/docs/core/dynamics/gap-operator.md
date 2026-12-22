---
sidebar_position: 7
title: "Gap Operator"
slug: /core/dynamics/gap-operator
description: "Skew matrix, rotation planes, spectral norms and the octonionic decomposition"
---

# Gap Operator

The [coherence matrix](./coherence-matrix) records both the magnitude and the phase of each nonzero entry. The [pairwise Gap](/docs/core/dynamics/coherence-matrix#мера-зазора) discards amplitude and sign. The operator $G=\operatorname{Im}\Gamma$ keeps the signed imaginary part. A weak imaginary coherence and a strong one can have the same phase Gap and different contributions to $\|G\|_F^2$.


The Gap operator $\hat{\mathcal{G}}$ is the central object of [Gap dynamics](/docs/core/dynamics/gap-dynamics), formalizing the **antisymmetric part** of the [coherence matrix](/docs/core/dynamics/coherence-matrix) $\Gamma$. It measures the total opacity of the system and belongs to the Lie algebra $\mathfrak{so}(7)$, linking [dual-aspect semantics](/docs/physics/dual-aspect/gap-semantics) with the [G₂ structure](/docs/physics/gauge-symmetry/g2-structure).

<a id="конвенции-gap"></a>

:::warning Gap notation conventions

| Notation | Meaning | Formula |
|-------------|----------|---------|
| $\hat{\mathcal{G}}$ | Gap **operator** | $\hat{\mathcal{G}} = \mathrm{Im}(\Gamma) \in \mathfrak{so}(7)$ |
| $\mathrm{Gap}(i,j)$ | Gap **between dimensions** $i,j$ | $\lvert\sin(\arg(\gamma_{ij}))\rvert$ |
| $\mathcal{G}_{\text{total}}$ | **Total** Gap | $2(\lambda_1^2 + \lambda_2^2 + \lambda_3^2)$ |
| $\mathrm{Gap}_{AB}^F(i,j)$ | [Connected array](./composite-systems#межсистемный-gap) | $\lvert\sin(\arg K_{ij})\rvert$ for $K_{ij}\ne0$ |

In this document $\hat{\mathcal{G}}$ denotes the Gap operator (antisymmetric matrix); $\mathcal{G}_{\text{total}}$ denotes its total magnitude.
:::

#### Convention: vanishing coherence {#конвенция-нулевой-когерентности}

**[D]** At exactly $\gamma_{ij}=0$, the phase is mathematically undefined. At a nonzero entry its argument remains defined even if small. A chosen experimental cutoff $\varepsilon_{\min}$ may exclude weak entries from reporting and assign $\mathrm{Gap}_{\rm op}(i,j):=1$ below the cutoff. That diagnostic convention is discontinuous and does not assert a mathematical limit $|\sin\arg\gamma|\to1$ as $\gamma\to0$: approaching along a real ray gives zero. The exact weighted identity uses the unthresholded phase at nonzero entries, $|G_{ij}|=|\gamma_{ij}|\,|\sin\arg\gamma_{ij}|$, with zero at the zero entry. It generally fails with $\mathrm{Gap}_{\rm op}$ below a nonzero cutoff. Per-pair phase diagnostics depend on the chosen frame; triple products can be rephasing invariant without thereby becoming holonomy of a supplied connection. Phenomenological interpretations of cutoff crossings are [I/H].

---

## 1. Definition {#определение}

### 1.1 Basic definition

:::tip Definition (Gap operator) [T]
For a Hermitian coherence matrix $\Gamma \in \mathcal{D}(\mathbb{C}^7)$, $\Gamma^\dagger = \Gamma$, the **Gap operator** is defined as:

$$
\hat{\mathcal{G}} := \frac{1}{2i}(\Gamma - \Gamma^T) = \mathrm{Im}(\Gamma)
$$

— the entrywise imaginary part, a real skew-symmetric matrix.
:::

Since $\Gamma^\dagger = \Gamma$ (Hermiticity), the transposed matrix $\Gamma^T = \Gamma^*$ (complex conjugate), hence:

$$
\hat{\mathcal{G}} = \frac{\Gamma - \Gamma^*}{2i} = \mathrm{Im}(\Gamma)
$$

Matrix elements:

$$
\hat{\mathcal{G}}_{ij} = \mathrm{Im}(\gamma_{ij}) = |\gamma_{ij}| \cdot \sin(\theta_{ij})
$$

where $\theta_{ij} = \arg(\gamma_{ij})$ is the phase of the coherence.

### 1.2 Relation to the Gap measure

For a pair of dimensions $(i, j)$ the gap measure is $\mathrm{Gap}(i,j) = |\sin(\theta_{ij})|$, therefore:

$$
|\hat{\mathcal{G}}_{ij}| = |\gamma_{ij}| \cdot \mathrm{Gap}(i,j)
$$

The Gap operator combines **connection strength** $|\gamma_{ij}|$ and **opacity** $\mathrm{Gap}(i,j)$ into a single object.

:::info Necessity of complex Γ [T-132]
At a nonzero coherence, a nonzero phase Gap **requires** a nonzero imaginary part: for $\gamma_{ij} \in \mathbb{R}$ the measure $\mathrm{Gap} = |\sin(\arg(\gamma_{ij}))| = 0$ identically. Details: [T-132 [T]](/docs/proofs/consciousness/operationalization#t-132).
:::

### 1.3 Full table of 21 coherence pairs {#таблица-21-пара}

$\binom{7}{2} = 21$ pairs of dimensions define 21 coherences $\gamma_{ij}$, each lying on exactly one [Fano line](/docs/physics/gauge-symmetry/fano-selection-rules):

| Pair | Fano line | Label group | Interpretation [I] |
|:---:|:---:|:---:|:---|
| $(A,S)$ | $\{A,S,L\}$ | $X$-$X$ | Articulation structure |
| $(A,D)$ | $\{O,A,D\}$ | $X$-$X$ | Dynamic articulation |
| $(S,D)$ | $\{S,D,E\}$ | $X$-$X$ | Structural dynamics |
| $(L,E)$ | $\{L,E,O\}$ | $Y$-$Y$ | Logic of interiority |
| $(L,U)$ | $\{D,L,U\}$ | $Y$-$Y$ | Logical unity |
| $(E,U)$ | $\{E,U,A\}$ | $Y$-$Y$ | Interiority–unity channel |
| $(A,L)$ | $\{A,S,L\}$ | $X$-$Y$ | Articulation of logic |
| $(A,O)$ | $\{O,A,D\}$ | $O$-link | Observation of articulation |
| $(L,O)$ | $\{L,E,O\}$ | $O$-link | Logical foundation |
| $(S,E)$ | $\{S,D,E\}$ | $X$-$Y$ | Structure of interiority |
| $(S,O)$ | $\{U,O,S\}$ | $O$-link | Structural foundation |
| $(E,O)$ | $\{L,E,O\}$ | $O$-link | **Regenerative channel** ($\kappa_0$) |
| $(D,U)$ | $\{D,L,U\}$ | $X$-$Y$ | Dynamics of unity |
| $(D,O)$ | $\{O,A,D\}$ | $O$-link | Dynamic foundation |
| $(U,O)$ | $\{U,O,S\}$ | $O$-link | **Clock channel** ($\kappa_0$) |
| $(A,E)$ | $\{E,U,A\}$ | $X$-$Y$ | Articulation of experience |
| $(A,U)$ | $\{E,U,A\}$ | $X$-$Y$ | Articulation of unity |
| $(S,L)$ | $\{A,S,L\}$ | $X$-$Y$ | Structural logic |
| $(S,U)$ | $\{U,O,S\}$ | $X$-$Y$ | Structural unity |
| $(D,E)$ | $\{S,D,E\}$ | $X$-$Y$ | Dynamics of interiority |
| $(D,L)$ | $\{D,L,U\}$ | $X$-$Y$ | Dynamic logic |

The [multiplication table](/docs/physics/gauge-symmetry/g2-structure#12-таблица-фано-линий) here uses the index order $A,S,D,L,E,U,O$. The label groups $X=\{A,S,D\}$ and $Y=\{L,E,U\}$ have three internal pairs each, nine cross pairs and six remaining pairs touching $O$. Neither real triple is $SU(3)$-invariant. The $\mathbf3$ and $\bar{\mathbf3}$ representations arise after complexification. The respective scales $0.06,10^{-17},0,1$ are estimates conditional on (SV).

---

## 2. Algebraic properties {#свойства}

:::tip Theorem 2.1 (Properties of the Gap operator) [T]
**(a)** $\hat{\mathcal{G}}$ is a real **antisymmetric** matrix: $\hat{\mathcal{G}}^T = -\hat{\mathcal{G}}$.

**(b)** The eigenvalues, counting multiplicity, are $0,\pm i\lambda_1,\pm i\lambda_2,\pm i\lambda_3$ with $\lambda_k\ge0$.

**(c)** $G\in\mathfrak{so}(7)$ generates a one-parameter subgroup $e^{\epsilon G}$ of $SO(7)$.

**(d)** Total Gap:

$$
\mathcal{G}_{\text{total}} := \|\hat{\mathcal{G}}\|_F^2 = 2\sum_{i<j} \mathrm{Im}(\gamma_{ij})^2 = 2\sum_{i<j} |\gamma_{ij}|^2 \cdot \mathrm{Gap}(i,j)^2
$$

:::

### Convention for the norm $\mathcal{G}_{\text{total}}$ {#g-total-definition}

:::warning Norm convention [D]
$\mathcal{G}_{\text{total}}$ is defined as the **full** Frobenius norm (counting both pairs $(i,j)$ and $(j,i)$): $\mathcal{G}_{\text{total}} = \|\hat{\mathcal{G}}\|_F^2 = \sum_{i,j} |\hat{\mathcal{G}}_{ij}|^2 = 2\sum_{i<j} \mathrm{Im}(\gamma_{ij})^2$. The factor of 2 is due to the antisymmetry $\hat{\mathcal{G}}_{ji} = -\hat{\mathcal{G}}_{ij}$. This ensures consistency with the purity decomposition $P = P_{\text{sym}} + \mathcal{G}_{\text{total}}$ (Theorem 4.1) and the spectral formula $\mathcal{G}_{\text{total}} = 2(\lambda_1^2 + \lambda_2^2 + \lambda_3^2)$ (Theorem 3.1).
:::

#### Matrix identity with the chosen Dirac entry norm [T] {#тождество-tr-d2}

:::tip Corollary (Matrix trace identity) [T]

$$
\mathrm{Tr}(D^2) = \omega_0^2 \cdot \mathcal{G}_{\mathrm{total}}
$$

for the [chosen matrix](#теорема-gap-серра) with entries $D_{ij}=\omega_0|\operatorname{Im}\gamma_{ij}|e^{i\arg\gamma_{ij}}$ off the diagonal, set to zero at zero coherence. See [spectral-action tests](/docs/core/dynamics/gap-thermodynamics#вывод-vgap-из-спектрального-действия). [Curvature](#кривизна-серра).
:::

**Proof.** (a) $\hat{\mathcal{G}}^T = \mathrm{Im}(\Gamma)^T$. Since $\mathrm{Im}(\gamma_{ij}) = -\mathrm{Im}(\gamma_{ji})$ (consequence of Hermiticity), we get $\hat{\mathcal{G}}^T = -\hat{\mathcal{G}}$. (b) Standard property of antisymmetric matrices of odd dimension. (c) $\mathfrak{so}(7)$ is the space of antisymmetric $7 \times 7$ matrices. (d) $\|\hat{\mathcal{G}}\|_F^2 = \sum_{ij} |\hat{\mathcal{G}}_{ij}|^2 = 2\sum_{i<j} \mathrm{Im}(\gamma_{ij})^2$ (the factor of 2 from counting both pairs $(i,j)$ and $(j,i)$). $\square$

---

## 3. Spectral interpretation {#спектр}

:::tip Theorem 3.1 (Spectral structure of Gap) [T]
Let $\mathrm{spec}(\hat{\mathcal{G}}) = \{0, \pm i\lambda_1, \pm i\lambda_2, \pm i\lambda_3\}$. Then:

**(a)** $\mathcal{G}_{\text{total}} = \|\hat{\mathcal{G}}\|_F^2 = 2(\lambda_1^2 + \lambda_2^2 + \lambda_3^2)$

**(b)** For $\lambda_k\ge0$, $\max_k\lambda_k=\|G\|_{\rm op}$ is the largest rotation rate on an invariant real plane.

**(c)** The number of nonzero $\lambda_k$ determines the **opacity rank** $r \in \{0, 1, 2, 3\}$.
:::

### Opacity rank table

| Rank | $\lambda$-spectrum | Interpretation |
|------|------------------|---------------|
| 0 | $(0, 0, 0)$ | Zero weighted imaginary part; a zero-coherence reporting convention may still give phase Gap 1 |
| 1 | $(\lambda,0,0)$ | $\operatorname{rank}G=2$ |
| 2 | $(\lambda_1,\lambda_2,0)$ | $\operatorname{rank}G=4$ |
| 3 | $(\lambda_1,\lambda_2,\lambda_3)$ | $\operatorname{rank}G=6$ |

:::info Connection between Gap rank and the Hamming code
Any real antisymmetric $7\times7$ matrix has rank at most six, with three rotation planes. This follows from skew-symmetry and odd dimension, independently of a Fano structure. The Hamming code H(7,4) separately has three check bits ([Hamming code analogy](/docs/core/dynamics/gap-dynamics#код-хэмминга)); their numerical equality establishes no dynamical or coding equivalence.
:::

---

## 4. Relation to purity {#связь-чистота}

:::tip Theorem 4.1 (Gap and purity) [T]
The purity of the holon decomposes into symmetric and antisymmetric parts:

$$
P = \mathrm{Tr}(\Gamma^2) = P_{\text{sym}} + \mathcal{G}_{\text{total}}
$$

where $P_{\text{sym}} = \mathrm{Tr}(\mathrm{Re}(\Gamma)^2)$ is the "symmetric purity."
:::

**Corollary.** The total Gap **increases** purity $P$ at fixed $P_{\text{sym}}$: nonzero imaginary parts of coherences make a positive contribution to $\mathrm{Tr}(\Gamma^2)$.

**Proof.** $\mathrm{Tr}(\Gamma^2) = \mathrm{Tr}((\mathrm{Re}(\Gamma) + i\,\mathrm{Im}(\Gamma))^2)$. Expanding: $\mathrm{Tr}(\mathrm{Re}^2) - \mathrm{Tr}(\mathrm{Im}^2) + 2i\,\mathrm{Tr}(\mathrm{Re} \cdot \mathrm{Im})$. Since $P \in \mathbb{R}$ (spectral theorem), the imaginary part vanishes, and $P = \mathrm{Tr}(\mathrm{Re}^2) - \mathrm{Tr}(\mathrm{Im}^2)$. Since $\mathrm{Im}(\Gamma)$ is a real antisymmetric matrix, $\mathrm{Tr}(\mathrm{Im}^2) = -\|\mathrm{Im}(\Gamma)\|_F^2 = -\mathcal{G}_{\text{total}}$. Therefore $P = P_{\text{sym}} + \mathcal{G}_{\text{total}}$. $\square$

---

## 5. Dirac-entry norm and curvature {#кривизна-серра}

### T-73: what the identity establishes {#теорема-gap-серра}

Choose a Hermitian matrix $D$ with zero diagonal and

$$
D_{ij}=\omega_0|\operatorname{Im}\gamma_{ij}|e^{i\arg\gamma_{ij}},\quad i\ne j,
$$

setting zero-coherence entries to zero. Then [T at this definition]

$$
|D_{ij}|^2=\omega_0^2|\operatorname{Im}\gamma_{ij}|^2,\qquad \operatorname{Tr}D^2=\omega_0^2\|\operatorname{Im}\Gamma\|_F^2.
$$

For nonzero coherences this is also $\omega_0^2|\gamma_{ij}|^2\mathrm{Gap}(i,j)^2$. The experimental small-coherence cutoff is a reporting convention and does not change this exact matrix identity.

Curvature requires a connection $\nabla$ on a module or bundle and a differential calculus in which $\nabla^2$ is defined. A Chern number also requires a cycle and normalization. [Connes, *C* algebras and differential geometry](https://arxiv.org/abs/hep-th/0101093).

There is also a direct obstruction to the proposed Chern identity: the RHS changes continuously under $\Gamma_t=I/7+t(\Gamma-I/7)$, as $t^2\|\operatorname{Im}\Gamma\|^2/(8\pi^2)$. It is not an integral characteristic number. The native density-state space is convex and contractible; every vector bundle over it is topologically trivial and has zero positive-degree Chern classes. Nonzero local curvature can still exist on a trivial bundle, but its choice is additional geometry [D/H].

### Holonomy

Holonomy belongs to a supplied connection and paths. Coordinate phases of $\Gamma$ and invariant triangle products can be specified as numerical observables, but are not automatically the holonomy of a Serre bundle. The proposed bridge remains a research construction [Pr], rather than an exact curvature theorem.

## 6. G₂/⊥ decomposition {#g2-разложение}

The Gap operator $\hat{\mathcal{G}} \in \mathfrak{so}(7)$ decomposes into components associated with the [G₂ structure](/docs/physics/gauge-symmetry/g2-structure).

:::tip Theorem 6.1 (G₂/⊥ decomposition of the Gap operator) [T]
**(a)** $\hat{\mathcal{G}}$ decomposes into the G₂ part and the orthogonal complement:

$$
\hat{\mathcal{G}} = \hat{\mathcal{G}}_{G_2} + \hat{\mathcal{G}}_{\perp}
$$

where $\hat{\mathcal{G}}_{G_2} \in \mathfrak{g}_2 \subset \mathfrak{so}(7)$ is the projection onto the 14-dimensional subalgebra $G_2$, and $\hat{\mathcal{G}}_{\perp} \in \mathfrak g_2^\perp$ is the orthogonal complement (7-dimensional, since $\dim\,\mathfrak{so}(7) = 21$, $\dim\,\mathfrak{g}_2 = 14$).

**(b)** Exponentiating $\hat{\mathcal G}_{G_2}$ preserves the chosen positive three-form and octonion multiplication [T]. It need not preserve the seven coordinate Fano-line projectors individually or as a set; that is a stronger finite-frame condition.

**(c)** A nonzero complementary generator does not infinitesimally preserve the chosen three-form [T]. This describes the chosen algebraic structure, not a derived pathology, flux tube or phenomenological failure.

**(d)** The complement is 7-dimensional: exactly one "breaking" direction per [dimension](/docs/core/structure/dimensions).
:::

The positive three-form and conjugation determine this equivariant decomposition. Preserving the three-form does not preserve a fixed coordinate Fano list; only its frame stabilizer does. The complement is an orthogonal vector subspace, not a quotient matrix Lie algebra. Its therapeutic interpretation is [I/H].
The two powers add by orthogonality, $\|G\|_F^2=\|G_{14}\|_F^2+\|G_7\|_F^2$. Either component alone occurs in a valid state. Given a real skew matrix $A$ in that component, $\Gamma=I/7+i\epsilon A$ is Hermitian of trace one and positive definite for $|\epsilon|\|A\|_{\rm op}<1/7$.

---

## 7. Commutator algebra and cross-product typing {#коммутаторная-алгебра}

### 7.1 Correct adjoints and rotation flow [T]

Write $G=\operatorname{Im}\Gamma$. Then $G$ is real skew-symmetric, hence $G^\dagger=-G$. Consequently $[G,\Gamma]^\dagger=[G,\Gamma]$ and $\operatorname{Tr}[G,\Gamma]=0$. For frozen $G$,

$$
\Gamma(\epsilon)=e^{\epsilon G}\Gamma e^{-\epsilon G}=\Gamma+\epsilon[G,\Gamma]+O(\epsilon^2)
$$

is orthogonal conjugation because $G^T=-G$. Equivalently $H=iG$ is Hermitian and $e^{-i\epsilon H}=e^{\epsilon G}$.

### 7.2 Scalar two-forms and the octonionic cross product {#октонионное-крестное-произведение}

Choose a positive three-form $\varphi$ and its oriented orthonormal frame [D]. It defines the vector-valued cross product by $\langle x\times y,z\rangle=\varphi(x,y,z)$. The corresponding $G_2$ action is equivariant: $(gx)\times(gy)=g(x\times y)$. In contrast, $G$ is a state-dependent **scalar** two-form/matrix, not the vector-valued product. Covariance of a state under conjugation does not make its entries invariant. The fixed coordinate Fano dissipator has only its declared frame covariance, not automatic continuous $G_2$ covariance.

The representation identity $\Lambda^2\mathbb R^7\simeq\mathbf7\oplus\mathbf{14}$ has no trivial summand, so

$$
\operatorname{Hom}_{G_2}(\Lambda^2\mathbb R^7,\mathbb R)=0.
$$

Contracting $\varphi$ with a chosen nonzero vector gives a two-form preserved by its $SU(3)$ stabilizer. The vector varies in a seven-dimensional space. [Baez, *The Octonions*](https://arxiv.org/abs/math/0105155).

## 8. Stabilizers need the representation component {#стабилизаторы}

The spectrum classifies skew matrices up to $SO(7)$ conjugacy, not up to the smaller $G_2$. For $G=G_7+G_{14}$ in the chosen decomposition,

$$
\operatorname{Stab}_{G_2}(G)=\operatorname{Stab}_{G_2}(G_7)\cap\operatorname{Stab}_{G_2}(G_{14}).
$$

At $G=0$ the stabilizer is $G_2$. For $G=\iota_v\varphi$ with $v\ne0$ it is $SU(3)_v$ and the rank is six, since the cross product squares to $-\|v\|^2 I$ on $v^\perp$. A regular element of $\mathfrak g_2$ has stabilizer $T^2$ and can also have rank six. In $\mathfrak{su}(3)$ take $i\operatorname{diag}(1,2,-3)$ on the complex three-plane. The nonzero frequencies are distinct up to sign, and the kernel is the marked real axis.

For the specified orbit $G_2/T^2$, the fibration gives $\pi_2(G_2/T^2)\cong\mathbb Z^2$ [T]. This describes maps into that orbit under fixed-spectrum constraints; it does not prevent a state from continuously reducing its Gap. The valid path $I/7+t(\Gamma-I/7)$ sends $G$ to $tG$ and reaches zero. Topological protection requires a field domain, boundary conditions and an admissible homotopy class [H/C].

## 9. Phase dynamics requires a specified vector field {#gap-от-неассоциативности}

For the chosen normed octonion multiplication, a distinct basis triple on a Fano line has zero associator, while an off-line triple has associator $\pm2e_l$ [T]. Each pair lies on one line and has four off-line third axes. These algebraic identities do not determine the density-state evolution.

For a specified Hermitian, trace-preserving vector field $\dot\Gamma=F(\Gamma)$ and a nonzero coherence,

$$
\dot\theta_{ij}=\operatorname{Im}\frac{F_{ij}(\Gamma)}{\gamma_{ij}}.
$$

Away from zeros of $\sin\theta$, the exact derivative is

$$
\frac{d}{d\tau}|\sin\theta|=\operatorname{sgn}(\sin\theta)\cos\theta\,\dot\theta,
$$

which may be negative. At a zero use one-sided derivatives; at zero coherence the phase is undefined. For a diagonal Hamiltonian alone, $\dot\theta_{ij}=-(h_i-h_j)$.

For $H=0$ with real targets and diagonal real jumps the real subspace is invariant. Every supported phase Gap stays zero on a real trajectory. A coupling to an associator would have to specify a scalar rate and a state-preserving field.

## Related documents

- [Gap dynamics](/docs/core/dynamics/gap-dynamics) — bifurcations, non-Markovian effects, Choi–Jamiołkowski
- [Gap thermodynamics](/docs/core/dynamics/gap-thermodynamics) — Fisher metric, Lagrangian, T_eff
- [Gap phase diagram](/docs/core/dynamics/gap-phase-diagram) — three phases, bifurcation regimes
- [Dual-aspect Gap semantics](/docs/physics/dual-aspect/gap-semantics) — 49-element map
- [G₂ structure](/docs/physics/gauge-symmetry/g2-structure) — G₂ = $\mathrm{Aut}(\mathbb{O})$
- [Proofs: Fano channel](/docs/proofs/gap/fano-channel) — Fano–atomic proportionality, frame-group $\Gamma_{\!\text{oct}}$ covariance, and canonical $\mathcal{D}_{G_2}$
