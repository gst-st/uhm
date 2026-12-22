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

## An experiment to separate the explanations {#test}

1. Hide levels, cycle number and external time from the controller. Test full retention, then leave the partner one step further back at the same query index. The appropriate command must change between the matched trials.
2. Exchange the two symbols before engagement and hold the new code throughout the cycle. A comparison with a self-acquired reference survives the exchange. Then exchange them only after registration. The equality decoder should fail on the first probe. Continued operation calls for checking extra channels or a second write.
3. Intervene on the register while holding both levels and the incoming signal fixed. Replace the success reference with the refusal symbol. Check the next two changes and test the outside target range separately on a copy.

Specify the accessible channels, probe order, handling of refusal and checks for hidden memory before the trial. The examiner's clock supplies no input to the device. The results concern this model. These checks provide no data on human experience.

When two actions [open different possibilities](./priority-revision#conflict), which one takes precedence? With a return path we can test how each consequence changes the next comparison.

## Machine verification {#proof}

Lean checks [continuations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaValueStep.lean), the [trajectory criterion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaValueTrace.lean), [coding and memory](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaValueCalibration.lean), [register execution](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaValueBody.lean), the [lower bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaValueBlind.lean), its [attainment](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaValueReplay.lean) and [sign reversal](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaValueSign.lean). Both a working and a stalling controller admit realizations in Actica and Autogeny with one constant organization label. These axioms alone do not select continued activity. Verum independently checks [two general deductions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/InternalValue.vr) and [finite contracts](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/InternalValueControls.vr). [Independent enumeration](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_internal_value.py) cross-checks states of the pair and its register against Lean.
