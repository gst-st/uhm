---
title: Can a source replay a past it has lost?
description: A finite test for erasure, an unbounded counterexample and an exact cost of keeping questions open after a report is registered.
---

A lamp flashed red or blue. The recorder then cleared itself. Hours later it reproduced the entire sequence you had seen, starting with the right colour. Did the first flash survive in memory?

We can decide this for a closed register of known capacity. Without that limit, a counter that really erased the colour can reproduce **every finite opening sequence** from either start. What exposes the difference is the number of distinct continuations the counter has to provide.

## Which distinctions must survive? {#decision}

[P] Fix the allowed actions and observations. In Autogeny two preparations belong to one observable class if every common future test gives the same answer. A test can include a word of actions before reading the instrument. The state of the register includes everything available to its subsequent update and decision rules.

[T] Suppose a common sequence of inputs can take two preparations to outcomes requiring opposite answers. Allow several possible records and updates. On each permitted source step, a valid record must have at least one possible update. Every permitted update must remain valid for that step. At the two terminal outcomes all valid records must answer correctly. **The two initial preparations cannot share a valid record.**

A shared record would allow a shared next record under the common input. Repeat to the decision point. One record would then have to accept and reject. A private hint arriving later breaks the argument. If the original pulse remains available for inspection, that channel is part of memory. A task that never asks for a distinction need not store it.

## How to detect an erasure by its cost {#fork}

[P] Repeat one deterministic registration command. For a fixed probe record its answer after zero, one, two and further repetitions. Use separately prepared runs if probing changes the source. Suppose $k\ge 1$ distinct first answers lead to the same observable state after one command. Call the common subsequent stream $t$. For each first answer the opening block of length $n\ge 1$ must occur again at some positive delay. The delays may differ.

[T] Let $p(n)$ count different windows of length $n$ on the common stream. We can also restrict their starting positions to $0,\ldots,B$ if all repeats start there, indexing from the first common reading. Then

$$
p(n)\ \ge\ 1+n(k-1).
$$

**Proof.** At length zero there is one empty window. To extend a window one place to the left, use its predecessor. Only the initial window might lack one. But its prefix of each length $j<n$ has at least $k$ possible predecessors by the observed repeats. Distinct shorter windows cannot yield the same extension because deleting its first symbol recovers the shorter window. Each level therefore adds at least $k-1$ distinctions. The same counting argument applies to a finite cut because moving a positive start back by one stays inside it.

