---
title: Why some actions cannot share a history
description: One event can meet each request separately. When can a single run meet all of them, and when must the answer depend on context?
---

A light flashes twice in a four-step cycle. Can you see it on two successive steps? If the sequence is $1100$, yes. Can you see it twice, two steps apart? No change of starting point will do. With $1010$ the answers reverse. The number of flashes and the number of requests have stayed the same.

The crucial word is **one**. If every observation can choose its own starting point, both tasks become trivial. Asking for one common start ties the answers together. Below we derive two such constraints and identify what it takes for a source to act on them.

## The first incompatible outcomes {#outcome}

[T] Actica associates each object $x$ with an operation named by $\rho(x)$. A2 supplies an identity evaluation. A6 supplies an evaluation $A$ and a point where the names before and after are inequivalent. One can leave that point unchanged or obtain the displaced result. No single result can have both names. This proves incompatibility of two exact outcome requirements at one input.

There is a gap between an operation in the theory and a command available to the source. In the [counterexample](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOutcomeConflict.lean) operations are numbered by natural numbers. Only operation 1 moves the state, raising its level by one. Starting at zero, its iterates visit every level. The naming map skips exactly this operation.

$$
\rho(0)=0,\qquad \rho(j)=j+1\quad(j>0).
$$

All thirteen actic axioms, injectivity A5 and the matching reproduction certificate of Autogeny hold. Every finite sequence of internally named commands leaves every state unchanged. Having names for the identity and the particular moving operation would suffice to make the two outcomes available under A4. Injectivity alone does not supply them.

## One change, four readings {#comparison}

[T] Read the initial state and the results of three successive evaluations. Write zero when the name still equals the initial name and one when it differs. This defines a mathematical test. An implementation must be able to decide the comparisons it actually uses. Put the moving evaluation in any one of the three positions and use the identity elsewhere. Even if the change is permanent, we get $0111$, $0011$ and $0001$ on separate trials. No inverse action is needed.

Label the four readings $a,b,c,d$. A request $ac$ asks for different bits at those positions. All six individual requests can be met. Require one history to satisfy the whole list. Try replacing $ad$ by $bc$ while retaining the other requests.

| Before | After | Result |
| --- | --- | --- |
| $ac,ad$ | $ac,bc$ | Possible. Use $0111$ before and $0011$ after. |
| $ab,ac,ad$ | $ab,ac,bc$ | Impossible. If both $b,c$ differ from $a$, they agree. |

The difference between the rows is one retained request. Extra action words cannot make three binary values pairwise distinct. The conflict survives every enlargement of the available histories with the same readout. It is a property of this comparison protocol. Three unrestricted values could satisfy the triangle.

Even a controller permitted to decline some feasible replacements must change its response somewhere if it can replace the isolated request, can only replace or wait, and must keep a feasible list. Start with $ad$, add $ac$, then add $ab$. The first trial must move and the last must wait. At one of the two additions a single bit switches the decision. [Proof for arbitrary response policies](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaTraceComparison.lean) and [the control bit criterion](./first-bit#condition).

## What one autonomous action can do {#phase}

Now remove the freedom to choose a word. Repeat one map $F$ from $x$ and apply a fixed binary readout $b$. Suppose the readings repeat with period $n>0$. A request $Q$ selects offsets from one full turn. An unselected offset imposes no condition.

$$
s(t)=b(F^t x),\qquad
K(Q)\ \Longleftrightarrow\ \exists t\ge 0\ \forall i\in Q,\ s(t+i)=1.
$$

[T] [Search the first turn](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPhaseRequests.lean) in order. A successful search returns the earliest possible start. A refusal excludes **all** future starts. Removing requests preserves feasibility. If a single one occurs, every offset works in isolation. Each of these properties follows from the common history.

## An exact count {#count}

[T] Let $r$ be the number of ones in a turn. Two requests of equal size can have opposite answers **if and only if**

$$
2\le r\le n-2.
$$

Take all $r$ offsets occupied in one turn. Keep this request and form all requests obtained by moving one of its marks to a vacancy. There are $1+r(n-r)$ different requests. Each would need a whole turn matching it exactly, since every turn has just $r$ ones. The source offers at most $n$ starting phases. When both signs appear at least twice the excess is strictly positive.

$$
1+r(n-r)-n=(r-1)(n-r-1)>0.
$$

This [counting argument](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaTraceCount.lean) works even with repeated rows. Conversely, with at most one mark it suffices to align it to the requested position. With one vacancy, align it to any position left free. The constant readings are immediate. In all four boundary cases a request succeeds exactly when $|Q|\le r$. [Full classification](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPhaseCriterion.lean).

If requests can be moved along a connected graph, the same condition forces a pair of feasible requests differing at one outside position. The same attempted relocation can be realized by waiting in one case and can never be realized in the other. The choice of links is arbitrary subject to connectivity. [Proof on actual forward iterates](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPhaseControl.lean). The system need not have a separate register that stores a decision.

## What depends on the observer {#observer}

[T] Suppose the source itself first returns to its starting state after $n$ steps. With decidable state equality, a binary reading of least period $n$ that reveals unequal feasibility at fixed size exists exactly when $n\ge4$. For each such orbit compare two tests. The first recognizes the starting state alone. The second recognizes that state and its immediate successor. Both have least period $n$. Only the second reveals selective compatibility.

The first return ensures that all states before it are distinct. Recognizing any nonempty proper initial segment of them gives a block of ones followed by zeros. Any proposed shorter period would move a one across the boundary. This excludes an artefact of counting the same shorter signal several times. [The orbit proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPhaseOrigin.lean) also shows agreement of the realized actic and certified Autogeny histories at every step for an invariant of the source. The readout can vary along that history even though the invariant is conserved.

## When every pair passes {#experiment}

[P] Use the repeating sequence $1101000$, numbering from zero. Every one of the 21 pairs occurs at some common phase. Only 7 of the 35 triples do. Seven is the length of this example. The theorem applies to every positive period. Ask to move offset 3 to offset 2.

| Requested offsets | Earliest start | After the move | Earliest start |
| --- | --- | --- | --- |
| $0,3$ | $0$ | $0,2$ | $1$ |
| $0,1,3$ | $0$ | $0,1,2$ | Never |

Fix the readout, the period, the two lists and the allowed move before testing. Compare with a control that lets each offset choose its own phase. All four lists then succeed. To apply the refusal conclusion to observations, the period must be established independently. A finite trace alone cannot exclude a later change of law.

## Scope and verification {#checks}

The necessity concerns a source or controller that must honor requests on one history. It follows from requiring joint realization and retaining the other requests. The actic axioms alone leave open whether the source can issue, compare and revise such requests. [The general network argument](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaControlNetwork.lean) gives a necessary switch even with optional refusals when isolated transfers work and only the two endpoints may be exchanged.

The general proofs are in Lean. [Independent enumeration](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_trace_constraint.py) checks all 510 binary words of lengths 1 through 8 and compares the first phase or refusal of 87,380 requests with Lean. Verum checks [two logical implications](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TraceConstraint.vr) and [four finite models](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TraceConstraintControls.vr) with [independent types and failing mutations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/work_contracts.py).
