---
title: When does a source forget its starting age?
description: Feedback generates a scale law. A last loss obstructs it. A second test separates the law from the reproductive advantage of observing it.
---

Suppose a source can transfer two steps at once, except on a step where it can transfer only one. Which matters more for a common law of motion, a disturbance that returns forever or one that happened just once?

In the dynamics below the **single loss** can be decisive. Start before it and the source loses a lead it can never recover. Start after it and the lead persists. If the loss keeps returning, both starts eventually meet it. The same law can then describe both. Whether an observer can use this agreement to leave more descendants is a separate, measurable question.

## Two ways to reuse an action {#feedback}

[T] Use the [ordered ray](./source-selection#basis) of the preorder realization of Actica. Let $m(i,j)$ be the stage produced by command $i$ on signal $j$. Agreement of actual Autogeny production with self-application on this ray gives $m(i,i)=i+1$. A-4 and the action on arrows give monotonicity in the signal. We separately require monotonicity in the command and retention $m(i,j)\ge j$. The [bridge](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRenewalAccess.lean) spells out where each property enters.

[T] Route the response back into the **command** input. The signal renews itself. This choice of connection is a physical premise. There is no spatial grid or prescribed upper step in the recursion.

$$
u_0=i,\qquad u_{t+1}=m(u_t,j+t).
$$

[T] Call the response settled if for each input pair there is a stage after which $u_{t+1}=g(i,j)+t$ holds forever. The time to settle may vary. Subtracting the elapsed renewals measures what the interaction preserved. The resulting table $g$ can differ from the original table $m$.

[T] To test the resulting law, route the response into the **signal** input instead. The command now renews itself. Write $v_0=j$ and $v_{r+1}=g(i+r,v_r)$. At width $b>1$ and common origin shift $s\ge0$ let $Q(x)=\lfloor(x+s)/b\rfloor$. The test is

$$
Q(v_b)=g(Q(i),Q(j)).
$$

## The last loss theorem {#last-loss}

[T] For the same relative placement, vary the starting age $a$. The command keeps its own pace at that age if $m(i+a,j+a)=i+a+1$. Call any failure of this equality a loss of tracking, including an overshoot. Write $H(i,j)$ if the equality holds at every age.

**[T]** Given a settled response, the following three statements are [equivalent](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaLastLoss.lean).

1. An exact scale exists for every pair and shift at some common width and block duration.
2. No placement has a final loss. For every $i,j,s$, the implication $H(i+s,j+s)\Rightarrow H(i,j)$ holds.
3. The scale test holds at **every** integer width greater than one with duration equal to width.

[T] Why does a single failure matter? When the command starts ahead, its lead can only fall. When it starts behind, the first interaction leaves at most one step of lag. Joining the diagonal is irreversible. Consequently $g(i,j)=i+1$ holds exactly when $H(i,j)$ holds. Agreement across scales forces $g(i+1,j+1)=g(i,j)+1$. A last loss contradicts this identity.

[T] In the converse direction, the settled output keeps pace on the entire remaining tail. Absence of a last loss extends that statement to the start. Feeding the settled law through the same feedback therefore leaves it unchanged after removal of elapsed steps. In particular, the set of surviving nonnegative leads is an initial interval. For each finite experiment the surviving lead is the largest member of the interval within the initial lead. The [feedback proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRenewalFeedback.lean) derives the shifted scale identity by composing those responses.

## Why would the response settle? {#modes}

[T] Suppose an internal context has $N$ possible modes. Equal modes lead to equal next modes. At a fixed relative placement, the signal's mode determines just the answer to the tracking test. The stages remain unbounded. Even the magnitude of a failed response need not repeat. A mode must recur among the first $N+1$ visits. After the transient, failures for any given placement either disappear or recur within a cycle. Each recurring loss reduces a positive lead by at least one. The [finite context theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRenewalModes.lean) constructs the settled response, carrying the actual state through the transient.

[T] In this class, absence of a last loss is equivalent to a uniform return bound $B\le N$ for every loss that occurs. Reversible mode updates suffice because they leave no transient. Irreversible updates also work if their transient introduces no last loss. With a bound $B$, the response is stable by

$$
T\ \ge\ B\bigl(1+\max(i-j,0)\bigr),\qquad g(i,j)=u_{T+1}-T .
$$

[T] Two [checked examples](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRenewalExamples.lean) use $m(i,j)=\max(j,\min(i+1,j+L_j))$. Alternating $L_j=1,2,1,2,\ldots$ breaks every exact scale of the raw operation. The settled law agrees at all widths and advances by at most one. Instead set $L_j=2$ everywhere except for a single one at an arbitrary age. The response still settles, yet no exact scale exists. Duration of observation before the loss cannot rule out that second source.

## When does observing a law pay for itself? {#offspring}

[T] Consider the branch where a command can slow the settled signal. Precisely $H(0,1)$ selects this branch. A controller has at most $n+1$ reports. It must support reuse in both input roles and renewal. By the [finite instrument theorem](./source-selection#instrument), equality of reports then has the form $c_k(i)=\min(i,k)$ up to relabelling, for some $k\le n$. Call a pair compatible if its current report always supplies a resource for the certified next stage and distinguishes its settled law from every other forward law in the braking class on the same calibrated ray.

[T] Fix any $A\ge n$ in advance. Present two neighbouring preparations $(A,0)$ and $(A+1,1)$ to two oppositely oriented contacts. A parent can leave one child at each contact whose orientation matches its response. Each child inherits its parent's response program. The initial population contains both constant responses and a detector for each individual label. All labels are represented before calibration. A failed renewal leaves no children. All descendants receive the same opportunities at every generation, without crowding or mutation.

[T] By scale consistency the two outputs are $z=g(A,0)$ and $z+1$. Distinct reports occur precisely when $z<k$. The response profile makes this equivalent to $g(k,0)<k$, the criterion for identification. Identical reports let each parent occupy just one of the two contacts. With different reports one of the inherited programs occupies both.

**[T]** The [lineage theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRenewalLineage.lean) counts all descendants. At generation $t$ a compatible population has at least $2^t$ descendants. A population unable to identify its law has at most $n+3$. A failure of supply empties the lineage at the next generation. Against either witnessed defect, for every fixed factor a compatible population eventually exceeds that factor times its competitor at every subsequent generation.

[T] Turn the two contacts the same way and keep successful renewal. A constant response can now occupy both. Neither population can outrun the other by every fixed factor. This control isolates the source of preferential reproduction. The distinction must change what can actually be copied. Actica and Autogeny alone do not require this arrangement.

## The cost of waiting {#clock}

[T] A raw sensor after $T$ extra renewals receives $z+T$ and $z+1+T$. Once settled, discrimination requires $z+T<k$. Waiting for the uniform bound $T\ge B(A+1)$ always erases this contrast at the finite port. A source can have an exact law that becomes invisible precisely when the observer has waited long enough to trust it.

[T] A [matched clock](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRenewalAccess.lean) resolves this case. If the raw port can emit one pulse per stage, cancel each of the first $T$ pulses with a clock pulse. Only the remainder advances the finite display. The source must supply the raw pulses, the shared clock and the commanded trials. A certified fixture prepares the two trials. Each lineage then supplies its own renewals using its current reading. A successful production must realize the intended successor. A calibration failure and an extinct population are distinct outcomes.

[T] In the explicit unit-step realization with full cell readout, stage $i$ requires the unique resource $a_i+1$. An expanding population with such a finite controller exists exactly when

$$
n\ge 2\quad\land\quad \forall i\ge n,\quad a_i=a_n .
$$

[Two observed products](./reciprocal-contact#route) can determine the feedback wiring. [Reciprocal production](./reciprocal-contact#contact) explains when the opposed demands in this experiment arise.

Use the same sequence of disturbances in two trials. Feed the second trial the first trial's corrective actions in their original order, then perturb its initial state. Compare this replay with live feedback from the same changed starting state. A discrepancy can reveal dependence on current feedback even when the action frequencies agree.

## A discriminating experiment {#experiment}

[P] Fix the mode bound independently, hold back starting ages and widths, and record both input roles separately. Compare a recurring loss with one isolated loss. For the same renewal supply cross two controls, opposite versus parallel ports and raw versus clock-matched readings. Count every founder and every failure. Test the predicted loss of contrast at the deadline. A disagreement challenges the whole protocol. A finite trace by itself cannot certify that a future last loss is impossible.

Lean checks the scale and population theorems, including the end-to-end production example. [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/RenewalFeedback.vr) independently checks order transport through feedback, uniqueness of the greatest surviving lead and the contact conflict for a shared report. Finite controls exercise [transient modes and lineages](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_renewal_lineage.py) and [periodic responses](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_renewal_feedback.py). These are mathematical models and reproducible computations. A physical application needs an independently identified source, coupling and resource process.
