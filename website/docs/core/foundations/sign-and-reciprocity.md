---
title: Where the sign of a signal comes from
description: Preparing an opposite state, identifying the return command and testing which loss of information forces cancellation.
---

Press two buttons in sequence. Now undo what would have happened had you pressed them in the other order. The display is back where it started. If the order really matters, what has changed inside?

**[T] If exactly two preparations give each reading, this procedure exchanges the members of every pair.** It produces an opposite before anyone chooses which side to call positive. Reciprocity calls for a return experiment. Cancellation between outputs turns on a question about information. Can two incomplete records together recover everything?

[When two actions suffice](./context-and-order) derives both information-loss tests from experiments with neighbouring states and permutations of commands. It also gives a test for interaction inside a larger source.

**Two laws of composition.** Here a composite command acts by sequential execution. In the [experiment with two unlabelled carriers](/docs/core/foundations/hypermathematics#carrier-law) the maps still compose associatively, but using an output as a new command gives opposite signs for the two bracketings on addresses $1,2,4$. One comparison of bracketings in a fixed frame separates these claims.

## From action to a repeatable experiment {#source}

[P] Select a finite closed sector of Actica. Identify two objects when the available probes cannot distinguish them under any further substitutions into either argument of the action. A class can act and can serve as a preparation. In $ab$, command $b$ acts first. Check three properties on these classes.

1. Some command $e$ leaves every preparation in place.
2. Applying a composite object agrees with sequential execution, $(ab)x=a(bx)$.
3. At any fixed preparation, distinct commands produce distinguishable outcomes, $ax=bx\Rightarrow a=b$.

[T] The last test makes $a\mapsto ax$ a permutation of a finite set. Some command returns $x$ to the start. From $(xe)e=xe$ and right cancellation we get $xe=x$. If $ba=e$ and $cb=e$, then $c=c(ba)=(cb)a=a$. Recovery therefore works both ways on **every** preparation. A single return identifies the inverse $a^{-1}$.

Every such table has a realization satisfying all 13 Actica axioms. One probe asking whether an object fixes itself, together with continuations, suffices. Only the identity passes. To distinguish two preparations, return the first to the start. The second cannot follow it there. The same axioms also allow a command that erases a distinction between two preparations. Reversibility thus requires a test.

[T] This also constrains the relation to [the generation of seven](./generation-of-seven). A table in which every object fixes itself cannot meet the three conditions above if there are distinct objects. In a calibrated sector one can adjoin a neutral position and replace diagonal outcomes by returns to it. The resulting translations return a position when applied twice. A projection of actual commands onto these translations requires a separate check.

## What the display must forget {#records}

A stable binary question preserves equality of answers under every common command. The return path prevents a command from merging distinct answers. It either preserves the answers or swaps them. Consequently every such question misses both a double application and an exchange of order. Take all these questions together. A common answer vector defines a **port**. We require at least two ports and at least one collision of distinct preparations. Detectable order dependence already implies a collision.

[P] Now consider every stable partition, allowing any number of classes, including a constant record. An incomplete partition identifies at least two distinct preparations. Both tests below refer solely to the action table.

* **Maximal resolution.** Any stable record that retains all port information and adds even one distinction is complete.
* **Shared loss.** For each pair of incomplete stable records, some two distinct preparations coincide in both.

[T] Together these tests are equivalent to **every** incomplete stable record merging all pairs that coincide at the ports. Combine the port with any incomplete record. Shared loss keeps the result incomplete. Maximal resolution prevents it from refining the port. Conversely, if every record loses the distinctions inside ports, both tests hold. The proof works for any stable projection on which applying a command twice returns the original position.

## Why exactly two preparations remain {#pair}

[T] Call a command hidden if it preserves the starting port. The hidden set $H$ is closed under multiplication and return. The two tests above are equivalent to a square law for visible commands and nonidentity hidden commands.

$$
a\notin H,\quad h\in H,\quad h\ne e\quad\Longrightarrow\quad a^2=h.
$$

The proof works without a prescribed state count.

1. For $b\ne e$, the record $x\mapsto xbx^{-1}$ is stable and merges the start with the command itself. It must hide every element of $H$. Thus hidden commands commute with everything.
2. For $b^2=e$ and $b\ne e$, forget the distinction inside every pair $\{x,xb\}$. This record is stable. Its starting pair must contain all hidden commands. In particular, a visible command cannot have this square.
3. If some hidden square is nontrivial, identify preparations up to right multiplication by hidden squares. Centrality makes this a stable partition. Every visible $a$ has a hidden square, so the partition forces $a^2=t^2$ for some hidden $t$. Then $at^{-1}$ is visible and squares to the identity, a contradiction.
4. All hidden squares are therefore trivial. Step two leaves a unique hidden partner $j\ne e$. Every visible command squares to that partner. Conversely, translate any lost pair back to a pair $e,b$. If $b$ is visible, repetition and transitivity also merge $e,j$. If hidden, it is already the same pair. Continuations carry that loss to every port.

## Preparing the sign {#sign}

[T] Each port contains $x$ and $xj$. At the ports, the order of two commands is immaterial. On the original sector, right cancellation prevents distinct orders from agreeing even at a single preparation. Hence for $ab\ne ba$ the exchange has an explicit recipe.

$$
(ba)x=((ab)x)j,\qquad (ab)^{-1}((ba)x)=xj.
$$

Pairing and return on the ports after two applications suffice for this experiment. Shared loss is unnecessary here.

Start with two piles of tokens and no signed scale. Allow one token to be added to both piles together. For example, piles of 5 and 2 are equivalent to piles of 3 and 0. Exchange takes the latter to 0 and 3.

[T] Two pairs can be brought to a common pair by these additions precisely when they agree on $p-q$. Every integer occurs. Consequently every readout invariant under joint additions factors uniquely through this difference, even if it reports only a colour. An additive counter taking natural values and satisfying this invariance must vanish identically. For the comparative experiment below, the invariance itself is provable.

[P] Count how many copies arrive on each side of a pair. Choose a first side independently at each port. Compare readings of the same additive integer counter before and after the exchange.

$$
C_f(p,q)=f(p,q)-f(q,p)
       =\bigl(f(1,0)-f(0,1)\bigr)(p-q).
$$

[T] Adding the same number to both sides has no effect. Every additive instrument that detects an exchange even once gives a nonzero coefficient. A total population counter is blind. The initial counts are nonnegative. The sign belongs to the comparison. Exchanging command order gives opposite comparative readings at every output for arbitrary initial populations.

## Which laws are forced {#laws}

Let $R_a$ transport population differences and let $e_i$ be a unit difference at the input. All such preparations are realizable. Transport permutes the pairs and may exchange their sides.

**[T] Reciprocity.** In common units we have

$$
(R_b e_i)_k=(R_a e_k)_i\quad\forall i,k
\quad\Longleftrightarrow\quad b=a^{-1}.
$$

The inverse permutation reads the same transfer from the other end. One complete signed column already identifies the command. When comparing raw instrument readings for forward and return trials, equality on every pulse holds precisely when all counter coefficients agree. Every port is reachable from every other. A common zero coefficient passes equality but detects nothing.

**[T] Local cancellation.** Pairing makes maximal resolution automatic. Shared loss is then necessary and sufficient for

$$
(R_a e_i)_k+(R_{a^{-1}}e_i)_k=0\qquad(i\ne k).
$$

A visible command exchanges sides on its second pass. Its inverse reaches the opposite side of the same port. Hidden commands stay inside each port. For the converse it suffices to inject a pulse at the start and check the predicted destination of each visible command. If $a^2=e$, two nonzero contributions reinforce each other. The same command gives an explicit record of pairs that recovers the entire preparation together with the port.

With both tests satisfied, detectable order dependence implies [shared cubic growth](./interaction-and-orientation#dimension) for positively calibrated double-pass instruments. Within this class the converse holds as well. The dimension counts distinguishable action histories.

Test a candidate inverse in both orders on the claimed domain. On the natural numbers, increment followed by decrement floored at zero is the identity. Reversing the order fails at zero. A return observed in one order need not certify reciprocal access.

## Two independent ways to fail {#controls}

| Table | Maximal resolution of all binary questions | Shared loss | Observable consequence |
|---|---|---|---|
| $Q_8$ | Yes | Yes | Exchange and cancellation |
| $Q_8\times C_2$ | Yes | No | An independent switch delivers two contributions of the same sign |
| $Q_{16}$ | No | Yes | Every bit hides the square of the order-eight generator, yet an incomplete record distinguishes it |

Order matters in all three cases. The relation between generalized quaternions and a unique element of order two is known in [finite group theory](https://kconrad.math.uconn.edu/blurbs/grouptheory/genquat.pdf#page=8). Here both tests are phrased in terms of available continuations.

A separate control preserves four visible ports after **every** word by replacing the first table with three-bit addition. In that control the full family of binary questions distinguishes eight states. All 4140 partitions were checked on each table. The counts of incomplete stable records were 5 and 15. The counts of ordered pairs giving complete recovery were 0 and 98. Visible routing alone is insufficient.

[Testing on fresh preparations](../../reference/falsifiability#signal-origin) separates the inference from instrument selection. The [machine proofs](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#sign-and-reciprocity) specify the exact premises. Whether such a sector exists in nature remains an independent question.
