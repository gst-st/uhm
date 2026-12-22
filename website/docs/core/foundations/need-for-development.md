---
title: When continued action requires development
description: How a contact spends its own preconditions, why three sites suffice to detect cycles, and how much time a lost trace costs.
---

Two identical carriers can fire only together. A contact changes one and takes the other temporarily out of service. Before the next contact they must form a pair again. Yesterday's partner is already one step behind.

**The source has changed the conditions of its own continuation.** We can now intervene. Damage the trace on the resting carrier and leave everything else alone. Will contact cease? Can action rebuild the trace? Could the source avoid the need to develop by repeatedly returning to a familiar state?

The answers can differ even for sources that show exactly the same displacement on every self-application.

## What counts as a need? {#meaning}

We use a causal test. The intact device performs further contacts. Change a specified part of the same device and the number of remaining contacts becomes bounded. We assign no value to survival and assume no felt need or preference for the future.

[Actica and Autogeny](./renewed-development#closure) place different conditions on the availability of an operation, its execution and the preservation of organization. We study two models. A network reveals when local interactions force the system beyond any fixed level. An autonomous pair lets us derive which trace the next contact requires.

## Two changes on a finite network {#contact}

[P] Take finitely many sites, directed links and a firing table $F(x,y)$. Command $x$ advances load $y$ by one if $F(x,y)$ holds and leaves it alone otherwise. Check two properties of the table.

* Every level acts on itself, $F(i,i)$.
* If a command works on a given load, it works on every smaller load. No monotonicity in the command is required.

Each site is vacant or carries a natural number, including zero. A link admits the following events.

| Condition | Before | After |
|---|---|---|
| Write into a vacancy | $(x,\varnothing)$ | $(x,z)$ |
| Both directions fire | $(x,y)$ | $(y+1,\varnothing)$ |

The second row retains the result of applying $x$ to $y$. Output placement and the release of the second site are part of the apparatus. An exact write gives $z=x$. The growth bound allows any write relation. Waiting does not count as an event.

[T] With exact writing, **each event enables another on the same link**. A merge leaves one carrier and a vacancy. A write creates two equal carriers. Given a first event, we can construct continuations of every finite length. No instruction to pursue growth appears in these rules. Executing an enabled operation is a separate issue.

Disable all writes. Each remaining merge reduces occupancy by one. A network of $N$ sites now permits at most $N$ further events. The need for renewal follows from accounting for carriers alone.

## Three sites settle the cycle question {#cycle}

[T] Under the two table conditions above the following statements are equivalent.

1. In the [reciprocal choice problem](./acquired-observation#choice), reverse action is available at every start and every reachable position has exactly one productive move preserving it.
2. The firing rule is $F(x,y)\iff y\le x$.
3. No finite network, even one with faulty writes, returns to the same full configuration after a positive number of events.
4. With exact writing the following two-event return on three sites is impossible at every level $i$.

$$
(i+1,\varnothing,i)
\longrightarrow (i+1,i,i)
\longrightarrow (i+1,\varnothing,i).
$$

The right carrier fills the middle. The left then interacts with the middle. This second event is possible precisely when $F(i,i+1)$ holds, since the command $i+1$ already works on $i$. Any command that reaches too far must reach the very next level. Thus any deviation from statement 2 yields this short cycle. With just two sites and exact writing no firing table can produce such a cycle. After each event the pair contains either one carrier or two equal ones. All subsequent events obey the restrictions of statement 2.

The test ranges over all levels. Without further structure a finite set of rows cannot certify the whole infinite table. For instance, a threshold $p(i)$ in the rule $y<p(i)$ can equal $i+1$ up to any chosen cutoff and $i+2$ beyond it. The [Actica family](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSelective.lean) admits both choices. Even knowing every response to self-application cannot tell the laws apart.

**What if the command can skip a load?** Add only $F(0,2)$ to the unit law. Every adjacent test still passes. Yet the same two links permit a [four-event return](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCarrierGap.lean).

$$
(2,0,0)\to(1,\varnothing,0)\to(1,1,0)
\to(2,\varnothing,0)\to(2,0,0).
$$

The far response allows the first merge. The last write uses the right carrier. This is why downward closure must be checked before using the short test.

## Why levels must grow {#rank}

[T] To prove the missing implication from 2 to 3, observe that mutual firing now requires equal levels. Seek nonnegative integer weights, zero for a vacancy, whose sum strictly increases on each event. Exact writing requires $w(0)\ge1$ and merging requires $w(i+1)\ge2w(i)+1$. Taking equality gives the least possible scale.

$$
w(i)=2^{i+1}-1,\qquad w(\varnothing)=0.
$$

A merge adds one. A write adds the weight of whatever it wrote, even in error. Let $P_0$ be the initial sum. If all levels **at the end** of a path of $t$ events are at most $B$, then

$$
P_0+t\le N(2^{B+1}-1).
$$

This rules out cycles. Every infinite execution eventually exceeds any fixed ceiling and stays above it in its highest occupied level. The bound works for any order of contacts, even if the network temporarily reached higher levels and then lost them. Minimality concerns the specified class of weights. The time bound need not be tight for each network.

Growth has an operational meaning. A carrier at $i>B$ distinguishes inputs $i$ and $i+1$ through the refusal bit. Every command up to $B$ fails on both. Demonstrating the distinction requires access to that carrier as a command, prepared inputs and a reading during contact. The network need never run that experiment itself. The weight measures no physical energy. Each of the finitely many sites admits unboundedly many states.

## How the next partner is made {#pair}

[P] Remove the built-in copy operation from an isolated pair. Keep the [unit contact law](./acquired-observation#choice), an active or resting status and a local trace $g(i)$ at the resting site. The function $g$ sees only that site's level before release. It cannot inspect the main carrier.

Start with two zeros. Active partners interact only if both directions fire. From $(i,i)$ this produces an active $i+1$ and a resting $r=g(i)$. The main carrier now acts on the remainder. A displacement immediately reactivates the second carrier. A refusal leaves the pair as it was. Two active carriers unable to fire mutually also stay put. The device receives no external commands, clock or branch selection.

[T] **The first $2n+1$ ticks all change the state if and only if $g(i)=i$ for every $i<n$.** To make another joint contact, the remainder must advance by one and arrive at $i+1$. Starting too low leaves unequal active partners. Starting too high overshoots or prevents reactivation altogether. The only solution is to retain the previous level. The ordinary contact then makes the new partner.

With $g(i)=i$, activity continues autonomously. Change only the storage law to $g(i)=\min(B,i)$. Full states agree through tick $2(B+1)$. From tick $2(B+1)+2$ the second pair stays forever at $(B+2,B+1)$ with both carriers active. Both are still present. What has been lost is their ability to act together.

## The time cost of forgetting {#trade}

[P] Change the reactivation rule. After each displacement, test whether both directions can fire. If they cannot, keep the site resting and allow another attempt. This extra test has a cost. We count recovery attempts including the test. The device never receives the time limit $H$ used to assess it.

[T] With the main carrier at $i+1$, a remainder $r$ can restore the pair within $H$ attempts exactly when

$$
r\le i<r+H.
$$

One remainder covers an interval of length $H$. Suppose the local store can yield at most $M$ distinct remainders across the first $n$ levels. An encoding that guarantees recovery at all these levels exists **if and only if**

$$
n\le M H.
$$

The interval cover proves necessity. For $H>0$ storing the start of a block, $g(i)=H\lfloor i/H\rfloor$, proves sufficiency. For instance, 12 levels and 3 attempts require just four values, 0, 3, 6 and 9. No encoding with three values works.

Complete erasure, $g(i)=0$, requires $i+1$ attempts for the next recovery. Accurate storage and repeated work can therefore produce identical final results. Varying the time allowance distinguishes them. In either case the main carrier keeps its own level. $M$ counts only possible values of the remainder before recovery.

## What the primary foundations imply {#scope}

[T] For every storage law the autonomous pair admits a realization satisfying all 13 Actica axioms and A5 injectivity. Its actual trajectory agrees with the orbit of a certified Autogeny update. The preserved organizational label in this witness is constant. Consequently the certificate accommodates both continued development and eventual arrest. It gives no guarantee that a particular skill survives.

An action can create the need for its successor by spending the conditions that made it possible. Renewal then becomes necessary for further contact. Development becomes necessary when those same contacts preclude indefinite reuse of any bounded repertoire. The origin of this physical organization, the occurrence of a next tick and the emergence of a felt need remain separate questions.

Can the cycle arise before there is a switch? The [meeting criterion](./origin-of-need#formation) starts from two one-way actions. It identifies when the cycle recurs regardless of which carrier moves first.

Measure the next available contact as well as the present gain. Two actions can tie on immediate output while only one restores the condition needed for a repeat. This establishes a requirement relative to the repeated task. The [origin of a reported need](/docs/core/foundations/origin-of-need) requires a separate comparison.

## A discriminating trial and verification {#experiment}

[Protocol] Fix the allowed links, level range, intervention time, test cost and recording method in advance. Compare the two laws first on equal carriers and then on the three-site configuration at adjacent levels. Next restrict retention while leaving contact unchanged. With immediate activation a precise arrest time is predicted. With retries, measure attempts until recovery. Exceeding $M H$ calls for checking access to extra state, uncounted contacts or displacements exceeding one level. This tests a model. Claims about nature require independent physical data.

**Verification.** Lean covers [contacts](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCarrierNeed.lean), [accounting](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCarrierCost.lean), [cycle detection](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCarrierCycle.lean), [minimal site count and new probes](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCarrierFrontier.lean), [the autonomous pair](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRecontact.lean), [retries](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRecontactTime.lean), [storage](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRecontactCapacity.lean) and [the axiomatic bridge](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRecontactBridge.lean). Verum checks [two general steps](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/CarrierNeed.vr) and [finite tables](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/CarrierNeedControls.vr). A separate [execution test](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_carrier_need.py) compares Lean dynamics against an independent calculation.
