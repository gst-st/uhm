---
title: What gives a signal its value?
description: How a contact supplies its own reference signal, the exact cost of imitating feedback and two opposite consequences of the same action.
---

A light comes on. The first time it saves an interaction. The next time it brings the interaction to a halt. Even when it saves the pair, one of the partners loses the ability to affect an outside target.

What difference does the signal make to the source itself? Change just one switch. Trace which actions become possible, which disappear and how the device could acquire its own reference for the next decision.

## What the sign measures {#sign}

[D] After an intervention leaves state $z$, let $C(z)$ contain each number $n$ for which the pair can still make $n$ consecutive changes. Allow any subsequent switch decisions. Zero always belongs. If $C(y)$ strictly contains $C(x)$, the change from $x$ to $y$ has **positive sign for continued interaction**. Reverse inclusion gives negative sign. Equal sets mean no difference on this test.

The test retains just the lengths of possible continuations. Paths of the same length, energy costs, the interests of each partner and any feelings are outside this record. Inclusion orders the consequences without introducing utility weights.

## Two events expose an error {#two}

[P] Take the [pair undergoing recovery](./origin-of-need#control). A signal from level $i$ moves a receiver from $j$ to $j+1$ if $j\le i$. Write $m,s$ for the levels of the main carrier and its partner. The switch selects between two operations.

- **On.** Attempt mutual engagement. Both directions are available only at $s=m$. Success gives levels $m+1,g(m)$ and starts recovery. The function $g$ specifies the retained trace.
- **Off.** The main carrier tries to advance its partner. A successful advance sets the next switch signal.

Refusal holds the switch. Retrying a different operation after refusal would require an extra control path. Here the pair has none. For the table assume $0\le g(i)\le i$.

[T] Intervene on the switch just once. The table gives all possible lengths of further motion.

| State | On | Off | Sign of switching on |
|---|---|---|---|
| Partner behind, $s<m$ | Only 0 | Any | Negative |
| Level, $s=m$ | Any | 0 or 1 | Positive |
| Overshoot, $s>m$ | Only 0 | Only 0 | No difference |

While the partner lags, mutual contact fails. Advancing the partner repeatedly brings it to equality. Engaging there opens a gap of at least one again. This gives a single rule that continues for arbitrarily many steps. An extra advance at equality puts the partner out of reach. Both operations are then blocked.

Hence a sharp diagnostic. **Two consecutive changes certify that indefinite continuation was possible from the initial state** under this law. One is insufficient. A wrong decision at equality still produces a first success. The existence of a continuation does not guarantee that every controller takes it.

## When a distinction becomes necessary {#rows}

[T] Start with both levels at zero and engagement on. In cycle $i$ the partner starts recovery at $g(i)$. Each advance of the partner sets a new command. Uninterrupted operation forces the following word in this cycle.

$$
\underbrace{0\,\cdots\,0}_{i-g(i)}\,1 .
$$

A zero requests another advance. A one permits engagement. The table proves necessity because every error precludes a second further change. Conversely, operation continues indefinitely if $g(i)\le i$ at every level and the controller issues these words. The bound on $g$ is itself necessary. At $g(i)=i+1$ the pair starts recovery at equality with engagement off. At a higher remainder even the first advance fails.

With full retention $g(i)=i$, constant one suffices. **A single loss** anywhere along the trajectory forces both decisions within one cycle. A change in the source's own memory has created a distinction that matters for its next act. It remains to tell feedback from a schedule.

## How the source gets a reference {#sample}

After the partner advances to $s\le m$, a forward signal would still pass for every such $s$. Its response is identical on both sides of the required decision. The partner's return signal can act on the main carrier only at $s=m$.

[P] Assume that refusal can be read without another displacement. This channel needs a physical implementation. Success and refusal produce two distinct symbols from an arbitrary alphabet. Their assignment can change between cycles. The outgoing result of an engagement and the return probes until the next engagement share one code.

At engagement the device stores the symbol of the success that just occurred. The register may start with any content. After each advance the device compares the return with this sample. A match enables engagement. A mismatch keeps recovery active. Only the trace and the current symbol reach the decoder.

[T] Consider devices with a fixed encoder $E$ and decoder $D$. If at least one cycle loses some trace, **operation under every such code** is equivalent to the following rule for all symbols $u,v$.

$$
D(E(u),v)=1\quad\Longleftrightarrow\quad u=v .
$$

Here the alphabet contains at least two symbols and $g(i)\le i$ at every level. Any symbol $u$ can occur on success, so the diagonal must enable engagement. Any two different symbols can stand for success and refusal in the cycle with loss. A mismatch must then retain recovery. Together these two tests prove sufficiency.

This has a memory cost. Although there are **only two decisions**, under unknown coding the register must distinguish every possible reference symbol. If $E(u)=E(v)$ for different $u,v$, a current reading $v$ requires two different decisions on the same decoder input. Storing the symbol itself and testing equality suffices. The lower bound need not apply if the code is known in advance.

The source acquires a reference from its own completed action. The writing mechanism, access to the reply and the ability to compare are explicit premises. The comparison rule is forced within the stated device class. Assembly of the register itself from an arbitrary initial medium remains open.

## The price of imitation {#clock}

With complete erasure, $g(i)=0$, the observed command stream is $1\mid01\mid001\mid0001\mid\ldots$ The separators are for the reader alone. Could a blind machine generate the same record? It has a fixed start, one deterministic state transition per query and a single output bit. There is no clock or other input.

[T] For cycles 0 through $N$ inclusive, with two changes checked after the last command, the exact minimum number of states is

$$
1+\frac{N(N+1)}{2}.
$$

Before the last block the machine has already emitted $T=N(N+1)/2$ commands. The states at positions 0 through $T$ must all differ. A repeated state would make the final run of $N$ zeros start earlier as well. From every earlier position a one occurs sooner. The bound is attainable. After emitting the first zero of the last block, return to the start of the preceding block and replay its $N-1$ zeros followed by one. For $N=0$ one state suffices.

No finite blind machine passes at every horizon. Every finite record admits a long enough imitation. A free external counter or another state input changes the problem.

## A second reversal of sign {#outside}

[T] Compare the same two interventions at $s=m$. On separate copies after the first action, send a signal **from the partner** to a fresh target at $t$.

| Choice | Levels after the action | Targets the partner can move |
|---|---|---|
| Enable engagement | $(m+1,g(m))$ | $t\le g(m)$ |
| Keep recovery active | $(m,m+1)$ | $t\le m+1$ |

Engagement preserves every future length of joint activity. At the same time it deprives the partner of the ability to move any target in the interval $g(m)<t\le m+1$. For $m=3$ and $g(3)=1$ these are levels 2, 3 and 4. Test the outside target separately, without feeding it back into the pair.

One primary operation gives **two strict, opposite orders**. Even a principle of keeping options open has to specify whose options and which interactions count. Choosing between them takes further premises. [UHM ethics](/docs/consciousness/ethics-meaning/value-consciousness) examines the grounds for that choice. [Felt valence](./origin-of-need#order) requires independent first-person comparisons.

Vary the timing of the consequence while leaving the scheduled signal unchanged. A sign change tied to that consequence and a sign change tied to the clock can coincide on the original schedule. Delay separates them only if the delay itself does not alter the comparison.

## How can one move carry opposite signs? {#own-goal-sign}

Two [agents from a single source](./selection-of-dynamics#own-goal-port) have the same task. Both are preparing to write. Set their dials to the same reading. Should they take the same step?

**[D]** Let $F$ be a preparation step and $P$ the test for readiness to act successfully. At every tick a side can advance or hold. Collect all deadlines by which it can become ready from state $z$.

$$
W(z)=\{n\in\mathbb N\mid\exists k\le n,\ P(F^k z)\}.
$$

Zero means the action is available now. This test measures time until an outcome becomes available. The [continuation test](#sign) measured how long activity could last. The same inclusion order applies to both sets.

**[T]** Compare advancing and holding for one tick each. The classification is exhaustive for any deterministic step with decidable readiness.

| Effect of advancing | Exact condition |
|---|---|
| Gains deadlines | Currently unready but readiness is reachable |
| Loses deadlines | Ready now, unable to act immediately after the step |
| No change | Readiness persists or is unreachable |

The proof is short. Before readiness, advancing brings the first attainable success one tick closer. Losing readiness removes deadline zero. If success is unreachable, both sets are empty. For instance, no phase change by itself can produce a copy without a blank.

One rule meets **every feasible deadline at once**. Test readiness, hold on success and advance otherwise. Any stationary rule with this guarantee must agree wherever the comparison is strict. A tie leaves a choice. For a finite table a partial sensor suffices exactly when no reading merges states requiring strictly opposite actions. The general case requires a decidable rule separating these demands.

### Why a phase reading can be insufficient {#own-goal-conflict}

**[T]** In the working-pulse experiment let $d>1$. Call the two return lengths in pulses $L>R>1$. After $t$ ticks of preparation, advancing helps the left side and costs the right side immediate readiness precisely when

$$
R\le t+1<L .
$$

This occurs along the trajectory from a single birth. A separate intervention sets both dials to the right side's ready phase. The right side must hold and the left must advance. Both settings are reachable. No shared table receiving only the number on each dial can choose both actions correctly. A local readiness check suffices.

### When interests diverge {#own-goal-stock}

**[P]** Give each side its own blank. Pool the material for production with no further deposits. Both sides now have a claim on the same stock.

**[T]** If both can prepare in time, both copies can be produced exactly when at least four units are available. With two or three units, compare two allocations. Give the first side two units and the other the remainder. Then swap the shares. Each side has attainable deadlines for its own reproduction under one allocation and none under the other. The signs are opposite. Deferral cannot change the balance. If the opportunity sets coincide, a symmetric deterministic rule seeing only these sets cannot pick a sole recipient.

This gives a test of significance **for a particular bearer**. The consequences differ even if the total number of copies is the same. Reproduction is an explicit choice of opportunity to test. The necessity of that end, the experience of value and the fairness of an allocation would require further premises.

The [experiment](../../reference/falsifiability#own-goal-trial) separates these mechanisms. Lean checks [opportunity order and observation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOwnGoalValue.lean), [feasible deadlines](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOwnGoalWindow.lean), [opposed actions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOwnGoalConflict.lean), [shared stock](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOwnGoalClaims.lean) and [the link to production](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOwnGoalSynthesis.lean).

## How a source acquires and revises its own standard of value {#yardstick-origin}

Yesterday the first of two preparations worked better. Today the second does. The offers and reserve are unchanged. **Between trials the source modified the device that will execute the next step.** Can we trace the initial reference, the discovery of an error and what survived the revision?

Separate three things. A sample of success identifies what happened. A working reference tells the source which state to act from. An order on opportunities compares even states never encountered during calibration. A change in one can be mistaken for a change in another.

### The first sample {#yardstick-sample}

[P] Start with [paid reproduction](./continuation-goal#motive-choice). The original region carries its own description $x$. On the first self-application a direct connection feeds it to the writer. Success and refusal return two distinct symbols. The reader does not know their assignment. There is a material connection to the new region. The first symbol can be stored only where a second carrier has actually appeared.

[T] With a blank and a payment of exactly two units, the write succeeds and leaves a sample. An occupied site or a different payment leaves no sample. An unknown exchange of symbols makes an isolated reading ambiguous. After launch the reader can compare a new reading with the sample. Across a code change this remains correct for both outcomes precisely when the success symbol stays the same and refusal is distinct from it. [Proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaYardstickPort.lean).

This supplies a reference for recognizing an event. The orientation comes from a physical asymmetry. Only one outcome leaves a second working region. Distinguishing two symbols alone singles out no desirable outcome. The importance of a write for a later reply is tested separately by [loss of the original carrier](./continuation-goal#motive-selection).

### How a successful act becomes obsolete {#yardstick-loop}

[P] After launch two carriers jointly advance the writer. It has $m$ positions with $0\le x<m$. Each connected carrier with the same description contributes $g$ to the displacement. The coupling law is the same in every trial. With $k$ participating carriers one pulse acts on phase $z$ by

$$
F_k(z)=(z+kg)\bmod m.
$$

The writer receives the **output** of this pulse. Only the source's own description is accepted. Every trial has a blank and a separate offer of payment. The costs of a failed attempt, storage and attachment are unspecified. Addition of emissions and retention of the original description are properties of this apparatus.

1. The source starts with its own reading. If the write fails, the next step starts from the position just reached.
2. On success it stores the position **before** the pulse. The position afterwards is the same $x$ on every success.
3. On the next trial the newborn joins the group. The source tries the stored position again. If it fails, the source restarts at its own reading and scans again. In the control circuit the newborn stays disconnected.

[T] A single binary action implements these transitions under repeated Actica self-application. The Autogeny birth law checks admission of the new region. For $k$ carriers the initial scan ends in $m/\gcd(m,kg)$ attempts including the successful one. The unique recorded phase is

$$
r_k=(x-kg)\bmod m.
$$

The formula is used in the proof. The source records the phase actually tried. Connecting another identical carrier invalidates the old reference exactly when $m\nmid g$. Refusal costs one trial before the new scan. Producing the same copy and keeping it disconnected leaves the reference intact. The claims hold for every finite series with supplies for each attempt.

[Action and storage](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaYardstickLoop.lean), [first acquisition and revision](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaYardstickFormation.lean), [trajectory from the first self-application](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaYardstickGrowth.lean).

### When the order of preference itself changes {#yardstick-order}

[D] Freeze the group during a test. Compare two offers of starting phase. Before a required write the source may wait or advance. Let $W_k(z,n)$ mean that starting at $z$ the source can meet a preparation deadline of $n$ ticks. Define

$$
u\succeq_k v\quad\Longleftrightarrow\quad
\forall n\ge 0,\ W_k(v,n)\Rightarrow W_k(u,n).
$$

Strict advantage needs at least one deadline met only from the first phase. When [a future reply requires a copy](./continuation-goal#motive-choice), scoring only the ability to answer a question yet to arrive yields the same order. If the original can already handle every contact, preparing a copy loses this role.

[T] During preparation let the writer stop on matching the phase sample and advance otherwise. With the acquired reference it meets **every attainable deadline from every starting phase**, including phases outside the calibration trajectory. When $m\nmid kg$ any erroneous sample can be exposed in one tick. Start from the correct phase. The mistaken controller moves past it and misses the write. When $m\mid kg$ every phase stays in place and a transplant goes undetected.

There is a strict reversal for the two fixed offers $r_k,r_{k+1}$. Before attachment the first meets all deadlines, the second misses immediate delivery. After attachment the roles reverse. This happens exactly when the new carrier contributes a nonzero displacement modulo the number of phases. [Reversal criterion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaYardstickChange.lean) and [transfer proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaYardstickUse.lean).

**A reversal can also occur away from both references.** With $m=8,\ x=1,\ g=1$ the first feasible deadlines are as follows.

| Active carriers | Reference | From phase 5 | From phase 3 | Starting phases that can succeed |
|---|---|---|---|---|
| 2 | 7 | 1 | 2 | 4 |
| 3 | 6 | 3 | 1 | 8 |

With one tick available, initially only phase 5 works, then only phase 3. Both require preparation in both regimes. Even the number of starting phases that can ever succeed has changed. Relabelling the phases would preserve that number.

### Why growth can narrow the options {#yardstick-period}

[T] As copies join, **the entire order** returns after $d$ attachments exactly when

$$
L\mid d,\qquad L=\frac{m}{\gcd(m,g)}.
$$

If the order returns, its unique best phase agrees, forcing divisibility. Conversely that displacement gives the same action at every phase. The unit of the count is an attachment. Time intervals between attachments can differ.

When $L\mid k$ the source can reproduce immediately from home. At the same time **all other starting positions are useless at every deadline**. If $L>1$ the next attachment reopens at least one of them. Effortless reproduction in familiar conditions can therefore coincide with the sharpest loss of flexibility. This result concerns synchronous addition of emissions. [Period and collapse](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaYardstickPeriod.lean), [check along the actual model trajectory](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaYardstickOutcome.lean).

### Reviewing a judgment without a circular dial {#yardstick-review}

[T] Allow arbitrary actions and questions, deterministic dynamics and a physically recognizable positive answer. To replace state $v$ with $u$, first check preservation of all current positive answers. Call this relation $R_0$. Then apply the same revision to every pair

$$
R_{n+1}(u,v)\iff R_n(u,v)\ \land\
\forall a,\ R_n(a(u),a(v)).
$$

After $n$ revisions this covers exactly the common continuations of length at most $n$. A first loss at the next step supplies a refuting sequence of length $n+1$. Once the relation stops changing **on all pairs**, it is the greatest preorder preserving positive answers and closed under every further action. Mutual replaceability coincides with Autogeny's indistinguishability by all future answers. In the writer, the action is a preparation tick using the stored sample and the question is a real write on a separate trial. This gives precisely the deadline order.

If $N$ representatives cover every kind of future behaviour, $\max(0,N(N-1)-1)$ revisions suffice. A shortest refutation cannot repeat an ordered pair of behavioural types, and two identical types cannot separate later. With complete finite menus of actions and questions a witness can be found by enumeration. With no bound on the number of types there is no uniform finite depth. [Order and fixed point](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaYardstickOrder.lean), [bound and witness search](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaYardstickBound.lean).

**Extending a test can revoke permission but cannot reverse a strict preference** while all earlier tests and their outcomes are preserved. The earlier witness of advantage is still there. In the copying experiment the answer to an old test changed. This separates correcting a judgment from rebuilding the source.

Preservation of opportunities is the explicit comparison principle. The source acquires and revises a concrete reference implementing it. Self-application also permits the disconnected circuit. It does not compel every possible source to prefer continuation or feel success as pleasure. [Discriminating experiment](../../reference/falsifiability#yardstick-trial).

## An experiment to separate the explanations {#test}

1. Hide levels, cycle number and external time from the controller. Test full retention, then leave the partner one step further back at the same query index. The appropriate command must change between the matched trials.
2. Exchange the two symbols before engagement and hold the new code throughout the cycle. A comparison with a self-acquired reference survives the exchange. Then exchange them only after registration. The equality decoder should fail on the first probe. Continued operation calls for checking extra channels or a second write.
3. Intervene on the register while holding both levels and the incoming signal fixed. Replace the success reference with the refusal symbol. Check the next two changes and test the outside target range separately on a copy.

Specify the accessible channels, probe order, handling of refusal and checks for hidden memory before the trial. The examiner's clock supplies no input to the device. The results concern this model. These checks provide no data on human experience.

When two actions [open different possibilities](./priority-revision#conflict), which one takes precedence? With a return path we can test how each consequence changes the next comparison.

## Machine verification {#proof}

Lean checks [continuations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaValueStep.lean), the [trajectory criterion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaValueTrace.lean), [coding and memory](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaValueCalibration.lean), [register execution](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaValueBody.lean), the [lower bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaValueBlind.lean), its [attainment](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaValueReplay.lean) and [sign reversal](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaValueSign.lean). Both a working and a stalling controller admit realizations in Actica and Autogeny with one constant organization label. These axioms alone do not select continued activity. Verum independently checks [two general deductions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/InternalValue.vr) and [finite contracts](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/InternalValueControls.vr). [Independent enumeration](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_internal_value.py) cross-checks states of the pair and its register against Lean.
