---
title: How an environment restores the conditions for agreement
description: Where agreement comes from when every pair of bits looks independent, what entropy pays for it and how to distinguish renewal from depletion.
---

Three bits look perfectly random. Examine any two, and all four combinations are equally frequent. Yet after one reversible interaction two recorders can agree every time. The same interaction can also make them disagree every time. **Both initial ensembles have the same entropy.**

The missing information is in a relation among all three bits. We will track how the interaction converts it into agreement, then into a prepared environmental bit and back. A second experiment asks how long agreement can grow when a finite environment actually supplies new pairs of bits.

## Where a surplus can come from {#criterion}

[T] Take the [two encounter records](./selection-of-arrows#contact) in an archive with a possible common history. After correcting for the local reading conventions, their marks agree exactly when the two initial cell parities $x,y$ are equal. Write $d=x\oplus y$ for disagreement. Reversing both parities leaves this test unchanged. Below we follow the preparation of the next read and keep the original event logs intact.

Give each complete microstate $z$ a nonnegative count $w(z)$, with positive total. A reversible law permutes a fixed finite catalogue. **Some permutation increases the frequency of agreement exactly when one disagreeing microstate has a larger count than some agreeing microstate.** Exchanging these two states suffices. Conversely a permutation preserves the number of available places for agreement. If the largest weights already occupy them, no arrangement does better. [Proof for every finite catalogue](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReadyOrder.lean).

This is a bound over all permutations. A particular local interaction may have no access to the useful exchange. A uniform distribution is invariant even under the best permutation. The primary operation of acting again cannot by itself force a surplus.

## A hidden relation that restores itself {#cycle}

[T] Add an environmental bit $e$. One contact leaves the first cell alone, toggles the second by the environmental bit and returns the old disagreement to the environment.

$$
T(x,y,e)=(x,y\oplus e,x\oplus y),\qquad
(d,e)\longmapsto(d\oplus e,d)\longmapsto(e,d\oplus e)\longmapsto(d,e).
$$

When every two-bit marginal is uniform, the entire table has exactly two free counts. Every state of even combined parity has count $A$, every odd state count $B$. This exhausts the possibilities. Put $p=A/(A+B)$. The contact law never reads these counts.

| Contacts | Where the bias resides | Agreement | Environmental zero |
|---:|---|---:|---:|
| 0 | $x\oplus y\oplus e$ | $1/2$ | $1/2$ |
| 1 | $d$ | $p$ | $1/2$ |
| 2 | $e$ | $1/2$ | $p$ |
| 3 | $x\oplus y\oplus e$ | $1/2$ | $1/2$ |

For $A>B$ this contact attains the absolute permutation bound in a single step. Swapping the two counts reverses the effect without changing the entropy. Starting on the even branch alone makes agreement certain at the first contact. Every third contact restores the initial conditions exactly. A read that exports a lasting copy needs its own memory. The cycle does not include that extra memory. [Classification, record readout and realization in Actica and Autogeny](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaParityCycle.lean).

Count every phase equally. Agreement then has frequency $(1+p)/3$, above half precisely for $p>1/2$. The surplus comes from the two fixed states where both disagreement and the environmental bit are zero. The remaining states agree once in three visits. A detector of even total parity gives opposite past–future contrasts in phases 1 and 2. Averaging these phases eliminates the directional contrast even when agreement is frequent.

## What changes in the entropy {#entropy}

[T] Let $D$ be the disagreement bit and $E$ the environment. Use Shannon entropy in bits. For a permutation of their joint microstates, the joint entropy stays constant. For any initial correlations the exact balance is

$$
\Delta H(D)+\Delta H(E)=\Delta I(D;E).
$$

For the first contact in the cycle, $H(D)$ falls from one bit to $h_2(p)$, the entropy of a binary outcome of probability $p$. The environment still has one bit of entropy. Exactly $1-h_2(p)$ bits of mutual information have been used up. The next contact transfers the bias to the environment. The third recreates the correlation. [Direct proof for the cycle](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPhaseEntropy.lean).

If the disagreement and environment start independently, a loss of uncertainty in the first must instead be matched or exceeded by an increase in the second. The excess is exactly the mutual information created. Thus a device cannot return an initially independent environment to the same distribution and keep a less uncertain disagreement bit in this closed model.

The [integer proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaEntropyLedger.lean) uses counts $n_i$ of total $M>0$. It represents entropy exactly by

$$
2^{M H}=\frac{M^M}{\prod_i n_i^{n_i}},\qquad 0^0=1.
$$

Lean checks the products, inequalities and equality conditions, including zero cells. Taking logarithms gives the interpretation above. A heat estimate requires additional physical structure. The [finite-reservoir treatment by Reeb and Wolf](https://arxiv.org/abs/1306.4352) specifies such assumptions.

## What two environmental bits can supply {#contact}

[T] Now let the relative bit meet two environmental bits. The reversible contact exchanges $100\leftrightarrow011$ and leaves the other six states alone. This is the [three-bit compression operation used in algorithmic cooling](https://arxiv.org/pdf/1110.5892#page=2). An equal pair exchanges its common bit with the working bit. A mixed pair passes unchanged. Neither absolute orientation is favoured.

The gain in the count of agreements is exactly $w(100)-w(011)$, including for correlated inputs. Suppose now that the working bit has counts $G,D$ for agreement and disagreement. Independently of that bit the pair has counts $a,c,c,b$ for 00, 01, 10, 11. The two bits inside the pair may be correlated. The exact gain is

$$
Da-Gb .
$$

Assume $G\ge D$ and $a\ge c\ge b$. If the gain is positive, this exchange attains the largest agreement probability of any reversible map on the eight states. Otherwise no such permutation improves agreement. The [optimality proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPairRenewal.lean) ranks the input weights before the interaction. For positive gain the [entropy cost](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReadinessEntropy.lean) applies directly to the same eight states.

## How far the first pass goes {#supply}

[T] Load a ring of $n$ pairs once. Each contact sends the used pair to the back, including any information written to it. Suppose the starting pairs are independent, identically distributed and independent of the initial working bit. Write $Z=a+2c+b>0$ and let $p_t$ denote agreement probability after $t$ contacts. For $a+b>0$ and $0\le t\le n$ the [exact finite law](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRenewalLaw.lean) is

$$
p_{t+1}=\frac{a+2c\,p_t}{Z}\quad(t<n),\qquad
p_t=\frac{a}{a+b}+\left(\frac{2c}{Z}\right)^t\left(p_0-\frac{a}{a+b}\right).
$$

Only a mixed pair always retains the previous value. If every pair is mixed, the value never changes. When both kinds of equal pair occur, a later contact can undo agreement. For counts $9,3,3,1$ and a fair start the first two steps give $3/4$ and $27/32$. Feeding the very same pair back immediately returns the initial $1/2$.

## What survives a complete cycle {#return}

[T] Remove every distributional assumption. In a particular nonempty ring let $k$ be the number of equal pairs. List their common bits together with the working bit and let $z$ be the number of zeros on that list. One lap rotates the list. Each of its entries eventually spends the same total time in the working position, regardless of the spacing of mixed pairs.

$$
L=n(k+1),\qquad T^L s=s,\qquad
\sum_{t=0}^{L-1}\mathbf 1\{d_t=0\}=nz .
$$

The [return time](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRenewalTape.lean) is guaranteed and need not be the shortest. Counting every contact, the [frequency of agreement](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRenewalFrequency.lean) is exactly $z/(k+1)$. It exceeds half precisely when the circulating values already contain more zeros than ones. This identifies a conserved resource behind repeated agreement. The first pass may hide it from an observer who sees only the record.

As a control, mix equal amounts of the uniform even-parity and odd-parity laws on three bits. Every pair keeps its distribution, but the third bit ceases to be predictable from the first two. A renewal test based only on pair counts would miss the entire loss.

## A discriminating experiment {#test}

[P] Freeze the update law and readout convention before sampling. In the first experiment compare the even-only and odd-only preparations with a uniform control. Withhold the third bit, predict from every two-bit marginal, then disclose the triple. Count all three phases. In the second experiment compare independent pairs, exact duplicates of a pair and immediate reuse of the same physical pair. Preserve the initial stock and count every contact through the guaranteed return.

[Independent checks](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_environment.py) enumerate every ring through six pairs, finite count tables and all possible sets of four preimages for agreement. Verum checks [two logical steps](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/RenewalExchange.vr) and [three finite controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/RenewalExchangeControls.vr) with [independent statement bindings](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/work_contracts.py). The general theorems are checked in Lean.

The mechanism renews a useful condition by moving information between forms. A closed cycle can exhibit sustained preferential agreement with zero change in total Shannon entropy. A persistent export of new independent records requires a separate account of where the displaced information goes. Which physical dynamics produces the initial imbalance and keeps supplying such an outlet remains open.

[How correlations arise and when distinctions persist](./origins-of-records) classifies reversible contacts and gives the exact storage cost of keeping the resulting distinctions.
