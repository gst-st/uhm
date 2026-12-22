---
title: How much memory does order require?
description: Predict interaction from repeated commands, locate a relative sign and determine exactly which distinctions a smaller memory can retain.
---

Suppose a device can tell a rotation followed by a reflection from the same two operations in reverse order. How much detail must it retain to detect at least one such difference? For a square, tracking a single vertex suffices. Another device with the same 8 states can lose **every** order effect as soon as it merges any two states.

We can tell these cases apart before comparing different commands. The experiment repeats each command twice.

[An experiment with feedback](./feedback-and-identification) separates two questions. Can we distinguish every pair on fresh preparations? Can we identify an unknown state in a single run?

## Measurements {#trial}

[P] Take a [finite sector of Actica](./sign-and-reciprocity#source) closed under composition. Require an idle command $e$, associativity and distinguishability of distinct commands at every preparation. Equality accounts for all admissible later substitutions in both slots of the action. Each command then has an inverse, and exactly one effective command takes any preparation to any other. In $ab$ the first command executed is $b$.

Choose one preparation. Record the outcome of each single command. Reset to the same preparation before each double trial and match its outcome to a single command. This identifies the label $t^2$ for each command $t$. A signed meter is unnecessary.

Write $N$ for the number of distinct effective commands and $m(j)$ for the number whose double has label $j$. Count each command once, including idle and composite commands. Sampling trajectories with arbitrary frequencies can give a different distribution.

## A sharp frequency bound and preservation of steps {#peak}

[T] For every label $j\ne e$,

$$
4m(j)\le 3N.
$$

**Equality for at least one such label is equivalent to the following two properties together.**

* The order of some pair of commands is detectable.
* If one preparation is one step $a$ away from another, applying any common continuation leaves them one step $a$ apart. The direction may reverse.

Thus the distribution of doubles alone detects [step preservation](./context-and-order#transport). At equality, all remaining doubles return to the start. The same $j$ relates the two orders of every noncommuting pair. The entire sector factors as $Q_8\times K$, with $K$ a group of independent switches.

**Why the bound holds.** In a commutative sector, multiply each solution of $x^2=j$ by the inverse of one fixed solution. This gives distinct commands with square $e$. The fraction is therefore at most half.

If $ab\ne ba$, consider four commands for each $x$.

$$
x,\quad ax,\quad bx,\quad abx.
$$

They cannot all have the same square. Equating each of the last three squares to the first and cancelling gives

$$
axa=x,\qquad bxb=x,\qquad (ab)x(ab)=x.
$$

Yet $(ab)x(ba)=a(bxb)a=x$. Cancelling the common left factor gives $ab=ba$. Each row therefore has at least one miss of $j$. As $x$ ranges over the sector, each column lists every command once. This gives the bound.

At equality each row has precisely one miss. At $x=e$ the first entry already misses. Hence $a^2=b^2=(ab)^2=j$ for every noncommuting pair. Cancellation gives $aba=b$ and $bab=a$, which imply step preservation. Conversely, under step preservation with detectable order, each of the four answer patterns to “commutes with $a$” and “commutes with $b$” occurs once per row. Only the command with two affirmative answers returns to the start.

The bound is known in finite group theory. See [Müyesser and Pokrovskiy, Proposition 3.12](https://arxiv.org/pdf/2204.09666#page=14) and the [original discussion](https://mathoverflow.net/questions/410661/how-many-square-roots-can-a-non-identity-element-in-a-group-have). Here the equality case is traced through to a transport law and its observation in Actica.

## How a lost distinction forces a sign {#memory}

A stable memory gives equal answers after any common next command whenever the answers were equal before it. Its alphabet is unrestricted. A compression merges at least two distinct preparations while retaining this stability. The compressed answer need not itself be usable as a command.

[T] When at least one pair has detectable order, the following are equivalent.

1. Any stable memory that detects even one swap at even one preparation distinguishes all preparations.
2. Some $j\ne e$ attains $4m(j)=3N$, and only $e$ and $j$ return to the start on doubling.
3. Any noncommuting pair generates the entire sector, isomorphic to $Q_8$.

The first property implies [relative sign, reciprocity and local cancellation](./sign-and-reciprocity#laws) for paired differences and cubic growth of distinguishable histories on the double-pass instrument. It specifies no state count, memory alphabet, rule of step preservation or period for the sign.

**Testing a particular distinction.** If an incomplete memory merges two preparations, applying a common inverse moves that collision to $e,t$ with $t\ne e$. For every $y$ the memory must then identify $y$ with all $yt^k$. Conversely, the partition into these cycles is stable. A compression can therefore retain a distinction $u,v$ exactly when some $t\ne e$ keeps $u$ out of the cycle $v,vt,vt^2,\ldots$. This cycle supplies an explicit compressed memory. Checking the first $N$ positions for each $t$ suffices.

**Why the sign has two values.** Here are the main steps from the first condition to the second.

1. For $ab\ne ba$ put $c=(ba)^{-1}ab$. If every compression loses that swap, then $c$ is a power of every nonidentity command. Thus $c$ commutes with every command. The same argument makes all other swap differences powers of $c$.
2. Let $n$ be the least positive period of $c$. The $n$-th power of every command is central. The solutions of $u^n=e$ are precisely the powers of $c$. Indeed, for $u\ne e$ the cycle of $u$ contains all $n$ powers of $c$ and has at most $n$ elements itself.
3. For every central $z$ there is an $x=a^i w$ with $w$ central and $x^n=z$. The counting argument is given below. Take $z=b^n$. Then $t=x^{-1}b$ does not commute with $a$, so $t^n\ne e$. Collect like factors in $t^n$. The powers $x^{-n}$ and $b^n$ cancel, leaving a central correction for $n(n-1)/2$ swaps. Its square is trivial since twice the number of swaps is divisible by $n$.
4. There is thus a nonidentity command of order 2. Its cycle contains $c$, so this command is $c$ itself and $n=2$. A central square root of $c$ is impossible. Combining it with $t$ would give a noncentral command with trivial square. If a central $z$ had $z^2\ne e$, then $c$ would be a power of $z^2$ and would have a central square root. Thus the centre consists of $e,c$, and every noncentral command has square $c$.

**The finite count in step 3.** For each central $s$ take the first central $w$ in the list with $w^n=s^n$. Then $s=c^i w$ with $0\le i<n$. Assign to $s$ the central value $(a^i w)^n$. If two assigned values coincide, the quotient of their bases has trivial $n$-th power because the bases commute. It is central. Moving the bases past $b$ shows that their factors $c^i$ agree, so the exponents agree. Cancellation gives equal $w^n$ and thus the same first representative. The map from the centre to itself is injective and hence surjective.

For the converse, in $Q_8$ the cycle of every nonidentity command contains $j$. Every compression therefore loses all detectable swaps.

## What must be observed {#coverage}

[T] Given a verified [reference pair](./context-and-order#pair-test) and a known generating set, it suffices to check whether each generator belongs to the eight-element group. Closure extends the result to programs of arbitrary length. Without a generation guarantee, even all words within the eight-element group give identical outcome comparisons in $Q_8$ and $Q_8\times C_2$.

A complete list permits the same decision from doubles. Find $a$ with $a^2=j\ne e$. Require every square to be $e$ or $j$, with only $e,j$ returning to the start. Check that there are at least two distinct commands outside $e,a,j$. This rules out a commutative four-cycle even when names repeat. The test is linear in the list length for constant-cost label comparisons. Acquiring the list, deciding observational equality and checking the sector laws are separate costs.

When two pasts are merged, repeat the memory test after **each** legal next command. Agreement on today's peak can coexist with different successor records. A reusable reduction has to predict the next reduced state as well as the current answer.

## Control systems {#controls}

Every incomplete stable partition was independently enumerated for each table. The last column counts ordered pairs whose difference vanishes under every compression, out of all pairs with detectable order.

| System | Commands | Largest $m(j)$ for $j\ne e$ | Returns | Compressions | Erased |
|---|---:|---:|---:|---:|---:|
| Three independent bits | 8 | 0 | 8 | 15 | — |
| Triangle symmetries | 6 | 1 | 4 | 5 | 0/18 |
| Square symmetries | 8 | 2 | 6 | 9 | 0/24 |
| Four-cycle | 4 | 2 | 2 | 2 | — |
| $Q_8$ | 8 | 6 | 2 | 5 | 24/24 |
| $Q_8\times C_2$ | 16 | 12 | 4 | 18 | 0/96 |
| $Q_{16}$ | 16 | 10 | 2 | 10 | 48/144 |

The last row shows why testing one chosen pair is insufficient. Each table can be realized in a model satisfying all 13 Actica axioms. The axioms admit multiple memory regimes. Selecting a regime for a physical source requires a [separate experiment](../../reference/falsifiability#order-memory). [Proofs and reproduction](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#order-and-memory).
