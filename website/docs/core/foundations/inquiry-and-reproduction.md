---
title: When does discovery leave more descendants?
description: A criterion for reproductive advantage, a two-generation test and a third action that can delay the first lead for arbitrarily many generations.
---

Two populations each start with nine founders. The first cannot tell two situations apart. The second can. Their children are equally numerous. Count the grandchildren and the first population leads, **738 to 660**. Its lead lasts through generation 15. In generation 16 the second population overtakes it. Eventually the first population's share tends to zero.

No one removes the less successful founders. No reward is attached to information. Each copy simply inherits a way of responding. What matters is whether the same action can exploit the opportunities on both sides of a newly discovered distinction.

## From an action to a copy {#contact}

[P] Give each founder a finite set of independent contacts. A contact carries a preparation $w$. Repetitions mean separate physical places. The founder reads $r(w)$ and issues $p(r(w))$. At that contact, command $a$ can fill a list of places $B(w,a)$. Count all places actually filled together. Mutually exclusive replies cannot be added. The contact receives only the preparation and the command.

In the simplest device a pin travels from one end of a socket. Two strokes cancel one unit at a time. A copy is deposited when they run out together. Its sensor wiring and response rule come from the parent. The socket supplies the material. In the Actica realization a founder acts on the supply, the resulting sample repeatedly acts on itself and then acts on the socket. All three operations use the same action evaluator. The cancellation test has no access to the number of distinctions the sensor can make.

[T] Counting independent addresses gives the number of children of one founder. With exact inheritance, replacement of generations and a fresh identical set of contacts for **each** parent, counting paths from all founders gives the census at generation $n$.

$$
b(r,p)=\sum_{w}|B(w,p(r(w)))|,\qquad
C_r(n)=\sum_{p\ \in\ P_r} b(r,p)^n.
$$

$P_r$ lists the founders, including repeats. A founder with no children counts once at the start. Describing all descendants by these powers is exact. Only the number of paths is needed, so no tree has to be stored.

## Where selection comes from {#criterion}

Call a group predominant if eventually it outnumbers the other by **every fixed factor**. Joint extinction fails this test. For nonempty finite groups under the rules above, predominance is equivalent to a strict difference in the largest number of children per parent actually present in the two groups.

[T] One founder with $b$ children contributes $b^n$ descendants. If the opposing group has $m$ founders with at most $a$ children each, it contributes at most $ma^n$. For integers $0\le a<b$, generation $n\ge kmb$ with $n\ge1$ suffices to exceed that group by a factor $k$. Conversely, if the opponent has even one equally prolific founder, the ratio is bounded whenever both groups survive. The maximum emerges from counting every lineage. It need never be estimated by a founder.

Now compare two sensors on the same contacts. Suppose $s$ preserves every distinction made by $r$. A controller that sees $s$ can reproduce any response available from $r$. Suppose further that the founders include every response pattern on the occupied codes and that the command menu is finite and nonempty. These assumptions can be checked separately.

For each new code $v$, tabulate the actions giving the most copies on the contacts with that code.

$$
A_v=\underset{a}{\arg\max}\ \sum_{w\,:\,s(w)=v}|B(w,a)|.
$$

$$
\begin{aligned}
&\forall k\ \exists t\ \forall n\ge t\quad C_s(n)>k C_r(n)\\
&\iff \exists u\in r(W)\quad\bigcap_{v\in s(r^{-1}(u))} A_v=\varnothing.
\end{aligned}
$$

Here $W$ is the occupied support. [T] **The finer sensor prevails exactly when some old class has lost the possibility of a common best action.** On that class any old controller must sacrifice at least one attainable birth. The finer controller can respond separately. If each intersection contains an action, combining these actions reproduces the full maximum from the old reading. Pairwise agreement is insufficient. The three sets $\{a,b\},\{b,c\},\{c,a\}$ overlap in pairs and have no common element.

