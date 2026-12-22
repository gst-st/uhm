---
title: How the standard of evaluation changes
description: How a source revises its comparisons, why knowing every present preference can fail to predict the next one, and how to test for a clock masquerading as judgment.
---

Imagine two actions that remain available to you. You once had to give up two units of the second to make room for one unit of the first. Now the exchange rate runs the other way. The actions are the same. You have lost none of your abilities. What changed?

What changed is **what else you can do alongside each action**. We will derive two opposite rankings from a history of contacts. We will then construct two histories that agree on every comparison today and disagree tomorrow.

## What counts as a change of standard? {#standard}

In the [priority experiment](./priority-revision#scope) a fixed switch compared changing traces. Here we hold the entire menu of proposed actions fixed. We ask when one action can stand in for another in every further test.

[P] Two inputs can be loaded independently. A demand $u=(u_1,u_2)$ specifies the levels of two tests. An additional demand $z$ adds to them coordinate by coordinate. Write $C(u)$ for joint feasibility. We give a contact test for it below. Additive loads and independent access to the tests are assumptions.

[T] Require substitutions to preserve feasibility. Also require that adding the same load on both sides preserve every allowed substitution. The largest relation satisfying both conditions is

$$
u\succeq_C v \quad\Longleftrightarrow\quad
\forall z\in\mathbb N^2,\ C(v+z)\Rightarrow C(u+z).
$$

Both conditions together force every allowed comparison to pass the test on the right. Conversely, set the added load to zero and then group two successive additions. This gives a preorder. Strict preference needs a distinguishing test in the reverse direction. Two demands can be incomparable.

The **standard of evaluation** here is the entire table of substitutions, including conflicts the source has yet to encounter. The principle of preserving continuations remains fixed. The table changes. Joint feasibility suffices to derive it without specifying a utility function.

## Where the opportunities come from {#contact}

[P] Take a [recovering pair](./need-for-development#trade) at level $i$. Mutual contact leaves levels $i+1$ and $a$, with $0\le a\le i$. A signal $s$ advances a receiver $t$ by one when $t\le s$. Restore the lagging carrier up to the first meeting.

One register retains the remainder $a$. A fresh register starts at zero and acts on itself after every shift that leaves the pair dormant. The final shift starts a new cycle. [T] The pair wakes after $i-a+1$ shifts. The two registers yield a record

$$
(x,y)=(i-a,a),\qquad x+y=i.
$$

One component measures what had to be rebuilt before the last contact, the other what was retained immediately. Keep the record intact. The history $R$ contains one record per level starting at zero.

[P] Test $(p,q)$ on two fresh pairs, each internally at equal levels. A selected record probes copies of the inputs $p,q$. A successful displacement enables mutual engagement in the corresponding pair. Refusal leaves the one-way mode. Both pairs must continue. The test uses **one and the same record** on both inputs.

[T] By the [two-change test](./internal-value#two), admitting two changes on each pair is equivalent to admitting every finite length under suitable subsequent control. Thus

$$
C_R(p,q)\quad\Longleftrightarrow\quad
\exists(x,y)\in R,\ p\le x\ \land\ q\le y.
$$

Tests on copies leave the records intact. The model assumes storage for further records and access to both inputs. Using the best recovery from one encounter and the best retention from another would require a mechanism for combining them. Even the two full marginal distributions and the latest record can agree while the standards differ.

## How one action repairs a failed comparison {#repair}

Write $A=(1,0)$ and $B=(0,1)$. If the latest record is $(x,y)$ with $x>0$, action A can take the extra load $(x-1,y)$. Replacing A with B would require $(x-1,y+1)$. This point is missing. Only the latest record attains this sum, and all earlier records have smaller sums.

[P] Consider an investigation that requires the next encounter to make this substitution possible. The previous record must also retain at least one capability that the new record alone cannot supply.

[T] At the next level the sum increases by one. Just two points cover $(x-1,y+1)$. They are $(x,y+1)$ and $(x-1,y+2)$. The former subsumes the entire previous record. This leaves a unique move

$$
(x,y)\longmapsto(x-1,y+2).
$$

Exchanging roles yields $(x+2,y-1)$. The factor of two follows from increasing the sum by one while decreasing one component by one.

[P] On an axis only one direction of repair exists. In the interior continue the last repair direction. Reversing immediately would subsume the penultimate record. The device determines direction from the last two records. When $x>0$ and the remainder $y$ satisfies either condition (zero or strictly increased), two self-contacts raise the remainder for the next encounter. Otherwise reduce it by one, stopping at zero. At $(0,0)$ the initial remainder is set to zero. The initial orientation is a choice left open by symmetry.

The ability to regulate retention, to detect an increase in the remainder and to keep the previous record indispensable are explicit conditions. [T] On every valid history at a positive level the next actual cycle repairs a specific failed substitution. The program sees neither a reversal deadline nor future weights.

## The minimum delay and the price of an action {#cost}

[T] Suppose A is at least as good as B at level $m>0$. Then the latest record must be $(m,0)$. Otherwise replacing one unit of B by A in that record would fail. The converse need not hold. Earlier encounters can leave other conflicts unresolved.

**Making B at least as good as A requires at least $m$ more encounters. At that deadline the entire sequence is forced**, even if one allows arbitrary admissible retention at each step.

Every record with $x>0$ needs a later witness whose first coordinate is at least $x-1$ and whose second is at least $y+1$. No earlier record can qualify. Iterating gives a chain of length at least $x$. Equality leaves no room to skip a level or reduce the first coordinate more slowly. Step $j$ must therefore yield $(m-j,2j)$.

Together with the starting point these records cover exactly

$$
2p+q\le 2m.
$$

All earlier records lie inside. For every admissible first coordinate $p$, the edge contains the actual record $(p,2(m-p))$. Omitting any of these $m+1$ points changes the standard if memory is represented as a list of pairs.

For feasible proposals, substitution now amounts to comparing $2u_1+u_2$ and $2v_1+v_2$. Lower cost leaves more opportunities. Filling the remaining space with units of B distinguishes unequal costs. In the opposite direction the price is $u_1+2u_2$. **The prices apply to every proposal**, even though the device repaired just one failure at a time.

## Growth without losing old capabilities {#growth}

[T] Starting from the empty history the device passes through these states. Tables use chronological order. The executable list holds the newest entry first.

| Level | New record | Joint opportunities | Comparison |
|---|---|---|---|
| 1 | $(1,0)$ | $p+2q\le 1$ | Only A is available |
| 2 | $(0,2)$ | $2p+q\le 2$ | Both available, B preferred |
| 3 | $(2,1)$ | The new point $(2,1)$ and earlier opportunities | Incomparable |
| 4 | $(4,0)$ | $p+2q\le 4$ | Both available, A preferred |
| 8 | $(0,8)$ | $2p+q\le 8$ | Both available, B preferred |

The turning points at $1,2,4,8,\ldots$ follow from the sharp delay. No timer sets them. In between, both coordinates of the latest record are positive. Neither action can replace the other in every test.

Each encounter adds a joint opportunity and preserves every earlier one. Every fixed finite demand eventually becomes feasible and stays so. Merely accumulating records is weaker. Erase the remainder every time and the history still grows indefinitely, yet $(0,1)$ stays out of reach forever.

There is another limit. If investigation admits only what past records **already** support, no record at the next level can ever qualify. Development requires a route to trials beyond current guarantees. Being able to try something and being able to certify its outcome in advance are different capacities.

## What must be remembered beyond every current comparison? {#memory}

[T] For a finite history, all comparisons together recover the entire feasible region. A demand $(p,q)$ is feasible exactly when $(p+1,q)$ cannot replace it in every continuation. Otherwise a feasible point could climb forever. If the point is infeasible, every extension of it is infeasible as well.

Consider two **prepared** histories. Each can be obtained by allowed choices of retention. They represent different interventions in the past. A single deterministic run from a fixed start does not generate both.

| History in chronological order | All current opportunities | Next record |
|---|---|---|
| $(0,0),(0,1),(2,0),(2,1)$ | $p\le 2,\ q\le 1$ | $(1,3)$ |
| $(0,0),(1,0),(1,1),(2,1)$ | $p\le 2,\ q\le 1$ | $(4,0)$ |

Level, current record, total recovery time and **every current comparison** match. After one further cycle only the first history supports $(1,3)$.

[T] For this device two entire streams of comparisons agree exactly when their present standards and one bit of repair direction agree. The standard identifies the latest record. The bit determines the next record uniquely. The argument then repeats. Different directions at a common latest record give different new extreme points. The example shows why extra information is necessary in the worst case. One bit suffices **in addition to the full present standard**.

If probes can corrupt the record, two histories with the same possible standards can differ in the cost already needed to imitate them. Retain the least such cost for each state that determines future revisions. The [decision margin](/docs/core/foundations/operational-processes#compression) proves exactly when discarding the more expensive histories preserves the test.

## How to test the result and how to be fooled {#experiment}

1. Reproduce the two histories on identical pairs. Check the full feasible region before the next encounter. Exchange only the direction signal between the two copies, holding the other inputs to the switch fixed. Test which signal the update follows. If the device recomputes the bit, intervene at readout.
2. Do not treat elapsed time as independent evidence for preference. At a fixed level $m>0$, histories strictly favoring A require at least $\lfloor(m+1)/2\rfloor$ more recovery shifts than histories favoring B. For B the first coordinate at level $i$ is bounded by both $i$ and $m-i$ by the delay theorem. Summing and exchanging coordinates gives the bound. A clock can imitate the direction of choice in a sample restricted to strict preferences.
3. Increase test difficulty. In the region $2p+q\le n$ an added load distinguishes A from B exactly when $2p+q+1=n$. The minimum $p+q$ is $\lfloor n/2\rfloor$ for $n>0$. Every fixed finite battery of such tests eventually goes blind to the changing standard.

## Scope and verification {#proof}

One step of the Actica and Autogeny realization represents a completed encounter. Its conserved label checks that every record sums to its level of origin. It separates well-formed histories from malformed ones. The same certification also admits constant erasure. The axioms alone do not force the developing branch.

The exchange rate changes while the principle of preserving continuations stays fixed. The origin of felt value and the physical cost of memory remain separate questions.

[How can the source revise what it counts as sufficient evidence?](./principle-revision#review) We now hold the experience fixed and let a single failed use change which extra demands are binding.

Lean checks the [joint test](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCriterionGate.lean), [substitution order](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCriterionOrder.lean), [delay and uniqueness](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCriterionCost.lean), [geometry of prices](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCriterionGeometry.lean), [recording](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCriterionEpisode.lean), [local rule](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCriterionRule.lean), [whole trajectory](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCriterionOrbit.lean), [timing effect](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCriterionClock.lean), [memory compression](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCriterionMemory.lean), [distinguishing loads](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCriterionTest.lean), [additional bit](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCriterionRevision.lean), [realization](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCriterionSource.lean) and [repair of a failed comparison](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCriterionRepair.lean). Verum separately checks [two general implications](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/Criterion.vr) and [finite cases](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/CriterionControls.vr). The [independent simulator](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_criterion.py) exercises the contacts and compares results with Lean.
