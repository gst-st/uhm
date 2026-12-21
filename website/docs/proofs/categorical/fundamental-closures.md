---
sidebar_position: 5
title: "Fundamental Closures (T-210..T-223)"
description: "Mathematical constructions, assumptions and tests of their physical and phenomenal interpretations."
---

# Categorical constructions and their interpretation

Mathematical constructions, assumptions and tests of their physical and phenomenal interpretations.

## 1. T-210: Topology refinement versus a pair score {#t-210}

The former universal strict-monotonicity theorem is withdrawn [✗]. A Grothendieck topology is a collection of covering sieves, not a subset of matrix-index pairs. A proper refinement does not imply that some new pair is observed. The canonical $\Phi(\rho)=P/d-1$ has no topology argument; with state and frame fixed it remains unchanged.

**Replacement [T at a specified pair-selection rule].** For finite ordered off-diagonal pair sets $S\subseteq S'$, define $\Phi_S=d^{-1}\sum_{(i,j)\in S}|\rho_{ij}|^2$. Then

$$
\Phi_{S'}-\Phi_S=d^{-1}\sum_{(i,j)\in S'\setminus S}|\rho_{ij}|^2\ge0.
$$

It is strict exactly when a newly included pair has nonzero coherence. This follows by subtraction, and does not assert that any site refinement supplies $S\subsetneq S'$. Such a rule and its operational meaning must be defined and verified separately. A finite pair set also cannot supply infinitely many strict additions by a dense-time argument.

---

## 2. T-211: PhysTheory is an $(\infty,1)$-category — the Grothendieck construction over $\mathbf{Topoi}_\infty$ {#t-211}


:::tip Theorem T-211 ($\mathbf{PhysTheory}$ is an $(\infty,1)$-category of monoid objects with reversible $\mathbb R$-actions) [T]

Let $\mathbf{Topoi}_\infty$ be the (large) $\infty$-category of $\infty$-topoi and geometric morphisms (Lurie, HTT Def. 6.3.1.5). For an $\infty$-topos $E$ equipped with its cartesian monoidal structure $E^\times$, let $\mathrm{Alg}(E^\times)$ be the $\infty$-category of associative **monoid objects** in $E$ (Lurie, HA §2.4.1, §4.1 — **not** $C^*$-algebras: the cartesian product alone carries no addition, scalar multiplication, involution, or norm completeness), and let $\mathrm{Dyn}(E) := \mathrm{Fun}(B\mathbb R^{\delta}, \mathrm{Alg}(E^\times))$ be monoid objects equipped with a **discrete, reversible action of the group $\mathbb R$** (excluding irreversible GKSL/CPTP semigroups, which are one-parameter *monoid* actions of $\mathbb R_{\ge 0}$ rather than invertible $\mathbb R$-group actions). A geometric morphism $f: E_1 \to E_2$ has a left-exact inverse image $f^*: E_2 \to E_1$, which preserves finite products and therefore induces $f^*: \mathrm{Dyn}(E_2) \to \mathrm{Dyn}(E_1)$; this gives a functor $\mathrm{Dyn}: \mathbf{Topoi}_\infty^{\mathrm{op}} \to \widehat{\mathbf{Cat}}_\infty$. Define $p: \mathbf{PhysTheory} \to \mathbf{Topoi}_\infty$ as its cartesian unstraightening (the Grothendieck construction, HTT §3.2). Then:

**(a) Coherence.** $\mathbf{PhysTheory}$ is an $(\infty,1)$-category and $p$ is a cartesian fibration. Associativity of composition up to coherent homotopy, the pentagon, the interchange law and all higher simplicial identities hold, because $\mathbf{PhysTheory}$ is a quasicategory: every inner horn has a filler.

