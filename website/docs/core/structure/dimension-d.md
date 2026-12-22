---
sidebar_position: 5
title: Dynamics (D)
description: Dimension III — the capacity to change
---

# Dimension III: Dynamics (D)

A snapshot cannot tell which system is moving. One law can keep the initial state fixed while another changes it on the first action. To study D, compare transitions under different admissible interventions.

## One weight, two motions

Start at the projector onto $|A\rangle$. Compare $H=0$ with $H=|A\rangle\langle S|+|S\rangle\langle A|$. The first leaves the projector fixed. The second gives, in units with $\hbar=1$,

$$
e^{-iH\tau}|A\rangle=\cos(\tau)|A\rangle-i\sin(\tau)|S\rangle .
$$

At $\pi/2$ the two states are orthogonal. Both experiments give $\gamma_{DD}=0$ and $P=1$ throughout. Even the distinction between motion and rest escapes these two scores.

## Three contributions to motion {#три-компоненты-параллели}

[P] Choose the [evolution equation](../dynamics/evolution) with constant Hermitian $H$, fixed operators $L_j$, nonnegative rates $c_j$ and feedback $a\ge0$, $M:D_7\to D_7$.

$$
\dot\Gamma=-i[H,\Gamma]+\mathcal D(\Gamma)+a(\Gamma)(M(\Gamma)-\Gamma),
$$

$$
\mathcal D(\Gamma)=\sum_j c_j\left(L_j\Gamma L_j^\dagger-
\tfrac12\{L_j^\dagger L_j,\Gamma\}\right).
$$

The first term preserves the spectrum. The second can raise or lower purity. For any state $B$ and $\lambda>0$, replacement $X\mapsto\operatorname{Tr}(X)B$ gives a generator $\lambda(\operatorname{Tr}(X)B-X)$. For $B=\sum_i b_i|i\rangle\langle i|$ use jumps $\sqrt{\lambda b_i}|i\rangle\langle j|$ for all $i,j$. The solution

$$
\Gamma_\tau=e^{-\lambda\tau}\Gamma_0+(1-e^{-\lambda\tau})B
$$

takes $I/7$ toward pure $B$ with increasing purity. Exchange initial and target states and purity decreases. The third term adds state-dependent feedback. Linear channel properties need separate justification for a nonlinear flow.

### What balance gives {#жизнеспособность-баланс}

Differentiating $P=\operatorname{Tr}\Gamma^2$ gives

$$
\dot P=2\operatorname{Tr}(\Gamma\mathcal D(\Gamma))
+2a(\Gamma)(\operatorname{Tr}(\Gamma M(\Gamma))-P).
$$

Stationarity implies a zero right-hand side. The rotation above disproves the converse. Attraction requires convergence from nearby states. [Viability](../dynamics/viability) asks for a specified admissible region and a test of continued membership.

## Where time enters {#эмерджентность-времени}

