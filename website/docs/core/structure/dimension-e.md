---
sidebar_position: 7
title: Interiority (E)
description: Dimension E — the inner aspect of the configuration Γ
---

# Dimension V: Interiority (E)

A person reports two distinct sensations. An instrument detects two stable states. If the readings predict the person's response in a new test, we have related two records. What part of that relation concerns experience?

## The inner aspect {#историческая-предтеча}

[I] The [two-aspect interpretation](../../consciousness/foundations/two-aspect-monism) considers an event from the standpoint of the observer and of the source itself. Specify which distinction should survive in task performance, delayed choice and report.

### An access test {#интуитивное-объяснение}

Hide a feature after presentation. Ask for an unexpected action which depends on it. Record action accuracy and report separately. If the action survives and the report fails, a hypothesis of one common output needs refinement. Control cues and test retention separately.

## The E weight {#населённость-e}

$\gamma_{EE}=\langle E|\Gamma|E\rangle$ is the probability of one measurement outcome. Comparison across systems requires a common axis definition and an error estimate. Naming the axis supplies no scale of depth of experience.

### Native E-axis and experiential realization {#rho-e-7d-42d}

The native space is a direct sum of seven axes. With $P_E=|E\rangle\langle E|$, the compression is $B_E=P_E\Gamma P_E=\gamma_{EE}P_E$. If $\gamma_{EE}>0$, its normalized state is $\widehat B_E=P_E$, of rank one and entropy zero. The unnormalized scalar $\gamma_{EE}$ has weight, not the entropy of a trace-one subsystem. At zero weight the conditional state is undefined.

A nontrivial experiential density matrix requires additional realization data: a specified tensor subsystem, or a specified compression and its normalization. It cannot be recovered from the E-axis by calling it a partial trace.

#### What a lift preserves {#теорема-морита-эквивалентность}

For a chosen register state $\sigma\in\mathcal D(\mathbb C^6)$,

$$
s_\sigma(\Gamma)=\Gamma\otimes\sigma,\qquad p=\operatorname{Tr}_{\mathbb C^6},\qquad p s_\sigma=\mathrm{id}.
$$

[T] This is a section and retraction. Different register states give different lifts with the same image. Morita equivalence of full matrix algebras cannot recover the lost data.

For the ordinary open-cover sites, the full 7D and 42D state spaces have dimensions $48$ and $1763$. Their sheaf topoi cannot be equivalent as sober-space topoi. A constrained clock model needs its own space. For a seven-level clock with distinct energies and a six-dimensional system, $\dim\ker(H_O\otimes I+I\otimes H_6)\le6$, hence its supported density states have dimension at most $35$; it cannot carry all native 7D states by a continuous section.

#### A chosen construction, not universal reconstruction {#канонический-алгоритм-pw}

Specify (1) total Hilbert space, (2) lift or directly measured total state, (3) the experiential tensor factor or effect/compression, and (4) normalization/conditioning. Only then compute $\rho_E$ and its entropy. The expression $\sum_{k=0}^6|k\rangle\langle k|\otimes\Gamma(\tau_k)$ with native $7\times7$ states is $49$ dimensional and has trace seven; dividing by seven makes a history mixture, but does not make it a 42D state or ensure that tracing the clock recovers $\Gamma(0)$. Any clock constraint and dynamics are extra input.

<a id="операциональное-разделение-7d-42d"></a>

A $7\times6$ Page–Wootters model can be chosen with the first factor as clock and the second as system. The system's E-axis is still a summand. Its positive clock block

$$
B_E=(I_7\otimes\langle E|)\Gamma_{\mathrm{tot}}(I_7\otimes|E\rangle)
$$

becomes a density state $\rho_E=B_E/\operatorname{Tr}B_E$ only at nonzero weight. It describes a conditional clock state [D]; identifying its temporal modes with qualities is a separate interpretation [I/H]. Alternatively choose a genuine experiential tensor factor; these are different models.

#### Native observables and independent extension data {#теорема-7d-достаточность}

