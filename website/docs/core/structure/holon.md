---
sidebar_position: 1
title: Holon
description: Self-sustaining configuration Γ
---

# Holon ($\mathbb{H}$)

A **holon** is a system that maintains a specified organization under declared conditions and can itself form part of a larger system [D]. The boundary matters. A stopped pair and an active receiver together can retain the ability to give a new answer even though the original pair has lost it.

## Choosing a boundary

In the [handoff experiment](../foundations/continuation-goal#conflict), name the required carrier before the trial. Record both outputs immediately and after recovery. Observing only the ready device and discarding its identity removes the distinction between preservation and transfer from the data.

More generally, specify replaceable parts, admissible resource flows and the recovery test. Returning to a prescribed state under an external command leaves open whether the system reproduces its own repair apparatus. This calls for a [separate test](../foundations/origin-of-the-copier).

## Connection to the numerical model

The [model conditions](../foundations/axiom-septicity) distinguish maintenance of organization (AP), interpretation of experience (PH), quantum descriptions of states and processes (QG) and a selected viability domain (V). Self-repair requires a maintenance mechanism and evidence of its operation. QG permits a completely passive channel as well. The sheaf model specifies compatibility of local descriptions and does not select the mechanism.

## Hierarchical definition

The following levels organise a model specification [D]. Their numbering does not assert a universal self-reference depth or an empirically established L-level.

### Level 0: Global Γ

Choose a Hilbert space $\mathcal H_{\mathrm{global}}$ and, when appropriate, a trace-class state

$$
\Gamma_{\mathrm{global}}=\Gamma_{\mathrm{global}}^\dagger\succeq0,\qquad
\operatorname{Tr}\Gamma_{\mathrm{global}}=1.
$$

These conditions define valid density matrices; they do not select a unique state. A topos has a terminal object, but it is not $I_7/7$ or a cosmological attractor. In the channel category the tensor unit is the one-dimensional system with its discarding map. A global physical state and its relation to the categorical layer are additional model inputs **[P/H]**.

### Level 1: Subsystem

Given an actual factorization $\mathcal H_{\mathrm{global}}=\mathcal H_S\otimes\mathcal H_{\mathrm{env}}$, define

$$
\Gamma_S=\operatorname{Tr}_{\mathrm{env}}\Gamma_{\mathrm{global}}.
$$

The partial trace preserves positivity and trace **[T]**. Its existence uses the supplied tensor factorization; a semantic axis or arbitrary vector-space summand does not supply that factor. Purity may increase or decrease: $|u\rangle\langle u|\otimes I_7/7$ has joint purity $1/7$ and a pure system marginal. A marginal alone does not reconstruct its correlations with the environment.

### Level 2: Autonomy

Autonomy is a declared criterion involving the subsystem, environment, allowed perturbations and dynamics **[D/H]**. The linked conditions [A1–A3](../foundations/axiom-septicity#предварительное-условие-автономность) must be operationalised. A physical boundary is not the quantum separability condition: separable mixed states can have classical correlations, and a chosen tensor factor need not be dynamically autonomous. Stability requires an actual stability or recovery estimate; it is not implied by naming a boundary.

### Level 3: 7D structure

A seven-dimensional effective state is a selected representation **[P]**, conditional on a readout. If an actual factorization $\mathcal H_S\cong\mathbb C^7\otimes\mathcal H_{\mathrm{internal}}$ is supplied, then $\Gamma_S^{(7)}=\operatorname{Tr}_{\mathrm{internal}}\Gamma_S\in D_7$. More generally one can declare a CPTP readout $\Lambda$ into $D_7$ and test its sufficiency for a specified family of tasks.

The names $A,S,D,L,E,O,U$ are semantic assignments, not a proof that every autonomous system has seven independent physical degrees of freedom. The [minimality result](../../proofs/minimality/theorem-minimality-7) retains its distinguishability premises. In particular the basis axis $O$ is not a nontrivial tensor-factor clock.

### Relation to quantum mechanics

A chosen contraction/compression $\Pi_7:\mathcal H_{\mathrm{full}}\to\mathbb C^7$ with $\Pi_7^\dagger\Pi_7\le I$ gives a subnormalised state $\widetilde\Gamma=\Pi_7\rho\Pi_7^\dagger$. For $p=\operatorname{Tr}\widetilde\Gamma>0$, the conditional state is $\Gamma_{\mathrm{eff}}=\widetilde\Gamma/p$. Report $p$: this conditioning is not a deterministic linear CPTP readout. Alternatively specify a genuine CPTP reduction including the excluded outcomes.

Mapping operators, populations or a spin marginal to semantic roles requires a representation bridge **[H/I]**. It is not a consequence of standard quantum mechanics and does not claim that $D_7$ suffices for every spectrum, physical system or conscious phenomenon.

### Level 4: Holon (definition)

**Definition [D].** A Holon model is an augmented record

$$
\mathbb H=(\Gamma,\mathsf{Readout},\mathsf{Dynamics},\mathsf{Environment},M,\mathsf{Tests}),\qquad\Gamma\in D_7,
$$

with the declared autonomy and maintenance predicates (AP)+(PH)+(QG)+(V). The readout specifies the physical-to-state map and uncertainty; the dynamics specifies $H$, dissipative channels and any feedback; tests specify operational targets. PH as an experiential interpretation retains **[I/H]**. The numerical cut V is a definition, not a theorem about biological survival.

A numerical self-model $M:D_7\to D_7$ is distinct from the logical support reflector $\varphi$. A state-preserving $M$ need not be affine or CPTP. Frozen channel parameters may define CPTP maps; state-dependent selection generally gives a nonlinear map. Neither $H$, $M$, environmental coupling nor observation law can be reconstructed uniquely from a single $\Gamma$.

## Fundamental properties

### 1. Structural self-similarity

Within the selected effective model, different systems have states in the same type of space $D_7$ **[D]**. This is a common representation, not an isomorphism of all physical Hilbert spaces or a lossless description of every system. Readout, dynamics, stored records and task capabilities can differ even when $\Gamma$ is identical.

### 2. Partiality (boundary)

A supplied tensor factorization permits $\Gamma_{\mathbb H}=\operatorname{Tr}_{\mathrm{env}}\Gamma_{\mathrm{total}}$ **[T]**. The physical boundary and its relation to that factorization are separate modeling inputs. A basis partition or compressed block is not automatically a partial trace or a subsystem with independent dynamics.

### 3. Dynamicity

The canonical candidate flow is

$$
\dot\Gamma=-i[H,\Gamma]+\mathcal D(\Gamma)+a(\Gamma)(M(\Gamma)-\Gamma),\qquad a\ge0.
$$

For locally Lipschitz $a,M$, $M(D_7)\subseteq D_7$, and a fixed GKSL linear part, the density-state domain is forward invariant and solutions continue globally **[T]**; see the [kernel](../../reference/mathematical-kernel#dynamics). This nonlinear flow is not automatically a linear CPTP semigroup.

A stationary solution is compatible with maintenance; $\dot\Gamma=0$ does not mean the system ceases to exist. Unitary motion preserves spectrum. General dissipation can purify as well as mix; convergence to $I_7/7$ requires the relevant unital mixing assumptions. The feedback term need not raise purity in every state. A physical energy/resource balance requires specified Hamiltonians, reservoirs and currents; the scalar feedback rate and semantic O-axis do not supply it. Internal time needs a separately supplied clock and constraint, not the basis axis alone.

### 4. Interiority

Interiority is the ontological interpretation **[I]** of the model. Formal capabilities use an augmented record and the [canonical hierarchy](/docs/consciousness/hierarchy/interiority-hierarchy).

$$
\mathrm{Cap}_2=(P>2/7)\land(R\ge1/3)\land(\Phi\ge1)\land(D_{\mathrm{diff}}\ge2),
\quad R=1/(7P),\quad\Phi=P/\sum_i\gamma_{ii}^2-1.
$$

L1 requires the declared experiential realization or proxy; a 7D basis axis is not a multidimensional $\rho_E$. L3 adds nontrivial held-out metamodel prediction tests; L4 is an ideal compatible tower. The former $P>6/7$ clause contradicts inherited $P\le3/7$ and is withdrawn. A fixed point or successive fidelity equal to one does not certify these tests. Neither Gap nor a chosen SAD score fixes the physical level, and no universal depth ceiling of three follows.

## Examples of Holons

The examples are motivating interpretations [I/H], not reconstructed state certificates or proofs of physical L-levels.

### Cell

A cell motivates the autonomy and self-maintenance vocabulary [I]. Assigning receptors, structure, metabolism, regulation, internal records, resources and integration to the seven roles is a candidate encoding [H]. It does not measure purity or establish a phenomenal state. The readout and closure tests must be supplied independently.

### Brain

A brain motivates tests of self-model predictions and task-dependent access [H]. Its physical L-label cannot be inferred from the word “brain”, an unmeasured R, or an assumed cell-to-brain distinction. The canonical gate and higher-order certificates require a validated observation model and actual task data.

### Ecosystem

An ecosystem can motivate a composite model [H]. Whether it has autonomous maintenance or a collective capability is an open empirical question requiring joint dynamics and a declared collective readout; mutual information alone does not decide it.

### What is NOT a Holon

A feedback device, passive material structure or software description is not automatically a Holon. Evaluate the stipulated autonomy and closure predicates rather than inferring their failure from a name or setting R=0. Dependence on environmental resources alone does not exclude self-maintenance: the allowed environment is part of the criterion.

## Nesting hierarchy

A declared subsystem can be contained in a composite system. Nesting of physical boundaries, tensor factors and effective models must be specified separately. Neither a partial trace nor a hierarchy of organisational names guarantees that every part or aggregate satisfies the Holon predicates.

### Taxonomy by levels of organisation {#таксономия-по-уровням-организации}

| Model class [D/H] | Required evidence |
|---|---|
| State configuration | Valid state and readout |
| Holon | Declared autonomy and (AP)+(PH)+(QG)+(V) tests |
| L2-capable Holon | Full $\mathrm{Cap}_2$ and experiential test |
| L3-capable Holon | L2 plus nontrivial metamodel prediction certificate |
| Ideal L4 model | Compatible certificates at every order |

These are model predicates, not universal labels for particles, cells, meditators or societies. The numerical cuts are chosen operational criteria; their algebraic consequences are theorems, and their physical interpretation retains its bridge hypotheses.

## Life cycle of a Holon

Emergence, persistence and loss of an organisation require a model of the relevant processes and an independent identification criterion [H]. They are not determined by a single purity trajectory. A new attractor or bifurcation requires a parameterized flow and its stability conditions; loss of a certificate does not by itself establish biological death or irreversible loss of personal records.

## Composition of Holons

### Tensor product

For two supplied seven-dimensional factors,

$$
\mathcal H_{12}=\mathbb C^7\otimes\mathbb C^7\cong\mathbb C^{49},\qquad
\Gamma_{12}\in D_{49},\qquad\Gamma_i=\operatorname{Tr}_{\bar i}\Gamma_{12}.
$$

A declared interaction Hamiltonian may be $H_{12}=H_1\otimes I+I\otimes H_2+V_{12}$. Its channels, feedback and environment must also be specified. The joint density-state affine space has dimension $49^2-1=2400$; at fixed marginals, its correlation degrees have dimension $2400-2(7^2-1)=2304$. The difference $49-14$ is not a correlation count.

Total mutual information is

$$
I(1:2)=S(\Gamma_1)+S(\Gamma_2)-S(\Gamma_{12})
=D(\Gamma_{12}\|\Gamma_1\otimes\Gamma_2)\ge0.
$$

It vanishes exactly for a product state **[T]**. Separable mixtures can have positive classical correlations: $\sum_i p_i|ii\rangle\langle ii|$ has $I=H(p)$ without entanglement. Thus mutual information is not an entanglement criterion or a numerical proof of collective agency.

An effective joint state in $D_7$ needs a declared readout $\Lambda_{12}:D_{49}\to D_7$ and task-sufficiency tests. No generic projection preserves all marginals or proves one collective subject. See [Composite systems](../dynamics/composite-systems).

### Closure of composition

Tensor composition preserves the density-state types, but does not automatically preserve autopoiesis, viability or capability. These predicates must be tested on the joint model with its environment and readout [D/H]. An interaction can disrupt the maintenance of either component; no universal mutual-information threshold proves closure.

## Viability condition

The chosen structural-majority criterion V is $P>2/7$ **[D/I]**. The exact identity

$$
P=1/7+\|\Gamma-I_7/7\|_F^2
$$

implies that $I_7/7$ is the only state at $P=1/7$ **[T]**. Every different state is mathematically distinguishable from it by some measurement; no universal $2/7$ detection threshold follows without a sample/noise model.

**Counterexample to irreversible dissolution at the cut.** The valid driven flow $\dot\Gamma=\lambda(\rho_a-\Gamma)$, $\lambda>0$, with pure $\rho_a$ and initial $I_7/7$ has

$$
\Gamma(\tau)=e^{-\lambda\tau}I_7/7+(1-e^{-\lambda\tau})\rho_a,
\qquad P(\tau)=\frac{1+6(1-e^{-\lambda\tau})^2}{7}.
$$

It crosses $2/7$ from below. Consequently neither positivity nor a GKSL realization forbids recovery of the chosen numerical score below that cut. Imposing a vanishing input/feedback rate there would be an extra dynamical assumption. Conversely a replacement channel preserves trace one while erasing every input record, so normalization is not conservation of identity. Physical survival and record continuity require independent criteria.

## Open questions

Open questions concern an identifiable physical-to-state readout, independent autonomy/maintenance tests, task sufficiency of D7, collective readouts from D49, operational higher-order certificates and record continuity. The scalar window (2/7,3/7] is an algebraic consequence of the chosen gate; its phenomenal or biological interpretation needs evidence. The [declared premises and bridge hypotheses](/docs/reference/premises) must retain those bridges explicitly.
