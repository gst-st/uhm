---
title: When a source keeps creating distinctions
description: How one seed and two feedback paths can defeat every finite predictor, when growth stops and how seven binary replies separate the cases.
---

Two sources give the same first six replies. One can run on a three-state machine. The other will eventually defeat every deterministic machine with a fixed number of states. Both start with a single zero. Neither receives another input.

$$
\begin{array}{c|cccccc|c|ccc}
 A&0&0&1&0&1&0&1&0&1&0\\
 B&0&0&1&0&1&0&0&0&1&0
\end{array}
$$

What grows here is the number of positions a machine must distinguish to give correct future answers. A single deterministic history can require unbounded memory even with zero uncertainty about its initial state.

## Which differences count? {#future}

[T] Fix a starting state, a rule for each action and a reading. Two histories count as one state of predictive memory if every common continuation gives the same answer, including the empty continuation. The set $R_n$ contains all such response functions reachable in at most $n$ actions. It includes past positions as well as the current one.

$$
 R_{n+1}=R_n \quad\Longrightarrow\quad
 R_{n+k}=R_n\quad(k\geq 0).
$$

The reason is composition. After one action the new response to a test is the old response to that action followed by the test. Once the set is closed under every action, longer paths cannot add anything. With finitely many successors per state, a plateau is equivalent to the existence of an exact finite realization. Each strict expansion requires at least one more state. [Proof for arbitrary action alphabets](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReachableMemory.lean).

