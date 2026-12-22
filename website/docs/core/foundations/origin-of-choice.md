---
title: What makes one input come first?
description: What a source can infer from repeated readings, how the starting point affects choice and which links can replace one record while preserving the rest.
---

Two lamps take turns lighting up. An observer can tell whether each lamp has changed since the last reading. Both have. A thousand switches later there is still no reason to choose either lamp first. Now let both go dark for an instant. One stays as it was, the other changes. **The first event at which the lamps agree makes their histories distinguishable.**

This experiment separates four questions. What breaks symmetry? Which differences can the source observe? Can it use them to decide which probe to try first? Why should it keep one of the links it finds and discard another?

## What Actica permits {#source}

[T] For every deterministic transition $T:D\to D$ there exists a source satisfying all 13 Actica conditions and injectivity of representation in which self-application reproduces $T$ on a designated part of the state at every step.

Take a depth $m$ and a label in $D$ with an extra idle value. On labels, idle acts by identity. Every active value transforms an active argument by $T$ and leaves idle alone. Depths add in the full construction. Self-application gives

$$
(m,x)\longmapsto (2m,T(x)).
$$

At a fixed depth distinct acting labels can induce identical transformations of objects. Injectivity of representation permits this. Both a stationary projection and the complete choice mechanism below can be realized. The signature therefore leaves the projected law undetermined.

[T] There is also a direct obstruction. Suppose a symmetry fixes the full initial state, commutes with the transition and permutes lines while preserving equality of readings. Every subsequent comparison table is then invariant under that permutation. A rule respecting renaming cannot pick one of two exchangeable inputs. This induction includes internal memory whenever it is part of the full state. Equal first frames alone are compatible with hidden asymmetry.

## Measuring a difference without a shared vocabulary {#memory}

[P] A line can be tracked from frame to frame. The lines share an event order and a recording start. Each line compares its own readings for equality. We never compare colours or polarities across lines. Write $f_i(t)$ for the reading of line $i$. Its profile over the first $n$ frames is the table

$$
E_i(s,t)=[f_i(s)=f_i(t)],\qquad 0\le s<t<n.
$$

[T] For a common autonomous transition with $q$ possible hidden states, the first $q$ frames decide equality of profiles for the entire future. Every later state already occurred in those frames. In any later comparison both times can be replaced by earlier representatives simultaneously for all lines. The recorder can stop as soon as all lines separate even without knowing $q$.

Full state readings admit a shorter description. Suppose equal readings always imply equal next readings. The first return at time $n$ to the value at time $r$ determines the whole equality table. The transient has length $r$ and the period is $n-r$. A coarse sensor can violate this conclusion. The streams $0000\ldots$ and $0010\ldots$ with a single one have the same first return and different profiles.

## The limit of isolated self-application {#mirror}

[T] Assign a line to every element of a finite group. Suppose each line independently iterates $a\mapsto a^2$ from its own element and detects repetitions of complete values. The lines are all distinguishable **exactly for groups of size one or two**.

Inversion carries each trajectory to that of its inverse and preserves the equality table. Full separation therefore requires every element to be its own inverse. All nonidentity elements then reach the identity in one step and share a single profile. The identity differs at the very first comparison. This obstruction concerns the specified readings. Interaction with a shared moving marker changes the result.

## One motion, many inputs {#marker}

[P] Now there is a single trajectory $x_{t+1}=T(x_t)$. A line at position $a$ receives only the bit $[x_t=a]$. The recorder still compares each line with its own past.

[T] On a finite system two positions $a\ne b$ are distinguishable if and only if

$$
(\exists t,\ x_t\in\{a,b\})\ \land\
(\exists s,\ x_s\notin\{a,b\}).
$$

| Motion of the marker | What repetitions reveal |
|---|---|
| Misses both positions | Two constant histories |
| Always occupies one of the two | Complementary readings, identical tables |
| Visits one and travels outside the pair | Exactly one reading changes between the two chosen frames |

[T] With one position per group element and motion $x\mapsto x^2$, complete separation requires commutativity. The visited elements commute pairwise as powers of one element. At most one position can be missed. For any visited $a\ne e$ and arbitrary $b$, at least one of $b,ab$ is visited. In either case cancellation yields $ab=ba$. Every pair of distinct elements includes a visited one.