Ordered actions give precedence. Duration needs a reading. With a [clock register](./dimension-o#алгебра-часов) one obtains states conditioned on supplied readings. In a contact model one can count individual steps or completed recoveries. These two scales can even [reverse the order of switches](../foundations/continuation-goal#switch).

### What gives a direction

In the replacement example trace distances shrink by $e^{-\lambda\tau}$. At finite time the linear map remains invertible on its image, but the inverse expands distances and cannot be a channel on the full state space. A common arrow in a network requires [compatible local records](../foundations/local-arrows). Entropy accounting also involves [preparing the environment](../foundations/renewal-and-entropy).

## Which transitions to distinguish {#динамика-на-стратах}

### Change and recovery {#страты-i-ii}

First test whether an available action can change the source. Then remove a resource and check how it [replenishes the supply](../foundations/renewed-development). A return to the same readings can be sustained by external input.

### Decisions and revisions {#страты-iii-iv}

[Exchange the memories](../foundations/continuation-goal#experiment) and separately vary the [approval rule](../foundations/principle-revision#experiment). These tests distinguish two routes to a changed decision. Experience of change calls for a separate [study of access and report](../../consciousness/overview).

### Sampling scale {#динамика-масштаб-жизни}

The initial rotation sampled every $\pi$ looks stationary. An extra reading at $\pi/2$ resolves the ambiguity for this pair of laws.

## Dynamics and the Fano plane {#динамика-и-фано}

Dimension D ($e_3$ in the chosen oriented octonionic frame) belongs to three canonical Singer-cyclic [Fano lines](/docs/core/structure/dimensions#октонионная-интерпретация):

| Fano line | Dimensions | Interpretive role |
|-----------|------------|-------------------|
| $\{S, D, E\}$ | Structure + Dynamics + Interiority | Structural dynamics linked with interiority |
| $\{D, L, U\}$ | Dynamics + Logic + Unity | Dynamic logic of unity: causal integration |
| $\{O, A, D\}$ | Ground + Articulation + Dynamics | Observable articulated dynamics: direct $O$-incidence |

:::info Combinatorial incidence of D
By the incidence geometry of $\mathrm{PG}(2,2)$ ([What incidence fixes](/docs/core/structure/dimensions#комбинаторная-единственность)), once the point $O$ and the unordered pair $\{E, U\}$ (non-collinear with $O$) are supplied as model marks, $A = E + U$ is fixed on $\{E, U, A\}$, and $D = O + A$ is then uniquely constrained as the third point on $\{O, A, D\}$. The complex triplet $\mathbf{3}$ of $\mathrm{SU}(3)$ contains no individual real basis axis.
:::

### What the Fano lines say about dynamics {#фано-линии-динамика}

Each of the three Fano lines containing D reveals a separate aspect of dynamics:

**Line $\{S, D, E\}$ — "the body of dynamics".** Structure ($S$) sets the form, dynamics ($D$) creates motion, interiority ($E$) "experiences" this motion from within. This line connects three dimensions that together describe *embodied* dynamics — not abstract change, but concrete, structured, experienced change. Example: heartbeat. The structure of the heart ($S$) determines the rhythm, dynamics ($D$) — the actual muscle contraction, and interiority ($E$) — the sensation of "beating" during introspection.

**Line $\{D, L, U\}$ — "the mind of dynamics".** Dynamics ($D$), logical admissibility ($L$) and integration ($U$) form an **inseparable triad**. Change is possible ($D$) only if it is logically admissible ($L$) and integrated into the whole ($U$). This line is the foundation of causality: from one coherent state to another, while preserving unity. Example: logical reasoning. Each inferential step ($D$) must be correct ($L$) and fit into a coherent picture ($U$).

**Line $\{O, A, D\}$ — "the eye of dynamics".** The ground ($O$) observes dynamics ($D$) through the lens of articulation ($A$). This is precisely the line that makes dynamics *visible*: without the O-connection, changes would occur "in the dark" — without generating emergent time. This is exactly why $\tau$ arises from D↔O correlations: these two dimensions are connected at the level of Fano geometry.

Each Fano line $\ell = \{i,j,k\}$ defines a [Lindblad operator](/docs/core/operators/lindblad-operators) $L_\ell^{\text{Fano}} = \frac{1}{\sqrt{3}}\Pi_\ell$, which describes decoherence in the corresponding associative subalgebra. The three lines containing D define three dissipation channels that directly affect the dynamical dimension.

### Octonionic context {#октонионный-контекст}

:::note Chosen octonionic correspondence [D/I]
The assignment $D=e_3\in\operatorname{Im}\mathbb O$ belongs to the declared oriented orthonormal frame. For a specified positive octonionic three-form, its stabilizer is $G_2$ [T]. This group identity does not uniquely assign functional names to axes or determine a physical encoder. [Reversible-identification assumptions](/docs/proofs/categorical/uniqueness-theorem#теорема-единственности) give a conditional comparison theorem. Incidence can constrain labels **after** the required marks are supplied; those marks and the remaining label convention are model data. The [structural derivation](/docs/proofs/minimality/theorem-octonionic-derivation) states the additional algebraic inputs, and [the frame discussion](./dimensions#октонионная-интерпретация) distinguishes its symmetries from physical gauge equivalence.
:::

## Choosing a test {#ключевые-выводы}

Specify interventions and a measurement on which the candidate laws disagree. With purity as the only reading, no sampling frequency can reveal the rotation.
