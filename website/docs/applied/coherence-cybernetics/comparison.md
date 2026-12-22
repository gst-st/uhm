---
sidebar_position: 27
title: "Comparison with Alternative Theories"
description: "Systematic comparison of CC with IIT, FEP, GWT, autopoiesis, and other theories of consciousness and self-organization"
---

# Comparison with Alternative Theories

> *"The real test of a theory is not whether it can explain known facts, but whether it predicts new ones."*
> — Imre Lakatos


:::info Who This Chapter Is For
A systematic comparison of CC with eight competing theories of consciousness: IIT, FEP, GWT, autopoiesis, Orch-OR, HOT, RPT, and AST.
:::

In the previous chapter we explored the philosophical foundation of CC — two-aspect monism, formal capability conditions, and the ethics of thresholds. All of this sounds ambitious, but a scientific framework does not live in a vacuum. Its value is determined not only by internal coherence, but by *what it can formalize and test that alternatives cannot*. It is time to place CC alongside its competitors — honestly, noting both the advantages and the limitations of each.

If you are a scientist working in one of these traditions, this section will show how to translate your ideas into the language of CC — and vice versa. If you are a newcomer, it will help you understand the intellectual landscape in which CC exists.

:::info Chapter Roadmap
In this chapter we:
1. Sketch the **theoretical landscape** — a master table of 9 theories (section 1)
2. Show **CC bridges to each theory** with compact comparisons (section 2). Extended analysis of all 42 theories: [Theories of Consciousness](/docs/consciousness/comparative/consciousness-theories)
3. Consolidate everything into a **predictions table** (section 3) and honestly assess the **limitations of CC** (section 4)
:::

---

## 1. Overview of the Theoretical Landscape {#обзор}

### 1.1 Nine Theories at One Table

Imagine nine theories seated around a round table. Each of them tries to answer the question: "How is a system capable of experience structured?"

```mermaid
graph TD
    Q["How is a system capable of experience structured?"] --> IIT["IIT: Integrated Information"]
    Q --> FEP["FEP: Free Energy"]
    Q --> GWT["GWT: Global Workspace"]
    Q --> AUTO["Autopoiesis: Self-reproduction"]
    Q --> ORCH["Orch-OR: Quantum Consciousness"]
    Q --> HOT["HOT: Higher-Order Thoughts"]
    Q --> RPT["RPT: Recurrent Processing"]
    Q --> AST["AST: Attention Schema"]
    Q --> CC["CC: Coherence Cybernetics"]

    style CC fill:#d4edda,stroke:#28a745,stroke-width:3px
```

These theories can be divided into four families:

- **Informational:** IIT, GWT, RPT — focus on information processing and integration
- **Biological:** FEP, autopoiesis — focus on survival and self-organization
- **Cognitive:** HOT, AST — focus on representations and attention
- **Physical:** Orch-OR — ties consciousness to quantum gravity
- **CC** — aims to connect all four perspectives within one 7-dimensional model

### 1.2 What would a comparison require?

Specify a common preparation, intervention and readout. Include the cost of reconstructing the state. The arithmetic of $P=\sum_{ij}|\Gamma_{ij}|^2$ takes $O(N^2)$ operations once the entries are known. This says nothing about the number of observations required to estimate them. It also gives no complexity ordering of theories answering different questions.

---

## 2. Detailed Comparison with Each Theory {#детальное-сравнение}

:::info Detailed Analysis
Full analysis of 42 theories of consciousness (including the 8 below) with history, formalism, and critique: [Theories of Consciousness → 42 theories](/docs/consciousness/comparative/consciousness-theories). Here — **only the bridges** between each theory and CC.
:::

### 2.1 IIT (Tononi) {#iit}

In the CC frame $d=\sum_i\Gamma_{ii}^2$ and $\Phi_{\rm CC}=P/d-1$ [D]. A pure basis state has $P=d=1$ and $\Phi_{\rm CC}=0$. Conjugating it by a discrete Fourier matrix gives the same spectrum and $d=1/7$, hence $\Phi_{\rm CC}=6$. Both fail $R\ge1/3$. A comparison with $\Phi_{\rm IIT}$ therefore needs an explicit bridge from the causal model to a specified frame. A spectral match cannot supply one.

