---
title: Can one run identify the state?
description: When self-application replaces arbitrary two-sided tests, how to distinguish a pair, and why the first informative experiment can destroy evidence.
---

A device permutes four points. Its display tells you only where point 0 went. You may follow the current permutation by one of your choice, or apply the current transformation to itself. You can read the display after each step.

If the device implements the symmetries of a square, you can identify the original transformation in one run. If it implements all permutations of the four points, **every pair can be distinguished, yet no finite adaptive strategy can identify every state in one run**. What matters is which alternatives the first informative experiment destroys.

## The experiment {#experiment}

[P] Work in a [finite regular sector of Actica](./order-and-memory#trial) with an idle action $e$, associative composition and distinguishable commands at each preparation. These conditions imply reversibility in the sector. In $ax$, execute $x$ first. Fix the readout $f(x)$ and allow two operations.

| Operation | State update |
|---|---|
| External command $a$ | $x\mapsto ax$ |
| Self-application | $x\mapsto x^2$ |

The second operation feeds the actual result into both slots of the action. A bit displayed by a sensor cannot stand in for that state. Count each available sector command as one step. Assume exact comparisons of sector states and readings. If only generators are available, their word lengths have a separate cost. A series of trials starts each test from a fresh instance of the same preparation. A single trajectory has no such copies.

## One trajectory {#single}

The general problem of adaptive identification is studied in [finite-state machine testing](https://doi.org/10.1109/12.272431). Here a single property of the action table gives an exact criterion.

[T] Suppose the reading is stable. This means $f(x)=f(y)$ implies $f(ax)=f(ay)$ for every common command $a$. Write $F_t$ for the states that share the reading $f(t)$.

**Criterion.** A finite decision tree with any number of ordinary moves and at most one self-application on each branch can identify every state if and only if there is some $F_t$ on which

$$
x\longmapsto f(x^2)
$$

is injective. Whenever this works, it suffices to record the initial reading, choose one command from it, perform self-application and read the display again.

**Proof.** An ordinary command maps a whole reading class bijectively onto another whole class. Stability gives inclusion, and stability under the inverse gives the reverse inclusion. Given a suitable $F_t$, choose one representative $u$ of the observed class. The command $tu^{-1}$ moves that entire class to $F_t$. The second reading separates the possibilities within that class. The first reading specifies the translation used.

Conversely, start with a whole class. All its members follow one branch until the first self-application. If that branch ends sooner, the class must be a singleton. Otherwise a whole class is still present just before the test. Two equal readings after the test would stay equal throughout all remaining ordinary moves. Thus the test must separate that class.

[T] A stronger **sufficient obstruction** applies even with unrestricted self-application. Suppose every $F_t$ contains distinct $x,y$ with $x^2=y^2$. A whole class survives up to the first test, which then merges two possible states into one. Their past transcripts agree and every future action has identical results. This obstruction requires equality of the states themselves. Equality of the readings alone would be insufficient.

### Four points {#four}

* **Symmetries of a square.** Number the vertices cyclically. If the image of zero is $j$, follow the transformation by a rotation through $1-j$ steps. Zero now goes to one. The possibilities are a one-step rotation and a reflection exchanging 0 and 1. Their squares send zero to 2 and 0 respectively. The initial and final readings determine the starting symmetry.
* **All permutations.** In the class with reading 0, take the identity and the transposition of 1 and 2. For $j\ne0$, take the transposition of 0 and $j$, with or without also swapping the remaining two points. Both square to the identity in either case. The obstruction applies at any tree depth.
* **Fresh preparations.** For an unknown permutation $p$, first read $p(0)$. To learn $p(i)$, choose a swap $a$ sending $p(0)$ to $i$, allowing the identity when they agree. Then $(ap)^2(0)=a(p(i))$. Undo the known swap on the reading to recover $p(i)$. This reconstructs the whole table.

## How deep must a separating test be? {#bound}

[T] For an arbitrary readout, two preparations agree on **every** expression built from constants in the sector, composition and repeated occurrences of the unknown if and only if they agree on both families

$$
f(bx),\qquad f\bigl(b(ax)^2\bigr)\qquad(a,b\in G).
$$

Thus any accessible difference has a witness of depth at most three. This bounds the depth of one test. The full menu on $n$ commands has $n+n^2$ trials before deduplication. For a stable readout, $f(x)$ and $f((ax)^2)$ suffice.

**Why this works.** Let $R$ be a stable equivalence and suppose $xRy$. Then

$$
(ax)^2\ R\ (ay)^2
\quad\Longleftrightarrow\quad
x(ax)\ R\ y(ax).
$$

Indeed, $ax\,R\,ay$ gives $(ay)(ax)\,R\,(ay)^2$. Replace the right endpoint by $(ay)(ax)$ and cancel the common left factor $a$ using its inverse. As $a$ varies, $ax$ covers every input $z$ by taking $a=zx^{-1}$.

Consequently, the relation $x\sim y$ defined by $xz\,R\,yz$ for every $z$ is the coarsest refinement of $R$ allowing substitution in either slot. Taking $z=e$ recovers the original comparison. Associativity and stability give compatibility in both slots, so induction covers every expression tree. Every compatible refinement must pass these tests. Applying the refinement again changes nothing.

For arbitrary $f$, put $xRy$ when $f(bx)=f(by)$ for all $b$. This is a stable equivalence. The identity above gives exactly the two families. The two-sided comparison is familiar from [syntactic monoids](https://arxiv.org/abs/1804.03011). Here the key is how to implement it with just left actions and self-application.

**Both bounds are sharp.** On a triangle, the image of zero agrees for the identity and the reflection fixing zero. A single left move or immediate self-application cannot separate them. One turn followed by self-application gives 2 and 0. On a square take the same pair, but ask only whether zero went to one. Every squared symmetry sends zero to 0 or 2. Squaring first merges the states and two ordinary moves preserve the tie. A turn, self-application and another turn give 3 and 1.

## What a single bit tells us about sign {#selection}

Call a sensor order-sensitive if $f(abz)\ne f(baz)$ for some $a,b,z$. Separate two requirements.

1. **Distinguishable commands.** Every order-sensitive bit separates every pair in a series of short trials allowing self-application. Equivalently, every proper compression compatible with both slots erases every order effect.
2. **Consistent memory.** Every stable compression can update unambiguously under self-application. By the identity above this means every stable compression respects right substitution. It suffices to check for each $t\ne e$ and each $z$ that $tz=zt^i$ for some nonnegative exponent. Necessity follows by compressing along the cycle of $t$. For sufficiency translate $xRy$ to $e\,R\,x^{-1}y$ and use stability along all powers of $x^{-1}y$.

The quantifier ranges over **all** binary functions on sector states. Success with one available sensor cannot establish the property. The graph test needs the full composition table.

[T] Given an order effect, the two requirements together are equivalent to [selecting the eight-element system](./order-and-memory#memory). In that system every order-sensitive bit separates every pair by **one suitably chosen external command**. Indeed, the profile $b\mapsto f(bx)$ is itself a stable record, so it must separate all states. Conversely, if a stable compression preserved an order effect, color one of the two distinct classes and leave all other classes uncolored. This bit sees order but no common command separates the merged pair. An order-sensitive bit on its own cannot be stable. Otherwise every reversible command would permute the two bit values, and those permutations commute.

With both properties and a detectable order effect, the action law determines a [common relative sign](./sign-and-reciprocity#laws). Opposite numerical responses, reciprocity and cancellation depend on the stated coupling of actions to signals.

### Testing the first requirement {#graph}

For each $t\ne e$ construct a graph on sector states. Join the two endpoints of each common trial starting from $e$ and $t$. Use both trial families before applying the readout.

[T] The requirement holds exactly when in every such graph $ab$ and $ba$ are connected for all $a,b$. A sensor missing the pair $e,t$ on every trial must be constant on components. Conversely, if the path is missing, the indicator of the component of $ab$ detects the swap and still fails to separate $e,t$ under any composition. It suffices to start from idle because a common left move translates any pair $x,y$ to $e,x^{-1}y$. If the seed pair agrees in every expression, so do the endpoints of every edge, since inserting a trial into an expression gives another expression. Equality therefore propagates along the path even after substitution of any common right input $z$.

### Two eight-state systems {#controls}

The census covers all $2^8=256$ binary sensors on each source and all 64 ordered state pairs. The last three columns count order-sensitive sensors only.

| Actions | See order | Identify all states with ordinary commands | Identify all states allowing self-application |
|---|---:|---:|---:|
| Square symmetries | 240 | 192 | 240 |
| Quaternion group | 240 | 240 | 240 |

On the square, 48 sensors go from four distinct response profiles to eight. In $Q_8\times C_2$ memory remains consistent, but a sensor reading only the first coordinate can miss the independent switch forever. The square realizes the opposite combination of the two requirements.

## What remains after the experiment? {#next}

[The continuation criterion](./continued-inquiry) asks whether a source can preserve all future test results and store what it learned. It allows any finite number of self-applications and choices based on the record.

A successful calibration on fresh copies can overstate what a single source can learn. Compare two protocols with the same first readout. In one, start the second probe from the original preparation. In the other, start from the actual successor. Any gain confined to the first protocol spends a reset resource. [A criterion that tracks both states](/docs/core/foundations/continued-inquiry#raw) makes that resource explicit.

## Where the reduction fails {#boundary}

Take idle and two reset commands. The last reset determines the result. The sensor reports whether the command resets to 1. Idle and reset-to-0 agree under all ordinary moves and self-applications. Yet as commands acting on reset-to-1 they give distinct answers. This table occurs in a source satisfying all 13 Actica conditions with injective representation and homogeneity. No common later command can undo a reset.

[Experimental protocol](../../reference/falsifiability#feedback) · [Proofs and reproduction](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#feedback-and-identification)
