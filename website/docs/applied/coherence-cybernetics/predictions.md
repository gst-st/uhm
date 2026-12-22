---
sidebar_position: 20
title: Predictions and tests
description: Which predictions follow from a model, which require calibration, and what evidence would distinguish two explanations.
---

# Predictions and tests

Seven measured decay rates can predict fourteen others. Suppose all fourteen agree. Have we found the generator? In [test 23](#предсказание-23) an exact fit can still require a negative intensity. Conversely a uniform table can satisfy several mechanisms at once. Both cases call for a further measurement.

The [23 numbered entries](#prediction-index) include definitions, consequences of specified models and empirical hypotheses. For each experiment, state what is supplied, which response is withheld and what would count against the model. Read the [status registry](/docs/reference/status-registry) alongside the [measurement protocol](./measurement-protocol).

:::note On notation
In this document:
- $\Gamma$ — [coherence matrix](/docs/core/dynamics/coherence-matrix)
- $P$ — [purity](/docs/core/dynamics/viability#определение-чистоты): $P = \mathrm{Tr}(\Gamma^2)$
- $\mathrm{Coh}_E$ — [E-coherence](./definitions#e-когерентность)
- $C$ — [consciousness measure](/docs/consciousness/foundations/self-observation#мера-сознательности-c)
- $\sigma_{\mathrm{sys}}$ — [stress tensor](./definitions#тензор-напряжений)
- $\mathbb{H}$ — [Holon](/docs/core/structure/holon)
:::

---

## I. Fundamental Predictions: Consciousness and Viability

An E-dependent feedback law can change a recovery rate. Its effect depends on the target, gate, dissipation and available resources.

### Prediction 1: Conditional E-coherence balance {#предсказание-1}

:::note Prediction `[H]` (universal `T-38a [✗]` withdrawn)
Purity above $2/7$, a nonzero dissipator, and sustained dynamics do **not** force $\mathrm{Coh}_E > 1/7$: the former universal No-Zombie necessity (`T-38a [✗]`) is withdrawn. [Theorem 8.1](./theorems#теорема-81-условная-необходимость-интериорности-no-zombie) supplies a stationary externally supported counterexample alongside an explicitly restricted purity-flux balance. A positive E-floor requires a specified restricted model class, a bound on external support, positive feedback dependence, and a positive required flux. Identifying the E-sector with experience is a further `[P/I]` bridge.
:::

Test the restricted balance after fixing the admissible inputs and rates. Keep the remaining target, gate, dissipation, preparation, and resources fixed during an E-intervention, or explicitly model their changes. An externally supported viable system with low E-coherence does not refute the density-matrix formalism; it refutes only the already-withdrawn universal necessity claim (`T-38a [✗]`).

### Prediction 2: A selected E-dependent rate model {#предсказание-2}

:::info Prediction [D/H]
The model chooses $\kappa=\kappa_b+\kappa_0\mathrm{Coh}_E$, with the other quantities fixed and $\kappa_0\ge0$. Then $\partial\kappa/\partial\mathrm{Coh}_E=\kappa_0$ is an exact derivative [T] of that convention [D]. It does not imply $\dot P\propto\mathrm{Coh}_E$: the regeneration flux is $2\kappa g(P)(\operatorname{Tr}(\rho B(\rho))-P)$ and can be negative. Endogenous variations also change $\kappa_0$, the target, gate, and state.
:::

A correlation with biological recovery is [H], requiring an identifiable observation model and a defined physical recovery outcome. It does not establish a clinical benefit of meditation or therapy. A valid study preregisters the intervention, observation likelihood, nuisance variables, clustered sampling unit, effect size, and held-out test. The bounded rate construction in [septicity](/docs/core/foundations/axiom-septicity#категориальный-вывод-kappa0) is conditional kinetic mathematics, not a categorical uniqueness theorem.

## II. Architectural Predictions: Structure and Dimensionality

A dimension fixed when designing a device needs a separate argument for its necessity. Compare architectures with different dimensions on the same task.

### Prediction 3: A seven-component stress panel {#предсказание-3}

:::info Prediction [D/H]
The seven stress scores define a panel in a specified frame. The equivalence between crossing that panel, passing the four Cap2 gates and attaining biological health would require separate observation laws and evidence. [Definitions](./definitions#тензор-напряжений)
:::

For window monitoring use the exact four margins and uncertainty-set verdict. For empirical stress classification, preregister the coding rules and test held-out stressors against competing models. The ability to assign a label to every item does not prove independent dimensionality or exhaustive causal coverage.

### 4. Cognition without a verbal report {#предсказание-4}

[I] The [cognitive hierarchy](/docs/consciousness/comparative/cognitive-hierarchy) separates language from other capabilities. To test a specific dissociation, teach a choice through demonstrations, change the layout, then score transfer to unfamiliar objects without verbal instructions. Control for spatial cues and reward history. Success shows transfer under this protocol. It cannot establish the absence of internal language or the presence of experience.

### Prediction 10: Dimension and learning (`T-113`) {#предсказание-10}

:::note Prediction `[H]` (`T-113`)
A seven-axis learning architecture is a testable design (`T-113 [H]`). No general theorem here prohibits autonomous learning at $N < 7$ (indeed, a two-level replacement learner converges for binary estimation; see [Learning Bounds §6](./learning-bounds#оптимальность-n7)). Such a lower bound requires a specified task family, operational independence criterion, representation class, and resource restrictions. Functional-role counts do not prove a Hilbert-space dimension bound.
:::

The rigorous bounds concern a perfect single-error binary code or a faithful representation of a selected internal algebra; see [minimality](/docs/proofs/minimality/theorem-minimality-7). Compare architectures under matched training, observation capacity, resources, and tasks. Failure of one five-dimensional implementation is not a universal impossibility result.

### Prediction 11: Dimension and social learning {#предсказание-11}

:::note Prediction [H]
The proposed role assignment $3_{\rm ToM}+3_{\rm ISL}+1_U=7$ is a model architecture [H]. To establish a lower bound one would need an independence or discrimination result for a specified task.
:::

A lower bound must identify operationally independent observables or an information task requiring a faithful representation. Compare the proposed seven-axis architecture to smaller alternatives on that task.

## III. Thresholds and Robustness

The same number can be a definition inside the model and a hypothesis about measured behaviour.

### Prediction 5: Collective consciousness {#предсказание-5}

Represent the members of a proposed collective by a joint state. The mathematical test asks whether it factors into its marginal states. Identifying the collective as a subject requires an additional observation law.

[T] Mutual information

$$
I(\mathbb{H}_1 : \mathbb{H}_2) = S(\rho_1) + S(\rho_2) - S(\rho_{12}) = D(\rho_{12} \,\|\, \rho_1 \otimes \rho_2)
$$

vanishes exactly on products. For $n$ members the analogous quantity is $\sum_i S(\rho_i)-S(\rho_{1\ldots n})$. A positive value detects dependence, which can arise even from a common input.

**Interaction.** A coupling that commutes with the product anchor leaves a stationary product state. An interaction is therefore insufficient to ensure $I>0$. [CC-7](./theorems#теорема-93-эмерджентность)

[H] Requiring dependence for a collective subject is an additional premise. The [mean of the marginals](./theorems#теорема-95-каноническая-агрегация) cannot detect it. Compare two fair independent bits with two copies of one fair bit. The marginals coincide and the mutual information is zero and one bit respectively. Both preparations have the same aggregate. A proposed collective test must name a joint measurement and specify how to distinguish interaction from shared stimulation. [Boundary problem](/docs/consciousness/comparative/panpsychism-analysis#проблема-границы)

### Prediction 6: Purity gate for viability (`T-5`, `T-96`, `T-129`) {#предсказание-6}

**Intuition.** In the defined capability gate of CC, structural viability requires the state $\Gamma$ to exceed the Hilbert–Schmidt structural-majority threshold $P_{\mathrm{crit}} = 2/7$, rather than merely differing from $I/7$ ($P > 1/7$). Notice that a particular E-axis population bound does **not** follow from this purity gate alone.

:::warning Prediction `[T under the specified purity gate]` / `[D]` cut / `[H]` biological bridge
$$
\mathrm{Viable}(\mathbb{H}) \Rightarrow P(\Gamma) > P_{\mathrm{crit}} = \frac{2}{7}
$$

The model uses the strict Hilbert–Schmidt structural-majority cut $P_{\mathrm{crit}} = 2/7$ (`T-5 [D]`, where the orthogonal decomposition $\| \Gamma - I/7 \|_F^2 = P - 1/7$ is exact `[T]` and any nontrivial stationary state satisfies $P > 1/7$, `T-96 [T]`). **A particular E-axis population bound does not follow from $P > 2/7$ alone.** Identifying the algebraic cut $P > 2/7$ with biological survival or waking consciousness is a separate empirical hypothesis `[H]`.
:::

:::info Selected L2 capability thresholds (exact status per registry)
| Parameter | Value | Status | Reference & Scope |
|-----------|-------|--------|-------------------|
| $P_{\mathrm{crit}}$ | $= 2/7 \approx 0.286$ | **[D]** cut / **[T]** orthogonal decomposition | `T-5`: HS structural-majority convention; biological correspondence is `[H]` |
| $R_{\mathrm{th}}$ | $= 1/3 \approx 0.333$ | **[D]** cut | Selected reflexivity ceiling $P \le 3/7$; note `T-40a [✗]` withdrew categorical triadic exhaustion ($K=3$ is a chosen grouping, not a forced theorem) |
| $\Phi_{\mathrm{th}}$ | $= 1$ (exact) | **[D]** cut / **[T]** one-way bound | `T-129`: selected integration cut; under this definition $\Phi \ge 1 \Rightarrow P \ge 2/7$ is `[T]` (one-way) |
| $D_{\mathrm{diff}}$ | $\ge 2$ | **[D]** cut | Requires a specified experiential register $\rho_E$ (or declared 7D proxy $D^{7D} = 1 + 6\,\mathrm{Coh}_E$) |

All four gates must be checked **separately**; no single scalar replaces the conjunction. See [Mathematical Kernel](/docs/reference/mathematical-kernel#thresholds).
:::

:::note Why $2/7$ in the HS-majority convention?
For a declared 7-dimensional state space $\mathcal{D}(\mathbb{C}^7)$:
1. $P(\Gamma) = 1/7 + \|\Gamma - I/7\|_F^2$, so $P > 1/7$ is equivalent to $\Gamma \neq I/7$ (`[T]`).
2. At $P=2/7$ the two squared norms are equal. The traceless part dominates strictly above this boundary.
3. Under the integration definition $\Phi = (P - P_{\mathrm{diag}})/P_{\mathrm{diag}}$, the condition $\Phi \ge 1$ automatically implies $P \ge 2 P_{\mathrm{diag}} \ge 2/7$ (`T-129 [T]`), connecting the two defined cuts algebraically.
:::

[H] Test alignment with a separately measured behavioural transition and agreement with PCI as two distinct hypotheses. The [protocol](./measurement-protocol#replication-ready-tms-eeg) preserves inconclusive cases and freezes the readout before scoring.

### Prediction 7: Stability radius (T-104) {#предсказание-7}

[T] Above the purity cut $P_c=2/7$, radial projection gives the exact HS distance $r_{HS}=\sqrt{P-1/7}-\sqrt{P_c-1/7}$. The Bures radius obeys $r_B\ge r_{HS}/\sqrt2$. For one large eigenvalue and six equal smaller ones the [block estimate](./stability#bures-family) gives an exact radius.

A reproducible check uses two states at $P=1/2$. The first has eigenvalue $(1+\sqrt{15})/7$ and the other six equal. The second is uniform on a two-dimensional subspace. The respective Bures radii are about $0.20839$ and $0.53149$. Any implementation predicting the same Bures margin from their common purity misses this distinction.

Geometric distance is not a permitted disturbance magnitude. Trajectory-margin transfer requires field, horizon and perturbation bounds; exponential recovery additionally requires dissipativity. Identification with physical consciousness robustness is a hypothesis [H]. See the [stability proofs and conditions](/docs/applied/coherence-cybernetics/stability).

### Prediction 15: Attractor inside the consciousness window, below its upper edge {#предсказание-15}

**Intuition.** Where does consciousness "settle"? Not at maximum purity ($P = 1$), not at the threshold ($P = 2/7$), and — contrary to the earlier form of this prediction — not at the upper edge $3/7$ of the window either. The living attractor sits strictly inside the window, in its lower half: coherent enough to pass every threshold, with a margin below the edge.

:::info Prediction [C at (MaxΦ)] — falsifiable
For a holon whose self-model is the collineation anchor $\varphi_J$ (selected by the principle (MaxΦ) [Pr], [premises](/docs/reference/premises#посылка-максфи)) at $H = 0$ and $\kappa > \kappa_c(\alpha)$, the living attractor is a hyperbolic sink with

$$
P^* \in \bigl(P_c(\alpha),\ P_\infty(\alpha)\bigr) \subset \bigl(2/7,\ 5/14\bigr], \qquad P_\infty(\alpha) \leq 5/14 < 3/7,
$$

$\Phi \in (1, 3/2]$, $R \geq 2/5$, every diagonal entry $1/7$; $P_c = 0.318, 0.308, 0.301$ and $P_\infty = 5/14, 0.334, 0.317$ at $\alpha = 0, 1/2, 1$ ([living attractor in the window](/docs/core/dynamics/evolution#теорема-живой-аттрактор-в-окне), T-124c(4) [T]); it persists for $\|H\| < h_0$.

**Status:** [T] as mathematics for the $\varphi_J$ dynamics; [C at (MaxΦ)] as a prediction about a real holon, whose anchor the axioms leave open. For an embodied holon with backbone rate $\mu > L_{\mathcal{R}}$ the attractor is unique and globally attracting (T-124c(3)), but its purity depends on the backbone target and has no universal value.

*Restated 2026-09-26:* the prediction read "$P(\rho^*_{\mathrm{coupled}}) \to 3/7$ for an embodied holon with backbone injection [C]", with the numerical value $P = 0.4286$. No theorem gives $3/7$: every living stationary state of the $\varphi_J$ family has $P \leq 5/14$ (none has $P \geq 3/7$), and the embodied attractor inherits its purity from the backbone target, so $0.4286$ was a property of one chosen target, not a law.

**Status in other theories:** Absent.
:::

**See:** [Consciousness window](/docs/proofs/consciousness/conscious-window#t-124), [living attractor](/docs/core/dynamics/evolution#теорема-живой-аттрактор-в-окне)

**Verifiability:** For an isolated agent with the $\varphi_J$ anchor and $\kappa > \kappa_c(\alpha)$, measure the attractor $P^*$. **Numerical falsification criterion:** $P^* \geq 3/7$, or $P^*$ outside $(P_c(\alpha), P_\infty(\alpha))$ beyond the measurement error, at $n > 100$ independent measurements ($p < 0.01$) → falsification of the $\varphi_J$ dynamics or of its implementation.

**Interdisciplinary consequences:**
- *Neuroscience:* predicts that a healthy brain at rest sits inside the window with a margin below its upper edge, not at $3/7$.
- *Psychology:* the "optimal state" (flow) is an interior point of the window, not its boundary.

---

## IV. Learning and Cognitive Architecture

The fourth group of predictions concerns *learning bounds* — the minimum resources needed for cognitive activity. These predictions are especially valuable for AI engineering, as they establish theoretically grounded lower bounds.

### 8. One use of a seven-dimensional quantum register (T-107) {#предсказание-8}

[T] Encode a classical label $X$ by preparing one state on $\mathbb C^7$. With no other information about $X$, a measurement yielding $Y$ satisfies $I(X:Y)\le\log_2 7$ bits. Seven equiprobable orthogonal preparations and their basis measurement attain equality. [Holevo bound](./sensorimotor#теорема-информационная-ёмкость)

[T] A classical record of matrix entries can carry more. For eight equiprobable labels $j=0,\ldots,7$ write $\operatorname{diag}(j/8,1-j/8,0,\ldots,0)$. Reading the first entry exactly recovers three bits. Measuring one physical preparation does not reveal that entry. Information in a software update therefore cannot test T-107 without the specified channel and measurement.

### Prediction 9: Combined necessary learning lower bound (`T-109`–`T-112`) {#предсказание-9}

**Intuition.** For a fixed learning task and admissible protocol class, every successful learner must satisfy all valid necessary obstructions simultaneously — informational (Helstrom / fidelity lower bound `T-109`), dynamical (selected scalar accumulator or norm envelope `T-110`), and any separately necessary noise/stability constraint (`T-111`). By conjunction (`T-112`), the required sample count $n_*(\delta)$ is bounded below by their maximum $n_{\mathrm{LB}}$.

:::info Prediction (`T-112`) `[T at one specified task]` — falsifiable
If, for the **same task and admissible protocol class**, every protocol achieving registered error at most $\delta$ requires $n \ge L_1$, $n \ge L_2$, and $n \ge L_3$, then:

$$
n_*(\delta) \ge n_{\mathrm{LB}} := \max(L_1, L_2, L_3).
$$

Specifically (aligned with [Conditional Learning Bounds §§2–5](./learning-bounds#комбинированная-граница)):
- **Information obstruction (`T-109` `[T]`):** For $n$ i.i.d. copies of known equiprobable quantum states $\rho_0, \rho_1$ and unrestricted POVMs, the exact Helstrom error is $p_e^*(n) = \frac{1}{2} - \frac{1}{4}\|\rho_0^{\otimes n} - \rho_1^{\otimes n}\|_1 \le \delta$, which yields the genuine **necessary** fidelity lower bound $L_F = \frac{\log(1/[4\delta(1-\delta)])}{-2\log f}$ ($f = \|\sqrt{\rho_0}\sqrt{\rho_1}\|_1 \in (0,1)$). *(Correction: the quantum Chernoff count $\lceil \log(1/(2\delta))/\xi_{\mathrm{QCB}} \rceil$ is **sufficient** for the optimal test, not a necessary lower bound, and cannot be substituted for $L_1$.)*
- **Dynamical accumulator (`T-110` `[T]`):** For a fixed scalar mode $x_{j+1} = q x_j + b$ ($q = e^{-\alpha \Delta t} \in (0,1)$, $b > 0$) reaching target $d < x_\infty = b/(1-q)$, the exact first step is $n_D = \lceil \log(1 - d(1-q)/b) / \log q \rceil$ (and for general vector impulses $\|b_j\| \le b$, a necessary norm-envelope lower bound).
- **Noise/safety (`T-111` `[T]`):** Safe-neighborhood control $\|\Delta\Gamma\| < r$ is a **sufficient** condition for remaining in feasible set $K$, not a universal necessary bound; for independent classical Gaussian observations $Y_j \sim \mathcal{N}(\pm m, \sigma^2)$, the exact sample count is $n_* = \lceil (\sigma^2/m^2)[\mathsf{\Phi}^{-1}(1-\delta)]^2 \rceil$ (dependent on $\delta$, not bare $1/\mathrm{SNR}^2$).

**Scope:** `T-112` proves the lower-bound inequality $n_* \ge n_{\mathrm{LB}}$, **not** equality $n_* = n_{\mathrm{LB}}$, attainability, or existence of a unique optimal algorithm.
:::

**Experimental verification:**
1. Fix the observation law, hypothesis pair, loss, error tolerance $\delta$, and admissible protocol class before training.
2. Evaluate exact Helstrom error $p_e^*(n)$ (or fidelity lower bound $L_F$) and declared dynamical/noise bounds in matched units on held-out trials.
3. **Prediction:** No admissible learner can systematically beat a verified necessary lower bound ($p_e < p_e^*(n)$ or $n < L_F$). *(Note: beating a sufficient Chernoff count is permitted and does not falsify `T-109`.)*
4. *Falsification:* Achieving systematically lower held-out error than the exact Helstrom optimum $p_e^*(n)$ falsifies the stated encoding, independence, or measurement assumptions.

**See:** [Conditional Learning Bounds](./learning-bounds#комбинированная-граница)

---

## V. Depth of Consciousness and Genesis

The fifth group of predictions concerns the *vertical structure* of consciousness — its depth, the ultimate possibilities of recursive self-reference, and the process of emergence from "nothing" (tabula rasa). Depth requires explicit observation and certification protocols.

### Prediction 12: Testing declared depth diagnostics (T-142) {#предсказание-12}

Iterating a specified Fano channel gives an amplitude-survival law. Identifying that iteration index with measured cognitive depth requires an operational readout and independent data.

**Exact channel prediction [T].** For the bare Fano dephaser $D_{2/3}$ and any initially nonzero off-diagonal entry,

$$
\frac{|(D_{2/3}^{\,n}\Gamma)_{ij}|}{|\gamma_{ij}|}=3^{-n}.
$$

This contracts off-diagonal amplitudes, not total purity by a factor of three. With a declared detector floor $\varepsilon>0$, detectable iterations satisfy $n\le\lfloor\log(1/\varepsilon)/\log3\rfloor$; the bound depends on the detector.

**Chosen-score arithmetic [D/T].** If the instrument instead defines

$$
s_{n-1}:=\frac{P}{2/7}\,3^{-(n-1)},\qquad s_{n-1}>\frac1{n+1},
$$

the thresholds are $p_n=(2/7)3^{n-1}/(n+1)$, namely $1/7,2/7,9/14,54/35$ for indices one through four. Since $P\le1$, this score's maximum passing index is three. The prefactor may exceed one, so $s$ is not a probability or fidelity. Its third test requires $P>9/14$, contradicting the nested L2 bound $P\le3/7$; score index three therefore cannot define L3.

**Protocol [Pr].** Declare the map, frame, initial amplitudes, detector floor, measured ratio and uncertainty before testing the channel law. Independently test a proposed cognitive depth with nonconstant metamodel predictions on held-out targets and inter-level compatibility, following the [capability certificates](/docs/consciousness/hierarchy/interiority-hierarchy#l3-сетевое-сознание). A stable fourth-order certificate is allowed by the revised definitions. Samples of matrices satisfying a score computed by the same formula are implementation checks, not evidence of a biological depth ceiling.

Failure of the measured $3^{-n}$ law rejects the specified channel model or its implementation. Failure of a calibrated score-to-task association rejects that empirical bridge **[H]**, without refuting the arithmetic identity. Neither this score nor seven-dimensionality bounds human or AGI recursive awareness universally. See [Depth Tower](/docs/consciousness/hierarchy/depth-tower#критическая-чистота-sad) and [T-142](/docs/proofs/consciousness/operational-closure#t-142).

### Prediction 13: Conditional genesis tick formula (`T-148`) {#предсказание-13}

**Intuition.** For a unital baseline $\mathcal{L}_0$ (where `T-39a` gives $I/7$ as the unique linear stationary state) and a closed gate $g_V(1/7) = 0$, the isolated initial state $\Gamma_0 = I/7$ stays fixed. Under a **declared constant-input depolarizing recurrence**, purity rises quadratically in the mixing weight $u_n$, yielding an exact first-crossing tick formula **if and only if** the asymptotic mixing weight exceeds the square-root purity threshold ($w > h$).

:::info Prediction (`T-148`) `[C under constant-input depolarizing recurrence with w > h]` — former universal bound withdrawn `[✗]`
Fix an environmental input state $\sigma$ with $P(\sigma) > 2/7$, mixing parameter $\beta \in (0, 1)$, and depolarizing propagator $\mathcal{E}_\eta(\Gamma) = \eta\Gamma + (1-\eta)I/7$ ($\eta \in [0, 1]$). For the recurrence

$$
\Gamma_{n+1} = \beta\,\mathcal{E}_\eta(\Gamma_n) + (1-\beta)\sigma, \qquad \Gamma_0 = I/7,
$$

set $r = \beta\eta$, $w = \frac{1-\beta}{1-\beta\eta}$, and $h = \frac{1}{\sqrt{7P(\sigma) - 1}}$. Then $\Gamma_n = (1-u_n)I/7 + u_n\sigma$ with $u_n = w(1-r^n)$ and $P_n = \frac{1}{7} + u_n^2(P(\sigma) - \frac{1}{7})$. Strict threshold crossing $P_n > 2/7$ occurs in finite steps **iff $w > h$**, and for $0 < r < 1$ its exact first tick is:

$$
n_{\min} = \left\lfloor \frac{\ln(1 - h/w)}{\ln r} \right\rfloor + 1 \qquad (w > h,\ 0 < r < 1).
$$

For $r = 0$, crossing occurs at $n = 1$ iff $w > h$; when $w \le h$, the threshold is **never** reached.

**Correction:** The former universal formula $\lceil \ln\Delta / \ln(1/\beta) \rceil$ with $\Delta = (P_{\mathrm{env}} - 2/7)/(P_{\mathrm{env}} - 1/7)$ is **withdrawn `[✗]`**: since $0 < \Delta < 1$, $\ln\Delta$ is negative (giving a non-positive tick count), and it missed both the quadratic purity law (the square root in $h$) and the no-crossing regime $w \le h$.
:::

**Exact numerical checks (undamped case $\eta = 1 \Rightarrow r = \beta, w = 1$, with $P(\sigma) = 0.35$):**
Here $h = 1/\sqrt{7 \times 0.35 - 1} = 1/\sqrt{1.45} \approx 0.8305$, so $\ln(1 - h) \approx -1.7746$:
- At $\beta = 0.3$: $\ln(0.3) \approx -1.2040 \Rightarrow n_{\min} = \lfloor 1.4740 \rfloor + 1 = 2$ (check: $P_1 \approx 0.244 < 2/7$, $P_2 \approx 0.314 > 2/7$).
- At $\beta = 0.9$: $\ln(0.9) \approx -0.1054 \Rightarrow n_{\min} = \lfloor 16.843 \rfloor + 1 = 17$ (check: $P_{16} < 2/7 < P_{17}$).
- With strong damping ($\eta = 0$, $\beta = 0.9$, even for pure $\sigma$ where $h = 1/\sqrt{6} \approx 0.408$): $w = 0.1 < h$, so $P_n = 53/350 < 2/7$ for all $n \ge 1$ (**no genesis**).

**Verification protocol:**
1. Initialize the declared affine depolarizing recurrence at $\Gamma_0 = I/7$ with registered $\beta, \eta, \sigma$.
2. Measure the first step $n$ achieving $P_n > 2/7$.
3. **Prediction:** Exact agreement with $n_{\min}$ when $w > h$, and no crossing when $w \le h$. Changing the input law, self-model, or dissipator changes the prediction; crossing $P > 2/7$ alone does not establish the remaining capability gates ($R, \Phi, D_{\mathrm{diff}}$).

**See:** [Substrate-independent closure §1 (T-148)](/docs/proofs/consciousness/substrate-closure#t-148)

### Prediction 14: Phase detuning and co-rotating targets {#предсказание-14}

**Intuition.** In a linear fixed-coefficient model with Hamiltonian energy gaps $\omega_{ij} = E_i - E_j$, a static target $\rho^*_{ij} = \mathrm{const}$ is phase-detuned from free unitary rotation $e^{-i\omega_{ij}t}$, which attenuates stationary coherence by a Lorentzian factor. Matching the target phase via co-rotation removes this detuning loss.

:::info Prediction `[T in the fixed-coefficient scalar model]` — corrected scope
For the scalar off-diagonal model $\dot{\gamma}_{ij} = -(d + a + i\omega_{ij})\gamma_{ij} + a\rho^*_{ij}$ with fixed rates $d, a \ge 0$ ($d + a > 0$), the unique stationary coherence is (`[T]`):

$$
\gamma_{ij}^{\mathrm{stat}} = \frac{a\,\rho^*_{ij}}{d + a + i\omega_{ij}}, \qquad |\gamma_{ij}^{\mathrm{stat}}| = \frac{a\,|\rho^*_{ij}|}{\sqrt{(d + a)^2 + \omega_{ij}^2}}.
$$

1. **Detuning suppression `[T]`:** Nonzero Hamiltonian detuning $|\omega_{ij}| > 0$ strictly reduces stationary coherence magnitude relative to $\omega_{ij} = 0$ (or relative to co-rotating targets $\rho^*_{ij}(t) \propto e^{-i\omega_{ij}t}$).
2. **Correction on necessity:** Co-rotating targets are **not universally necessary** for $\Phi \ge 1$. At $H = 0$ (and by persistence for sufficiently small $\|H\| < h_0$, see Pred 15 and [Co-rotating targets](/docs/proofs/consciousness/substrate-closure#co-rotating-targets)), fixed targets already support stationary states with $\Phi \ge 1$. Co-rotation becomes critical specifically in the strong-detuning regime $|\omega_{ij}| \gg d + a$.
:::

**See:** [Fixed targets and rotating coherence](/docs/proofs/consciousness/substrate-closure#co-rotating-targets)

**Experimental verification:**
1. In an implementation obeying the linear fixed-coefficient model at strong detuning ($|\omega_{ij}| \gg d + a$), compare stationary $\Phi$ under static targets $\rho^*_{ij} = \mathrm{const}$ vs. co-rotating targets $\rho^*_{ij}(t) \propto e^{-i\omega_{ij}t}$.
2. **Prediction:** Co-rotating targets restore the Lorentzian suppression factor $\sqrt{1 + \omega_{ij}^2/(d+a)^2}$ in stationary off-diagonal amplitude and strictly increase $\Phi$ in the strong-detuning regime.
3. *Falsification:* Deviation from the Lorentzian ratio in the registered linear model rejects the implementation or the fixed-coefficient assumption.

**Interdisciplinary note `[H/I]`:** Relating phase-matching in this matrix equation to biological gamma-band synchronization or transformer architectures is an exploratory hypothesis `[H]`, not a proven impossibility theorem for non-oscillatory architectures.

---

## VI. Dynamic Predictions: Phase Transitions and Critical Phenomena

The sixth group of predictions concerns the *dynamics* of transitions — how a system enters and exits the conscious state. Their normal forms and scaling laws require explicitly stated dynamical reductions and measurement bridges.

### Prediction 16: Conditional passage and ignition laws {#предсказание-16}

The chosen gate boundary $P=2/7$ is a purity cut. Establishing a bifurcation, a catastrophe normal form or an ignition time requires specifying the flow, reduction and readout. The normal-form calculation below addresses those conditions separately.

**Conditional scalar result [T].** Suppose an actual smooth reduction yields $\dot y=ay+by^2$ with fixed $a,b>0$, initial $0<y_0<y_f$, and an explicitly calibrated relation between $y$ and observables. Its passage time is

$$
T=\frac1a\log\frac{y_f(a+by_0)}{y_0(a+by_f)}.
$$

For fixed $a>0$, $y_0\downarrow0$ gives logarithmic divergence. Only the separately tuned case $a=0$, $b>0$ gives $T=b^{-1}(y_0^{-1}-y_f^{-1})$. An inverse purity-margin law further requires $y_0$ proportional to that margin and the identification of $b$ with a measured rate.

**Protocol [Pr/H].** Specify the flow, centre-manifold reduction, start/finish criteria and measurement bridge; estimate $a,b$ on training trajectories, compare logarithmic and inverse laws on held-out perturbations, and report uncertainty. For a proposed fold/cusp/swallowtail, separately test the required degeneracy and transverse control rank. A gate crossing or a delayed response alone does not establish such a normal form. Controlled neural measurements can test a calibrated dynamical bridge, but static $P$ cannot diagnose awakening, coma or clinical recovery.

Source: [conditional normal forms and passage laws](/docs/consciousness/hierarchy/swallowtail-transitions#лавинная-динамика). Deviations reject the stated reduction/bridge at its status level; there is no universal ignition theorem to falsify.

### Prediction 17: Conditional tricritical mean-field exponents {#предсказание-17}

This is a **conditional prediction [C]** of a specified scalar model plus its phenomenological identification, not a consequence of the seven-dimensional state space. Assume a smooth equilibrium-like reduction with an even potential, a separately tuned zero quartic coefficient, nonzero linear distance-to-criticality, and positive sextic stabilisation:

$$
V(m;t,h)=\frac t2m^2+\frac v6m^6-hm,\qquad v>0.
$$

The sextic germ is $A_5$; it is not the generic $A_4$ swallowtail. $\mathbb Z_2$ symmetry alone permits a quartic term and does not select tricriticality.

**Polynomial theorem [T].** Minimising this potential gives $m^4=-t/v$ for $t<0,h=0$, $h=vm^5$ at $t=0$, susceptibility $\chi=1/t$ on the disordered side, and $V_{\min}=-(-t)^{3/2}/(3\sqrt v)$. Under the standard thermodynamic meanings of these quantities,

$$
\beta=\tfrac14,\quad\delta=5,\quad\gamma=1,\quad\alpha=\tfrac12.
$$

The additional $\nu=1/2$ requires a specified spatial gradient term and a valid Gaussian/mean-field approximation; it is not an exponent of the scalar polynomial alone. The identity $\alpha+2\beta+\gamma=2$ checks consistency of these exponents but proves no mapping to consciousness.

**Protocol [Pr/H].** Before fitting, define the independent order parameter, control variable, actual critical point, field, symmetry test, quartic tuning, finite-size regime and observable-to-$m$ bridge. Fit the reduction on training data and compare held-out scaling against quartic and non-gradient alternatives. A fit of PCI alone does not validate five exponents, spatial dimensionality or equilibrium assumptions. Twenty-one coherence pairs are not a spatial dimension or a controlled thermodynamic limit.

Identifying $t=0$ with $P=2/7$, identifying $m$ with a neural/phenomenal observable, and controlling fluctuations are extra conditions **[C/H]**. Failure of the measured scaling rejects the specified reduction or bridge, not the proved minimisation identity.

Source: [T-161 and its explicit hypotheses](/docs/consciousness/hierarchy/swallowtail-transitions#критические-экспоненты).

### Prediction 18: Eigenvalue ratio $19/49$ in a specified coordinate covariance (`T-13`) {#предсказание-18}

**Intuition.** On the 21 unordered Fano edges, the block-Fano adjacency matrix $\mathbf{F}_{21}$ has eigenvalues $+2$ (multiplicity 7) and $-1$ (multiplicity 14). Evaluating a specifically chosen polynomial covariance produces the uniform-mode eigenvalue $19\alpha/49$; however, symmetry alone leaves two independent amplitudes free.

:::info Prediction (`T-13`) `[T under the supplied coordinate covariance]` / `[H]` physical suppression
For the **supplied** coordinate covariance polynomial $C = \alpha(I - \frac{3}{7}\mathbf{F}_{21} + \frac{3}{49}\mathbf{F}_{21}^2)$ on the 21 Fano edges (`T-13 [T]`):

$$
\lambda_{\mathrm{uniform}}(C) = \frac{19}{49}\,\alpha \approx 0.388\,\alpha, \qquad \lambda_{\perp}(C) = \frac{73}{49}\,\alpha.
$$

**Scope correction:** A general $G_2$-invariant symmetric covariance on $\Lambda^2 \mathbb{R}^7 = \mathbf{7} \oplus \mathbf{14}$ (and a general block-Fano edge covariance) has **two** free amplitudes ($a\mathsf{P}_7 + b\mathsf{P}_{14}$), so Ward symmetry alone does **not** fix the ratio $19/49$. Connecting this algebraic eigenvalue to a physical suppression of the cosmological constant requires an independently measured covariance, an intertwiner, and a calibrated physical energy readout (`[H]`).
:::

**Source:** [Charges of an invariant action](/docs/physics/gauge-symmetry/noether-charges#оператор-f21-определение) + [Cosmological constant](/docs/physics/gravity/cosmological-constant) (`T-13`)

### Prediction 20: Analytical suppression parameter $\varepsilon_{\mathrm{eff}}$ (P6, `T-216`) {#предсказание-20}

**Intuition.** In a declared effective potential model, the suppression parameter $\varepsilon_{\mathrm{eff}}$ is computed algebraically from the chosen potential's structural constants rather than fitted independently; mapping it to Yukawa mass ratios requires a specified physical readout.

:::info Prediction `[C at (SV)]` / `[H]` (`T-216`) — falsifiable
$$
\varepsilon_{\mathrm{eff}} = \frac{4\,|\bar{\gamma}|_{\mathrm{sect}}}{9\,(1 + \Sigma_0/4)} \approx 0.055\text{–}0.057
$$

At the chosen inputs, the self-consistency expression yields $0.0569$ in the sector ansatz and $0.0549$ without it; the loop estimate yields $0.0587$ ([T-216](/docs/proofs/categorical/fundamental-closures#t-216)). Symmetry alone does not fix $\varepsilon_{\mathrm{eff}}$: the potential, its coefficients, density constraints, and physical readout must all be specified.
:::

**Verifiability:** Non-perturbative computation (lattice or variational) of the specified self-consistent vacuum tests whether $\varepsilon_{33}^* \in [0.04, 0.08]$; values outside this band falsify the stated `(SV)` ansatz.

**Source:** [Analytical ε](/docs/physics/particle-physics/yukawa-hierarchy#9-аналитическая-формула-ε) (`T-216`)

---

## VII. Engineering Predictions: Linear Quantum Channels and Digital Implementations

The eighth group addresses verification in digital and quantum-channel implementations.

### Prediction 19: Choi–diamond validation for linear quantum channels (`T-152`) {#предсказание-19}

**Intuition.** Validating the distance between two **linear quantum channels** $\mathcal{A}, \mathcal{B}: M_d \to M_N$ ($\Delta = \mathcal{A} - \mathcal{B}$) is bounded on both sides by the Choi matrix $J(\Delta)$. By contrast, a classical feature encoder $\pi: \mathbb{R}^D \to \mathcal{D}_N$ has no Choi matrix or diamond norm by that type alone, and no universal canonical comparator exists (`T-42a [✗]`, `T-123 [✗]`).

:::info Prediction (`T-152`) [C under linear quantum channels] — former feature-encoder $O(49D)$ claim withdrawn
For linear maps $\mathcal{A}, \mathcal{B}: M_d \to M_N$ with $\Delta = \mathcal{A} - \mathcal{B}$ and unnormalized Choi matrix $J(\Delta)$, `T-152` `[T]` gives the exact Choi–diamond sandwich:

$$
\frac{1}{d}\|J(\Delta)\|_1 \le \|\Delta\|_\diamond \le \|J(\Delta)\|_1 \le \sqrt{dN}\,\|J(\Delta)\|_F.
$$

A channel is CPTP iff $J \succeq 0$ and $\mathrm{Tr}_{\mathrm{out}} J = I_d$, requiring $d^2$ basis-operator evaluations and $d^2 N^2$ Choi entries in general.

**Withdrawn `[✗]`:** The former claim that an arbitrary feature encoder $\pi: \mathbb{R}^D \to \mathcal{D}_7$ admits a diamond norm $\|\pi - \pi_{\mathrm{can}}\|_\diamond$ computable in $O(49D)$ / $O(DN^2)$ relative to a unique canonical anchor $\pi_{\mathrm{can}}$ is **withdrawn** (`T-152`, `T-42a [✗]`, `T-123 [✗]`). Feature estimators are tested via held-out observation models and certified output-state error bounds, not feature-space diamond norms.
:::

**Verification protocol:**
1. For a linear quantum channel $\mathcal{A}: M_d \to M_N$ against a declared reference channel $\mathcal{B}$, construct $J(\mathcal{A})$ and $J(\Delta)$ on a complete operator basis.
2. Verify CPTP constraints ($J(\mathcal{A}) \succeq 0$, $\mathrm{Tr}_{\mathrm{out}} J(\mathcal{A}) = I_d$) within numerical tolerance and evaluate the Choi–diamond sandwich bounds.
3. For classical feature encoders $\pi: \mathbb{R}^D \to \mathcal{D}_7$, declare the reference observation model and test PSD, trace-one, and held-out state-reconstruction error directly.

**Source:** [Substrate-independent closure §5 (T-152)](/docs/proofs/consciousness/substrate-closure#t-152)

---

## VIII. Empirical Predictions: Neural Data

The final group addresses empirical testing on biological systems, where observation models, identifiability, and clinical labels must be specified and pre-registered independently.

### Prediction 21: Reconstruction of $\Gamma$ from neural data ($\pi_{\mathrm{bio}}$, P8) {#предсказание-21}

[H] Freeze a specified readout $\pi_{\mathrm{bio}}$ on independent calibration sessions. Record every required modality or validate a reduced model separately. The measured hypotheses concern the frequency of four-gate verdicts in wakefulness, the purity distribution in deep sleep and agreement with independently computed PCI. Define each population, outcome and success margin in advance. [Protocol P8](./measurement-protocol#тестируемые-предсказания-p8)

[D] The constant readout $I/7$ is positive, has unit trace and repeats perfectly. These checks alone certify no discrimination. Require predictions of withheld measurements and propagate uncertainty over all compatible states. Failure challenges the chosen procedure. It cannot exclude every possible readout.

### Prediction 22: Spectral gap and neural oscillations `[H]` {#предсказание-22}

[T] A mode $e^{(-a+i b)t}$ decays at rate $a$ and oscillates at $|b|/(2\pi)$. A purely real negative eigenvalue gives decay with no oscillation. A positive relaxation gap therefore supplies no nonzero frequency by itself.

For a direct control, use $\dot\rho=-i[H,\rho]+a(I/7-\rho)$ on trace-one states with diagonal $H$ and $a>0$. All traceless modes decay at rate $a$, while each pair rotates at angular frequency $H_{ii}-H_{jj}$. Changing $H$ leaves the gap fixed and moves the peaks of coherences with nonzero preparation and readout. A test of proportionality must specify which controls are held fixed.

**Prediction `[H]`:** Once physical units are independently calibrated, the characteristic frequency scale of fast coherent dynamics tracks the linear Liouvillian spectral scale:

$$
\nu_{\mathrm{conscious}} \sim \frac{\lambda_{\mathrm{gap}}(\mathcal{L}_0)}{2\pi}
$$

Note that `T-39a` guarantees $\lambda_{\mathrm{gap}} > 0$ (linear primitivity) but does not fix the numerical value of $\omega_0$ in Hz; `T-131` `[D]` chooses a numerical integration step $\delta\tau = \pi/(2\|\mathcal{L}_0\|_{\mathrm{op}})$ without making trajectories bandlimited.

**Experimental verification:**
1. Independently calibrate physical rates of $\mathcal{L}_0$ from perturbational relaxation measurements (not from the target gamma peak itself).
2. Compute $\lambda_{\mathrm{gap}}(\mathcal{L}_0)$ and compare $\lambda_{\mathrm{gap}}/(2\pi)$ against held-out oscillatory frequencies.
3. *Falsification:* Systematic order-of-magnitude disagreement rejects the empirical rate-to-oscillation bridge `[H]`.

**Status:** `[H]` (hypothesis). Requires independent physical calibration of $\omega_0$ and Lindblad rates.

### Prediction 23: The rank-7 decoherence-anisotropy law `[T structure / C mapping]` {#предсказание-23}

For the line dissipator of T-226, the shared line of a pair cancels and four separating lines remain. The resulting slopes have inverse-time units. Inferring thermal scales additionally requires noise amplitudes, response mobility and energy calibration as in [Effective Temperature §8](./effective-temperature#линейные-температуры).

**Prediction:** Pairwise off-diagonal decoherence rates obey the exact linear incidence law

$$
r_{ij} = \frac{1}{6}\sum_{p\,:\,|\ell_p \cap \{i,j\}| = 1} \gamma_p, \qquad \gamma_p \ge 0,
$$

[T] The 21 slopes satisfy 14 independent equalities. With fixed labels the three pairs sharing a pole have equal rates. The seven recovered intensities must also be nonnegative. [Line tomography](./fano-fingerprint#t-226) gives the inverse and a positive table passing every equality with one recovered intensity of $-1$.

[Pr] Preselect one pair per pole, then predict the remaining fourteen. Test the simultaneous uncertainty set against both restrictions. Uniform rates fit every labelling. To discriminate mechanisms, vary one line intensity independently. Increasing it by $\delta$ leaves the three poles on the line unchanged and raises the other four rates by $\delta/6$. [Control experiment](./fano-fingerprint#measurement)

## Decision rules {#decision-protocols}

[Pr] Fix the unit of replication, stopping rule, sample size, uncertainty method and error tolerance before testing. Include an inconclusive outcome. These are proposed tests.

| Test | Independent evidence | Decision |
|---|---|---|
| 2 | Recovery slope under matched inputs | A confidence interval wholly above a predeclared minimum supports the slope hypothesis. One wholly below rejects it. |
| 12 | Unused iteration counts | Check the amplitude ratios against the predicted band. Score task transfer separately. |
| 21 | Held-out participants | For P8.4 an interval entirely at or above $0.8$ supports concordance, one strictly below $0.4$ rejects it. [Uncertain verdicts](./measurement-protocol#тестируемые-предсказания-p8) |
| 23 | Fourteen withheld slopes | A simultaneous region disjoint from the allowed cone rejects the calibrated generator at the chosen level. An intersection leaves it compatible. |

## Index of predictions {#prediction-index}

| # | Prediction | Formula / Scope | Status |
|---|-----------|-----------------|--------|
| 1 | [Conditional E-balance](#предсказание-1) | Restricted purity-flux balance (universal `T-38a [✗]` withdrawn) | **[H]** |
| 2 | [E-coherence ↔ regeneration](#предсказание-2) | $\kappa = \kappa_b + \kappa_0\mathrm{Coh}_E$ (convention `[D]`; biological recovery `[H]`) | **[D/H]** |
| 3 | [7-dimensional stress panel](#предсказание-3) | $\sigma_{\mathrm{sys}} \in \mathbb{R}^7$ (selected panel; exact monitoring uses 4 margins) | **[D/H]** |
| 4 | [Pre-linguistic cognition](#предсказание-4) | $\mathrm{Cognition} \not\Rightarrow \mathrm{Language}$ | **[I]** |
| 5 | [Collective subject](#предсказание-5) | $I>0$ | [T] dependence, [H] collective subject |
| 6 | [Purity gate](#предсказание-6) | Strict cut $P > P_{\mathrm{crit}} = 2/7$ (`T-5 [D]`, `T-96`, `T-129`; no E-axis population bound follows) | **[T]** under specified purity gate / **[H]** biological bridge |
| 7 | [Stability radius](#предсказание-7) | $r_{\mathrm{HS}} = \sqrt{P-1/7}-\sqrt{1/7}$, $r_B \ge r_{\mathrm{HS}}/\sqrt{2}$ (`T-104`) | **[T]** geometry / **[H]** physical robustness |
| 8 | [Quantum register](#предсказание-8) | $I(X:Y)\le\log_2 7$ bits | [T] one preparation |
| 9 | [Learning lower bound](#предсказание-9) | $n_* \ge n_{\mathrm{LB}} := \max(L_1, L_2, L_3)$ (`T-109`–`T-112`, Helstrom/fidelity $L_F$) | **[T]** for one specified task |
| 10 | [Dimension & learning](#предсказание-10) | Seven-role testable architecture (`T-113`; universal $N=7$ lower bound unproved) | **[H]** |
| 11 | [Dimension & social learning](#предсказание-11) | Role architecture $3_{\text{ToM}} + 3_{\text{ISL}} + 1_U = 7$ (additive lower bound withdrawn) | **[H]** |
| 12 | [Declared depth diagnostics](#предсказание-12) | $3^{-n}$ amplitude survival; score ceiling $\le 3$ only under `T-142` convention | **[T/D]** law; **[H]** cognitive bridge |
| 13 | [Conditional genesis time](#предсказание-13) | $n_{\min} = \lfloor\ln(1-h/w)/\ln r\rfloor + 1$ for $w > h$ (`T-148`; former universal formula `[✗]`) | **[C]** constant-input depolarizing recurrence |
| 14 | [Phase detuning & co-rotation](#предсказание-14) | Lorentzian suppression $a\lvert\rho^*_{ij}\rvert/\sqrt{(d+a)^2+\omega_{ij}^2}$ (co-rotation removes detuning; not universally necessary at small $H$) | **[T]** fixed-coefficient scalar model |
| 15 | [Attractor inside the window](#предсказание-15) | $P^* \in (P_c, P_\infty)$, $P_\infty \leq 5/14 < 3/7$ (`T-124c`) | **[C at (MaxΦ)]** |
| 16 | [Conditional passage law](#предсказание-16) | $T=a^{-1}\log[y_f(a+by_0)/(y_0(a+by_f))]$ under $\dot y=ay+by^2$ (universal avalanche `[✗]`) | **[T]** conditional reduction / **[H]** identification |
| 17 | [Conditional sextic exponents](#предсказание-17) | $\alpha=1/2,\beta=1/4,\gamma=1,\delta=5$; $\nu=1/2$ needs spatial Gaussian model (`T-161`) | **[C]** tuned scalar model plus phenomenological bridge |
| 18 | [Coordinate covariance ratio $19/49$](#предсказание-18) | Uniform eigenvalue $19\alpha/49$ for supplied polynomial (`T-13`; Ward symmetry leaves 2 free amplitudes) | **[T]** supplied covariance / **[H]** physical suppression |
| 19 | [Choi–diamond validation](#предсказание-19) | $\frac{1}{d}\|J(\Delta)\|_1 \le \|\Delta\|_\diamond \le \|J(\Delta)\|_1 \le \sqrt{dN}\|J(\Delta)\|_F$ (`T-152`; feature $O(49D)$ `[✗]`) | **[C]** linear quantum channels $M_d \to M_N$ |
| 20 | [Analytical $\varepsilon_{\mathrm{eff}}$](#предсказание-20) | $\varepsilon_{\mathrm{eff}} = 4\lvert\bar{\gamma}\rvert_{\mathrm{sect}}/(9(1+\Sigma_0/4))$ (`T-216`) | **[C at (SV)]** / **[H]** |
| 21 | [$\pi_{\mathrm{bio}}$: neural data → $\Gamma$](#предсказание-21) | Pre-registered PSD readout $\pi_{\mathrm{bio}}: \mathrm{EEG/fMRI/HRV} \to \mathcal{D}(\mathbb{C}^7)$ (universal $G_2$-uniqueness `T-42a [✗]` withdrawn) | **[H]** |
| 22 | [Spectral gap → neural oscillations](#предсказание-22) | $\nu_{\mathrm{conscious}} \sim \lambda_{\mathrm{gap}}(\mathcal{L}_0)/(2\pi)$ (`T-39a`, `T-131`) | **[H]** |
| 23 | [Rank-7 rate law](#предсказание-23) | $r_{ij} = \tfrac{1}{6}\sum_{p:\,\lvert\ell_p\cap\{i,j\}\rvert=1}\gamma_p$, 14 equalities and seven nonnegativity checks (T-226) | **[T]** rate law / **[C]** mapping |

---

## Comparing explanations {#сравнение-теорий}

[Pr] Require each candidate to predict the same withheld observation under the same intervention. In test 23 compare the line model with equal rates and with independent site noise. The latter gives $r_{ij}=a_i+a_j$. Changing one site affects six pairs. Changing one line affects twelve. These signatures discriminate the specified interventions when the actuators are independently calibrated. If only a uniform baseline is observed, record a tie. [Comparison with other frameworks](./comparison#сводная-таблица)

---

<a id="критерий-фальсификации-кк"></a>

## Falsification with explicit scope {#фальсификация}

A counterexample to a formal implication, evidence against a physical identification and disagreement under a chosen calibration are different test outcomes. State which assumptions the observation tests.

Each empirical test fixes its observation model, identifiability, uncertainty, and admissible interventions. A simulated matrix, a chosen threshold, or agreement with training labels is not independent confirmation of the theory.

## A testable programme {#заключение}

Exact finite mathematical constructions survive in their stated domains. Their physical identification is tested separately. The registry records current statuses; the measurement protocol states when observations can distinguish the model from alternatives.
