---
title: How correlations arise and when distinctions persist
description: Which reversible contacts correlate independent inputs, what makes records durable and where a growing memory gets its information.
---

Two independent sources send one bit each. A device reports whether they agree. Learning its answer tells you nothing about either fair bit on its own. Yet if someone later reveals one input, you can reconstruct the other exactly. What has the contact created?

Three tests give different answers. We can look for dependence between the outputs, ask what a mark tells us about the inputs, or try to recover yesterday’s reading from today’s. Keeping the same interaction and changing only the question changes the result.

## Which contacts can create a correlation? {#contact}

[T] Fix two finite sets $X,Y$ with at least two values each. Before examining any data, fix what counts as each side. A contact permutes $X\times Y$. **It preserves every independent preparation exactly when it relabels each side separately, possibly exchanging the two sides.** Exchange requires bijections between the sets.

Draw the input table. Find two cells in a common row or column whose images differ in both coordinates. Give those cells equal mass. Initially one coordinate is constant. Afterwards either coordinate identifies the other, giving one bit of mutual information. A single occupied cell cannot do this. A deterministic law acting on one fully specified state cannot make an ensemble of alternatives. If no such pair exists, the contact must carry the row and column families to the same two families. This proves the classification and gives an executable search. [Proof and search](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaProductMixer.lean).

The same two cells specify a test with every input present. Give each selected row and each selected column weight $m+1$, all others $m>0$, and multiply the two weights at every cell. Only the two selected inputs are maxima. The outgoing rectangle through their images has a nonzero determinant. The relative contrast can approach zero. At exactly uniform input every permutation preserves independence. Thus the interaction can convert a local imbalance into a relation without importing an initial correlation.

**The inverse test.** For a proposed contact, carry the observed counts back to their input cells. An independent origin exists exactly when all two-by-two minors of this table vanish. With two strictly positive weight levels this means that the heavier cells on the input side occupy whole rows or whole columns. To see why, take a row containing both levels. Every other row must be proportional to it. With only two positive values available it must be identical. If no row varies, every row is constant. [Inverse theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaInverseContact.lean).

For example, a table with weights $1,1,1,2$ excludes **every** reversible contact on this closed two-by-two system, since the exceptional cell can never fill a line. This also works on larger rectangles with one exceptional positive weight. It requires exact population weights. Sampling noise, an unobserved environment or a different partition changes the test.

## A record without pairwise correlation {#mark}

[T] Use the [three-bit contact](./renewal-and-entropy#cycle). The inputs $x,y$ are independent and fair. A third, independent bit $e$ has counts $a,b$ for zero and one, with $a+b>0$. Each triple has weight $a$ or $b$ according to this bit alone. One action sends

$$
 (x,y,e)\longmapsto (x,t,d)=(x,y\oplus e,x\oplus y),
 \qquad x\oplus t\oplus d=e .
$$

Every outgoing pair is uniform. Conversely, every three-bit table with uniform pairs arises this way, with unique side weights for the fixed gate. For the cut $x\mid(t,d)$ a two-by-two minor is $a^2-b^2$. Thus imbalance creates joint dependence invisible to every pair test. At $a=b$ even the whole output factors. In both cases, conditioning the **original** pair on the mark gives the same two possibilities with equal weight.

$$
 \Pr(x=i,y=j\mid d)=\tfrac12\,\mathbf{1}_{i\oplus j=d}.
$$

The mark concerns a relation across the contact. Sorting old observations by the new mark introduces conditional dependence. It cannot demonstrate an earlier interaction between the two inputs. [Exact tables, minors and word counts](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRecordLaw.lean).

## What makes a difference permanent? {#memory}

[T] Keep a fixed reading $o$ of the complete state. Compare preparations after equal numbers of applications of the same invertible action $F$. Require that equality of readings after one step implies equality before it. Thus previously distinct readings cannot merge. On the attained readings, with one specified representative for each, the requirement is equivalent to a unique predecessor map $P$.

$$
 P(o(Fs))=o(s),\qquad
 S_u=\{s:o(s)=u\},\qquad S_u\simeq\bigsqcup_{P(v)=u}S_v.
$$

The last bijections are necessary and sufficient for some reversible action with this predecessor. Restrict the action to each old class to get them. Conversely, assemble the local bijections and their inverses. A new distinction is possible precisely when two different readings have the same predecessor. Each possible continuation uses a different part of the hidden states in the old class. [Construction in both directions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRecordLift.lean).

There is a strong obstruction. If two trajectories start with the same reading and separate at the next contact, at least one must **never repeat a reading**, even at unequal times on that trajectory. Indeed a repeat pulls back to a return to the initial reading. Pull two such returns back by the shorter gap. Subtracting gaps until they coincide forces the first two marks to agree. Thus a finite display cannot gain a single permanent distinction under this global rule, even with infinite hidden memory. [Recurrence and finite-horizon bounds](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPersistentCuts.lean).

## Possible branches and measured growth {#growth}

[T] A single split anywhere can be delayed by any number of steps by preparing suitable inverse images. The starting states can change with the delay. A much stronger requirement is that every preparation at every step admit an alternative with the same readings so far but a different next reading. This holds exactly when every attained label has at least two children under $P$. Then a single initial reading must contain at least $2^n$ distinguishable preparations for every horizon $n$. [Criterion and lower bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAccessibleGrowth.lean).

For an unchanged finite population of $M>0$ preparations, count how many share each reading at step $n$. Write these positive counts as $m_i$. With exact retention the product below cannot increase. It drops strictly **if and only if two members of this population separate at this step**.

$$
 W_n=\prod_i m_i^{m_i}, \qquad H_n=\log_2 M-\frac{\log_2 W_n}{M}.
$$

This is the Shannon entropy of the reading. A stationary population has no gain. A fixed finite sample can have at most $M-1$ strict gains, since each adds at least one occupied class. The [integer proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaDisplayEntropy.lean) compares multiplicities without logarithmic rounding. An invertible action preserves the entropy of the complete discrete state. Nothing here assigns a temperature or a heat flow.

## One reversible step that writes a mark {#scan}

[T] Take three input and three output tracks. Each holds a binary word with zero continuation, encoded by a natural number. Pop the low bit of each input, apply the three-bit contact, and push the three results onto the outputs. Read only the third output as an integer $v$. Its update and predecessor are

$$
 v'=2v+(x\oplus y),\qquad P(v')=\lfloor v'/2\rfloor .
