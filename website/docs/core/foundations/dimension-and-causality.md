---
title: How much geometry follows from action?
description: A transition test for the response law, a dimension measurement, finite propagation and an exact causal front.
---

Two commands move a pointer one step left or right. One instrument reads the square of the position. A second agrees up to an arbitrarily distant mark, beyond which each step to the right adds one more unit. The pointer follows the same rules throughout. Yet the two readouts support different geometric conclusions.

We first ask when transitions and readings together imply the [pair response law](./composition-and-geometry#positive). We then measure dimension and ask whether a signal can cross the resulting space in one tick.

## What the source must supply {#source}

[P] Fix an initial state, commands available at every step and an integer reading $r$. For command $a$ at state $x$ measure the increment
$$
\Delta_a r(x)=r(ax)-r(x).
$$
All tests range over states reachable from the initial one. A history's response is the change in reading since preparation.

[T] The correction between the first and last commands is independent of the intervening history **if and only if** for every triple of commands at every reachable state
$$
\Delta_c\Delta_a\Delta_b r(x)=0.
$$
First compute the increment for probe $b$. Measure how command $a$ changes that increment. The vanishing third difference says that an extra step $c$ preserves this change. It therefore propagates along every preparation path. No commands have been interchanged.

A second test starts from the way commands transform the scale of attainable increments for each probe.

[T] The three laws used to [derive positivity](./composition-and-geometry#positive) hold together exactly when the following four properties hold.

| Property | Test |
|---|---|
| Return | For each command a single undo sequence works from every preparation. The command followed by its undo restores the reading and all one-step increments. |
| Order | If one preparation gives a probe increment at most as large as another, a common command preserves the comparison. This includes ties. |
| Closure of the scale | For any three attainable increments $u,v,w$ of the same probe, $u+v-w$ is attainable for that probe. Different probes may need different preparations. |
| Lower bound | A nonnegative reserve $V$ exists with $\Delta_a V(x)\le\Delta_a r(x)$ at each step. |

Why does the pair law emerge? Return and order give strictly increasing maps on the increment scale. Closure reproduces any gap at any other mark on that scale. On such an integer scale, a step cannot compress a gap. The undo rules out expansion as well. Only a translation remains. The amount of that translation is the pair correction. The reserve condition is equivalent to a lower bound on the response. Its physical interpretation as energy would require additional evidence.

## Why a long match can mislead {#boundary}

[T] For commands $x\mapsto x\pm1$ starting at zero, compare
$$
r_1(x)=x^2,\qquad r_2(x)=x^2+\max(0,x-N).
$$
For any natural number $N$ the readings agree on **every** word of length up to $N$. Even the order of increments agrees on the entire line. Yet the gap between successive rightward increments of the second instrument changes from two to three at the boundary. At position $N$ we get $\Delta_-\Delta_+\Delta_+ r_2=1$. Return and the reserve still hold. In a separate control, adding reflection $x\mapsto -x$ to the first instrument keeps the scales closed while breaking order.

## Measuring dimension {#dimension}

[P] Suppose the command set is finite and the four properties hold. Two histories represent one channel state when every subsequent experiment gives identical readings. Count each such state once.

[T] A **unique integer** $d\ge0$ governs two counts. The first counts states attainable within $n$ commands. The second counts states inside a ball of radius $n$ in the [response metric](./composition-and-geometry#distance). For either count $V(n)$ there are fixed natural numbers $C,K$ such that for every natural number $n$
$$
(n+1)^d\le V(Cn),\qquad V(n)\le(Kn+1)^d.
$$
The exponent is at most the number of commands. This is the growth dimension of distinguishable states. Identifying it with physical spatial dimension would require an independent correspondence with the locations of physical events.

To measure it, record single commands and ordered pairs. Build the table $G_{ij}=q(ij)-q(i)-q(j)$ where $q$ is the response. Scan the commands, skipping zero diagonal entries. For each positive diagonal entry count one direction $b$ and replace the remaining table by
$$
G'_{ij}=G_{bb}\bigl(G_{bb}G_{ij}-G_{ib}G_{bj}\bigr).
$$
The resulting count equals $d$. Reordering the complete command list or repeating entries leaves the answer unchanged.

**Why the measurement works.** Each new direction is an executable program. Repetition and undo realize integer multiples. Each table update removes the contribution of the selected direction. The resulting mutually orthogonal programs separate all classes. Independent repetitions provide the lower bound. Integer projections on these programs encode the entire ball and provide the upper bound.

[T] Dimensions add when two systems have independently available commands and a summed reading. An explicit source with $2d$ commands realizes each exponent $d$. On identical transitions of two subsystems the full reading gives $d+e$, while reading the first subsystem alone gives $d$. Both channels obey all the laws. A single dynamics can thus support different observable dimensions.

## Reaching each point and changing scale {#scale}

[T] For two histories $x,y$, let $T(x,y)$ be the fewest commands needed to reach a state equivalent to the target under every future test. Write $D(x,y)$ for squared distance. Two constants $v,k$ work for every pair and every integer radius $n\ge0$
$$
T(x,y)\le n\ \Longrightarrow\ D(x,y)\le (vn)^2,\qquad
D(x,y)\le n^2\ \Longrightarrow\ T(x,y)\le kn.
$$
Return travel can take a different amount of time. The short-path proof accounts for orthogonal programs that skip reachable intermediate positions. For each projection keep its remainder modulo the squared length of its direction. This table of residues is finite. When two prefixes have the same residues, delete the intervening segment. After shortening, signed repetitions restore the missing multiples. The resulting program length is bounded linearly in the radius. The Autogeny check uses every future observation of the selected channel.

[T] Suppose that at each radius preparations transfer to a second system without losing distinctions. If a ball of radius $n$ maps inside a ball of radius at most $an+b$ for fixed $a,b$, the first growth exponent cannot exceed the second. Transfers in both directions force equality. The maps may depend on the radius. This is a large-scale stability criterion. Existence of a [continuum limit](../../geometry/common-limit) is a separate question.

## When interaction is physically local {#locality}

[P] Fix port positions by an independent measurement and assign a duration to each command. Distinct positions require positive separation. The signal transmissions under study cannot be used to choose the ruler. Determine each one-step dependency through separate [interventions](./composition-and-geometry#local).

[T] For a speed bound $c$ it is necessary and sufficient to check each detected link $i\to j$ for command $a$ of duration $\tau(a)$
$$
\rho(i,j)\le c\,\tau(a).
$$
Here $\rho$ is the least measured passage cost in a protocol allowing relay. Summing along dependencies gives a cone for all composed actions. Any violation has a one-step witness. On growing networks the same constant must work for every size.

For a ruler built from an independent response channel, finite speed is equivalent to being able to traverse every primitive link by a ruler program of length at most a common multiple of the command duration. This follows from the two-sided access bounds. If the instrument cannot distinguish two ports the statement applies only to their observable classes.

A reversible permutation reflecting the segment from zero to $n$ in one tick has a single input per output. Its least speed is $n$. Sparsity and reversibility thus admit unbounded range.

## When the cone is the actual front {#front}

[T] With binary ports a dependency path is equivalent to transmission of a difference along the specified word, provided identical prearranged writes are available before each step in both trials. The clock counts commands. With positive command durations, transmission by a deadline gives a partial order of events. The cone of an independent ruler also gives an order.

In units where the speed is one, these orders coincide exactly when the range test holds and every ordered pair of distinct places admits either a direct link of duration equal to the distance or a third place through which distances add exactly. In the second case split the route into shorter intervals. Integer distances guarantee termination.

Without intermediate writes two branches may cancel. With three labels, even with writes, the first step can transmit only the contrast between zero and one while the second distinguishes two from the other labels. A path exists but the message cannot pass. When writes take time, equality of fronts requires accounting for their cost.

[Repetition and deflection tests](./selection-and-observers) give independent counterexamples for each property, a derivation of the shared three-dimensional case and an exact comparison for two instruments.

A propagation bound excludes influence outside a cone. To locate its front, exhibit two preparations differing only at the origin and a reading that separates them at the proposed arrival time. Cancellation along two shortest routes can delay that reading without changing the graph distance.

## What could refute the model {#test}

The [held-out history protocol](../../reference/falsifiability#dimension-test) separates a broken response law, a lost observable direction and excess propagation speed. The [proofs and reproducible experiments](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#response-laws-dimension-and-causality) treat these outcomes separately.

Ball growth is related to the [geometry of words in free abelian groups](https://arxiv.org/abs/1004.0053). Here the directions are constructed from readings and undo sequences. [Lieb–Robinson estimates](https://arxiv.org/abs/0712.3318) constrain propagation in quantum systems. Our criterion tests exact disappearance of a contrast outside the cone in discrete trials. The physical origin of a specific ruler, the number of spatial dimensions of our universe, Lorentz symmetry and the numerical limiting speed require further premises.
