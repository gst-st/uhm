---
title: Which futures must agree?
description: The exact compatibility condition between actions, reachability and records. A common counterexample for spacetime, quantum probabilities and absolute labels of experience.
---

# Which futures must agree?

Imagine two rooms remembered as the same place. In one you can open a door to a garden. From the other no course of action ever reaches anything you would recognize as that garden. **The memory has erased a difference that matters to action.** No rule operating on that memory alone can reproduce both sets of possibilities.

This observation has a converse. On a finite closed part of a possibly infinite source we can specify the possible journeys and the distinctions we want to keep, check one condition and construct a law of action realizing both. We can also say exactly how much freedom remains.

## What is actually primitive? {#primitive}

Write $ax$ for the action of $a$ on $x$. The result can act again or be acted upon. In Actica the application is the evaluation of the action named by the first object. Autogeny closes a given question under further actions. Neither operation supplies a probability measure or an attribution of experience.

[T] Consider the language of input names and binary applications, with parentheses, repetition and self-application. Specify any set $E$ of equations at **one tuple of inputs**. An equation holds at every such tuple satisfying $E$ in every source satisfying the thirteen Actica conditions exactly when it follows by reflexivity, symmetry, transitivity and substitution in both slots. With no premises, only identical trees are universally equal. Substitution here replaces equals in a context and keeps the inputs fixed. For instance, $a(bc)=(ab)c$ requires an additional reason.

**Why the full axioms matter.** Form the classes of trees under the least such equivalence. Application on classes is well defined. Place these classes at level zero of a source with a fresh idle command. A command at depth $k$ adds $k$ to the current depth and applies its class to the other class. The vertical idle at depth one witnesses A‑6, A‑7 and A‑8 together, a stronger requirement than the separate existentials in Actica. All thirteen conditions and injectivity hold. After any number of vertical steps the named results are equivalent as objects exactly when their depths agree and their trees were identified. This proves the converse by a single model for all unforced equalities at once.

This result concerns equations of pure applications. It places no such restriction on statements that also use arrows, admissibility, a specified anchor, limits or the full configuration language.

[Lean proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaFreeLaw.lean) · [Verum implications](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ActionCongruence.vr)

## What a change of surroundings can reveal {#extension}

[P] Use one question formed entirely from the action, $F(x)\iff xx=x$. This is equality at the object level. A physical device able to register the answer would need an independent construction. Allow every finite sequence of replacements $x\mapsto ax$ or $x\mapsto xa$ by objects of the source. Two states share a record if the answers agree after **every** such sequence, including the empty one.

[T] Fix the entire action table of a closed part $X$. A partition $R$ of $X$ occurs as the restriction of this record equivalence in some surrounding Actica source **if and only if**

$$
a\,R\,b,\ x\,R\,y\ \Longrightarrow\ (ax)\,R\,(by),
\qquad
x\,R\,y\ \Longrightarrow\ (F(x)\leftrightarrow F(y)).
$$

Necessity follows by appending a replacement. For sufficiency add a reference for each class. Applied to $x$, reference $c$ produces the pair $(c,[x])$. Acting on itself sends this pair to $(c,c)$. So the same question distinguishes all required classes. The other products are defined so that equal classes stay together under every ambient context. These extra interactions are the explicit cost of the construction. A source need not spontaneously produce them.

In a fixed environment the record relation is the largest compatible congruence, a case of the [Leibniz congruence](https://moraschini.github.io/files/teaching/AAL.pdf#page=13). Varying the environment realizes the entire range above. Taking equality on the tree classes shows that even **equations of records** obey precisely the same completeness theorem as equations of actions.

[Self-application](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSelfContext.lean) · [Extension](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaExtension.lean) · [Completeness](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCommonLaw.lean)

## From possibilities to a law of action {#lift}

Let $x\preceq y$ mean that some finite sequence of forward actions takes $x$ to $y$. This includes doing nothing. A return is allowed. The closed part must realize the whole relation with its own forward actions. Ambient commands may add comparisons but no new paths between these points. Substituting for the acting object is a comparison context, not a forward step.

[T] For any finite enumerated set with decidable preorder $\preceq$ and decidable equivalence $R$, the two can be realized together exactly when

$$
x\,R\,x',\ x\preceq y
\quad\Longrightarrow\quad
\exists y'\ (x'\preceq y'\ \land\ y\,R\,y').
$$

