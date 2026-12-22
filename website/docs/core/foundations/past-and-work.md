---
title: Was there a first event?
description: How an autonomous rule can bound the past of a present state, and why connecting two devices can make a reserve accessible.
---

Two devices can each deliver exactly zero units in isolation. Connect them with four reversible contacts and the pair can deliver as many as five. Where did those units come from? If we witness a payout, can we infer a first step?

Three questions matter. Does the rule admit a state with no predecessor? Must the past of **this particular state** have a beginning? What made the first permitted transition happen? The first two admit exact answers for finite autonomous dynamics. The third concerns the physical realization of a formal action.

## Can the source stay still? {#anchor}

[T] In a [two-object model](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAnchorRest.lean) the unique anchor $t$ names the only activation. It sends the other object $b$ to $t$, so the distinction required by Actica is real. Yet every command fixes $t$, including that activation. Every sequence of commands therefore leaves the initial state unchanged.

How can this satisfy A-8? The object has two distinct arrows to itself. Continuing along one of them makes the two arrows indistinguishable. This loss of a distinction between arrows obstructs representation of the whole chain by one object in the sense of A-8. The sequence of objects stays constant.

The model satisfies all 13 conditions of the strict Actica signature, injective naming and homogeneity of the underlying category. Its Autogeny realization has a reproduction certificate at any natural-number price. With zero supply a free call succeeds and leaves the state unchanged. A priced call is refused. A certificate specifies sufficient resources. It does not deliver them.

Consequently the conditions imply neither a first change of state nor a positive initial reserve. Counting the execution of an identity as an event would still require a way to distinguish execution from the absence of a call.

## Locating a boundary without setting time zero {#past}

[P] Take $N$ complete states and a single total update $F$. The state includes everything affecting the next transition, including the controller and clock phase. Consider all histories compatible with the rule. Count one step per execution. The rule does not specify when execution occurs or how long a step takes.

[T] Discard states with no incoming step. Repeat on the remaining states. After $N$ rounds the survivors form the set $C$.

$$
C=F^N(X),\qquad x\in C\ \Longleftrightarrow\ \exists k>0:\ F^k(x)=x.
$$

$$
x\in C\ \Longleftrightarrow\ \exists (x_j)_{j\ge0}:\ x_0=x,\ \forall j,\ F(x_{j+1})=x_j.
$$

Here $x_0$ denotes the present and indices increase into the past. A path of length $N$ repeats a state. Determinism keeps all subsequent steps on that cycle. Conversely a cycle can supply arbitrarily many earlier turns. The [constructive proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaFirstBoundary.lean) selects no initial state.

For $x\notin C$ every history extended as far back as possible starts at a state $a$ without a predecessor. Necessarily $F(a)\ne a$, since otherwise it would be its own predecessor. For $x\in C$ a beginningless past is possible. A finite history may also have entered the same cycle.

[T] [Two distinct states merging](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaFirstSource.lean) in one step is equivalent to the existence of at least one state without a predecessor. This is a property of the entire table. To infer a beginning for a particular present, test that state against $C$. If one reading represents several states, a beginning is forced only when none of the compatible states lies on a cycle.

This yields a check across scales. If every complete state has a predecessor, so does every observed state under a projection $q$ covering all observed states and satisfying $qG=Fq$. An apparent beginning calls for a check of coverage, apparatus preparation and the exactness of this equation.

## When a payout witnesses a beginning {#meter}

[P] Specify the receiver in advance. Each departure from $x$ permanently delivers an integer amount $p(x)\ge 0$. There is no return, outside supply or feedback from the receiver's fill level. Let $\mathcal P$ be the class of meters with zero total delivery on every closed walk. The reserve $E_p$ measures [total available future delivery](./available-work#work).

[T] Exactly those readings $p$ that vanish on $C$ are admissible. A positive payout on a cycle would repeat indefinitely. Elsewhere the payouts add up to the first entry into $C$. In particular,

$$
E_p(x)=p(x)+E_p(Fx),\qquad
x\notin C\ \Longleftrightarrow\ \exists\,p\in\mathcal P:\ E_p(x)>0.
$$

The two directions have different experimental force. A positive payout to a prespecified receiver proves a beginning within this model. The converse constructs an admissible **mathematical counter**. Turning each count into usable work would require a physical receiver.

[T] With payouts capped at one per step, the unique greatest counter assigns one off $C$ and zero on $C$. Its reserve $H$ counts the steps remaining before the cycle. For $F^n(y)=x$ and $x\notin C$,

