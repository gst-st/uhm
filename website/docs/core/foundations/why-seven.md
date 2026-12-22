---
title: Why seven states and eight changes?
description: Counting states by possible refusals and changes by moving two copies of a system together.
---

Imagine a device with no display. You can try a move and learn whether the device accepts it. Repeating an accepted move undoes it. How many different positions could an experimenter identify?

Reversibility alone leaves the answer open. A stronger result comes from watching **where moves become impossible**. In one connected regime the refusal pattern forces seven distinguishable positions. Run two copies together and there are eight distinguishable ways for their positions to differ. Neither count enters the rules of the experiment.

Here *stable* means that all future answers to the declared questions agree for any states grouped together. This is the [action criterion of Autogeny](./stable-distinctions). It says nothing about relaxation times or robustness to measurement noise.

The [derivation from action and observation](./action-origin) explains when these controls can be obtained from a larger repertoire. It recovers reversibility, unique refusals and the square law. It also tells us when the seven positions exhaust the sector.

In the [shared-register problem](/docs/reference/premises#shared-register) seven counts possible error locations. Here it counts distinguishable instrument positions. To identify the two counts in one experiment, match each error location to an instrument position and test how commands transport those labels.

## What has to be measured {#rules}

Take a set of preparations with decidable equality, of unspecified size. Fix three controls $F,G,T$. These are explicit requirements [P].

1. Each control refuses at exactly one position. Elsewhere it moves the device to a different position, and repeating it there restores the starting position. A refused command leaves the position unchanged and signals refusal.
2. Different controls have different refusals. They never take the same edge. For every pair, whenever both orders of the two moves are legal, they end together.
3. The three controls connect the preparations by legal paths. For the pair $F,G$ there is at least one position from which **every** word in that pair remains legal.

The third condition concerns two experiments. One explores with all controls, the other withholds one. Under the first two rules the second experiment has a short test below. The claim concerns this specified set of controls. Extra actions or sensors require a new check.

**Reconstruction theorem [T].** Under these conditions there are exactly seven positions. Each defines a different class of future refusal answers. Two preparations suffice to measure a change. Moving both by the same legal word defines exactly eight classes of ordered pairs. Joining pairs end to end gives a well-defined group law on these classes, isomorphic to $(\mathbb Z/2)^3$.

Dropping just the requirement of a perpetual start leaves exactly one alternative. If every position can reach a refusal of the first pair, the connected system has exactly three positions. Both cases occur. Finiteness itself follows from the proof.

## Where the numbers come from {#broken-square}

Call the refusals of $F,G$ respectively $a,b$. The local square rule forces

$$
c=G(a)=F(b).
$$

To see why, set $c=G(a)$. If $F(c)\ne b$, both orders would be legal from $F(c)$. One would end at $G(c)=a$, so the other would have to enter $a$ by an allowed $F$ move. Reversibility forbids that.

The three positions $a,b,c$ form a closed path under this pair. They are precisely the positions from which some word can encounter a refusal. Reversing a legal path proves the converse. To detect this region, check the two controls now and after at most one accepted move.

Every other position $u$ lies in a closed square

$$
u,\quad F(u),\quad G(u),\quad F(G(u)).
$$

The entries differ by reversibility, absence of fixed points on allowed moves and absence of shared edges. The square rule closes the last side. For finite systems the first two controls alone therefore allow $3+4k$ positions. The **smallest closed subsystem exhibiting both behaviours** has $3+4=7$ positions. Several such squares may coexist.

Why exactly one square in the connected experiment? If $T$ refused inside the path, it would refuse at $c$ and exchange $a,b$. The path would remain isolated. Thus $t$, the refusal of $T$, belongs to a square. Applying the same local rule to the other two pairs forces

$$
T(a)=F(t),\qquad T(b)=G(t),\qquad T(c)=F(G(t)).
$$

The path and that square now close under all three controls. Connectivity leaves no other positions. Conversely a fresh refusal $t$ outside the path and exactly seven positions imply connectivity. This also gives a test without a census. For a fresh refusal, the system has exactly seven positions iff every allowed $T$ move reverses whether a refusal is reachable with the first pair.

## What the observer can actually tell {#answers}

Ask for each pair whether indefinitely continuing with either control is possible in **every** order. Take the pairs in the order $GT,FT,FG$, first answer least significant. The measured answers on

$$
a,\ b,\ c,\ t,\ F(t),\ G(t),\ F(G(t))
$$

give the seven nonzero binary words in numerical order. Each control toggles its own answer on its allowed domain. The bits have acquired an interpretation through experiments. No binary coordinates on the original preparations were required.

There is a second check using only individual refusals. Ask whether $F,G,F,T,T,T,T$ respectively would refuse after the following words, read from left to right.

$$
\varnothing,\quad\varnothing,\quad G,\quad\varnothing,\quad F,\quad G,\quad FG.
$$

Each question picks out just its named position. This proves separation at depth at most two. With a fresh third refusal but without connectivity, every extra position remains outside this block forever. All extra positions have the same future answers, forming **one additional class**. Their three pair answers coincide with the last position in the block. A verified example with fifteen positions has all eight binary differences, yet those three questions miss an entire class.

## When seven becomes a dimension bound {#rank}

On the seven positions the seven questions above give an identity matrix of answers. This separates two ways of representing the same dynamics.

For prediction on a single preparation, three bits and a test for equality to a word suffice. **Homogeneous linear readout** changes the requirement. Over a field, represent each position by a vector $v_j$. Each experiment, including the preliminary actions, must read refusal as one and acceptance as zero by a linear functional. Linear transitions followed by a linear sensor satisfy this condition.

Write $L_i$ for the question singling out position $i$. Then

$$
L_i(v_j)=\delta_{ij},\qquad
L_i\left(\sum_j a_j v_j\right)=a_i.
$$

Equality of two combinations forces equality of every coefficient. This proves independence of the seven encoded vectors. Seven coordinates attain the bound. Use a unit vector for each position, a coordinate permutation for each command and a coordinate projection for refusal. This realizes the answers after words of any length.

In Lean, `Rank.independent` uses only the additive zero, multiplication by zero and one and preservation of linear combinations by the readout. `Rank.canonical` and `Rank.advance` supply the realization. The minimum rank is seven for this prediction contract. The physical nature of the carrier remains a separate question.

## How to count changes without choosing coordinates {#orbits}

Start two copies at $x,y$. Apply one command to both only when it is legal on both. Two ordered pairs describe the same change if a sequence of such joint moves carries one pair into the other. Reversal and concatenation make this an equivalence relation.

Write $r$ for the three answers derived above. The theorem identifies the orbits exactly.

$$
(x,y)\sim(u,v)\quad\Longleftrightarrow\quad
r(x)\oplus r(y)=r(u)\oplus r(v).
$$

Every step toggles the same bit on both copies, proving necessity. For sufficiency fix the difference $d$. The first copy can occupy any nonzero word except $d$, since the other copy must also be present. The proof constructs legal routes to a common first position, word 1 unless $d=1$, then word 2. Each of the 49 ordered starts reaches that base within four moves. The invariant fixes the second position there. Reversing one route connects the original pairs.

All eight values occur, including equality. For any two values there are representatives $(x,y),(y,z)$ with a common middle position. Their product is the class of $(x,z)$. The middle word cancels, so choosing different representatives cannot change the product. The eighth element is **no change**. It requires no eighth preparation. The law is for relative changes. It does not turn a refused move into a permitted one.

## A separate prediction with two controls {#phase}

Can another observation replace the third control? Consider an independent experiment. Its starting assumptions differ. Use [two interventions](./two-interventions#row) with distinct exclusions on binary profiles of **any** width. For each intervention every other input has an output, neither endpoint is the exclusion, at least one edge moves and each question preserves and reflects equality between runs. Take all pair differences $D$ of the observed profiles $A$. No closure of $D$ is assumed.

Suppose there is a repeatable signed response to combining changes. Inputs $x,y$ contribute with sign $(-1)^{f(x,y)}$ at address $x+y$, where addition denotes bitwise XOR. Equal amplitudes at the same address add. This extra response law [P] is independently testable.

Use the two input pairs $(p,p+h)$ and $(r,r+h)$ with $h\ne0$. Write $a,b,c,d$ here for the signs at $(p,r),(p+h,r+h),(p,r+h),(p+h,r)$. Reverse the polarity of the second member of the second pair. Require that neither setting loses **both** outputs.

$$
(a+b,c+d)\ne(0,0),\qquad (a-b,d-c)\ne(0,0).
$$

This condition is equivalent to an odd number of minus signs. First test only rectangles for which all seven labels $p,r,h,p+h,r+h,p+r,p+r+h$ are measured and nonzero. The same cell must have the same sign in every rectangle.

**Why an upper bound appears [T].** The two interventions give uniform shifts. Restoring the single missing address for the counting argument partitions the resulting set into squares. If two additional squares exist, the differences of actual records already contain a four-dimensional binary subspace. Within it a certificate uses 15 allowed rectangles. Their 60 cells consist of 30 different cells occurring exactly twice each. Multiplying all sign products gives $+1$ by pairing and $-1$ by the 15 tests. Thus at most one extra square exists. The proof also establishes closure of the observed differences.

The two possibilities are now separated by one local question. Is there a start where both moves work and where neither leads to the other refusal?

| Answer | Profiles | Changes | Reassociation signal with full controls |
|---|---:|---:|---|
| No | 3 | 4 | Absent |
| Yes | 7 | 8 | Present |

For the last column also require the visibility tests involving zero changes. Calibrate the sign bits and compare the two ways of grouping three inputs.

$$
g(x,y)=f(x,y)+f(x,0)+f(0,y)+f(0,0),
$$

$$
\delta g(x,y,z)=g(x,y)+g(x+y,z)+g(y,z)+g(x,y+z).
$$

Here sign bits add modulo two. A signal means that some measured triple, including its intermediate and final addresses, gives 1. Independent sign conventions for the two inputs and the output leave this test unchanged. Under the full controls it detects exactly triples of linearly independent changes. Grouping affects the sign, while the address law remains associative.

**Prospective test.** Freeze the preparations, questions, intervention tables and list of trials. Record the prediction from the moves before acquiring any signs. Check sign repeatability, address support, amplitudes and visibility on fresh trials. A failed control rejects the joint model for that system. Missing cells leave the result undecided. Keep failures in the record. The exact theorem supplies no tolerance for noisy data.

The signed algebra has precedents in [Albuquerque and Majid](https://arxiv.org/abs/math/9802116) and [Lenzhen, Morier-Genoud and Ovsienko](https://ovsienko.perso.math.cnrs.fr/Publis/Jpaa.pdf). The argument here starts with accessible rectangles and connects them to the action test. It needs no assumed octonion table.

The count concerns the classes that the comparison protocol distinguishes. Duplicating each position with a hidden tag, carrying the tag unchanged and letting every instrument ignore it doubles the number of microscopic preparations while leaving every admitted answer intact. The reconstruction therefore counts the quotient. Revealing the tag changes the experiment.

## Scope and verification {#scope}

Three controls admit a three-position example. Each control exchanges a different pair and refuses at the remaining position. No start supports every word of the first two. The fifteen-position example fails connectivity. To deduce the [physical dimension of a holon](../../proofs/minimality/theorem-minimality-7) one still needs to derive the experimental rules from the physical dynamics and establish why it requires a minimal linear realization.

See the [proof inventory](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/README.md). Lean checks the refusal decomposition (`RefusalDynamics`), simultaneous paths and composition (`JointMotion`), the actual Autogeny closure (`RefusalObservation.reconstruction`) and the two-control test (`PhaseSelection`, `TwoRowPhase`, `DynamicSelection.crossPrediction`). Verum independently checks path and coverage arguments and finite sign and exchange controls. The [results table](../../reference/network-results) separates these conclusions from physical hypotheses.
