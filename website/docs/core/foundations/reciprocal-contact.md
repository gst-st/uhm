---
title: Why would a source need feedback?
description: A test with two neighboring stages predicts which partners can renew each other. An alternating source separates immediate conflict from lasting influence.
---

Two partners can both advance and still fail to reproduce their next states. One may have skipped a step the other needed. Does this make the ability to tell partners apart indispensable?

**A single encounter can mislead.** There is a source where every pair of different stages fails the exact test. Yet after three returns of the result, the initial command makes no difference at all. To tell a temporary conflict from a lasting one, follow two neighboring stages through time.

## What the primary assumptions actually determine {#freedom}

[T] Take an [ordered ray](./source-selection#basis) of distinct states reached by successive self-productions. Stage $j$ numbers a completed history. Its own next stage is $D(j)=j+1$. The product $m(i,j)$ uses the description at stage $i$ on the state at stage $j$. The bridge requires the projection to respect self-production, closure on the ray, cross-production with each usable resource of the signal, and sound diagonal returns. Different stages cannot denote the same executed state.

**[T] Representation theorem.** A table on the natural numbers admits such a realization with all thirteen Actica conditions, injective naming and a self-production certificate from Autogeny if and only if

$$
m(i,i)=i+1,\qquad j\le k\ \Longrightarrow\ m(i,j)\le m(i,k).
$$

[T] The diagonal comes from executed self-application. The second condition comes from A-4 and the action on arrows. For the converse, [extend the table](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSourceFreedom.lean) to an integer chain with two endpoints. The bottom command is idle, the top command shifts by one. Negative signals advance autonomously under interior commands. On nonnegative cells use the given table with negative command addresses clipped to zero. [Actual production](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRouteModels.lean) consumes one unit on the certified run and refuses zero. The same ordered ray supports every such table. This is an existence statement across realizations, not freedom to change a given physical source.

[T] Hence the two extreme cases are admissible. With $m(i,j)=i+1$, command zero rolls stage two back to one. With $m(i,j)=j+1$, every partner works and two independent self-renewals suffice. The axioms and the bridge alone require none of the three phenomena universally.

## When is the gain retained? {#retention}

[T] Retention means that no command takes the signal below its attained stage. A [local production test](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaClosedRoute.lean) is necessary and sufficient. Whenever a command leaves a state fixed, repeat it on the state's own successor. The products must differ.

$$
\bigl[\forall i,j\quad m(i,j)\ge j\bigr]\quad\Longleftrightarrow\quad
\bigl[\forall i,j\quad m(i,j)=j\ \Rightarrow\ m(i,D(j))\ne m(i,j)\bigr].
$$

[T] At the first rollback for a fixed command, monotonicity sandwiches the preceding output and the falling output between the same two consecutive integers. Both equal the preceding stage. Thus every rollback has a two-step witness, renewal followed by its erasure. Retention still permits two different inputs to merge.

[T] There is also a sufficient organizational condition. Let naming carry ray arrows to program arrows, and let evaluation carry program arrows to pointwise arrows on that ray. Compare the founder's program with the idle program of A-2. The direction from idle to founder would force an arrow from zero to one. The ray forbids this. The other direction, composed with naming, gives retention and monotonicity in the command. Comparability and the two transports are additional requirements. Below, **local dynamics** means the two conditions of the representation theorem plus these two resulting inequalities.

## When is the return path forced? {#route}

[T] Consider two live states. Each acts once as a command with a fixed choice of target among the two states. Both products survive exactly once. Their output order can depend on the input. There is no extra store. Call the outputs $u,v$. Suppose $v$ is independent of the first input. Calibration on the diagonal gives $v(i,j)=j+1$.

[T] In local dynamics it suffices to find **one** input where the unordered pair of products differs from the two private renewals, including multiplicities. This is equivalent to both commands targeting the second state. If the first targeted itself, its private renewal would always survive. If the targets crossed, exchanging the inputs would preserve the product pair, forcing both private renewals by autonomy. Conversely, with the common target, inputs zero and two cannot produce stage one, by retention. Thus the [unique return path](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactWindow.lean) is

$$
(u(i,j),v(i,j))=(m(i,j),j+1),\qquad u_0=i,\quad u_{t+1}=m(u_t,j+t).
$$

[T] If the channel roles are known, actual dependence of the first output on the second input already forces this wiring with the diagonal law alone under the stated routing and autonomy assumptions. A third register, disposal, duplication or changing the targets are outside the theorem.

## How the same interaction creates different demands {#contact}

[T] On fresh copies run the same action in both directions. A partner is exact if each product equals the recipient's own successor. A weaker criterion requires only that both advance. These are two distinct ways of evaluating the very same products.

$$
J_m(i,j)\iff m(i,j)=j+1\ \land\ m(j,i)=i+1,\qquad
P_m(i,j)\iff m(i,j)>j\ \land\ m(j,i)>i.
$$

[T] From age $s$ let both participants and the available partners range over **all** stages at least $s$. Write $E_s(J_m)$ if no two distinct participants have a common exact partner. Self-contact always works. Define two possible persistent differences between neighbors.

$$
L_s:\ \forall k\ge s,\ m(k,k+1)=k+1,\qquad
H_s:\ \forall k\ge s,\ m(k+1,k)=k+2.
$$

[T] Under $L_s$ a younger command leaves its older neighbor waiting. Under $H_s$ an older command drives its younger neighbor one step past its own renewal. Either condition forces $J_m(i,j)\iff i=j$ throughout the tail. Command order extends the failed contact to any larger gap. For mere progress the exact criterion is $E_s(P_m)\iff L_s$. A persistent lead alone does not establish this.

**[T] Finite prediction.** Start the return process at the two neighboring stages, once in each order. If in either run the two outputs are still distinct after $t$ steps, then within $[s,s+t]$ **only equal stages** can renew each other exactly. Equal channels stay equal. Neighbors can only coincide or preserve their one-step separation. The surviving orientation therefore certifies one of the two inequalities at every intervening contact.

## What survives a change of scale? {#persistence}

[T] Suppose the returned response [settles](./renewal-feedback#feedback) pointwise, so that $u_{t+1}=g(i,j)+t$ for all sufficiently late steps of each preparation. Finite tracking modes suffice. Neither a common settling time nor periodicity is needed. The [contact theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaJointContact.lean) gives

$$
E_s(J_g)\ \Longleftrightarrow\ \neg J_g(s,s+1)\ \Longleftrightarrow\ L_s\lor H_s.
$$

$$
\exists i,j:\ g(i,j)\ne j+1\quad\Longleftrightarrow\quad
\exists s:\ E_s(J_m)\land E_s(J_g).
$$

[T] Why does just one difference suffice? Once settled, the two channels travel together with a constant offset. A lag can only be one step. A positive lead may be larger, but raising the lower signal to the immediate neighbor still gives the leading command's own renewal by signal order. Either way the dynamics itself supplies a persistent neighboring pair. Conversely the two possible failures at the boundary exhaust the ways for the settled neighbors to miss exact renewal.

[T] When [no loss of tracking is final](./renewal-feedback#last-loss), any surviving difference forces exclusion from stage zero. On any initial block of $w>0$ stages, an encoder followed by a deterministic partner choice then needs **exactly $w$ possible reports** for perfect reproduction, for both laws, even with unbounded partner choice. Equal reports would choose one partner for different states. Sending the stage within the block attains the bound. This counts distinguishable reports in one reading. Additional memory, side information and multiple readings change the question.

## Where do the two situations come from? {#environment}

[T] On a full finite Boolean cube take a reversible interaction preserving the number of occupied positions. If it is more than a permutation of wires, the [branching theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/InquiryBranching.lean) supplies an input edge and fixed outputs that change in opposite directions. Keep the other input bits fixed. On each of the two outputs independently use a zero to leave a fresh stage untouched and a one to renew it once. Both preparations now present the two neighboring stages, in opposite orders. With either persistent difference, each can self-renew but they share no exact partner. The proof uses the actual pair of production calls. It assumes access to the edge, the two channels, fresh copies and the same coupling at both exits.

[T] With just these two stages offered to the actuator, the reciprocal product test recovers the opposed contacts of the [lineage experiment](./renewal-feedback#offspring). Under its recurrent loss bound, persistent lag, sufficiently wide calibration and composable finite reports, growth is equivalent to successful resource supply and identification of the settled law. The stock of contacts and inheritance protocol remain explicit. Choosing between two partners and solving the whole block are different tasks.

In a [closed population](./causal-selection#selection) the carriers of these laws become the partners. Two same-signal trials identify differences that can sustain their own reproduction.

Test each direction on a fresh preparation before alternating the two contacts. Two successful transfers from fresh starts can still compete for the same consumable. A full return to the joint starting conditions is a stronger test of mutual renewal.

## Two controls that can reverse the conclusion {#controls}

[T] **Keep an earlier partner.** Set $m(i,0)=1$ and $m(i,j)=1+\max(i,j)$ for positive signals. Every participant advances. Distinct positive stages cannot reproduce each other exactly, yet stage zero works with all of them. Omitting the available stock from the definition of conflict gives an incorrect prediction.

[T] **Alternate the direction of failure.** For a younger command, wait unless it is the immediate odd predecessor, in which case renew normally. For an older command on an odd signal, advance the signal twice. Otherwise renew normally. Every unequal raw pair fails. Yet after at most three returns both channels coincide, giving $g(i,j)=j+1$ everywhere. The source even satisfies the scale criterion. Agreement of scales alone implies no surviving influence.

[P] Before a trial fix the available partners, exact success criterion, ages and horizon. Predict the raw contact matrix from the two final readings. Then measure the withheld pairs directly, including older partners in a separate control. One successful off-diagonal pair inside a certified window refutes the joint assumptions. Coincident final channels alone give no positive prediction of compatibility.

Lean checks the representation, routing, contact, capacity and counterexample theorems. [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/JointContact.vr) independently checks product cancellation, retention along an orbit and order transport of overshoot. [Finite controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_joint_contact.py) exercise routes and changing schedules. The results concern the specified dynamics. Identifying such a mechanism in nature requires a physical experiment.
