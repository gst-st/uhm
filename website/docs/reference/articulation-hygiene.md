---
title: Articulation Hygiene (operator+fixpoint protocol)
sidebar_label: Articulation Hygiene
sidebar_position: 8
---

# Articulation Hygiene

## Who can change the rule?

When a source revises a goal, identify the record, the operation that reads it, the possible updates and the observation that could refute the proposed mechanism. A fixed external schedule and an internal response to failure may produce the same trace. Repeat the test with the schedule held fixed and the failure record changed. A difference identifies a dependence on that record. Establishing which part of the source can alter the rule requires a further intervention.

This applies the operator-factorization hygiene discipline (historically formulated as `NO-19` in the archived `11-noesis` pipeline; see [Diakrisis: Noesis overview](https://diakrisis.gst.st/docs/applications/noesis)) to [revision of a principle](/docs/core/foundations/principle-revision).

## Principle

Any "self-X" construction in an articulation is **underdetermined** without an explicit operator-factorization. It does not specify:

- *which* operator $\Phi$ performs the recursive/reflexive action,
- *which* trajectory $\Phi^\kappa$ (ordinal $\kappa$) generates the construction,
- *which* terminal/fixed object $t$ closes it.

**Hygiene requirement**: for each surface-level "self-X" in an articulation, an explicit triple $(\Phi, \Phi^\kappa, t)$ must be defined. Without such a triple, the articulation is rejected at the Hygiene stage of the pipeline.

## Philosophical context

The protocol formalises an observation by E. Churilov (anticomplexity.org) within the metastemological programme: "self-"-constructions are syntactically suspicious because they conflate the describing and described positions in a single sign. The resolution is to separate these positions explicitly via operator + trajectory + terminal.

Within the [Diakrisis](https://diakrisis.gst.st) / [Актика](https://diakrisis.gst.st/docs/actic/foundations) framework, this discipline is already built into the canonical primitive (accessible endofunctors $\mathsf{M}$ and $\mathsf{A}$, ordinal $\nu/\varepsilon$-stratification, $\mathrm{Fix}$-sets). Historically, the archived `NO-19` rule elevated it to a prose-hygiene check for the legacy [Noesis](https://diakrisis.gst.st/docs/applications/noesis) pipeline (archived `NO-1..NO-19` rules are no longer claimed as active runtime guarantees of the current Noesis architecture).

## Canonical factorisation table

For each recurring "self-X" construction in UHM:

| Surface form | Operator $\Phi$ | Trajectory $\Phi^\kappa$ | Terminal $t$ | Source theorem |
|---|---|---|---|---|
| self-model / самомодель | $\varphi: \mathrm{D}(\mathbb{C}^7) \to \mathrm{D}(\mathbb{C}^7)$ | $\varphi^\kappa$ on states | image $\varphi(\Gamma)$; on a nontrivial dissipative attractor $\varphi(\rho^*) \neq \rho^*$ while $\mathcal{L}_\Omega[\rho^*]=0$ | T-96 + T-157 |
| self-modelling / самомоделирование | specified state map $\varphi: \mathrm{D}(\mathbb{C}^7) \to \mathrm{D}(\mathbb{C}^7)$ | iteration in specified GKSL + feedback dynamics | dynamical stationary state $\rho^*$ ($\mathcal{L}_\Omega[\rho^*]=0$) under stated contraction hypotheses | T-96 + T-39a + T-157 |
| autopoiesis / автопоэзис | $\mathsf{A}^\mathrm{act}$ (activation) on AC-side | $\mathsf{A}^{\omega^2}$-iteration | $\varepsilon \in \mathrm{Fix}(\mathsf{A}^{\omega^2})$ | 113.T (Diakrisis) |
| self-observation / самонаблюдение | specified state map $\varphi$ + reflection measure $R = 1/(7P)$ | trajectory of $\varphi^\kappa$ on states | stationary balance $\rho^*$; threshold $R \geq 1/3$ | T-126 + T-96 |
| self-reference / самореференция | endomorphism $h:Y\to Y$ without fixed points and weakly point-surjective map $X\to Y^X$ | Lawvere diagonal construction | obstruction via depth stratification on nontrivial truth/comprehension objects | [Diakrisis, 87.T](https://diakrisis.gst.st/06-limits/06-absoluteness), [Diakrisis, 105.T](https://diakrisis.gst.st/06-limits/10-maximality-theorems) |
| self-consistency / самосогласованность | dynamical stationarity $\mathcal{L}_\Omega[\rho^*] = 0$ (distinct from map fixed point $\varphi(\Gamma) = \Gamma$) | — (point-level) | stationary state $\rho^*$ obeying $\kappa g_V(\varphi(\rho^*) - \rho^*) = -\mathcal{L}_0[\rho^*]$ | T-96 + T-157 |
| self-awareness / самосознание | reflexive measure $R = 1/(7P)$ + Φ-integration | (P, R, Φ, D)-threshold | declared gate $P > 2/7 \wedge R \geq 1/3 \wedge \Phi \geq 1 \wedge D \geq 2$ | T-96 + T-126 + T-129 + T-151 |
| self-closure / самозамыкание | $\mathsf{M}^\kappa$-iteration on the articulation side | trajectory $\alpha \mapsto \mathsf{M}(\alpha) \mapsto \mathsf{M}^2(\alpha) \mapsto \ldots$ | $\alpha \in \mathrm{Fix}(\mathsf{M})$ | 04.T1, Axi-7 |
| self-amplification / самоусиление | positive feedback $\Psi$ | $\Psi^k$-iteration | threshold activation value | Diakrisis §kinetic (context) |

### What is **not** subject to replacement (standard technical terms)

- **self-adjoint** — fixed mathematical term denoting a Hermitian operator, not a reflexive turn of phrase.
- **self-attention** (the Transformer mechanism) — an ML term, preserved as is.
- **self-assembly** (in chemistry / nanotechnology) — a physical term, preserved as is.
- **self-similarity** (fractal) — a mathematical term, preserved as is.

Criterion: if "self-" expresses a **property of a map or object** definable independently of the reflexive interpretation, the term is preserved unchanged.

## Application to UHM

### Tier 1: conceptual files (prose rewrite)

Files where "self-X" appears in a descriptive sense are **fully** subject to replacement per the table above. High-priority targets:

- `/consciousness/foundations/self-observation.md` — canonical document, refactored first (see §"Applied factorisation" below).
- `/proofs/categorical/formalization-phi.md` — formalisation of $\varphi$, already operator-oriented, requires only language synchronisation.
- `/core/foundations/consequences.md`, `axiom-septicity.md` — base consequences, surface layer.
- `/consciousness/hierarchy/interiority-hierarchy.md`, `depth-tower.md` — hierarchical structures.
- `/proofs/consciousness/interiority-hierarchy.md`, `conscious-window.md` — proofs.
- `/applied/coherence-cybernetics/theorems.md`, `definitions.md` — applications.

### Tier 2: status registry and summary theorems

`/reference/status-registry.md`, `/reference/specification.md` — theorem descriptions. "Self-" occurrences in theorem titles are rewritten per the protocol; theorem numbers are preserved.

### Tier 3: formal proof files

In proofs (`/proofs/*`) formal definitions are **already** operator-based ($\varphi$, $\mathcal{L}_\Omega$, CPTP, T-96). Replacement is needed only in transitional commentary and motivation paragraphs.

## Applied factorisation: canonical example

Demonstration of the protocol on the key concept.

**Before (rhetorical)**:
> UHM establishes self-modelling through the operator $\varphi$. Self-observation is the system's ability to describe its own state. Autopoiesis is the system's self-reproduction through self-modelling.

**After (operator-based)**:
> UHM specifies a **state map** $\varphi: \mathrm{D}(\mathbb{C}^7) \to \mathrm{D}(\mathbb{C}^7)$ together with the dynamical stationary balance $\mathcal{L}_\Omega[\rho^*] = 0$, i.e. $\kappa g_V(\varphi(\rho^*) - \rho^*) = -\mathcal{L}_0[\rho^*]$ (on a nontrivial dissipative attractor $\varphi(\rho^*) \neq \rho^*$, T-96, T-157). **Reflection** relative to the canonical reference is quantified by the Hilbert–Schmidt projection $R = 1/(7P)$ (T-126). **Closure under the $\varphi$-trajectory** (on the dual AC-side, an $\mathsf{A}$-fixed point at level $\omega^2$ per 113.T Diakrisis) expresses trajectory maintenance relative to the declared process.

The operator-based form makes the mathematical inputs explicit:
1. Every element is explicitly typed ($\varphi$ is a specified map on states, $\rho^*$ a dynamical stationary state, $R$ a scalar measure, iteration a trajectory).
2. The describing and described positions are separated ($\Gamma$ and $\varphi(\Gamma)$ are distinct points in $\mathrm{D}(\mathbb{C}^7)$, related at stationarity by the flux balance $\kappa g_V(\varphi(\rho^*) - \rho^*) = -\mathcal{L}_0[\rho^*]$ under explicit hypotheses).
3. The protocol aligns with explicit operator factorization (the historical `NO-19` hygiene convention).

## Relation to other documents

- [diakrisis.gst.st/docs/applications/noesis](https://diakrisis.gst.st/docs/applications/noesis) — current status of Noesis and archival note on legacy `11-noesis` / `NO-1..NO-19`.
- [diakrisis.gst.st/docs/actic/beyond-metastemology](https://diakrisis.gst.st/docs/actic/beyond-metastemology) — historical context (Churilov's metastemological programme).
- In the external Diakrisis corpus, theorem 105.T uses its depth-stratification axiom `Diakrisis T-2f*` for paradoxes reducible to the Yanofsky diagonal scheme. [Theorem 105.T](https://diakrisis.gst.st/06-limits/10-maximality-theorems)
- UHM [`/proofs/categorical/formalization-phi`](/docs/proofs/categorical/formalization-phi) — source-level formalisation of the $\varphi$-operator.

## Note

The protocol operates strictly at the interface and prose layer and does not override the status registry: authoritative statuses, premises and retractions (`[✗]`) are governed solely by [Status of results](./status-registry). Formal statements in the operational core ($\varphi$, $\mathcal{L}_\Omega$, T-96, T-126) are already typed in operator language; hygiene keeps descriptive prose aligned with the registry.
