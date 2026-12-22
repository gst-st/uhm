---
title: Why must a source keep an option open?
description: How continued action constrains preparation, why entropy can rise under reversible dynamics and what selects a direction of time.
---

Imagine a device waiting for its last opportunity to take in energy. The arrival time is unknown. While it waits, it may rewire its connections and even change how it receives energy. What must survive the change?

If the device can keep running on its own, it can afford to lose its receiver. If it would eventually stop without the transfer, at least one route from reception to continued operation must be available at every possible arrival time. **The function is essential. Its physical carrier can change.**

We defined [retaining a request](./pending-and-arrow#option) by the ability to act later without another reminder. What makes retention necessary at all, and how much room does it require under reversible dynamics?

## Which options matter? {#choice}

[T] Take a graph of allowed actions. A goal is possible when some finite path leads to its fulfilment. After a step, the set of possible goals can only shrink. Any continuation available after the step was already available through that step. An **immediate** capability can still arise, for instance when assembly of a receiver is complete.

Preserving the ability to execute every exact transition, including the one just taken, is equivalent to having a path back. Requiring preservation of everything would rule out irreversible progress. At a fork with two irreversible branches a source can act indefinitely on either branch and still lose one alternative on its first move.

For a chosen family of actions a weaker exact criterion suffices. Suppose any permitted path can count as a delay. In a finite graph **each reachable region with mutually reachable states and no exit must contain a way to perform each initially possible action in the family**. Equivalently, after any finite delay, every finite sequence of such requests can be served in order, including repetitions. Each service consumes an actual step. This guarantees neither a deadline nor automatic selection of the path. [Proof and fork example](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaLateService.lean).

## What makes a connection essential? {#survival}

[P] Separate three regimes. While the offer is pending, the source follows a law $F$. At the last opportunity it can accept via an edge of $H$ or proceed on its own via an edge of $G$. After that only private transitions $G$ remain. The full state includes reserves and every condition for continuation. Edges record admissible production. Refusals and idle waiting do not count as work.

[T] In a finite system indefinite private production is possible exactly when a private cycle is reachable. Write $L(x)$ for this property. It suffices to test for a walk as long as the number of states. The proof also constructs a rule for selecting the next step throughout the viable region.

The graph determines whether operation can continue if the final offer comes now.

$$
Q(x)\ \Longleftrightarrow\ L(x)\ \lor
\exists y\,\bigl(H(x,y)\land L(y)\bigr).
$$

When the first branch is excluded, the possibility of continuing at every arrival time requires preserving the second route throughout the waiting interval. An open port can lead to a dead end. We can compute the relevant distinction before observing a single successful trial. [Graph test](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaVital.lean).

In Autogeny a reproduction certificate specifies an admissible resource for a call. If every such call is always privately available, the first branch holds everywhere. A genuine dependency on the environment is needed for an essential connection to arise. The joint realization checks the 13 Actica conditions, uniqueness of the anchor, injective naming and agreement of successful self-applications with certified production in Autogeny. A zero grant holds the state here. Only completed calls advance the step count. [Foundational link](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaThermalSource.lean).

## How much room does waiting need? {#capacity}

[P] Fix the private and reception tables **before** choosing the waiting dynamics. Partition the finite full state space by the capability just derived.

$$
A=\{x:\neg Q(x)\},\qquad B=\{x:Q(x)\},\qquad a=|A|,\quad b=|B|.
$$

Assume $a>0$. From every state in $A$ the source must be able to take the last offer or do without it at every step from 1 through $n$. It cannot yet do so at step zero. This specifies a launch and retention requirement. An arbitrary trajectory need not satisfy it.

[T] Among all permutations of full states, a suitable law exists **if and only if**

$$
na\le b .
$$

The layers $F(A),\ldots,F^n(A)$ are pairwise disjoint. If two layers intersected, cancelling the common steps would give a premature return to $A$. Each layer has volume $a$ and all lie in $B$. Conversely, give each initial point its own chain of length $n$ in the working region and extend those assignments to a single permutation. Additional locality, energy or wiring constraints require a new sufficiency test. [Proof and construction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaWindowVolume.lean).

**Example.** Of 12 microstates, 3 are initially unready. We require 3 steps of guaranteed readiness. This uses all 9 suitable states. At step four every launch must return to the unready region. The full microstate may have changed.

[T] Even without a guarantee, for each delay $j$ count the starts $r_j$ that remained ready without interruption from the first step through that delay. For every horizon $h$,

$$
\sum_{j=1}^{h} r_j\le b .
$$

The same state budget limits both duration and the fraction of reliable starts. Under uniform preparation in the initial region, the mean number of successive ready steps before the first return is at most $b/a$. This finite return-time count is related to [Kac's lemma](https://www.mat.univie.ac.at/~bruin/ET3.pdf#page=23). Ergodicity is unnecessary here. [Proof and saturation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnBudget.lean).

## What follows for entropy? {#volume}

[P] Give the microstates equal measure and fix a macroscopic observation. If a scale strictly orders volumes and adds under independent composition, every comparison of a gain with a rational bit value is determined. For $k>0$ compare $k$ copies with the addition of $\ell$ two-state systems.

$$
\Delta S\ge \ell/k\ \text{bit}
\quad\Longleftrightarrow\quad
b^k\ge 2^\ell a^k .
$$

For a real additive scale in bits this gives $\Delta S=\log_2(b/a)$. Lean proves the integer criterion and a bracket between adjacent marks of width $1/k$. A guaranteed launch for $n\ge1$ steps therefore forces a gap of at least $\log_2 n$ bits under this observation. [Scale calibration](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaEntropyScale.lean).

The continuation test defines the regions here. The gap compares the start with each step of the window. Inside the window the reading stays constant. A finer instrument may resolve other volumes. Sample a starting state and a delay uniformly from all pairs in the window. The probability of landing in any fixed collection of $d$ cells of volume at most $q$ each is at most $dq/(na)$. Averaging over delays cannot justify this bound at a specific delay.

A physical Boltzmann interpretation requires an independently justified microstate measure and thermodynamic macrovariables. Receiver readiness alone supplies neither. An isolated device must include its power source. Omitting the environment requires a separate check of reversibility and volume preservation.

## Why can time still be reversed? {#reversal}

[T] A guarantee for the entire launch region is equivalent to the same guarantee for the inverse permutation. Both exclude a return to the starting region inside the window. Place the preparation in the middle of a reversible history and volume is larger **on both sides** when the gap is positive. [Goldstein, Tumulka and Zanghì](https://arxiv.org/abs/1602.05601) also discuss the distinction between low volume and selection of the past.

At any fixed delay in the window, a uniform start in $A$ reaches $B$ with probability one. From a uniform start in $B$ the probability of reaching $A$ under the same law is $a/b\le1/n$. Select the exact final microstates produced by the first experiment and apply inverse dynamics instead, and all return.

For any realizable word of readings, the number of forward microscopic histories equals the number of reversed histories under the inverse law. Under uniform preparations the conditional frequency ratio equals the ratio of final to initial cell volumes. [Whole-history identity and fluctuation bounds](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaFluctuation.lean).

## How hidden preparation changes the sign {#hidden}

[T] Keep the instrument and the reversible action fixed. The instrument distinguishes two groups of three sites. The numbers in parentheses are microscopic weights in units of one eighth. The action always swaps sites three and four.

| Preparation | Before | After |
|---|---|---|
| (4, 0, 1) and (0, 2, 1) | 5 to 3 | 4 to 4 |
| (4, 1, 0) and (2, 0, 1) | 5 to 3 | 7 to 1 |

The initial readings agree. Even the multiset of microscopic weights agrees. Entropy of the readings increases in the first trial and decreases in the second. For two equal cells the exact comparison is $4^4\cdot4^4 < 5^5\cdot3^3 < 7^7\cdot1^1$. Repeating the same swap restores the initial distribution.

For any table replace weights within each cell by their mean. At any threshold add up the excesses above it. Averaging hides some of the excess. Permutation preserves the microscopic total at each threshold, so visible concentration is nonincreasing at all thresholds exactly when the hidden part is nondecreasing at all thresholds. If the initial weights are constant within cells the hidden part starts at zero. This orders later states relative to the start but does not order successive steps. [Exact balance and counterexamples](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaConcentration.lean).

The [majorization theorem](https://arxiv.org/pdf/2104.11605#page=1) relates this order to convex functions. For unequal cells entropy of cell labels alone loses volume information. See [classical observational entropy](https://arxiv.org/abs/1905.03841).

For a finite reversible update the probabilities of complete microstates are permuted. Their Shannon entropy stays fixed. A growing marginal entropy can therefore coexist with full reversibility. State the partition and the correlations discarded by the instrument before comparing entropies.

## How to distinguish the mechanisms {#experiment}

[P] Measure the continuation and reception graphs independently. Then exhaust the unready starts and vary the delay before the last offer. Record the first loss of readiness for each start. Test the sum of durations and, at saturation, predict the first return before measuring it. Separately compare reversal of the reached states with a fresh uniform preparation in the same observed region.

A violated bound points to specific checks. Look for omitted environmental states, a changing law, selection of successful starts or a mismatch between elapsed time and completed steps.

The volume gap has a conditional explanation. A sustained thermodynamic arrow still requires a physical measure, an account of initial correlations and a reason why subsequent interactions find an environment with the requisite preparation. Assuming a fresh environment at each step would already select a direction of time.

Lean checks the general statements in the linked modules. Verum independently checks [three proof steps](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/Retention.vr) and [finite tables](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/RetentionControls.vr). [Statement tests](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/work_contracts.py) include deliberate errors. [Small-system enumeration](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_thermal.py) tests the bounds and sign changes.

[Where is the direction of time stored?](./correlations-and-time) Follow a record as it forms and gets used again in a closed environment.
