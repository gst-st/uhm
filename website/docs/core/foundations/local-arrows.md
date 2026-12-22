---
title: How can local records agree on a direction of time without clocks?
description: Which encounters align separate records, how to detect an impossible history, and what selects one of two orientations.
---

Three sources retain records of their encounters. Each record gives an order, but we do not know which end to read first. The clocks might have run at different rates or never existed. Can the sources recover a common history?

**Two shared encounters let neighbours compare directions. A chain of comparisons can connect the whole network. Yet even perfect agreement between neighbours does not ensure the history could have happened.** And if it could, what distinguishes it from its reversal?

A common arrow of records will mean a consistent orientation and a strict partial order of events. Independent events need not have a determined order. The definition assumes neither durations nor a shared present.

## How an action records order {#cell}

[T] Consider two distinct events $a,b$ and a cell with two bits $u,v$. Each contact acts by its own rule.

$$
a:(u,v)\mapsto(1-u,v),\qquad
b:(u,v)\mapsto(u,v\oplus u).
$$

Both actions are reversible. The first toggles the first bit. The second toggles the other bit only when the first is on. From a blank cell, $ab$ leaves both bits on and $ba$ leaves only the first on. From any common initial state the two outputs differ in the second bit. With unknown preparation, however, $ab$ from $(0,0)$ and $ba$ from $(0,1)$ produce the same result.

In the [Actica and Autogeny realization](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMeetingMemory.lean) one self-application implements a contact at a given port. Removing unrelated events preserves the result. This exhibits a way to record order without a clock. The device, the distinction between the ports and the known preparation are explicit experimental conditions.

We assume that matching names across sources refer to the same physical occurrence. Two visits to one location get separate names. Both events of a tested pair must occur exactly once within the window. If the matching is unknown, identification is a separate problem.

## What neighbours can transmit {#transport}

[T] A single shared encounter gives no order to compare. With two encounters, assign the comparison a sign $s_{ij}=0$ when the readings agree and $s_{ij}=1$ when they disagree. Retain every comparison, including conflicts. Let $p_i=1$ mean that a local record must be reversed. Then

$$
p_i\oplus p_j=s_{ij}.
$$

A solution exists exactly when the signs sum to zero modulo two around every closed walk. The intermediate flips cancel along a path. Two paths that give different answers would produce a contradiction on returning along the other path. Relabelling the ends at one source flips its incident comparisons and preserves the criterion.

