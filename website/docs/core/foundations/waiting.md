---
title: What rules out waiting forever?
description: A sharp deadline from Autogeny, the information lost in reachability and a test for the execution of a particular action.
---

Imagine a relay with a dark indicator. We can make it light up. Can we leave it alone and prove it will light up? Even knowing every pair of states between which the relay can travel leaves this question open.

[The first event](./first-event#occurrence) treated a change of the complete state. Here the relay may move indefinitely while the indicator stays dark. We also ask whether a **particular** command must occur. Different commands can produce identical changes.

## What the source specifies {#reach}

[P] Write $G(x,y)$ for an allowed transition in one opportunity. Write $x\preceq y$ if zero or more such transitions lead from $x$ to $y$. This is the relation represented by `ActEnv.Step`. A presentation of this environment must generate **exactly** that relation. The reading $o$ is specified separately.

[T] Adding a permission to wait in place at every state leaves reachability unchanged. Delete those pauses from any finite path to see why. It also leaves every intrinsic grade of that environment unchanged. Yet the enlarged rule admits perpetual rest. Reading $x\preceq x$ as a physical opportunity to wait would grant this permission in every case. The empty path alone accounts for reflexivity.

[P] A complete history follows an allowed edge at each opportunity. Only at a dead end do we repeat the last reading and state by convention. Require a complete continuation from every state. An explicit rule choosing one legal continuation suffices to witness this premise. The guarantee below ranges over **all** complete histories, including every history that keeps declining a possible exit. We assume neither fair scheduling nor probabilities.

## A deadline from retained distinctions {#traces}

[P] In *Diakrisis* (the dual primitive, §1.3) the distinguished mathematical act is an instance of making a distinction. *Math Foundations* (articulation, §§2.2–2.5) describes a completed distinction through a shift and its trace. This supplies a test of an act that took place. To use it for prediction we must say what a **pending** source can still do.

[T] Consider $m$ yes-or-no facts about the complete state. On **every** history before the first signal require that a next step is available. Whenever that step leaves the instrument silent, all previously true facts must stay true and at least one further fact must become true. If $u$ are already true at preparation, the signal must appear by step

$$
m-u+1.
$$

After $k$ silent steps at least $u+k$ facts hold. When none remain, the next step must still exist and cannot stay silent. Convexity is unnecessary. A relay with three unused one-way latches can thus spend at most three steps setting them, provided every silent step sets a fresh latch. Let it clear a latch, take an unrecorded pause or shut down, and this argument no longer applies.

[T] There is an exact converse for abstract facts when the existence of a silent continuation of any given finite length is decidable. Exact finite successor lists suffice. A uniform deadline $m+1$ is equivalent to the existence of a family of $m$ facts satisfying the conditions above. For $0\le j<m$ use the fact “waiting another $j+1$ steps has become impossible.” A silent step preserves every such fact. If its destination admits at most $j$ further silent steps and attains that maximum, the corresponding fact has just become true. A deadline excludes a terminal state before the signal.

[P] The converse constructs predicates from the allowed continuations. It supplies no independent evidence for physical memory cells. A physical explanation has to identify which traces persist and what keeps the next step available. Counting a pause as an act simply because an external clock ticked would assume the very property in question.

## Exact deadline {#deadline}

[P] Let $s$ be the preparation. Assume readings have decidable equality and their fibers are convex. In other words, $x\preceq y\preceq z$ and $o(x)=o(z)$ imply $o(y)=o(x)$. Monotone readings in a partial order satisfy this. The condition must also hold after any change of instrument if the same argument is to be used.

$$
Z=\{x\mid s\preceq x,\ o(x)=o(s)\},\qquad
x\prec y\ \Longleftrightarrow\ x\preceq y\ \land\ \neg(y\preceq x).
$$

[T] Every complete history reports a different value by opportunity $n+1$ **if and only if** all four tests pass.

| Test | What to establish |
|---|---|
| Height | No chain $s=x_0\prec x_1\prec\cdots\prec x_{n+1}$ lies in $Z$. This is precisely the intrinsic grade `ActCostGrade n`. |
| Exit | From each $x\in Z$ some state with a different reading is reachable. |
| No silent return | Two mutually reachable states in $Z$ are equal. |
| No idle command | No $x\in Z$ has an actual edge $G(x,x)$. |

**Why this suffices.** The exit excludes a dead end. Every step that leaves the reading unchanged must move to a different state, and cannot be undone within the same reading. So each such step spends one strict increase. There cannot be $n+1$ in succession. This direction works even without convexity.

**Why each test is necessary.** Convexity lets us expand every link of a silent chain into actual edges without crossing a visible event. A strict link needs at least one edge. Extend the resulting prefix to a complete history. A long chain defeats the deadline. A point with no exit defeats any deadline. A self-loop or a path between distinct states and back gives an explicit repeatable silent route. The proof constructs a periodic continuation from a finite circuit.

[T] **Once a finite grade $n$ is established, eventual response on every history is equivalent to response by $n+1$.** The last three tests follow from eventual response alone. This holds even with infinitely many alternatives. If $n$ is the least grade and these tests pass, $n+1$ is the least uniform deadline. There is no free adjustment of the delay to match a trace.

## What can be recovered from reachability? {#cycle}

[T] If states have decidable equality and no edge can be removed while retaining reachability, there are no idle commands. Every self-loop can be deleted at once. Irredundancy is an additional convention about elementary steps. A physically available pause may be redundant for reachability.

[T] Without convexity even two irredundant systems can disagree. Start at $X$. Let $X,Y$ read dark and $Z$ read bright. Give the two readings mutual entailment in the syntactic presentation, while retaining their distinct labels.

$$
X\longrightarrow Y\longrightarrow Z\longrightarrow X
\qquad\big|\qquad
X\longleftrightarrow Y\longleftrightarrow Z .
$$

Both systems have exactly the same reachability, with intrinsic grade zero. Removing any edge changes it. In the cycle the lamp lights at step two. In the second system $X,Y,X,Y,\ldots$ is a complete history. The cycle can return to dark after passing through bright. The return in the second system need never pass through bright.

## One source with two execution rules {#machine}

[T] Use the [integer source](./first-event#pair) with naming offset one, restricted to levels $i\ge 0$. Self-application at $i$ advances it to $i+1$. The bottom command leaves it unchanged. Both are actual evaluations in the same model of all thirteen Actica conditions. In the Autogeny realization one supplied resource unit permits either production. Zero units permit neither. The self-description is the current level, and its production preserves the interior organization.

[T] Start at zero. Test whether a fixed physical threshold $b+1$ would leave the input alone. The reading switches exactly when $i>b$. Both rules generate ordinary reachability on the natural numbers. In both, the intrinsic grade transferred to Autogeny is satisfied at $n$ exactly when $b\le n$.

* Executing the self-description at every opportunity gives the first signal at $b+1$.
* Allowing every available command also permits waiting forever at zero. This record uses a fresh resource unit on each call. It does not describe a finite closed stock.
* More generally, among all presentations of this reachability with complete continuations, a signal is inevitable exactly when none of $0,\ldots,b$ admits an idle edge.

## Did this particular action occur? {#record}

[T] At level $i$, both the command named $i$ and the one named $i+1$ return $i+1$. Repeating the first choice or the second gives the same complete sequence of levels. Self-application occurs at every step in the first history and never in the second. No analysis of that sequence alone identifies which command ran.

[P] Fix a yes-or-no test $M(x,a,y)$ of the issued command $a$, input $x$ and actual reply $y$. Start a record bit at zero and update it only on genuine transitions,

$$
(x,h)\longrightarrow (y,h\lor M(x,a,y)).
$$

[T] The bit never enters the command rule. Every issued history lifts to such a record and projecting away the bit preserves the available one-step transitions. Equality of bits at the ends of a path now implies equality throughout. A first rise witnesses an actual marked transition, including when it leaves the source state unchanged. Apply the four tests to **this enlarged record**. Its grade must be calculated afresh. The original sensor need not share that grade. A bit computed from a requested command without evidence of execution is insufficient.

## Delay without a common deadline {#branches}

[T] Suppose every silent successor has a smaller rank in a well-founded order. This includes the repetition of the last state at a dead end, so the rank condition rules out a dead end before the signal. Every complete history then reaches a different reading. More generally the proof can be an induction tree, one branch for each possible silent successor. When each node has a finite list of these successors, such a proof exists exactly when the length of silent paths has a common finite bound. Take the greatest of the child bounds and add one. Conversely a bound supplies the induction.

[T] Let the first step choose any natural number $k$. Count down to zero, then light the lamp. Every complete history succeeds. For every proposed deadline some first choice defeats it. No single complete history waits forever. This differs from [permission to pause](./first-event#occurrence), where the same constant prefix can be extended by yet another pause at every step. The countdown examples have different internal states behind their identical readings.

## What can finite records settle? {#passive}

[T] Suppose reachability is decidable and the preceding convexity and grade $n$ have been established. A complete history can keep the initial reading for $n+1$ steps **exactly when some complete history can keep it forever**.

To construct the latter, inspect each silent step. If there is no way back to its input, the step counts against the grade. There cannot be $n+1$ such steps. At the first returnable step, expand the way back into a path. Convexity keeps it silent. Repeat the circuit, retaining the prefix up to it. At a dead end the padded edge already gives a circuit. A finite silent record thus refutes a universal guarantee. The constructed continuation need not be the one the observed source will take.

[T] Remove the finite grade. Compare the countdown with the same system allowed to wait at the initial choice point. The two systems have **identical reachability and exactly the same possible finite lamp records**, even records containing a signal. Every extra initial pause can be absorbed into a longer countdown. For a finite prefix of pauses, a sufficiently large initial choice suffices. Conversely every unpaused history remains allowed. Only the second system admits a permanently dark history. Thus no decision based solely on the set of possible finite readings can identify inevitability for all such systems. Observing the hidden count, intervening or specifying a probability law would be different experiments.

## Does a cost of waiting suffice? {#price}

[P] Fix an initial reserve $B$, no refills and a sequence of proposed waiting charges $p_i$. Each opportunity must either produce the event or pay for another wait. Stopping without the event is excluded here. An alternative outcome such as shutdown must be included explicitly if possible. This premise is stronger than assigning a positive price to a potential action.

[T] All allowed schedules give a first event exactly when some finite proposed prefix costs **strictly more** than the reserve. If no prefix does, waiting at every opportunity is affordable. With refills, a local balance bounds gross payment by the initial reserve plus the refills. It gives no universal deadline when replenishment can keep pace.

$$
B=1,\qquad p_i=\frac{1}{(i+1)(i+2)},\qquad
\sum_{i=0}^{n-1}p_i=\frac{n}{n+1}<1.
$$

[T] In exact rational arithmetic every charge is positive. Give each wait one unit of time and waiting can last forever. Give each wait duration $p_i$ and infinitely many waits fit below time one. This second history says nothing about what happens at the limit. To bound elapsed waiting time it suffices that proposed durations accumulate without bound and that cumulative payment covers elapsed time in the chosen units. The reserve then bounds the elapsed waits before the event.

Adding a silent self-loop at a waiting state need not add any reachable endpoint. It can nevertheless destroy every finite deadline and allow an infinite silent run. To infer actual execution, specify whether that run is admissible and which record rules it out.

## The physical boundary {#boundary}

[P] The inference from availability to inevitability concerns every complete history of a specified source. The existence of these mathematical histories cannot supply the physical occurrence of an opportunity. A claim about the first event in the universe must independently account for the preparation, the availability of a next opportunity, the treatment of pauses and what counts as a record. A timer already ticking in silence is an instance of motion.

[Where does the record come from?](./retention#transfer) The next test asks which distinctions survive a transfer and whether the supply lasts.

[Experiments](../../reference/falsifiability#waiting) · [Proofs and checks](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#waiting)
