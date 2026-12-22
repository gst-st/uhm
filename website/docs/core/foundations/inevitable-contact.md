---
title: What makes an encounter inevitable?
description: Why two continuously active sources might never meet, when a single bit of memory matters and how to test the first effect of a connection.
---

Two devices are ready to exchange a signal every other step. One opens on even steps, the other on odd steps. Both keep running. Separate trials show that the connection can carry a signal in either direction. Yet the devices can run together forever without exchanging one.

What changes if the first device can remember a single request and keep its port open? One more visit from its partner after the request will suffice. Here **memory changes whether an encounter can be guaranteed at all**.

## What counts as a first physical event? {#meaning}

Executing an action, changing local state and influencing another component are distinct observations. Even continuous execution and continuous local change leave the third question open.

[T] Actica admits a [source with a stationary anchor](./past-and-work#anchor). In Autogeny a reproduction certificate specifies sufficient resources for each valid self-call. It says nothing about their delivery. Assuming that a new copy has already been produced would build an actual occurrence into the premises of an argument about the first event.

[P] To test the **effect of a connection**, compare the full states of two identically prepared systems. The disconnected trial follows the independently calibrated law $B(x,y)=(f(x),g(y))$. The connected trial follows $D$. Everything except the connection under test, including resource delivery, must be held fixed. The comparison requires a physically meaningful intervention. A hidden change in operating conditions during disconnection can also produce a discrepancy.

[T] Write $z$ for the preparation. Transition $n+1$ first distinguishes the two histories exactly when $n$ is the first index at which

$$
D(B^n z)\ne B(B^n z).
$$

The inputs coincide up to the first discrepancy. This permits a prediction of the first effect from the disconnected trajectory. Once the trajectories diverge, the substitution loses its justification. [Proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactTest.lean).

In the [Actica and Autogeny realization](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaIssuedContact.lean) each successful grant permits one application of the current state to itself. With zero resources the operation returns a refusal and an explicit holding rule preserves the state. A refusal remains distinguishable from a successful call returning the same state. The full log shows a discrepancy exactly when a first distinguishing row exists and the number of funded calls exceeds its index. A later merger cannot erase the earlier record.

## How can two moving parts miss every encounter? {#moving}

[T] Each side has a readiness phase and a mark. Both phases flip at every step. If both sides are ready before a step, their marks flip together as well. Disconnection disables only that second operation.

The law is reversible. Both sides change on every step. The parity of the two marks is preserved. Each side becomes ready arbitrarily late. Preparing the partner in a different phase while keeping the observed side ready changes the observed output.

| Initial phases | First discrepancy from the disconnected trial |
| --- | --- |
| Both ready | Call 1 |
| Both closed | Call 2 |
| Only one ready | Never |

In the [verified model](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMovingSilence.lean) every call is funded, the full state is observable, all 13 Actica conditions hold and the Autogeny certificate preserves a nonconstant organization. The two realizations agree after any number of calls. The contact law is explicit. This example refutes necessity of contact even under those stronger conditions.

## Predicting an encounter from separate motions {#phases}

[T] In a finite autonomous system the disconnected parts eventually revisit states. After a common transient of length $s$, write $p,q>0$ for the periods. Any confirmed returns of the full local states suffice. Repeated readings of a partial sensor alone are insufficient.

Check the first $s$ transitions directly. Then build a table of phase pairs indexed from zero. Mark each row where the connection changes the output. A row with phases $i,j$ is visited on the joint trajectory exactly when

$$
i\equiv j\pmod{\gcd(p,q)}.
$$

If any marked row satisfies this test, the first effect occurs no later than call

$$
s+\operatorname{lcm}(p,q).
$$

With coprime periods every pair is accessible. A common divisor can exclude entire classes of pairs. With periods 4 and 6, for instance, phases 1 and 2 never meet, whereas 1 and 3 meet at index 9 after the transient.

The arithmetic is the [generalized Chinese remainder theorem](https://www.math.cmu.edu/~cnewstea/teaching/old/teaching/15-151-N17/infdesc.pdf#page=158). Our [proof for recurrent sources](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRendezvous.lean) also derives a period of the answer to the encounter question as the starting offset varies. Testing one delay in each residue class of the common divisor covers every possible delay of the second side.

## Why does a potential action need memory? {#retention}

Now the partner may vary its rhythm arbitrarily. Until the first effect, readiness on both sides is described by binary streams $a,b$ indexed by completed calls. The contact under test fires exactly when both sides are ready. This response rule must be calibrated independently on the disconnected trajectory.

[T] For each start $i$, specify a finite window $W_i$ containing the start itself. The partner must be ready at least once in every window. Write $\mathcal B$ for the set of all such partners. Then

$$
\bigl(\forall b\in\mathcal B,\ \exists t,\ a(t)=b(t)=1\bigr)
\quad\Longleftrightarrow\quad
\exists i\ \forall j\in W_i,\ a(j)=1.
$$

One fully covered window suffices. To see why it is necessary, try to evade every encounter. If every window has a gap, a partner opening whenever the first side closes will meet all obligations. The argument allows windows of different lengths.

**What if there is no deadline for returning?** Require only that the partner be ready arbitrarily late. For an autonomous finite-state source, an encounter with every such partner is guaranteed exactly when the port eventually stays ready. Any gap in the repeating part offers a partner infinitely many chances to evade contact.

For a finite system with an injective update, the condition is stricter still. The port must be ready from the beginning and throughout the orbit. A single absence of readiness will recur.

## How little memory suffices? {#bit}

[T] Consider a causal device with an external input. Require that it never report readiness without a request and that even a single request secure an encounter with any returning partner. Its memory states immediately after a request and after silence must differ. Otherwise feed zeros thereafter and delay the partner by one step.

One bit suffices. Start at zero. A request opens the port immediately and keeps it open. [Criteria and memory lower bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReadiness.lean). This register merges the two previous states on receipt of a request. Writing costs, resetting after contact and restoring reversibility of the whole apparatus require separate accounting.

## Removing the shared clock {#asynchronous}

[T] Let a step be a completed action of one port. The full state includes every constraint on future actions. Specify in advance which ports must act arbitrarily late. This excludes indefinite starvation of the designated ports without bounding the gaps between calls.

For a finite table perform two checks.

1. Across all transitions there is a reachable closed walk of positive length covering each required port.
2. Restrict to transitions with no effect. No such walk is reachable by an effect-free path.

Together these conditions say exactly that an admissible infinite execution exists and every such execution contains an effect. The first check prevents a stopped system from passing. The second rules out eternal evasion by working ports.

It suffices to test $N$ successive nonempty blocks, each covering all required ports, where $N$ is the number of states. Some state must repeat at the block boundaries. This bounds the witness search. It sets no deadline in seconds. A related method appears in [Büchi automaton checking](https://www.cs.cmu.edu/~15414/lectures/19-buchi.pdf#page=9). Lean verifies an [executable decision procedure](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaFairContact.lean) for complete tables of actions and effects.

A bound on each participant's waiting time between activations need not bound the wait for contact. On alternating slots both gaps are two, yet the active sets are disjoint. A persistent mark changes the criterion by allowing the second participant to arrive after the first has left.

## A distinguishing experiment {#trial}

[P] First test whether changing the partner can change a reading at all. Prepare each local state with different partner states and follow every pair without intermediate resets. Then check whether the sensitive states are visited during free evolution. Finally repeat with request retention, recording supply, refusals, register state and the first measurable effect separately.

[T] Under a full crossing of preparations and a fixed deterministic law, the required depth has a sharp bound. With $N$ local states and at least $r$ distinguishable initial readings, $N-r+1$ steps suffice to detect any possible influence on that reading. For two readings even a reversible law attains the bound. This does not bound the number of preparations. One fixed pair can show an arbitrarily long delay. [Proof and limiting cases](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCrossing.lean).

If contact fails despite sustained readiness throughout a required window, at least one of the tested assumptions fails. A register cannot generate a missing first request. Why a primary action is physically performed at all and what supplies the first call remain open.

Verum checks [two comparison steps](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/FirstContact.vr), [memory separation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/Readiness.vr), [phases and grants](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ContactControls.vr) and [windows](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ReadinessControls.vr). The [statement checks](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/work_contracts.py) include deliberate errors. An [independent enumeration](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_contact.py) compares predictions with executions of small systems.

[What survives until contact?](./pending-and-arrow) The behaviour of a reliable source determines a memory law and a precise limit on reversible rewrites without a reset.
