---
title: Why can three distinctions close at seven?
description: How updating an order comparison selects new actions, what a fourth distinction costs in memory and how to test whether a pair updates autonomously.
---

Try two commands in both orders. Their order matters now. After the next move it might cease to matter. **Can the comparison predict its next reading given only its current reading and the command that succeeded?**

The answer determines a growth limit. When both outcomes occur and the comparison updates autonomously on every successful step, the accessible closed sector has exactly seven classes [T]. If comparisons share readings, the same foundations accommodate fifteen classes and arbitrarily large finite sectors [T].

A comparison with private memory faces a different question. Can it acquire the memory it needs without risking a refusal? The [learning criterion](./private-observation#criterion) covers any initial uncertainty after agreement.

## What the source provides {#organization}

Keep the [finite sector conditions](./admission-of-actions#scope) [P]. Actica supplies the action. Autogeny identifies classes by declared observations after allowed continuations, with substitution in both slots. Write the action on classes as $\star$. For distinct commands $p,q$ measure
$$
A_{pq}(x)=[p\star(q\star x)=q\star(p\star x)].
$$
One means the orders agree. The two trials start from the same preparation. No prescribed size, minimal subsystem or coordinates enter the measurement.

**Additional organizational property [P].** For each successful command $u$ the command and the previous reading determine the next reading. Equivalently, for any two preparations
$$
u\ne x,\quad u\ne y,\quad A_{pq}(x)=A_{pq}(y)
\quad\Longrightarrow\quad A_{pq}(u\star x)=A_{pq}(u\star y).
$$
In a calibrated sector $u\ne x$ means exactly that the move succeeds. One can test the condition without knowing the update function. Two records with the same command, identical initial readings and different final readings suffice to refute it. Establishing it on a whole sector requires checking all such pairs of transitions. Autogeny requires consistency of the **whole** declared observation system. Autonomous updating of one reading is stronger.

## Selection by the return step {#selection}

Two commands generate a closed triple $L=\{p,q,p\star q\}$. The return and square laws give [T]
$$
A_{pq}(x)=0\quad\Longleftrightarrow\quad x\in L.
$$
Let $S$ be the current closed repertoire containing this triple. A candidate $u$ is offered. Test it on the old inputs. Reject the addition if two successful transitions satisfy
$$
A_{pq}(x)\ne A_{pq}(y),\qquad A_{pq}(u\star x)=A_{pq}(u\star y).
$$
Why does this rule work? Repeating a successful command returns to the initial position. After such a merger the return trip would have to reconstruct two different readings from the same reading and command.

The test is **necessary and sufficient** for autonomous updating on the entire enlarged closure, provided the current repertoire already has this property [T].

1. **Only the triple is available.** The reading is constant, so no two different readings can merge. Every proposed outside input $z$ is allowed. The first agreement of orders reveals its arrival. We gain $z$ and the three images of the triple under its action. On the resulting seven classes, [transportable questions](./independent-distinctions#symmetry) give, for every successful step,
   $$
   A_{pq}(u\star x)=A_{pq}(u)\oplus A_{pq}(x).
   $$
   This addition law follows from the construction. The decision procedure never uses it.
2. **Both agreement and conflict occur.** Every outside command sends all old inputs outside the old closure. Otherwise the return law between two old points would place the command inside. Two different readings therefore become the same agreement. The merger violates the test. Old commands still pass.

For any finite stream of offers, once agreement appears the accessible closure equals the closure of the first two commands and the first witness of agreement. The comparison supplies the first two independent distinctions. A third is needed to observe both outcomes. A fourth is incompatible with this update discipline.

This is the largest permission compatible with the property. Generating an offer, selecting among witnesses and requiring acceptance of every compatible candidate are separate issues. In a fifteen-position sector, changing the order of offers may produce different sevens. Pooling the results of these histories would violate autonomy.

## Could a different scale work? {#symmetry}

Take a nonempty closed family of anchors $W$ with at least one outside position. Consider a nonconstant reading $f$ of arbitrary type, with no bound on its number of values. Require autonomous updating on success and one symmetry property. Under every renaming that preserves the action and fixes each anchor, the displayed value itself must stay fixed.

**Such a reading exists exactly when $N=2|W|+1$, where $N$ is the sector size** [T].

All outside positions are interchangeable [by symmetry](./independent-distinctions#symmetry). They share a reading. Apply one outside command to two old positions. Both results are outside, and repeating the command recovers both initial positions. Autonomous updating forces all old readings to coincide too. Nonconstancy leaves exactly two distinct values. Given a second independent outside input, one common successful command separates two equal outside readings. On a single layer the outside indicator already supports the required update.

Fixing the two commands fixes their entire triple. Every such scale therefore recovers precisely the order partition. Other anchors change the bound. Seven acquires a specific role in the experiment comparing two commands.

## How much memory is necessary? {#memory}

Allow an internal state from which the answer to the question of leaving $W$ can be read. The command updates this state on success. Two positions share a code in the coarsest exact description precisely when [T]
$$
x\sim_W y\quad\Longleftrightarrow\quad x=y\ \lor\ x\star y\in W.
$$

For the upper bound, use the constructed separating questions that vanish on the anchors. Their answers update by addition modulo two. Equality of codes is equivalent to reachability by internal commands. For the lower bound, take outside points from different classes and any $a\in W$. The command $x\star a$ succeeds on both, taking the first to $a$ and leaving the second outside. Memory must therefore distinguish them before the step.

The old class contains $|W|$ positions. Each external class contains one point and its distinct images under the old commands. This gives the exact minimum number of reachable memory states
$$
M=\frac{N+1}{|W|+1}.
$$

| Sector size | Minimum states for one order comparison | Of these, states reporting agreement |
|---:|---:|---:|
| 3 | 1 | 0 |
| 7 | 2 | 1 |
| 15 | 4 | 3 |
| 31 | 8 | 7 |

With fifteen classes, two bits suffice for the memory of one pair under unrestricted encoding. If the first bit must literally report agreement, one extra bit is insufficient. Three possibilities must be distinguished while reporting agreement. A [two-command experiment](../../reference/falsifiability#selection-test) exhibits them explicitly.

If the update must predict every attempt including refusal, with no separate success signal, any nonconstant report requires distinguishing all $N$ positions [T]. A success flag changes the problem.

To test the autonomy assumption, pair histories with the same current comparison but different earlier answers. Apply a common command that succeeds in both. A split in the next comparison refutes autonomy at this resolution. If there is no common successful command, the pair supplies no such test. Refusals require [a separate timing protocol](/docs/core/foundations/access-and-risk#signal).

## What sharing readings makes possible {#sharing}

Once any two distinct commands have agreed somewhere, autonomous updating for one pair is equivalent to autonomous updating for every pair and to a sector of exactly seven classes [T].

Now allow comparisons to share readings. The board for the current position has exactly one row in which order matters against every other command. Its row label is the current position. Indeed, that position belongs to each triple bearing its name. For any other row there is a partner whose triple misses the current position. The recovered position and the known operation determine the whole next board, even on refusal. Renaming merely permutes the rows and columns.

The agreement condition matters. On a triple, every pair of distinct commands disagrees at every position. Every row qualifies. The decoder returns a position only for a unique qualifying row and therefore abstains on this triple [T].

An exhaustive check covers all ordered pairs of distinct commands in four finite models. In a triple all 6 pairs update trivially. At seven, all 42 pairs have both outcomes and update autonomously. At sizes 15 and 31, none of the 210 and 930 pairs respectively retain autonomy. The check covers all 28,728 choices of a pair and a first witness of agreement across these tables, including every subsequent single offer.

The full comparison system thus supports extensions of arbitrary finite depth. A comparison retains its meaning even when its individual reading no longer suffices for prediction. Models of the thirteen Actica conditions realize this case. A seven-class bound for a physical source requires independent evidence for pair autonomy and exhaustive access to the sector. Observing one closed seven establishes only a property of that protocol.
