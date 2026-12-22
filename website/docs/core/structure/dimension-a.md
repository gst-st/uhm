---
sidebar_position: 3
title: Articulation (A)
description: Dimension I — the capacity to distinguish
---

# Dimension I: Articulation (A)

Two buttons may light up the same lamp. If a further command succeeds after one button and fails after the other, the device distinguishes the inputs. Seeing that distinction costs one more action.

## When a difference exists {#различение-как-творение}

To test **articulation**, exhibit two preparations, an allowed sequence of interventions and a difference between the records. For random outcomes compare laws of records. Preparations that no such experiment separates are the same [operational state](../../reference/mathematical-kernel#operational-kernel) relative to the available instruments.

### Making and finding a distinction {#историческая-предтеча}

Drawing a boundary on paper, adding a sensor and physically preparing two different states are different operations. Disconnect the sensor. Can another detector still find the difference? Undo the preparation. Can the same sensor still see it?

## A single lamp {#интуитивное-объяснение}

With unknown initial phase, the periodic signal 1100 has four distinct two-bit windows. In 1000 the window 00 occurs twice. Both periods are four, yet recovering phase in the second case takes three readings. The [experiment with errors](../foundations/common-history#return) gives the exact cost of faulty bits.

## Binary projection {#проекционный-оператор}

One implementation in a matrix model uses an orthogonal projector $Q$. The identities $Q^2=Q=Q^\dagger$ split the space into mutually orthogonal image and kernel. Selecting the instrument is part of specifying the experiment. For a normalized pure vector $\psi$ write the projector as $P$.

## Articulation operations

| Operation | Mathematics | Interpretation |
|-----------|------------|----------------|
| Singling out | $P\vert\psi\rangle$ | Focus of attention on a subspace |
| Exclusion | $(I-P)\vert\psi\rangle$ | Ignoring, filtering |
| Measurement | $\langle\psi\vert P\vert\psi\rangle$ | Probability of being found in the subspace |
| Decomposition | $\sum_i P_i = I$ | Complete classification (partition) |

The last row assumes pairwise orthogonal projectors. On a mixed state, outcome $i$ has probability $\operatorname{Tr}(\Gamma P_i)$. Specifying probabilities leaves the post-measurement state open.

## What the A weight reports {#населённость}

$\gamma_{AA}=\langle A|\Gamma|A\rangle$ is the probability of one outcome in a chosen frame. The state $I/7$ assigns it $1/7$. Zero weight still permits six mutually orthogonal preparations on the other axes, perfectly distinguishable by a complete measurement in the same frame.

## Information gained {#артикуляция-и-информация}

### Two instruments on the same ensemble {#артикуляция-количество}

Prepare either vector with equal probability,

$$
\psi_\pm=(|A\rangle\pm|S\rangle)/\sqrt2 .
$$

Both give $\gamma_{AA}=1/2$. Measuring in the named frame gives zero bits about the sign. Projecting onto $\psi_+$ gives one bit. Perfectly identifying one of $n$ equiprobable preparations gives $\log_2 n$ bits about its label. The entropy of each pure state in the example is zero.

## Stress on A {#стресс-артикуляции}

### Where the formula comes from {#вывод-формулы-напряжения}

[D] Choose the same deficit scale for all seven axes. Set it to 1 at zero weight and to 0 at $1/7$ and above. Requiring linear interpolation between the two points now gives a unique answer

$$
\sigma_k=\max(0,1-7\gamma_{kk}).
$$

Squaring the function preserves both endpoints. Both scales miss the phase difference above. [What the readings can recover](../dynamics/viability#panel).

## Change over time {#артикуляция-в-динамике}

For a fixed projector $\dot p=\operatorname{Tr}(Q\dot\Gamma)$. Moving the detector adds $\operatorname{Tr}(\dot Q\Gamma)$. Combining these contributions can make an instrument change look like a change in the source.

### Testing an acquired distinction {#рост-артикуляции}

On matched copies, record the pairs separated by the initial actions. Let the source [build a new way to observe](../foundations/acquired-observation). Present a previously indistinguishable pair using fresh preparations.

### Connection with structure {#развёрнутые-связи}

Using this distinction later requires [retaining it](./dimension-s#структура-и-память). A signal lost before the decision cannot help with that decision.

## Articulation and the Fano plane {#артикуляция-и-фано}

In the [octonionic structure](./dimensions#октонионная-интерпретация) of UHM the dimension $A$ corresponds to the imaginary unit $e_1 \in \mathrm{Im}(\mathbb{O})$ in the chosen oriented orthonormal frame. (No single real basis axis lies in the complex triplet $\mathbf{3} = \mathrm{span}_{\mathbb{C}}\{A-iD,\, S-iU,\, L-iE\}$ of the $\mathrm{SU}(3) \subset G_2$ stabilizer of $O$.)

On the canonical Singer-cyclic [Fano plane](../../physics/gauge-symmetry/fano-selection-rules) $\mathrm{PG}(2,2)$, articulation $A$ ($= e_1$) belongs to **three Fano lines**:

| Fano line | Dimensions | Interpretation |
|-----------|-----------|----------------|
| $\{A, S, L\}$ = $\{1, 2, 4\}$ | Articulation + Structure + Logic | **Formal line**: distinction, retention of form, and logical consistency |
| $\{E, U, A\}$ = $\{5, 6, 1\}$ | Interiority + Unity + Articulation | **Integrative-experiential line**: incidence triple linking interiority, integration, and distinction |
| $\{O, A, D\}$ = $\{7, 1, 3\}$ | Ground + Articulation + Dynamics | **Genetic line**: incidence triple linking ground, distinction, and dynamics |

:::tip Incidence constraint on A
By the incidence geometry of $\mathrm{PG}(2,2)$ ([What incidence fixes](./dimensions#комбинаторная-единственность)), once the point $O$ and the unordered pair $\{E, U\}$ (non-collinear with $O$) are supplied as model marks, $A$ is uniquely constrained as the third point on the line $\{E, U, A\}$. This is a purely combinatorial incidence property of the labelled Fano plane and does not by itself derive particle-physics sectors or Yukawa couplings.
:::

```mermaid
graph TD
    subgraph "Fano lines of A"
        ASL["{A, S, L} — formal"]
        EUA["{E, U, A} — integrative-experiential"]
        OAD["{O, A, D} — genetic"]
    end
    A((A)) --- ASL
    A --- EUA
    A --- OAD
    style A fill:#e74c3c,color:#fff,stroke:#c0392b
    style EUA fill:#f39c12,color:#fff,stroke:#e67e22
```

### Octonionic context {#октонионный-контекст}

:::note Chosen octonionic correspondence [D/I]
The assignment $A=e_1\in\operatorname{Im}\mathbb O$ belongs to the declared oriented orthonormal frame. For a specified positive octonionic three-form, its stabilizer is $G_2$ [T]. This group identity does not uniquely assign functional names to axes or determine a physical encoder. [Reversible-identification assumptions](/docs/proofs/categorical/uniqueness-theorem#теорема-единственности) give a conditional comparison theorem. Incidence can constrain labels **after** the required marks are supplied; those marks and the remaining label convention are model data. The [structural derivation](/docs/proofs/minimality/theorem-octonionic-derivation) states the additional algebraic inputs, and [the frame discussion](./dimensions#октонионная-интерпретация) distinguishes its symmetries from physical gauge equivalence.
:::

## Comparing discriminations {#градации-артикуляции}

One method is strictly stronger when it preserves every available distinction and adds at least one more. Two instruments that separate different pairs can be incomparable. For a finite deterministic experiment compare the partitions of preparations.
