---
title: Why keep going?
description: When a future choice requires the original carrier, how a memory can redirect that choice, and what a swap experiment can identify.
---

A device can spend its last pulse starting another device. It can also recover and send the pulse later. Once ready, either device behaves exactly the same. How could we tell **whose future the first device protected**?

Start with a question that has yet to arrive. Tomorrow's answer must depend on tomorrow's input. If the original device must answer, it has to retain the ability to respond in more than one way. This gives a reason to preserve oneself even in a model with no reward for staying alive.

## What a stopped device loses {#signal}

[P] Take the [two coupled carriers](./evaluation-criteria#contact). A pair has a main level $m$, an output level $p$ and a switch. Contact with level $b$ advances a probe $t$ by one if $t\le b$. Otherwise the probe stays put.

* With the switch on, equal levels become $(m+1,g(m))$ and the switch goes off. Unequal levels freeze. The retention function $g$ is fixed and satisfies $0\le g(m)\le m$.
* With the switch off and $p\le m$, the output advances once. An input bit sets the switch **after** the advance. If $p>m$, nothing changes. Under ordinary recovery the switch comes on upon reaching equality.

Call a pair **live** if it changes at every subsequent step under ordinary recovery. To test whether it can answer, supply either of two equal-length sequences of input bits. Read only the final $p$. The bit has no direct way to restart a stopped pair.

[T] Three conditions are equivalent.

1. The pair is live.
2. Its switch is on with $p=m$, or off with $p<m$.
3. Two different answers are possible. After any ordinary delay a live pair needs at most three steps to produce a difference a threshold receiver can read.

For an output still catching up, switch on after the first advance or leave the switch off. After two steps only the second option reaches $p+2$. A ready pair first needs one additional contact to enter recovery. A pair that is no longer live may move once, yet its level is independent of the command. Even a powerful constant signal cannot answer a fresh question.

## The cost of keeping future answers available {#reserve}

[T] If two input words of equal length both leave the pair live, their final states coincide. Only the switch depends directly on the bit, and at any given levels at most one switch setting keeps the pair live. Once lost, that capability cannot be restored by further bits. The argument applies at every step.

[P] Put independent pairs side by side with separate inputs. Allow no replacements, exchanges or repairs. The two replies at a fork must differ in their vectors of output levels at a common deadline. The next test may depend on the reply. Every leaf of the tree must retain at least $b$ live pairs.

[T] A sequence of $k$ binary replies is possible **if and only if** the initial number of live pairs is at least

$$
b+k.
$$

At each fork some branch loses a live pair. Otherwise the two replies would coincide. Following such branches proves necessity under any deadlines. To attain the bound, assign each new reply to a single live pair and let all others recover normally. The construction may choose a common duration of up to three steps per fork. This is a worst-case guarantee. Some paths may cost less.

**Change one condition.** Give the sender a separate way to mark the end of a reply. One ready pair can finish after one or two complete cycles and present $m+1$ or $m+2$, ending ready either way. It can sustain any finite depth. The extra communication channel tells the receiver when to read.

## Whose future is protected? {#conflict}

[P] Now examine a switch inside the device. At a ready pair $(m,m)$ it can keep the connection or open it **before** contact. This is an additional connection beyond the bits of the previous test. Compare the two alternatives on copies. After $d$ ordinary steps following the fork, the output sets the switch of a fresh pair at equal levels $t$ once. The switch comes on if the probe at $t$ moves. There is no return path.

| Action | Original pair | Output at the reading |
|---|---|---|
| Keep the connection | Recovers | $g(m)+d$ |
| Open before contact | Stops for good | $m+1$ |

[T] Through the first recovery inclusive, $0\le d\le m+1-g(m)$, the two actions are exclusive in **who can answer the next question** exactly when

$$
g(m)+d<t\le m+1.
$$

Below this range the receiver can start either way. Above it neither action can start it. Waiting until the first recovery removes the conflict entirely. A later reset can change the readings again. For an immediate test choose $t=m+1$. This is the only threshold the next level can move that the previous level could not.

## How a record redirects the next action {#switch}

[P] Start with a ready pair at zero and an empty counter $x$. After each successful recovery advance the output $p$ probes the first level it cannot move, $p+1$. If the main level can move it and a sensor is connected there, one self-contact increments the counter. Write $W$ for the set of connected levels.

Before the next engagement, try moving a copy of the counter with the main level. If it moves, keep the connection. Refusal opens the switch. Equality conducts. The recording rule, absence of decay and polarity of the wiring are explicit. The mechanism sees no future states, objective or step index.

[T] A completed encounter at level $i$ records exactly the connected thresholds from $g(i)+2$ through $i+1$. Hence the first outward pulse occurs at the first level $m$ satisfying

$$
X_m=\sum_{i=0}^{m-1}\bigl|W\cap[g(i)+2,i+1]\bigr|>m.
$$

The sum is for analysis. The device stores only $x$ beyond the pair. Without a crossing the original pair changes at every step indefinitely. After the first refusal it stays fixed. A fresh pair at $m+1$ is ready if connected for the pulse. With no such receiver the same internal decision simply stops the source.

* One observed threshold never suffices, for any retention function. At least one encounter must record two different levels before a switch.
* Under full erasure $g(i)=0$, any two different connected thresholds of at least two suffice. If there are exactly two, $a<b$, the first refusal occurs at $a+b-1$. Threshold $t$ has contributed $\max(0,m+1-t)$ times by level $m$.
* Full retention $g(i)=i$ precludes a switch. Lower retention can only advance the first refusal in encounter order, yet encounters may last longer. With $W=\{t\mid t\ge4\}$ full erasure gives level 7 and step 36. Retaining $\max(0,i-2)$ gives level 8 and step 30.

## Swap the memories {#experiment}

[T] Run two copies under full erasure for 14 steps. The original pairs have identical physical histories throughout. Now use identical sensors, present threshold 5 without delay and exchange only the records.

| Sensors during exposure | Before the fork | Before exchange | After exchange |
|---|---|---|---|
| 2 and 3 | Ready at 4, record 5 | Receiver continues | Original continues |
| 3 and 4 | Ready at 4, record 3 | Original continues | Receiver continues |

A control record of 4 keeps the original pair. Read both sides immediately. If we wait for the continuing pair to become ready and discard labels and timing, both runs give a ready pair at 5 with the same ordinary future. That observation alone cannot recover the decision.

## How much memory does a forecast need? {#forecast}

[T] One bit can report the next decision. Yet the very same history of the pair up to readiness at level $m\ge4$ is consistent with **exactly $m+2$ different delays** to the first refusal in the following test.

Keep full erasure. From now on connect only levels 2 and 3 on every copy. Each completed encounter adds two to the record and one to the main level. For an initial record $x$, the number of complete encounters before refusal is

$$
D_m(x)=\max(0,m+1-x).
$$

At $m=4$ all delays from zero through five are possible. Even the entire past trajectory of the pair including the switch leaves the delay undetermined when the record and the sensors that produced it are hidden.

To prepare any $x$ from zero to $m-1$, connect thresholds $m+1-x$ and $m+2$. For $x=m$ and $x=m+1$ use $2$ and $2m-x$. The first-refusal formula guarantees that all preparations reach $m$ without switching earlier. These records give distinct delays. All larger records trigger an immediate refusal.

An exact forecast must therefore distinguish at least $m+2$ memory states. Storing $D_m$ itself suffices. A predictor restricted to the original pair's history cannot recover the hidden distinction however far back it looks. This bound concerns the specified future test with two sensors.

## Why reproduce? {#motive-origin}

A source has three units in reserve. Starting a second carrier costs two. Will someone still be able to answer **a question that has yet to arrive**?

* The original carrier is lost. The second remains accessible. A reply costs one unit. Starting the second carrier saves the reply.
* The original remains accessible. A reply costs two units. The same decision makes a reply impossible.

Both situations permit exactly one copy. **What changes the value of the act is what can still be done afterwards.** First we need to know what must survive the loss of a carrier.

### When two working organizations are needed {#motive-fork}

[T] Two states are distinguishable if some probe gives different readings after a finite sequence of actions. Suppose either side can be the sole survivor after separation. The survivor knows its side and receives the question later. All future answers can be recovered from the surviving record exactly when **each record alone separates all distinguishable states**. A collision would require two different answers from the same reading. Conversely, every reachable record then specifies a unique profile of future answers.

With joint access we can store the two bits $u,v$ as $u$ and $u\oplus v$ on separate carriers. Each alone loses different distinctions. At the other extreme, a complete archive may sit idle and need an external executor.

[T] Now let each carrier act. Run the same action sequences on it and on the source. Identify indistinguishable reachable states in each. The resulting systems are isomorphic under the correspondence of histories exactly when **every pair of histories** is distinguishable in both systems or in neither. The history itself defines the correspondence and appending an action preserves it. Even an extra observable distinction breaks this exact match. Such redundancy is permissible if only the source's answers matter. [Proof and examples](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMotiveFork.lean).

### How preparing a copy becomes a goal {#motive-choice}

[P] Take the Autogeny [production port](./selection-of-dynamics#own-goal-port). The source has its description $x$. Production requires a blank, a correct inscription and two units, one for the carrier and one for work. Before contact the source can prepare the inscription and choose one of two actions. With $b=0$ it keeps the whole stock $s+2$. With $b=1$ a successful write leaves $s$. After contact $e$ the original and new regions are accessible according to the flags $h,t$. A load $k$ falls due before the question. The surviving region runs the same response dynamics from the description. Both regions are explicitly equipped to do this.

[T] With a ready inscription the conditions for retaining a reply are

$$
P_0(e)=h\land(k\le s+2),\qquad
P_1(e)=(h\lor t)\land(k\le s).
$$

These follow from the production step and a read of one surviving region. A gain occurs exactly at $\neg h\land t\land(k\le s)$, a loss at $h\land(s<k\le s+2)$. In the [opportunity order](./internal-value#sign), strict advantage requires a gain somewhere and no loss anywhere. With both kinds of contact the opportunity sets are incomparable. There is no assumed contact distribution or exchange rate between opportunities. [Comparison](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMotiveExposure.lean) and [response to any subsequent probe](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMotiveRelay.lean).

[T] Suppose the choice precedes an unknown contact drawn from a finite menu $E$. Write $C_b=\forall e\in E,\ P_b(e)$. During $n$ preparation ticks the writer can advance or wait. Let $W(n)$ mean that it can reach a phase from which the final pulse writes $x$. One plan can cover the entire menu exactly when

$$
R(n)\ \Longleftrightarrow\ C_0\lor(C_1\land W(n)).
$$

Under $C_1\land\neg C_0$, **the deadlines for a future reply are exactly the deadlines for preparing a copy**. Starting at $x<m$ on a dial with $m$ phases and stride $g$, the first sufficient preparation time is $m/\gcd(m,g)-1$. The final write is charged separately. Advancing until ready and then holding meets every feasible deadline without seeing the deadline in advance. Feasibility varies with preparation time exactly under the stated condition with orbit length greater than one. A one-state orbit may require immediate copying. [Derivation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMotiveDemand.lean).

### How a signal forms without a list of threats {#motive-selection}

[P] Start two lines with the same description in separate regions. One conserves its reserve. The other attempts reproduction on each encounter. Both face the same contacts. Each has its own supply and a fresh blank at every trial. Only a line that transmitted a reply can start the next trial. This specifies a wiring. Actica self-application implements it with a paid opening of the pair. The choice requires no preview of the next contact.

[T] After any finite history a line still carries the original description if it replied at every step and is empty otherwise. This yields an observable result. **The reproducing line alone survives precisely when $C_1\land\neg C_0$ holds on the contacts encountered.** The difference between actual consequences supplies a signal that can steer preparation. Observing a successful reply on one side alone cannot supply it. Two survivors and two losses are distinct outcomes, neither of which selects a unique action.

The signal persists exactly while the selected line passes every further contact. A contact favouring only the opposite action leaves both lines empty. A fresh pair facing that very contact selects the other action. Revision needs a retained alternative or a way to regenerate it. Selection on a history by itself gives no guarantee for the next contact.

This is an **instrumental drive to reproduce**. The model supplies a difference in consequences and a way to use it. The arrangement for comparison, replenishment, working executors and the choice of a future reply as the outcome of interest remain premises. A universal urge to reproduce does not follow from the ability to act.

[Pair dynamics](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMotiveSelection.lean), [selection and transfer](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMotiveTransfer.lean), [Verum checks](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ActionMotive.vr). The next question concerns [remembering this difference and experiencing value](../../consciousness/foundations/phenomenal-distinction#motive-access). The [attachment experiment](./internal-value#yardstick-origin) asks how successful reproduction changes the reference for the next action.

## What the foundations imply {#scope}

[T] Actica self-application and certified Autogeny updates realize the same trajectory. Every step preserves the distinction between states with $p\le m+1$ and states with greater overshoot. The certificate allows both indefinite operation and arrest. [Adding binding tests](./principle-revision#promise) for fixed capabilities and offers can narrow authorization. It cannot by itself replace the sole authorized action by a previously forbidden one.

**Continuation is instrumentally necessary when this very carrier must remain able to answer an unknown input.** The experiment changes which carrier retains that ability. This is the operational meaning of goal revision here. An unchanged higher-order mechanism explains the entire switch. The observations establish neither a change in ultimate values nor transfer of identity or a felt desire to live. The foundations allow different wirings and impose no universal duty to maintain any of them.

## Machine checks {#proof}

Lean verifies the [probe](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAimTrace.lean), [local update](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAimMachine.lean), [complete run](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAimRun.lean), [two outputs](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAimFork.lean), [sensor count](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAimThreshold.lean), [timing](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAimTiming.lean), [distinguishability](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAimSignal.lean), [sharp bound and delimiter](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAimReserve.lean), [memory exchange and forecast bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAimGoal.lean), [connection to the foundations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAimSource.lean). Verum independently checks [two logical implications](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/Aim.vr) and [finite circuits](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/AimControls.vr) for thresholds and switching. The general tree induction is in Lean. [An independent simulator](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_aim.py) searches small trees and checks steps and preparations against Lean execution.