The comparison of accessible actions is related to [Blackwell's comparison of experiments](https://doi.org/10.1214/aoms/1177729032). [Rivoire and Leibler](https://arxiv.org/abs/1010.5092) study the value of information for populations in changing environments. The result here uses deterministic records, simultaneous contacts and inherited responses. A shared random environment across generations requires its own law.

## An experimental meaning for every distinction {#duality}

Give one contact a left socket and another a right socket. Connect them to preparations $x,y$ respectively. A founder sees only the sensor reading. Start with all four assignments of two commands to two readings. If the readings coincide, the unused assignment simply doubles each founder type.

| Readings | Children of the four founders | Total in generation $n\ge1$ |
|---|---|---|
| Same | 1, 1, 1, 1 | $4$ |
| Different | 1, 2, 0, 1 | $2^n+2$ |

[T] Across this fixed family of trials, the old sensor can prevail somewhere exactly when a distinction has been erased. The new sensor can prevail somewhere exactly when it splits a pair. Thus comparing reproductive outcomes recovers the order of observational refinement.

Apply the [continued inquiry criterion](./selection-and-inquiry#law) to a selected source with $N$ public modes. Starting at any time, within $N$ actions at least one previously unresolved pair becomes a permanent reproductive opportunity. This statement quantifies over the family of contacts. It does not guarantee that the actual environment supplies the decisive pair. The measurement clock and the generation counter are separate. Freeze the sensor at the chosen stage before each population trial.

### One exchange changes the outcome {#exchange}

[T] Keep the two sockets and all four inherited responses. In each generation one preparation arrives on the left and the other on the right. The sensor sees the preparation. The routing remains hidden. In every generation considered separately there is still a response capable of filling both sockets.

While the order stays fixed the distinguishing group has $2^n+2$ descendants for $n\ge1$. Exchange the preparations even once. From that generation onward it has **exactly two descendants against four**, for every continuation.

The two constant responses always leave one copy each. Of the two specialized responses one disappears at the first encounter and the other loses every descendant at the exchange. Restoring the original order cannot recover the missing response. Selection therefore depends on compatibility of actions along the entire path of descent. Finding a good response in each generation separately cannot guarantee this. Recovery by relearning or renewed variation would require a further mechanism.

## A forecast from the grandchildren {#forecast}

[T] Keep two contacts and two commands. Allow arbitrary nonnegative numbers of copies $a,b$ from the two commands at the first contact and $c,d$ at the second. With equal representation of the four responses in each group, generation one ties for every such table. Write $F$ for the group with distinct readings and $G$ for the group with merged readings, starting with four founders each.

$$
F(2)-G(2)=2(ad+bc-ac-bd)=2(a-b)(d-c).
$$

A positive difference means the two contacts strictly prefer opposite commands. It is **necessary and sufficient** for the finer group to prevail. The identity follows by squaring the four counts in each group and cancelling equal terms. No measurements from future generations are used.

### A third command {#delay}

Give the contacts the two rows $(a+1,a,1)$ and $(a,a+1,1)$. Start all nine assignments in each group. For $a=5$ this is the example at the beginning. The largest brood is 12 against 11. The coarser group has six founders producing 11 copies each. The finer group has just one producing 12. The early difference in multiplicity can mask the long-run difference in growth.

$$
\begin{aligned}
G(n)&=6(2a+1)^n+3\cdot2^n,\\
F(n)&=2(2a+1)^n+(2a+2)^n+(2a)^n\\
&\quad+2(a+2)^n+2(a+1)^n+2^n.
\end{aligned}
$$

[T] For any proposed observation horizon $K\ge2$, take $a=15K+4$. The finer group is behind at every generation from 2 through $K$ and eventually prevails. This is a sufficient constructive witness. To see why it works, put $P=2a+2$. Five of the nine terms in $F$ have bases at most $3P/5$. Hence $5F(n)\le29P^n$ for $n\ge2$. The difference of successive bases satisfies $P^n-(P-1)^n\le nP^{n-1}$. For $n\le K$ we have $30n<P$, so $29P^n<30(P-1)^n\le5G(n)$.

[T] **Exact counts retain more than the order of the two groups.** Under constant conditions with $m$ founders, totals from generations $0$ through $2m-1$ determine the entire future census among all such models. To compare two candidate histories, list the $2m$ offspring counts of their founders together, including repeats. For each entry $c$, apply the difference $u(n+1)-cu(n)$. The corresponding exponential term vanishes. Other exponential terms only change coefficient. After all entries both sequences vanish. Equality on the first $2m$ terms propagates to all later terms by reversing one difference at a time. The bound is sufficient. It assumes exact counts and stable inheritance.

## The cost of waiting {#time}

[P] Install a single response in both [self-acting sources](./selection-and-inquiry#source). The pin repeats the reading. Supply one independent socket for each integer from zero to $k$, with supply equal to the required stroke. Let $i$ steps elapse before copying.

[T] The linked source makes $\min(k,\lfloor i/2\rfloor)+1$ copies. The disconnected one makes $\min(k,i,1)+1$. The first prevails under repeated identical trials exactly when $k\ge2$ and $i\ge4$. Both satisfy the same thirteen Actica conditions.

For periodic environments and two fixed inherited types, multiply the births across one period. With both founders present, the line with strictly greater product drives the other share to zero, including observations inside a period. A zero factor extinguishes a lineage. With $k=2$ the following counts follow from the same transition.

| Steps before copying in two successive generations | Linked | Unlinked |
|---|---:|---:|
| 4 and 4 | 9 | 4 |
| 1 and 7 | 3 | 4 |

The same eight steps give opposite preferences. In the first schedule each generation multiplies the two lines by 3 and 2. In the second schedule the linked line gets only one descendant through the first deadline. That descendant can fill only three places at the second deadline. A single change of socket can also reverse the sign. Keep four steps and supplies 0, 1, 2. Change the last required stroke from 2 to 1. The linked source now makes two copies and its competitor makes three. Its extra distinction persists. Its installed rule uses it poorly.

Distinguish the first lead from a permanent lead. Relative multipliers $2$ and $1/2$ in successive generations restore the starting ratio after every pair of generations, despite a recurrent advantage at the odd generations.

## When the contacts keep changing {#stream}

[T] Periodicity can be dropped. Start one founder of each type. At generation $j$ let their actual inherited responses yield $b_j>0$ and $b_j+d_j$ copies per parent with $d_j\ge0$. Both counts may change without bound. This comparison excludes generations where the second type sacrifices births. Delays that cause losses, as in the uneven schedule, need a separate accounting.

The second type prevails exactly when **after every starting time, some finite window accumulates at least half a unit of relative gain**.

$$
\forall t\quad\exists n\ge1\qquad\sum_{j=t}^{t+n-1}\frac{d_j}{b_j}\ge\frac12.
$$

The half comes from a doubling argument. In a window let $A$ and $B$ be the two products of births, with $A\ge B$, and let $H$ be the sum above. Expanding the product and comparing one factor at a time gives

$$
1-\frac{B}{A}\ \le\ H\ \le\ \frac{A}{B}-1.
$$

If the ratio eventually exceeds every bound, it must at least double from any starting point. Conversely, each such window multiplies the ratio by at least $3/2$. These windows can be taken in succession. Between them the ratio cannot fall. The proof uses only integer counts after clearing denominators.

If $b_j$ is bounded, infinitely many strict gains suffice and are necessary. Gaps can grow arbitrarily long. In the socket experiment allow a different width and deadline in each generation. Exclude copying after exactly one step whenever a nonzero stroke is present. The unlinked source has at most two children. The linked one prevails exactly when at least three sockets and at least four steps occur **together** infinitely often.

With no bound on the reference brood, even a gain of one child per parent **in every generation** can fail. Take $b_j=(j+1)(j+3)$ and $d_j=1$, starting at $j=0$. The second brood is $(j+2)^2$. The ratio of the two populations after $n$ generations is exactly

$$
\prod_{j=0}^{n-1}\frac{(j+2)^2}{(j+1)(j+3)}=\frac{2(n+1)}{n+2}.
$$

The second share stays below two thirds. A count of discoveries by itself misses the scale at which each discovery changes reproduction.

Actica allows both outcomes. The contact law, available sites, inheritance and deadlines are observable premises. Shared bottlenecks, mutation, external assistance or noisy sensing require a new test. The model derives differential reproduction once these mechanisms operate. [Copying and renewal](./copying-and-renewal#program) derives finite program transfer and carrier recovery from reversible local steps. The formation of the couplings and first suitable preparations remains open.

[Interventions and rejection criteria](../../reference/falsifiability#offspring) · [Proofs and controls](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#inquiry-and-reproduction)