$$

No cleared output is required. From the three new low bits one recovers $y=x\oplus d$ and $e=t\oplus y$. The inverse contact restores all six tracks and merges the two new alternatives on the display. Forward persistence is therefore directional and relative to this reading. [Realization in Actica and Autogeny](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCorrelationFront.lean) identifies an issued self-action with this update. It counts executed contacts, including gaps with zero execution. The choice of tracks, orientation and available capacity enters explicitly.

Prepare successive triples independently with the weights above, starting from any fixed output. Every length-$n$ string of marks has weight $[2(a+b)]^n$ out of $[4(a+b)]^n$. Thus the reading gains exactly one bit per contact over the prepared segment. For arbitrary independent, identically prepared triples the weight of the string is the product of the corresponding agreement and disagreement counts. If only one mark is ever supplied, the same mechanism gives zero gain.

## Can one system realize every infinite history? {#limit}

[T] The six natural numbers suffice for every finite horizon. They eventually run out of nonzero input. More generally, list the proposed complete histories in any countable catalogue. At step $n+1$ choose the mark opposite to the low bit of entry $n$ at that step. No listed history realizes the resulting path.

Allow an arbitrary infinite input fixed at the start. The same reversible contact now realizes exactly the paths with the prescribed initial display and $P(v_{n+1})=v_n$. One can prescribe both the reference and the environmental tracks freely. The second input supplies the required disagreement. Every finite prefix agrees with the finite scan for every continuation. [Proof of both directions and the diagonal construction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRecordStream.lean). This is a statement about allowable paths. No probability law on infinite inputs or physical source of fresh randomness is inferred.

Count distinct joint records, including correlations. Writing the same bit into $m$ cells leaves only two possible joint words, although each cell separately takes two values. The extra cells can improve survival of a record without increasing the number of independent distinctions.

## How to test the mechanism {#test}

[P] Fix the cut, the port, the contact count and all preparation weights before the run. Compare uniform triples, triples with a biased third bit, and repetitions of one and the same randomly drawn triple across the tracks. In the first two groups all eight output counts distinguish the preparations where pair tests fail. Independent sites give $n$ bits after $n$ contacts. Repetition gives just one bit for any positive length despite having the same one-site statistics. Finally run the inverse and compare **all** tracks with their initial values.

The square-table symmetry is related to [automorphisms of Hamming graphs](https://arxiv.org/abs/1901.07784). Moving the reading boundary has a classical analogue in the [symbolic shift](https://arxiv.org/pdf/quant-ph/9908040#page=2). Here the operational tests connect the contact, the prepared population and recovery of earlier readings. [Independent enumeration](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_origins.py) supplements the Lean proofs. Verum checks [two implications](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/RecordOrigins.vr) and [three finite controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/RecordOriginsControls.vr) against [separate statement bindings](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/work_contracts.py).

The open physical question is sharper now. Why would a source keep supplying occupied alternatives to a growing register in one direction? The primary action admits a stationary preparation, a repeating input and the reverse motion. Those controls rule out deriving an inevitable arrow from composition alone.

[When a source keeps creating distinctions](./self-renewing-distinctions) asks how much memory one source needs to predict its own future replies, starting from a single seed.
