---
sidebar_position: 2
title: Coherence Cybernetics Definitions
description: Typed model records, exact statistic ranges, and a selected diagnostic panel
---

# Coherence Cybernetics Definitions

## Model record

A holon in the seven-axis model specifies $(\rho,H,\mathcal L,M,a,\mathcal E,q_E,p_\rho,\mathcal U)$: state, Hamiltonian, linear dissipator, numerical self-model, feedback rate, experiential extension and readout, observation law, and admissible controls. Frame and physical calibration are explicit. Self-sufficiency requires a concrete dynamic viability condition; static purity alone does not imply it.

The state $\rho$ lies in the density domain $\mathcal D_7$ on $\mathbb C^7$. Two such factors give a 49-dimensional Hilbert space. A chosen lift to dimension 42 requires its own readout. It supplies neither a universal Morita equivalence nor a tensor decomposition of $\mathbb C^7$ into nontrivial factors.

## Statistics

| Quantity | Definition | Exact range |
|---|---|---|
| $P$ | $\operatorname{Tr}\rho^2$ | $[1/7,1]$ |
| $S$ | $-\operatorname{Tr}\rho\log\rho$ | $[0,\log7]$ |
| $\Phi$ | $P/d-1$, $d=\sum_i\rho_{ii}^2$ | $[0,6]$ |
| Canonical $R$ | $1/(7P)$, a selected scalar | $[1/7,1]$ |
| $R_M$ | $1-\|\rho-M(\rho)\|_F^2/P$ | $[-6,1]$ over all pairs of seven-dimensional states |
| $C$ | $\Phi R$, a selected product | $[0,6/7]$ |
| $D_{\rm diff}$ | $\exp S(q_E\mathcal E(\rho))$ for a specified lift | Depends on output-state dimension |

From $d\ge1/7$, $\Phi\le7P-1$ and $C=1/(7d)-1/(7P)\le6/7$. Purity is not a universal detection criterion against $I/7$: states below $2/7$ can have Helstrom advantage. Entropy is not determined by purity; it depends on the full spectrum. A pure state can have a large E-proxy, so $P=1$ does not imply zero experiential differentiation without a particular readout.

**Why can $R_M$ be so negative? [T]** Write $t=\lambda_{\min}(\rho)$ and $B=M(\rho)\in\mathcal D_7$. Then $R_M=(2\operatorname{Tr}\rho B-\operatorname{Tr}B^2)/P\ge(2t-1)/P$. The other six eigenvalues contribute at least $(1-t)^2/6$ to purity, so $6P\ge 1-2t+7t^2$. This proves the lower bound. A uniform state on six axes and a pure target on the missing axis attain $-6$. Choosing $B=\rho$ gives one. Varying the target continuously between them fills the interval.

## E-Coherence {#e-когерентность}

### HS share {#coh-e-7d}

$$
\mathrm{Coh}_E(\rho)=\frac{\rho_{EE}^2+2\sum_{j\ne E}|\rho_{Ej}|^2}{P}\in[0,1].
$$

The squared Hilbert–Schmidt norm of the E-row/column mask measures its share of the full matrix norm. The mask is an orthogonal projection in operator space and need not send states to states. Positive lower bounds require a specified flux balance.

### Extension and proxy {#coh-e-42d}

With a specified experience factor, compute its reduced state and effective entropy rank. The formula $D^{7D}=1+6\mathrm{Coh}_E$ is a separate proxy [D], not an entropy identity. Its cut $D^{7D}\ge2$ is equivalent to $\mathrm{Coh}_E\ge1/6$ by definition; this is not a theorem of dynamical necessity. An experience model specifies the lift, readout, and observation law.

## Capability hierarchy {#иерархия-интериорности}

L-levels use nested Cap certificates on the augmented record, as in [the rigorous hierarchy](/docs/consciousness/hierarchy/interiority-hierarchy). L2 requires four gates; L3 adds an independent predictive certificate; L4 a compatible tower of all orders. A scalar $C$, phase Gap, and iteration count do not determine these certificates. The phenomenal reading of each level is a separate bridge.

