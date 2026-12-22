---
title: Where is the direction of time stored?
description: How a reversible interaction distinguishes past contacts from future ones, how the record fades, and what a single detector can recover.
---

Imagine a lamp travelling around a sealed ring of switches. At each step the next switch either toggles the lamp or leaves it alone. Nobody replaces a switch or erases a record.

Mark the occasions when the lamp is off. A few steps later the relation between the lamp and the switches it has passed tells us which way to look for the mark. After one lap **the direction is indistinguishable, yet the record still predicts a return with certainty**.

Which part follows from reversible dynamics? Where does the choice of an origin enter? This sharpens the role of [hidden preparation in the observed evolution](./retention-and-entropy#hidden).

## How much orientation can a detector see? {#orientation}

[T] Let $F$ permute a finite state space and let the reversal $\theta$ satisfy $\theta^2=1$ and $\theta F=F^{-1}\theta$. An even detector gives the same reading at $x$ and $\theta x$. A preparation assigns nonnegative integer weights $w(x)$ of total mass $M>0$. Write $[z]_+=\max(z,0)$.

$$
A(u)=\frac{1}{M}\sum_x[u(x)-u(\theta x)]_+ .
$$

This is total variation distance from the reversed distribution. It bounds the absolute difference in frequency of any event between a record and its reversal. The record is centred at a state drawn from $u/M$. An unrestricted microscopic test attains the bound. A particular sensor may see less. A reading conserved along each trajectory hides all orientation.

If reflected states have equal weights and selection preserves the pairs, each history has the same probability as its reversal. Under arbitrary selection the residual imbalance within retained pairs and the mass stranded without a partner add exactly. Compute the masses first, then divide by the retained mass. [Proofs and a three-state example](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOrientationBias.lean).

## The double-delay identity {#delay}

[T] Start with an even preparation $w\circ\theta=w$ and let it evolve for $k$ steps. The current weight $u_k=w\circ F^{-k}$ can already be asymmetric.

$$
A(u_k)=\frac{1}{M}\sum_x[w(x)-w(F^{2k}x)]_+ .
$$

Substitute $F^k x$ for the current state. Its weight is $w(x)$ and its reflection has weight $w(\theta F^{2k}x)=w(F^{2k}x)$. Reindexing leaves the sum unchanged. Orientation vanishes exactly when the weights recur at twice the delay. Individual microstates need not have returned.

Let $W$ be stationary and even, and $K$ an even event of positive mass. Sample all its occurrences with their stationary weights, $w=W\,\mathbf{1}_K$. Then

$$
A(u_k)=1-\Pr_W(K_{2k}\mid K_0).
$$

One detector suffices. Looking $k$ steps back from the current time it finds the mark with certainty. Looking forward the same distance it finds the mark with the return probability at delay $2k$. The difference attains the microscopic bound. Skipping recurrent visits or sampling only first hits changes the ensemble.

Mix the two branches of ages $+k$ and $-k$ with multiplicities $m,n$ and $m+n>0$. Distinguishability is multiplied by $|m-n|/(m+n)$. An equal mixture erases it. **The mark singles out an origin. Picking a side requires a further relation to that side.** [Derivation, attainment and branch mixing](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCorrelationAge.lean).

## How a relation to the past forms {#contact}

[T] For a ring of $N\ge1$ sites write $s$ for the lamp and $b_i$ for the switch bits. Specify the contact and its reversal explicitly.

$$
F(s,b_1,\ldots,b_N)=(s\oplus b_1,b_2,\ldots,b_N,b_1),
\qquad \theta(s,b)=(s,\operatorname{rev} b).
$$

Here $\oplus$ denotes addition modulo two. This permutation admits a realization as self-application in Actica and an update in Autogeny with length invariant. Only completed actions count. A refusal holds the state fixed. The [realization and return laws](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCorrelationRing.lean) exhibit an admissible interaction. Selecting this particular contact is an additional choice.

Give both lamp states equal weight. Weight each tape by the product of a factor $a$ for each zero and $b$ for each one, with $a\ge b\ge0$ and $a+b>0$. This gives a stationary even measure. The mark $K$ means the lamp is off. Every trajectory with at least one toggling switch meets the mark within a lap. Averages use the entire measure conditioned on the mark.

After $k\le N$ contacts the distribution of the **entire ring** is unchanged. The lamp now holds the parity of the last $k$ bits of the current tape. This relation has formed during the run. On the first lap the next bit has yet to enter the record and under the specified measure is independent of the visited bits. A repeat encounter cancels exactly that bit's contribution. Two laps restore the whole state.

## What recurs and what runs out? {#echo}

[T] Set $r=(a-b)/(a+b)$ and let $p_t$ be the fraction of lamps on after $t$ contacts from the mark. For $0\le t\le 2N$ and ages $0\le k\le N$ we obtain

$$
1-2p_t=r^{\min(t,2N-t)},\qquad
A(u_k)=p_{2k}=\frac{1-r^{2\min(k,N-k)}}{2}.
$$

The zeroth power is one. Each first encounter multiplies the mean sign of the lamp by $r$. Each repeat removes one factor. For $0<b<a$ the binary entropy of the lamp increases strictly through the first lap and decreases strictly through the second. The microscopic weights simply permute. Orientation recurs after one lap, the entire state after two. [Exact trajectory calculation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCorrelationLaw.lean).

Four sites with weights three to one give the following example.

| Steps from the mark | 0 | 1 | 2 | 3 | 4 |
|---|---:|---:|---:|---:|---:|
| Fraction on | 0 | 1/4 | 3/8 | 7/16 | 15/32 |
| Distinguishability | 0 | 3/8 | 15/32 | 3/8 | 0 |

There is a local test too. In the interior of the first lap the mismatch rates of the lamp with the previous and the next switch are $p_{k-1}$ and $p_{k+1}$. During strict growth the latter is higher. For any joint table $c_{ij}$ of the lamp and next bit, set $x=c_{00}-c_{10}$ and $y=c_{01}-c_{11}$. The absolute imbalance goes from $|x+y|$ to $|x-y|$. It falls strictly for $xy>0$, stays constant for $xy=0$ and rises for $xy<0$. This test also works for dependent inputs.

The relaxation factor is familiar from [work on the Kac ring](https://arxiv.org/abs/2109.06434). Here we track a single lamp, average over initial states and compute the full recurrence. Typicality for an individual large system would require a separate argument.

## A record beyond any fixed correlation order {#parity}

[T] Take unit weights. Compare the stationary ensemble with the ensemble one lap after the mark, doubling the latter's weights to match total mass. The former assigns one to every state. The latter assigns two when the lamp equals the parity of the entire tape and zero otherwise.

Hide any one variable. For each fixed setting of all remaining variables exactly one of the two completions satisfies the parity condition. Both sums are therefore two. **All proper marginals agree**, even when only one site is missing. Both ensembles have zero orientation. One lap later the lamp is off with certainty in the second ensemble and with probability one half in the first. [Proof for arbitrary length](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaHiddenParity.lean).

No fixed order of simultaneous correlations suffices for prediction across this family as its size grows. The same relation admits a compact description as an executable parity rule. The limitation concerns how the state is represented.

## What does fresh input cost? {#fresh}

[T] Impose a stronger requirement. After every observed prefix the next symbol must be uniform among $d\ge2$ alternatives. For a deterministic source with $L$ equally weighted starting instances over a horizon $h$, this is equivalent to equal multiplicity for every complete word.

$$
L=d^h q,\qquad q\ge1 .
$$

Divisibility is necessary. Each fibre must also have the same size. A reversible register attains the bound. After a lap the next symbol is known. A frozen register with the same uniform preparation can give a uniform reading at every time, entirely predictable after the first. [Criterion and both constructions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRecordBudget.lean). Starting instances count multiplicities. This bound concerns exact conditional uniformity and does not extend to arbitrary entropy growth.

Run the reversal both with and without the cell that recorded the contact. Restoring the source while leaving the record intact and reversing the joint state test different maps. Only the second protocol tests reversibility of the complete interaction.

## How to test the explanation {#test}

[P] Fix the contact rule, ring size, weights and sampling protocol before measuring. Compare the double-delay return frequency, the difference between the two endpoint readings and the full microscopic table independently. Repeat with an equal mixture of branches. Then compare the ensembles with identical proper marginals. Replacing the environment at each step removes the guaranteed echo.

The closed model reproduces a cycle of record formation and reuse. Symmetric conditions leave a shared orientation of the world undetermined. A physical thermodynamic arrow still calls for an independent account of the measure, the alignment of different records on one branch and the regime in which recurrences do not interrupt accumulation of records on the scales of interest.

Lean checks the integer identities, concentration ordering and constructions. The probability formulas divide by common mass. Verum separately checks the [reversal step](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/Correlations.vr) and [finite contact laws](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/CorrelationControls.vr) with [statement checks](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/work_contracts.py). [Independent enumeration](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_correlations.py) includes broken hypotheses and dependent inputs.

[How can local records agree on a direction of time without clocks?](./local-arrows) Test whether shared encounters suffice to align the records of different sources.