The chosen native quantities $P,R,\Phi,\mathrm{Coh}_E,C$ and population stresses are exactly computable from $\Gamma$ [T at their definitions]. The spectrum of an arbitrary extension register is not. States $\Gamma\otimes\sigma_1$ and $\Gamma\otimes\sigma_2$ have the same native marginal and all its diagnostics but can have different register rank and entropy. Section–retraction preserves pulled-back native observables only; it cannot prove equality for every extension observable.

### Computing differentiation with declared data {#вычисление-rho-e}

For a normalized $n$-dimensional experiential state,

$$
D^{\mathrm{ext}}=\exp S_{vN}(\rho_E)\in[1,n].
$$

For the native proxy choose instead

$$
D^{7D}=1+6\,\mathrm{Coh}_E(\Gamma),\qquad \mathrm{Coh}_E^{\max}=1.
$$

These quantities have different definitions. In particular a six-dimensional experiential factor has maximum six, whereas the proxy has maximum seven. The proxy includes E population: it need not vanish when all off-diagonal E coherences vanish.

#### No automatic threshold equivalence {#теорема-7d-42d-equiv}

The lift $\Gamma\otimes I_6/6$ gives effective register count six, a pure register gives one. Both recover the same $\Gamma$ when the register is discarded. Keep one realization throughout the [hierarchy](../../consciousness/hierarchy/interiority-hierarchy#типизированный-вход).

### Spectrum and qualities {#спектральное-разложение}

In $\rho_E=\sum_\lambda\lambda\Pi_\lambda$ the projector onto each eigenspace is unique. With multiplicity, individual rays depend on a basis choice. For example, $I_2/2$ admits any rotation of an orthogonal pair. Identifying one ray with a quality of experience requires a discriminating test.

## Two descriptors {#количественные-характеристики}

$$
\sigma_E=\max(0,1-7\gamma_{EE}),\qquad
\mathrm{Coh}_E=\frac{\gamma_{EE}^2+2\sum_{j\ne E}|\gamma_{Ej}|^2}{\operatorname{Tr}(\Gamma^2)} .
$$

The first uses only the diagonal. The second counts the E row and column. On the projector onto E the second equals one even though every coupling to other axes vanishes. On $I/7$ it equals $1/7$. Both have $\sigma_E=0$. [Controls](../../proofs/consciousness/operationalization#t-128).

## Five cumulative capabilities {#пять-уровней}

Classification uses $(\Gamma,\mathsf E,\mathsf M,\mathsf Q)$, including the experiential realization, implemented models and independently calibrated probes. It cannot be inferred from a matrix or organism name alone. The [canonical hierarchy](/docs/consciousness/hierarchy/interiority-hierarchy) gives the complete definitions [D/I/H].

### L0: valid modeled state {#уровень-l0}

L0 applies to every valid density state; interpreting this inner aspect as experience is [I]. It does not require positive E population.

### L1: specified experiential test {#уровень-l1}

Choose either the proxy $\mathrm{Coh}_E>0$ [D] or the rank test $\operatorname{rank}\rho_E>1$ for a normalized declared experiential state. These are not equivalent. In the proxy, positivity implies $\mathrm{Coh}_E>0\iff\gamma_{EE}>0$.

### L2: calibrated gate {#уровень-l2}

Require L1 and the selected gate $P>2/7$, $R=1/(7P)\ge1/3$, $\Phi\ge1$, $D\ge2$ [D]. Its algebraic window is $2/7<P\le3/7$ [T]; identifying it with cognitive qualia is [I/H].

### L3: tested metamodel {#уровень-l3}

Require L2 and a second-order prediction certificate with error at most $\varepsilon_2$ and independently measured target variation $a_2>2\varepsilon_2$ [D]. The fidelity cut $R^{(2)}\ge1/4$ does not exclude a trivial fixed point and does not certify L3 [✗].

### L4: compatible tower {#уровень-l4}

Retain the lower capabilities and require compatible nontrivial prediction tests at every order. A finite series establishes only the orders tested.

## Why experience remains a question {#трудная-проблема}

[Two equally ready pairs](../foundations/continuation-goal#experiment) change their choices when their records are exchanged. This establishes the causal role of memory in this machine. A connection with felt need requires a [separate protocol](../foundations/origin-of-need#meeting).

## Illustrative regimes by level {#примеры-по-уровням}

### Exact mathematical bounds on $(P, R, \Phi)$ [T]

In native $7$-dimensional UHM, $P \in [1/7, 1]$ and $R = 1/(7P)$ obey exact algebraic bounds that **every** valid density matrix $\Gamma \in \mathcal D(\mathbb C^7)$ must satisfy:

$$
R \in \left[\tfrac{1}{7},\, 1\right], \qquad 0 \;\le\; \Phi \;\le\; 7P - 1 = \frac{1}{R} - 1 \;\le\; 6.
$$

Inside the **L2 conscious window** ($P > 2/7$, $R \ge 1/3$, $\Phi \ge 1$):

$$
P \in \left(\tfrac{2}{7},\, \tfrac{3}{7}\right], \qquad R \in \left[\tfrac{1}{3},\, \tfrac{1}{2}\right), \qquad \Phi \in [1,\, 2].
$$

## What vanishes at zero E weight {#потеря-интериорности}

When $\gamma_{EE}=0$, positivity forces the E row and column to vanish. The seven-dimensional proxy fails the L1 test. Dynamics determines whether other channels still function. This observation cannot establish absence of experience.

### Tensor realization and independent proxy {#tensor-factorization-ddiff}

For a declared tensor factor $\mathcal H_E$ of dimension $n$, $\rho_E=\operatorname{Tr}_{\bar E}\rho$ and $D_E=\exp S(\rho_E)\in[1,n]$ [T]. Choosing $\mathbb C^7\otimes\mathbb C^6$ gives factors of dimensions seven and six; it does not make a labelled native $E$ axis a third tensor factor. If the six-dimensional register is selected as the experiential factor, its maximum is six, not seven.

The native proxy $D_{\mathrm{proxy}}=1+6\mathrm{Coh}_E$ is a separate definition [D]. It neither equals reduced-state entropy nor has universal boundary/threshold agreement with it. For a pure native $E$ state, $\mathrm{Coh}_E=1$ and the proxy is seven, while a pure product experiential register has $D_E=1$. Product embeddings with the same native state and different register states give different $D_E$ without changing the proxy.

Likewise $C=\Phi R\ge1/3$ is necessary for the conjunction $\Phi\ge1$, $R\ge1/3$, but is not sufficient: a uniform pure state has $C=6/7$, $R=1/7$. Use the full conjunction with independently specified differentiation, and distinguish model capacity from a validated consciousness interpretation.

### Differentiation threshold $D_{\min} = 2$ {#differentiation-threshold-dmin-2}

For a normalized state $D^{\mathrm{ext}}\ge2$ is equivalent to $S(\rho_E)\ge\log 2$. For the seven-dimensional proxy $D^{7D}\ge2$ is equivalent to $\mathrm{Coh}_E\ge1/6$. One tests a spectrum, the other a fraction of squared norm. Information about a stimulus label requires a discrimination experiment.

### Octonionic context {#октонионный-контекст}

:::note Chosen octonionic correspondence [D/I]
The assignment $E=e_5\in\operatorname{Im}\mathbb O$ belongs to the declared oriented orthonormal frame. For a specified positive octonionic three-form, its stabilizer is $G_2$ [T]. This group identity does not uniquely assign functional names to axes or determine a physical encoder. [Reversible-identification assumptions](/docs/proofs/categorical/uniqueness-theorem#теорема-единственности) give a conditional comparison theorem. Incidence can constrain labels **after** the required marks are supplied; those marks and the remaining label convention are model data. The [structural derivation](/docs/proofs/minimality/theorem-octonionic-derivation) states the additional algebraic inputs, and [the frame discussion](./dimensions#октонионная-интерпретация) distinguishes its symmetries from physical gauge equivalence.
:::
