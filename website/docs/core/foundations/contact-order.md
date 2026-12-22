---
title: Where links, costs and order come from
description: A contact experiment separates the price of a change, the stock it ties up temporarily and the memory that allows two participants to alternate.
---

One place is occupied. A second participant needs it. The first must leave before the second can enter. Now lend them a spare place. The same transfer can happen in either order. What, exactly, made the first order compulsory?

The example separates three questions. Can one request change the response to another? Does that change how much the system retains? Who goes next when both are free to act? There is an independent test for each.

## What a complete pass hides {#pass}

[T] On 3 labelled positions consider a transfer $(a,b,c)\mapsto(b,c,a)$. Exactly 3 shortest programs of pairwise exchanges implement it.

| First exchange | Second exchange | After one step from 100 |
| --- | --- | --- |
| 1 ↔ 2 | 2 ↔ 3 | 010 |
| 2 ↔ 3 | 1 ↔ 3 | 100 |
| 1 ↔ 3 | 1 ↔ 2 | 001 |

Every complete pass agrees on every input, however often it is repeated. One intermediate snapshot separates all three. [Proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPassAmbiguity.lean). We therefore specify what can be observed during a contact.

## How to measure a contact {#row}

[T] A probe changes one binary request. The register counts interchangeable units. For each input $n$ the device refuses or returns a definite remainder. Test the following law. If a trial succeeds, adding $k$ spare units to the input adds exactly $k$ to its output. For every row with at least one success this law is equivalent to the following [response](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactRow.lean).

$$
 n<m \Rightarrow \text{stop},\qquad n\ge m \Rightarrow r+n-m.
$$

The least successful input $m$ and its remainder $r$ are unique. The net cost is $g=m-r$. The deposit $d=\min(m,r)$ must be on hand and comes back. A device that refuses every input has no such finite pair.

Suppose the device returns all its input but requires one unit as a deposit. Observing only successful net flows would make it look exactly like a free operation. The refusal at zero distinguishes them.

## When a state energy exists {#field}

[T] Test every single toggle in every configuration of finitely many requests. Write $x^i$ for the result of toggling $i$ and $g_i(x)$ for its cost. A single function $E$ accounts for the cost by $g_i(x)=E(x^i)-E(x)$ exactly when the following tests pass everywhere.

$$
 g_i(x)+g_i(x^i)=0,\qquad
 g_i(x)+g_j(x^i)=g_j(x)+g_i(x^j).
$$

The [construction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactField.lean) clears the occupied positions in any fixed order and takes the negative of the net cost. Every other solution differs by a constant. A failed square rules out this state description. A missing edge leaves a test unavailable. For example, delete opposite corners from a 3-cube. A hexagon remains with no squares to test.

A change of cost reveals an effective energetic link. Its strength depends on the background.

$$
 J_{ij}(x)=g_j(x^i)-g_j(x)=g_i(x^j)-g_i(x).
$$

Split the requests into two groups. Their energies add independently exactly when every cross-group $J_{ij}$ vanishes in **every** background. The complete reply tables separate exactly when the deposits also ignore every toggle across the split. [Cut theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactCut.lean). A shared external register can still couple the running of two otherwise independent devices.

## Which order is compulsory? {#order}

[T] The least opening stock for two successive changes follows from composing their replies.

$$
 M_{ij}(x)=\max\{m_i(x),\ g_i(x)+m_j(x^i)\}.
$$

For 2 distinct requests tried once each, the order $i,j$ is the only successful one at stock $n$ exactly when $M_{ij}(x)\le n<M_{ji}(x)$. The final costs may agree. Two reversible devices can even have zero costs everywhere and enforce opposite orders by deposits alone.

For arbitrary detours the total $B=E(x)+n$ stays constant. At any reached state $z$ a move is available exactly when

$$
 \max\{E(z),E(z^i)\}+d_i(z)\le B.
$$

A target is unreachable iff some set containing the start and omitting the target is closed under these moves. Apply that test after a proposed first step to rule out every continuation. With exact reversal of each reply, any enabled first step can begin a successful path to a reachable target. It can always be undone. [Proof for all finite histories](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactOrder.lean).

