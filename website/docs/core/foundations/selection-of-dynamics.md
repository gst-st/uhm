---
title: Which dynamics can an observer select?
description: A common action law, its exact cost in a two-site experiment and three different geometries with identical outcome statistics.
---

# Which dynamics can an observer select?

Two labs record the same probabilities for every pair of settings. They even agree on which records a source can reliably carry forward. Can they infer how far apart the two probes are?

**Two yes-or-no comparisons can predict the answer.** Each asks whether a left command can be compensated to a prescribed accuracy. In the model below the ordinary tests give the same numbers in both labs. Apply both right-hand probes in sequence and repeat the sequence. In a fixed integer unit the only possible readings are **22, 24 and 26**. We can construct a working counter for each. The distinction is invisible in the original table, however accurately it is measured.

This calculation separates three meanings of selection. A rule can be independent of the system on which it runs. An observation can be independent of which resource the source uses. A response can be compatible with all the measured frequencies. Each requirement has different consequences.

## A single law across sources {#law}

[P] Use the [pure application language](./possible-futures#primitive) with a nonempty set of named inputs. An experiment specifies a carrier, a binary action and the values of those inputs. Every such action occurs in a closed part of an Actica source. We ask for a rule on **all** such parts, including the free one, in which applying two programs makes a new tree with those programs as its children.

1. Every output must be obtainable by some finite tree in that experiment. The tree may initially depend on the experiment.
2. Run two experiments together. Pair inputs by name and act componentwise. Each projection of the joint result must reproduce the corresponding separate result.

[T] These requirements are equivalent to evaluation of **one unique tree** everywhere. Pair any experiment with the free one. Every generated pair has the form $(t,\operatorname{eval}(t))$. The first result fixes $t$ before the second experiment is specified. Transport under changes of coordinates and substitution of equivalent records follow. Neither requirement is an axiom of Actica. In particular the free carrier is necessary for this proof.

[T] Replace single outputs by finite lists with integer multiplicities, ignoring order. Keep only the two marginal lists in condition 2. The same argument recovers one unique multiset of programs from the free experiment. All other lists are its images, and **every** such multiset works. A probability interpretation requires a nonzero total and a common mass unit. This is a classification of finite laws with a common denominator. It supplies no preferred weights.

For identical paired inputs, the generated pairs lie on the diagonal. Independent draws with two possible reports can disagree. The paired run therefore describes a shared choice. It cannot serve as an independent replication. Even a deterministic operation that returns the common value whenever all inputs agree must be a projection if it obeys both requirements on every carrier. Test it on a single free leaf. A composite tree cannot output a leaf.

[Uniformity](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaUniformRule.lean) · [Limits](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRuleLimits.lean) · [Integer laws](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRuleMass.lean)

**Finite exception.** Put $f(x)=xx$. On a finite carrier choose $f^n(x)$ where $n>0$ and $f^{2n}(x)=f^n(x)$. Such a meeting occurs within the length of any complete enumeration. The point is unique because any common multiple of two meeting times gives both answers. It commutes with products and action-preserving maps. A two-speed search implements it when equality is decidable. On chains with a saturating successor acting in the first slot it selects the endpoint. Any fixed tree falls short on a sufficiently long chain. The selected point can belong to a cycle of length greater than one. [Finite proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaFiniteRule.lean) · [Related work on implicit operations](https://arxiv.org/abs/1708.09681)

## Where do two regions come from? {#regions}

[P] Test a proposed operation $r(x,y)$ which keeps the left part of $x$ and the right part of $y$. Write $m$ for the original action. On an inhabited sector the exact test is

$$
\begin{aligned}
r(x,x)&=x,\\
r(r(a,b),r(c,d))&=r(a,d),\\
m(r(a,b),r(c,d))&=r(m(a,c),m(b,d)).
\end{aligned}
$$

[T] These equations hold exactly when two coordinates together distinguish states, accept every recombination and each predict their own result under $m$. Fix any reference $s$. The coordinates $r(x,s)$ and $r(s,x)$ suffice. A trivial coordinate is allowed. For genuine separation both must vary. This tests a proposed division, without deriving distance or providing the device that performs it.

In the [25-record sector](./possible-futures#joint) each slot is blank or carries one binary setting and one binary outcome. A proposed entry fills a blank slot and leaves a written slot intact. Two one-sided preparations combine in one action. From two conflicting complete records no application tree on those inputs can splice their entries. Its rightmost leaf always wins.

[T] Supply inputs to the two regions independently by setting and read each outcome only from its own region. The third equation then propagates through the entire tree. The common multiset of programs induces a list of pairs of local response functions. Hence the normalized CHSH score obeys $|S|\le 2$. Assuming unrestricted composition of this kind would eliminate the correlations we set out to explain.

[Coordinate theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRegionLaw.lean) · [From programs to CHSH](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRuleBell.lean)

## What can the observer retain? {#observer}

In Autogeny a reproduction certificate assigns a resource to each state and establishes a valid successor preserving organization. Write $x\to u$ for any such admissible step. With one certificate in hand and decidable state equality, every individual alternative extends to a full certificate by changing the resource at just that input.

[T] Begin with pairs the observer must identify. Close them under equivalence, substitution in both action slots and the rule

$$
x\sim y,\quad x\to u,\quad y\to v\quad\Longrightarrow\quad u\sim v.
$$

The result is the finest view with deterministic evolution for **every** resource choice. Required distinctions can be retained exactly when this closure merges none of them. Any certificate computes the same next class. The result survives arbitrary action trees followed by equally many reproduction steps. This is a worst-case prediction requirement. A statistical forecast or a reader with access to the resource may preserve more detail.

[P] Use the same 25 records as valid states. Organization records which slots are occupied and their settings. Allow all injective updates preserving this information and the action table. A certificate can choose a different such update at each state. This interface, the chosen organization and its connection to the binary action are explicit model inputs.

[T] Exactly 16 resource maps are possible. Each flips an outcome according to its own setting. This follows by first acting on partial records, then composing them. Every pair with equal settings and occupancy is connected by a resource. The finest deterministic view therefore has $3^2=9$ classes and its evolution is the identity. With a fixed resource two applications restore the full record. With a comparison reference the surrounding source can distinguish all 25 records. **A difference can be available now and impossible to predict robustly.** These are operational statements about access and memory. They do not label an experience or establish that a record feels like anything.

[Resource alternatives and quotient](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSelectionView.lean) · [Classification of changes](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRecordRule.lean) · [Autogeny source](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRecordObserver.lean)

## How much must composition fail? {#cost}

[P] Fill the two slots with settings $i,j\in\{0,1\}$ and zero outcomes. Use the same list of $D$ certificates at every setting pair. Read both resulting bits. A certificate counts as preserving composition if its full update $F$ satisfies $F(m(x,y))=m(F(x),F(y))$ for all inputs. Every resource does so. Choosing the resource as a function of the joint record can break the equality even when the resulting update is reversible.

Study the symmetric family of tables. In outcome order $00,01,10,11$ the masses are $(u,v,v,u)$ except at $i=j=1$, where the roles of $u,v$ are exchanged. Use integers $v>0$ and $u\ge 3v$. Then $D=2(u+v)$. The normalized correlation of two bits is the probability of agreement minus that of disagreement. Add the first three correlations and subtract the fourth to get $S$.

[T] The minimum number $b$ of certificates that break composition is exactly

$$
b=2(u-3v),\qquad S=\frac{4(u-v)}{u+v}=2(1+b/D).
$$

Even without injectivity of the whole update, composition forces its two answers to agree with the answers from the two partial inputs. Each such certificate contributes at most two to the unnormalized sum. The rest contribute at most four. To attain the bound, take the four choices of a single missed setting pair and their simultaneous sign reversals, repeated $v$ times. Use the remaining certificates in opposite pairs with outputs $(s,s\oplus ij)$, where $s$ is a fixed bit for each certificate. They realize every cell and reversing the same update undoes it. This construction reads the joint setting. It gives no mechanism for communicating between separated laboratories.

The numerical local fraction is known from [Bell decompositions](https://arxiv.org/abs/2105.09037) and [contextual fraction](https://arxiv.org/abs/1705.07918). Here the quantity is realized and minimized as failure to preserve a specific action, inside a single typed source. A minimum over explanations cannot identify which individual trials violated the equation.

[Lower bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSelectionCost.lean) · [Exact attainment with production certificates](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRecordTrial.lean)

## The geometry left by the probabilities {#interval}

[P] Add an independently calibrated [word response](./bell-limit#data). A word is a sequence of probe commands. The reading $q$ vanishes on the empty word, has a lower bound, admits calibrated erasers and has a mixed end response independent of the intervening word. Write $Q(w)=q(ww)-2q(w)$. Match the individual and joint repeated readings to each table as in the [response test](./bell-limit#bound). The two rows may use different instruments. Require the same mixed response $h=q(B_0B_1)-q(B_0)-q(B_1)$ for the two right probes in both rows.

[T] **Exact compatibility law.** In the integer unit a realization exists for a given $h$ if and only if

$$
\boxed{(D+b)^2+2D|h|\le 2D^2}.
$$

With $L=u+v$ and $K=u-v$ this says $2L^2-4K^2\ge L|h|$. In particular, common response is possible for some $h$ exactly when $2K^2\le L^2$. The normalized score then obeys $S^2\le 8$. The discrepancy between the two probes, measured by the squared response of the signed difference, is $2D-2h$. This is geometry in the space of actions. No propagation speed or spacetime dimension occurs in the proof.

* **Necessity.** Use repetitions and erasers to form $-2K A_i+L(B_0+(-1)^i B_1)$ in each row. Its repeated response is $2L(2L^2-4K^2+(-1)^i Lh)$. Both values must be nonnegative. This argument works for arbitrary command types.
* **Sufficiency.** Let the word accumulate four integer coordinates $(x,y,a,c)$, with the two left and two right commands as unit increments. Use the single counter

$$
q=L(x^2+y^2+a^2+c^2)+2K[x(a+c)+y(a-c)]+hac.
$$

Multiplying by $4L$ gives the sum of $4(Lx+K(a+c))^2$, $4(Ly+K(a-c))^2$ and the squares $(a\pm c)^2$ weighted respectively by $2L^2-4K^2\pm Lh$. The counter meets the response laws and all calibrations. Constructing it from the table proves existence. Counting that construction as a measurement would be circular. The related completion problem is studied in [the geometry of quantum correlators](https://arxiv.org/abs/1809.10886).

[Proof of both directions and the joint bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaResponseChoice.lean)

## What distinguishes the three geometries? {#gap}

[T] **The same actions from the same preparation can give all three.** Set $u=5,v=1$, so $D=12$ and $S=8/3$. The bound above permits the integers $h=-1,0,1$. In the [three realizations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaGeometrySelection.lean) even the transition functions coincide. They append commands in a source satisfying the thirteen object-level Actica clauses. Only the reading of an accumulated history varies. No rule using only those transitions and outcome tables can select the physical value.

There is an observable distinction. How nearly can the right commands cancel a left command? A minus sign means applying a verified eraser. In row $i$, form

$$
V_i=A_i-B_0,\qquad W_i=A_i-B_0-(-1)^i B_1.
$$

Use the same preparation for each fresh run. Ask just one question per row. **Does the repeated response of the doubled program equal the reference reading?** More explicitly, test $Q(W_iW_i)=Q(V_i)$. The reference is 8. The response law gives $Q(W_iW_i)=4Q(W_i)$.

| Row 0 matches | Row 1 matches | Minimum readings $(g_0,g_1)$ | Predicted $Q(B_0B_1)$ |
|---|---|---|---:|
| Yes | No | $(2,6)$ | 22 |
| No | No | $(4,4)$ | 24 |
| No | Yes | $(6,2)$ | 26 |
| Yes | Yes | Incompatible | — |

The decoder needs only equality within each row. Any injective recoding of the **computed** $Q$ preserves these bits. The integer unit and the calibration of the underlying experiment still matter. One binary answer cannot distinguish three possibilities. Two suffice in the worst case for this exact protocol.

**Why a longer program cannot do better.** Consider the least positive $Q$ among all programs generated within one row by concatenation and erasure, including repetitions. The [word laws](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaGeometryWords.lean) reduce each program to signed totals $xA_i-aB_0-(-1)^i bB_1$ in its mixed response against every continuation. All integer triples occur. With $t=(-1)^i h$,

$$
\begin{aligned}
Q &=12(x^2+a^2+b^2)-16x(a+b)+2tab,\\
6Q &=8(3x-2a-2b)^2+(4+3t)(a+b)^2+(36-3t)(a-b)^2.
\end{aligned}
$$

For $a\ne b$, the last two terms sum to at least 40 if $a+b\ne0$. Otherwise $|a-b|\ge2$. Both bounds beat the trial $6Q(W_i)\le36$. For $a=b$, the remaining expression is $8(3x-4a)^2+4(4+3t)a^2$. At $|a|\ge2$ the second term alone exceeds $6Q(W_i)=24+12t$. For $a=0$ the least positive reading is 12. At $|a|=1$ the first square is smallest exactly when $x=a$. Thus only the two opposite profiles $\pm(1,1,1)$ attain the [positive minimum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaGeometryFloor.lean). Different words may realize them.

[T] The [two minima](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaGeometryGap.lean) obey

$$
g_i=Q(W_i)=4+2(-1)^i h,\qquad g_0+g_1=8,\qquad g_0-g_1=4h.
$$

This also locates the blind spot exactly. For fixed row calibration and the same profile the difference of two readings is $2(-1)^i ab(h-h')$. No number of programs with $ab=0$ can discriminate the completions. A single exact numerical reading with $ab\ne0$ separates them. The two equality tests use this mixed information while withholding the right-only program. They test the consistency of the response law.

## When can symmetry predict the middle geometry? {#reflection}

[P] Now require both rows on one instrument. Exchange $A_0,A_1$, fix $B_0$ and exchange $B_1$ with its eraser. Use these five commands with the same preparation. Two histories represent the same observable state when every future command word gives the same reading, including the empty continuation.

[T] The following are [equivalent](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaGeometrySymmetry.lean) in this experiment.

* The two minima agree.
* $h=0$.
* There is a unique symmetry of reachable observable states that fixes the preparation, transports each step to its exchanged step and preserves $Q$.

Indeed, the exchange sends the mixed response of the two right commands to its negative. Conversely, at zero all pair responses are invariant, including the unspecified left-left term by symmetry. Additivity then gives invariance on every word. In Autogeny the only possible symmetry sends the class of a history to the class of its exchanged word. It is well defined because every continuation can itself be exchanged.

An independently established symmetry of the apparatus preserving the preparation and reading therefore predicts **24** before the comparison. A symmetry of the table alone does not. To lift the observed symmetry to reachable internal states, histories ending at the same internal state must still end together after exchange. With an explicit reaching word for each state, this is sufficient too. The general proofs are in `MathFoundations.Autogeny.ActionReflection.classification` and `Diakrisis.ActicaSymmetry.liftCriterion`.

## A test that the original table cannot pass or fail {#experiment}

[P] Use $u=5,v=1$. Then $D=12$, $S=8/3$ and precisely four exceptions are necessary and sufficient. The individual repeated responses are 12. The joint ones are 40, 40, 40 and 8. Record both comparison bits and their prediction first. Then measure the withheld program $Q(B_0B_1)=2D+2h$ separately after each left preparation.

| $h$ | $Q(B_0B_1)$ | $Q(B_0-B_1)$ |
|---:|---:|---:|
| $-1$ | 22 | 26 |
| $0$ | 24 | 24 |
| $1$ | 26 | 22 |

Fix the unit, pairs, erasers, preparation, loss policy and measurement uncertainty before examining this program. Disagreement across rows rules out a common response. A shared value of 28 in this unit violates the interval. With finer units the grid changes. In noisy data compare uncertainty regions for all inputs jointly. These are exact model predictions, not a significance test on a sample of twelve. For $u=7,v=1$ the same source realizes $S=3$, yet no common calibrated instrument exists.

[T] The [executable check](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/RecordChoice.lean) exercises the production calls, all 625 state pairs, 16 transformations, 15 panels and the three counters. [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ActionSelection.vr) checks the structural implications for generated pairs, coordinate composition, transport and successor records. Lean also checks the concrete sources, optimal count and integer response interval.

**What remains open.** The axioms permit competing selectors. Neither the realized frequencies nor the existence of a common instrument follow from admitting the actions. Deriving the physical choice would require a prediction of both from a preparation independently of the observed table. The same logical gap separates accessible records from the [observer's experience](/docs/consciousness/overview#orientation).
