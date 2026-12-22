---
title: What can two interventions predict?
description: From distinguishability to a transition law, a sharp threshold for seven profiles and a test with a new question.
---

A device has seven distinguishable states. We know six transitions for one setting. The seventh state is excluded from that trial. A second setting gives us six more transitions with a different exclusion. Can we write down the other five tables in advance and test them on fresh runs?

**Yes, under a testable condition on the answers.** For each yes-or-no question, compare any two runs at the same setting. Equal answers before the intervention must stay equal afterwards. Unequal answers must stay unequal. Each setting must change at least one state and keep its excluded state out of the outputs. Two complete tables with different exclusions then suffice. A single table need not extend to a full family.

## What action entails {#origin}

In Math Foundations, Apeiron is the preformal starting point. The first mathematical object used here is a witness to a distinction. It consists of a finite string of allowed actions and a question whose answers then differ between two preparations. The absence of any such witness is equivalent to operational equivalence in Autogeny [T]. Each question in a finite panel may use its own continuation.

Reversibility needs a further argument. Both the thirteen-condition formulation of Actica and its Diakrisis dual admit a model in which action $d$ sends $x$ to $x+d$ on the natural numbers. Two steps return the object, even up to equivalence, only for $d=0$. An observer representing the unit step everywhere by one involution must record $q(x+2)=q(x)$ and can distinguish at most parity. The bound is attained [T].

Even full observability and reversibility leave room for alternatives. The map $(x,y)\mapsto(x\oplus y,y)$ on bit pairs is reversible. It fixes a point and interchanges two others. A question that passes the equality test on the whole domain must keep its answer at the fixed point and hence everywhere. No such family separates the interchanged pair. This control tests the measurement assumption itself.

## What has to recur {#row}

Let $A\subseteq\{0,1\}^n$ be the set of **distinct** answer profiles. Repeated occurrences of a record do not increase $|A|$. The symbol $\oplus$ marks the questions on which two records differ. It makes sense before we assign any addition to physical states.

A setting with exclusion $a\in A$ is a relation on $A\setminus\{a\}$. Every allowed input has an output and at least one pair differs. For any two recorded transitions $x\to y$ and $z\to w$ test

$$
\forall i\quad (x_i=z_i\iff y_i=w_i).
$$

**Single setting [T].** The result is unique and the action on profiles undoes itself. For a binary question the test is equivalent to $x_i\oplus y_i=z_i\oplus w_i$. One changing pair gives the entire vector $d_a=x\oplus y\ne0$. Each output is $x\oplus d_a$. It is an allowed next input and a second step reverses the first. The word $m_a=a\oplus d_a$ is absent from $A$. Otherwise it would produce the forbidden output $a$.

If two-step return of answers has already been established, forward preservation of equality suffices. Repetition gives the converse. In an Autogeny system, return of the profile entails return up to all future observations when the questions separate operational equivalence classes. Hidden states with the same answers may still change.

## Why two suffice {#two}

**Common missing word [T].** Let $a\ne b$. Start at $a$, use setting $b$, then setting $a$. The first step changes the profile so the second step is allowed. If we land anywhere except $b$, applying setting $b$ again gives the absent word $a\oplus d_a$. The second step must therefore have reached $b$, giving

$$
m=a\oplus d_a=b\oplus d_b.
$$

Adjoin $m$ to the records only and move the origin there. This gives $B=\{0\}\cup\{x\oplus m:x\in A\}$. Shifts by $d_a$ and $d_b$ preserve $B$. Each exchanges zero with its excluded address and follows the measured table elsewhere. They are distinct and nonzero, so all four shifts in the following set preserve $B$.

$$
H=\{0,d_a,d_b,d_a\oplus d_b\}.
$$

**Threshold [T].** If verified periods form a subgroup $H$ and $|B|\le 2|H|$, then $B$ is closed under $\oplus$. Indeed, if the sum of $x,y\in B$ is absent, both are outside $H$ and $y$ is also outside $x\oplus H$. The disjoint sets $H$ and $x\oplus H$ together with $y$ require at least $2|H|+1$ places.

For seven profiles $|B|=8$. Any third qualifying setting with a new exclusion $c$ must give the same $m$, and closure ensures that the required answers exist in the alphabet. Every $x\ne c$ thus has a unique prediction

$$
T_c(x)=x\oplus c\oplus m.
$$

For example, number the three-bit words from 1 to 7. Setting 1 exchanges 2 with 3, 4 with 5 and 6 with 7. Setting 2 exchanges 1 with 3, 4 with 6 and 5 with 7. This gives $m=0$. Before testing setting 5 we already know its pairs, 1 with 4, 2 with 7 and 3 with 6.