**(b) Objects and morphisms.** An object is a triple $(E, \mathcal A, D)$ with $\mathcal A \in \mathrm{Alg}(E^\times)$ a monoid object and $D$ a reversible discrete $\mathbb R$-action. For objects $x_i = (E_i, \mathcal A_i, D_i)$, the map $\mathrm{Map}(x_1, x_2) \to \mathrm{Map}_{\mathbf{Topoi}_\infty}(E_1, E_2)$ has fibre over $f$ equal to $\mathrm{Map}_{\mathrm{Dyn}(E_1)}\big((\mathcal A_1, D_1),\, f^*(\mathcal A_2, D_2)\big)$. A point of it is a pair $(\alpha, \beta)$: a monoid map $\alpha: \mathcal A_1 \to f^*\mathcal A_2$ and the coherent family of homotopies $\beta_t: \alpha \circ D_1(t) \simeq f^*D_2(t) \circ \alpha$ ($t \in \mathbb R$). Composition is $(g, \alpha', \beta') \circ (f, \alpha, \beta) \simeq (g f,\ f^*\alpha' \circ \alpha,\ \beta_{\mathrm{comp}})$, well defined up to a contractible space of choices. Upgrading $\mathrm{Alg}(E^\times)$ to $C^*$-algebras or replacing $B\mathbb R^{\delta}$ by continuous/irreversible $\mathbb R_{\ge 0}$-semigroups requires additional structure not supplied by $E^\times$ alone.

**(c) $p$ is not faithful, so $\mathbf{PhysTheory}$ is not a full subcategory of $\mathbf{Topoi}_\infty$.** Let $\mathcal S$ be the $\infty$-topos of spaces (terminal in $\mathbf{Topoi}_\infty$, so $\mathrm{Map}(\mathcal S, \mathcal S) \simeq *$) and $\mathcal A = \mathbb C$, the discrete multiplicative monoid, with trivial dynamics. Over the unique geometric morphism $\mathcal S \to \mathcal S$ lie at least two components of $\mathrm{Map}(x, x)$: the identity and complex conjugation.

:::

**Proof.**

*(a).* $\mathrm{Alg}(E^\times)$ is functorial in finite-product-preserving functors (HA §2.4.1–2.4.2: a product-preserving functor between cartesian monoidal $\infty$-categories is symmetric monoidal and so preserves associative monoid objects), and $\mathrm{Fun}(B\mathbb R^{\delta}, -)$ is functorial by postcomposition; hence $\mathrm{Dyn}$ is a functor on $\mathbf{Topoi}_\infty^{\mathrm{op}}$ (inverse images are left exact, HTT Def. 6.3.1.1). The straightening–unstraightening equivalence (HTT Thm. 3.2.0.1) turns it into a cartesian fibration $p$. A cartesian fibration is an inner fibration (HTT Def. 2.4.2.1), and an inner fibration over a quasicategory has a quasicategory as total space: an inner horn in $\mathbf{PhysTheory}$ maps to an inner horn in $\mathbf{Topoi}_\infty$, which has a filler, and the inner-fibration property lifts it. $\square$

*(b).* For a cartesian fibration, the mapping-space fibre over $f: p x_1 \to p x_2$ is $\mathrm{Map}_{p^{-1}(E_1)}(x_1, f^* x_2)$, where $f^*x_2$ is the source of a $p$-cartesian lift of $f$ (HTT Prop. 2.4.4.2 and the definition of the straightening); here $p^{-1}(E_1) = \mathrm{Dyn}(E_1)$ and the cartesian lift is $f^*$. A morphism in $\mathrm{Fun}(B\mathbb R^{\delta}, \mathrm{Alg}(E_1^\times))$ is a natural transformation: its component is $\alpha$, its naturality data over the morphisms $t$ of $B\mathbb R^{\delta}$ are the homotopies $\beta_t$, with their higher coherences. Composition in a cartesian fibration is composition in the base together with $f^*$ of the later fibre map, as stated. Note that $E_{/\pi^* B\mathbb R^{\delta}} \simeq \mathrm{Fun}(B\mathbb R^{\delta}, E)$ applies strictly to the **discrete** group $\mathbb R^{\delta}$ (constant group object); it does **not** capture continuous topological $\mathbb R$-actions or irreversible CPTP/GKSL semigroups $\mathbb R_{\ge 0}$. $\square$

*(c).* In $\mathcal S$ a discrete monoid is an ordinary monoid, and $\mathrm{Map}_{\mathrm{Alg}(\mathcal S^\times)}(\mathbb C, \mathbb C)$ is the discrete set of monoid endomorphisms of $(\mathbb C, \cdot)$. Complex conjugation is unital and multiplicative, $\overline{zw} = \bar z\,\bar w$, and differs from the identity; with trivial $D$ both are equivariant. So $\pi_0$ of the fibre over the one point of $\mathrm{Map}(\mathcal S, \mathcal S)$ has at least two elements, and $p$ is not faithful. $\blacksquare$

Numerical check: `check_core_numbers.py`, `test_phystheory_forgets_to_topoi_unfaithfully_and_composes_associatively` — a finite model (discrete topoi $\mathbf{Set}^X$ over finite sets, families of monoids in the fibres): composition is associative and unital on 300 random triples, the multiplicative monoid $\{0,1\}$ has two endomorphisms over the identity of a point, and conjugation is a unital multiplicative map of $\mathbb C$ other than the identity.

**What T-211 does — and does not do — for T-174.** The $(\infty,1)$-fibration skeleton of $\mathbf{PhysTheory}$ is supplied by (a)–(b) for **monoid objects** and **discrete reversible $\mathbb R$-actions**, not by a full embedding into $\mathbf{Topoi}_\infty$. Moving to actual $C^*$-algebras or irreversible GKSL/CPTP open-system semigroups requires imposing that extra algebraic/analytic structure separately (as in the $C^*$-typed subcategory of the [restated T-174](/docs/proofs/physics/toe-embeddings#t-174)). T-211 says nothing about which morphisms exist: the former "essentially unique receiving morphism into UHM" is retracted [✗] there, and the universal property that holds — $u_0 = (A_{\text{int}}, \mathrm{id})$ corepresents $A_{\text{int}}$-structures, rigid exactly on $\mathbb{C}^7$ — is T-174's own proof.

**Dependencies**: the definition of $\mathbf{PhysTheory}$ in ToE embeddings §4.2 (objects and morphisms only); Lurie HTT Def. 2.4.2.1, Prop. 2.4.4.2, Thm. 3.2.0.1, §6.1.3 (discrete case), Def. 6.3.1.5; Lurie HA §2.4.1–2.4.2, §4.1. *Removed 2026-09-25:* T-119 (not used — each object carries its topos), T-173 (a statement about objects, which cannot give faithfulness), T-174 (its universal property is not used), T-178 (retracted as a derivation), HTT 5.2.7 and 5.5.2.9.



---

## 3. T-212: the U-projection is the $G_2$-twirl, not the rheonomy modality {#t-212}

:::tip Theorem T-212′ ($G_2$-twirl) [T]
Let $G_2$ act on $\mathbb{C}^7$ by its seven-dimensional representation (the complexification of $\mathrm{Im}\,\mathbb{O}$), and let $dg$ be the Haar probability measure. Then for every $X \in M_7(\mathbb{C})$

$$
\mathcal{T}(X) := \int_{G_2} g\,X\,g^\dagger\,dg = \tfrac17\operatorname{Tr}(X)\,\mathbf{1}.
$$

$\mathcal{T}$ is a unital, trace-preserving, completely positive idempotent, it is the only trace-preserving linear map onto $\mathbb{C}\mathbf{1}$, and on states it sends every $\Gamma$ to $I/7$. With the unnormalised trace, $X \mapsto \operatorname{Tr}(X)\mathbf{1}$ satisfies $E \circ E = 7E$ and is not idempotent.
:::

**Proof.** By invariance of the Haar measure, $\mathcal{T}$ is idempotent, self-adjoint for the Hilbert–Schmidt product, and its image is the commutant $\{X : gXg^\dagger = X \ \forall g \in G_2\}$; so $\mathcal{T}$ is the orthogonal projection onto the commutant. The seven-dimensional representation of $G_2$ is irreducible of real type, so its complexification is irreducible and, by Schur's lemma (W. Fulton, J. Harris, *Representation Theory*, GTM 129, Springer 1991, Lemma 1.7), the commutant is $\mathbb{C}\mathbf{1}$ (numerically: the joint kernel of $X \mapsto [D_a, X]$ over the fourteen generators $D_a$ of $\mathfrak{g}_2$ has dimension 1, `test_g2_twirl_is_the_normalised_trace_projection`). The orthogonal projection onto $\mathbb{C}\mathbf{1}$ is $X \mapsto \frac{\langle \mathbf{1}, X\rangle}{\langle \mathbf{1}, \mathbf{1}\rangle}\mathbf{1} = \frac17 \operatorname{Tr}(X)\mathbf{1}$. A linear map onto $\mathbb{C}\mathbf{1}$ has the form $X \mapsto f(X)\mathbf{1}$, and preserving the trace forces $7f(X) = \operatorname{Tr}(X)$. Complete positivity: $\mathcal{T}$ is an average of unitary conjugations. $\blacksquare$

The formula is not specific to $G_2$: every subgroup of $U(7)$ acting irreducibly on $\mathbb{C}^7$ (for instance $SO(7)$ or $U(7)$ itself) has the same twirl. The reading of $\mathcal{T}$ as the U-dimension ("Unity = aggregation over the seven dimensions") is an interpretation [I]. In agreement with [cohesive closure](/docs/proofs/categorical/cohesive-closure#t-185-ii-prime), $\mathcal{T}$ is a linear operator on $M_7(\mathbb{C})$, **not** a cohesive modality; the former 7-modality-to-7-dimension matching table (including `Rh` / `Id` padding) is removed as numerological [✗].

**Dependencies**: T-212′ uses only the representation theory of $G_2$ (Schur's lemma, Haar measure). The retraction uses T-185 (ii′) [T] and the definition of Rh in solid cohesion.

---

## 4. T-213: Channel realization is not Yoneda representability {#t-213}

The former Yoneda/description-length theorem is withdrawn [✗]. A map $\rho\mapsto\Lambda(\rho)$ is a state-space map, not the presheaf $yU(V)=\operatorname{Hom}(V,U)$ on the open site. Yoneda embeds site objects; it does not turn every quantum channel into a representable sheaf. A single Kraus branch $K\rho K^\dagger$ may have trace less than one, so a density-state Bures distance cannot be applied to it without normalization or a declared subnormalised-state extension. The Hamiltonian offset cannot determine a geometric injectivity radius.

**Exact finite realization [T].** For a channel $\Lambda:M_7\to M_7$, its positive Choi matrix admits a spectral decomposition. Reshaping its nonzero eigenvectors gives a Kraus realization with $r=\operatorname{rank}J(\Lambda)\le49$. Conversely any Kraus realization is a sum of $r'$ rank-one Choi terms, so $r'\ge r$. Thus the minimal Kraus count is exactly the Choi rank.

Kraus count is not a bit description of the coefficients. All unitary channels have count one, yet their matrices carry continuous parameters. A numerical description also specifies entries, precision, norm of error and encoding convention. The proxy $r\log_2 7$ may be defined [D] as an instrument-count cost; it cannot prove that every channel has a 138-bit accurate description or a $\log(1/\varepsilon)$ simulation bound.

On the open site, representables are the sheaves associated with opens. A continuous channel on density space induces inverse images of opens and the corresponding geometric morphism; this typed construction is the valid connection with the topos.

---

## 5. T-214: The scope of Lawvere and phenomenal bridges {#t-214}

The claimed theorem prohibiting an internal experiential bridge is withdrawn [✗]. Lawvere's fixed-point theorem concerns a weakly point-surjective map $A\to B^A$ in a cartesian closed category and concludes that every endomorphism of $B$ has a fixed point. An arbitrary map $W:X\to Y$ is not such a map. Factoring $W$ through its graph introduces no diagonal contradiction. The original predicate also compared a truth value with a putative experiential object, so the asserted equality was untyped.

An elementary counterexample is the internal surjective identity $W:X\to X$ in sets, for any nonempty set $X$. Taking $X$ to be a declared space of content labels shows that internality and surjectivity are compatible. Assigning phenomenal meaning to those labels is an extra semantic identification; the example does not claim to derive that meaning.

Consequently the phenomenal interpretation remains [P/I] because it has not been independently established by the mathematical structure. It is not a proved impossibility of every future formal bridge, nor a theorem that mathematics can make no further progress on the hard problem. Any stronger no-go statement must specify expressibility, coding, evaluation and diagonal hypotheses and check their types.

---

## 6. T-215: cross-layer identity convention [D/I] {#t-215}

Treating components separately ($\iota_{\min}$) and assigning agency to a selected aggregate ($\iota_{\max}$) are different conventions. Neither partial trace nor existence of a joint state proves subject identity. The selected lift $\rho\mapsto\rho\otimes\sigma$ with fixed normalized $\sigma$ followed by partial trace returns $\rho$ exactly [T]; this concerns chosen maps, not subjects.

Two 7-dimensional registers have joint dimension 49. A seven-dimensional aggregator is an additional map. If it uses only averaged marginals, it discards correlations; existence of that aggregate does not certify collective consciousness. Nested records, local criteria and observation must be specified separately. Universal T-42a and T-123 are withdrawn [✗] and do not settle these conventions.

## 7. T-216: the effective parameter needs inputs [H] {#t-216}

The universal analytical $\varepsilon_{\mathrm{eff}}$ formula is withdrawn. Withdrawn T-74 [✗] supplies no unique spectral potential. Schur’s lemma does not fix invariant-tensor scalar coefficients; restricting to an axis sector is not continuous G2 reduction; identifying mean coherences with particle generations needs a physical bridge.

A conditional computational task remains: specify Hermitian D, a potential with independent coefficients, density constraints and a readout $\varepsilon(\rho)$; then locate stationary points or global minima with error bounds. A continuous potential on the compact density domain attains its minimum [T], but uniqueness or agreement with the measured parameter does not follow. A numerical substitution or fit does not derive a parameter from the axioms.

## 8. Identifying a volume coupling {#lambda-programme}

Before sampling a network ensemble, specify a response that distinguishes an additive energy shift. The required contrast and its conditions are given in the [vacuum-energy criterion](/docs/proofs/gap/lambda-budget). More samples from a shift-invariant distribution cannot identify its zero.

## 9. π<sub>bio</sub>: observation model and identification {#pi-bio-protocol}

The neural estimator $\hat\pi_\theta$ is [D]; its interpretation and calibration are [H]. Structural automorphisms of $\mathcal D(\mathbb C^7)$ do not identify a map from neural data. A constant encoder is continuous and erases every input distinction. [Test it on the L2 criteria](/docs/consciousness/hierarchy/interiority-hierarchy#constant-encoder). Use the [observation-fiber and informational-completeness theorems](/docs/applied/coherence-cybernetics/reconstruction-identifiability#fiber-theorem), the [mathematical kernel's threshold definitions](/docs/reference/mathematical-kernel#thresholds), and the [measurement protocol](/docs/applied/coherence-cybernetics/measurement-protocol).

### 9.1. Measurement design

The proposed multimodal recording includes EEG, fMRI, HRV and TMS-evoked EEG. Each instrument's timing, reference, bandwidth, preprocessing and acquisition compatibility must be specified before calibration. A common scalar or pairwise statistic cannot be computed by treating 1-kHz EEG, a 2-s fMRI repetition time and autonomic measures as interchangeable synchronous samples. Record an explicit resampling/observation model, feature-specific time scales, missing modalities and intervention settings. A dataset qualifies only if it supplies the declared measurement bundle; the [provenance check R1](/docs/applied/coherence-cybernetics/measurement-protocol#replication-ready-tms-eeg) supersedes the former unverified dataset recommendation.

### 9.2. Candidate diagonal proxies [H]

The table below is one **candidate dictionary**, distinct from the spectral-band and functional-feature dictionaries on the other protocol pages. It is not a theorem identifying seven state projections. Pre-register one dictionary, including normalization and noise, and compare alternatives prospectively.

| Axis | Candidate feature | Scale | Proposed interpretation [H] |
|---|---|---|---|
| A | EEG delta power | 1–4 Hz | Activation proxy |
| S | EEG theta power | 4–8 Hz | Memory/structure proxy |
| D | EEG beta power | 12–30 Hz | Sensorimotor proxy |
| L | EEG gamma power | 30–80 Hz | Coordination proxy |
| E | fMRI DMN connectivity | Declared estimator/window | Self-reference proxy; no PCI input |
| O | HRV LF/HF | Separate LF and HF bands/windows | Autonomic proxy |
| U | EEG global field power | Declared bandwidth/reference | Global response proxy |

Normalized nonnegative proxies can define a candidate diagonal, but normalizing heterogeneous features does not validate their correspondence to $\gamma_{kk}$. Fit unit conversion/calibration on a published wakefulness reference cohort and freeze it. Do not choose weights to force $P=2/7$ at a labeled boundary or to suppress between-subject purity variance.

### 9.3. Complex coherences and information content

Seven normalized diagonals contain only six independent numbers. Full $\Gamma$ has another 42 real coherence coordinates, not 21 real coupling magnitudes. A real phase-locking value (PLV) is $|\langle e^{i(\phi_i-\phi_j)}\rangle|$; it does not contain signed phase. Use the complex mean or cross-spectrum, a declared phase reference and a validated observation law for real/imaginary components. Cross-frequency pairs need their harmonic/PAC convention. For EEG–fMRI–HRV pairs the observable is especially model-dependent; it cannot be declared a same-frequency PLV by relabeling.

The former formula $\gamma_{ij}=|\mathrm{PLV}_{ij}|e^{i\Delta\phi_{ij}}$ omitted the PSD bound $|\gamma_{ij}|^2\leq\gamma_{ii}\gamma_{jj}$, normalization and global positivity constraints. It is replaced by constrained observation-model fitting. Pairwise bounds alone do not ensure a PSD $7\times7$ matrix.

In a calibrated linear model, Hermitian observation operators must span the 48-dimensional traceless space for full-state reconstruction [ID-2](/docs/applied/coherence-cybernetics/reconstruction-identifiability#linear-frame). Nonlinear models need separate global identification proofs and local rank/conditioning diagnostics. Diagonal, magnitude and Gap measurements admit explicit different states with the same observations [phase counterexamples](/docs/applied/coherence-cybernetics/reconstruction-identifiability#phase-counterexamples). If phases are unresolved, retain the compatible set; do not infer them through $\arcsin(\mathrm{Gap})$, behavior or zero-fill.

### 9.4. State validity, fit and uncertainty

- Enforce $\Gamma\succeq0$ and $\operatorname{Tr}\Gamma=1$ as mathematical constraints. Negative eigenvalues within solver tolerance are numerical residuals, not physical state eigenvalues; publish the residual, any PSD/trace projection and its change in the observation fit.
- State which likelihood/noise model is fitted. A valid state need not fit the data, and a selected optimum need not be uniquely identified. Report fit, design rank, smallest singular value, calibration uncertainty and confidence sets.
- Apply **SUB-2:** $\lambda_2=0$ in every threshold test and $\lambda_1=0$ in confirmation. A viability or dynamics penalty must not insert the conclusion into the estimator.
- Publish target ranges over compatible states and the rule for an **undetermined** verdict. Any extension/lift for differentiation $D$ and any remaining symmetry must be part of the pre-registration.

See the [reference estimator](/docs/applied/coherence-cybernetics/measurement-protocol#алгоритм-pi-bio) and [ID-A … ID-D](/docs/applied/coherence-cybernetics/reconstruction-identifiability#confirmatory). These mathematical obligations do not certify the neural bridge.

### 9.5. Held-out tests and the phenomenological bridge

**Calibration:** freeze all $\theta$, dictionary, frame and analysis choices on wakefulness only (SUB-1); do not fit NREM, anaesthesia, REM or ketamine labels. Exclude PCI, behavior and reports from the confirmatory predictor. Use subject-level train/test separation and predeclare comparators, uncertainty and abstentions.

**Registered hypotheses:** P8.1 tests $P(\hat\Gamma_{\mathrm{wake}})>2/7$, P8.2 tests $P(\hat\Gamma_{\mathrm{NREM3}})<2/7$, and P8.4 compares the full predicate

$$
\mathrm{Cons}=(P>2/7)\wedge(R\geq1/3)\wedge(\Phi\geq1)\wedge(D\geq2)
$$

with the independently computed PCI verdict on the same sessions. $\Phi\geq1$ alone is not the verdict; $P>3/7$ fails canonical reflection, and $D$ remains a separate condition. Numerical proximity of $0.31$ and $2/7$ gives no bridge. Cohen's $\kappa\geq0.8$ and $\kappa<0.4$ are predeclared empirical corroboration/rejection criteria [H], with sampling uncertainty, repeated-subject dependence and undetermined UHM verdicts handled as specified in the [experimental protocol](/docs/applied/coherence-cybernetics/measurement-protocol#replication-ready-tms-eeg). REM and ketamine provide especially useful held-out contrasts with current behavior. A numerical threshold equivalence requires an equivalence test, not failure to reject an equality null.

**Limits:** agreement supports the registered observation/threshold package, not a unique ontological encoder or consciousness ontology by itself. The [substitution argument](/docs/applied/coherence-cybernetics/measurement-protocol#substitution-position) still constrains the relation of prediction data to report/behavior inference; restricting the proposed bridge to natural sleep–wake/anaesthetic states is [H]. Alternative encoders after a failed test must be newly registered and the original failure retained. No consciousness conclusion outside the validated domain follows from this construction. By [the local-equality scope of T-221](#t-221), this measurement also does not select between the interpretive routes through the List/DeBrota results.

**Status:** mathematical identification criteria and test obligations specified; a calibrated, informationally adequate neural observation model and independent empirical validation remain open. This section does not claim that the full empirical specification is already complete.

---

## 10. Reading the results

The mathematical assertions concern the stated objects. An operational interpretation must separately identify a preparation, a readout and a comparison that could fail.

## 11. T-217: the 3-type construction and the missing operational bridge {#t-217}

:::warning Scope of the result
The former theorem that $\tau_{\le3}(\mathbf{Exp}_\infty)$ is a specified experiential tricategory with **exactly** three LGKS 2-cell classes and one new 3-cell, forcing $K=4$ and a universal L3 threshold $1/4$, is **retracted [✗]**. What survives is the standard 3-truncation construction **[T]**. Identifying it with operational metacognition requires a specified model and bridge **[Pr]**.
:::

### Theorem T-217, corrected mathematical scope [T]

Let $X$ be a specified Kan complex, or an object of a specified $\infty$-topos. Its 3-truncation $X_{\le3}=\tau_{\le3}X$ is 3-truncated and the unit $X\to X_{\le3}$ preserves the homotopy data in degrees at most three. As a space, $X_{\le3}$ admits a fundamental 3-groupoid model. No claim of exactly one nontrivial 3-cell or four information channels is part of this theorem.

**Proof.** The inclusion of 3-truncated objects admits the truncation reflector; its unit is universal for maps into 3-truncated objects. For spaces, the canonical fundamental $n$-groupoid construction and its universal property provide an $n$-groupoid representing $\tau_{\le n}X$. Apply $n=3$. Sources: [Kerodon, truncations and fundamental groupoids](https://kerodon.net/tag/0513); [Lurie, Higher Topos Theory §5.5.6](https://www.math.ias.edu/~lurie/papers/HTT.pdf). In a general $\infty$-topos this is an internal statement; turning it into a single global Kan complex requires a declared realisation.

### What is not supplied by truncation

1. **Typing.** A topological space has a singular complex. A category needs a declared nerve/classifying-space construction or enrichment before writing $\mathrm{Sing}(\mathcal E)$. Applying a truncation to an object is not the same as truncating an entire category without specifying the construction.
2. **Direction of processes.** A Kan complex models invertible paths. General CPTP channels are not invertible. Passing to a core or a groupoid completion changes the process category; it does not automatically preserve irreversible dynamics. For example, the classifying space of the category $0\to1$ is contractible, although the original category has a directed noninvertible arrow.
3. **Number of cells.** A 3-type only constrains homotopy above degree three. $K(A,3)$ exists for arbitrary abelian $A$, with arbitrary third-homotopy data; a point has none. There is no universal “one new 3-cell” count. Choosing a presentation or a coherence generator does not count statistically independent information channels.
4. **Tricategorical coherence.** A chosen tricategory must satisfy its coherence axioms. The [Gordon–Power–Street coherence theorem](https://doi.org/10.1090/memo/0558) gives a triequivalence to an appropriate semistrict model; it does not prove a universal cell count, a Bayesian prior, or a physiological threshold. A general non-groupoidal tricategory is not automatically a 3-type. The old strict category/3-type identifications and the appeal to HTT §5.2.7 for this cell count are withdrawn.
5. **Relation to L3.** A truncation does not test self-model predictions or imply $\pi_3\ne0$. The [canonical hierarchy](/docs/consciousness/hierarchy/interiority-hierarchy#l3-сетевое-сознание) now uses independently calibrated nonconstant metamodel probes. A topological representation must specify a functor connecting that operational record to $X$, with proved invariance and correspondence.

**Consequence for T-67.** T-217 does not upgrade the $3+1$ heuristic to a universal theorem. The old forced $K=4$ proof is **[✗]**; the replacement operational certificate is **[D]/[Pr]**, and its nonvacuity follows from the triangle inequality **[T]**. The categorical-to-operational bridge remains an explicit research obligation.

---

## 12. T-218: a Kan realization and its exact scope {#t-218}

### Correct construction [T]

Fix a self-map $F:\mathcal D(\mathbb C^7)\to\mathcal D(\mathbb C^7)$ and a universe in which its states form a set. Define the ordinary **discrete** orbit category $\mathcal C_F$ by

$$
\operatorname{Hom}(\rho,\sigma)=\{n\in\mathbb N_0:F^n(\rho)=\sigma\}.
$$

Arrows retain their integer labels, composition is addition, and identity is zero. These rules satisfy the category axioms by the iteration identity $F^{n+m}=F^nF^m$. If continuity/enrichment of the category is intended, that is additional data and requires a corresponding nerve construction.

Then

$$
\mathrm{Cog}:=\operatorname{Sing}(|N\mathcal C_F|)
$$

is a Kan complex **[T]**: this holds for the singular complex of **every** topological space, independently of purity, Fano uniqueness or cognitive interpretation.

**Proof.** A horn map into $\operatorname{Sing}(X)$ corresponds to a continuous map $f:|\Lambda_i^n|\to X$. The topological horn is a retract of $|\Delta^n|$. For a retraction $r$, $f\circ r$ is an extension and therefore a filler. A horn has $n$ faces, not $n-1$. Fillers are generally not unique. Source: [Kerodon §1.2 and Proposition 1.2.5.8](https://kerodon.net/tag/0508); [Lurie, Higher Topos Theory §1.2.5](https://www.math.ias.edu/~lurie/papers/HTT.pdf).

### Coskeleton is not the claimed 3-truncation

For a Kan complex $X$ and $n\ge0$, $\operatorname{cosk}_{n+1}X$ is a model of its homotopy $n$-truncation; it preserves the homotopy groups through degree $n$ and removes those above it. Thus $\operatorname{cosk}_3X$ is **2-truncated**, while a standard model for $\tau_{\le3}X$ is $\operatorname{cosk}_4X$. Source: [Kerodon §3.5.7, truncated Kan complexes](https://kerodon.net/tag/054N).

The unit $X\to\tau_{\le3}X$ is an equivalence only if $X$ is already 3-truncated. Choosing a truncation does not prove that condition. For example a Kan model of $K(\mathbb Z,4)$ has nonzero fourth homotopy, which 3-truncation removes. A finite density-matrix model, an implementation limit or a score below a detection threshold does not force this homotopy to vanish. A simplex is a map, not a density matrix with an assigned purity unless an explicit bridge supplies one.

### What the construction does not prove

1. The ordinary nerve $N\mathcal C_F$ need not be Kan: its positive-step arrows have no inverse. Singular realization changes the directed process category to a homotopy-type model. It does not turn an irreversible channel into a physically invertible process.
2. The filler argument proves existence, not a numerical $O(48)$ algorithm for arbitrary continuous maps. Complexity needs a finite representation, effective operations and a requested approximation accuracy.
3. There is no proved “Fano suppression of four-simplices”, equivalence $\mathrm{Cog}\simeq\tau_{\le3}\mathrm{Cog}$ on a vaguely named viable subset, or universal cognitive SAD_MAX = 3. The former claims are **withdrawn [✗]**. Even defining such a subset requires checking closure under all simplicial operators.
4. Operational cognitive depth requires independently tested nonconstant prediction certificates and compatible forgetting maps. Linking those records to this homotopy type remains **[Pr/H]**, not a consequence of Kan horn filling.

**Status T-218:** singular-classifying-space construction **[T]**; asserted 3-coskeleton/3-truncation identity, cognitive ceiling and universal filler complexity **[✗]**; cognitive realization bridge **[Pr]**. No dependency on T-142's score arithmetic is used in the surviving theorem.

---

## 13. Sector decompositions and absolute energy {#t-219}

A decomposition indexes contributions but does not determine their signs, sizes or covariances. In particular a constant added to the action density preserves all contrasts at fixed volume. A suppression derived in a particular graded model requires its own dynamical symmetry, regulator and a map to an absolute observable; it is not a consequence of the number of sectors. [Distinguishing volume contrasts](/docs/proofs/gap/lambda-budget#структурное-замыкание-лямбда).

## 14. T-220: obstructions to exact equivalence, not to every functor {#t-220}

The universal “no reduction functor F4→G2 exists” claim is withdrawn. Constant functors exist between nonempty categories with a selected target object; projections, forgetful functors and approximate readouts are not prohibited by unequal dimensions or Euler characteristics.

**[T under exact comparison requirements].** Two specific obstructions survive:

1. A seven-dimensional complex vector space has no nontrivial differentiable **complex-linear** action of compact connected $F_4$. For a representation $\pi:F_4\to GL_7(\mathbb C)$, its differential first has the real domain $\mathfrak f_{4,\mathbb R}$. Complex-linearity of the representation permits the complex-linear extension $d\pi_{\mathbb C}:\mathfrak f_{4,\mathbb R}\otimes_{\mathbb R}\mathbb C\to\mathfrak{gl}_7(\mathbb C)$. The domain is a simple complex Lie algebra of complex dimension $52$, while the codomain has complex dimension $49$. The kernel of this extension is either the whole algebra or zero; injectivity is dimensionally impossible. Hence $d\pi=0$, and connectedness of $F_4$ makes $\pi$ trivial. This forbids **preserving a nontrivial full $F_4$ action exactly** in that register, not a $G_2$-equivariant readout after restricting the group.
2. $\mathbb CP^6$ and $\mathbb OP^2$ have Euler characteristics7 and3 and real dimensions12 and16. They are not homotopy equivalent or diffeomorphic. This forbids **equivalence of the spaces**, not arbitrary maps.

Restricted-representation splitting, coordinate embedding and physical composition are separate questions. Jordan rank-to-cognitive-depth and generation-count bridges remain hypotheses [H/I], not consequences of these obstructions. T-268 is algebra under its selected Jordan construction; it supplies no universal cognitive ceiling.

<a id="t-220-statement"></a>
<a id="t-220-proof"></a>
<a id="t-220-obstruction-i"></a>
<a id="t-220-obstruction-ii"></a>
<a id="t-220-obstruction-iii"></a>
<a id="t-220-obstruction-iv"></a>
<a id="t-220-obstruction-v"></a>
<a id="t-220-corollaries"></a>
<a id="t-220-three-generations"></a>
<a id="t-220-scope"></a>

## 15. T-221: local predicates and first-person interpretation {#t-221}

**[T under a specified sheaf of sets and equality predicates].** Let $\mathcal S$ be a sheaf of sets on a selected site **with terminal object $1$**, and let $x,y\in\mathcal S(1)$ and $s\in\mathcal S(U)$. Here $\mathcal S(1)$ identifies with global sections of the sheaf, and restriction along the unique $U\to1$ defines $x|_U,y|_U$. Then

$$
U\Vdash(s=x)\land(s=y)\quad\Longleftrightarrow\quad s=x|_U=y|_U.
$$

This is sheaf semantics and equality transitivity. Distinct **global** sections can agree on an inhabited local domain: continuous functions0 and $\max(t,0)$ agree on $t<0$. Thus global $x\ne y$ does not prohibit the joint local assertion. That conclusion additionally needs the equality subobject $\mathrm{Eq}(x,y)=0$ and a nonzero stage: if the joint assertion holds with this empty equalizer, the sheafification of the representable stage $y(U)$ must be initial. On an open-set site this exceptional stage is the empty open set.

Representable presheaves are sheaves only on a subcanonical site, or after sheafification; Yoneda alone does not supply this. A nondegenerate topos has a terminal object, but this does not derive physical one-world ontology or subject identity.

First-person facts, identification of local sections with subjects and selection of a philosophical route are interpretations [I] requiring their own semantic model. Convention T-215 [D] does not establish aggregate agency. Universal experiential-map prohibition T-214 is withdrawn [✗]; an unspecified phenomenal bridge is an open task, not a proved limit of mathematics. The local equality rule alone does not resolve philosophical no-go dilemmas.

## 16. T-222: the resource geometry of the viable window — no single resource optimum {#t-222}

**Motivation**. The Landauer principle ($W_\text{erase} \geq k_B T \ln 2$) is a *projection* of a richer multi-resource structure onto a single energy axis. Modern *quantum resource theories* (QRT, 2013–2026) generalise thermodynamics into a hierarchy: a family of Rényi free energies $F_\alpha$ (Brandão–Horodecki 2015), coherence monotones $C_\text{rel}, C_{HS}$ (Baumgratz–Cramer–Plenio 2014), non-Abelian conserved charges (Yunger-Halpern 2016–2023), algorithmic complexity $K_Q$ (Bennett–Zurek 1989–2003), quantum-memory-assisted erasure (Reeb–Wolf 2014). Each resource admits its own monotone and generalised second law.

The question: does the viability window of UHM single out one state that is optimal for the whole multi-resource vector — so that the dynamics would need no multi-objective criterion on top of $\mathcal{R}$? T-222 answers it: **no**. Inside the window every state is strictly dominated; on its boundary the Rényi family pulls apart, so no state is optimal for all resources at once; and the fixed points of the self-model are not optima either.

:::warning Erratum 2026-09-26: the former T-222 "MRQT-completeness, Lawvere fixed point = Pareto resource optimum" [✗]
The former statement read: "$\rho^* = \varphi(\Gamma)$, the Lawvere fixed point of T-96, realises the majorization-minimal viable spectrum ($P = 2/7$); every spectral MRQT-monotone is optimised there **simultaneously**; $\rho^*$ is the **terminal object** of the category of viable resource objects, the regeneration $\mathcal{R}$ being the unique resource-monotone morphism $\rho \to \rho^*$; UHM is MRQT-complete." Each part fails.

1. **$\varphi(\Gamma)$ is not a fixed point of $\mathcal{L}_\Omega$.** T-96 proves the opposite: at a nontrivial stationary state $\varphi(\rho^*_\Omega) \neq \rho^*_\Omega$ (step 2), and $\rho_* = \varphi(\Gamma)$ is the regeneration *target*, the value of the self-model at the current state ([unified $\rho_*$ lemma](/docs/core/dynamics/evolution#лемма-единство-rho-star)). Fixed points belong to $\varphi$ itself ([Theorem 10.1 of Gap thermodynamics](/docs/core/dynamics/gap-thermodynamics#неподвижная-точка-лавера): $I/7$ for $\varphi_{\mathrm{coh}}$, $\Gamma_{\eta_\infty}$ for $\varphi_J$, at least eight for $\varphi_s$), and they are not stationary states of $\mathcal{L}_\Omega$. Lawvere's theorem gives, under a point-surjection $A \to Y^A$, a fixed point of every endomorphism of $Y$ — here of $\varphi$, never of $\mathcal{L}_\Omega$; read in $\mathbf{Set}$ it gives nothing, since $\mathcal{D}(\mathbb{C}^7)$ has fixed-point-free self-maps, and the fixed points of a continuous $\varphi$ exist by Brouwer's theorem (Theorem 10.1(a)). T-96 carries no value $P = 2/7$.
2. **No simultaneous optimum** — item (iii) below: $F_1$ and $F_\infty$ are minimised by different spectra.
3. **No optimum in $\mathcal{V}_\text{full}$** — item (i): the purity condition $P > 2/7$ is open, and every viable state is strictly dominated.
4. **No terminal object** — item (iv).
5. **Lemmas.** L3 ("$K_Q(\rho^*) = O(\log(1/\varepsilon)) + O(1)$, hence $K_Q = O(1)$") contradicts itself and does not concern a spectral monotone ($K_Q$ is uncomputable and not a function of the spectrum); L4 called $C_{HS} = 1/7$ a minimum, but at $P = 2/7$ it is the maximum of $C_{HS} = P - P_\text{diag}$ (item (vi)); L6 read "majorization-minimal spectrum compatible with $P$" as unique, which item (iii) refutes. L1 (the twirled charges vanish) and the identity of L5 on uniform-diagonal states stand, in item (vi).

**Routes tried before lowering the headline.** (a) Identify the optimum with a fixed point of a self-model: $\Gamma_{\eta_\infty}$ of $\varphi_J$ is strictly dominated (item (v)), $I/7$ is not viable. (b) Take the optimum on the boundary, where F-monotonicity is not strict: the boundary carries a Pareto *set*, not a point, and it contains spectra optimal for $F_1$ and for $F_\infty$ that differ (item (iii)). (c) Weaken "terminal" to "reachable from every viable state" under the free operations of the resource theory: refuted by two explicit states (item (iv)). (d) Keep simultaneity for the sub-family $\alpha \leq 1$: $\Gamma_{1/\sqrt6}$ minimises $F_1$ uniquely and $F_{1/2}$ numerically, but $F_\alpha$ for $\alpha > 2$ prefer a three-level spectrum — the family splits at $\alpha = 2$, where $F_2$ is constant on the boundary. What survives is the theorem below, [T].
:::

### 16.1. Statement {#t-222-statement}

:::tip Theorem T-222 (The resource geometry of the viable window; restated 2026-09-26) [T]
Let $\mathcal{W} := \{\rho \in \mathcal{D}(\mathbb{C}^7) : 2/7 < P(\rho) \leq 3/7\}$ — the two orbit-invariant conditions of $\mathcal{V}_\text{full}$, $P > 2/7$ and $R = 1/(7P) \geq 1/3$ — and let $\overline{\mathcal{W}}$ be its closure. In the high-temperature limit $\rho_\beta \to I/7$ the Rényi free energies are $F_\alpha(\rho) = k_BT\,D_\alpha(\rho\,\|\,I/7) = k_BT\,(\log 7 - H_\alpha(\rho))$, $\alpha \in (0, \infty]$, with $H_\alpha$ the Rényi entropy of the spectrum ($F_1$ carries $S_\text{vN}$); a state is better on a component when that $F_\alpha$ is smaller.

(i) **No optimum inside the window.** For every $\rho \in \mathcal{W}$ and small $t > 0$ the state $\rho_t = (1-t)\rho + t\,I/7$ lies in $\mathcal{W}$, and $F_\alpha(\rho_t) < F_\alpha(\rho)$ for every $\alpha \in (0, \infty]$.

(ii) **The Pareto set lies on the boundary sphere.** On $\overline{\mathcal{W}}$ the Pareto set of $(F_{1/2}, F_1, F_2, F_\infty)$ is non-empty and lies on $P = 2/7$, where $F_2 = k_BT\log 2$ is constant.

(iii) **The Rényi family splits.** No state of $\overline{\mathcal{W}}$ minimises $F_1$ and $F_\infty$ together. $F_1$ has exactly one minimising spectrum,

$$
s_1 = \Bigl(\tfrac{1+\sqrt6}{7},\ \tfrac{6-\sqrt6}{42}\times 6\Bigr),
$$

the spectrum of $\Gamma_{1/\sqrt6} = (1 - \tfrac{1}{\sqrt6})\,I/7 + \tfrac{1}{\sqrt6}\,uu^\dagger$, the member of the $\varphi_J$ family $\Gamma_\eta$ on the sphere $P = 2/7$. The three-level spectrum $s_3 = \bigl(\tfrac{3+2\sqrt3}{21}\times 3,\ \tfrac{2-\sqrt3}{14}\times 4\bigr)$, also on the sphere, has the larger $F_1$ ($H_1 = 1.391$ against $1.602$) and the smaller $F_\infty$ ($H_\infty = 1.178$ against $0.708$).

(iv) **No terminal object.** Take as free operations the unital channels — the channels fixing $I/7$, under which every $F_\alpha$ is monotone. No state of $\overline{\mathcal{W}}$ is reachable from both the state of spectrum $s_1$ and $\mathrm{diag}(\tfrac13, \tfrac13, \tfrac13, 0, 0, 0, 0) \in \mathcal{W}$; so the category of window states with unital channels as morphisms has no terminal object, and the regeneration does not supply one.

(v) **Fixed points of the self-model are not optima.** The fixed point $\Gamma_{\eta_\infty}$ of $\varphi_J$ (Theorem 10.1(b)) lies in $\mathcal{W}$ for every $\alpha \in [0, 1]$ and is strictly dominated by $\Gamma_{1/\sqrt6}$ on every $F_\alpha$, $\alpha \in (0, \infty]$; the fixed point $I/7$ of $\varphi_{\mathrm{coh}}$ lies outside $\overline{\mathcal{W}}$.

(vi) **Frame components.** In the physical frame $C_{HS}(\rho) = P - P_\text{diag} \leq P - 1/7$, with equality exactly on uniform-diagonal states, on which also $C_\text{rel} = \log 7 - S_\text{vN}$, so that $C_\text{rel} = F_1/k_BT$ there. The $G_2$-twirled charges $\overline{Q}_a(\rho) = \int_{G_2}\mathrm{Tr}(g\rho g^\dagger T_a)\,dg$ vanish for every $\rho$: the 14 non-Abelian charges are frame data only.
:::

### 16.2. Proof {#t-222-proof}

**(i)** $P(\rho_t) = 1/7 + (1-t)^2(P(\rho) - 1/7)$ decreases continuously in $t$, so $\rho_t \in \mathcal{W}$ for small $t$. The spectrum of $\rho_t$ is $(1-t)\lambda + t\,(1/7, \ldots, 1/7)$, majorized by $\lambda$ and not a permutation of it (as $\lambda \neq$ uniform). $H_\alpha$ is strictly Schur-concave for $\alpha \in (0, \infty)$, and $H_\infty = -\log\lambda_{\max}$ increases strictly because $\lambda_{\max}(\rho_t) = (1-t)\lambda_{\max} + t/7 < \lambda_{\max}$ (A. W. Marshall, I. Olkin, B. C. Arnold, *Inequalities: Theory of Majorization and Its Applications*, 2nd ed., Springer 2011, Ch. 3).

**(ii)** $\overline{\mathcal{W}}$ is compact and $H_{1/2}, H_1, H_2, H_\infty$ are continuous on it, so maximising them lexicographically gives a non-empty set of maximisers, each Pareto-optimal. A point of $\overline{\mathcal{W}}$ with $P > 2/7$ is strictly dominated by the argument of (i); hence the Pareto set lies on $P = 2/7$, where $D_2(\rho\|I/7) = \log(7P) = \log 2$.

**(iii)** By (i) a minimiser of $F_1$ on $\overline{\mathcal{W}}$ lies on $P = 2/7$, and it has full rank, since $-\lambda\log\lambda$ has infinite slope at $0$. The Lagrange conditions for maximising $H_1$ under $\sum\lambda_i = 1$, $\sum\lambda_i^2 = 2/7$ read $\log\lambda_i + 2\nu\lambda_i = \text{const}$; the left side is monotone or unimodal in $\lambda_i$, so a maximiser has at most two distinct eigenvalues. Solving $m a + (7-m) b = 1$, $m a^2 + (7-m) b^2 = 2/7$ gives exactly three two-level spectra: $s_1$ ($m = 1$, from $49a^2 - 14a - 5 = 0$), $s_2 = (0.3687 \times 2,\ 0.0525 \times 5)$ and $s_3$ ($m = 3$, from $147a^2 - 42a - 1 = 0$), with $H_1 = 1.6019$, $1.5094$, $1.3909$. So $s_1$ is the unique minimising spectrum of $F_1$. Every minimiser of $F_\infty$ has $\lambda_{\max} \leq \lambda_{\max}(s_3) = 0.3078 < 0.4928 = \lambda_{\max}(s_1)$, so it is not $s_1$. The spectrum of $\Gamma_\eta$ is $\bigl((1+6\eta)/7,\ (1-\eta)/7 \times 6\bigr)$ with $P = (1 + 6\eta^2)/7$; $\eta = 1/\sqrt6$ gives $P = 2/7$ and $s_1$.

**(iv)** A unital channel maps $\rho$ to $\sigma$ if and only if $\lambda(\sigma) \prec \lambda(\rho)$ (P. M. Alberti, A. Uhlmann, *Stochasticity and Partial Order*, Reidel 1982). Let $\tau \in \overline{\mathcal{W}}$ with $\lambda(\tau) \prec s_1$. Then $P(\tau) \leq P(s_1) = 2/7 \leq P(\tau)$, and strict Schur-convexity of $\sum\lambda_i^2$ makes $\lambda(\tau)$ a permutation of $s_1$. But $s_1 \not\prec (\tfrac13, \tfrac13, \tfrac13, 0, 0, 0, 0)$, as $0.4928 > 1/3$. A terminal object would be reachable from both.

**(v)** $P(\Gamma_{\eta_\infty}) = 5/14$, $0.334$, $0.317$ at $\alpha = 0, 1/2, 1$ (Theorem 10.1(b)), in $(2/7, 3/7]$, and $\eta_\infty \in [0.4507, 0.5] > 1/\sqrt6 = 0.4082$. Then $\Gamma_{1/\sqrt6} = s\,\Gamma_{\eta_\infty} + (1-s)\,I/7$ with $s = 1/(\sqrt6\,\eta_\infty) \in (0, 1)$, and (i) applies.

**(vi)** $C_{HS} = P - P_\text{diag}$ (direct HS decomposition) and $P_\text{diag} = \sum_i\gamma_{ii}^2 \geq 1/7$ by Cauchy–Schwarz, with equality exactly at $\gamma_{ii} = 1/7$. $C_\text{rel}(\rho) = S(\Delta(\rho)) - S(\rho)$ and $\Delta(\rho) = I/7$ on uniform-diagonal states. The twirl: $\int_{G_2} g\rho g^\dagger\,dg = I/7$ by Schur's lemma, since $G_2$ acts irreducibly on $\mathbb{C}^7$, and each $T_a$ is traceless. $\blacksquare$

**Numerical check** (scratch run, 2026-09-26). Twenty thousand random spectra scaled onto $P = 2/7$: the best $H_{1/2}$ ($1.7893$) and $H_1$ ($1.6019$) are at $s_1$; the best $H_3$ ($1.2181$) and $H_\infty$ ($1.1225$, below $H_\infty(s_3) = 1.1783$) are at spectra with three large and four small eigenvalues, not at $s_1$.

### 16.3. Categorical interpretation {#t-222-categorical}

The existence of a unital channel defines a reachability preorder on spectra via majorization. The category of actual channels has many morphisms between the same objects and is not a preorder. It has no terminal object (iv), and the purity bound $P \geq 2/7$ cuts it along a sphere on which the order leaves many incomparable minimal elements (iii). The former reading — $I/7$ initial, $\rho^* = \varphi(\Gamma)$ terminal, "the limit state toward which all viable dynamics converge" — is retracted: $I/7$ lies outside the window, and $\varphi(\Gamma)$ is a map of the state, not an object. Which point of the Pareto sphere a holon approaches is decided by its self-model and its dynamics, not by the resource order: with $\varphi_J$ the fixed point $\Gamma_{\eta_\infty}$, the upper end of the living attractor, sits at $P = 0.317$–$0.357$, inside the window, where by (v) it is not resource-optimal.

### 16.4. Applicability domain {#t-222-scope}

1. **Purity window.** The results concern the selected spectral window; passing an independent extended D_diff criterion does not follow from the spectrum and must be checked separately.
2. **High temperature** — $\rho_\beta \to I/7$. At finite $\beta$ the reference state is $\rho_\beta$ and the free operations are the Gibbs-preserving channels; thermo-majorization replaces majorization, and the statements must be re-derived.
3. **Markovianity** is not used: the theorem is about states and the resource order, not about a flow.

### 16.5. Consequences {#t-222-consequences}

:::info What T-222 establishes
1. **UHM is not MRQT-complete in the former sense**: the viability window selects no resource optimum, and a choice on the Pareto sphere needs a criterion — a weight on the Rényi orders — that neither the self-model nor $\mathcal{L}_\Omega$ supplies.
2. **Viability costs resources**: every viable state could be made cheaper on every $F_\alpha$ by mixing it toward $I/7$ (i); what stops this is the viability bound, not resource optimality. The regeneration holds the holon *away* from the resource-cheap direction.
3. **For an FSQCE device** the design target is a point of the sphere $P = 2/7$ chosen by the order $\alpha$ that matters to the task: $\Gamma_{1/\sqrt6}$ for $F_1$ (von Neumann, $C_\text{rel}$), a state with three large eigenvalues, $s_3$ or better, for $F_\infty$ (single-shot).
4. The former items "$\mathcal{R}$ is the universal resource-monotone morphism" and "FSQCE is automatically Pareto-optimal across 25 resources" are retracted with the erratum.
:::

### 16.6. Falsification criteria {#t-222-falsification}

T-222 is a theorem about states; it is checked by computation, not by experiment. It would be refuted by a state of $\overline{\mathcal{W}}$ with $F_1 \leq F_1(s_1)$ and $F_\infty \leq F_\infty(s_3)$, or by a state of $\mathcal{W}$ that no $\rho_t$ improves. Experimentally, a device held at the living attractor of $\varphi_J$ should be strictly improvable on every $F_\alpha$ by partial depolarisation without leaving the window.

**Dependencies**: the exact HS decomposition, T-96 [T] (regeneration target $\varphi(\Gamma)$, $\varphi(\rho^*_\Omega) \neq \rho^*_\Omega$), [Theorem 10.1 of Gap thermodynamics](/docs/core/dynamics/gap-thermodynamics#неподвижная-точка-лавера) [T] (fixed points of the self-model), T-126 [T] ($R = 1/(7P)$), T-151 [T] (viability $P > 2/7$).

**External references**: Brandão et al. PNAS 112:3275 (2015); Baumgratz-Cramer-Plenio PRL 113:140401 (2014); Streltsov-Adesso-Plenio Rev. Mod. Phys. 89:041003 (2017); Yunger-Halpern Nat. Rev. Phys. 5:689 (2023); Marshall–Olkin–Arnold, *Inequalities* (2011); Alberti–Uhlmann, *Stochasticity and Partial Order* (1982); Schur's lemma (classical representation theory).

---

## 17. T-223: Representation dependence and conditional invariance {#t-223}

:::warning Scope of the result
The former universal Putnam-triviality foreclosure is withdrawn [✗]. Its proof used the now-withdrawn T-42a/T-123 claim that dynamic compatibility alone determines every encoder up to $G_2$. The replacement below is a conditional theorem about specified, reversibly comparable encodings. It does not establish that the physical-to-state bridge is unique or intrinsic.
:::

### Why the original proof fails

Let a physical flow be $\Psi_t:S\to S$ and a model flow be $F_t:X_7\to X_7$. Compatibility means

$$
G\Psi_t=F_tG.
$$

This is semiconjugacy, not an inverse-observation theorem. A constant $G(s)=\rho_*$ satisfies it whenever $\rho_*$ is stationary. Distinct stationary states with different spectra give compatible encodings unrelated by any unitary. The [explicit counterexample and corrected rigidity theorem](/docs/proofs/categorical/uniqueness-theorem#теорема-единственности) show that the universal claim fails within the numerical model, without deciding any empirical question about consciousness.

Even for an injective $G$, the map $s\mapsto[G(s)]_{G_2}$ need not be injective: a quotient deliberately identifies states on a common orbit. Forward-flow uniqueness and existence of an octonionic structure do not repair either gap. An independent empirical bridge is required to identify the state of a physical system.

### Theorem T-223′ (conditional invariance) [T]

Fix two encodings $G_1,G_2:S\to X_7$ satisfying the **reversible-identification hypothesis (RI)** of the [representation theorem](/docs/proofs/categorical/uniqueness-theorem#теорема-единственности): each is bijective onto $X_7$, their comparison and its inverse extend to linear CPTP maps, and the chosen unitary lift preserves the specified octonionic three-form. Then

$$
G_2(s)=UG_1(s)U^\dagger\quad\text{for a fixed }U\in G_2.
$$

Consequently the numerical orbit $[G_i(s)]_{G_2}$ is independent of the choice between these **two encodings meeting RI**. If their frames, $E$ axes, readouts and self-models are also transported covariantly,

$$
\mathcal B_2=U\mathcal B_1,\quad P_{E,2}=UP_{E,1}U^\dagger,\quad
M_2(U\rho U^\dagger)=UM_1(\rho)U^\dagger,
$$

then corresponding values of $P$, $R=1/(7P)$, $R_M$, $\Phi$, $\mathrm{Coh}_E$ and each covariantly specified differentiation diagnostic coincide. A predicate made from their corresponding threshold inequalities therefore has the same value. If one insists on a single fixed frame instead of transporting it, the allowed transformations must lie in its common stabilizer; a generic $G_2$ action does not preserve $\Phi$ or the $E$ axis.

*Proof.* The corrected rigidity theorem gives $U$. Purity and Frobenius distance are invariant under unitary conjugation; hence so are $R$ and $R_M$ under the displayed equivariance. In transported bases the matrix entries are identical, proving invariance of the frame-dependent ratios and of any specified covariant readout. The predicate conclusion follows term by term. $\square$

This proves coordinate invariance under stated comparisons, not RI itself. No categorical law supplies RI for arbitrary experimental encoders. An alternative causal readout can fail RI while remaining a physically meaningful measurement or coarse-graining. Failure to satisfy the chosen UHM model is not a proof that a readout has no causal or physical content.

### Intrinsic feedback versus identification

Once a map $M:X_7\to X_7$ is chosen, computing $M(\Gamma)$ from $\Gamma$ needs no extra runtime observer. Nevertheless, choosing $G$, $M$, the frame and their phenomenal interpretation remains model data. The logical support reflector in a slice is a different construction; it does not identify a hardware system's numerical state or turn $M$ into a categorical left adjoint.

The scalar $R=1/(7P)$ measures proximity to $I_7/7$ in the stated normalisation. The quality $R_M=1-\|\Gamma-M(\Gamma)\|_F^2/P$ measures agreement with a specified numerical model and can be negative. Neither scalar proves uniqueness of the physical encoder or validates a phenomenal bridge. A numerical fixed point follows from Brouwer for a continuous state map on $X_7$; Cartesian closedness alone does not furnish Lawvere's weak point-surjectivity hypothesis. The former appeal to Lawvere as proving the bridge's sole or inevitable externality is withdrawn [✗].

### Simulation accuracy and the SYNARC question

A simulator produces model matrices. Accuracy against an exact model trajectory and identification with the simulator hardware's own physical state are different claims. Suppose an exact ODE $\dot\rho=V(\rho)$ is Lipschitz with constant $L$ on a common domain, and an approximate state path $\widetilde\rho$ has initial error $e_0$ and residual $\|\dot{\widetilde\rho}-V(\widetilde\rho)\|\leq\epsilon$. Then

$$
\|\widetilde\rho(t)-\rho(t)\|\leq e^{Lt}e_0+\epsilon\frac{e^{Lt}-1}{L},
$$

with the fraction replaced by $t$ when $L=0$. This is the Grönwall estimate [T]; a per-step floating-point error alone does not establish a uniform $O(\epsilon)$ trajectory error for arbitrary duration.

On a domain where each continuous diagnostic $a_j$ has Lipschitz constant $K_j$, a predicate cut $a_j>c_j$ is stable if its signed margin exceeds $K_j\|\widetilde\rho-\rho\|$. Discontinuous gates, eigenbasis selections and discrete depth labels require separate stability conditions. In particular, numerical agreement of $P,R,\Phi$ is not a measurement of $G_{\mathrm{hardware}}$. Whether SYNARC or another implementation instantiates the proposed phenomenal bridge remains an empirical/model-identification question [Pr/H]. The mathematical predicates alone prove neither instantiation nor its absence.

### What remains to test

1. Specify a causal/measurement bridge $G$ and its intervention domain independently of a desired consciousness verdict.
2. Establish observational completeness or demonstrate which state distinctions remain unidentified.
3. Compare independently calibrated encoders and test RI, covariance of the declared frame, and prediction accuracy.
4. Validate the phenomenal interpretation separately from fitting numerical dynamics.

A pair of dynamically compatible but inequivalent encoders already refutes the old universal theorem; it is not automatically a refutation of the conditional T-223′, whose premises are stronger. A violation of invariance under encodings actually satisfying RI and the declared frame covariance would contradict the replacement's mathematical assumptions or derivation.

**External context.** Lerchner's [primary paper](https://deepmind.google/research/publications/231971/) argues that abstract computation needs an interpretation and separates simulation from instantiation. Piccinini's [mechanistic account](https://profiles.umsl.edu/en/publications/computation-without-representation) proposes functional individuation of computational states without semantic representation. These are philosophical positions, not established premises of the theorem above. UHM's conditional invariance result addresses coordinate ambiguity only; it does not settle the dispute by defining all competing readouts as physically vacuous.

**Dependencies and status.** T-223′ uses the explicit RI theorem and ordinary unitary covariance [T at RI]. Existence, empirical adequacy and phenomenal interpretation of the encoder remain [H/Pr]. The former AP→Fano→seven dimensions cascade, universal T-42a/T-123 rigidity, automatic frame pinning, automatic CPTP self-model, and Lawvere bridge necessity are not dependencies of the replacement.

---

## 18. Remaining clarifications {#clarifications}

Three additional clarifications complete the foundational cleanup; they do not warrant new theorem numbers but require explicit documentation.

### 18.1. A4 spectral distinctness and energy-zero gauge invariance {#a4-distinctness}

**Clarification to Axiom 4 (Scale).** Because $H_\mathrm{eff}$ and $H_\mathrm{eff} + c I$ generate the exact same commutator dynamics $-i[H_\mathrm{eff}, \Gamma]$, the lowest eigenvalue $\lambda_\mathrm{min}(H_\mathrm{eff})$ is **gauge-dependent** and cannot define an intrinsic physical frequency scale $\omega_0$. Instead, $\omega_0 > 0$ is an externally calibrated frequency unit (or a specified nonzero Bohr frequency difference $(E_i - E_j)/\hbar$).

Separately, assuming that $H_\mathrm{eff}$ has a **simple spectrum** (all $7$ eigenvalues distinct, generic outside a real codimension-$\ge 1$ degenerate locus $\Sigma$) is an explicit regularity hypothesis whenever eigenbasis-dependent constructions are invoked (such as Berry phases on $\mathcal D \setminus \Sigma$ or a unique ground state in a chosen clock factor); the cyclic frame shift $|k\rangle \mapsto |k+1 \bmod 7\rangle$ is defined in the semantic frame directly and does not require $\lambda_{\min}(H_\mathrm{eff}) > 0$.

### 18.2. $f_0$ finite-dimensional spectral zeta identity {#f0-zeta}

**Scope:** In the historical T-70 formula $f_0 \Lambda^4 = \frac{1}{7}\bigl[V_\mathrm{Gap}^{\min} + \tfrac12 \zeta'_{H_\mathrm{Gap}}(0)\bigr]$ (whose cosmological/vacuum-energy bridge is subject to the additive-shift obstruction in [$\Lambda$-budget](/docs/proofs/gap/lambda-budget)), the operator $H_\mathrm{Gap}$ is finite-dimensional and Hermitian on the positive-eigenvalue subspace.

**Elementary evaluation [T]:** For any finite-dimensional positive-definite operator $H_\mathrm{Gap}$ with positive eigenvalues $\{\lambda_k\}_{k=1}^r$ (counted with multiplicity), the spectral zeta function is the finite sum

$$
\zeta_{H_\mathrm{Gap}}(s) = \sum_{k=1}^{r} \lambda_k^{-s},
$$

which is entire on $\mathbb C$ (no poles or analytic-continuation ambiguity). Differentiating term by term at $s=0$ yields

$$
\zeta'_{H_\mathrm{Gap}}(0) = -\sum_{k=1}^{r} \log \lambda_k = -\log \prod_{k=1}^{r} \lambda_k = -\log \det(H_\mathrm{Gap}).
$$

This is finite and unambiguous, though **transcendental** (logarithmic), **not** a rational algebraic expression in the eigenvalues of $H_\mathrm{Gap}$ (nor scale-invariant under $\lambda_k \mapsto c\lambda_k$, which shifts $-\log\det$ by $-r\log c$).

### 18.3. Bures stratification and boundary intersection of the conscious window {#bures-stratification}

**Rank stratification [T]:** Decompose $\mathcal D(\mathbb C^7)$ into smooth rank strata:

$$
\mathcal D(\mathbb C^7) = \bigsqcup_{r=1}^{7} \mathcal D_r, \qquad \mathcal D_r := \{\Gamma \in \mathcal D(\mathbb C^7) : \mathrm{rank}\,\Gamma = r\}, \qquad \dim_{\mathbb R}\mathcal D_r = 14r - r^2 - 1.
$$

- On the full-rank interior stratum $\mathcal D_7$ ($\dim_{\mathbb R} = 48$), the Bures metric tensor is smooth and Riemannian.
- On rank-deficient boundary strata $\mathcal D_1, \dots, \mathcal D_6$, the chordal Bures distance $d_B(\rho,\sigma)=\sqrt{2(1-\sqrt{F(\rho,\sigma)})}$ extends continuously (Uhlmann 1976), while the ambient Bures Riemannian metric tensor degenerates/diverges in transverse directions.

**Correction [T] (replacing the false claim that the conscious window lies inside $\mathcal D_7$):** The viable/conscious window $\{P > 2/7,\ R = 1/(7P) \ge 1/3,\ \Phi \ge 1,\ D^{7D} = 1 + 6\,\mathrm{Coh}_E \ge 2\}$ **does NOT lie inside the smooth interior $\mathcal D_7$**: it strictly intersects the singular boundary strata $\mathcal D_3, \mathcal D_4, \mathcal D_5, \mathcal D_6$!

*Explicit rank-$3$ witness in $\mathcal D_3$:* Let $v_k = \frac{1}{\sqrt{7}}(1, \omega^k, \omega^{2k}, \dots, \omega^{6k})^\top$ ($\omega = e^{2\pi i/7}$) be the $7$-point DFT basis, and form the rank-$3$ projector state

$$
\rho = \frac{1}{3}\sum_{k=0}^{2} v_k v_k^\dagger \in \mathcal D_3.
$$

Because $\rho$ is circulant with $\rho^2 = \frac{1}{3}\rho$ and uniform diagonal $\rho_{jj} = \frac{1}{7}$, direct calculation gives:
- $\mathrm{rank}(\rho) = 3$ (boundary stratum $\mathcal D_3$, four zero eigenvalues);
- $P(\rho) = \mathrm{Tr}(\rho^2) = \frac{1}{3} \in \bigl(\frac{2}{7}, \frac{3}{7}\bigr]$;
- $R(\rho) = \frac{1}{7P} = \frac{3}{7} \approx 0.429 \ge \frac{1}{3}$;
- $\Phi(\rho) = \frac{P - P_{\mathrm{diag}}}{P_{\mathrm{diag}}} = \frac{1/3 - 1/7}{1/7} = \frac{4}{3} \approx 1.333 \ge 1$;
- $\sum_{l\neq E} |\rho_{El}|^2 = (\rho^2)_{EE} - \rho_{EE}^2 = \frac{1}{21} - \frac{1}{49} = \frac{4}{147}$, so $\mathrm{Coh}_E(\rho) = \frac{1/49 + 8/147}{1/3} = \frac{11}{49}$ and $D^{7D}(\rho) = 1 + 6\,\mathrm{Coh}_E(\rho) = \frac{115}{49} \approx 2.347 \ge 2$.

Adding arbitrarily small weights $\varepsilon > 0$ along $1, 2,$ or $3$ of the remaining DFT modes $v_3, v_4, v_5$ yields continuous families of conscious-window states in $\mathcal D_4$, $\mathcal D_5$, and $\mathcal D_6$ as well.

**Consequence:** Riemannian smoothness of the Bures metric **cannot** be assumed automatically on the conscious window — arguments invoking the Bures metric tensor, Fisher–Rao curvature, or smooth geodesic equations must explicitly restrict to $\mathcal D_7$ (or stay within the metric-space / Uhlmann fidelity formulation on $\mathcal D(\mathbb C^7)$). (The strata are smooth submanifolds of dimension $14r - r^2 - 1$ whose Grassmannian support projections lie in $\mathrm{Gr}_r(\mathbb C^7)$; see [T-185 (ii′)](/docs/proofs/categorical/cohesive-closure#t-185-ii-prime).)

---

## 19. Scope {#summary-final}

The construction of a category, a channel or a truncation can be exact on its specified inputs. To connect it to a physical system or a first-person distinction requires data that determine the interpretation. See [physical correspondence](/docs/proofs/physics/physics-correspondence) and [experience and access](/docs/consciousness/foundations/phenomenal-distinction).