This constrains the design. The same group with this marker on all elements cannot also provide addressing on the [triangle with two involutions](./formation-of-links#triangle). Isolating a cell there requires $ab\ne ba$. The experiment below separates the functions. The obstruction does not automatically extend to a different observation scheme.

## Choice, order and the origin of the record {#order}

[T] Given just the profiles and a complete inventory, a particular line can be selected consistently under all renamings exactly when its profile is unique. Swapping two identical profiles preserves the input to the rule and changes the required answer. For a unique profile, return the sole line with that value. This is a criterion for the possibility of choice. Different unique profiles can serve different goals.

A total order requires pairwise distinct profiles. The implementation appends one bit per comparison in increasing order of $t$, then $s$. Equality is coded as zero and difference as one. For records of equal length the numerical order of these codes is lexicographic and survives extension. A tie withholds the order. Reordering the inventory cannot break it. Giving priority to repetition over change is a convention. The reverse convention works too.

[T] **Stability under extension differs from stability under a new starting point.** Write $F_x(i)$ for the code of a line at an admissible start $x$. A single-valued partial rule respecting renaming can select the same physical line $i$ at every admissible start exactly when for every such $x,y$ and every bijection $u$ of lines

$$
\bigl(\forall j,\ F_y(u(j))=F_x(j)\bigr)\ \Longrightarrow\ u(i)=i.
$$

Necessity follows from consistency of answers. For sufficiency, on each renamed input choose the image of $i$ under the renaming. If the same input arises in two ways, the first map followed by the inverse of the second fixes $i$. Hence the two answers agree. Abstain elsewhere. This proves existence given the family of admissible starts. The single-run recorder is never given that family.

[T] On a ring of 11 positions with $x\mapsto 2x\bmod 11$, every nonzero start visits all ten nonzero positions. All 11 lines are distinguishable at a fixed start. Yet shifting by five steps replaces $x$ by $-x$ and permutes profiles by $i\mapsto-i$. With 11 frames **only position zero** can be selected consistently across all nonzero starts. Its reading is constant and it alone is fixed by this permutation. Starting from zero makes every line constant.

## How memory requirements determine link selection {#loss}

[P] Which distinctions must the source retain? Permit forgetting the old contents of a nonempty set $D$ of cells. Initial values vary independently and each cell has at least two possible values. After transformation $F$, all distinctions outside $D$ must remain recoverable and the old values inside $D$ must leave no trace. The precise condition is

$$
F(z)=F(z')\ \Longleftrightarrow\ \forall j\notin D,\ z_j=z'_j.
$$

This allows recoding of the retained data. Fix the transmission protocol. The same packet enables the same set of recipients at every step. Each recipient executes the same sequence of local commands without feedback or auxiliary copy. All others retain their values.

[T] Such a sequence exists exactly under two conditions. The local commands admit a [common reset](./autonomous-inquiry#blank) from every initial value, and the recipient set equals $D$. Varying only one discarded cell forces delivery to it and forces the local result to be constant. An inverse command takes that constant to the identity. The same law would erase a distinction at any unintended recipient. Conversely, resetting exactly the chosen cells gives the required equivalence. For empty $D$ doing nothing suffices.

[T] With hidden wiring, the most permissive sound policy accepts a realized record exactly when **every** realization compatible with it meets the requirement. Given a nonconstant sensor and stable contacts, [compensated probes](./formation-of-links#calibration) identify the recipients exactly. When a reset exists, the running search retains a link code exactly when it allows the specified cell alone to be forgotten. The same link fails for a different target cell. Readings alone cannot determine which goal to pursue.

## From the first record to autonomous inquiry {#launch}

[T] There are three types of lines — cells, pulses and commands. The recorder waits for complete separation within each type. It assigns the cell roles and orders the pulse and command inventories. With an empty record and identical initial counters the source enters [autonomous inquiry](./formation-of-links#launch) if and only if all three conditions hold.

1. Within each type, repetition histories are pairwise distinct.
2. For each cell there is a packet of admissible length that allows exactly its old contents to be forgotten.
3. A single adaptive experiment separates all pairs that any future actions can distinguish.

Reassigning roles preserves feasibility. The first complete report refers to the contents of the chosen physical cell before observation began, up to distinguishability by future probes. The previous bank is preserved until the switch. Self-application of the Actica source realizes the whole transition.

[T] A concrete experiment connects the ring to three cells, six triangle pulses and eight square symmetry commands. Each cell sensor reports the image of vertex zero. For all initial cell contents and every layout, entry is equivalent to four simultaneous checks. The marker starts away from zero, positions within each type are distinct, the two distinct nonidentity signal involutions do not commute, and packets of length four are allowed. Positions of different types may coincide. The number 11 is an example. The general criteria are independent of it.

If a symmetry exchanges two choices and fixes all initial data, a deterministic rule respecting it must return a fixed output. It can return the pair as a set. Selecting one member requires data or a convention that breaks the symmetry.

## What the experiment takes as given {#boundary}

[P] The system needs persistent line identity, equality tests, a common recording start, input types, storage for the record, a way to execute the rule, a known law of local commands and a retention objective. Watching the marker leaves the cells undisturbed. The construction proves realizability in Actica. Freedom of the projected transition rules out necessity for every source. [Recovering a common starting event](./common-start#epoch) gives the condition for replacing the shared start. The [probe experiment](./common-start#contact) implements the comparisons on suitable inputs.

[Experimental test](../../reference/falsifiability#temporal-choice) · [Proofs and reproduction](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#origin-of-choice)
