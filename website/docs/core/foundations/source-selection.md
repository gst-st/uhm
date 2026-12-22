---
title: Where does a threshold come from?
description: How to select a source and a readout together. A single trial determines the visible law and tells us when the underlying response remains ambiguous.
---

Imagine two sources. Each advances one stage when it acts on itself. An earlier command can hold a signal back. A later command lets the first source advance one stage and the second advance up to two. A lamp that registers whether the signal advanced gives identical answers for every common input pair. How many readings do we need to tell the two sources apart? How many to keep either one running?

For these two laws the first question takes three readings if the readings must remain usable in subsequent actions. The second can take one, arbitrarily many, or an infinite number. The difference comes from what the next action requires.

## What Actica and Autogeny supply {#basis}

[T] In the [strict preorder models](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSourceBridge.lean) built by `preorderZ2Cat`, A-8 provides an anchor and an activation. Iterating the activation gives stages $c_i$ with $c_i\to c_j$ exactly when $j\le i$. This is an order of support tests. An Autogeny certificate independently supplies valid successors, resources and preservation of organization. Whether those successors lie on the ray needs a separate check.

[T] Three correspondences link the two. The executed state after $i$ updates projects to $c_i$. Its next production projects to the action of $c_i$ on itself. Every action of $c_i$ on $c_j$ stays on the ray, at some $c_{m(i,j)}$. The order separates indices, so these conditions force $m(i,i)=i+1$. We begin with an arbitrary table $m:\mathbb N^2\to\mathbb N$. We have specified no threshold, step size off the diagonal or number of responses.

[T] Why require more? [Two countermodels](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSourceFreedom.lean) satisfy all thirteen conditions of Actica, injective naming, distinct programs and certified self-reproduction. In both, command zero stops signal one and advances signal two. In one model joint translation preserves the operation. In the other it is monotone in both arguments. In a threshold table a refusal persists when the signal acts on itself. Preserving the two trials would therefore identify stages two and three. Even an injective change of representation cannot turn these operations into that family of thresholds.

## The experiment that forces a threshold {#threshold}

[T] Start with command $i$ and signal $j$. Both evolve. At each step, use the command as it was at the start of the step. Call the signal after $t$ steps $u_t$.

$$
(a_0,u_0)=(i,j),\qquad (a_{r+1},u_{r+1})=(m(a_r,a_r),m(a_r,u_r)).
$$

[T] Ask whether an ordered reading $q:\mathbb N\to\mathbb N$, with $q(0)=0$, allows the same rule after one block of length $t>1$. Require the following equality for every pair and every common shift $s\ge0$, including shifts by a whole block. This is an exact, falsifiable restriction on the source and the reading together.

$$
q(u_t+s)=m(q(i+s),q(j+s)).
$$

[T] On the diagonal $q(x+t)=q(x)+1$. Hence the first positive reading fixes the entire scale up to one phase. Conversely the [survey theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/SourceSurvey.lean) recovers the original test from this form and agreement on the shifted grids.

$$
q(x)=\left\lfloor\frac{x+r}{t}\right\rfloor,\qquad 0\le r<t.
$$

[T] Compare two origins one block apart to get $m(i+1,j+1)=m(i,j)+1$. Move the origin by one while only one input crosses a grid boundary. Each argument separately can only increase the response by zero or one. Even if the diagonal speed was unknown, starting with shifted grids of width $b>1$ would force $m(i,i)=i+d$ with $d=m(0,0)$. Positive speed forces block length $b$. Reaching stage one from zero by self-action forces unit speed.

[T] The decisive step uses the gap remaining between the two moving stages. For either direction of the initial gap let $f(n)$ be its remainder after one step. Then $0\le f(n)\le n$, and both $f(n)$ and $n-f(n)$ are nondecreasing. Aligned blocks give $f^{\circ b}(bn)=b f(n)$. If $f(n)>0$, the final gap is strictly larger than $f(n)$. Every step must therefore start above $n$ and remove at least $n-f(n)$. Their total is exactly $b(n-f(n))$. Equality forces the amount removed to be constant from $n$ to $bn$, and iteration extends this to every larger gap.

[T] Suppose one command, anywhere, produces less progress than the signal would make on its own. For a signal one stage ahead the gap must then close. Otherwise the previous argument forces every lead to persist unchanged, contradicting that single slowdown. Translation and order now give the [threshold theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/SourceOrigin.lean) on the active branch.

$$
m(i,j)\ge m(j,j)\quad\Longleftrightarrow\quad i\ge j .
$$

[T] The threshold compares the response with autonomous continuation. The command-blind rule $m(i,j)=j+1$ passes every scale and never slows down. At each fixed positive speed $d$, ordering sources by inclusion of the outputs attainable at each signal gives a unique least operation, $j+d$ above or at threshold and $j+d-1$ below. Preferring fewer attainable outcomes is an additional selection criterion.

## Which sources survive? {#sources}

[T] Return to unit renewal. Require retention, $m(i,j)\ge j$. Now every command below threshold stalls. Above threshold define $p(x)=m(x,0)$. The gap argument gives $p(x)=\min(x+1,p(y))$ for $x\le y$. Thus the first observation of $p(y)<y+1$ fixes the response on the entire ray, with $L=p(y)$. If no such observation exists, the upper limit on progress disappears.

$$
m_L(i,j)=\max(j,\min(i+1,j+L)),\quad L=1,2,\ldots
\qquad
m_\infty(i,j)=\max(j,i+1).
$$

