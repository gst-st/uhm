---
title: When does an action survive a change of scale?
description: How later observations separate states, how to certify a finite horizon and why preserving changes can still lose transitions.
---

A ring has seven positions. A lamp lights at just one of them. On the first reading the observer sees only two possibilities. Move the ring one step and read again. Two dark positions can now give different answers. After five steps the history of one lamp identifies every starting position. The experiment has turned time into a way of distinguishing states.

What if a second instrument combines some of those states? Three questions have different answers. Can it predict its own next reading? Does the same action always produce the same change? Can it keep every allowed transition, with its domain intact?

## When to stop refining {#depth}

Take a deterministic system with actions $a$, updates $T_a$ and elementary binary questions $o$. Define $x\sim_n y$ to mean equal answers to every question after every action word of length at most $n$. The empty word is allowed. Then

$$
x\sim_{n+1}y\quad\Longleftrightarrow\quad
x\sim_0 y\ \land\ \forall a,\ T_a x\sim_n T_a y.
$$

Each step splits precisely the classes whose successors have become distinguishable. If the **whole partition** remains unchanged for one step, it is final [T]. Apply the recursion again to see why. One pair can agree for many rounds and still split. Without an initial difference in some answer, deterministic continuation alone creates none.

**Shortening a witness [T].** Suppose any family of pairwise distinguishable states has size at most $N$. Any successful experiment contains a successful subsequence of length at most $N-2$, keeping the same two preparations, order and final question. We can delete actions even when the raw state and action spaces are infinite. The subsequence need not be a prefix.

