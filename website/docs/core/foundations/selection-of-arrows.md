---
title: Why do records come to agree on a direction?
description: Two mechanisms behind agreement, their exact frequencies and the information that reversible dynamics must keep.
---

Two recorders witness the same encounters. Neither has a clock. Draw their memory cells independently, with replacement, from a supply with three even preparations for each odd one. **The records will agree in 10 out of 16 cases before the devices exchange a single message.** Draw from an evenly split supply and the score drops to 8 out of 16.

Later, many records can agree even with unbiased starting cells. To see why, trace how many original records still influence the readings. A thousand matching marks may all descend from a single record.

## What an encounter writes {#contact}

[T] Fix a finite, nonempty, connected network of [local records with a possible joint history](./local-arrows#order). Each source lists distinct occurrences in its own convention. Two shared occurrences give a comparison. There are exactly two compatible choices of reading direction, a field $p$ and its global reversal. Compatibility means that the combined order has no directed cycle. The archive stays fixed. We follow the marks produced from it, keeping contradictory evidence in the archive.

Take a two-bit cell $(u,v)$. Encounter $a$ flips the first bit. Encounter $b$ flips the second if the first is set. Each occurs once. Let $o_i=1$ when the local record places the first encounter before the second. The bit that remains in the second position is

$$
r_i=u_i\oplus v_i,\qquad y_i=r_i\oplus o_i .
$$

Here $\oplus$ denotes addition modulo two. Since $p_i\oplus p_j=o_i\oplus o_j$, the marks agree after correcting for local conventions precisely when $r_i=r_j$. If the same pair is shared throughout the network, the entire field of marks is compatible exactly when all preparation parities agree. Even cells in different microscopic states can agree.

With pool counts $A,B$, the excess of matching over mismatching ordered draws is

$$
A^2+B^2-2AB=(A-B)^2 .
$$

Independence and a shared pool matter. With equal marginals, always pairing opposite parities gives zero agreement, always pairing the same parity gives certainty. For independent parity frequencies $f,g$ in two different pools the excess probability is $(2f-1)(2g-1)$ and can be negative. The [gate proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRecordBirth.lean) uses the actual event sequences, including unrelated encounters.

## Which interactions can spread agreement? {#parents}

[T] Consider any deterministic output reading at most two current bits. Require that reversing both inputs reverses the output. The entries at 00 and 01 determine the whole table. The only possibilities are either input and its negation. With two interchangeable participants the outputs on a mismatch remain opposite. With three inputs majority already escapes the classification. [All cases and their realization in Actica and Autogeny](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBinaryContact.lean).

A sender and receiver can have different roles without favouring either sign. Pass the sender's active bit through the two local records in turn, starting each read with first bit zero and the incoming value in the second bit. The receiver gets $x_i\oplus o_i\oplus o_j$. This derives the required change of convention from events alone. The contact does not need the global field. The roles and the prepared ports are explicit resources.

For any fixed sequence of such neutral rules, each final mark has one parent in the initial state and an accumulated inversion. Following the [ancestry of a sign](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSignLineage.lean) gives

$$
y_i=x_{\alpha(i)}\oplus s_i .
$$

The number $k$ of distinct ancestors cannot grow as contacts are appended. A target is attainable exactly when all descendants of each parent demand the same input bit $p_i\oplus s_i$. A conflict rules out both orientations. A rule that preserves compatible fields has $s_i=p_i\oplus p_{\alpha(i)}$. In aligned coordinates it simply inherits a bit.

## Where do the missing differences go? {#cost}

[T] Start with all $2^N$ sign fields equally likely and fix the contacts independently of those fields. Every attainable output fixes exactly the surviving inputs. Thus for a reachable pair of orientations

$$
P_{\rm agree}=2^{1-k},\qquad
\frac{P_{\rm agree}}{2^{1-N}}=2^{N-k}=M_{\min}.
$$

Each lost ancestor doubles the fraction of compatible starts as long as compatibility remains attainable. The two orientations have equal counts. A reversible machine executing the entire fixed sequence as one visible map needs at least $M_{\min}$ distinct hidden states and this many suffice, given one prepared initial state of that register. Otherwise two inputs yielding the same visible result would become indistinguishable. See the [count](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAncestorCount.lean), [reversible extension](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaFibreCost.lean) and [exact equality](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAgreementCost.lean).

For example, reversibly exchange the current disagreement with an auxiliary bit. A zero there creates alignment. Repeating the same exchange restores the disagreement. The bound measures storage for one complete map. It supplies neither an endless stream of prepared cells nor a heat or energy scale.

## When agreement persists {#limit}

[T] Now allow **any fixed starting state**. At each step independently draw one of $q>0$ equally likely tickets with replacement. A ticket specifies an entire contact. Repeated tickets allow rational weights. Elapsed steps count contacts, with no assumption about their duration.

Suppose each ticket leaves at least one site untouched. For the neutral two-input rules above, the probability of incompatibility tends to zero from every start **if and only if** both conditions hold.

1. **Retention.** Every ticket preserves each compatible field.
2. **Common ancestry.** For each pair of output sites, some finite sequence of allowed contacts makes them depend on the same original site. Different pairs may use different sequences.

Why is retention necessary? The untouched site prevents a global reversal. A contact that breaks one compatible orientation breaks both by symmetry. If $D_n$ is the probability of disagreement after $n$ contacts, that single ticket forces

$$
D_n+qD_{n+1}\ge 1 .
$$

So disagreement cannot stay small. Conversely, once success persists, a sequence working for all starts can be assembled by taking each still unsuccessful start to agreement in turn. Such a sequence must leave only one ancestor, since distinct surviving inputs can be assigned conflicting signs. Pairwise mergers suffice to construct it. Extend the history **at its beginning** so two surviving ancestors merge while previous mergers stay intact. [Proof of both implications](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSelectionLimit.lean).

If a sequence of length $m>0$ works for every start, then for any nonnegative integers $t,r$ the [finite block bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSweepBlocks.lean) gives

$$
D_{mt+r}\le (1-q^{-m})^t .
$$

For transmissions computed from the two actual traces above, retention follows from the recorder dynamics. Then the ancestry criterion alone is necessary and sufficient, even if every site updates. With only exchanges of places, distinct ancestors stay distinct forever.

## Which orientation wins? {#share}

[T] Count, over the whole ticket list, how often each site serves as a parent. Count an unchanged site as its own parent. If every site appears equally often, the expected fraction of marks matching $p$ is conserved. For initial fraction $h$ the [finite-time interval](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOrientationShare.lean) is

$$
0\le h-\Pr(Y_n=p)\le D_n.
$$

When the network settles, the probability of this orientation therefore tends to its initial share. A privileged broadcaster can instead make its own sign decisive. Neither effect assigns an absolute meaning to the sign.

## The same ring, two fates {#ring}

Three sites form a directed ring. Label them 0, 1, 2. Each contact sends one site's aligned bit to its successor. Start at 100. From each mixed state exactly one of three equally likely senders resolves the disagreement, so $D_n=(2/3)^n$. The probabilities of ending at 111 and 000 tend to $1/3$ and $2/3$, respectively.

Now repeat the sender order 0, 2, 1. Each link is used equally often. The disagreement never disappears.

$$
100\to110\to010\to011\to001\to101\to100 .
$$

The mathematical relatives of this construction are [ancestral maps in finite populations](https://arxiv.org/abs/2207.02880) and [synchronizing sequences in random maps](https://arxiv.org/abs/1006.0534). Here the requirement is that the inherited signs fit an executable history of the actual encounters.

Keep the number of aligned pairs fixed and reverse every sign. Pair agreement survives. An absolute orientation can be identified only by a measurement that changes under this reversal, such as comparison with a separately prepared reference.

## A test that separates the mechanisms {#test}

[P] Fix the matching of occurrences, pool counts, contact rules and sampling protocol before reading the marks. First block transmission and vary the preparation pool. Then fix the initial field and compare the two schedules on the ring. Retain the raw records and trace the surviving ancestors independently of the sign count. Include an archive with an impossible event cycle as a negative control.

[Independent enumeration](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_lineage.py) checks the gates, all 216 signed maps on three sites and all 4,095 nonempty menus of one-recipient signed transfers between distinct sites against terminal classes of the eight-state graph. Lean proves the general statements. Verum checks [two logical implications](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/Lineage.vr) and [finite tables](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/LineageControls.vr) with [altered statements as controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/work_contracts.py).

Actica and Autogeny admit both the selecting and the nonselecting dynamics. The calculation explains a surplus of compatible marks under measurable conditions. It leaves open why a physical environment would sustain those conditions and why a common reading direction would coincide with the thermodynamic arrow of time.

[How an environment restores the conditions for agreement](./renewal-and-entropy). Follow the displaced information through a complete cycle.
