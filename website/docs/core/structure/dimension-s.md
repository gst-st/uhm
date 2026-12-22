---
sidebar_position: 4
title: Structure (S)
description: Dimension II — capacity to hold form
---

# Dimension II: Structure (S)

A record can survive the replacement of its parts. Two messages must still be distinguishable when they are read. Structure in UHM concerns what persists under specified operations.

## Testing persistence {#историческая-предтеча}

### Why a pattern persists {#почему-форма-сохраняется}

Specify an action $F$ and a feature $h$. The equality $h(Fx)=h(x)$ on every reachable state implies preservation under iteration. If $h$ is constant across messages, it carries none of their distinctions. A memory needs at least two distinct records and a way to read them.

### Changing carrier {#интуитивное-объяснение}

Swap two registers at every tick. The first register alone changes. Knowing the parity of the elapsed ticks lets us read its original value. Without parity the preparations $(0,1)$ and $(1,0)$ can yield the same observation after an unknown number of swaps.

## The S weight and memory lifetime {#населённость}

Store a bit in orthogonal states $|A\rangle$ and $|D\rangle$. Both have $\gamma_{SS}=0$. The identity channel preserves the bit indefinitely. The channel $X\mapsto\operatorname{Tr}(X)|A\rangle\langle A|$ erases it in one step. The $S$ weight is unchanged under either operation.

### Stress {#стресс-структуры}

[D] Both experiments have $\sigma_S=\max(0,1-7\gamma_{SS})=1$. To assess memory at a given delay, score recovery of concealed labels under a common readout protocol. Declare any external cues.

## Preservation under motion {#структура-в-динамике}

For a closed model with constant Hermitian $H$ and $\hbar=1$,

$$
H=\sum_j E_j\Pi_j,\qquad U_\tau=\sum_j e^{-iE_j\tau}\Pi_j,
\qquad \frac{d}{d\tau}\operatorname{Tr}(B\Gamma)=i\operatorname{Tr}([H,B]\Gamma).
$$

[T] The expectation of a fixed observable $B$ is conserved **for all initial states** precisely when $[H,B]=0$. For necessity take the derivative at zero on each pure state. All quadratic forms of the Hermitian $i[H,B]$ vanish, so the operator vanishes. One stationary trajectory gives no such conclusion.

### Symmetry and conservation {#теорема-нётер}

Commutation means that $e^{-isB}$ preserves $H$. For an open linear generator $\mathcal L$ the exact condition becomes $\mathcal L^\dagger(B)=0$. Dissipation can break conservation even with a zero commutator.

## Structure and memory {#структура-и-память}

In the [two-sensor test](../foundations/continuation-goal#forecast) the entire visible history up to readiness at level $m\ge4$ is shared. A single future experiment has $m+2$ possible delays to refusal. Given access to the internal record and a known $m$, the shortest exact fixed-length binary forecast needs $\lceil\log_2(m+2)\rceil$ bits. A longer history of the pair alone cannot help.

### Structure and dynamics {#дуальность-sd}

What persists matters as much as what remains possible. When [available actions](./dimension-d) depend on the record, erasing memory can destroy a recovery path.

### Composite systems {#уровни-организации}

An equal mixture of 00 and 11 differs from a mixture of 01 and 10 in parity. Each individual bit is fair in both cases. Retaining only separate frequencies erases the distinction.

### Related roles {#развёрнутые-связи}

[Articulation](./dimension-a) provides a discriminating test. [Logic](./dimension-l) asks whether its use is justified under changed conditions.

## Structure and the Fano plane {#структура-и-фано}

In the [octonionic structure](./dimensions#октонионная-интерпретация) of UHM, dimension $S$ corresponds to the imaginary unit $e_2 \in \mathrm{Im}(\mathbb{O})$ in the chosen oriented orthonormal frame. (No single real basis axis lies in the complex triplet $\mathbf{3} = \mathrm{span}_{\mathbb{C}}\{A-iD,\, S-iU,\, L-iE\}$ of the $\mathrm{SU}(3) \subset G_2$ stabilizer of $O$.)

On the canonical Singer-cyclic [Fano plane](../../physics/gauge-symmetry/fano-selection-rules) $\mathrm{PG}(2,2)$, structure $S$ ($= e_2$) belongs to **three Fano lines**:

| Fano line | Dimensions | Interpretation |
|-----------|------------|----------------|
| $\{A, S, L\}$ = $\{1, 2, 4\}$ | Articulation + Structure + Logic | **Formal line**: distinction + form + logic |
| $\{S, D, E\}$ = $\{2, 3, 5\}$ | Structure + Dynamics + Interiority | **Evolutionary line**: form + change + experience |
| $\{U, O, S\}$ = $\{6, 7, 2\}$ | Unity + Ground + Structure | **Fundamental line**: unity + ground + form |

:::tip Incidence constraint on S
By the incidence geometry of $\mathrm{PG}(2,2)$ ([What incidence fixes](./dimensions#комбинаторная-единственность)), once the point $O$ and the unordered pair $\{E, U\}$ (non-collinear with $O$) are supplied as model marks, the collineation fixing $O, A, D$ and swapping $E \leftrightarrow U$ also swaps $S \leftrightarrow L$. Hence $S$ is fixed by Fano incidence only together with the additional binary mark distinguishing $E$ from $U$, and no real basis axis carries a $\mathbf{3}$/$\bar{\mathbf{3}}$ sector label.
:::

```mermaid
graph TD
    subgraph "Fano lines of S"
        ASL["{A, S, L} — formal"]
        SDE["{S, D, E} — evolutionary"]
        UOS["{U, O, S} — fundamental"]
    end
    S((S)) --- ASL
    S --- SDE
    S --- UOS
    style S fill:#2ecc71,color:#fff,stroke:#27ae60
    style SDE fill:#3498db,color:#fff,stroke:#2980b9
```

### Octonionic context {#октонионный-контекст}

:::note Chosen octonionic correspondence [D/I]
The assignment $S=e_2\in\operatorname{Im}\mathbb O$ belongs to the declared oriented orthonormal frame. For a specified positive octonionic three-form, its stabilizer is $G_2$ [T]. This group identity does not uniquely assign functional names to axes or determine a physical encoder. [Reversible-identification assumptions](/docs/proofs/categorical/uniqueness-theorem#теорема-единственности) give a conditional comparison theorem. Incidence can constrain labels **after** the required marks are supplied; those marks and the remaining label convention are model data. The [structural derivation](/docs/proofs/minimality/theorem-octonionic-derivation) states the additional algebraic inputs, and [the frame discussion](./dimensions#октонионная-интерпретация) distinguishes its symmetries from physical gauge equivalence.
:::

## Comparing memories {#градации-структуры}

For one task compare lifetime, required cues, readout error and cost of recovery. A longer-lived record might need unavailable cues. Comparing a single number requires holding the other conditions fixed.
