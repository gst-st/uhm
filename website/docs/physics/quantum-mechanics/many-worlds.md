---
sidebar_position: 3
title: "Many-Worlds (Everett–Deutsch) and UHM"
description: "Relative states, quantum measurements and what a seven-level open-system model can test."
---

# Many-Worlds (Everett–Deutsch) and UHM

A joint quantum state can correlate an apparatus record with a system state. Everett interprets the states relative to different records as branches. The experimental question is which statistics a supplied dynamical model assigns to the records and to a later interference measurement.

## States and branches

The reduced state $\Gamma=I_2/2$ can be prepared with equal weights in the $Z$ basis or in the $X$ basis. It is also the marginal of a pure Bell state. Thus $\Gamma$ alone leaves its preparation ensemble undetermined. An apparatus can carry a record of one particular preparation. Joint measurements on that apparatus and system can distinguish preparations with identical marginals. Whether such records constitute worlds is a further interpretation.

## Which basis and which probabilities?

A quantum apparatus selects a measurement basis through its coupling. In the UHM dephasing example the seven rank-one projectors and Fano-line projectors are supplied in one frame. Computing their common fixed algebra recovers the input pointer rays. Conjugating the entire apparatus gives an equally valid rotated example. The automorphism group of the chosen octonion algebra and the names of its axes provide no physical reference frame. In particular a general $G_2$ rotation mixes these axes. [Measurement basis](/docs/physics/quantum-mechanics/measurement#6-предпочтительный-базис) · [Algebraic rigidity](/docs/proofs/categorical/uniqueness-theorem#g2-ригидность) · [Axis labels](/docs/proofs/minimality/theorem-minimality-7)

Deutsch’s decision-theoretic argument considers preferences in quantum games. The UHM calculation uses a different input, the Born state–effect pairing. Choosing the Bures metric gives a distance on the supplied state space. Its finite-dimensional topology cannot select an instrument or turn a trace into an outcome frequency. [Born pairing](/docs/physics/quantum-mechanics/measurement#3-правило-борна) · [Metric selection criterion](/docs/proofs/categorical/cohesive-closure#53-closing-the-last-open-question-why-bures-t-187)

## Relative clock readings and quantum circuits

In a Page–Wootters model, conditioning a joint state on a clock reading gives a relative state of the other subsystem. A seven-position clock yields at most seven labelled conditionals with positive-probability readings. The clock factor, measurement and Hamiltonian constraint are assumptions. A count of clock readings cannot count alternative outcomes of an unrelated measurement. [Clock constraint](/docs/core/foundations/axiom-omega#pw-constraint) · [Emergent time](/docs/proofs/dynamics/emergent-time)

To compare two records, measure the apparatus as well as the system. Prepare either a coherent Bell state $(|00\rangle+|11\rangle)/\sqrt2$ or the equal mixture of $|00\rangle$ and $|11\rangle$. The $Z$ outcomes agree in every trial for both preparations. In the $X$ basis the coherent pair always agrees and the mixture agrees half the time. Discard either register and this test becomes impossible. [Loss of records](./measurement#quantum-darwinism-fiber)

## What an interference experiment could test

At equal per-channel rate $\gamma/7$, the specified seven atomic projectors and seven line operators $\Pi_\ell/\sqrt3$ give $5\gamma/21$ decay for an off-diagonal entry. For a pair of axes the atomic operators distinguish it twice and four lines separate the pair. The total squared difference is $2+4/3$, multiplied by $\gamma/14$. The calculation uses a selected generator. It does not establish that a cell has such a coupling, that $\gamma>0$ in isolation, or that centre-of-mass fringe contrast measures this matrix element. [Dissipator](/docs/core/operators/lindblad-operators#полнота-триадной-декомпозиции) · [Spectrum](/docs/core/foundations/axiom-omega#теорема-kappa-bootstrap-bound)

A discriminating experiment would need preparations with a specified coherent pair, independent calibration of $\gamma$, a visibility readout and a bound on environmental decoherence. Loss of contrast in a subsystem is compatible with unitary evolution of a larger system. The proposed regeneration term further requires a feedback resource. [Regeneration model](/docs/core/dynamics/evolution#объединённая-теорема-r) · [Operational cost](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/feedback.md)

[Seven-level quantum model](/docs/physics/quantum-mechanics/qm-reduction) ·
[Emergent time](/docs/proofs/dynamics/emergent-time) ·
[Consciousness theories compared](/docs/consciousness/comparative/consciousness-theories)