$$
H(y)=n+H(x),\qquad n+H(x)\le N-1.
$$

A longer transient future leaves less room for the past. A chain of $N$ states ending in a fixed point attains the bound. [Proof and infinite counterexample](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaFirstHistory.lean).

[T] For the same meter the original reserve obeys

$$
E_p(y)=E_p(x)+\sum_{j=0}^{n-1}p(F^j y).
$$

Two histories meeting at the same present have the same original reserve exactly when they have already delivered equal totals. Consider four states. Both $a$ and $b$ lead to $x$, which leads to a fixed point. One incoming branch pays zero, the other pays $k$. Both pay one more unit from $x$. The present source and its entire future agree, yet the original reserves were $1$ and $k+1$. A retained receiver would hold precisely the missing distinction.

## Testing the assumptions {#limits}

[T] On the integers take $z\mapsto z+1$ and pay one only at $z=0$. The available reserve is one before delivery and zero afterwards. Every state has a predecessor. There is a first payout and no first motion.

[T] Even two states suffice once the controller can choose between waiting and discharging. An unbounded past of waiting is compatible with a subsequent discharge. A claim about a beginning must account for what selected that moment. The [wait control](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaFirstLoad.lean) shows the cost of treating a menu of possibilities as an autonomous history.

## How a connection unlocks a reserve {#joint}

[T] Suppose that the original operations attain the reserve $E$ from every state. Adding operations increases the optimum somewhere exactly when a new transition with payout $o$ and supply $i$ satisfies

$$
o+E(y)>i+E(x).
$$

Follow such a transition by the old optimal plan from $y$. If there is no violation, summing the old inequalities bounds every path. For a free reversible contact the test reduces to whether the old reserve differs at its ends.

[T] The [coupled devices](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaJointStock.lean) have two rows of five sites, each with an empty outlet. Place $M$ marks in total. Each row permits return and diversion. Four additional contacts cross between rows. A contact replaces an occupied pair by its complement when exactly two of its four sites are occupied. Otherwise it does nothing. The controller knows the full configuration.

$$
E_{\rm joint}(M)=
\begin{cases}
0 & M\in\{0,10\},\\
M-1 & 1\le M\le9.
\end{cases}
$$

The last mark cannot be extracted. At full occupancy all contacts are blocked. In all other cases with at least two marks, one can extract a unit within eight ticks, then repeat. This is a sufficient bound. The shortest plan may be faster.

| Marks per row | Separate | Coupled |
|---|---:|---:|
| 0 and 0 | 0 | 0 |
| 1 and 1 | 0 | 1 |
| 5 and 1 | 0 | 5 |
| 5 and 5 | 0 | 0 |

Below full occupancy there is a gain exactly when both rows are nonempty or one row is full. The largest increase is five. Each withdrawal reduces the original count by the exact amount delivered. If the contacts are available from the start, the joint reserve already includes this possibility. Coupling explains the **availability of work**. The original marks still need a source.

Repeat the work measurement with the link disabled and with the same initial joint state. The difference measures the effect of opening that channel under the permitted controls. Include the cost of switching and restoring it before claiming a repeatable gain.

## A falsification test {#test}

[P] Fix the wiring in advance. Label sites in order using lower case in the first row and capitals in the second. Cross-contacts operate on `aceA`, `aceC`, `abBD`, `ABbd`. Test all 1,024 configurations with empty outlets. Count only marks retained by the receiver at each tick. A returned pulse pays zero. Exceeding the bound, a change of total charge, or failure of the specified plan to deliver its predicted amount falsifies the device's correspondence with the table. Preparation, reading, actuation and empty receiver cells require separate calibration in joules.

The question about multiple copies has a precedent in the distinction between passivity and complete passivity in [Pusz and Woronowicz](https://link.springer.com/article/10.1007/BF01614224). This finite contact model counts marks. It makes no inference about quantum equilibrium.

The general proofs use Lean. Verum checks [predecessor transport and cancellation of a common residual](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/FirstSource.vr), [finite return, call and contact models](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/FirstControls.vr) with [separate statements and mutation tests](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/work_contracts.py). An [independent enumeration](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_first.py) compares orbits with iterated images and recovers the optimum by reverse search.

[When does a possibility become an event?](./actuality-and-charge) Predicting a shared outcome across incompatible continuations and testing the origin of local charge.
