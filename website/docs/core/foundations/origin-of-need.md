---
title: How a need arises
description: When the order of contacts ceases to matter, how a source can compare deficits, and what this predicts about a reported need.
---

Both devices are ready again. One took a single step to recover. The other took five. Looking at the final signal alone, we have lost the difference. Could a device have detected **how far it was from readiness** while recovery was still under way? Suppose a person reports a sharper need in the second case. What would make that account testable?

Start one step earlier. In the [recovery model](./need-for-development#pair), the partners already form a pair with a switch between engagement and repair. Here we give them only the ability to act on each other. We ask when a recurring organization emerges, what keeps it going and how much of that process the source itself can distinguish.

## When do all paths meet? {#meeting}

[P] Two labelled carriers have natural levels $x,y$ starting at zero or above. Write $F(i,j)$ if a carrier at $i$ can move its partner from $j$ to $j+1$. Only the receiver changes. Either direction can be tried. A refusal changes nothing. We count successful changes in any order. These rules allow indefinite waiting.

Each signal works at its own level and below. If it works at a higher level, it also works at every lower one. Start at $a\le b$ and fix $K\ge b$. Every event adds one to the sum, so the only possible time to meet at $(K,K)$ is after $2K-a-b$ events.

[T] **Every order reaches that meeting exactly when no signal from levels $a$ through $K-1$ can push a carrier past $K$.**

$$
\forall i,\qquad a\le i<K\ \Longrightarrow\ \neg F(i,K).
$$

A meeting path always exists. Advance the lower carrier to equality, then alternate. If the boundary is closed, consider a first crossing before the meeting. Its sender must be below $K$, since otherwise the sum would already have reached $2K$. Such a crossing is forbidden. At the prescribed step neither level exceeds $K$ and they sum to $2K$.

If row $i$ opens the boundary, take the first carrier to $i$, alternating after equality if necessary. Keep it there and advance the second to $K+1$. Downward closure permits every intermediate move. Now advance the first to $K-1$. This gives $(K-1,K+1)$ at the same event count. A single table entry tells us how to reproduce the discrepancy.

## How a threshold selects an organization {#formation}

In the integer family of Actica the action fires when $j<p(i)$. Every such table satisfies the thirteen conditions and A5 injectivity. [Covariance of the action under a unit shift](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSelective.lean) is equivalent to $p(i)=i+c$. Homogeneity is an additional condition here.

[T] Start at two zeros. Require only that **at some positive event count** a path exists and every path of that length ends at the same labelled outcome. We prescribe neither the count nor the outcome. Within the homogeneous family this is equivalent to

$$
c=1,\qquad F(i,j)\ \Longleftrightarrow\ j\le i.
$$

A first event requires $c>0$. Exchanging carriers preserves the rules, so a unique outcome must have equal levels $K,K$. Already row $K-1$ requires $p(K-1)\le K$, giving $c\le1$. Conversely, $c=1$ closes every boundary. At $c=2$ the carriers move but no positive event count makes every path agree. With the inhomogeneous law $p(i)=2(\lfloor i/2\rfloor+1)$ precisely the positive even boundaries are closed from zero. Coordination can recur at a different rhythm.

From **any** starting levels at $c=1$, only the lagging carrier can move until the two agree. At equality either action destroys the agreement. The next successful event must restore it one level higher. Block the lagging carrier and continuation becomes impossible. The pair cannot return to its former level. Given indefinitely many events both carriers exceed every fixed bound.

This is an objective need for change. The organization keeps its pattern of interaction by changing which levels can take part in the next contact. Development here means reaching new response levels. Directed increments and an unbounded supply of levels are premises. The material, energy and ability to make such a move still call for an explanation.

## When a signal controls the outcome {#control}

Record the higher level, the lower level and whether both directions are available. [T] Under the selected law this record follows the autonomous pair with full retention after **every** event. Every permitted order has the same projected dynamics. The raw carriers used no readiness bit to choose an action.

An intervention distinguishes two implementations. Overwriting the computed annotation in the log leaves the original pair unchanged. In the autonomous implementation this bit selects between two actions. Force it on early at unequal levels and the pair waits forever for impossible mutual engagement. Suppress it once at equality and the pair overshoots the point of recovery. The failure persists even when the switch works correctly thereafter.

## Comparing without a counter {#race}

For a recoverable pair let $d$ be the larger level minus the smaller. Readiness means $d=0$. Until the first return each probe reduces $d$ by one. Hold the pair ready once it gets there. Its signal after $k$ probes is on exactly when $d\le k$. Jammed pairs with an incorrect mode bit lie outside this experiment.

With full retention only depths 0 and 1 occur after the first meeting. To test deeper repairs, change one condition. At engagement erase the second carrier's trace to zero. [T] One autonomous trajectory from zero now visits **every** recoverable state. Set $T_0=0$ and $T_{i+1}=T_i+i+2$. At $T_i$ both carriers are ready at $i$. After another $1+r$ steps for $0\le r\le i$, their levels are $i+1,r$. Erasure is a separate retention law. Homogeneity alone does not imply it.

[P] Give two episodes one probe each per round. Stop both on the first readiness signal. [T] The left signal stays on exactly when $d_L\le d_R$, the right signal when $d_R\le d_L$. Both on means a tie. The device neither reads levels nor counts steps. Equal exposure matters. A pair with $n+2$ steps left can beat one with $n+1$ if they receive $n+2$ and $n$ probes respectively.

## What does this predict about feeling a need? {#order}

[H] Obtain independent first-person comparisons. Let $x\preceq y$ mean “the need feels no sharper in episode $x$ than in $y$”. Three properties are open to testing.

1. Comparisons are transitive.
2. All ready states tie on this aspect of experience.
3. For two unfinished episodes, one matched recovery step on each side preserves the comparison in both directions, including ties.

[T] Compare one ready state with one state a single step from readiness. If the latter feels sharper, then **for every pair of episodes**

$$
x\preceq y\quad\Longleftrightarrow\quad d(x)\le d(y).
$$

The opposite answer reverses the entire order. A tie at the anchor makes every episode tie. If the anchor pair itself is incomparable, this classification does not apply.

The proof works for any recovery with a finite number of steps to first arrival. Joint probes reduce equal depths to two ready states. Adjacent depths reduce to the anchor comparison. Transitivity carries the result across arbitrary gaps. A simple way the prediction can fail is a binary report of presence or absence. It passes the strict anchor test but ties depths 2 and 1, then separates 1 and 0 after one step.

[T] If the only inputs are readiness readings at times 0 through $H$ inclusive, the exact accessible class is $\min(d,H+1)$. On depths 0 through $D$, the full depth order can be read from these inputs **if and only if $D\le H+1$**. Beyond the bound, depths $H+1$ and $H+2$ give identical silence. Within it even silence leaves at most one possible value.

Record three outcomes separately after relief of a deficit. Did access return, did the next choice change, and did the report change? Agreement on the first two with disagreement on the third rules out identifying the report with that pair of measurements alone.

## A discriminating experiment {#test}

Fix the recovery law, number of probes, anchor pair, tolerance for repeated judgements and isolation checks for the input channel before presentation. Test the three properties on a separate subset of pairs. Conceal levels, counterbalance order and ask for comparisons before revealing outcomes. Holding readiness and running episodes in parallel require a physical implementation or independent repeats.

- With equal remaining work and different absolute levels the prediction is a tie. Systematic preference would expose dependence on history or level.
- After a strict anchor response, compare depths 2 and 1 before and after a joint probe. A difference that appears only after the probe suggests saturation.
- With only two readings at times 0 and 1 try to separate depths 2 and 3. Reliable success calls for checking extra inputs or unequal exposure.

This tests the agreement of two independently obtained orders. A switch alone can produce the public answer. Relating it to [what an episode feels like](/docs/consciousness/foundations/phenomenal-distinction#access) requires independent contact with the participant's own experience. Even complete ordinal agreement leaves intensity undetermined. The scales $d$ and $d+\max(0,d-B)$ preserve every comparison and agree through any chosen $B$. The dynamics explains the origin of an objective deficit, access to it and its use. Why such a process should be experienced at all remains open.

The [switch experiment](./internal-value#two) follows both consequences of forcing the readiness signal. It gives a test for the sign of the intervention and the memory needed to interpret a new signal coding.

## Machine verification {#proof}

Lean checks the [boundary](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactCuts.lean), [law selection](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMeetingLaw.lean), [projection and interventions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactFactor.lean), [classification of comparisons](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaNeedOrder.lean), [recovery time](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaNeedEpisode.lean), [access](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaNeedAccess.lean), [single trajectory](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaNeedOrbit.lean) and [comparator](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaNeedRace.lean). Verum independently checks [two proof steps](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/NeedOrigin.vr) and [two finite models](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/NeedOriginControls.vr). A [direct enumeration](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_need_origin.py) tests both directions of action and cross-checks paths with Lean. These checks contain no data from human subjects.
