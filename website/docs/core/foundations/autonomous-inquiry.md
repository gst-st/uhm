---
title: How a source prepares memory and directs its own inquiry
description: A source can clear a cell, start in an unknown phase and check its own record. Why a rule that predicts every observed transition can still fail as a controller.
---

Our [experiment with restoration](./continued-inquiry#memory) left two resources unexplained. Who prepares the first memory cell? What chooses the next probe? Assigning the job to another observer raises the same questions about that observer.

Begin with one recurring event. The result of an action becomes the source of the next action. A mechanism that clears memory perfectly can be incapable of retaining a single bit.

## What one isolated action can do {#alone}

[P] Write $az$ for the action of $a$ on $z$. Feed the result back to both inputs, so one step is $Tz=zz$. The step number is available to the proof only. This wiring and the occurrence of repeated events are explicit assumptions. Actica alone does not select them.

[T] In a [regular sector](./feedback-and-identification#experiment) of $N$ states, after $b=\lfloor\log_2 N\rfloor$ steps the possible states are **exactly** the elements of odd order. Indeed,

$$
T^j x=x^{2^j}.
$$

Each element has order at most the size of the sector. By step $b$ all factors of two in that order are gone. Conversely, squaring is invertible in a cyclic subgroup of odd order. Each of its elements has a preimage at every depth.

Complete reset to the identity is therefore equivalent to the absence of nonidentity elements of odd order. It is also equivalent to the impossibility of retaining **any** nonconstant binary answer about the start, even with a freely chosen readout. When reset fails, the bit $[T^b x=e]$ is nonconstant and persists. For the [quaternion group of eight](./order-and-memory#memory) exactly two steps guarantee reset. Every trace of the starting value is then lost.

**The obstruction goes beyond groups.** In any nonempty finite associative sector the positive powers of each element include some $z$ with $zz=z$. Once powers repeat, take an exponent beyond the transient and divisible by the period. Doubling it changes nothing. Every expression built from this $z$ alone, with no other constants, returns $z$. Even a history-dependent choice of expression cannot advance a phase read from the state itself from every start.

## Preparing a cell without inspecting it {#blank}

[P] Allow other actions from the same regular sector. A cell admits left multiplication by any sector element and self-application. The same sequence must prepare every old value. There is no reading during preparation and no obligation to save the old data.

[T] Compare two possible contents $x$ and $xh$. A left command preserves the relative displacement $h$. Before squaring, a common command $tx^{-1}$ can move the first possibility to any chosen $t$. This is a calculation on two hypotheses. It requires no measurement of the actual cell. Then

$$
(th)^2=t^2 D_t(h),\qquad D_t(h)=t^{-1}hth.
$$

**Exact criterion.** A single reset sequence exists precisely when every $h$ can reach $e$ by steps $h\mapsto D_t(h)$. Failure leaves a checkable nonempty set of displacements excluding $e$ and closed under all these steps.

To obtain one sequence, merge a pair and propagate the remaining possibilities through the actions already chosen. Merged values stay together. A final left command takes the common result to $e$. The constructor uses at most $N(2N+1)$ actions. Shorter sequences can exist.

Consider the symmetries of a triangle. A rotation of order three survives arbitrarily many squarings. Yet after the first square only rotations remain. A common reflection turns them all into reflections, whose squares are the identity. Interaction can prepare a cell where isolated repetition fails. Conversely, a nontrivial homomorphic image in which every element has odd order rules out preparation.

The previous distinctions are **erased**. Keeping the old data as well incurs the earlier [capacity bound](./continued-inquiry#memory). This model makes no thermodynamic cost prediction.

## Which beginning can be remembered? {#origin}

[T] Suppose every phase is an allowed start and after a transient the report must forever give an answer $q(s)$ about the starting state $s$. The runs from $s$ and $Ts$ share a tail. Consequently

$$
q(Ts)=q(s).
$$

Suppose memory updates depend only on the previous memory and sensor. Equal targets imply equal sensor readings. If a permanent answer is possible using memory and sensor, the reading must then be constant along each run. Two starts with equal memory and reading will continue to agree in every accessible respect. On a forward-closed set of starts, persistent reporting under these conditions is possible exactly when the target is invariant and already determined by the initial memory and reading.

For an arbitrary marked set of starts of a finite system there is a more general test. Every reachable cycle must satisfy the restoration requirement. Each recurring visible value must indicate a unique target **even across different phases**. Inspect the next $N$ states after $N-1$ transitions from every allowed start, where $N$ counts full states including memory. The resulting table also supplies a decoder. Comparing only simultaneous readings can miss ambiguity.

A source can lose its arbitrary past and still begin **the next complete experiment**. We will construct the boundary between experiments and check what survives across it.

## Recovering a control rule from the dynamics {#policy}

[P] Fix finite dynamics $T$, a sensor $f$ and available actions $A_a$. Which command can reproduce the next transition? The rule receives only recent sensor readings. Put

$$
w_n(x)=(f(x),\ldots,f(T^n x)),\qquad
U(z)=\{a\mid A_a z=Tz\}.
$$

[T] On the original trajectories the exact criterion for each occurring window $w$ is

$$
\bigcap_{x:\,w_n(x)=w} U(T^n x)\ne\varnothing.
$$

One command must work for the whole class. The sets $\{a,b\}$, $\{b,c\}$ and $\{c,a\}$ meet pairwise but have empty common intersection.

If any finite window works, $N$ consecutive readings including the current one suffice. Each strict refinement of the observation partition increases the number of classes. After stabilization, matching histories agree forever. To transfer a rule from a very long window, take a common multiple of the cycle periods. At step $N-1$ all trajectories are on cycles. Adding enough common periods gives arbitrarily late simultaneous returns to the same positions. The longer histories agree within each short-window class. A command for the longer history works for the entire class at step $N-1$.

For recovering a specified current signal the exact obstruction is a pair of periodic trajectories with identical readings forever and different signals at the chosen phase. The $N$-reading bound is sharp even for a constant sensor on a chain counting down to zero. Waiting for all states to coalesce reveals nothing about the past.

### When the rule drives the source {#intervention}

[T] Let memory $m$ hold $n$ previous readings, initially arbitrary in the sensor alphabet. Append the current reading to form $w$. One event is

$$
(x,m)\longmapsto (A_{\pi(w)}x,\operatorname{tail}(w)).
$$

At a given width require agreement on every original history once the window is full. Also require eventual agreement with $T$ at every step from every memory initialization. The second condition holds exactly when no cycle of the **joint** system contains a wrong transition. For $M$ joint states it suffices to check the command after $M-1$ steps from every start. A recurrent fault recurs arbitrarily late, and all cycle phases are allowed starts.

The verified search includes choices on histories absent from the original trajectories. It is complete at the declared width. Its cost is exponential in the number of windows. The bound of $N$ readings above concerns the original trajectories. It does not establish a cutoff for arbitrary feedback control.

**Change one response.** The original law is $0\to1\to2\to0$. The sensor reads one only in state 2. There are two commands.

| State | Command 0 | Command 1 on device one | Command 1 on device two |
|---|---|---|---|
| 0 | 1 | 2 | 0 |
| 1 | 0 | 2 | 2 |
| 2 | 0 | 0 | 0 |

The sets of correct commands coincide everywhere. On the first device issue command 1 only on two consecutive zeros. The rule reaches correct operation from any initial memory. The current reading alone is insufficient.

On the second device start at 0 with an all-zero memory. Choosing 1 on an all-zero window keeps the state at 0 forever. Choosing 0 makes it alternate between 0 and 1. Both runs remain dark. **No rule on any finite sliding window can succeed.**

Where a mistake leads matters even when that transition never occurs in a flawless history.

**One writable bit outperforms every such window here.** Use bit $q$ as the command. Update it from the pre-action reading. Set it to 0 on one and toggle it on zero. The transition $2\to0$ prepares command 0, and the first dark reading prepares command 1. This explains the rule on the desired cycle. Checking all six initial pairs shows that within two steps the relation $q=[x=1]$ holds and persists. The source can generate a difference in its actions while the readings remain identical.

## Can the source choose a rule by its own mistakes? {#selection}

[P] Specify a family of rules and the information each can access. Switching preserves the current state and accumulated memory. Iterating the switch from any position eventually reaches a rule that attains and maintains correct transitions within $h$ steps from any state. Its address is unknown to the switch. The law $T$ and response table are known in advance. During operation the monitor sees only

$$
(a,\,f(x),\,f(A_a x)).
$$

[T] Collect all triples possible on correct transitions. Signal a fault exactly when a triple falls outside this collection. This is the strongest single-triple monitor with no false alarms. Any further rejection would flag some correct transition.

After a switch allow $h$ alarms. Switch again on the next alarm. The initial allowance can be any natural number. Silence leaves the allowance intact. A rule that recovers in time can stay forever. If alarms persist, the switch must reach the guaranteed rule and let it recover. Thus alarms eventually cease.

**When does silence mean success?** For this switch, a monitor with no false alarms can guarantee eventual correctness from every start exactly when no rule has a faulty cycle whose every triple also occurs on some correct transition. Otherwise start on that cycle. Conversely, after the last alarm one fixed rule governs a finite system. It reaches a cycle where every recurring error would eventually expose itself.

On the second device keep updating the bit. One mode uses it, the other issues a constant command. Constant 1 reaches state 0 where $(1,0,0)$ reveals the fault. Switching with $h=2$ recovers correct action. Constant 0 can alternate forever between 0 and 1. The triple $(0,0,0)$ is valid at 0 and conceals the mistake at 1. No sound single-triple monitor can rescue that switch. Both systems contain the same successful rule. They differ in whether the rival can be refuted.

This criterion concerns transitions after recovery. It does not recover information lost during search, identify a unique rule or discover $T$ without evidence about it.

## Closing the experimental cycle {#cycle}

[T] Given a finite regular table, a sensor and a search depth, a common constructor finds a reset sequence and an [identification tree with return](./continued-inquiry#choice) when both exist in the declared regime. Residual trees and suffixes of the sequence form a finite set of control positions. Each position determines the next step for the current reading. No tick number, true state label or start signal enters the update.

[P] The implementation requires a subject, two independently addressable cells of the same sector, a selectable sensor input and a way to swap the cells' roles. Use the following coupling.

1. Clear the working cell. The previous record remains available.
2. Probe according to the reading and the current tree position. The final command returns the subject to its original class.
3. Write the representative selected by the report into the cleared cell. Run the same protocol on the record itself. Publish the result of this second reading.
4. Exchange the cells' roles. Completing read-back starts the next cycle.

[T] For a reset of length $L$ and at most $d$ actions per inquiry with return, a cycle takes at most

$$
H=L+2d+3
$$

events including mode changes. From every legal control position and arbitrary contents of all three components the first boundary occurs within $H$ events. The first partial report may be false. A complete experiment finishes within another $H$ events. From then on the readable cell retains the subject's class at the first boundary, all new reports are correct and the next report is fewer than $H$ steps away from any instant. At every such publication the subject is restored. An observer missing the start gets no instant certificate that the transient has passed.

On the symmetries of a square the rule was derived from the action table and a vertex sensor. The identity and a reflection have the same initial reading and receive different reports. The constructor gives $L=6$, $d=3$, $H=15$. We exercised 1,408 starts across phases and cell values. The proof covers every legal start.

### When a command can fail to arrive {#routes}

[P] Availability of channel $p$ in experimental state $z$ is a property $g(p,z)$ of the interaction. Delivery performs exactly one experimental step. A miss leaves all experimental data including the program position untouched and emits nothing. A separate selector advances by $p\mapsto u(p)$ in either case. It receives neither $z$ nor an acknowledgement.

[T] A command is delivered within the first $r$ attempts from every start exactly when

$$
\forall p,z\quad\exists j<r:\quad g(u^j(p),z)=1.
$$

Until the first delivery, $z$ stays fixed. Thus availability can be tested against a stationary $z$. After delivery the argument repeats with the new data. Removing misses recovers the original experiment in order. The first boundary occurs within $Hr$ attempts and stable retention within $2Hr$. Thereafter each wait for the next correct report takes at most $Hr$ attempts.

For example, let one channel serve preparation and probing, the other only read-back. Neither alone suffices. Alternation gives $r=2$. Misses are harmless by hypothesis here. [A mistake that changes the state](#intervention) requires a different argument.

Allow recovery to fail on one probe. If both outcomes lead to the same displayed bit but only one restores the cell, the display alone cannot certify another round. Include readiness for the next round in the terminal test of the [decision problem](/docs/core/foundations/operational-processes#decision-margin).

## What follows from Actica {#boundary}

[T] In an explicit model of Actica, the action of one component on another takes only the control position from the first. Sensor and operands belong to the second. Feeding the same object to both inputs makes the original evaluation implement these steps exactly. All thirteen conditions and the injectivity of the representation hold. The channel-switching variant is also realized in Actica. Both models have an extra numerical coordinate which doubles and is never read by the controller. The idle label outside the active part is preserved. The startup guarantee covers all active positions.

**In the direct construction the active coupling must be nonassociative.** The position changes at every step. A closed finite associative table would have a fixed point of self-application. Associativity still holds inside each cell. The order of composition matters at the level of their joint operation.

This experiment assumes individually addressable cells. What if every elementary action reaches several cells at once? [Link formation](./formation-of-links) shows how the source discovers addresses, selects them through reversible probes and uses them to build a controller.

Preparation is related to [synchronization of finite automata](https://doi.org/10.4213/rm10005e). Recovery from arbitrary phases is related to [Dijkstra's self-stabilization](https://www.cs.utexas.edu/~EWD/transcriptions/EWD04xx/EWD426.html). The displacement law, restoration, read-back and the effects of incorrect commands are checked separately here.

[Experimental protocol](../../reference/falsifiability#autonomy) · [Proofs and reproduction](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#autonomous-inquiry)
