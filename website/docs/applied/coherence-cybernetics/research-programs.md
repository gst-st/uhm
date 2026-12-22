---
sidebar_position: 22
title: Research programmes
description: Tests for context, memory and reuse of a control law, with explicit physical constraints and observation models.
---

# Research programmes

A controller gives the right answer on every recorded trial. Which new trial would make a different rule disagree? This question gives three starting points for coherence cybernetics. Change one input outside the active pair. Hide a distinction the controller might need. Reuse the proposed law more times than during calibration.

## Three experiments with exact controls {#controls}

### Change one mark {#context}

[Pr] Replay the [lamp protocol](./introduction#one-history) with the three requests $3$, $0,3$, $0,1,3$. Hold the proposed move fixed. Use an independent phase sweep to check each reply. Even a controller allowed to decline a legal move must switch somewhere if it moves isolated marks and always preserves feasibility. A second apparatus allowing each offset its own start removes the conflict. This comparison tests the [common history premise](/docs/core/foundations/common-history#experiment).

[T] On a finite connected exchange graph with removal allowed, isolated moves required and only exchange or waiting available, a [control bit](/docs/core/foundations/first-bit#condition) is forced exactly when two arrangements with equal counts differ in admissibility. Testing each edge in a single background can miss it. The [exhaustive test](/docs/core/foundations/first-bit#checks) requires the stronger rule of executing every legal exchange. Record intermediate refusals, since the final state is restored.

### Remove a sample {#memory}

[Pr] Use the [four-phase return test](./measurement-protocol#ambiguous-records). At one possible error and six samples, two instruments with the same least period give different guarantees. Score both guaranteed actions and abstentions. Remove the last sample, then restore it and append another. Comparing only average accuracy can hide a collision requiring opposite actions.

### Reuse the law {#reuse}

[T] An address $i$ and a signal $j$ evolve simultaneously. Increase the address by one and increase the signal by one exactly when $j<i+k$. Compare $k=1$ and $k=2$. On the diagonal $i=j$ they agree forever. Now run blocks of $b$ steps, retaining the final signal of each block. Use successive integers as leaves and combine overlapping neighbours, smaller value as address. If the two inputs are $i,i+1$, the first model misses one increment, while the second misses none. Each layer therefore shifts the row by $b$ or $b+1$.

[Pr] Start with $b+1$ leaves from zero through $b$. With $b=4$ the final values at depth four are 16 and 20. Reading positions as $\lfloor(x+s)/b\rfloor$ with any common integer origin $s$ leaves exactly one cell of disagreement. Vary origin, width and depth independently. Keep the number of executed updates in the cost. For more general thresholds, testing only even widths can miss a failure at every odd width. [Depth proof](/docs/core/foundations/law-selection#depth) · [Width dependence](/docs/core/foundations/law-selection#resonance)

## Which part of the decision changed? {#feedback-tests}

[Pr] Separate three explanations for a reversal. The available commands may have changed, a new reply may have changed their ranking, or a new test may have ruled out the previous choice. Record the offered commands, the result of each comparison and the obligations in force before deciding.

| Intervention | Prediction in the specified model | Control |
|---|---|---|
| Hold the query index fixed and change the previous remainder | A [feedback controller](/docs/core/foundations/internal-value#test) must change its command in the matched trial | A blind deterministic machine with no external clock can [replay seven full-erasure cycles with 22 states](/docs/core/foundations/internal-value#clock). An unperturbed match leaves this explanation open. |
| Give each of two recoveries one attempt at a time | The [first ready signal](/docs/core/foundations/origin-of-need#race) compares recovery lengths | Log service per side. Unequal service can reverse the order. Under the [one-write rule](/docs/core/foundations/priority-revision#limit), each repeat consumes at least one unit of the lead. |
| Preserve both signals from each encounter and add a new contact | A [comparison](/docs/core/foundations/evaluation-criteria#experiment) can change despite agreement on earlier tests | Compare with a summary keeping each maximum separately. It can combine capabilities that never occurred together. |
| Add binding tests while fixing capabilities and offers | Under the [authorization rule](/docs/core/foundations/principle-revision#promise) the permitted set can only shrink | If the sole permitted action switches, some other input changed. Test [hidden memory](./measurement-protocol#memory-swap). |

The task definition matters too. A [probe that fails today](/docs/core/foundations/acquired-observation#goal) can identify a useful command for the next level. On [two hidden loads](/docs/core/foundations/acquired-observation#choice), a rule requiring progress on *each* move and preserving reverse action faces incompatible first moves. A test for eventual growth alone can miss that difference. In a network, check [neighbouring levels for cycles](/docs/core/foundations/need-for-development#cycle) as well as self-contact.

## Physical assumptions and limits

[P] P1–P4 describe possible restrictions on implementations. F1–F10 below specify properties one can ask of a model. A proposed implication needs shared variables, units and a proof. A model meeting all premises and violating the conclusion refutes it.

### P1. Resetting a bit {#p1-принцип-ландауэра}

[C] Suppose the sole entropy sink is a bath at $T$, all auxiliary devices return to their initial state, and the memory loses one bit of entropy with no side information. From $\Delta S_{\rm bath}=Q/T$ and nondecreasing total entropy follows $Q\ge k_B T\ln 2$. Resetting an already known zero need remove no uncertainty. The purity change alone does not specify the entropy budget.

### P2. Fluctuation and response {#p2-фдт}

[Pr] Calibrate the response to a small imposed input separately from the spontaneous noise spectrum. Specify the equilibrium or effective model, bandwidth and units before comparing them. [Effective temperature](./effective-temperature)

### P3. Information and power {#p3-информация-энергия}

[C] For repeated independent resets as in P1, divide total heat by elapsed time. At $r$ bits erased per second the mean exported power is at least $rk_BT\ln 2$. Counting commands or matrix updates as erased bits requires an additional model.

### P4. Retention under disturbance {#p4-иммунитет-ядра}

[Pr] Specify a readable distinction, allowed perturbations and a delay. Test recovery of both meanings after every allowed disturbance in a finite model. In a statistical study give the distribution and error tolerance. [Stability](./stability)

## Conditions on a model

### F1. Compactness {#f1-компактность}

[T] Density matrices in fixed finite dimension form a closed bounded set and hence a compact one. It contains continuously many mixtures when the dimension exceeds one.

### F2. Entropy balance {#f2-диссипативность}

[T] A unitary preserves entropy. A reset to a pure state lowers it for any mixed input. A reset to the uniform state raises it for any other input. State preservation alone fixes no sign.

### F3. Nondegeneracy {#f3-невырожденность}

[T] Positive diagonal entries do not ensure full rank. A pure uniform superposition has all seven populations equal to $1/7$ and rank one. State any required lower bound on eigenvalues separately.

### F4. Contraction {#f4-рефлексивное-сжатие}

[T] A strict uniform contraction of a nonempty complete metric space into itself has a unique attracting fixed point. The identity has Lipschitz constant one and every iterate is stationary. Failure of contraction alone cannot diagnose instability. [Conditional fixed point](./theorems#теорема-72-условная-неподвижная-точка-рефлексии)

### F5. Inputs and autonomy {#f5-причинное-замыкание}

[P] Declare which observations and memories control each command. A direct response to the reading can keep a device running whenever the [safe intersection](./introduction#feedback) admits a selection. Autonomy additionally concerns who supplies the next command and resources.

### F6. Predictive state {#f6-временная-связность}

[T] A [Markov state](./non-markovian#два-взгляда-на-время) can retain a record. Its projection may lose predictive information. Check [successor summaries](./sensorimotor#future-record) under each available command.

### F7. Resource balance {#f7-энергетический-баланс}

[T] With nonnegative stock and no other sources, cumulative expenditure cannot exceed initial stock plus cumulative supply. Translating this bound to purity requires a conversion law.

### F8. Information capacity {#f8-информационная-ёмкость}

[T] The [one-register bound](./predictions#предсказание-8) assumes one quantum preparation. A classical table of its entries has a separate precision budget.

### F9. Stability {#f9-структурная-стабильность}

[T] A Lipschitz bound $L$ on a common domain gives a finite-time error factor $e^{Lt}$ for two solutions of the same equation there. The bound can grow. Long-term attraction and persistence of the phase portrait under changes of law require separate proofs.

### F10. E-dependent feedback {#f10-e-когерентность}

[D] Let $\kappa=\kappa_b+\kappa_0\mathrm{Coh}_E$ with $\kappa_0>0$. The purity contribution of $\kappa(M-\Gamma)$ is $2\kappa(\operatorname{Tr}(\Gamma M)-P)$. Even if the rate rises, the sign depends on the target. A [positive E-floor](./predictions#предсказание-1) requires independent bounds on support and needed flux. Recovery of an external performance measure remains a hypothesis.


## Open Problems {#открытые-проблемы}


### Mathematical Problems `[Pr]`

:::info Difficulty Level Legend
- ⬜ **Undergraduate** — solvable in a semester with knowledge of linear algebra and quantum mechanics
- 🟦 **Graduate** — requires deep knowledge of functional analysis or category theory
- 🟧 **Dissertation** — a full PhD topic requiring development of new methods
- 🟥 **Open problem** — may require a breakthrough in mathematics
:::

**OP-1. Minimality of the F1–F10 set.** 🟧 Are all ten constraints independent? Or are some derivable from others? For example, under what explicit dissipative and regenerative parameters does F2 + F10 keep trajectories strictly inside $\lambda_{\min}(\Gamma) > 0$ (F3)? Proving or refuting such implications would clarify the structure of the model family.

**OP-2. Estimates of the contraction coefficient $k$.** 🟦 In F4 the contraction coefficient $k < 1$ appears for fixed-weight mirrors (`CC-4` `[T]`). What contraction rates are realizable for specific classes of state-independent mirrors, and what analogous Jacobian spectral bounds control convergence when F4 does not hold (as for state-dependent UHM self-models $\varphi_{\mathrm{coh}}$, $\varphi_J$)?

**OP-3. Bifurcations.** 🟧 Fit a specified dynamical flow and test its proposed normal-form reduction near a measured transition (`T-160` `[✗]` withdrawn for universal bifurcation at $P = 2/7$; a purity cut `T-5` `[D]` is a separate model choice).

**OP-4. Topology of the fixed-point space.** 🟧 *Settled per chosen flow (`T-124c` `[T]` under specified target, rates, and invariant domain).* Attractors are properties of the chosen flow — a universal count does not follow from a purity interval or a stationary equation alone. For instance, an isolated holon with $\varphi_{\mathrm{coh}}$ has no nontrivial fixed point, with $\varphi_s$ admits at least seven locally stable ones near basis states, and with backbone-dominated regeneration has a unique hyperbolic sink (`T-124c` `[T]`). **What remains open (`[Pr]`):** classifying $\mathrm{Fix}(\varphi)$ and attractor bifurcations across wider non-contractive families of self-models.

**OP-5. Learning rate and spectral gap.** 🟦 [Learning bounds](./learning-bounds) connect binary discrimination limits (`T-109` `[T]`) and spectral gaps of dissipative generators to adaptation speed. Are sharper finite-time channel-capacity bounds achievable for specific 7-dimensional architectures, and under what operational premises does $N=7$ minimize learning complexity (`T-113` `[H]`)?

### Computational Problems `[Pr]`

**OP-6. Efficient computation of integration measures and robust uncertainty margins.** ⬜ Notice a crucial distinction: the canonical CC integration ratio $\Phi_{\mathrm{CC}}(\Gamma) = P/d - 1 = \sum_{i \neq j} |\gamma_{ij}|^2 / \sum_i \gamma_{ii}^2$ is computed **directly in $O(N^2)$ time** (49 multiplications for $N = 7$ — it is **not** NP-hard!). By contrast, computing **partition-based integration measures** such as IIT's $\Phi_{\mathrm{IIT}}$ is NP-hard for general $N$, and certifying the CC gate margins $m(\rho) = (P - 2/7,\ R - 1/3,\ \Phi - 1,\ D_{\mathrm{diff}} - 2)$ over an entire **tomographic confidence set $K$** (see [Diagnosis with Uncertainty](./diagnostics)) requires solving non-convex optimization problems over $\mathcal{D}(\mathbb{C}^7) \cap K$. Developing fast, certified outer-approximation solvers for $\min_{\rho \in K} m_j(\rho)$ — and exact comparisons between $\Phi_{\mathrm{CC}}$ and partition-based measures at $N=7$ — is a concrete computational research problem (`[Pr]`).

**OP-7. Numerical methods for the evolution equation.** 🟦 The evolution $\dot\Gamma = -i[H_{\text{eff}}, \Gamma] + \mathcal{D}[\Gamma] + \mathcal{R}[\Gamma, E]$ combines fast unitary oscillations, linear dissipation, and nonlinear regeneration — a stiff positivity-preserving ODE problem (`CC-1`, `CC-2` `[T]`). Designing high-order positivity- and trace-preserving integrators (e.g., split-step + exponential integrators) with certified error bounds is an active numerical problem (`[Pr]`).

**OP-8. Simulation of holon populations.** 🟧 A single holon is described by a $7\times 7$ density matrix (48 real parameters after $\mathrm{Tr}(\Gamma) = 1$). A coupled population of $n$ holons lives in $(\mathbb{C}^7)^{\otimes n}$, or tracks $O(n^2)$ pairwise couplings in mean-field/reduced models (`CC-5`, `CC-7` `[T]` under weak coupling). Scalable tensor-network or mean-field simulation methods with rigorous error bounds are an open computational problem (`[Pr]`).

### Conceptual Problems `[Pr]`

**OP-9. Limits of CC applicability.** 🟥 For what classes of physical and biological systems is a 7-dimensional density-matrix reduction empirically informative, and where does it fail? Formalizing model-selection criteria (comparing 7D CC models against lower- or higher-dimensional baselines) requires both statistical identifiability theory and philosophy of modeling (`[Pr]`).

**OP-10. Operational correlates of recursive self-modeling (SAD / L3).** 🟧 Earlier claims of universal SAD-to-level equivalence (`T-136`) and a universal depth ceiling $\mathrm{SAD}_{\max} = 3$ (`T-217`) have been withdrawn `[✗]`; formal L3 capability in CC instead requires an independent predictive metamodel certificate with calibrated nonconstant probes (`[D]`). Mapping finite human metacognitive depth onto calibrated predictive certificates and cognitive architectures remains an open empirical and theoretical problem (`[Pr]`).

**OP-11. Ethics of coherent systems.** 🟥 Because universal No-Zombie (`T-38a`) is withdrawn `[✗]` and phenomenological attribution of L2 capability remains an explicit interpretive bridge `[I]`, any ethical framework for artificial or biological systems must handle **epistemic uncertainty** about moral status alongside formal capability margins ($P, R, \Phi, D_{\mathrm{diff}}$). Formulating precautionary governance principles under reconstruction uncertainty is an open philosophical problem (`[Pr]`).

---

## Proposed experiments {#экспериментальная-программа}

[Pr] Freeze each observation law and test rule before collecting confirmation data. Retain inconclusive cases. [Diagnosis with uncertainty](./diagnostics)

### Experiment 1: Correlation of E-Coherence and Recovery `[Pr]` {#эксп-1}

[H] A larger baseline estimate of E-coherence predicts faster recovery of task performance after cognitive load. Define recovery by an independently scored task and a fixed time horizon. Match baseline performance, use separate calibration data for the proxy and estimate the slope with participant-level uncertainty. A confidence interval spanning both signs leaves the direction unresolved. The slope does not identify the mechanism in F10.

### Experiment 2: 7-Dimensional Structure of Neural Correlates `[Pr]` {#эксп-2}

**CC Hypothesis `[H]`:** Multivariate neural and autonomic recordings across tasks targeting the seven functional roles exhibit a parsimonious ~7-factor structure alignable with ASDLEOU.

**Protocol:**
1. Collect multimodal data: fMRI (spatial resolution) + EEG (temporal resolution) + autonomic indicators (GSR, HRV — candidate O-sector proxies).
2. Run tasks targeting the seven roles: discrimination ($A$), retention ($S$), adaptive change ($D$), logical consistency ($L$), interoceptive/emotional reflection ($E$), metabolic load ($O$), and cross-modal integration ($U$).
3. Apply cross-validated factor / dimensionality analysis (PCA, ICA, factor model comparison for $k = 3 \dots 12$).
4. Test whether $k \approx 7$ outperforms lower/higher dimensional baselines and aligns interpretably with ASDLEOU.

**Expected result:** Cross-validated optimum near 5–9 factors (ideally 7). Strong preference for a very different dimensionality challenges the empirical adequacy of the 7-axis reduction (`F8`).

**Difficulty:** High. Requires multimodal neuroimaging and large cohorts.

### Experiment 3: Testing Conditional E-Balance on AI Systems `[Pr]` {#эксп-3}

[Pr] Use matched initial conditions and the same admissible resource limits. Compare intact feedback, removal of E-dependence and a fixed rate matched to the calibration mean. Record the purity flux, first boundary crossing and external task success separately. [Theorem 8.1](./theorems#теорема-81-условная-необходимость-интериорности-no-zombie) constrains a stationary balance. Shorter survival in finite trials is an additional hypothesis.

For a SYNARC experiment use the ordinary entry point. Preserve raw observations, commands and replies in order. Keep scoring labels in the harness and trace the scored choice to the shared core. A [numerical integration test](./implementation) alone establishes no agent result.

### Experiment 4: Critical Slowing Down Near a Nondegenerate Fold `[Pr]` {#эксп-4}

**CC Hypothesis `[C]` / `[H]`:** When a coherent system approaches a **nondegenerate saddle-node fold** (with control parameter $\mu \downarrow 0^+$ and positive linear parameter–purity calibration as $P$ approaches the fold boundary **from above**, e.g. $P \downarrow P_{\mathrm{fold}}^+$), relaxation exhibits square-root critical slowing down (`T-53d` `[C]`): $\lambda_{\mathrm{slow}} = -2\sqrt{-ab}\sqrt{\mu} + O(\mu)$, so $\tau_{\mathrm{recover}} \propto 1/\sqrt{\mu}$. *(Note: universal critical freezing at $P_{\mathrm{crit}} = 2/7$ without a supplied fold is withdrawn `[✗]` per `T-53d` and `T-160`.)*

**Protocol:**
1. Use a controlled biological model (neuron culture, brain organoid) or a dynamical CC agent exhibiting a verified saddle-node bifurcation.
2. Gradually worsen control parameters (reduce resources, increase noise), driving the system **downward from the viable branch** toward the fold boundary.
3. Periodically apply small standardized perturbations and measure recovery time $\tau_{\mathrm{recover}}$.
4. Test whether $\tau_{\mathrm{recover}}$ scales as $1/\sqrt{\mu}$ (or $1/\sqrt{P - P_{\mathrm{fold}}}$ under verified linear calibration) against non-bifurcating null models.

**Expected result:** Square-root scaling $\tau_{\mathrm{recover}} \propto 1/\sqrt{\mu}$ near a genuine fold, distinguishing fold bifurcations from smooth linear degradation.

**Difficulty:** High. Requires identifying a genuine fold and calibrating the control parameter.

### Experiment 5: Empirical Depth Limits in Human Recursive Metacognition `[Pr]` {#эксп-5}

**Empirical Hypothesis `[H]`:** Although the earlier claim of a universal formal ceiling $\mathrm{SAD}_{\max} = 3$ is withdrawn (`T-136` `[✗]`, `T-217` `[✗]`), human working memory and metacognitive precision may still exhibit a practical empirical bottleneck around 3 recursive levels ("I know," "I know that I know," "I know that I know that I know").

**Protocol:**
1. Design graded metacognitive tasks of increasing order (1st-order confidence, 2nd-order meta-confidence, 3rd-order stability judgment, 4th-order recursion) with objective ground-truth calibration.
2. Measure calibration accuracy (AUROC / Brier score) and response time at each order.
3. Test whether above-chance calibration collapses by order 4 and compare against predictive L3 certificate metrics (`[D]`).

**Expected result:** Rapid degradation of above-chance metacognitive calibration around order 3–4, providing empirical benchmarks for higher-order capability certificates (`[Pr]`; see [Pred 12](./predictions)).

**Difficulty:** Moderate. Standard psychometric methods.

---

## Interdisciplinary Bridges `[Pr]` {#междисциплинарные-мосты}

CC proposes a shared 7-axis modeling language whose empirical value must be established domain by domain (`[Pr]` / `[I]`). Below are four key interdisciplinary research bridges.

### Neuroscience: From Correlates to Calibrated Reconstruction `[Pr]` {#мост-нейронаука}

Modern consciousness neuroscience is in a state of theoretical pluralism: IIT, GWT, Higher-Order Theories, and Predictive Processing compete to explain neural correlates of consciousness (NCC). CC proposes a comparative 7-axis framework (`[I]`) requiring explicit observation laws (`[Pr]`).

**Candidate bridges (`[I]` / `[H]`):**

| CC construct | Candidate neural correlate `[I]` | Measurement method |
|--------------|----------------------------------|-------------------|
| $P(\Gamma)$ — purity | Reconstruction $\widehat\Gamma$ by $\pi_{\mathrm{bio}}$; Perturbational Complexity Index (PCI) is an independent verdict for concordance testing, not a proxy for $P$ | EEG/HRV; TMS-EEG for PCI |
| $\mathrm{Coh}_E$ — E-coherence | Interoceptive / gamma synchronization markers (30–100 Hz) | EEG/MEG |
| $R$ — reflection measure | Default Mode Network / metacognitive calibration | fMRI / behavioral |
| $\sigma_k$ — diagnostic panel (`T-92` `[D]`) | Autonomic and neural stress markers | HRV, GSR, cortisol |
| L3 / recursive monitoring | Independent predictive metacognitive tests | Behavioral tasks |

The relation between PCI (Casali et al., 2013; Casarotto et al., 2016) and CC is especially instructive. PCI measures the complexity of the brain's response to a magnetic pulse, and on its benchmark the cut-off $\mathrm{PCI}^* = 0.31$ separates reported from unreported states. CC does not predict a numerical relation between PCI and $P$: the two lie on unrelated scales, and the nearness of 0.31 to $2/7 \approx 0.286$ carries no weight. The testable bridge is a **concordance of verdicts** — $\mathrm{Cons}(\widehat\Gamma)$, with $\widehat\Gamma$ reconstructed by $\pi_{\mathrm{bio}}$ frozen on wakefulness, against $\mathrm{PCI}_{\max} > 0.31$ on the same sessions, targeting Cohen's $\kappa \geq 0.8$ ([P8.4](/docs/applied/coherence-cybernetics/measurement-protocol#тестируемые-предсказания-p8) `[Pr]`).

**Key experiment `[Pr]`:** Simultaneous measurement of PCI, gamma synchronization, and DMN activity in patients with disorders of consciousness (vegetative state, minimally conscious state, locked-in) followed by reconstruction of the 7-dimensional $\widehat\Gamma$ with parameters frozen beforehand and a comparison of verdicts (fitting $\Gamma$ to the patients' diagnostic labels would make agreement automatic — [the substitution argument](/docs/applied/coherence-cybernetics/measurement-protocol#substitution-position)).

### Artificial Intelligence: From Loss Function to Coherence `[Pr]` {#мост-ии}

Modern AI optimizes scalar loss functions. CC explores a structured matrix-state alternative: monitoring and regulating a 7-dimensional coherence matrix $\Gamma$ (`[Pr]`).

**Candidate bridges (`[Pr]` / `[H]`):**

- **Alignment framing → F10 `[I]`:** Formulates an exploratory alignment perspective in terms of aligning an agent's self-monitoring and control objectives with human well-being metrics.
- **Robustness → P4 `[Pr]`:** Investigates whether agents with large stability radii $r_{\mathrm{stab}}$ around well-calibrated attractors show improved empirical robustness to bounded input perturbations (not claiming automatic immunity without testing).
- **Interpretability → ASDLEOU `[I]`:** Maps internal agent telemetry onto 7 structured functional sectors (`A, S, D, L, E, O, U`) as a compact diagnostic layer.
- **Representation scaling → F8 `[H]`:** Connects empirical scaling laws (Kaplan et al., 2020; Hoffmann et al., 2022) to the open hypothesis `T-113` `[H]` regarding minimal functional dimensionality for autonomous learning.

**Key project `[Pr]`:** Building a benchmark coherent AI agent on the SYNARC architecture with an explicit 7-dimensional matrix $\Gamma$, certified uncertainty bounds, and controlled ablation experiments. **See:** [Implementation](./implementation).

### Systems Biology: From Networks to Coherence `[Pr]` {#мост-системная-биология}

Systems biology studies living systems as interaction networks — gene regulatory networks, metabolic pathways, and signaling cascades. CC explores whether a 7-axis coarse-grained matrix $\Gamma$ captures useful system-level invariants (`[Pr]` / `[I]`):

- **Homeostasis → $P > 2/7$ `[I]` / `[H]`:** Maps physiological homeostasis onto maintaining $P$ above the structural-majority cut (`T-5` `[D]`, biological correspondence `[H]`).
- **Allostasis → controlled $\Gamma(\tau)$ `[I]`:** Models predictive regulation (Sterling, 2012) as feedforward trajectory control anticipating future dissipative loads.
- **Apoptosis → controlled decay toward $I/7$ `[I]` / `[H]`:** Models programmed cell death as an orderly transition below $P_{\mathrm{crit}}$ with a testable sequence of sector declines.
- **Cancer → loss of homeostatic attractor stability `[I]` / `[H]`:** Models malignant dysregulation as breakdown of the homeostatic attractor and regulatory feedback control *(note: as established under F4 above, stability of the self-model is a property of the full dynamics rather than literal contraction $k < 1$ of $\varphi$)*.

**Key experiment `[Pr]`:** Track coarse-grained coherence proxies (metabolic and transcriptional profiles) in cell cultures under controlled apoptosis vs. dysregulation, testing pre-registered trajectory hypotheses.

### Organizational Theory: From Metaphors to Quantitative Panels `[Pr]` {#мост-организации}

Organizational theory frequently uses cybernetic metaphors ("feedback," "learning organization," Senge). CC proposes testing whether structured 7-sector measurement panels add predictive power (`[Pr]` / `[I]`):

- **Organizational profile → $\Gamma$ `[I]`:** Maps resource allocation and cross-team coordination onto the 7 dimensions (`A, S, D, L, E, O, U`).
- **Organizational resilience → $r_{\text{stab}}$ `[I]` / `[H]`:** Tests whether estimated stability margins predict survival under market shocks.
- **Feedback culture → $\mathrm{Coh}_E$ `[I]` / `[H]`:** Tests whether reflective practices (retrospectives, transparent feedback loops) correlate with faster organizational recovery (F10 hypothesis).
- **Mergers & Acquisitions → holon composition `[I]` / `[H]`:** Uses weak- vs. strong-coupling composition results (`CC-5`, `CC-7` `[T]` for the mathematical model) as a conceptual lens on post-merger integration failures.

**Key project `[Pr]`:** Developing and validating a calibrated 7-axis organizational diagnostic instrument with explicit uncertainty intervals and longitudinal outcome tracking.

---

## Connection to Other Research Programs `[Pr]`

| Program | Intersection with CC | Potential contribution |
|---------|---------------------|----------------------|
| IIT 4.0 | Integration measure $\Phi$ | Continuous open-system dynamics, gate margins |
| Active Inference | $\mathcal{R}[\Gamma, E]$, sensorimotor loop | Explicit E-sector metrics, capability gates |
| Global Workspace | Global integration ($\Phi \ge 1$) | 7-axis diagnostic decomposition |
| Predictive Processing | Self-model $\varphi$ | Matrix-valued state-space formalism |

### IIT 4.0 and CC: Mutual Enrichment `[Pr]`

Integrated Information Theory (IIT, Tononi et al.) and CC both formalize integration quantitatively, while differing sharply in structure:

- IIT computes $\Phi_{\mathrm{IIT}}$ statically on discrete causal mechanisms (NP-hard in general $N$). CC models continuous open-system dynamics on $\mathcal{D}(\mathbb{C}^7)$ with an $O(N^2)$ spectral integration ratio $\Phi_{\mathrm{CC}} = P/d - 1$ (`[D]`).
- IIT postulates 5 phenomenological axioms. CC separates formal definitions `[D]`, dynamical theorems (`CC-1`, `CC-2` `[T]`), and interpretive bridges `[I]`.
- IIT treats $\Phi > 0$ as sufficient for consciousness. CC requires four simultaneous capability gates ($P > 2/7$, $R \ge 1/3$, $\Phi \ge 1$, $D_{\mathrm{diff}} \ge 2$ `[D]`).

**Open comparative question (`[Pr]` / `[H]`):** Characterizing exact functors or correspondences between restricted subcategories of $\mathbf{Hol}_{\text{L2}}$ and IIT agent models (keeping in mind that partial lifts/readouts do not automatically imply full category equivalence; cf. `T-58` `[✗]`).

### Active Inference and CC: Two Views of Self-Maintenance `[Pr]`

The free energy principle (FEP, Friston) describes adaptive systems as minimizing variational free energy $F$. CC models self-maintenance through the balance of unitary, dissipative, and regenerative dynamics. Comparing the two requires specifying an explicit generative model, recognition family, and objective (`[I]` / `[Pr]`; note that the earlier free-energy weight-selection claim `T-39e` is withdrawn `[✗]`):

$$
\Delta F = \underbrace{\mathrm{KL}[\Gamma \| \rho_*]}_{\text{divergence from target}} - \underbrace{\mathrm{KL}[\Gamma \| \Gamma_{\text{prior}}]}_{\text{model update}} \qquad [\text{D}]
$$

Testing when variational free-energy minimization aligns with purity-margin maintenance — and when the two diverge — is an active theoretical research question (`[Pr]`).

---

## What to publish {#заключение}

Publish the admissible inputs, calibration split, actual observations and replies, costs, accepted decisions, refusals and counterexamples. A failed gate and failure on a task are separate events.

### What transfers to another device? {#что-мы-узнали}

A proved bound transfers when its premises hold. For a device with different readings, resources or interventions, repeat the compatibility test before applying the bound. [Applications](./applications)

---

**Related documents:**
- [Axiomatics](./axiomatics) — formal foundations of CC
- [Theorems](./theorems) — proven results
- [Cognitive hierarchy](/docs/consciousness/comparative/cognitive-hierarchy) — K1–K5 levels
- [Predictions](./predictions) — verifiable consequences
- [Implementation](./implementation) — computational methods
- [Applications](./applications) — practical domains
- [Falsifiability](/docs/reference/falsifiability) — refutation criteria
- [Axiom Ω⁷](/docs/core/foundations/axiom-omega) — ∞-topos as primitive
- [Comparison with alternatives](./comparison) — CC vs. IIT, FEP, GWT
- [Measurement methodology](./measurement) — experimental protocols
- [Philosophical foundations](./philosophy) — metaphysical status of open questions
- [Interdisciplinary bridge](./interdisciplinary) — how different disciplines can contribute