* Necessity holds at any size. Execute the **same word** from both states. Closure of the record relation keeps the results equivalent.
* For sufficiency let $a$ act on $x$. Reach $a$ directly if available. Otherwise move to any reachable member of its class. If there is none, stay. The condition guarantees that equivalent inputs agree on success and on the output class. Enumeration affects only the representative.
* Every allowed transition is available and transitivity excludes extra paths. Self-application fixes every point. Apply the extension theorem. Even paths using arbitrary surrounding commands cannot create a shortcut between the original points.

The condition is the familiar back condition for a quotient of a [relational frame](https://pure.uva.nl/ws/files/962984/84309_08.pdf#page=7). The construction realizes it with a binary action whose agents themselves belong to the state set. This is an existence theorem. To certify an existing dynamics, check its actual commands in both slots.

[Construction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRouting.lean) · [Equivalence](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaFutureLaw.lean) · [Exhaustive test](/docs/reference/falsifiability#future-law)

[T] A different question is whether a single rule works across **all** such sectors. Requiring generated outputs and consistent projections in paired runs [determines the form of that rule](./selection-of-dynamics#law). On finite sectors alone there are further possibilities.

## What this leaves free {#order}

[T] **Every decidable preorder**, including infinite ones, occurs with complete discrimination. The identical action table on the part also admits a surrounding source in which every point of that part has the same record. This follows by going directly to an available target and staying otherwise. Both equality and the one-class relation respect that operation.

Thus reachability alone selects no physical dimension or metric. The reconstruction of [spacetime topology from causality](https://arxiv.org/abs/gr-qc/0407093) assumes a globally hyperbolic spacetime. Here physical propagation, clocks and spatial comparison still need to be derived or measured.

## One example for all three questions {#joint}

[T] Two sites can each be empty or carry a binary setting and outcome. This gives $25$ partial records. Action fills empty entries and leaves written entries intact. Either site can be written first. The two orders agree. A complete record can also be written in one step. There is no claim of physical locality or independent setting choice. The following statements refer to one source satisfying the full conditions.

* Reachability is exactly extension of the record. No other command gives a shortcut.
* In isolation all $25$ states pass the self-test in every internal context. They become distinguishable in the larger source through the added comparisons. Flipping both outcomes while keeping settings fixed preserves the entire application law, including all surrounding comparisons. Any absolute label invariant under this symmetry agrees on the exchanged records. An oriented reference could break the symmetry. The claim concerns identifiability of a label and leaves the existence and character of experience open.
* Keep every complete record possible. For each pair of settings $i,j$, assign positive mass $u$ to each outcome pair with $a\oplus b=ij$ and $v$ to each other pair. These are candidate weights, supplied separately from the transitions. All local marginals are uniform. The same flip preserves the weights.

The normalized CHSH score is $4(u-v)/(u+v)$. For any rational $n/d$ with $d>0$ and value strictly between $-4$ and $4$, take $u=4d+n$ and $v=4d-n$. This covers the entire open rational interval, and strict positivity excludes its endpoints. For example, $(4,4)$ and $(7,1)$ give $0$ and $3$ with the same total $16$ per setting. No physical production of a superquantum correlation has been shown. The example establishes which weights the qualitative structure fails to rule out.

The [independent response test](/docs/core/foundations/bell-limit#bound) adds measurable content. If both rows can be calibrated as specified there, a score of $3$ at total $16$ forces the overlap of row zero to exceed that of row one by at least $8$. Equal overlap excludes this assignment. The primary axioms have yet to select that calibration.

[Record order and symmetry](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRecordOrder.lean) · [Range and obstruction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRecordWeights.lean)

The common requirement is that replacing equivalent states preserve the classes of possible consequences. Previously distinct states may merge. To go further, a law of interaction must constrain **which continuations exist, how often they occur and which of their differences a source can use**. Each claim needs independent evidence. [Research criteria](/docs/reference/epistemic-vertical#selection-test)
