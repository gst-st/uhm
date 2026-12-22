---
title: What makes a switch return and a sample fair?
description: Local tests for a returning switch, its cost in memory and the frequencies produced by a working clock.
---

A counter saw one event. A camera captured it in five frames. A second event lasted one frame. The counter gives them equal weight, the camera gives the first five times the weight of the second. Both records are complete. Which question did we ask?

There are three experiments here. Count the messages a preparation can produce. Test what a change of route does to the messages. Then watch how often the instrument emits each one. The same actions can give different answers at all three steps.

## Can a return switch be built? {#local}

[P] Fix a common start, commands that can be concatenated freely and a single rule for distinguishing messages. Write $q(p)$ for the finite number of tagged messages after a history $p$, with $q(\varnothing)=0$. There is no common upper limit in this definition. Use the [two-copy experiment](./routing-and-replay#switch) with separate tags for the copies and signs. For a command $a$ put

$$
d_a q(p)=q(pa)-q(p),\qquad H_a(p)=d_a^2 q(p)=q(paa)-2q(pa)+q(p).
$$

[T] The following three tests together are necessary and sufficient for every word to have an undo and for the two routes to admit a returning switch on their tagged positions in every context.

| Test | Requirement at each reachable history $p$ |
|---|---|
| Return to rest | Some continuation $u$ gives $q(pur)=q(r)$ for every test of length at most two. The same continuation must work for all these tests. |
| Exchange | $q(pabr)=q(pbar)$ for every pair of commands and every test of length at most two. |
| Repetition | $H_a(pb)\le H_a(p)$ for every pair of commands. A preliminary step cannot increase the second difference. |

Only the **test suffix** has a length bound. Preparations and returns may be arbitrarily long. A finite set of successful trials cannot certify this universal condition on an unknown source.

[T] **Proof.** On the path from rest through $p$ and back, $H_a$ never increases. The final short tests recover its initial value, so it is constant. Consider the mixed response $M_{ab}=d_a d_b q$. Exchange through two further steps lets us commute differences inside products of up to four differences. Thus $M_{ab}$ stays fixed on steps $a,b$ and $d_c^2 M_{ab}=0$ for every command $c$. A hidden linear drift still seems possible.

Repeat $ab$ from an arbitrary preparation. The constant second difference along that ray is $H_a+H_b+2M_{ab}(p)$. A negative value would eventually force a negative count. This gives a common lower bound on $M_{ab}$ at **all** preparations. Its affine progression under repeated $c$ can therefore only rise or stay fixed. The trip to rest forces equality again. Summing the constant differences over words gives a symmetric additive interaction in each argument,

$$
F(x,y)=q(xy)-q(x)-q(y),\qquad Q(x)=F(x,x).
$$

The short reset gives $q(pu)=0$ and $F(pu,a)=0$ for each letter. Additivity and symmetry extend cancellation to every preparation and future test. In particular, a signed action and its undo have opposite interactions with any context. Hence $q(lxr)+q(lur)=2q(lr)+q(x)+q(u)$ for the undo of $x$. Enumerating the two equal inventories realizes the switch in an auxiliary two-lane register. Conversely a returning switch preserves the two counts and gives the [pair law](./routing-and-replay#switch), which implies all three tests. The construction allows a different register for each comparison.

## Does the installed control return? {#installed}

[T] Autogeny identifies states when all future tests agree. Suppose one installed command sends each of two finite lists of distinct observable classes into the other. Return of every listed class is equivalent to preservation of every prior distinction on their union. Indeed, among $m+n+1$ successive observations of the class there is a repetition. Cancel the common prefix using preservation of distinctions. The starting class returns within $m+n$ steps. Conversely, if two classes merge, iterating to a common multiple of their return times shows they were already identical. This permits an infinite private state. Merely alternating the lists can erase a bit on the first step.

## The cost of exact return {#capacity}

[T] The [registration test](./registration-and-growth#finite) expresses preservation through finite windows. A [growing register](./registration-and-growth#construction) realizes the following repetition law by adding and retracting addresses.

[T] Fix a program $x$ and a proposed undo $u$. Measure $a_i=q(x^i)$ and $b_i=q(x^i u)$. For $i\ge1$ the excess after undo and the shortage on the joint route are

$$
e_i=b_i-a_{i-1},\qquad
h_i=2a_i+q(x)+q(u)-a_{i+1}-b_i.
$$

For **any** silent-start counter, summing the second difference twice gives

$$
a_n+\sum_{i=1}^{n-1}(n-i)(e_i+h_i)
=nq(x)+\binom n2\big(q(x)+q(u)\big).
$$

[T] Exact return and transfer make both errors zero. If $q(x)=q(u)=1$, this requires $n^2$ distinct reports. A capacity of eight already forces a defect by the third repetition. More generally, subtract $\binom n2 d$ from the right side. If $a_n$ is still smaller, some earlier $e_i+h_i>d$. Opposite errors can cancel, so measure them separately. A globally bounded menu obeying the law at all lengths must be identically zero. Finiteness of each individual menu is consistent with growth. A fixed device with a bounded report alphabet needs a declared horizon or additional distinguishable records as the history grows.

## How the clock selects messages {#clock}

[T] Fix $N>0$ distinct tags. A single uninterrupted trace contains each tag exactly once in **every** window of $N$ ticks if and only if it stays inside the register, the current tag determines the next on this trace, and after every moment every tag occurs again. No deadline or probability is assumed. A repeated tag before full coverage would trap the trace in a shorter loop. Conversely, adjacent windows must replace the outgoing tag by the same tag. Since each appears once per window, the successor is fixed.

[T] In $kN+r$ ticks an event comprising $m$ tags occurs $km$ times plus the actual tail count. For one observation, take any finite weighted list of possible starts. Let $W$ be the total weight and $\mu_t$ the weight seeing the event after a delay of $t$ ticks. Sum first over delays for each start, then over starts,

$$
\sum_{t=0}^{N-1}\mu_t=mW,\qquad
\mu_t=\mu_0\ (0\le t<N)\quad\Longrightarrow\quad N\mu_0=mW.
$$

The first equality makes no demand on the launch phase. The second needs delay invariance of this event alone. With probability weights this yields $m/N$. A fixed trigger can instead select one tag with certainty. Neither periodicity nor the counting identity establishes independent trials.

## What changes with hidden memory? {#rotor}

[P] A report may have several exits. Record the number $E_{xy}$ leading from $x$ to $y$, including parallel exits, with $d_x=\sum_y E_{xy}>0$. The controller keeps a balance of unused exits. Each local renewal credits one use of every exit of the current report. Each move consumes the chosen use. This local accounting is an extra property to verify on the mechanism.

[T] On a nonempty return of the **full** state, the balances cancel. If $f_x$ counts renewals and $v_x$ counts visits, conservation gives

$$
v_y=f_y d_y=\sum_x f_x E_{xy}.
$$

[T] Assume a finite strongly connected register. If every report has as many incoming as outgoing exits, a maximum of $f$ propagates to every predecessor, hence to every report. Consequently visits are proportional to the number of exits. Under this balance, equal visits are equivalent to equal outdegrees. With equal outdegrees fixed instead, equal visits are equivalent to balance. A shuttle on three sites with a centre that alternates directions returns with visit counts $1:2:1$. Looking only at returns to the centre loses the controller's phase.

## Can two meters disagree? {#order}

[T] Let two counters $q,r$ pass the three local tests on the same words. Suppose $q(x)\le q(y)$ implies $r(x)\le r(y)$ on all words. Then

$$
Q_q(z)F_r(x,y)=Q_r(z)F_q(x,y).
$$

Indeed, equal readings remain equal, so undos transfer. If $F_q(x,y)=0$, appending $y$ to any number of repetitions of $x$ never decreases $q$. A negative $F_r(x,y)$ would eventually contradict the order. Using the undo of $x$ gives the other sign. Thus orthogonality transfers. Concatenate $Q_q(x)$ copies of $y$ and $-F_q(x,y)$ copies of $x$, using undos for negative coefficients. This word is orthogonal to $x$. The resulting identity compares the two rows at $x$. Exchange the arguments for a nonzero overlap. For zero overlap apply the row identity at $xy$ against $x$. This gives proportional diagonals in both cases. Expanding at $xy$ yields the displayed equation.

[T] Consequently the normalized signed correlations agree whenever both totals are positive. Individual branch weights need not be specified by this conclusion. In the opposite direction, a single source satisfying all thirteen Actica conditions and the injectivity test admits two menus. Counting ordered pairs of its reports squares every reading while preserving every ordering. Along one command the readings change from $0,1,4,9$ to $0,1,16,81$. The second differences of the latter rise from $14$ to $50$. The paired menu cannot have a returning switch for all programs.

A clock sampling every second event can see a constant output on a strictly alternating orbit. Change the sampling phase by one event before inferring a source bias. The two phases give opposite constants while the full orbit has equal frequencies.

## Same actions, different observations {#experiment}

[T] Keep the original menu. The board adds integer pairs and reports all ordered pairs of marks separately on each axis. Use left steps $(1,0),(0,1)$ and right steps $(1,1),(1,-1)$, with negation for undo. The four branch counts are $5,1,1,5$ except for the last setting pair, where agreement and disagreement exchange places. Display each distinct message in a branch containing $c$ messages for $c^k$ ticks. This rule never reads a setting label. In one full tour, starting at **any** phase, that branch occupies $c^{k+1}$ ticks.

| $k$ | Ticks per setting pair | CHSH |
|---|---:|---:|
| 0 | 12 | $32/12=8/3$ |
| 1 | 52 | $192/52=48/13$ |

[T] For both clocks each side sees equally many signs regardless of the other setting. With increasing dwell exponent the score approaches four. This is a joint detector that knows branch sizes. The example establishes a sampling ambiguity. It does not model space-like separation or establish a violation in nature.

[T] Under the three local conditions, live clocks on the original tags and positive totals in all four settings, one full window per setting gives the [bound](./routing-and-replay#bound) $S^2\le8$ even for unequal window sizes. The source axioms alone leave the menu, control and clock undetermined.

[Experimental protocol](../../reference/falsifiability#sampling) · [Proofs and scope](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#source-and-sampling)
