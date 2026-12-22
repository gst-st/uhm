---
sidebar_position: 0
title: Initial conditions and the direction of time
description: How a reversible system records an earlier event and what entropy production requires.
---

# Can a reversible system remember the past?

## The double-delay experiment {#delay}

A lamp passes a ring of switches. Each switch either toggles the lamp or lets it pass unchanged. Mark every occasion when the lamp is off. After one turn the lamp encodes the parity of all the switches relative to the mark. After two turns the entire state returns. The record can persist even when it gives no preferred direction.

Take a finite reversible permutation with a time reversal. Start from a stationary distribution invariant under reversal and condition on **all** occurrences of a reversal-invariant mark $K$ of positive probability. After $k$ steps, the total variation distance between the ensemble and its reversal is

$$
A_k=1-\Pr(K_{2k}\mid K_0).
$$

Look back $k$ steps and the mark is certain. Look forward by the same amount and the detector sees the return frequency at twice the delay. At one full turn of the ring, $A_k=0$ even though a second turn predicts the mark with certainty. Selecting only first visits changes the ensemble. Mixing equal numbers of both orientations removes the asymmetry. [Derivation and controls](../../core/foundations/correlations-and-time#delay)

To compare independent records, first check whether the events fit a [common order](../../core/foundations/local-arrows#order). To explain a persistent preference, specify the preparation and how records are renewed. Reversible contacts preserve joint entropy while redistributing information between the record and the environment. [Entropy balance](../../core/foundations/renewal-and-entropy#entropy)

<a id="источник"></a>
<a id="доказательство-нестабильности"></a>

## 1. Source and stationary state

The state $I/7$ maximizes the entropy of a seven-level register. Choosing that register leaves the initial state of the Universe open.

Take only the seven Fano operators $K_\ell=\Pi_\ell/\sqrt3$ at a common rate $\gamma>0$, with a time-independent Hamiltonian. Every axis belongs to three lines and every pair to one. Thus $\sum_\ell K_\ell X K_\ell^\dagger$ leaves the diagonal fixed and multiplies each off-diagonal entry by $1/3$. The generator $\mathcal LX=-i[H,X]+\gamma(\sum_\ell K_\ell X K_\ell^\dagger-X)$ fixes $I/7$ in units with $\hbar=1$. Its Hilbert–Schmidt inner product satisfies

$$
\mathrm{Re}\langle X,\mathcal LX\rangle=-\frac{2\gamma}{3}\|X_{\mathrm{off}}\|_2^2\le0.
$$

Every mode with zero real part must therefore be diagonal. The commutator with a diagonal matrix has zero diagonal, so such a mode must commute with $H$. If the graph of nonzero off-diagonal entries of $H$ is connected, this forces all its diagonal entries to agree. Every traceless mode decays and every density matrix approaches $I/7$. For diagonal $H$ every population instead stays fixed. Adding [seven atomic operators at different rates](../quantum-mechanics/many-worlds) changes the decay coefficient.

<a id="самоусиление"></a>

A feedback term that vanishes at $I/7$ leaves this state stationary. A nonzero injection towards a different target can move it. The target and rate are additional inputs.

## 2. Entropy rate (T-271) {#t-271}

**[T under full rank and a differentiable trajectory].** For $S(\rho)=-\mathrm{Tr}(\rho\log\rho)$ and $\mathrm{Tr}\dot\rho=0$,

$$
\dot S=-\mathrm{Tr}(\dot\rho\log\rho).
$$

Natural logarithms give nats and base-two logarithms give bits. At the boundary a limiting derivative can be infinite.

For $\dot\rho=-i[H,\rho]+\mathcal D\rho+a(\sigma-\rho)$ with $a\ge0$, the commutator contributes zero since $[\rho,\log\rho]=0$. Unital dephasing cannot decrease entropy and leaves every diagonal state fixed, including ones with purity above $2/7$. The injection contributes $-a\mathrm{Tr}((\sigma-\rho)\log\rho)$. The target $I/7$ can increase entropy, while injection towards a more populated eigenstate can reduce it. At stationarity the sum vanishes. A measured purity alone does not determine any rate.

<a id="количественные-оценки"></a>

## 3. Physical cost of erasure (T-273 and T-276)

**[C under a physical erasure protocol].** For initially independent system and thermal reservoir and global unitary evolution, the Reeb–Wolf equality reads

$$
\beta Q=\Delta S+I(S':R')+D(\rho'_R\|\rho_R),
$$

where $\Delta S=S(\rho_S)-S(\rho'_S)$ is the entropy decrease, $Q$ the heat delivered to the reservoir and $\beta=1/(k_BT)$. Mutual information and relative entropy are nonnegative, giving $Q\ge k_BT\Delta S$. [Reeb–Wolf](https://arxiv.org/abs/1306.4352)

For repeated erasures satisfying those conditions at the same temperature, sum the bounds and divide by elapsed physical time. Mean power is bounded below by $k_BT$ times the mean entropy erased per second in nats, with an extra $\ln2$ for bits. Changing a simulation step cannot change this physical bound. Measuring the loss of a phase alone gives no erased entropy rate. [Test of record renewal](../../core/foundations/renewal-and-entropy#entropy)

<a id="направление-эволюции"></a>
<a id="почему-вообще-что-то-есть"></a>
<a id="эволюция-от-источника"></a>
<a id="космогенезис-неизбежность"></a>

## 4. What would select a cosmological history?

At $I/7$ compare two trials with the same Hamiltonian and dephasing. With no injection the state stays there. With constant $a>0$ and a different target $\sigma$ its initial velocity is $a(\sigma-I/7)$. A probe sensitive to that difference can distinguish the preparations of the apparatus. It cannot determine why the initial state was chosen.

A cosmological model would have to specify initial data, map the evolving state to energy density and pressure with units and predict an independent expansion or [volume measurement](../gravity/cosmological-constant#требования-полного-решения). [Evolution](../../core/dynamics/evolution) · [Vacuum energy](../../proofs/gap/lambda-budget)
