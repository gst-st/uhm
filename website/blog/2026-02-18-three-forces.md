---
slug: three-forces
title: Three forces, one equation
authors: [uhm]
tags: [dynamics, Lindblad, thermodynamics, consciousness, theory, mathematics]
---

# Three forces, one equation {#три-силы-одно-уравнение}

Two devices show the same steady reading. Pull the plug on the feedback loop. On one display nothing happens. On the other, the reading immediately starts to fall.

The first device had settled into a state that needed no support. In the second, two ongoing processes had been cancelling each other exactly. A single number concealed the difference. How could we have predicted the effect of disconnecting the loop?

<!-- truncate -->

## The equation {#уравнение}

[D] In a [seven-dimensional model](/docs/core/dynamics/evolution#полное-уравнение-движения) the state is a positive semidefinite matrix $\Gamma$ of trace one. The display shows its purity $P=\operatorname{Tr}(\Gamma^2)$. We can choose a law with three contributions.

$$
\dot\Gamma=-i[H,\Gamma]+\mathcal D(\Gamma)+a(\Gamma)(M(\Gamma)-\Gamma).
$$

The first term turns the state, the second describes an interaction with the surroundings, and the third draws the state towards a target. The clock, the basis, the interaction and the available controls belong to the model. We can ask what each contributes to the reading because $\dot P=2\operatorname{Tr}(\Gamma\dot\Gamma)$.

## Rotation {#первая-сила-вращение}

[T] For a fixed Hermitian $H$ acting alone, $\Gamma(t)=U(t)\Gamma(0)U(t)^\dagger$ with $U(t)=e^{-iHt}$. Its eigenvalues stay fixed. The purity display stays still. We can see the cancellation directly by moving the last factor around the trace.

$$
-2i\operatorname{Tr}(\Gamma H\Gamma-\Gamma^2 H)=0.
$$

Another display might show rapid change. Take $H$ diagonal with entries $\omega_j$. Each nonzero $\Gamma_{jk}$ rotates in the complex plane at angular velocity $\omega_k-\omega_j$. A sensor reading just the real part will see an oscillation. [An exact example](/docs/applied/coherence-cybernetics/model-systems#динамическая-система)

## Dephasing {#вторая-сила-разрушение}

[D] Let $\Delta$ keep the diagonal and set the other entries to zero. Choose a positive rate $d$ and take $\mathcal D(\Gamma)=d(\Delta\Gamma-\Gamma)$. This is one [Lindblad generator](/docs/core/operators/lindblad-operators#фано-операторы).

[T] Acting alone, it preserves all seven diagonal entries. Each of the 42 off-diagonal entries acquires the factor $e^{-dt}$. On the full matrix space the eigenvalues are therefore zero with multiplicity seven and $-d$ with multiplicity 42. Among trace-one states the stationary diagonals have six free coordinates. A diagonal state can even be pure and remain so indefinitely.

The same decay can have two different implementations. Coordinate projectors at common rate $\alpha$ contribute $\alpha$ to $d$. Projectors on the seven Fano lines divided by $\sqrt3$, at common rate $\beta$, contribute $2\beta/3$. Giving both families the rate $\gamma/7$ yields $d=5\gamma/21$. Other choices give the same $d$. To find out which mechanism is active, try [varying one line](/docs/applied/coherence-cybernetics/fano-fingerprint#measurement).

## Motion towards a target {#третья-сила-восстановление}

[D] Choose a target density matrix $M$ and a rate $a\ge0$. With both fixed, the third term alone gives

$$
\Gamma(t)=e^{-at}\Gamma(0)+(1-e^{-at})M.
$$

This is often called regeneration. We can now check exactly what is being restored. Take a pure initial state and aim at $I/7$. The device approaches its target while losing purity. Reverse the roles and the final purity is higher. A shorter distance to the target and a higher reading are different objectives.

### Choosing the rate {#формула-скорости-ремонта}

[D] One proposed controller uses a gate $0\le g\le1$ and nonnegative coefficients in

$$
a(\Gamma)=g(\Gamma)\bigl(\kappa_b+\kappa_0\mathrm{Coh}_E(\Gamma)\bigr).
$$

Here $\mathrm{Coh}_E$ is a [specified matrix score](/docs/applied/coherence-cybernetics/definitions#e-когерентность). A positive baseline $\kappa_b$ permits the controller to act even at zero score when the gate is open. What supplies the work is a separate [resource question](/docs/applied/coherence-cybernetics/research-programs#p3-информация-энергия).

### What the display measures {#что-это-значит}

[T] Write $C=\sum_{j\ne k}|\Gamma_{jk}|^2$. For our particular dephasing law the complete balance is

$$
\dot P=-2dC+2a\bigl(\operatorname{Tr}(\Gamma M)-P\bigr).
$$

The second contribution is positive exactly when $a>0$ and the target overlap exceeds $P$. If $C>0$ and the display is steady, an instantaneous switch to $a=0$ with everything else fixed gives slope $-2dC$. That is a prediction we can check without knowing how the controller chose its target.

## Why three terms? {#почему-именно-три}

The split is useful when we can switch the contributions independently. It need not be unique. With a fixed target, let $T(X)=\operatorname{Tr}(X)M$. This channel discards its input and prepares $M$. On states, $a(T-\mathrm{id})$ is precisely our third term at constant rate. We could include it in the dissipative generator. Feedback depending on the current state can instead make the law nonlinear. [Scope of the equation](/docs/core/dynamics/evolution#markovian-scope)

## Two devices at the same reading {#баланс-сил-жизнь-как-стационарный-режим}

[T] Set $H=0$. In the first device prepare a diagonal state with entries $4/7,1/14,\ldots,1/14$. Set the target equal to it. In the second choose the pure uniform superposition as target, $M_{jk}=1/7$, and set $a=d>0$. Its stationary state is

$$
\Gamma_*=\tfrac12 I/7+\tfrac12 M.
$$

Check one off-diagonal entry. Dephasing subtracts $d/14$ per unit time and feedback adds $d/14$. The diagonals already agree with the target. Both devices have the same spectrum and display $5/14$. Now disconnect both loops at time zero.

$$
P_1(t)=5/14,\qquad P_2(t)=1/7+(3/14)e^{-2dt}.
$$

The first display never changes. The second reaches the [chosen purity boundary](/docs/core/dynamics/viability#определение-чистоты) $2/7$ at $t=\log(3/2)/(2d)$. Equal purity, even equal spectra, concealed a measurable difference in dependence on support.

### Does the switch represent sleep? {#аналогия-сон}

The switch removes exactly one known term. A sleep record does not tell us which parameters changed. To compare the model with such data we would need independent measurements of state and rates and a prediction for a new recording. [Measurement protocol](/docs/applied/coherence-cybernetics/measurement-protocol#протокол-pi-bio)

## Where does the motion end? {#стрела-времени}

[T] Without feedback, dephasing alone retains the initial diagonal. Add a fixed Hamiltonian whose nonzero off-diagonal entries connect all seven sites. Then the [convergence theorem](/docs/core/operators/lindblad-operators#примитивность-ℒω) gives $I/7$ as the unique limit. Our two devices used $H=0$. The difference in assumptions changes the long-run prediction.

## What counts as self-maintenance? {#что-говорят-философы}

The second device depends on its feedback loop. Who supplies its target, reads the state and pays for each intervention? Drawing the boundary around the device alone or including its controller changes what we call autonomous. [Origins of control](/docs/core/foundations/first-bit#condition)

## What can we infer about experience? {#о-чём-молчит-теория}

[T] Repeat the second construction on six axes, leaving the E row and column zero. The stationary state has purity $1/6+(1-1/6)/4=3/8$ and $\mathrm{Coh}_E=0$. External support maintains the state above $2/7$ despite active dephasing. A [lower bound on E-coherence](/docs/applied/coherence-cybernetics/predictions#предсказание-1) needs restrictions on that support. Relating the score to experience needs a separate interpretation.

## One more reading {#итого}

The most informative number in this experiment is the slope just after disconnection. It is zero on the first device and $-3d/7$ on the second. To find out what a steady reading costs to maintain, choose a change whose consequences you can calculate before making it.
