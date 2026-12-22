---
sidebar_position: 6
title: Logic (L)
description: Dimension IV — the capacity to connect and coordinate
---

# Dimension IV: Logic (L)

Two decisions work in isolation. Can one replace the other inside a longer action? L denotes the role of checking compatibility.

## How a substitution fails {#развёрнутые-примеры}

One unit of resource is available. Operation $v$ costs nothing and $u$ costs one unit. Both are feasible. Append another operation costing one unit. Only the plan starting with $v$ can now continue.

The [substitution rule](../foundations/principle-revision#promise) compares actions under the same added demands. Extending the tests can revoke an approval. [Reversing the sole authorized choice](../foundations/continuation-goal#scope) requires a further change.

<a id="конвенции-l"></a>

The role $L$, operators $L_j$ in the generator and capability levels $L_k$ denote different objects.

## Logical and numerical structures {#категориальное-определение}

In the canonical sheaf topos on state-space opens, $\Omega(U)=\operatorname{Open}(U)$, with restriction by intersection. A logical predicate is a characteristic morphism of a subobject; its truth value is not a matrix or a probability. $\Omega$ is already $0$-truncated in the $\infty$-topos. Internal homotopy type theory encompasses other higher types; it is not obtained by equating higher cognitive levels with $\Omega$ truncations.

### Logic and a chosen finite context {#три-уровня-логики}

The topology's open-set logic is Heyting logic. A chosen orthonormal seven-axis frame gives the different Boolean context of diagonal projections $P_S=\sum_{i\in S}|i\rangle\langle i|$. This context is isomorphic to $2^7$ [T at the chosen frame]. It is not $\operatorname{Dec}(\Omega)$: global decidable opens of the connected density-matrix space are only empty and full.

### Numerical filters and dynamical roles {#иерархия-lk}

For **chosen** effects $E_a\ge0$, $\sum_a E_a=I$, the Kraus operators $K_a=\sqrt{E_a}$ define a CPTP nonselective channel. For chosen Fano coordinate line projectors, $K_p=\Pi_p/\sqrt3$ satisfy $\sum_pK_p^\dagger K_p=I$, since each point lies on three lines. All these projectors commute; products are intersections, with at most fifteen nonempty-word maps and the identity for the empty word.

Physical dissipators, rates, clock constraints and the interpretation of an L-role require additional data. An internal temporal modality must be supplied and verified separately; the existence of $\Omega$ does not derive a clock shift or a state-dependent regenerative rate. Cognitive metaphors for Boolean/Heyting/homotopy structures are [I], not levels derived from a mathematical truncation.

<a id="примеры-уровней-логики"></a>

## Joint measurement

For orthogonal projections $P,Q$, the condition $PQ=0$ gives mutual exclusion. Then $QP=0$ as well. These events can be measured jointly. Excluding joint occurrence and excluding a joint measurement are different claims.

Take $P$ onto $|A\rangle$ and $Q$ onto $(|A\rangle+|S\rangle)/\sqrt2$. Prepare $|A\rangle$. Under projective updating the probability of two positive outcomes in order $P,Q$ is $1/2$. The order $Q,P$ gives $1/4$. For projections the order $P\le Q$ is equivalent to inclusion of ranges and implies $\operatorname{Tr}(\Gamma P)\le\operatorname{Tr}(\Gamma Q)$ for every state.

## Consistency of a matrix

A state requires Hermiticity, positive semidefiniteness and unit trace. Pairwise inequalities $|\gamma_{ij}|^2\le\gamma_{ii}\gamma_{jj}$ are necessary but can miss a conflict. Take a block of size three with diagonal $1/3$ and every off-diagonal entry $-1/4$. Set all remaining rows and columns to zero. Every principal block of size two is positive semidefinite, yet the vector $(1,1,1)$ has eigenvalue $-1/6$ on the triple. The full test rejects this matrix.

### Logical load and the population diagnostic {#логическая-согласованность}

The canonical stress is the chosen population diagnostic

$$
\sigma_L=\max(0,1-7\gamma_{LL})\in[0,1].
$$

It is not a quantum mutual information or a consequence of $\Omega$. A state with $\gamma_{LL}=0$ can be a stationary density matrix (for example under zero dynamics); its stability must be checked for the supplied vector field.

#### Verification information requires a measurement {#определение-i-verify}

Choose an ensemble label $X$ and an implemented verification instrument with classical outcome $Y$. The operational information is $I_{\mathrm{verify}}:=I(X:Y)$ [D], computed from their joint distribution. If a bipartite quantum realization is declared instead, its mutual information is $I(A:B)=S(\rho_A)+S(\rho_B)-S(\rho_{AB})$. The native L-axis is a one-dimensional summand, not a tensor subsystem.

#### Capacity requires a timescale {#определение-theta-l}

An entropy budget $b_L:=\gamma_{LL}\log7$ can be stipulated [D]. A throughput additionally needs a time unit: for example $\theta_L=b_L/t_L$ with calibrated $t_L>0$. Neither the timescale nor this capacity model follows from the classifier. A verification information *rate* $\dot I_{\mathrm{verify}}$ may then be compared to $\theta_L$.

#### Distinct load and stress {#строгое-определение-sigma-l}

[D] For $\theta_L>0$ the load $\ell_L:=\dot I_{\mathrm{verify}}/\theta_L$ is a ratio of rates. The deficit $\sigma_L$ uses only the axis weight. Keep the weight fixed and halve the time per test with the same information per test and fixed capacity. Load doubles while the deficit stays constant.

## Causality requires a directed process model {#связь-с-каузальностью}

Closure of CPTP maps under composition proves closure of allowed quantum operations. It does not define a causal partial order. With all CPTP maps allowed, every state reaches every other state by the reset $X\mapsto\operatorname{Tr}(X)\rho$, so reachability is not antisymmetric.

### Causality in detail {#каузальность-подробнее}

Unitary channels have CPTP inverses; reset channels can reduce von Neumann entropy. Thus CPTP alone neither forbids loops nor proves an entropy arrow. A causal model must additionally specify events, their time ordering, admissible operations/interventions and any spacetime or no-signalling constraints. A selected semigroup has its own irreversible behavior; contraction of relative entropy to a common stationary state is a theorem only under its stated hypotheses.

### Causality and agency {#каузальность-и-свобода}

Attributing intentions or agency to the L-role is an interpretation [I/H]. The classifier and positivity constraints do not prove either determinism or free will. They delimit well-typed logical predicates and valid quantum states; a causal/behavioral bridge remains separate.

## Limits of self-checking {#теоремы-гёделя}

A completeness claim needs a formal language, axioms and a derivability relation. The condition $\gamma_{LL}>0$ assigns weight to one coordinate. It supplies none of these structures.

### What the source can verify {#неполнота-повседневность}

A finite machine can exhaust a list of authorized tests. Completeness under extensions is a further question. In the [reuse problem](../foundations/principle-revision#closure), proven stability under two operations is what extends local checks to all finite continuations. [Arithmetic self-verification](../foundations/consequences#10-теоремы-гёделя-и-полнота-угм) has its own hypotheses.

## Logic and the Fano plane {#логика-и-фано}

In the canonical Singer-cyclic Fano table (`{A,S,L}, {S,D,E}, {D,L,U}, {L,E,O}, {E,U,A}, {U,O,S}, {O,A,D}`), dimension $L$ ($e_4$ in the octonionic correspondence) lies on three [Fano lines](/docs/core/structure/dimensions#октонионная-интерпретация):

| Fano line | Axes | Model reading [I] |
|-----------|-------------|-----------------|
| $\{A, S, L\}$ | Articulation–Structure–Logic | Structural articulation coupled with logic |
| $\{D, L, U\}$ | Dynamics–Logic–Unity | Dynamic coupling of logic and unity |
| $\{L, E, O\}$ | Logic–Interiority–Ground | Coupling of logic with interiority and ground |

### What incidence determines {#фано-линии-логика}

Each of the six other points shares one line with L. A causal order or a particular checking rule still needs specified actions.

### Checking a conclusion {#ключевые-выводы}

Check all data jointly, then name the available instrument and the order of operations. Pairwise checks may miss a global inconsistency. Swapping two measurements can change the experiment itself.

### Octonionic context {#октонионный-контекст}

:::note Chosen octonionic correspondence [D/I]
The assignment $L=e_4\in\operatorname{Im}\mathbb O$ belongs to the declared oriented orthonormal frame. For a specified positive octonionic three-form, its stabilizer is $G_2$ [T]. This group identity does not uniquely assign functional names to axes or determine a physical encoder. [Reversible-identification assumptions](/docs/proofs/categorical/uniqueness-theorem#теорема-единственности) give a conditional comparison theorem. Incidence can constrain labels **after** the required marks are supplied; those marks and the remaining label convention are model data. The [structural derivation](/docs/proofs/minimality/theorem-octonionic-derivation) states the additional algebraic inputs, and [the frame discussion](./dimensions#октонионная-интерпретация) distinguishes its symmetries from physical gauge equivalence.
:::
