---
title: A moving source and an empty battery
description: Predicting departure from rest, reconstructing available work and testing whether a finite source can pay for indefinitely many advances.
---

A signal arrives at every contact. The receiver never collects a single mark. In a second experiment it can collect four, but taking the first one immediately leaves it with at most three in total. Both experiments use the same six sites and the same contact law.

These are predictions of the [return circuit](./renewed-development#port). They separate the occurrence of a change, the amount we can extract and the information needed to extract it. We can derive the last two from a specified physical interface. We can also ask which observations would rule out rest before we ever observe self-contact.

## Predict the missing action {#motion}

[T] Hide the diagonal of the action table $m$. For a command $a$, expose only its action on inputs different from itself. Suppose the row $m(a,\cdot)$ is reversible on the complete state space. Then

$$
m(a,a)\ne a\quad\Longleftrightarrow\quad
\exists x\ne a:\ m(a,x)=a .
$$

If another input already arrives at $a$, injectivity forbids the hidden input from arriving there as well. Surjectivity gives the converse. The missing output is the unique value absent from the rest of the row. On an infinite space a single collision witness still suffices to predict motion. A finite unsuccessful search need not certify rest. [Proof and control](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaWorkMotion.lean).

There are three limits to this inference. Reversibility of an entire apparatus need not survive when part of it is hidden. Even a reversible row can generate a two-state alternation. And the test predicts the result **if the contact occurs**. It cannot make the contact occur.

[T] The [anchored construction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRooted.lean) realizes an arbitrary deterministic self-update, including identity, alongside the thirteen conditions of Actica and certified self-production in Autogeny for a preserved organization. Consequently those conditions alone cannot exclude rest. [Continued development](./renewed-development#closure) requires escaping every attainable absorbing bound and recurring opportunities to act under the stated order and production laws.

## Which quantity is conserved? {#charge}

[T] Start with the [four-site interaction](./origin-of-the-copier#contact) that exchanges each marked pair with the complementary pair. Assign an integer reading to each occupied site after subtracting its empty baseline. Require the sum to be invariant. Three input pairs give

$$
A+B=C+D,\qquad A+C=B+D,\qquad A+D=B+C.
$$

Thus $A=B=C=D$. Conversely any common weight works. Overlapping contacts propagate that equality through a connected network if all these local inputs can be tested. The dynamics fixes the additive charge up to the unit, including the trivial zero reading. Identifying a nonzero unit with physical energy requires calibration. The classification assumes additivity and says nothing about arbitrary nonlinear observables.

## Measure work without assigning energy to states {#work}

[P] Fix the load and the boundary before the experiment. For every allowed transition from $x$ to $y$, record the amount $o$ exported to the load and the amount $i$ supplied from outside in a common indivisible unit. Include all initial controls and changes of the apparatus that affect later choices. The table is finite and the recorded edges can be composed at equal states. We can stop at any step. External supplies are available as declared, with no additional credit limit.

[T] Compute the largest net output within a horizon. Include zero even at a dead end.

$$
V_0(x)=0,\qquad
V_{n+1}(x)=\max\bigl(\{0\}\cup
\{o-i+V_n(y)\mid x\xrightarrow{i,o}y\}\bigr).
$$

[T] On $N$ states, no closed route pays a positive net amount **if and only if** there exists a nonnegative reserve satisfying the inequality below on every edge. Its smallest possible value is the actual optimum over all finite routes.

$$
o+E(y)\le i+E(x),\qquad E_{\min}(x)=V_{N-1}(x).
$$

A strict improvement at horizon $n+1$ requires at least $n+2$ distinct states. Each extra step must improve the remaining route. Returning to a previously used state would then yield a positive net amount. The [constructive proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaWorkHorizon.lean) deletes each visited state from a finite list. The [route calculation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaWork.lean) supplies a path attaining the optimum. This is a finite, discrete version of the available storage principle in [Willems, Theorem 1](https://homes.esat.kuleuven.be/~sistawww/smc/jwillems/Articles/JournalArticles/1972.1.pdf#page=8).

[T] This yields a second independent test of rest. A net payment forces a strict decrease in every admissible reserve. If the entire source appears unchanged, check for a missed input, a hidden state or an invalid cycle law. When the exact reverse with exchanged readings is also available, both inequalities force equality.

**An infinite source changes the conclusion.** Consider an endless ladder on which every step moves up and pays one unit. There is no profitable cycle because there is no return at all. Yet no finite reserve at the first rung can finance every prefix. The ladder is a counterexample to the test, not a proposed source of power.

## How much is one observation worth? {#control}

[P] In wire order $abcdeq$, the last site is the outlet. At every tick choose either to return the borrowed mark or to swap the outlet with an empty cell of a receiver before the return contact. In the latter case count only the mark actually retained. We assume access to a fresh empty cell per diversion. We price neither its preparation nor the controller. The resulting quantity measures extractable marks through this interface.

[T] For the 64 states [six ticks suffice](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaWorkPort.lean) with full initial knowledge. The computed values satisfy $V_6=V_7$ everywhere. The reserve inequality bounds every longer strategy, including adaptive strategies. At $101110$ five steps yield at most two, six can yield three. For an empty outlet and $m$ marks in the other five sites, capacity is $\max(0,m-1)$ except that a completely full row yields zero.

[T] At $100001$ the outlet changes at every contact and both choices restore the same state. Capacity is zero. At $111101$ diverting now gives one and leaves two available. Waiting one tick preserves all four. Returning the retained mark later by [reversing the joint operation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaWorkRecharge.lean) restores the original source and empties the receiver. Supplying the wrong bit cannot restore the pair. One recovered mark can therefore also restore a lost opportunity.

[T] Four phases of the same orbit look identical at the outlet before and during every contact until the first diversion. Whatever the waiting time, one initial phase then faces the losing choice. No finite controller using only these readings attains the optimum for all inputs. [One extra bit at entry suffices](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaWorkControl.lean). Read $d$ once. If marked, wait one tick. Otherwise wait three. Then divert for six ticks. This rule achieves the maximum amount in at most nine ticks. It makes no claim to the shortest time with partial observation.

## What pays for unbounded development? {#scale}

[T] Suppose each successful self-update consumes at least one fixed unit. Refusal holds the state. Under the [development criterion](./renewed-development#recurrence), escaping every earlier state requires arbitrarily many successes. Sum the reserve inequalities. If $K_n$ counts successes, $I_n$ the total import and $E_n$ the remaining reserve, then

$$
K_n+E_n\le E_0+I_n.
$$

[T] With finite initial storage, cumulative import must grow without bound. This imposes no fixed rate per unit of time. In particular the six-site circuit by itself cannot fund continuing growth by permanent diversion, however cleverly it is controlled.

[T] Remove the fixed minimum. Divide the remainder into $b>1$ equal shares at each step, keep one and use the others. In [the coupled calculation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaWorkScale.lean) the production law receives the actual number of granted subunits and accepts every positive grant. Measured in initial units, after $n$ steps

$$
E_n=b^{-n},\qquad W_n=1-b^{-n}.
$$

Every step advances the cell. The entire stock spent stays below one. This model assumes indefinitely fine division, sensitivity to arbitrarily small grants, unbounded state resolution and continued execution. Nothing here establishes a physical device with those properties. The contact law determines neither the first endowment nor the occurrence of the first tick.

For a repeating protocol, draw the boundary around the controller as well as the working cell. If the complete configuration returns exactly, the change of any single-valued potential on it sums to zero. A positive net delivery per cycle then requires an exchange across the boundary or a change omitted from the record.

## A discriminating experiment {#test}

[P] Fix the switch, receiver and cost boundary in advance. Prepare all 64 states in concealed order. Compare full observation, outlet alone and one initial reading of the fourth site. Count retained marks separately from pulses. For each diversion try the exact inverse with the recorded and the opposite bit on separate copies. An excess over the six-step bound, restoration with the wrong bit or a systematic loss under the one-bit rule falsifies the implementation. An energy experiment must additionally meter the drive, preparation, sensing, switching and reset.

Lean verifies the general theorems. Verum independently checks [composition and departure](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/Work.vr) and [local charge and diversion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/WorkControls.vr) with [mutations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/work_contracts.py). An [independent set model](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_work.py) enumerates whole operation sequences and both directions of the joint transfer.

[Was there a first event?](./past-and-work) Reconstruct a boundary of the past and test what changes when two sources are connected.
