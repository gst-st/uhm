---
title: Which new actions can a source admit?
description: Compute the smallest extension needed to answer a request and test whether a protocol can take an observer beyond seven classes.
---

We know seven positions. Can the source accept a request for one command that moves every one of them while preserving its laws of action? **Within seven, the request is impossible. In any compatible extension, a single outside position suffices.** Its closure then contains at least fifteen classes. Both situations satisfy the thirteen formalized Actica conditions [T].

Three questions matter. May we issue the request? Does a correct answer exist? Will the observer gain a new action to use in the next step? Even if the first two answers are positive, the third still requires a calculation.

## Scope of the result {#scope}

Autogeny identifies positions by all declared probes and allowed continuations. Equivalence must support substitution in both slots of the Actica operation. We know a closed table $X$ of size $s$ embedded in a finite extension $Y$ of size $N$. The embedding preserves every old product and distinction. Write the action as $a\star b$. Changing the observation scheme calls for a [separate test](./independent-distinctions#probes).

Both tables have decidable equality, at least two classes and the [transport properties](./generation-of-seven#information) [P]. At any fixed input, all commands are distinguishable. Transportable binary questions separate classes. Self-application preserves the class. Any two distinct commands have a common input that both move. This last condition can be [derived from a single agreement](./generation-of-seven#comparison). These assumptions specify the sector under study.

A request $F$ is a finite Boolean combination of equalities. Expressions use old names and $n$ unknown commands, with arbitrary finite nesting of actions. Repeated occurrences of one unknown share a value. We seek a simultaneous assignment. The language has no quantifier alternation or access to hidden properties of the source.

## Why one new name suffices {#layer}

Adjoin a symbol $t$ and a symbol $a'$ for each old class $a$. Keep symmetry, self-application and all old products on old inputs. Set
$$
t\star a=a',\qquad t\star a'=a,\qquad a\star a'=t,
$$
and for $a\ne b$ set
$$
a\star b'=(a\star b)',\qquad a'\star b'=a\star b.
$$

Existence needs a proof. The transport conditions yield binary functions $f$ that separate points, take value one at any prescribed point for a suitable choice of function, and satisfy $f(a\star b)=f(a)\oplus f(b)$ on distinct arguments. Each has two extensions. For an arbitrary bit $\delta$ put $f(t)=\delta$ and $f(a')=\delta\oplus f(a)$. Checking the table preserves the law on distinct arguments. Choosing the bit distinguishes new classes from old ones. The old functions separate the copies from one another and from $t$. These properties recover the sector conditions.

Now choose any outside point $z$ in an actual extension. There is **exactly one** embedding of the constructed table over the old one sending $t$ to $z$. It must send $a'$ to $z\star a$. Return and transport laws give the displayed products and distinguish the images [T]. Thus all outside candidates agree on every request with one unknown over the old table. The embedding preserves and reflects equality, so negation also works.

| Old solution exists | New name passes | Consequence |
|---|---|---|
| No | No | Impossible in every such extension |
| Yes | No | Every answer stays inside |
| No | Yes | Every answer requires an outside position |
| Yes | Yes | Both outcomes are possible if the sector has room |

One prescribed transition between old positions rules out escape. For $x,y\in X$ the return law gives $u\star x=y\iff u=x\star y$ [T]. Merely requiring the input to move leaves the result unspecified and offers no such guarantee.

## Exact threshold for several commands {#threshold}

Substitute each known name in turn for the first unknown, then try the single representative of a new layer. In the latter branch the entire new closure becomes the known table for the next substitution. This captures dependencies on earlier choices. Each step eliminates one unknown.

After $k$ independent additions the size is
$$
C_s(k)=(s+1)2^k-1.
$$
Let $\nu_X(F)$ be the least number of new layers on any successful branch. If no branch succeeds, set $\nu_X(F)=\infty$. Depths from zero through $n$ suffice. For every compatible extension [T]
$$
Y\models\exists\vec u\,F
\quad\Longleftrightarrow\quad
\exists k\le n,\quad \nu_X(F)=k\ \land\ C_s(k)\le N.
$$

At each substitution a real witness is either already known or gives an embedding of exactly one new layer. Conversely, while the extension contains an outside position, we can send the next new name to that position. Repeating the construction produces a sector of each indicated size. The old table determines the minimum. Applying the result to a particular source requires independent information about its size.

| Requirements on commands | Minimum layers | Starting at three | Starting at seven |
|---|---:|---:|---:|
| Move one specified input | 0 | 3 | 7 |
| Move every old input | 1 | 7 | 15 |
| Two distinct commands each move every old input | 1 | 7 | 15 |
| In addition, their product moves every old input | 2 | 15 | 31 |
| Move every old input and send one to a specified old result | $\infty$ | impossible | impossible |

The Lean kernel evaluated both columns. For example, $t$ and $a'$ are distinct and move every old position, yet their product is $a$. The fourth row detects independence of the two additions.

## What Actica requires {#law}

A-9 requires a realizer for every admitted request. In the model where answers are tuples of commands acting componentwise, correctness means that the tuple satisfies $F$. Keep the original configurations and add the new requests. **All thirteen conditions hold exactly when every admitted request passes the threshold test** [T]. Necessity follows from A-9. For sufficiency, the source represents every satisfying tuple and the witness for A-8 survives the addition of configurations. The transport conditions apply to the individual components. We make no such assumption about the entire product.

For a single command the result extends to any underlying source with represented answers and a persistent A-8 witness. A sufficient witness is a co-orbit such that every object lacks an arrow to at least one of its members. The construction preserves the observed table. Additional laws of a hidden source would require separate proofs.

The threshold defines the **largest compatible policy**. Every subpolicy is also compatible. Even with the same maximal policy, two models with identical old observations give opposite decisions on the [full request](./independent-distinctions#demand). One realizes the old table, the other the constructed layer. At every stage the full request requires exactly one layer [T].

## What stops growth? {#stop}

Suppose an allowed rule seeks a solution to $F$ and returns expression $p$ for future action. If it also exposes intermediate values, count each as an output. Consider all satisfying assignments. Form the request
$$
E_X(F,p)=F\ \land\ \bigwedge_{x\in X}(p\star x\ne x).
$$
Self-application and distinguishability give $p\star x=x\iff p=x$. Thus the extra condition detects exactly the outside outputs.

**First exit criterion [T].** Starting from old positions, the answers of enabled rules over the old table and finite compositions of these values can reach an outside position exactly when some $E_X(F,p)$ passes the threshold for this size. The product of two old positions is always old. Induction on the construction reduces the first exit to a single rule. Its witness gives the converse.

Hence the accessible repertoire stays inside in every compatible finite extension exactly when each enabled output satisfies $\nu_X(E_X(F,p))=\infty$. For a rule with a prescribed selection procedure only its actual possible answers count. An impossible rule also releases nothing, so admission must be checked separately.

**Example.** A rule looks for two distinct commands that each move all seven original positions. It exposes only their product for the next step. The third row gives a threshold of 15 classes for execution. The fourth gives a threshold of 31 for escape. At size 15 both commands are external, yet all possible products stay within seven. At size 31 escape becomes possible. Exposing the individual commands would change the access threshold.

This condition excludes a fourth independent distinction in the accessible dynamics of seven. It applies at other scales too. [Autonomous updating of readings](./internal-selection#selection) provides a mechanism that allows the transition from three to seven and blocks the next one. Even a proven limit on access leaves the size of the inaccessible part open.

The order of quantifiers is experimentally visible. If the command may depend on the tested input, many commands can jointly cover the table. To test admission of one new command, seal its identity before the input is drawn and reuse that same identity on each row. This is the [common reply requirement](/docs/core/foundations/operational-processes#compression) with several acceptable moves per row.

## How to test for a single command {#trace}

Fix a transition $a\mapsto b$ on a nonempty panel. Each transition must move its input. Repeating an input must give the same reply. For every other $x\mapsto y$ require
$$
b\ne y,\qquad a\star x=b\star y.
$$
In a common calibrated sector this is necessary and sufficient for the entire panel to agree with the unique command $a\star b$ [T]. The test uses observed replies. It establishes that one command reproduces the table on the tested inputs.

The [control experiment](../../reference/falsifiability#admission-test) swaps two replies. All seven outputs remain distinct and external, yet no common command exists. Autogeny's prefix search distinguishes an exhausted list, insufficient budget to test the remaining candidates and a verified solution. Here the budget counts candidates tested. Neither of the first two outcomes proves the request impossible.