## Diagnostic panels and gate margins {#тензор-напряжений}

A seven-component resource/sector panel is a chosen diagnostic [D], not a proof of survival or consciousness. Specify its calibration, target and units. A diagonal deficit $1-7\rho_{kk}$ can take negative values, so its signed maximum is not its sup-norm. Neither convention alone determines purity: $I/7$ and the uniform pure state have the same diagonal but purities $1/7$ and one.

### Formal scope {#sigma-sys-formal}

The older formulas can be retained as **separate** raw scores:

$$
\tilde\sigma_A=1-\rho_{AA}/P,\quad\tilde\sigma_S=1-\operatorname{rank}(\rho_{ASD})/3,\quad
\tilde\sigma_D=1-7\rho_{DD},\quad\tilde\sigma_L=7(1-\rho_{LL})/6,
$$

$$
\tilde\sigma_E=(7-D_{\mathrm{diff}})/5,\quad\tilde\sigma_O=1-\kappa_0/\kappa_b,\quad
\tilde\sigma_U=2/(1+\Phi).
$$

Here $\rho_{ASD}$ is a principal block, not a tensor subsystem; a numerical-rank tolerance is an extra convention. $D_{\mathrm{diff}}$ requires an experiential realization or declared proxy, and $\kappa_0$ depends on the rate/regularization model. The scores are frame dependent, can be negative or discontinuous, and are not universally parameter free.

Let $\sigma_k=\max(0,\tilde\sigma_k)$ if a nonnegative panel is desired, and define $V_\sigma=\{\max_k\sigma_k<1\}$ **by convention**. Then $V_\sigma\subseteq\{P>2/7\}$ because its U-condition gives $\Phi>1$ and $\Phi\le7P-1$. This is an implication; $V_\sigma$ is not the whole capability gate. At every uniform-diagonal state $\tilde\sigma_L=1$, including states strictly inside the capability window. Also strict panel inequalities exclude equality at the inclusive integration/differentiation cuts.

For the canonical gate use the actual margin vector

$$
m=(P-2/7,\ R-1/3,\ \Phi-1,\ D_{\mathrm{diff}}-2).
$$

$\mathrm{Cap}_2$ holds exactly when $m_1>0$ and $m_2,m_3,m_4\ge0$ [T at the definitions]. Robust verdicts require margins larger than reconstruction error bounds. This panel tests a declared mathematical predicate; clinical, organizational and phenomenal readings remain calibration hypotheses.

Use [identifiability](/docs/applied/coherence-cybernetics/reconstruction-identifiability) before assigning a verdict from data. Empirical demand/capacity panels and these state margins answer different questions and require a measured observation bridge.

<a id="панель-нагрузки"></a>

## Attractor and target {#иерархия-аттракторов}

For pure replacement $\dot\rho=a(t)(B-\rho)$ with fixed $B$ and locally integrable $a\ge0$, the displacement $\rho(t)-B$ equals its initial value times $\exp(-\int_0^t a(s)\,ds)$. Convergence from every input requires and suffices that the integrated rate diverge. Even a strictly positive rate such as $e^{-t}$ leaves a residual. With other generator terms, stationarity requires full balance. A stationary state can differ from both the target and a self-model fixed point.

## Observation and interfaces {#функтор-enc}

Physical reconstruction specifies $p_\rho(y\mid u)$ and proves identifiability. A neural feature, subjective report, and matrix entry are not identified without calibration. A simulated matrix does not establish a patient's clinical state or a language model's consciousness. [The reconstruction protocol](/docs/applied/coherence-cybernetics/reconstruction-identifiability) supplies uncertainty sets and an unresolved verdict.

### Control {#функтор-dec}

An admissible channel family and loss are specified. Compactness and continuity give minimum existence; safety, uniqueness, and efficient optimisation require extra hypotheses. A categorical name requires explicit composition laws, as in [the sensorimotor model](./sensorimotor).

<a id="геометрическая-интуиция"></a>
<a id="нейробиологические-корреляты"></a>

<a id="секторная-декомпозиция"></a>
<a id="целевое-состояние"></a>