Estimate $P$ from [reconstructed data](./measurement#измерение-чистоты) and compute PCI separately. [P8.4](/docs/applied/coherence-cybernetics/measurement-protocol#substitution-position) compares binary verdicts by Cohen's $\kappa$. A monotone transformation of either score together with its decision threshold leaves that table unchanged. Even perfect concordance would leave the numerical conversion between scores undetermined.

---

### 2.2 FEP (Friston) {#fep}

FEP (Friston, 2010) models adaptive systems as minimizing variational free energy $F$. CC shares the idea of active self-maintenance and uses an explicit observation interface (`Enc`-estimator, `T-100` `[D]`). The canonical $\Delta F$ of the holon ([definition](/docs/core/dynamics/evolution#каноническое-delta-f) `[D]`) is formally analogous to a free-energy difference (note that the earlier free-energy weight-selection claim `T-39e` is withdrawn `[✗]`).

**Interpretation `[I]`.** A comparison with the free-energy principle needs a generative model, a variational family and an objective. A formal analogy between objectives does not supply these objects.

| Aspect | FEP | CC |
|---|---|---|
| **Consciousness** | Not explained | Explicit capability gates ($P, R, \Phi, D_{\text{diff}}$) and $\mathrm{Coh}_E$ `[D]` |
| **Scope** | Any stable system with Markov blanket | $\Gamma \in \mathcal{D}(\mathbb{C}^7)$, structural cut $P > 2/7$ `[D]` (`T-5`) |
| **Learning** | No general dimension bounds | `T-109` `[T]` (binary testing bounds); `T-113` `[H]` ($N=7$ optimality hypothesis) |
| **FEP advantage** | Scalability, hundreds of experiments, predictive coding | — |

:::info Detailed Comparison
Extended analysis of FEP (formalism, active inference, Markov blanket): [Theories of Consciousness — FEP](/docs/consciousness/comparative/consciousness-theories#fep).
:::

---

### 2.3 GWT (Baars, Dehaene) {#gwt}

GWT (Baars, 1988; GNWT — Dehaene, Changeux, 2001) ties consciousness to global broadcasting of information ("theatre of consciousness"). In CC this resonates interpretively (`[I]`) with high $\Phi$ (off-diagonal coherences linking all 7 dimensions). CC formalizes the comparison through $\Gamma$, $\mathcal{L}_\Omega$, and continuous metrics instead of binary "on stage / backstage." GWT surpasses CC in neural specificity (GNWT: "ignition," P300) and clinical application.

:::info Detailed Comparison
[Theories of Consciousness — GWT](/docs/consciousness/comparative/consciousness-theories#gwt).
:::

---

### 2.4 Autopoiesis (Maturana, Varela) {#autopoeisis}

In CC, autopoiesis (1972) is modeled via fixed-point self-maintenance $\varphi(\Gamma^*) = \Gamma^*$ of a chosen self-model (`CC-4` `[T]` for a specified mirror family) together with the viability cut $P > 2/7$ (`T-5` `[D]`), whereas L2 capability additionally requires $R \ge 1/3$, $\Phi \ge 1$, and $D_{\mathrm{diff}} \ge 2$ (`[D]`). Note that universal necessity of a self-model (`CC-3`) is withdrawn `[✗]`. CC draws conceptually on operational closure, structural coupling (modeled via a specified observation interface `T-100` `[D]`), and the organization/structure distinction (`[I]`). Autopoiesis surpasses CC in biological concreteness and social theory (Luhmann, Varela's enactivism).

:::info Detailed Comparison
[Theories of Consciousness — Autopoiesis](/docs/consciousness/comparative/consciousness-theories#автопоэзис).
:::

---

### 2.5 Orch-OR (Penrose, Hameroff) {#orch-or}

Orch-OR (1996) ties consciousness to quantum gravity in microtubules. CC uses quantum-like density-matrix formalism ($\Gamma \in \mathcal{D}(\mathbb{C}^7)$) without binding it to microtubules: substrate-neutral modeling, $O(N^3)$ computability, and testing via calibrated macro-observables (`[Pr]`). Orch-OR proposes a concrete biophysical locus (microtubules) and a link to gravitational collapse, whereas CC treats the physical substrate as an empirical calibration layer.

:::info Detailed Comparison
[Theories of Consciousness — Orch-OR](/docs/consciousness/comparative/consciousness-theories#orch-or).
:::

---

### 2.6 HOT (Rosenthal) {#hot}

HOT (1986) is a conceptual precursor to reflection $R$ and recursive self-observation depth (SAD). Orders of thought in HOT correspond interpretively (`[I]`) to recursive self-modeling steps (`T-150` `[D]`). CC defines quantitative reflection $R \in [0,1]$ with the L2 gate $R \geq 1/3$ (`[D]`), while noting that earlier claims of universal SAD-to-level equivalence (`T-136`) and a universal depth ceiling $\mathrm{SAD}_{\max} = 3$ (`T-217`) are withdrawn `[✗]`; higher-order L3 capability instead requires an independent predictive metamodel certificate (`[D]`, see [Pred 12](./predictions#предсказание-12)). HOT surpasses CC in 40 years of philosophical development and connection to metacognition.

:::info Detailed Comparison
[Theories of Consciousness — HOT](/docs/consciousness/comparative/consciousness-theories#hot).
:::

---

### 2.7 RPT (Lamme) {#rpt}

A recurrence hypothesis concerns dependence on prior activity. Consider a balanced binary stream $B_t$. In one model $B_{t+1}=B_t$ and in another each value is drawn independently. Both have the same one-time matrix $\operatorname{diag}(1/2,1/2,0,\ldots,0)$. Yet their probabilities of a repeat are 1 and $1/2$. A lagged statistic separates these models despite identical off-diagonals. Testing a causal feedback loop additionally requires perturbing the proposed return path.

:::info Detailed Comparison
[Theories of Consciousness — RPT](/docs/consciousness/comparative/consciousness-theories#rpt).
:::

---

### 2.8 AST (Graziano) {#ast}

AST (2013) proposes that consciousness is a model of one's own attention. This resonates interpretively (`[I]`) with the self-model $\varphi(\Gamma)$ in CC, where $R$ measures reflection (`[D]`) across all 7 dimensions rather than attention alone. Note that universal self-model necessity (`CC-3`) and universal No-Zombie (`T-38a`) are withdrawn `[✗]`; within CC, E-coherence lower bounds hold conditionally under explicit closed purity-flux balance hypotheses (`[C]`, [Theorems](./theorems#теорема-81-условная-необходимость-интериорности-no-zombie)). AST surpasses CC in explaining consciousness illusions and theory of mind.

:::info Detailed Comparison
[Theories of Consciousness — AST](/docs/consciousness/comparative/consciousness-theories#ast).
:::

---

## 3. Experiments that distinguish claims {#сводная-таблица}

[Pr] Compare concrete models under the same access restrictions. A framework that supplies no prediction for a chosen observation leaves this comparison open.

| Question | Intervention | What would discriminate? |
|---|---|---|
| Does immediate access suffice? | Remove earlier readings from the [clock test](./measurement-protocol#phase-record). | One identical record requiring two commands rules out a guaranteed decision from that record. |
| Is an apparent channel law informative? | [Change a line intensity](./fano-fingerprint#measurement). | Predict the affected pairs before measuring them. Uniform decay alone fits several laws. |
| Can a reduced law be reused? | [Grow the depth](./research-programs#reuse) at fixed resolution. | A separating expression rejects exact agreement despite coincident motion on the diagonal. |

---

## 4. Honest Assessment of CC's Limitations {#ограничения}

1. **Empirical scope.** Each bridge requires measurements on a named population, a comparison protocol and uncertainty bounds. The examples above do not establish a ranking of frameworks.

2. **Calibration and uncertainty remain conditional.** The monitoring bands have a **`[D]`** structure and **`[C]`** calibrated thresholds depending on the declared system ([T-106](./diagnostics#вывод-порогов)). A fixed channel embedding and observation contract admit consistent moment reconstruction; bounded i.i.d. observations admit the explicit finite-sample bounds in [section 6.4](./measurement#оценка-gamma). Same-sample centering changes the target and dependence; energy-based effective sample size does not automatically transfer those bounds. The normalized pair ratio is not generally unbiased. Embedding semantics, temporal dependence, statistical coverage and cross-substrate transfer require separate validation. The [reference module](pathname:///code/gamma_tomography.py) makes these contracts explicit.

3. **Scaling.** The composition of holons is theoretically described, but practical work with large systems (a society of millions of agents) is computationally complex.

4. **Phenomenological adequacy.** Whether 7 dimensions *adequately* describe real subjective experience remains an open empirical and philosophical question `[H]` / `[Pr]`. Real phenomenology may be richer — and 7 dimensions merely a coarse approximation.

5. **Neural substrate.** CC does not propose specific neural mechanisms — this is both a strength (substrate neutrality) and a weakness (requires an explicit observation bridge to test in neuroscience).

6. **Social cognition.** CC is not developed in the direction of social cognition, theory of mind, empathy — domains where AST and FEP have interesting results.

These limitations are not hidden flaws, but **open problems** defining the research program (see [Research Programs](./research-programs)).


---

## 5. Conclusion: CC as a Comparative Framework {#заключение}

Modern science of consciousness and self-organization resembles the Tower of Babel: many languages, little mutual understanding. IIT speaks the language of information, FEP — the language of Bayesian inference, GWT — the language of cognitive architecture, autopoiesis — the language of biological organization, HOT — the language of representations.

CC proposes a **common modeling vocabulary `[I]`** in which ideas from other frameworks can be mapped onto specific components of the 7-axis record:

| Theory | CC Component `[I]` |
|--------|--------------------|
| IIT | $\Phi$-component |
| FEP | $\Delta F$ (variational formulation, requires generative model) |
| GWT | Global integration ($\Phi \geq 1$) |
| Autopoiesis | $\varphi(\Gamma^*) = \Gamma^*$ (fixed-point self-maintenance) |
| HOT | $R$ and higher-order predictive certificates |
| RPT | Lagged dependence under perturbation of a proposed recurrent path |
| AST | $\varphi(\Gamma)$ (self-model) |

Whether CC succeeds as a unifying language depends on constructing explicit formal bridges (such as generative models for FEP and calibrated observation laws for neural data) and subjecting its hypotheses to experimental tests (`[Pr]`).

### What We Have Learned {#итоги}

1. We compared CC with **8 alternative theories** — from IIT to AST.
2. CC **draws conceptually** on key ideas from each: integration (IIT), active self-maintenance (FEP), global accessibility (GWT), self-production (autopoiesis), reflection (HOT), recurrence (RPT), and self-modeling (AST).
3. Computing $\Phi_{\rm CC}$ from an existing matrix costs $O(N^2)$. The cost of inferring that matrix and testing causal hypotheses depends on the experiment.
5. CC can be compared to other descriptions through specified projections `[I]`. A formal reduction of FEP to CC would require an explicit construction of the generative model and its dynamics (§2.2).

---

In the next chapter we move from theory to practice: [Measurement Methodology](./measurement) will show *how* to translate CC formulas into concrete experiments, tests, and audits.

---

**Further Reading:**
- [Predictions and tests](./predictions) — the complete list of falsifiable predictions
- [Philosophical Foundations](./philosophy) — the ontological status of CC
- [Comparison of Theories of Consciousness](/docs/consciousness/comparative/consciousness-theories) — detailed analysis
- [Panpsychism: A Critical Analysis](/docs/consciousness/comparative/panpsychism-analysis) — why CC ≠ panpsychism
- [Variational Formulation](./variational) — the CC — FEP bridge


---

**Related documents:**
- [Philosophical Foundations](/docs/applied/coherence-cybernetics/philosophy)
- [Predictions and tests](/docs/applied/coherence-cybernetics/predictions)
- [Measurement Methodology](/docs/applied/coherence-cybernetics/measurement)
- [Introduction to CC](/docs/applied/coherence-cybernetics/introduction)