The comparisons alone leave one free reversal per connected component. The [constructive proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaArrowTransport.lean) gives either consistent signs or an explicit obstruction for a finite network. This test is related to [Harary's balance criterion for signed graphs](https://doi.org/10.1307/mmj/1028989917).

## When every pair agrees and the history is impossible {#circuit}

[T] The encounter $O$ is shared by all three sources. Letters in each row appear in local order.

| Source | Impossible history | Possible history |
|---|---|---|
| 1 | O A B | O A B |
| 2 | O B C | O B C |
| 3 | O C A | O A C |

In the left column every pair agrees over its entire overlap. Yet after the shared encounter we require

$$
A\prec B\prec C\prec A .
$$

Reversing every row simply reverses the cycle. The right column admits the history $O,A,B,C$. All pairwise signs are identical in the two cases. The [formal counterexample](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaArrowObstruction.lean) separates consistency of readings from executability.

## An exact criterion for a common history {#order}

[T] In a connected comparison network, choose arbitrary paths from one source to all the others. Use the signs along those paths to read the local records. Identify common events and take the union of the resulting precedence relations.

**A common history exists if and only if that union has no directed cycle.** One reading obtained from the chosen paths suffices. Any successful solution must coincide everywhere with it or with its complete reversal. A conflicting alternative path would already force one pair of events to precede each other. [Assembly theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaArrowAssembly.lean).

If the comparison network splits, the component flips must be tested jointly. For example, no two of the records $AB,BC,CA$ share a pair of encounters. Two of the eight readings produce a cycle. The remaining six are possible.

In a finite window, reachability by nonempty directed paths gives the least strict order respecting all the records. The depth of an event is the longest path length ending there and its least feasible nonnegative integer rank. This is a result of reconstruction. It measures no elapsed time. Either order of two incomparable events can be realized. [Order and depth](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaEventOrder.lean) build on the idea of [Lamport's causal order](https://lamport.azurewebsites.net/pubs/time-clocks.pdf). [Executability](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMeetingPlan.lean) is checked down to the output bit of each local cell.

Infinite histories expose another boundary. An event can have unbounded depth even with no cycles. Consider $\cdots\prec 2\prec 1\prec 0$. Given finite lists of direct predecessors, natural number ranks exist exactly when path lengths into each event are bounded separately.

## What picks a side? {#boundary}

[T] A nonempty connected network without further evidence admits precisely two mirror readings if it admits any. To resolve this ambiguity, return to the [local record of a mark](./correlations-and-time#delay).

One source has a reversible action $F$, reversal $\theta$, a stationary even weight $W$ and an even mark $K$ of positive mass. Sample all occurrences of the mark with their stationary weights and consider one branch at a distance of $k$ completed actions. Compare the masses of finding the mark at the same distance on either side. The excess on the preparation side is

$$
\Delta_k=\sum_x W(x)\,\mathbf{1}_K(x)
                  \bigl(1-\mathbf{1}_K(F^{2k}x)\bigr).
$$

Each contribution is a failure to return to the mark at twice the delay. If the excess is positive and the preparation that produced the record is independently identified, its side defines the local past. Supply this sign to the network. The shared encounters fix all other signs, even where sources have no local way of telling the two directions apart. All additional evidence must agree with the result. Conflicting evidence rules out a common interpretation in this model.

If the initial sampling is symmetric with no branch singled out, an even detector gives equal endpoint masses. At exact recurrence even the selected mark loses its force. The [local test and its propagation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaArrowBoundary.lean) do not require equal delays across sources.

The comparison uses exact ensemble masses. A sample imbalance alone is insufficient. Measurement uncertainty must be assessed separately and the mark chosen independently of the records under test.

## How agreement spreads without a common tick {#relay}

[T] A source can relay a sign across a comparison by combining it with the comparison sign. Each delivery retains earlier evidence. Opposite messages both remain visible. Empty initial evidence can never yield a sign this way.

Every received sign has a finite chain of deliveries leading back to an actual mark. If every required comparison is available for transmission, a finite execution can cover the whole finite network. A guarantee under arbitrary delays additionally requires retained evidence, the ability to combine any two finite portions of the exchange and eventual delivery of every available message. Then every finite set of connected sources reaches agreement. [Proof for asynchronous deliveries](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaArrowRelay.lean).

A record of a past encounter supplies no channel for a new transmission by itself. Once a connection is lost, an outside investigator may still assemble the archive even though the sources can no longer share their conclusions.

On a tree each choice of sign at the root extends uniquely along known relative signs. Closing one extra edge gives the first independent consistency check. A failed check locates a conflicting circuit, but any one of its edges could be responsible.

## How to test the account and where it stops {#test}

[P] Fix the matching, cell preparation and mark sampling rules before the experiment. Withhold timestamps from the sources. Reverse selected archives independently, vary delivery delays, test both columns above and repeat with an equal mixture of branches. Separately cut off deliveries and check whether the archive still suffices to reconstruct the history.

The [executable reconstruction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/local_arrows.py) returns all compatible choices and minimum depths. An [independent check](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_local_arrows.py) compares the readings against exhaustive serializations. Lean checks the general statements. Verum checks [two logical steps](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/LocalArrows.vr) and [finite tables](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ArrowControls.vr) with [statement controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/work_contracts.py).

This gives a mechanism for aligning records. Interaction alone does not imply a common direction of thermodynamic relaxation. In [Schulman's model](https://arxiv.org/abs/cond-mat/9911101) weakly coupled systems can maintain opposite thermodynamic arrows. Why compatible traces of one branch would form and recur more often than opposing ones in a large physical world remains open.

[Why do compatible records form and persist?](./selection-of-arrows) Separate the effect of initial preparation from later transmission between sources.
