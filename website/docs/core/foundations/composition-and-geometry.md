---
title: How can actions yield a shared geometry?
description: Recovering coordinates from writes, positivity from undo operations and common distances from single and paired experiments. Criteria and counterexamples.
---

Two instruments agree on the lengths of two individual steps. One reports that two small steps replace the large one. The other distinguishes those routes. They may simply disagree on whether the steps point the same way. One joint trial can reveal the difference.

The [operational setting](./operational-processes#composition) supplies action sequences and observable consequences. Which composition laws suffice to recover coordinates, a common scale and distance between distinguishable histories? We keep the commands in their original order. No number of directions is fixed.

## Recovering coordinates {#writes}

[P] Let $P_{i,u}$ denote an intervention with port name $i$ and label $u$. Port names, labels and equality of states are available to the experimenter. The finite procedure uses a seed state and complete lists of ports and labels with at least one label. No coordinates on the states are supplied.

[T] States correspond bijectively to all assignments of labels to ports, with each intervention replacing one coordinate, **if and only if** four laws hold.

1. The last write to a port supersedes the previous one.
2. Writes to different ports can be interchanged.
3. Two different labels of one port give different results on at least one input.
4. Every state can be prepared from every other by a finite sequence of writes.

Find the label whose write leaves the state fixed. It exists and is unique. If two labels ever gave the same result, the coincidence would propagate through every subsequent write and by connectivity extend to every state. Conversely, writing the requested labels to any seed prepares the specified state.

[T] **The ports themselves can be recovered.** Start with finitely many distinct transformations of a nonempty set of mutually reachable states. Each command is idempotent. Each pair either commutes or exhibits last-write-wins in both orders. Mutual overwrite then partitions the commands into classes. Two distinct commands belong to one class exactly when their order matters on some input.

Each class supplies a port. In any state exactly one command per class leaves the state unchanged. Every selection of one command per class occurs at exactly one state. A write replaces only the selection in its own class. Ports may have different numbers of labels.

## Where is an action local? {#local}

[T] Apply a command $F$ to a state $x$. Find a write at port $j$ leaving the result unchanged. Change only input $i$ and repeat. If the same write now disturbs the result, there is a dependency $i\to j$. These dependencies form the least graph sufficient to compute every output exactly. A proposed neighbourhood suffices exactly when it contains all the detected inputs for that output.

Each dependency of a two-command sequence passes through some intermediate port. The converse fails for the three-bit permutation exchanging only 000 and 111. Each output depends on every input. After two applications each output depends only on its own input.

This gives a measurable bound on influence. Physical locality on growing networks further requires that dependency regions stay bounded relative to independently measured distances. A reversible action can have a complete graph.

## When positivity follows {#positive}

For a source with observable transitions the [increment criterion](./dimension-and-causality#source) determines exactly when the three laws follow from the behaviour of the commands.

[P] In a different experiment, the instrument reads an integer change $q(w)$ after an ordered word of commands $w$, with $q(\varnothing)=0$. Readings may be negative. Juxtaposition denotes concatenation. Measure the pair correction
$$
K(x,y)=q(xy)-q(x)-q(y).
$$
Three properties are required.

- For every pair of individual commands $a,b$ and every intervening word $w$,
$$
q(awb)-q(aw)-q(wb)+q(w)=K(a,b).
$$
- Each command has an undo sequence. The command followed by its undo gives zero. Inserting that block before or after any single command preserves its reading.
- A common lower bound holds for all histories, including arbitrarily long repetitions.

[T] The first law makes the correction additive under concatenation in each argument. Consequently the single-command cancellation tests extend to every context. For a word $x$, its undo $u$ and a continuation $z$ we obtain
$$
q(xz)+q(uz)=2q(z)+K(x,x).
$$
A negative diagonal would allow one of the two moves to reduce the reading strictly from every position. For integers this contradicts the lower bound.

[T] Moreover, words with identical rows of corrections have identical readings under every continuation. Otherwise one word followed by the undo of the other would allow a repeatable decrease. The two orders of a pair have identical rows by additivity. Hence this channel loses the distinction between orders and $K(x,y)=K(y,x)$. Another channel on the same source may retain order.

[T] Any integer combination of rows can be implemented by a single word of repetitions and undo operations. Nonnegativity of its diagonal gives, for arbitrary words and integer weights,
$$
\sum_{i,j} n_i n_j K(x_i,x_j)\ge 0.
$$
This is joint positivity on all finite integer tests. It requires no choice of vectors. In the [experiment with alternatives](./from-action-to-physics#response) positivity applies to the paired reading $S(x)=K(x,x)=q(xx)-2q(x)$. It transfers to the original table if each selected alternative and its undo have equal readings. Rules for complex amplitudes and probabilities remain open.

## How many probes can respond strongly? {#spread}

[T] Take an action $x$ and a list of $n$ probes $y_i$, allowing repeated probes. Under the positivity hypotheses above, set
$$
M=\sum_i |K(x,y_i)|,\qquad L=\sum_{i,j}|K(y_i,y_j)|.
$$
Then
$$
M^2\le S(x)L.
$$
Replace each probe with a negative correction by its undo. Against $x$, the resulting aggregate gives correction $M$. Its squared length is at most $L$. Apply the Cauchy inequality to these two actions.

If every absolute correction is at least $t>0$ and $L\le nB$ with $B\ge 0$, then
$$
nt^2\le S(x)B.
$$
For a fixed action and threshold, a uniform bound on the mean absolute row sum over the strong probes suffices to bound their number as the network grows. For pairwise uncoupled probes, bounding their squared lengths suffices. Repeating probe $x$ throughout gives $L=n^2 S(x)$. Arbitrarily many copies can register a strong signal together.

In the three-axis example with mutually orthogonal probes, $S(x)=6$, $t=2$ and $B=2$. Three probes attain the bound. A fourth equally strong response would require raising at least one of the two upper bounds. Observers whose single and paired tests agree after conversion obtain the same limit. This bounds the number of strong couplings in the channel. Their physical range remains a separate question.

## What a finite instrument can store {#memory}

[T] The first law is equivalent to an exact online algorithm. Keep a tally and the expected increment $m_b$ of each possible next command. Initially the tally is zero and the increment is $q(b)$. On receiving $a$ add the old $m_a$ to the tally, then for every $b$ set
$$
m_b\gets m_b+K(a,b).
$$
A command never changes another command's increment in any context exactly when their pair correction vanishes. If all cross corrections between two sets vanish, the same holds for any two words drawn from the respective sets. This is locality of a particular reading. Interventions test the full source graph.

Under all three laws, agreement of the prospective increments is equivalent to indistinguishability under all future observations in the sense of Autogeny. A finite alphabet gives finitely many counters. Exact counter widths may grow.

[T] **A response bounded both above and below can satisfy the first law on all words only if its change is identically zero.** A bounded additive correction vanishes by repetition. The remaining additive response vanishes by the same argument. For a reading of the final state alone after the writes in the first section, idempotence of each write and connectivity already suffice. An experiment must therefore check whether the instrument actually accumulates history.

| Property removed | Control | What fails |
|---|---|---|
| Undo | Count pairs where X precedes Y | Two orders remain distinguishable forever |
| Lower bound | Count such pairs with signs for the commands and their inverses | A diagonal can be negative |
| Stable correction | Parity toggle | Commands are reversible but the correction depends on the intervening word |

## Two observers, one geometry {#distance}

[T] Define
$$
D(x,y)=S(x)+S(y)-2K(x,y).
$$
This is a squared distance. It is nonnegative and vanishes exactly for states indistinguishable under every continuation. Positivity of a suitable combination of two rows gives the Cauchy inequality. Lean checks the triangle inequality without rounding. With squared sides $a,b$ and third squared side $c$ the test is
$$
c\le a+b\quad\lor\quad(c-a-b)^2\le 4ab.
$$

[T] Suppose two instruments independently satisfy the three laws. Each may implement a shared action with a different program. Fix positive conversion factors for squared distances. Agreement of all distances on shared histories is equivalent to agreement of $S$ on each individual program and each concatenated pair. Indeed,
$$
2K(x,y)=S(xy)-S(x)-S(y).
$$
Agreement extends by additivity to arbitrary words. Even if one instrument needs a private command to tell two preparations apart, the other can also distinguish them. The internal mechanisms can differ.

Singles are insufficient. With $Q(t)=t(t-1)$ start at 2 and measure change from that baseline. Both instruments implement the large step by adding 2. For a small step one adds 1, the other subtracts 1. The individual squared lengths agree. The joint trial gives 18 and 2. The squared distance from one large step to two small steps is 0 and 32 respectively.

An overlap consisting of one probe fixes a relative unit only if its reading is nonzero. To test transfer, reserve a second probe. For positive readings the same conversion works for both precisely when $a_1 b_2=a_2 b_1$. This test precedes the check around loops.

## When no probe is shared by everyone {#cycles}

[T] On each overlap two observers measure the same named probe in their own units. Positive integer readings determine a unit ratio. If the comparison network is connected and the declared probes are covered, a common calibration exists precisely when the ratios multiply to one around every closed path. It is unique up to a global factor. Choose a route from the start to every observer and one reference record per probe. One closed-path check per record then suffices.

For squared distances calibrate the squares themselves. Zero readings must match and supply no ratio. The previous theorem applies on each shared menu of individual and paired programs. Arbitrary untested combinations from separate regions remain open.

For ordinary measured lengths the triangles need a separate test. A reads the first side as 2, B reads it as 1 and the second as 3, C reads the second as 1. Thus the units are 1, 2 and 6. On the third side A and C obtain the following results.

| A | C | Conclusion |
|---|---|---|
| 7 | 1 | The unit changes around the loop |
| 12 | 2 | The units agree but 12 exceeds the sum of 2 and 6 |
| 6 | 1 | Sides 2, 6 and 6 form a triangle |

The [control experiment](../../reference/falsifiability#composition-test) separates these failures before interpreting the data. [Macroscopic geometry](../../geometry/common-limit) also requires consistency under changes of resolution.

## Relation to other approaches {#scope}

The writes are related to [state-space representations using lenses](https://pure.york.ac.uk/portal/en/publications/unifying-heterogeneous-state-spaces-with-lenses/), the corrections to [quadratic maps of groups](https://arxiv.org/abs/0707.0371), and the network test to [synchronization by cycle consistency](https://arxiv.org/abs/1912.11347). The [strong positivity argument](https://arxiv.org/abs/2011.06120) concerns tensor composition of systems with decoherence functionals. Here we check sequential concatenation and a real symmetric form on integer combinations. A bridge between these settings requires a separate derivation.
