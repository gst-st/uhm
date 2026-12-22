---
title: When does a possibility become an event?
description: How to predict a shared outcome across competing histories, test for pair production and distinguish charge from available work.
---

Two slots are empty. We have seen what this device does to occupied slots. Can we predict that it will produce two different marks without knowing which will appear on the left? What guarantees the contact will fire in the first place?

**An outcome can be compulsory even when every individual way of achieving it is optional.** What sets the process in motion is a separate question. We can locate the exact step that needs additional evidence.

## What rules out an empty history? {#completion}

[T] A [stationary source](./past-and-work#anchor) satisfies all 13 Actica conditions. Its activation changes another state, yet every command fixes its own initial state. In Autogeny a reproduction certificate specifies sufficient resources for each step. Exhibiting that number does not supply the resources. This counterexample rules out an unconditional deduction of a first physical event from these conditions.

Consider an operational model of a history. Prerequisites partially order the events. Some pairs are incompatible. A history contains every prerequisite of its events and is free of conflict. This account of causality draws on [Winskel's event structures](https://www.cl.cam.ac.uk/~gw104/mfps13-probstrats.pdf#page=3). Our inventory can also include candidates whose own past contains a conflict. We filter these out before comparing possibilities.

[T] The empty history is always consistent. Call a history complete if no strictly larger consistent history contains it. For consistent histories in a finite decidable model the following conditions are equivalent.

- The history is complete.
- No single event with all its strict prerequisites in place can be added.

If even one event is possible, each such complete history contains at least one initial event. There may be several. On an infinite chain where every link has a predecessor, even a nonempty complete history can lack a first event. [Proofs and counterexamples](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOccasion.lean).

[P] Treating the physically realized history as complete needs independent justification. A recording can stop while extensions remain possible. Completeness sets no deadline.

## What can a source learn by applying its own rule? {#reports}

Let $P$ consist of events with a consistent past, including the event itself. Write $e\perp f$ when the union of their pasts contains a conflict. Given a report $A$, retain all possibilities compatible with each viable entry.

$$
T(A)=\{e\in P\mid\forall f\in A\cap P,\ \neg(e\perp f)\}.
$$

This is a symmetric instance of the [derivation operators of formal concept analysis](https://iccl.inf.tu-dresden.de/w/images/4/49/IntroFCA-RW2019.pdf#page=2). A report may list mutually exclusive options. They cannot belong to a single history.

[T] For every report, $T^3(A)=T(A)$. Fixed reports are precisely the complete histories. For a consistent partial record $H$ in the finite decidable model, the second check gives exactly what happens in **every** completion.

$$
T^2(H)=\bigcap_{\substack{K\supseteq H\\K\ \mathrm{maximal}}} K.
$$

Starting from an empty record, the first pass returns every possibility. The second keeps what they share across completions. Further passes alternate between these two answers. They agree exactly when no two possible events conflict. [Derivation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPossibility.lean).

[T] In an [executable realization](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReport.lean) the source applies itself to its own record. The mask operation satisfies the Actica conditions. The organization reproduced in Autogeny preserves the intersection of the two phases. A call at zero resources fails. Supplying one unit runs one check. The particular checking operation and the supply of that unit are explicit model choices.

## What can a detector predict without resolving paths? {#detector}

A detector fires on any event in a set $G$. A pair detector might ignore orientation. Write $\mathcal C_H$ for consistent extensions of a record and $\mathcal M_H$ for complete extensions. Records here are finite and decidable, with a consistent initial record.

[T] The exact [detection criterion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactOrigin.lean) is

$$
(\forall K\in\mathcal M_H,\ K\cap G\ne\varnothing)
\quad\Longleftrightarrow\quad
(\forall A\in\mathcal C_H,\ T(A)\cap G\ne\varnothing).
$$

No consistent record can block all ways of producing the signal at once. One direction of the proof extends a partial record to a complete history. The other uses the fixed point property of that history.

For example, the competing orientations $ab$ and $ba$ have no event in common. Each complete history contains exactly one of them. A detector accepting either orientation must register a pair. Looking only for a shared microscopic trajectory would lose this prediction.

## How many marks can appear? {#packet}

[T] Start with any finite nonempty alphabet of marks. The allowed bijective relabellings can send any kind to any other. Relabelling the input relabels the output. Assume that a blank input determines at least the output composition uniquely. After deleting vacancies, every kind occurs equally often. The blank input stays fixed under each relabelling, so each count equals the count of its image.

There is an independent way to establish nonemptiness. Suppose a nonempty sample is absorbed into vacancy and no other input composition has this output. A blank input then cannot return vacancy. Injectivity at this one fibre suffices.

With $k$ kinds and $r$ copies of each, the number of occupied slots and the total integer reading are

$$
N=rk,\qquad Q=r\sum_{i=1}^{k} q_i.
$$

With just two slots, at least two kinds and nonempty output, there must be exactly one of each of two kinds. Three interchangeable kinds preclude such a two-slot response. Assigning different marks deterministically to labelled wires is also impossible if wire exchange preserves the input and the rule. [Proof for arbitrary alphabets](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMultiplet.lean).

## Where does the sign come from? {#charge}

Use vacancy $v$ as zero. Even the signs of the other two readings are unknown. Consider a deterministic injective contact law $F$ on the six unordered pairs, commuting with the exchange of mark names. Measure three responses and hold back the blank input.

$$
F(ab)=vv,\qquad F(va)=va,\qquad F(aa)=aa.
$$

[T] The first test alone predicts $F(vv)=ab$. Only two compositions stay fixed under relabelling and one output is already taken. The three tests together determine the entire table. Distinguishing it from every rival requires at least one input from each block $\{vv,ab\}$, $\{va,vb\}$, $\{aa,bb\}$. Omit any block and a different reversible table agrees everywhere else.

[T] Among laws passing the first test, only this table admits a nonzero additive integer reading conserved at every contact. The full family is

$$
q(v)=0,\qquad q(a)=s,\qquad q(b)=-s,\qquad s\in\mathbb Z.
$$

Absorption of the mixed pair forces cancellation. For a nonzero unit the four remaining levels are distinct and each must stay in place. The zero reading is always allowed. Requiring nonnegative values leaves only zero. [Classification and minimality of the experiment](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaNeutral.lean).

[T] Also allow neighbouring slots to exchange places and admit both output orders. On any finite chain, two records communicate exactly when they have the same length and the same difference in mark counts. From a blank string of that length precisely the strings with zero difference are reachable. The proof reduces each record to a residue of one kind by absorbing pairs, then reverses one path. [Proof for chains](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPairWord.lean).

A useful control is to exchange the order of the two products. An additive charge has to survive this exchange. A signal that changes sign on reversal can detect the order of release even when both products have zero net charge.

## Did we produce a pair or release a reserve? {#experiment}

[P] Before the experiment fix the system boundary, distinguishable inputs and outputs, permitted exchanges, observation interval and how refusals will be recorded. Test repeatability, injectivity and symmetry by independent calibration. If these are only assumed, the prediction is conditional. Three tests identify the rule within the chosen class. They do not establish membership in that class.

Test the blank input separately. A completed contact should produce a mixed pair. Another composition falsifies the joint calibration and assumptions. No contact during the interval tests the activation hypothesis. Record a refusal separately from a successful return of vacancy. To test transport, separate the marks and measure both sides together with their surroundings.

A subsystem can acquire a nonzero charge. The closed chain retains zero total. If initial charge means a reserve for starting the device, measure it through a [separate balance of work](./available-work#work). A transition between two zero-sum states does not pay for itself by virtue of that equality. Neither the magnitude of electric charge nor the energy of a first cosmic event follows.

Lean checks the general theorems. Verum separately checks [two structural deductions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/Actuality.vr) and [finite models](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ActualityControls.vr) with [negative controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/work_contracts.py). An [independent enumeration](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_actuality.py) compares the definitions on small causal orders, response tables and chains.

[What makes an encounter inevitable?](./inevitable-contact) How two active parts can miss every encounter and when a single bit of memory suffices.
