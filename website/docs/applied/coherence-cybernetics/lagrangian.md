---
sidebar_position: 10
title: "Gap Lagrangian Models"
description: "Selected phase-space action ansatz, Lagrange–d'Alembert equations, first-order matrix ODE identities, Keldysh bridge scope, and conditional symmetries"
---

# Gap Lagrangian models: a selected action and its scope

:::note T-75. Dynamics and action
A phase action and a GKSL generator each require a domain, coefficients and an observation model. Relating their solutions requires a derivation from shared dynamics.
:::

## 1. Coordinates and constraints

Fix a frame and write $\gamma_{ij}=r_{ij}e^{i\theta_{ij}}$ for $i<j$, with $\theta_{ji}=-\theta_{ij}$. There are six independent populations $p_i$ and 42 real off-diagonal coordinates. A local phase chart requires $r_{ij}>0$. Stable phase estimation needs an amplitude floor.

Even with all two-axis minors positive, a phase trajectory can leave the state space. For each triple, positivity requires
$$
p_i p_j p_k+2r_{ij}r_{jk}r_{ki}\cos(\theta_{ij}+\theta_{jk}+\theta_{ki})
\ge p_i r_{jk}^2+p_j r_{ki}^2+p_k r_{ij}^2.
$$
by expansion of its determinant. On three occupied axes with $p_i=1/3$ and $r_{ij}=1/4$, all positive off-diagonals give eigenvalues $5/6,1/12,1/12$. Reversing their signs produces eigenvalue $-1/6$ on the constant vector while every pair passes the same test. For the full matrix check all principal minors or the minimum eigenvalue.

Diagonal rephasing sends $\theta_{ij}$ to $\theta_{ij}+\alpha_i-\alpha_j$. Triangle holonomy is invariant under this operation, but selected real-G2-frame observables need not share that gauge symmetry. G2 does not generally act on a fixed-amplitude phase torus as a closed state domain.

## 2. Explicit model ansatz

Select a local phase domain, a constant symmetric positive definite matrix $M$, smooth potential $V(\theta)$ and action

$$
S[\theta]=\int_{t_0}^{t_1}\left(\tfrac12\dot\theta^TM\dot\theta-V(\theta)\right)dt.
$$

$M$ has units consistent with action and the selected time; coefficients do not follow from seven axes. The potential and its symmetries are separate inputs. Select a force $Q=-B\dot\theta+u$ with symmetric $B\succeq0$. Lagrange–d’Alembert gives

$$
M\ddot\theta+\nabla V+B\dot\theta=u.
$$

This follows exactly **from the stated action and forces**, not from arbitrary density evolution.

To couple these coordinates to a Lindblad generator, verify that its projected phase velocities agree with the proposed motion and track the changing amplitudes.

## 3. What a matrix ODE supplies

For specified $\dot\rho=F(\rho,t)$ where $\gamma_{ij}\ne0$,

$$
\dot r_{ij}=\mathrm{Re}(e^{-i\theta_{ij}}F_{ij}),\qquad\dot\theta_{ij}=\mathrm{Im}(F_{ij}/\gamma_{ij}).
$$

Differentiate $r e^{i\theta}$ to obtain these identities. They give first-order dynamics. A second-order inertial equation needs velocity state or an independent closure; relabeling a dephasing rate as friction does not create it. At zero amplitude the phase and division are undefined.

## 4. Keldysh and the physical bridge

Closed-time-path methods are tools for a specified microscopic model. Deriving an effective action needs degrees of freedom, initial state, reservoir interaction, eliminated variables and controlled approximations. The method itself does not select $M$, a potential or UHM’s six terms. See the primary review [Sieberer–Buchhold–Diehl](https://arxiv.org/abs/1512.00637).

The trace of the product of two Hermitian matrices is real. A nonzero Berry term therefore needs data such as an eigenline and its connection. Exact equivalence of the phase action and the generator would require matching trajectories and observables.

## 5. Symmetries and interpretation

If specified $M,V,B,u$ respect a group, apply Noether’s theorem to the conservative part and compute charge changes from $Q$. Equal projector dimensions do not supply intertwiners with irreducible G2 representations. An odd term of a selected potential does not prove universal PT breaking: transformation of the state and all parameters must be specified.

Habit, qualia and the direction of experienced time are interpretations [I]. Phase coordinates, physical energy units and experimental readout need independent calibration.

See [variational derivation](./variational), [Gap](/docs/core/dynamics/gap-operator), [Gap thermodynamics](/docs/core/dynamics/gap-thermodynamics) and [Noether charges](/docs/physics/gauge-symmetry/noether-charges).

<a id="от-ньютона-к-лагранжу"></a>
<a id="шесть-аспектов"></a>
<a id="полная-структура"></a>
<a id="кинетический-член"></a>
<a id="потенциальный-член"></a>
<a id="потенциал-v-gap"></a>
<a id="механизм-хиггса"></a>
<a id="спонтанный-минимум"></a>
<a id="топологический-член"></a>
<a id="стрела-времени"></a>
<a id="диссипативный-член"></a>
<a id="регенеративный-член"></a>
<a id="внешний-член"></a>
<a id="швингер-келдыш"></a>
<a id="симметрии"></a>
<a id="спектр-возбуждений"></a>
<a id="пять-аргументов"></a>
<a id="единство"></a>
<a id="что-мы-узнали"></a>
