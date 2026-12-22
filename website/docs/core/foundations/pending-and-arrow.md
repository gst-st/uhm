---
title: Where does a pending action survive?
description: When future behaviour reveals a past request, how much memory reversible updates need and which direction of time an observer can detect.
---

You press the call button and let go. The lift is busy. If it picks you up later without a second press, where did the call live in the meantime?

Look at **what the system can still do at its next opportunity**. Compare two histories, one with a button press and one without. If the entire installation is now in the same state in both cases, the same continuation cannot elicit the correct response in both. A recording on your phone helps you. It can help the lift only if the lift has access to it.

## From opportunity to memory {#option}

[P] Consider one task before [first contact](./inevitable-contact#retention). Repeated pulses refer to the same request. There is no cancellation, service or reset yet. At each completed step a deterministic source reads a request bit and advertises readiness. Until contact it cannot see the partner's schedule. Simultaneous readiness counts as an opportunity to act. Whether a connection has a causal effect calls for a separate test.

Require two guarantees for all input streams. The source never advertises without a request. Once a request has occurred it will meet every partner that returns arbitrarily late. The partner may skip any finite prefix.

[T] Stop sending pulses after any history. The following are equivalent at every reachable state.

- There was a request in the past.
- The source will advertise at least once more on silent input.
- On silent input it can still meet every recurrent partner.

A single future offer certifies a past request by the first guarantee. For the converse, prepend complete absence up to the present to any future partner schedule. The second guarantee forces an encounter in the remaining part. With a complete table of $N$ states, simulating the first $N$ silent steps suffices. A state must then repeat.

Behaviour thus determines a unique distinction $D$ on reachable states satisfying

$$
D(x_0)=0,\qquad D(T_b x)=D(x)\lor b .
$$

This is a law for state classes. No dedicated register was assumed. Storage alone does not ensure delivery. A port might remember every request and never open. [Proof and finite decoder](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPending.lean).

## When the source generates its own request {#origin}

[T] Drop the ability to select inputs freely. Mark the edges that issue a request in the graph of allowed actions. A flag on a path records whether such an edge has occurred. The source has no access to that record.

The present reading determines whether a request occurred exactly when the sets of readings reached with and without a request are disjoint. If even the full states coincide, any extension that preserves both histories and distinguishes their outcomes needs at least two extra values over that state. One bit with the derived update suffices. Every original edge remains executable and every extended edge projects to an original one. This constructs a minimal refinement. A physical implementation still has to supply it. [Graph criterion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaStored.lean).

In autonomous dynamics $x_{k+1}=F(x_k)$ suppose the first request is issued on leaving $x_i$. The full state admits a particularly simple test.

$$
\bigl[\exists P\ \forall k,\ (P(x_k)\leftrightarrow i<k)\bigr]
\quad\iff\quad
\bigl[\forall j>i,\ x_j\ne x_i\bigr] .
$$

One predicate $P$ must work at every step $k$. If any earlier state recurs after the request, determinism replays the last step leading up to it. So it suffices to track **the state the request departed from**. The same shortcut works for a sensor when equal readings imply equal next readings. Otherwise compare both parts of the history in full.

[T] In the [joint realization](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPendingSource.lean) the source changes phase on successful self-application. In the example it issues a request on every other call starting with the second. The proofs cover all thirteen Actica conditions, injective naming, uniqueness of the anchor and agreement with certified production in Autogeny. In this protocol a refused call holds the state. The index counts successful calls. Under any self-reproduction certificate the organizational label is invariant along reproduction, so the label alone cannot date a request.

The same driver admits three outcomes. Without memory the full state returns to its initial value after two steps. A bit retains the request and merges two different predecessor states. An integer counter produces identical offers while the entire joint update has a two-sided inverse. Thus the axioms permit sources with and without memory, and with and without loss of the predecessor.

## When is the past lost? {#price}

[T] Allow arbitrarily many repetitions. After the first request, no word of waits and requests can restore the initial state of a sound, reliable device. If the repeated-write orbit is finite, two distinct states reached on that orbit give the same successor on the same input. Otherwise we could cancel the common steps of a collision one by one and obtain a forbidden return.

With a known limit of $n$ requests, reversible storage needs at least $n+1$ memory states including the blank. A counter modulo $n+1$ suffices. In this construction idle steps preserve the count. One more request wraps the counter to zero and it forgets the obligation once input ceases. For a single promised pulse a reversible toggle works. [Bounds, constructions and failure at overflow](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRequestCost.lean).

### How much of the past must the environment take up? {#environment}

[T] Let $M$ be the largest number of predecessors of one visible output on a nonempty finite set. Preparation allows the same $r\ge1$ initial environment states for every visible input. One use of the map can be implemented by a permutation of the whole device exactly when the environment size satisfies

$$
m\ge rM .
$$

Distinct predecessors of the same output need separate hidden labels. Numbering them inside each fibre gives a partial injection that extends to a permutation. When every initial environment state is allowed, only injective visible laws admit such an implementation. [Full proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaFibreCost.lean).

[T] Now **the same** reversible device must display one after each of $n$ successive writes, starting with either value of the visible bit. There is no fresh environment or intervening reset. The exact bound changes to

$$
m\ge (n+1)r .
$$

The visible-one region must hold $n$ groups of $r$ states arriving from zero after different numbers of writes, plus a group arriving from one after the last write. If two coincided, cancelling common steps would expose a zero where a one was required. To attain the bound for a positive number of writes, give each preparation its own chain

$$
(0,0)\to(1,0)\to(1,1)\to\cdots\to(1,n).
$$

Extend the chains to one permutation. Ten writes and two allowed preparations require exactly 22 hidden states. This counts environment symbols. It assigns no energy, heat or cost of replenishing blanks. [Proof for every horizon](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRepeatCost.lean).

## Which arrow of time can an instrument detect? {#arrow}

[T] Fix the allowed operations, including any available undo actions. Project each edge to a transition between readings. Along a traversed segment a mark can arise and persist under every continuation exactly when **there is no path back in the graph of readings**. Membership in the region reachable from the final reading is one such mark.

Consider a three-state chain ending at the third state. A lamp lights up only in the middle. Once it goes dark at the terminal state, return is impossible. The lamp alone cannot establish that. A dark lamp could light up at the beginning. The instrument has identified two different states.

With $C$ classes of mutual reachability in the graph of readings, one history admits at most $C-1$ strict advances. The rank counts the classes from which the current class is reachable. A simple chain attains the bound. [Proof and graph construction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaArrowCut.lean).

An order of composition of actions is already given. The criterion determines when this order leaves a persistent distinction in the present. Integer decrement exists mathematically. Allow it as an undo action and both the graph and the conclusion about direction change. The onset of physical motion, the choice of initial preparation and the thermodynamic arrow of the universe remain open.

Test a pending request by branching from the same state into service and cancellation. Observing only the service branch can conflate a stored request with a fixed future response. Which branches can actually be prepared is part of the evidence.

## What to test {#test}

[P] Specify the device boundary, actions and state budget in advance. Prepare the same phase with an empty and an already occupied memory. Repeat the request without service, then cease input. Compare late readiness, full state returns and returns of readings alone. If a reversible device exceeds the bound, check for a changing law, fresh environment states or hidden resets. A finite successful run cannot certify indefinite storage.

[Bennett](https://www.cs.princeton.edu/courses/archive/fall06/cos576/papers/bennett73.html) studied reversible computation with retained history. For a single application [Soeken and coauthors](https://arxiv.org/pdf/1408.3586#page=2) relate embedding size to the largest preimage. The key distinction here is between a one-shot embedding and repeated use of a single device.

Lean checks the general theorems. Verum independently checks [two reasoning steps](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/Pending.vr) and [finite models](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/PendingControls.vr), including all 256 tables for a bit write with two environment states applied twice. The [statement checks](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/work_contracts.py) include deliberately broken obligations. An [independent enumeration](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_arrow.py) compares predictions with small device executions.

[Why must a source keep an option open?](./retention-and-entropy) The demand for continued operation yields a sharp volume bound and a test of what can select a thermodynamic direction.