[T] The bound is sharp at every chosen horizon. Write $1,\ldots,k-1$ at positions $n-1,2n-1,\ldots,(k-1)n-1$ and zeros elsewhere. An observed window is either all zeros or has one of those symbols in one of $n$ positions. This finite construction depends on the horizon. The counting step uses the familiar left extensions of words studied in [combinatorics on words](https://arxiv.org/abs/1402.5843). Here the different predecessors are supplied by the registration experiment.

## A finite criterion for the installed switch {#finite}

[T] Consider [two banks](./source-and-sampling#installed) of sizes $m$ and $r$ with one command mapping each bank into the other up to future equivalence. Put $H=m+r$. Assume readings can be compared for equality. The following are equivalent.

1. Registration preserves all prior observable distinctions on the union.
2. For every starting class and every future probe, its first $H$ answers under the command recur together at a positive delay.
3. Every class returns. A return occurs within $H$ steps.

If two different classes merge, some probe distinguishes them. The two openings would require $H+1$ windows on the common future. The banks can supply at most $H$ because a starting class fixes the entire future. Conversely preservation on the closed finite register gives return by cancelling the common prefix of a repeated class. Return reproduces every probe. Neither a common delay for all probes nor prior access to all state labels is required.

[P] The bound controls window length. To certify preservation one also needs a justified closed register and coverage of the distinguishing probes. Passing a few probes on an uncharacterized device cannot certify this.

## A clock that forgets and replays {#echo}

[T] One source satisfies all 13 Actica conditions and the injectivity requirement on the representation of commands. It starts at either bit. A tick sends both starts to exactly the same counter state. From then on it emits the parity of the number of times a positive counter is divisible by two. With $b$ the first bit, the stream is

$$
b,\ 0,\ 1,\ 0,\ 0,\ 0,\ 1,\ 0,\ 1,\ldots
$$

For a sufficiently large power $2^d$ choose the parity of $d$ to match $b$. At that index the first bit reappears. For $0<j<2^d$ the exponents of two in $2^d+j$ and $j$ agree. This reproduces the rest of the opening. A fixed future probe just adds a finite shift, so the proof covers every probe in the closure of the tick and binary readout. No part of the erased bit is needed. The required delay can depend on the bit. A device asked to choose the right delay from its shared state alone would face the obstruction in the first experiment.

The alphabet has only two symbols. The number of distinguishable futures has no finite ceiling. This refutes unconditional preservation even with arbitrarily long finite replay.

A report may preserve the set of possible answers and still change the cost of forcing an error. If errors share a budget across reports, retaining only the support loses this information. The [three-reading experiment](/docs/reference/falsifiability#shared-budget) gives a finite witness.

## Why pairs appear {#support}

[P] A second question concerns the number of distinct messages available after a program. Assume the [local return, exchange and repetition tests](./source-and-sampling#local). Give each occurrence of a block a separate name. Delete any selection of occurrences and execute the remaining ones in order. Ask whether one fixed inventory can account for **all** those experiments. Each message may require any set of names. It survives exactly when all its required occurrences remain. Each group of messages has a nonnegative integer multiplicity. Deletion under this hypothesis cannot create, change or merge messages.

[T] Such an inventory exists for every finite plan over a chosen family of blocks **if and only if** every pair in that family, including a repeated block, satisfies

$$
F(x,y)=q(xy)-q(x)-q(y)\ \ge 0.
$$

[T] Necessity follows by taking the two differences for deleting the two occurrences. What remains counts the messages requiring both. For sufficiency, assign $q(x_i)$ messages to occurrence $i$ and $F(x_i,x_j)$ to each pair $i<j$. Additivity of the interaction, already derived from switching, reconstructs the count after **every** deletion.

[T] This also constrains any other inventory satisfying the hypothesis. Take successive differences for deletion of three distinct occurrences. Each difference retains exactly those messages that need the deleted name. On the reconstructed expression the third difference vanishes. For any nonnegative inventory every individual message requiring all three is therefore excluded. This concerns dependence of messages on occurrences. It does not constrain the number of interacting parts inside an elementary block.

[T] There is an obstruction across signs. A live action and its undo give $q(xu)=0$ despite $q(x)>0$. Deleting the undo can bring messages back. The deletion hypothesis cannot hold on the full reversible language. A working register must also be able to retract or reorganize entries.

## A register that grows by acting {#construction}

A probe can also change access to the next probe. The [selection criterion](./selection-and-inquiry#law) distinguishes a one-time gain from the ability to keep adding distinctions while retaining earlier ones.

[T] Here is one realization for a signed command. Its two one-step readings are arbitrary nonnegative integers $a,b$. Moving away from rest adds an address. On the positive side the new address reports $a$ marks of its own. Each older address contributes $a$ marks directed towards the new one and $b$ in reverse. Moving towards rest removes exactly the contacts incident to the last address. On the negative side the roles of the two palettes exchange. Each step acts on the current list. The resulting counts follow from the construction.

| Quantity | Value |
|---|---:|
| Added after $n$ positive steps by one more step | $a+n(a+b)$ |
| Available after $n$ positive steps | $na+\binom n2(a+b)$ |
| Twice the count at signed displacement $z$ | $z^2(a+b)+z(a-b)$ |

[T] All signed words, including passages through zero, satisfy the return law. Reversing order and signs restores the list in any context. The full Actica evaluator computes this list. The possibility of an auxiliary switch follows from its counts. Its installation remains a separate experiment.

[P] Register one message. Only afterwards choose a binary question about its first address, second address or colour. The answer must come from the stored code alone. [T] Any two distinct messages differ on such a question. Thus the menu size is the exact minimum number of code states for that preparation. Numbering the entries attains it. For $a=b=1$ and $n=8$, 64 states suffice and are necessary. A fixed-width binary register needs 6 bits to select one of them when the menu is known.

The distinction matters. Window counts measure possible futures. Menu size measures alternatives within one preparation. Bits measure storage of a choice among alternatives. None of these counts alone gives the physical memory, energy or time needed to build the device.

[How to test it](../../reference/falsifiability#registration) · [Proofs, controls and scope](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#registration-and-growth)