To see the bound, choose a shortest separating subsequence of length $r$. Its subwords distinguish at least $r+2$ representatives in pairs. At length zero the two initial states suffice. Remove the first action and use the $r+1$ representatives supplied by induction for the two successors. If neither starting state can be added, each agrees with an old representative on all subwords. The starting states agree on every proper subword, so their representatives must coincide. That contradicts separation by the full word. On the seven-cycle, positions 1 and 2 first differ after five forward moves with the lamp at 0. The bound is sharp. For the classical finite-machine setting see [Moore, Theorem 6](https://www.cs.cmu.edu/~cdm/resources/Moore1956-gedanken-experiments.pdf).

**How to certify the bound.** Let $p$ be a panel of actual questions, each possibly following its own word. Its image contains exactly $N$ profiles. Equality of profiles captures all future agreement precisely when

$$
p(x)=p(y)\ \Longrightarrow\
\bigl(\forall o,\ o(x)=o(y)\bigr)\ \land\
\bigl(\forall a,\ p(T_a x)=p(T_a y)\bigr).
$$

This is also equivalent to the capacity bound above [T]. If the condition fails, the disagreeing pair and one representative of every other profile give at least $N+1$ distinguishable states. For an eight-cycle, looking at the lamp now and after one through five moves gives seven profiles. Two positions still agree. The sixth move separates them. Counting seven records in a sample cannot certify the bound. Exhaustive search needs complete lists of actions and elementary questions.

## Two settings test the new scale {#scale}

Now assume [two complete rows with distinct exclusions](./two-interventions#two) on seven profiles. Each preserves and reflects equality for every bit on its permitted inputs. Subtract the inferred missing word by XOR. The change space $D$ has eight elements, the visible addresses are $D\setminus\{0\}$ and a step with label $a$ sends $x$ to $x\oplus a$ when $x\ne a$. Zero labels the idle step.

Let $q$ record the same addresses on a second scale. It may merge addresses. Compatibility means equal pair changes always have equal images. **It suffices to compare the changes within each of the two measured rows** [T]. The common change can differ between rows. Equivalently there is a unique affine description on these addresses. Its linear part is unique on $D$.

$$
q(x)=L(x)\oplus b,\qquad L(x\oplus y)=L(x)\oplus L(y).
$$

The two directions generate four addresses. On the three visible members of that subgroup the two rows fix the missing reading. On its other coset they give the same increments. Choosing one reading there fixes the last independent direction. For any two distinct visible addresses $u,v$ the missing reading is

$$
b=q(u)\oplus q(v)\oplus q(u\oplus v).
$$

One row can mislead. Swapping 1 and 2 passes the row with label 3 yet separates the equal changes $1\oplus4=3\oplus6$. With fifteen addresses two rows can also mislead. An observer returning the AND of the top two bits is constant along the two low-bit directions and fails the general test.

## Which transitions survive? {#loss}

For any such closed binary space, put $E=L(D)$ and use centred readings. For an allowed step $x\to y$ with label $a$ the image is an allowed step precisely when

$$
L(x)\ne0\quad\land\quad L(y)\ne0.
$$

The image label $L(a)$ can be idle. Every step on the punctured image lifts from any representative of its initial address [T]. The complete law with **every** original step survives exactly when $\ker L=\{0\}$ on $D$. Equivalently, the compatible readings separate visible addresses and the inferred missing reading never occurs. A genuine merger brings that reading into the data. This is a measurable failure of strict transfer.

For example, drop the top bit. The step $2\to3$ survives, $2\to6$ becomes idle and $5\to4$ ends at zero. To study the restricted law, declare the entire zero fibre outside its domain and retain the lost cases in the record. Filtering at each scale gives exactly the same surviving steps as filtering after composition. A lost step cannot reappear. Differences of surviving records recover the whole image spectrum precisely when at least two distinct nonzero addresses remain.

## What a further action reveals {#contexts}

Compare two preparations along a common history. While every step is permitted on both branches, the difference stays constant. An implementation that also returns an ordinary profile at an excluded input has a different testable consequence.

Keep the seven labelled preparations and append, on independent repeats, the full reading after each selected action. Let $M$ be the set of their excluded inputs. Assume each selected action has a total implementation on the same profiles. For two different pairs with the same nonzero change, the four endpoints are distinct. **The equality survives precisely when all four avoid $M$** [T]. At an excluded input the predicted translation would reach the missing word. Any available reply therefore introduces a nonzero discrepancy at exactly one endpoint of a comparison containing that input. The other three cannot cancel it.

In the eight-change chart the complements of the seven zero-sum four-sets are the seven lines of three addresses $\{u,v,u\oplus v\}$. A four-set survives exactly when its complementary line contains all of $M$. This gives a prediction for joint readings before any of the excluded replies is known.

| Exclusions tested | Surviving four-sets | Changes including zero | Possible active settings |
|---|---:|---:|---:|
| None | 7 | 8 | 7 |
| One | 3 | 14 | 1 |
| Two, or all three on a line | 1 | 19 | 0 |
| Any set contained in no line | 0 | 22 | 0 |

The [general classification](./two-interventions#patterns) also allows 16 changes. **Sixteen is impossible in this experiment.** Seeing it calls for checking the matching of preparations, the completeness of the appended readings and the original row assumptions. Even a panel sufficient for predicting all future states can lose the uniform action law when it includes a new question of the form “act, then read”.

The [independent experiment](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/intervention_experiment.py) reconstructs permitted permutations and tests every reply assignment for up to three exclusions. All 1,029 two-exclusion completions give 19 changes. [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ContextChecks.vr) checks the local defect calculation and counts the surviving four-sets for all 128 selections of exclusions. These are synthetic checks.

**Protocol [P].** Register the profiles, allowed inputs, continuations and second instrument in advance. Test the two rows and record losses separately. Compare every predicted equality and inequality on fresh runs. Use the last table only for a system that actually defines the additional outputs, for example a simulator with a declared total update. An unavailable action supplies no such reading. Noise, drift and changes of population require a separate statistical model.

A coarsening can preserve a particular decision even if it loses the transition law. Test the present policy by intersecting its acceptable actions over each coarse class. Test the next probe by comparing its successors as well. With corruptible records the [cost already incurred](/docs/core/foundations/operational-processes#compression) can distinguish histories with the same set of possible states.

## Proofs and scope {#proofs}

[ObservationDepth](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ObservationDepth.lean) works directly with Autogeny. [ScaleOfActions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ScaleOfActions.lean) proves extension, strictness, lifting and composition. [ContextLaw](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ContextLaw.lean) and [ContextSpectrum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ContextSpectrum.lean) link these tests to actual later questions and the finite census. The results classify deterministic observations under the stated conditions. The number of stable states and the physical availability of the actions remain experimental inputs.