A plateau of the complete response functions is much stronger than repeated symbols or a flat score on a finite battery of tests. In the [earlier record problem](./origins-of-records#memory) the present reading itself had to recover the previous one. Here a future experiment may reveal the difference between identical readings.

## How the next action becomes available {#source}

[T] Consider a particular organization of self-action. At each contact the source reads the oldest waiting signal $x$, removes it and places $L(x),R(x)$ at the back in that order. The two maps are fixed. The initial queue holds a single signal $s$. The only observed quantity is the signal being served.

$$
 q_0=s,\qquad q_{2i+1}=L(q_i),\qquad q_{2i+2}=R(q_i).
$$

These indices follow from the waiting order. At contact $i$ exactly $i$ older entries precede the two returns. After the contact, $i+2$ entries are waiting. A nonempty queue enables the next action. This permission renews itself, with no external clock choosing signals. [Queue and index proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnQueue.lean).

The [Actica and Autogeny realization](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnBridge.lean) gives the same queue through self-application and the certified update. With a fixed permission rule depending only on the queue, a refused update leaves the state unchanged and cannot restart itself. Continued growth therefore requires both an inexhaustible response repertoire and permission at every reached queue. An external schedule would change this statement.

## Why seven replies suffice for two symbols {#seven}

[T] For a binary source with the rule just given, predictive memory grows without bound exactly when both conditions hold.

1. The ordered pair of returns identifies the processed signal.
2. At least one return of the seed differs from the seed.

The first condition prevents both inputs from producing one fixed pair. The second excludes confinement to the seed. If one branch commutes with exchanging the two symbols, that branch alone already preserves the input distinction. [Binary classification and its three-symbol limit](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnBinary.lean).

The first seven replies include the seed and three complete pairs. The last two pairs are the responses to the two children of the seed. Growth continues exactly when at least one of these pairs differs from the first.

$$
 (q_1,q_2)\ne(q_3,q_4)\quad\lor\quad(q_1,q_2)\ne(q_5,q_6).
$$

In the example above, $A$ always returns $01$. Source $B$ returns $01$ on zero and $00$ on one. The seventh answer is their first disagreement. [Sharp observation bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnEvidence.lean). It applies to exact readings starting at the seed, under the stipulated two-return rule. No finite prefix certifies arbitrary unknown dynamics.

## A decision for any finite alphabet {#criterion}

[T] Three symbols already break the binary shortcut. Start with one and use $0\mapsto01,\ 1\mapsto20,\ 2\mapsto12$. Every pair identifies its parent, each has distinct children and all symbols occur. Yet the answers repeat $120$ forever. The queue grows at the same rate as in the binary example.

For $m$ symbols first identify the differences that disappear completely after some generation. Start with equality and iterate

$$
 x\sim_{k+1} y
 \quad\Longleftrightarrow\quad
 L(x)\sim_k L(y)\ \land\ R(x)\sim_k R(y).
$$

Each strict change merges at least two classes. The [relation stabilizes](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaDepthKernel.lean) by $k=m-1$. Denote it by $\sim$. This relation describes descendants at equal depth. The equivalence of whole future responses remains a separate test.

Next construct the [complete list of neighbouring pairs](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnPairs.lean) from $(s,L(s))$. Every pair $(x,y)$ contributes the pair within the first return and the pair across the boundary to the next return.

$$
 (x,y)\longmapsto (L(x),R(x)),\quad (R(x),L(y)).
$$

At most $m^2$ distinct pairs need expansion. **An exact finite predictor exists if and only if each resulting class has a unique successor class.** Thus one conflict between two actual neighbours with equivalent first symbols and inequivalent second symbols forces unbounded growth. [Executable decision and equivalence to finite memory](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnTest.lean).

Why does this work? A finite autonomous predictor eventually repeats a state and hence its entire future. On the stabilized classes a period pulls back from the tail to the seed because two equivalent children determine an equivalent parent. Every even period can then be halved. With an odd period every position has a representative as a left child. The left map is onto the finite set of occurring classes, hence bijective there. The parent class and its right child are determined. This [forces a unique successor](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnOrbit.lean).

Conversely, a unique successor gives a cycle of classes after a finite prefix. Pull the period back to the seed and expand the blocks by $m-1$ generations. The raw sequence then repeats from index $2^{m-1}-1$ at the latest with some period $p\,2^{m-1}$, where $1\le p\le m$. These are [bounds](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnCriterion.lean), so the shortest period may be smaller.

## A finite test of a memory claim {#experiment}

[T] Suppose the binary test shows growth. Pick $B=2^k$. A deterministic autonomous device which reproduces the first $7B-1$ replies exactly needs at least $B$ reachable states. For example, 447 correct replies require at least 64 states, or six bits of mutable state. Any clock, address or external counter used by the predictor must be included in that state. The factor seven here is a sufficient bound.

The test works because a shift shorter than a block can cross at most one boundary. Each adjacent symbol pair in a binary source occurs among the first five neighbouring pairs. If a smaller device repeats a state, its lag would match on those representative blocks and hence on the entire remaining sequence. This contradicts the detected conflict. The [finite window theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnWindow.lean) works for any alphabet once the adjacent pairs have been covered.

## Who pays for the growing memory? {#stock}

[T] Allow an arbitrary finite list of returns per signal, including none. Keep the entire state in the queue. Assign each symbol any strictly positive integer storage cost. In a source with no eventually periodic output, from any starting time and for any bound there is a finite interval over which the cost of newly produced entries exceeds the cost of consumed entries by more than that bound. [Balance and necessity](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnStock.lean).

Otherwise only finitely many queues fit under the bound. One must repeat, and so must its future. This proves that positive net expansion is necessary somewhere. It need not occur at every step. An arbitrarily large stock alone is insufficient, as the three-symbol cycle shows.

Feedback supplies the next signal internally. The model assumes that waiting entries can be stored. A hard capacity limit with a stop on overflow ends the process. The same Actica and Autogeny conditions admit both repetition and growth. For actions on separate components we can [derive the branch and the exact demand for storage](./carrier-choice#local). No increase in thermodynamic entropy or creation of random bits follows from this memory bound.

A large number of reachable states need not make prediction hard. Append an unobserved counter that never affects the replies or the available commands. Its value can grow without bound while the original predictor remains exact. Count distinguishable continuations instead.

## Independent checks and scope {#checks}

Ultimate periodicity of morphic words is a classical decision problem. See [Pansiot](https://www.numdam.org/article/ITA_1986__20_1_43_0.pdf) and [Halava, Harju and Kärki](https://arxiv.org/abs/1108.3631). Here the subject is the specific queue law, its finite test and the operational cost of distinguishing its continuations.

An [independent automaton](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_return_memory.py) reads both the index and a candidate period in binary. It tracks the carry and searches a finite graph without a cutoff on periods. Its classifications agree with the executable Lean decision in every case. The counts enumerate ordered rules **with a seed**. They carry no probability weight about nature.

| Symbols | Finite predictor | Unbounded memory | Total |
| --- | ---: | ---: | ---: |
| 2 | 14 | 18 | 32 |
| 3 | 489 | 1698 | 2187 |

Lean checks the general proofs. Verum separately checks [two implications](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ReturnMemory.vr) and [three finite controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ReturnMemoryControls.vr) with [independent bindings and mutations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/work_contracts.py).
