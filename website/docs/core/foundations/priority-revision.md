---
title: What makes a priority change?
description: Keep the action, the outcome and the recovery time fixed. A single trace of the losing option separates persistence, indecision and reversal.
---

Two partners can help each other. Their next move will put a new target within reach of just one of them. Who gets the opportunity?

Consider three trials. Keep both partners, their first move, its outcome and the time it takes them to recover exactly the same. Change just one trace inside the source, the trace of the option that **lost**. At the next encounter the source can repeat its choice, fail to resolve the conflict or prefer the other option.

We can derive all three outcomes. We can also tell how long this mechanism can keep revising the order before it settles into a fixed pattern.

## What is at stake {#conflict}

[P] Keep the [unit contact law](./internal-value#two). A signal at level $s$ advances a receiver at $t$ by one if $t\le s$. Otherwise the receiver stays put. Write $H(s,t)$ for the result. At equal levels $m$ the pair has two available actions. On mutual engagement the partner retains a remainder $0\le g(m)\le m$.

| Action | Levels immediately afterwards | Who can move a target at $m+1$? |
|---|---|---|
| A. Engage both carriers | $(m+1,g(m))$ | Main carrier alone |
| B. Advance the partner | $(m,m+1)$ | Partner alone |

[T] Test each output on a separate copy of the target. In A the partner falls short. In B the main carrier does. Neither set of attainable (carrier, target) pairs contains the other. Forget which carrier acts and the greatest attainable target is identical.

[P] Another trial requires a return path. With [one-way recovery](./internal-value#outside), B ended all further activity. Here either carrier, when ahead, can advance the other up to their first meeting. This takes exactly the gap in levels in successful contacts. Removing the return path changes the experiment.

## The first choice {#choice}

[P] Give each opportunity a trace. Its link to a particular output determines what the trace refers to. The two traces try to move each other simultaneously from the same pre-contact state. The trace that moves its counterpart while staying put releases its action. This is a property of the switch. Wiring the switch to the displaced side instead would reverse the order just as symmetrically.

[T] Level $x$ can reach receivers from zero through $x$. Three tests therefore agree. The first trace moves the second unilaterally, it reaches a strictly larger set of receivers by inclusion, and $x>y$. The probe itself leaves $(x,y+1)$. At equality both advance and there is no unique choice.

One directed contact from $(0,0)$ can leave $(1,0)$ or $(0,1)$. The first event makes a difference. Under perfectly symmetric simultaneous probing, equal traces can remain equal indefinitely. Symmetry alone cannot supply a unique first choice.

[D] A **revision of priority** is a reversal of the strict order of two opportunities that travels with the traces to an identically prepared pair. Both traces can grow throughout. A loss of relative priority requires no erasure.

## When outputs are held fixed {#routes}

[P] Hold the output levels $s_i$ while the traces are being written. A finite list of connections links outputs to traces. Each connection can deliver repeated unit contacts. Successful writes can occur in any order. Recovery starts once every connection refuses.

[T] For any number of outputs and traces the final value at each position $j$ is unique. Here $v$ is measured **after** the choice probe.

$$
u_j=\max\bigl(\{v_j\}\cup\{s_i+1\mid i\to j\}\bigr).
$$

No write can overshoot this bound. Below it, at least one input can still act. Each successful write decreases the sum of positive deficits $(s_i+1-v_j)_+$ over connections. Every partial sequence admits a completion. The argument does not prevent indefinite waiting without contact.

If previous traces and outputs are bounded by $h$, then **exactly the destinations of outputs at level $h$** reach $h+1$. If there are several such destinations, this rule alone gives no unique winner.

Suppose the initial traces differ and are at most $m+1$, and each output has a single destination $w(i)$. The probe respects that bound. The winning side is the only output at $m+1$. Hence the next choice is $w(i)$, and after $n$ returns it is $w^n(i)$. Direct feedback preserves the preference. Crossed feedback reverses it every time. A common destination erases the difference between the two initial choices.

Requiring the same behavior after relabelling the two sides allows both direct and crossed feedback. With at least three names, only direct feedback commutes with every permutation if each output has a single destination. Otherwise hold the output fixed and swap its destination with a third name. That would change the destination of a fixed output. Extra structure on the names or multiple destinations change the problem.

## When recovery itself times the writes {#window}

[P] Release the outputs. Before each successful recovery step, each carrier now acts once on the opposite trace. Use the levels before the step. Writing ends at the first meeting. Both the crossed connections and the order of sampling matter.

Put the winner first for this calculation, with trace $x$ against the other trace $y$. Let $y<x\le m+1$. The leading output is at $m+1$, the other starts at $a$. For A this is $g(m)$. For B after exchanging sides it is $m$. The distance $N=m+1-a$ determines the number of steps without an external clock.

[T] The probe leaves $x,y+1$. At step $j$ the incoming levels are $a+j,m+1$. Iterating the unit contact law for $0\le j\le N$ gives

$$
X_j=\min(x+j,\max(x,a+j)),\qquad
Y_j=\min(y+1+j,m+2).
$$

The first trace waits for the lagging carrier to catch up or moves with it from the start. The second grows until its first refusal. At $j=N$,

$$
X=m+1-(a-x)_+,\qquad Y=m+2-(a-y)_+,
\qquad r_+=\max(r,0).
$$

| Condition | Next decision |
|---|---|
| $a\le y$ | Reverse the order |
| $a>y$ and at least one of $a=y+1$, $x=y+1$ | Tie |
| $a>y+1$ and $x>y+1$ | Retain the previous choice |

Probing copies and leaving the original traces intact changes the reversal threshold to $a<y$. Both experiments require $x\le m+1$ for reversal even if one lifts the original memory bound. Physical readout changes the prediction precisely at $a=y$ within that bound.

## How long can a preference last? {#limit}

[T] If the old choice persists, $0<X-Y<x-y$. The winner gains at most $N$ steps. The loser gets all $N$ advances plus the one from being read. The leading trace still meets the bound for the next cycle.

At the first reversal the traces in their old order are $(m+1,m+2)$. Exchanging sides leaves a one-step lead at the new upper boundary. Every allowed remainder now forces another reversal. At a tie, each further probe advances both traces equally and no action is released.

Thus **within $x-y$ completed recoveries the pair either ties or begins alternating forever**. The bound is sharp. With $g(m)=m$ at every level and $y<x\le m$, the traces after $n$ cycles up to and including the tie are $x+n,y+2n$. They meet exactly at $x-y$.

This also exposes a limit. One directed contact from zero with the pair at zero puts the system straight into alternation. A long initial preference requires a different preparation. A preference that persists past the bound under the stated conditions falsifies the model.

Separate retaining a rejected option from preferring it. First ask whether it can still be reconstructed. Then offer it again at the same cost and with the same alternatives. Only the second observation tests a reversal of revealed priority.

## Change one record {#test}

[T] Start with choice A and $2\le a=g(m)<x\le m+1$. Change only $y$ across three copies. The pair takes the same action and follows the same recovery path in each trial. The table uses $m=3$, $a=2$, $x=3$.

| Initial weaker trace | Traces after recovery | Next action |
|---|---|---|
| $a-2=0$ | $(4,3)$ | A |
| $a-1=1$ | $(4,4)$ | No unique action |
| $a=2$ | $(4,5)$ | B |

Fix the preparation, order of contacts and exclusions of other channels before the experiment. Save a snapshot before probing again. Transfer just the traces to identical pairs with the same output assignments. In a separate control, block the writes while preserving the probe and every recovery step. The example then yields $(3,1),(3,2),(3,3)$. A change that does not travel with the traces calls for a check of other paths of influence.

Why is alternation alone inconclusive? With held outputs and a pair starting at zero, after $n$ releases the pair is at level $n$. A decoder of that level can replay one history by computing $w^n(i_0)$. For opposite initial contacts a single decoder of level alone fails at every step exactly when the destinations differ. In the timed experiment even the number of **individual recovery steps** is identical across the three trials.

## What has changed in the source? {#scope}

The ordering that actually controls action changes. The contact law, wiring and comparison rule remain fixed. A larger loss by the partner can give it priority at the next decision because recovery leaves more time to write. This effect needs no assumption about empathy.

One fixed program on the extended state implements the entire process. The trials cannot establish that the source has rewritten its standard of evaluation, adopted a moral rule or experienced a change of feeling. Testing for a change of standard requires matching both traces as well and probing transfer to new conflicts.

[Can the comparison rule itself change?](./evaluation-criteria#standard) Hold the actions fixed and test every additional demand they can still support. This gives a way to detect a new ordering even when both actions remain possible.

## Machine checks {#proof}

Lean checks [termination and uniqueness of writing](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPriorityClosure.lean), [transfer of the leading set](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPriorityTransfer.lean), [attainability](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPriorityPair.lean), [choice and conflict](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPriorityChoice.lean), [iteration](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPriorityCycle.lean) and [the discriminating test](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPriorityTest.lean). For feedback during recovery it checks [individual steps and readout](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPriorityWindow.lean), [the three outcomes](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPriorityFeedback.lean), [the sharp horizon](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPriorityLimit.lean) and [the single-trace intervention](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPriorityIntervention.lean).

Both protocols admit realizations in Actica and Autogeny at the scale of complete cycles with a constant organizational label. This embedding does not force a contact protocol or a privileged outcome. Verum separately checks [two implications with explicit premises](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/Priority.vr) and [finite routing and symmetry cases](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/PriorityControls.vr). An [independent simulator](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_priority.py) compares individual histories with Lean. These are model results. The checks provide no empirical evidence about human choices.