[T] Every member works at **every integer width** greater than one. For a finite limit the signal after $b$ steps is $\max(j,\min(i+b,j+bL))$. Shifted division commutes with this expression. For an arbitrary source the proof uses a finite representative on each bounded experiment, so it does not have to decide whether progress will ever saturate. Exact agreement at one width for all pairs and shifts implies agreement at every width. This is a theorem of the [response classification](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSourceResponse.lean). Testing only finitely many pairs gives no such guarantee.

[T] Retention matters. The operation $m(i,j)=i+1$ passes every scale and slows some signals down, yet can erase progress. Even parity is a valid report under this operation and renewal. It would violate the classification of finite instruments below.

## What must an instrument retain? {#instrument}

[T] A calibration survey and an operating controller have different access requirements. Write $W(i)=\sum_{s=0}^{t-1}q(i+s)$. Sliding by one drops one term and adds its successor, so $W(i)-W(0)=i$. A single raw reading can supply all phase readings exactly when it can decode the full stage. Collecting readings over successive states is a different protocol.

[T] A controller with at most $n+1$ reports reads a raw port $v(i)$ and selects a resource from the current report alone. Demand that a report can be reused as either input to the operation and through renewal without ambiguity. No order is imposed on reports. If stages $x<y$ give the same report, command $x$ maps the first to $x+1$ and leaves the second at $y$. Hence $x$ and $x+1$ must agree as well. Renewal propagates that equality forever. Finiteness forces a first merger, and every resulting cut works in both slots. Up to renaming, the only reports are

$$
c_k(i)=\min(i,k),\qquad 0\le k\le n .
$$

[T] With this calibrated code, **one trial** at $(k,0)$ determines the whole visible table within the forward class. Put $z=c_k(m(k,0))$. For any pair, the reading must equal

$$
c_k(m(i,j))=\min\bigl(k,\max(j,\min(i+1,j+z))\bigr).
$$

[T] The underlying table is unique exactly when $z<k$. If $z=k$, the distinct limits $k+1$ and $k+2$ give identical reports for every pair. Because the reports compose, repeated experiments using only these reports cannot separate the two either. A finite limit $L$ therefore needs at least $L+2$ reports for identification. The unbounded rule eludes every finite instrument of this kind.

## Joint selection through actual production {#selection}

[T] Let $A_i$ consist of the resources admissible at stage $i$ that produce the certified successor and preserve organization. The certificate supplies an element at each stage. To test cross commands we separately require each such resource to admit command $j$ and produce the state predicted by $m(j,i)$. The [experiment](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSourceExperiment.lean) reads the actual production result, with failure represented separately. Competing laws are compared on the same calibrated ray with the same sensor.

[T] With decidable equality of raw readings, a [finite instrument](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSourceInstrument.lean) can both maintain the orbit and identify the law exactly when some $k\le n$ passes all three tests.

$$
\begin{aligned}
v(i)=v(j)&\ \Longrightarrow\ c_k(i)=c_k(j) &&(\forall i,j),\\
\bigcap_{i\ge k} A_i&\ne\varnothing,\\
m(k,0)&<k .
\end{aligned}
$$

[T] The first condition makes the cut readable. The second provides one resource for the merged tail. The third distinguishes the law. To construct the device, compare a reading with the first $k$ raw readings. Use the certified resource for a match and the shared resource otherwise. For maintenance alone the first two conditions suffice, even without cross trials.

[T] Suppose each stage has a unique required resource $a_i$ with decidable equality. Calibrate the trial at capacity $n$ independently of the operating port. Let $J_h$ be the latest index $i$ with $1\le i\le h$ and $a_i\ne a_{i-1}$, or zero if none. The [running lower bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSourceSelection.lean) on a viable identifying cut is

$$
B_h=\max\bigl(1+\min(m(n,0),n),\,J_h\bigr).
$$

[T] This bound never decreases. A readable cut $k\le n$ works indefinitely exactly when $B_h\le k$ at **every** horizon. The first strict violation rules it out permanently. The witness for supply is provided by the source. Observing one token being used does not establish its uniqueness. With alternatives one must use the intersection test.

[T] In a [realization of both signatures](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSourceCases.lean) the law, raw readings and executed stages are fixed. The limit is one. A single resource change at stage $d>0$ requires $d+1$ reports for maintenance and $\max(2,d)+1$ for both tasks. Two alternating resources defeat every finite controller of this class. Any finite constant record can be shared by a source that keeps going and one that demands a new resource too late for the chosen capacity.

The [last loss theorem](./renewal-feedback#last-loss) asks how feedback can produce scale consistency and when seeing it helps a lineage reproduce.

Exchange instruments between two prepared sources. A difference that follows the instrument is consistent with a readout effect. If the ordering of sources reverses on exchange, a ranking independent of the instrument requires additional restrictions.

## A test that can fail {#test}

[P] Fix the ray, resource tests, admissible restarts, command preparation, scale and port before measuring outcomes. Check diagonal motion, retention, one slowdown and shifted blocks. Keep a different width and off-diagonal pairs for prediction. For a three-report device apply command two to stage zero. A report of one predicts a single-step limit. A report of two leaves every limit of two or more possible. Refine the sensor before claiming a unique law. A mismatch on a reserved pair rejects the joint model. No finite series establishes the universal premises.

The result selects **compatible pairs of sources and observers**. A physical claim that a particular pair occurs more frequently would also require dynamics for creation, competition and loss of such pairs. Lean checks the classification and the production models. [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/SourceOrigin.vr) independently checks the structural arguments for a first collision, propagation through renewal with resource transport, and incompatible demands at a blind port.
