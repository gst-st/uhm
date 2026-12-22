---
title: Where the first control bit comes from
description: When one mark must change the fate of another, how the order of two actions writes a bit, and how to test for control without knowing the constraint.
---

Two marks move along separate tracks. Each can reach its destination on its own. The destinations share a single place. Whoever gets there first determines whether the other can move. What would a controller have to read? The occupancy of a place the second move never touches.

Here a **control bit** means one binary difference outside a pair that switches its response between transfer and rest, with every other input fixed. “First” refers to the smallest intervention that changes the response. A separate question is when such a difference first matters during a run.

## Can motion alone force control? {#start}

[T] Write four positions in order $a,b,c,d$. One source exchanges $a,d$ at every step. Another performs the same exchange only while $b$ is occupied. Both realize the thirteen actic axioms, injectivity A5 and certified reproduction in Autogeny, with the same conserved count. From the same anchor, diagonal self-application and the certified update both give the entire history

$$
1100\longleftrightarrow0101\longleftrightarrow1100\longleftrightarrow\cdots
$$

Move the mark from $b$ to $c$. In $1010$ the endpoints are unchanged. One source gives $0011$, the other stays put. Even an infinite, fully observed moving history can miss the distinction. The [two realizations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaControlWitness.lean) refute the unconditional necessity of contextual exchange under these premises. They concern the observable update. [How to test a response with two probes](./joint-actions#activation).

## When one bit is unavoidable {#condition}

Specify a finite connected graph of possible exchanges. The state $x$ assigns a mark or a vacancy to each site. The source admits a set $K$ of arrangements. Every isolated mark is allowed, and removing marks from an allowed arrangement is safe. A command on each edge must keep the state admissible. Its only options are to exchange the endpoints or to wait. It must move an isolated mark in either direction. These are additional operational premises.

[T] **Every such implementation needs context exactly when two arrangements with the same number of marks differ in admissibility.** With $|x|$ counting marks this condition reads

$$
\exists x,y\quad |x|=|y|,\qquad x\in K,\qquad y\notin K.
$$

Ignore the constraint for a moment. Edge exchanges can connect these arrangements. Along a path one can exchange its two ends and restore the interior. Composing such exchanges moves every surplus mark into a vacancy. The first forbidden step on this free route gives a pair that must wait. If admissibility depends only on count, every unconditional exchange is safe. [Network proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaControlNetwork.lean).

Now strip away the surroundings of that pair one mark at a time. All inputs remain legal. Eventually the isolated mark must move. At one step, removing a single outside mark $k$ switches the response. Put it back. It stays in place while both endpoints change their answer. Two inputs differing at one site give outputs differing at exactly three. This [single-site witness](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaControlBit.lean) survives even if commands sometimes decline a legal exchange. Different backgrounds can give different witnesses.

Where does the set of admissible arrangements come from? [One common history](./common-history#comparison) can impose a restriction even when every request is individually feasible.

## How order writes a bit {#order}

For the next construction fix a further rule. Perform each attempted action whenever its result is admissible, otherwise wait. Test admissibility after each individual attempt. For a reversible exchange this rule is itself reversible.

[T] Let $A$ exchange the endpoints and $B$ toggle the outside mark. Before the checks the two orders give the same result. At a switch the four possibilities satisfy

$$
x,\,Ax,\,Bx\in K,\qquad ABx=BAx\notin K.
$$

Try both actions once. Starting with the exchange leaves $Ax$. Starting with the other action leaves $Bx$. Further attempts by the losing action leave the record intact for arbitrarily many steps. Repeating the winning action undoes the record. The [order theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaControlOrder.lean) supplies a way to write and keep a difference. It leaves open which attempt actually comes first.

## A three-step signature {#cycle}

[T] Repeat the same round, first $A$ then $B$. For any two commuting involutions checked separately this way, the only possible periods are one, two and three. A three-cycle exists exactly when one of the four corners of some square of actions is forbidden and the other three are allowed. From the corner opposite the forbidden one the round gives $x\to Ax\to Bx\to x$. [Classification](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaControlCycle.lean).

There is no need to create a mark to toggle $k$. Provide one extra place whose occupancy does not affect admissibility. Exchange its contents with $k$ and count it in the balance. For example, exchange $a,b$ then $d,c$ and forbid simultaneous occupancy of $b,c$. With two marks the successive ends of rounds are

$$
1001\to0101\to1010\to1001.
$$

Remove this single restriction and the same start gives $1001\leftrightarrow0110$. With the [counted reserve](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaControlStock.lean), existence of a three-cycle for some edge and outside site is equivalent to the equal-count criterion above. [Actica and Autogeny](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaControlSource.lean) realize the same fixed round at every step, preserving the total. The reserve is supplied explicitly. Its physical energy has not been derived.

## Why passing on a distinction forces control {#copy}

[T] Separate a parent, a receiver and the rest of a finite binary system. Both meanings must be preparable, with everything outside the parent in the same initial state. Run the same deterministic program for each preparation. Require the parent to retain its meaning and the receiver to distinguish the two outputs. The program must work for every representative of each meaning. Both codes are free.

Choose two parent records with different meanings at the smallest Hamming distance $d$. After copying, the parent records still differ in at least $d$ places, even if recoded. The receiver contributes at least one further difference. Initially the whole distance was $d$. Thus some command in this very program must be the first to increase the distance between these runs.

When each command preserves the count, expansion means that some common output marks have been lost from the intersection. Connect the two inputs through their intersection by removing and adding one mark at a time. Under the removal assumption all these inputs are legal. On at least one ascending step adding a mark turns some output off. This [local certificate](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRetainedCopy.lean) can lie outside the prepared classes. The extra intermediate configurations used to find it need not occur during either run.

For exchanges that execute whenever admissible this first increase requires an edge with a forbidden transfer somewhere in its domain. Conversely the switch already keeps the outside bit and writes a readable difference at one endpoint. Under the network premises, **the equal-count criterion is equivalent to the possibility of retained copying for some partition, codes and common initial surroundings**. The receiver may initially contain a mark. [Proof in both directions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaControlCopy.lean).

## A new record on an empty receiver {#birth}

[T] For the birth criterion of Autogeny give the parent and receiver two positions each. A single mark on one of them encodes zero or one. The receiver starts empty. Spend one unit of supplied stock to write a one at the receiver, then try to swap its two positions. Occupying the position for one at the parent and the position for zero at the receiver simultaneously requires two distinct places. Each has its own nonempty list of eligible places.

The same protocol copies both values exactly when both lists reduce to the same single place. With parent zero the transfer succeeds. With parent one the occupied place blocks the transfer and leaves the receiver at one. If two distinct places can be assigned, the protocol always writes zero. A test on zero alone would certify birth even there. This is a criterion for [this device](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaControlBirth.lean). The balance counts marks, including the one supplied. It says nothing about the work required to supply them.

An order-dependent endpoint can still be unreadable. If every admissible continuation gives the same report after both orders, the endpoints represent one [operational state](/docs/core/foundations/operational-processes). A control bit requires a continuation that uses the difference.

## An experiment fixed before seeing the constraint {#checks}

[T] Under the rule that performs every admissible exchange, a [single finite sequence](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaControlSurvey.lean) chosen from the connected graph alone works for **all** admissibility sets and **all** legal starts. It restores the starting state and encounters a refused transfer exactly when some forbidden arrangement has the starting count. This test for a refusal needs neither the removal assumption nor isolated-mark calibration. Those assumptions enter the deduction of a control bit.

[P] [Enumerate the states](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMotionHorizon.lean). For each ordered pair of equal count append a free route followed by its reverse. Finally append the reverse of the entire sequence. Observe after every attempt. Until the first refusal the actual path agrees with the free path. If a forbidden target exists at this count, reaching it on the free path forces a refusal by then. Reverse replay restores the start because every checked step undoes itself. Looking only at the final state discards the evidence. The construction is exhaustive. It neither guarantees a short test nor forces an autonomous source to run it.

[T] The converse gives a lower bound for a test designed without knowing the constraint. Fix the start and a stock of at least two marks. To guarantee detection for every admissibility set closed under removal and allowing all single marks, the free paths of the trials must collectively visit **every arrangement of that stock**. This also suffices. If they miss one arrangement, forbid that arrangement and all its supersets. At the given count only the missed state is forbidden. All observed transfers remain unchanged. The proof allows all finite prefixes of an infinite schedule as trials.

For example, start at $1010$ on a path of four sites. For each edge in turn, exchange its ends twice. Repeat forever. Every attempt moves a mark. Between returns to the start the only states seen are $0110,1100,1001$. A ban on $0101$ and its supersets goes unnoticed. Testing every link forever can still miss the context in which it matters.

Lean proves the general statements. [Independent checks](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_first_bit.py) cover 4,332 combinations of admissibility families and connected graphs on four sites. Verum checks [two implications](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/FirstBit.vr) about cycle closure and strict growth, plus [finite cases](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/FirstBitControls.vr) for the square, assignment, readout and stock with [contracts and negative controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/work_contracts.py).