## How a link forms without a pair force {#host}

[T] Give each of 2 requests a nonempty list of eligible places. Each active request needs one place. A place can serve only one request at a time. Reassignment is permitted. Borrow one external unit for every request that cannot be placed locally, minimizing the number borrowed. Keep the sum of borrowed and free units fixed. These assumptions completely determine the [contact replies](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactHosts.lean).

**The two requests interact energetically exactly when the same single place is their only option.** Any other pair of nonempty lists allows a distinct assignment. Even overlapping lists can give zero coupling. With a single common place and no free unit, transfer between owners must start with release. One spare unit removes that necessity.

In a pool of $k$ interchangeable places and $q$ demands, full use of available places gives $e(q)=\max(0,q-k)$ outstanding loans. The change in the cost of the next request is one unit exactly at the [last vacancy](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactSupply.lean).

$$
 e(q+2)-2e(q+1)+e(q)=
 \begin{cases}1 & q+1=k,\\0 & q+1\ne k.\end{cases}
$$

Take the [memory experiment](./bond-genesis#energy) with the same rule on each half and no sharing of hosts between halves. For one place per half, the gap is $+1$. Preparing a blank from three stable patches increases the number of outstanding loans by at least one. If a single borrowed unit can instead serve all positive demands together, $e(q)=\min(1,q)$ and the gap is $-1$. Two independent local places give zero. In each case, a successful change transfers units between the register and the commitments of the device. [Proof and controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactCarrier.lean).

## Why alternation needs a record {#mark}

[T] Take the contested place with no spare. Observe only actual changes of one request. The possible transitions are

$$
 A\longleftrightarrow \varnothing \longleftrightarrow B.
$$

An occupied place must first be released. At the empty state a deterministic rule using just the visible state always picks the same next owner. Such a rule cannot respect exchange of the owners. To see both different successors under a single autonomous deterministic law requires at least 2 internal states that look empty.

Retain one bit on release. With 2 occupied and 2 empty states, let exchanging owners also exchange the empty marks. **Every deterministic law respecting this symmetry and making one legal change at each step has exactly one of two return maps.** After 2 changes it always restores the initial state, or always exchanges the marks and the owners. The second law alternates forever. Keeping the last owner's mark on release and reversing it on acquisition realizes the second law. [Classification and realization](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaHostAlternation.lean).

The thirteen actic axioms and a certified update preserving external stock admit a fixed source, fixed priority and alternation. Requiring a change excludes the fixed source. The remaining assumptions specify what can force a step and what can retain the distinction. They leave open why a physical medium realizes this particular occupancy law, keeps the mark and continues to change.

When can two actions run together, and when do they first activate a third? A [four-preparation experiment](./joint-actions#activation) separates the effects.

Record both the maximum stock held during each exchange and the stock left at its end. Two orders can have identical final balances but different peaks. A supply between the peaks admits only one order even when neither order consumes anything over a full cycle.

## A distinguishing experiment {#checks}

[P] Prepare both single-owner states. Vary the spare stock independently. Measure each refusal and every returned unit, including reverse operations. The exclusive model predicts a one-unit surcharge for simultaneous occupancy. A pure deposit predicts full refund even when the order is forced. A shared service predicts that the second activation draws nothing after the first paid one unit. Then compare empty states reached after different owners. In the deterministic protocol a change of successor falsifies a description by visible occupancy alone. An external clock or a controller would also store information, so include their state in the test.

The unit here is a counted resource. To express the gap as physical energy one must independently calibrate the work of transferring a unit and account for reassignment, control and loss. The example supplies no absolute energy scale or universal law of matter.

[Independent tests](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_contact_field.py) compare graph integration, direct assignment and exhaustive reachability with the predictions. Verum checks [two general proof steps](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ContactField.vr) and [three finite controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ContactFieldControls.vr) with [independent statements and mutations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/work_contracts.py). The general proofs are in Lean. A related 4-cycle criterion for exact potentials appears in [Monderer and Shapley, Theorem 2.8](https://people.csail.mit.edu/jrennie/trg/papers/monderer-potential-96.pdf#page=8). Here each transition can also fail for lack of stock.