**Boundary [T].** In four bits take $A=\{1,2,3,4,5,8,9\}$. Flipping the low bit passes the test with exclusion 1. There are 14 different changes including zero, so no second such setting with another exclusion is possible. One table alone cannot guarantee extendibility. If the profiles are known, extendibility can also be tested without running any actions.

## A test on the records alone {#census}

Form the set of all changes $D=\{x\oplus y:x,y\in A\}$, including zero. For $|A|\ge2$ a family of qualifying tables for every exclusion exists exactly when $D$ is closed under $\oplus$ and $|D|=|A|+1$ [T].

In the forward direction all settings give a single $m$. Each nonzero difference between inputs is a permitted output of one setting after shifting the origin, and every $a\oplus m$ occurs on a changing pair. Thus $D=B$. Conversely, for $u\in A$ the translated records $A\oplus u$ lie in $D$ and leave exactly one free position $r$. Translation by $r$ preserves $D$, so $m=r\oplus u$ gives $B=D$. Two distinct completions are impossible because translation by their difference would move the single vacancy. The transition formula now builds the tables and gives the [visible path law](./dynamics-of-distinctions#paths).

**Gap [T].** For seven distinct profiles of arbitrary width

$$
|D|=8\quad\text{or}\quad |D|\ge14.
$$

If $D$ is closed, repeatedly halving on any changing bit shows that its size is a power of two. Also $|D|\ge|A|$. Otherwise there are four records $P=\{a,b,c,d\}$ with $z=a\oplus b\oplus c\oplus d\notin D$. They form an affine frame of a binary cube. Seven of its eight directions already lie in $D$. The remaining three records lie outside that cube, since every vacant vertex differs from an occupied one by $z$. Their sums with $P$ add first four, then at least two and finally at least one new difference. Two rows overlap in at most two places. Covering the third completely would require two disjoint edges of the frame, whose sum would give the forbidden $z$.

The general strict bound $4|D|<7|A|$ also implies closure. The threshold is known in additive combinatorics from [Green and Tao](https://arxiv.org/abs/math/0703668) and [Diao's classification](https://arxiv.org/abs/0805.0392). In the local proof, at most one vertex of each opposite pair in a translated cube can be occupied. With one through four occupied sites, adding $P$ covers at least 4, 6, 7, 7 sites respectively. Summing over translations counts every record and every difference eight times. Failure of closure therefore implies $7|A|\le4|D|$. Equality occurs for $\{0,1,2,4\}$ with seven differences. For seven profiles this general count alone would still allow 13.

## All patterns of change {#patterns}

**Complete classification [T].** Fix the labels of seven distinct preparations. Group their 21 unordered pairs by equal changes and add the zero change. A nonzero change occurs on disjoint pairs, hence at most three times. Three occurrences cover six sites and determine a setting with the seventh excluded. Conversely each active setting gives such a class. Count settings by distinct exclusions.

| Distinct changes including zero | Possible active settings | Labelled partitions |
|---:|---:|---:|
| 8 | 7 | 30 |
| 14 | 1 | 105 |
| 16 | 0 | 70 |
| 19 | 0 | 35 |
| 22 | 0 | 1 |

Why does this cover questions of **any finite width**? Subtract the first record by XOR. The other six differences define a linear map from six formal bits. Its kernel $K$ lists exactly the vanishing even sums of records. No difference of distinct sites can belong to $K$. Conversely, quotienting the six-bit space by any such subspace realizes seven distinct records. Enumerating subspaces by adjoining whole cosets gives 248 kernels. All can be realized in at most six bits. Their restrictions to pair comparisons give exactly 241 partitions. The counts are independent of any frequency in nature.

**A counting argument.** For each zero-sum four-set mark its complementary triple. Two triples share at most one point, since three common members of the four-sets would force the remaining two to agree. Two triples through a point force the third by adding the two zero sums. The possible degrees are 0, 1 and 3. A point of degree 3 is precisely the excluded site of a setting. Write $u,t$ for the counts of points of degrees 1 and 3. Each four-set contributes three collisions of changes, so the total is $u+3t$. A class of three pairs accounts for three collisions but reduces the number of distinct changes by only two. Thus

$$
|D|=22-u-2t.
$$

Here $3\mid u$ and $u+t\le7$. If $t>0$, a pencil of three triples covers all sites, hence $u+t=7$. A degree-one point must share its unique triple with every degree-three point, so $u>0$ implies $t\le2$. This gives exactly the five rows. [Further readings after actions](./stable-distinctions#contexts) impose another restriction.

## Can equal pair patterns hide a different law? {#six}

Suppose seven labelled records are measured again with another panel. The differences admit an additive map to the new differences exactly when every old zero sum remains zero, that is, $K\subseteq K'$ [T]. The condition is necessary by addition. It suffices because two descriptions of a difference then give the same output. There are only two tests on distinct profiles.

1. Preserve every equality between two pair changes.
2. Omit each label in turn. If the XOR sums of two triples on the remaining six sites agree, preserve that equality too. The grouping is immaterial.

The second test is redundant as soon as any nonzero change repeats. Add its four-site relation to any six-site relation. The result has two or four sites, and two distinct records cannot sum to zero. Thus the pair tests already force the six-site relation.

Only the 22-change row hides ambiguity. Its single partition represents eight kernels. There is either no further relation or exactly one vanishing six-set, with seven possible omissions. Two different vanishing six-sets would force two records to coincide. For example, take the labelled words $(0,1,2,4,8,16,31)$ and replace 31 by 32. Both panels have 21 distinct nonzero pair changes, yet $1\oplus2\oplus4=8\oplus16\oplus31=7$ while $8\oplus16\oplus32=56$. Transfer fails in this direction.

**Independent checks.** Appending one question refines the pair partition. Complementing its answers has the same effect. The [refinement graph](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/seven_partition_audit.py) has 2,797 reachable partitions including intermediate panels with repeated profiles. The 64 cuts give 179,008 transitions. Exactly 241 partitions separate the zero reference from every pair.

The program [intervention_experiment.py](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/intervention_experiment.py) also searches all 11,440 seven-element subsets of the four-bit alphabet using the equality test to find permitted permutations. In 240 panels all seven settings exist. Holding out five settings for each calibration pair gives $240\cdot21\cdot30=151200$ exact comparisons. These synthetic checks share data across splits. They are separate from the Lean proof of the gap and from measurements.

If the new question is chosen after seeing the answers, its success on those same answers measures separation of the sample. Freeze the question and its predicted transition before preparing the next source to test whether the separation transfers.

## Testing a new question {#experiment}

Choose coordinates on the resulting eight addresses. For an extra binary question $p$ on the same seven nonzero addresses compute

$$
s=\bigoplus_{x:\,p(x)=1}x.
$$

If $s=0$ the answer is affine and there are still eight changes. If $s\ne0$ the question agrees with a unique affine question everywhere except address $s$. This is the geometry of the [length-seven Hamming code](https://errorcorrectionzoo.org/c/hamming743). Difference $s$ has no visible pair containing $s$. Each of the other six nonzero differences has exactly one such pair out of three. Exactly six classes split in two, giving 14 changes [T]. Retain the exceptional answer in the data. It may reveal a real dependence on context.

**Protocol [P].** Fix the seven preparations, questions and their continuations, two calibration settings, the excluded inputs of all settings and the handling of failures before the trial.

1. Use independent repeats to check the stability of the seven distinct profiles. Compute $D$ from all pairs. Fourteen or more changes exclude the full law on the records alone.
2. Test all six allowed inputs at each calibration setting. Compute $m$ and lock the 30 directed predictions for the five remaining settings before the next series. Keep devices and input labels fixed.
3. On fresh runs compare **every** observed output with its prediction. A mismatch refutes the joint implementation hypothesis. Do not discard a setting after seeing its outputs for failing the very condition under test.
4. Test the extra question on the same preparations. If it distinguishes preparations previously identified, the underlying set changes and the count for seven fixed profiles no longer applies. Record omissions, failures and noise separately. Without stable answers and full coverage the exact test is inconclusive.

The domain matters. Reintroducing the excluded input as a fixed point can take the composition of total channels outside the family even for the binary table. Conversely, reflections on seven residues give reversible channels with associative wiring, yet two visible paths require different closing settings. Both controls run in the [operational model](./operational-processes#composition).

## Scope {#proofs}

Seven is measured here. Two settings give a unique law on answers and conditional predictions for the others. The availability of five physical devices, stability of the separating questions across scales and the nature of microscopic states remain separate physical questions.

The [link to Actica and Autogeny](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaLimits.lean) uses the actual Math Foundations definitions. In the [network package](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network), Lean proves the full table, attainability and the exact additive transfer test. Verum checks the logical refinement step, local binary identities and the incidence count under its stated hypotheses. The finite graph is independently enumerated in Python.
