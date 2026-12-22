---
title: Which sources can keep discovering?
description: A sharp finite test for indefinite inquiry, a counterexample to choosing the fastest result, and the distinction between available and actual control.
---

The first probe separates an empty container from every nonempty one. It also breaks the connection. Every later reading is correct. Nothing else can ever be learned through that connection.

A second instrument uses the same sensor. Its first action prepares the contact. It reads nothing new on that step. It can go on to separate any two finite supplies.

What makes the difference is **what the source can still do after a discovery**. There is an exact finite test when a finite set of observable modes captures all the relevant constraints.

## What counts as discovery {#record}

[P] Fix a family $W$ of possible preparations. At step $i$, compare them by the answer $r_i(w)$ that the current record can give. Here answers have decidable equality. A record may include an entire profile of answers to the [agreed questions](./registration-and-growth#decision). Keep the same alternatives and the same comparison rule throughout. If a reply reveals information, include it in the record.

$$
E_i=\{(u,v)\in W^2:r_i(u)=r_i(v)\},\qquad
K_i:\ E_{i+1}\subseteq E_i,\qquad
D_i:\ E_i\setminus E_{i+1}\ne\varnothing .
$$

$K_i$ says every old distinction survives. $D_i$ says at least one pair has just become distinguishable. On a step with both properties the partition strictly refines. Count **one step**, however many pairs it separates. A sliding window that loses the first address and adds two at the end may increase the number of answers while failing $K_i$.

[T] Assume $K_i$ at every step. Each split lets us extend **any finite list** of pairwise separated preparations by one. Indeed, if both new codes of a split pair were already represented, their representatives would have agreed before the split. Two different entries of the old list cannot have agreed. At least one of the two preparations can therefore be added. All later records distinguish this enlarged list.

[T] If each stage has only finitely many possible answers, recurring splits are equivalent to unbounded distinguishability. For the reverse implication, start at any stage with at most $b$ answers. Take a stage separating $b+1$ preparations. It must be later, and some pair must have separated in between. Finiteness only at the start is insufficient. A single step from a constant reading to an exact reading of an arbitrary natural number can exhaust every distinction at once.

## The selection law {#law}

[P] There are $N\ge1$ public modes. Each has a finite menu of commands. A command faces a finite set of possible next modes. A missing command or an empty reply set is a failure. The controller may remember its entire past. It must choose **before** the next reply. Every listed reply must be possible after each compatible history. Every possible reply must be listed.

The record can be arbitrarily large. Only the menu, possible replies and truth of $K,D$ must descend to this finite description. For each transition prove both labels from the record update on every reachable realization. When two histories with the same visible mode admit different futures, refine the mode or establish only the direction justified by the approximation.

[T] Under this contract the following tests select exactly the same starting modes.

| Test | Requirement against every possible sequence of replies |
|---|---|
| Continued inquiry | Some policy preserves the record and splits again after every time. |
| Finite demand | Some policy safely forces $N$ splits. Each branch may stop at its own time. Nothing is required after that. |
| Fixed horizon | Some policy is safe for $N^2$ steps and forces at least $N$ splits by then. |
| Observable control | A single rule using the current mode alone preserves the record forever and forces a split in every block of $N$ steps. |

For the last rule, after any time $i$ the deadline for adding $k$ preparations to an already separated list is $i+kN$. The added witnesses may depend on replies. The deadline is common. A single record with many more answers need not certify several successive opportunities to learn.

## How to compute it {#derivation}

Let $B(x,a)$ be the possible replies to command $a$ at $x$. For sets $Z,Y$ of modes, compute one step using the labels of edge $(x,a,u)$.

$$
\begin{aligned}
x\in F(Z,Y)\quad\Longleftrightarrow\quad &\exists a\in A(x)\quad B(x,a)\ne\varnothing\\
&{}\land\ \forall u\in B(x,a)\quad
 K\land(D\Rightarrow u\in Z)\land(\neg D\Rightarrow u\in Y).
\end{aligned}
$$

$$
Y_0(Z)=\varnothing,\quad Y_{j+1}(Z)=F(Z,Y_j(Z)),\qquad
Z_0=X,\quad Z_{r+1}=Y_N(Z_r),\quad S=Z_N.
$$

[T] The inner sets increase. They allow waiting only by consuming one unit of a finite time allowance. The outer sets decrease. They require that the first split lead back to a mode meeting the previous demand. Both iterations stabilize within $N$ changes.

**Inside $S$.** At each mode take a command witnessing its first entry into $Y_j(S)$. A quiet reply strictly decreases $j$. A split returns to $S$. This supplies the rule and the deadline.

**Outside $S$.** Assign each excluded mode its first removal round $r$, between $1$ and $N$. For every live permitted command there is a reply that either loses an old distinction or stays outside with a nonincreasing round number. A split strictly lowers that number. Otherwise the command would witness membership in the very round that excluded the mode. Thus on a safe prefix the adversary keeps

$$
r(x_t)+\sum_{i<t}\mathbf{1}_{D_i}\ \le\ r(x_0)\ \le N.
$$

Since the remaining rank is positive, even a history-dependent controller cannot guarantee $N$ splits. This proves the finite criterion without assuming the existence of an infinite successful policy.

The recurring objective is a [Büchi game](https://arxiv.org/abs/1109.5018). Here the marks are changes of observational equivalence, and the size bound counts public modes before expanding commands into separate vertices.

## Why both numbers are sharp {#sharp}

[T] Start a counter at $N-1$. In the first device every decrement splits and zero is absorbing. All old answers survive. It passes a demand for $N-1$ splits and fails the next one. In the second, decrements are quiet. Only the step from zero back to $N-1$ splits. The $N$-th split first occurs on step $N^2$. This is a sharp time for counting those events, not a lower bound on the running time of a decision algorithm.

Both devices have a causal record. After $d$ splits the response to preparation $w\in\mathbb N$ is $\min(d,w)$. The next split separates $d$ and $d+1$. The finite counter controls the timing. A separate growing record carries the distinctions.

## When the source acts on itself {#source}

[P] A probe transfers one unit of the remaining supply into the register if possible. It consumes the prepared contact even when the supply is empty. A probe without preparation permanently disconnects the input. Preparation cannot repair a disconnected contact. The mechanism sees the contact phase alone.

[T] These transitions are realized in the thirteen-condition Actica signature with an injective action address map. After preparation the current state acts on itself. A single internal connection determines whether the phase controls the next action. With the connection the source prepares, probes and repeats. Without it the probe fires on every step. After $i$ actions the two answers are

$$
r_i^{+}(w)=\min(\lfloor i/2\rfloor,w),\qquad
r_i^{-}(w)=\min(i,1,w).
$$

Both preserve every previous distinction. The second separates zero from one sooner. Only the first can distinguish one from two. For any **fixed** finite supply even the first reading eventually stops changing. Growth concerns resolution across preparations, not endless surprise within one trajectory.

Quantifiers matter here. An arbitrarily long legal route may depend on the initial hidden state. A controller without that knowledge needs one strategy whose next command depends only on the reports received. For a fixed depth and a finite binary menu this is the [decision problem](/docs/core/foundations/operational-processes#decision-margin).

## What actually persists {#actual}

[T] With a prescribed trajectory there is no freedom to replace the controller. Suppose each mode either recurs arbitrarily late or disappears after a finite time. Suppose also that every enabled edge from each recurring mode occurs arbitrarily late. Then the recurring modes form a closed communicating class. Continued inquiry along this trajectory is equivalent to three conditions together.

1. There is no loss before entry into the recurrent part.
2. Every enabled edge in that part preserves distinctions.
3. At least one such edge splits.

The second hypothesis is strong edge fairness. Two fair runs can enter different classes from a once-visited fork. Merely having a productive edge also allows a trajectory that never takes it. If a deterministic internal driver has at most $M$ phases and its phase fixes both the current labelled transition and next phase, check the first $M-1$ transitions for safety and the next $M$ for safety and at least one split. A phase need not fix the entire accumulated record. This test works without assuming fairness.

[T] **With hidden phase the $2M-1$ bound is sharp.** For $M\ge2$, compare two drivers starting at phase zero. One cycles through $0,\ldots,M-1$. The other stops advancing at $M-1$. Both emit a split exactly when leaving phase $M-2$. Their first $2M-2$ public edges agree, including one split. On edge $2M-1$ only the cycling source splits again. With $M=1$ a permanently quiet and a permanently productive source already differ on the first edge. This lower bound is for observing edge labels without the transition table or the hidden phase.

[Autonomous control](./autonomous-inquiry#boundary) can sustain inquiry. The [criterion for predominance](./inquiry-and-reproduction#criterion) connects new distinctions to the number of descendants. It requires a contact that turns an action into a copy inheriting the response rule, and a check of the contact deadlines.

[Experimental test](../../reference/falsifiability#inquiry-selection) · [Proofs and controls](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#selection-and-inquiry)
