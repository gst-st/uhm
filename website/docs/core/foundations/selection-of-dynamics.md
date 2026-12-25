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

## How can symmetric dynamics give an oriented result? {#origins}

Imagine two identical receivers. A connection becomes available, and either receiver can take it. Exchanging the two names leaves the available interactions unchanged. Once the connection has been taken, repeating the exchange may change the next reading. A second connection can either cancel the imbalance or increase it.

[T] **Where the choice enters.** For a deterministic update $D$ commuting with an exchange $J$, the condition $Js=s$ implies $JD^ns=D^ns$ at every finite step. For a relation with two possible successors the exchange can interchange the successors. A rule selecting just one of two exchanged, distinct successors at a fixed state cannot itself commute with the exchange. This locates the missing physical information. Permitting both outcomes assigns neither a winner nor a probability.

**Actica.** Start with the endpoints of histories. Take all reversible renamings of commands that preserve readings and preserve and reflect equality of endpoints. These renamings form a group. After a history $u$, an old renaming $\sigma$ survives exactly when the states reached by $u$ and $\sigma u$ have the same profile. Compare both readings and coincidences of endpoints for every continuation. The states themselves can differ. This is the microscopic test in `Diakrisis.ActicaSymmetry.survives`.

**Autogeny.** At the level of observable states the test is shorter. Write $F(w)$ for the reading after a word. For an initially invariant involution,

$$
F(u\,\sigma v)=F((\sigma u)v).
$$

Thus a continuation distinguishing the two preparations is exactly a witness against exchange symmetry after $u$. For two copies of an arbitrary local update $f$, apply the same rule with roles exchanged,

$$
D_a(x,y)=(f(a,x,y),f(\sigma a,y,x)).
$$

Exchanging components now transports every step. A symmetric reader gives an invariant experiment on the diagonal. This construction requires the stated wiring and simultaneous access to the old pair. It makes no symmetry assumption on an individual cell.

[T] **Which internal choices can be forgotten?** Suppose the preparation relation is well founded in the direction of descent, and each state comes with either a stop certificate or an enabled step. All terminal results have the same observable future exactly when at every reachable fork the two successors have *some* completions with the same observable future. Induct down the relation. In each successor every completion agrees with the selected one, so the two selected completions link any two outcomes. If preparation starts on the diagonal and the exchange preserves the relation, this criterion forces symmetry in every terminal experiment. It is sufficient for symmetry. Different symmetric terminal states can still have different readings. See `MathFoundations.Autogeny.ActionDynamics.forkCriterion` and `settle`.

## A fixed instrument with competing connections {#contacts}

[P] Begin with $b\ge0$ local links on each side. Each positive integer weight $g_j$ in a finite list represents an indivisible connection. Each may independently go to either side, once. Both assignments are allowed after every prefix. If the resulting loads are $n_+,n_-$, put

$$
G=\sum_j g_j,\qquad N=n_++n_-=2b+G,\qquad d=n_+-n_-=\sum_j\epsilon_jg_j,\quad \epsilon_j\in\{-1,1\}.
$$

[Preparation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactBalance.lean) and [probing](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactSource.lean) use the same binary application. The first probe freezes the allocation. The possible resolutions are internal events of the model. Replaying one resolution does not explain why that event occurred.

[P] Each cell starts with two zero registers. For an input $(x,y,a,e)$ the first adds $mx+k(a+e)$ and $a+e$ to its registers. The second uses the same update with $(y,x,a,-e)$. The reader adds the squared first register and the squared second register weighted by local load, over both cells. With integer gains $m,k$, the [raw reading](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactMeter.lean) for any word, using its coordinate totals, is

$$
R=(mx+k(a+e))^2+(my+k(a-e))^2+n_+(a+e)^2+n_-(a-e)^2.
$$

[T] Exchange symmetry holds **exactly at equal load**. For opposite allocations the difference is $4dae$. A single right input is blind to the imbalance. Acting with both reveals it. This is a mechanism with a fixed reader. Its quadratic form is a premise about the instrument.

Let $c>0$ be the integer unit. The raw repeat readings on $A_0,B_0,A_0B_0$ must be $12c,12c,40c$. [Expansion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactCalibration.lean) makes these equivalent to

$$
m^2=6c,\qquad 2k^2+N=6c,\qquad mk=4c.
$$

They force $3N=2c$. The held-out repeat reading in raw units is $24c+4d$. All words have an integral reading $R/c$ exactly when $c\mid 2d$. In that case the mixed coefficient in the preceding experiment is derived as $h=2d/c$.

### How many independent decisions survive? {#rigidity}

[T] Require the same unit on **every** allowed path. Align all connections on one side, then reverse each one separately. The necessary and sufficient [conditions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRouteGrid.lean) are

$$
c\mid 2G,\qquad c\mid 4g_j\quad\text{for every }j.
$$

Any other assignment subtracts a sum of these multiples from $2G$. Each positive weight satisfies $4g_j\ge c$. If there are $r$ independent choices, then $rc\le4G$. Here $G\le N=2c/3$. For a nonempty list, integrality forces $2G=c$, so there are at most two choices. In the two-choice case both weights are forced to be equal.

| Independent weights | Possible $Q(B_0B_1)$ | Effect of resolving the competition |
|---|---|---|
| Empty | 24 | Symmetry remains |
| $c/2$ | 22, 26 | Either resolution breaks it |
| $c/4,c/4$ | 22, 24, 26 | Opposite assignments restore it |

For nonempty competition $c=12b$. Since $m^2=72b$ and 72 lies between consecutive squares, $c\ge24$. [The bound is attained](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactSpectrum.lean) at $m=12,k=8,c=24,b=2$. This minimum is specific to these integer registers and calibration.

**A distinguishing intervention.** At that scale split the weights $(6,6)$ into $(3,3,6)$. Keep the original meter and all paths. The three calibration readings are unchanged. The [new outcomes](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactSymmetry.lean) include 23 and 25. For 25 the single raw reading of the right pair is $300/24=12.5$ in the declared unit. Rounding it would destroy the test. The [all-path check](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/ContactDynamics.lean) exercises the two equality comparisons and the independent mixed reading. [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ActionSymmetryOrigin.vr) verifies the structural transport of words, paired runs and witnesses. [Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactSelection.lean) checks the numerical classification. These are model predictions. The existence of independently routable physical links is an experimental question.

## How does one branch occur? {#branch}

Two lights flash equally often. Does the instrument toss a coin at each step? We can test that idea with the same meter and two equal connections. Start with the fate of one connection.

**Actica.** Ask two mirror questions and record the answers as a pair. If exchange leaves the entire available record unchanged, a deterministic choice that reverses under exchange is impossible. Otherwise, use the first unequal pair in a predetermined order of tests. This criterion is exact for the specified access. A test for coincident endpoints of two histories is usable only if the source can compare them. Our [implementation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/BranchInterface.lean) needs just two successive readings without a reset.

**Source mechanism.** Two ports hold stocks $L,R$ and share a store of $Z$ units. All three numbers are nonnegative integers. Each port asks whether its own stock exceeds the other. The port with the surplus gets the connection. At equality neither acts, even with a full store. Record that outcome too.

Each internal tick moves one surplus unit into the store. When the surplus runs out, the entire store, including the last unit, passes to the other side. No external instruction names a winner. [Self-application](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBranchExecution.lean) applies the comparison to the next available connection. The same operator then acts on the updated preparation. The comparison, transfer rule and availability of the connection are explicit premises of this realization.

[T] The [transition](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBranchDriver.lean) preserves $L+R+Z$ and $\min(L,R)$. For any unequal preparation put

$$
H=|L-R|+Z.
$$

After $H$ ticks the ports have exchanged roles. Another half turn restores the entire state. This holds even with a partially filled store. The internal difference determines the first grant. The rule leaves open how a perfectly symmetric world could first acquire such a difference.

### When does frequency determine a unique probability? {#branch-law}

**Autogeny.** Let $D$ be the internal step, $E$ a testable event and $C_E(i,n)$ its count over $n$ consecutive ticks starting at position $i$. Given a return $D^p x=x$, $p>0$, shifting a full window by one tick replaces the outgoing event by an identical one. Every window of length $p$ therefore contains $C_E(0,p)$ hits. The incomplete remainder gives, for $n>0$,

$$
\left|\frac{C_E(i,n)}{n}-\frac{C_E(0,p)}p\right|\le\frac pn.
$$

[T] For any additive average $\Lambda$ invariant under a single step and supported on the reachable orbit, summing the shifted indicators gives

$$
p\,\Lambda(1_E)=C_E(0,p)\,\Lambda(1).
$$

Under the usual normalization $\Lambda(1)=1$ this determines the unique stationary probability on that orbit. It equals the limiting frequency. No initial distribution of phases was specified. For the frequency of a single instrument, a return of its entire observable future suffices, even if microscopic states never recur. A mixture of different orbits also requires their weights.

[T] **What symmetry determines.** Suppose exchange commutes with the step, complements the output and is reached on the same returning orbit. The joint probabilities at two times separated by a fixed delay take the form

$$
\frac{1}{2(A+B)}
\begin{pmatrix} A&B\\ B&A \end{pmatrix},
\qquad A,B\in\mathbb N,\quad A+B>0.
$$

Rows denote the first choice, columns the second. Exchange pairs opposite histories. It leaves $B$ free. The [classification is sharp](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBranchClass.lean). This device realizes every such table at $H=A+B$ with delay $r=B$. This is a statement about possibilities. A prediction requires both quantities in advance.

### Two choices and a third test {#branch-test}

Take the two equal connections and keep all calibration conditions of the preceding experiment. Separate the assignments by $0\le r\le H$ ticks. In each half turn the first $H-r$ starting positions give the same side twice. The last $r$ give a switch. The [count](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBranchCounts.lean) covers every phase. The original meter [then gives](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBranchLaw.lean)

$$
P(22)=P(26)=\frac{H-r}{2H},\qquad P(24)=\frac rH.
$$

For a one-tick delay, $H=2$ gives $26,24,22,24$ over one turn, while $H=3$ gives $26,26,24,22,22,24$ up to cyclic shift. Both devices have the same set of readings and the same single-port frequencies. The middle reading occurs at different rates.

[T] Adjacent choices are independent exactly when $2r=H$. Yet **the third choice is always opposite to the first**. Read the side a third time at the same spacing in the event log. The calibration still uses only two connections. With three independent fair choices the two outer readings would differ half the time.

**Sampling protocol.** Compare all overlapping pairs in a continuous log if observation leaves the source undisturbed. A [serial protocol](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBranchSampling.lean) restores only the contact plan. Two self-applications take $2r$ ticks. Allow the source to advance another $2H-2r+1$ ticks. Each trial now starts one phase later and all counts match the sliding windows. Drop the last tick and every trial samples the very same phase.

### What survives without periodicity? {#branch-flux}

[T] Suppose a stock $V$ loses $a$ units on one outcome and recovers $b$ on the other, with $a+b>0$. In any window with $C$ spending events,

$$
(a+b)C=nb+V_i-V_{i+n}.
$$

This gives an [exact criterion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBranchFlux.lean). The frequency converges to $b/(a+b)$ uniformly over starting positions if and only if $\sup_i |V_{i+n}-V_i|/n\to0$. A bounded stock suffices. A store growing by a unit per tick can satisfy the local balance law with no spending events at all.

In this device $V=Z$ during a left surplus and $V=R-L$ during a right surplus. A right choice decreases it by one, a left choice increases it by one. Thus $|2C-n|\le H$ in every window. This bound does not require counting cycles.

[Testing the hypothesis](/docs/reference/falsifiability#branch-sampling) requires independent measurements of stocks and sampling times. [Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/BranchDynamics.lean) checks transitions and numerical predictions. [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ActionBranchLaw.vr) checks choice transport, window shifts and symmetry of counts. Neither the Born rule nor the probability of the first event follows here from the mere possibility of action.

## Can an active source fail to generate a first difference? {#first-difference}

[T] Yes, even with all thirteen Actica conditions in force. Fix one repeatable input $a$ and allow every finite composition of $x\star y$, with no other input. A result different from $a$ is possible exactly when $a\star a\ne a$. If this fails, a structural induction collapses both subexpressions of every application to $a$. If it holds, the shortest application suffices. A-6 concerns a change somewhere under an activation. It does not assign that change to the diagonal of the available input.

**One source, two starts.** In the [same realized sector](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/BranchInterface.lean) take $x\star y=x\land\neg y$. Both commands are active and change the test input $1$. Starting with $0$ produces only $0$. Starting with $1$ produces $0$ at once. The same question, “does command $0$ leave this object fixed?”, distinguishes input and result. The full source also has other activations. The restriction concerns the means available to this experiment.

**Visibility.** A sensor can miss the first change. Suppose a composite experiment eventually gives a different reading. Descend into its tree, replacing one application by the original input at a time. Some such replacement changes the answer. Equivalently, a common continuation distinguishes $a$ from $a\star a$. Its length is less than the height of the original expression with leaves at height zero. Preparing the side inputs still costs work. If a symmetry fixes $a$ and respects application, it fixes every result. Distinguishing input from result still leaves the physical placement of these roles on two symmetric ports undetermined.

### What forces a transfer law? {#transfer-origin}

[T] Label each available transition $u\to v$ by an independently measured signed discrepancy $d$. Allow concatenation and repetition, add discrepancies, and give routes from a base to every vertex and back. **A single bound on the discrepancy of all returns is equivalent to a potential** $V(v)+d=V(u)$. A nonzero loop could be repeated beyond any bound. Close a route through the edge and a reference route to $v$ with the same return. Subtracting the two zero balances fixes the potential difference. Two closures per edge suffice. Without a return, parallel edges of costs $0,1$ already defeat the inference.

On a periodic record with event cost $a$ and recovery $b$ on a miss, the least nonnegative reserve is the greatest prefix deficit over one lap, including the empty prefix. If $H_j$ counts hits and $p$ is the return length, it is $\max_{0\le j\le p}((a+b)H_j-jb)$. Changing the starting phase gives the register at each subsequent step. This [reconstruction](https://github.com/old8man/math-foundations/blob/main/lean4-mf-kernel/MathFoundations/Autogeny/ActionTransfer.lean) also works backwards from a measured ratio. In that use it cannot predict that ratio. A predictive test needs an independent physical calibration of costs. The [two-output experiment](/docs/physics/quantum-mechanics/measurement#born-transfer) supplies one.

### Can one comparison generate a mixer? {#contact-origin}

**[P]** Supply a blank $0$ and one action $D$. Either input may hold the current register. Side preparations can be reproduced, wires retained and outputs fed back. Two results count as equal if **every** subsequent word of comparisons gives the same readings. The [Actica realization and Autogeny test](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOneContact.lean) use precisely these commands. Assume three observable laws.

$$
D(x,0)=x,\quad D(x,x)=0,\quad
D(D(a,b),D(c,d))=D(D(a,c),D(b,d)).
$$

The last test compares rows first or columns first. On two states each test can fail alone. With blank zero the constant zero map fails the first, the first projection fails the second and $x\land\neg y$ fails the third.

**[T]** Set $Nx=D(0,x)$. The array $(x,x;0,x)$ gives $N(Nx)=x$. Define $x+y=D(x,Ny)$. The same interchange passes to this operation. Its two-sided unit lets us interchange the middle inputs with blanks to get commutativity and associativity. Also $x+Nx=0$. Thus the [observable classes](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactObservation.lean) form an abelian group and $D(x,y)=x-y$. Conversely every abelian group passes. Presenting groups by subtraction has [classical precedents](https://ftp.mcs.anl.gov/pub/tech_reports/reports/P617.pdf). Here the point is to identify the experiments and prove that adding the compiled operations gives no extra distinguishing power.

With two retained registers, read $M(x,y)=(x+y,x-y)$. To turn a pair, replace the first register by its difference with the second, add the new first to the second, then repeat the first instruction. This produces $J(x,y)=(-y,x)$. [Two passes](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactAlgebra.lean) give $M^2(x,y)=(2x,2y)$. Hence the mixer is invertible exactly when doubling is bijective. Even $J^4=1$ allows $J^2=1$ on binary signals.

**Limit of necessity.** In [models of the same thirteen conditions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPhaseFreedom.lean), reversible local commands preserve a single occupied channel under every word. Even a refusal test separates all reachable results from the split output. One model lacks a quarter turn, a second implements it invisibly, a third exposes it by a reflection while keeping the total reading. The base laws therefore do not supply the comparator or identify phase blindness with conservation. [What forces a particular meter to be invariant?](/docs/physics/quantum-mechanics/measurement#phase-origin)

### When does order disappear? {#delay-origin}

**[T]** For a blank-preserving comparison with a dark diagonal, row–column interchange is equivalent to **two independent tests**.

$$
D(D(x,t),D(y,t))=D(x,y),\qquad D(D(x,y),t)=D(D(x,t),y).
$$

The first removes a shared reference. The second exchanges two successive references. Compare both answers of the four-input experiment with its last input. Removal reduces the result to the second test. The extra comparison can be undone using the reflected reference. Right division of the six symmetries of a triangle passes removal and fails exchange. The Boolean action $x\land\neg y$ passes exchange and fails removal. [Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOrderTest.lean) · [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ActionOrderBudget.vr)

**[P] A construction with one clock.** Repeat the same autonomous program $T$ from the same preparation $o$. Keep two tracks. A signal $(a,b)$ consists of two forward words. To compare two signals, cross the reference leads and concatenate the words on each track. A probe delays the tracks independently and tests whether the resulting states coincide. It never reads the program lengths.

$$
D((a,b),(c,d))=(a+d,b+c).
$$

**[T]** On these tracks both orders give identical words. All letters are copies of one action. No interchange of different actions is required. Against a blank the word is unchanged. Self-comparison adds the same delay to both tracks. It agrees with the blank under **every subsequent comparison** exactly when

$$
T^{i+1}o=T^{j+1}o\ \Longrightarrow\ T^io=T^jo.
$$

One direction follows by cancelling a common delay, including after further crossed connections. For the other, compare a one-tick signal with itself and probe with delays $i,j$. A newly merged pair distinguishes the result from the blank. Waiting until the tracks eventually agree removes this obstruction but can erase transient distinctions. No finite stopping rule for that alternative is assumed. [Proof on the Actica commands and Autogeny observations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaDelayPair.lean)

A two-state alternation passes this test. It cannot support the exact nonzero calibration at all amplitudes. [Such a meter exists mathematically](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaDelayScale.lean) exactly when the orbit never repeats. Equal endpoints would identify two different pulse counts. Conversely, on a free orbit the coincidence tests recover the signed delay, so the squared reading is well defined on observable classes. This existence proof gives no reason to choose that particular reading. The [resource test](../../physics/quantum-mechanics/measurement#reset-origin) addresses the choice.

### Which differences survive every local action? {#frame-origin}

A lamp can go dark while the source retains a difference that a later command will reveal. Write $x\sim y$ when **every** declared test after **every** finite word answers alike. Autogeny gives forward propagation of this equivalence. The converse can fail. In [a realization of all thirteen Actica conditions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaFrameWitness.lean), a refusal test distinguishes two inputs and a single overwrite makes them identical.

**[T]** For a finite deterministic system with complete lists of states, commands and binary tests, [one can construct a single preparation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPersistentFrame.lean) $p$ with the following property for every continuation $u$. Words are written in execution order.

$$
x p u\sim y p u \quad\Longrightarrow\quad x p\sim y p .
$$

Start with the empty word. Visit each original pair once. At its current images search for a common continuation making all their future answers equal. Append it if found. The pair then stays equivalent. If the search exhausts all possibilities, no later extension can make this pair merge. The search runs on a description of the system. The resulting word is the same for every unknown input.

The surviving classes inject into the classes after **any** preparation $v$ by $[x p]\mapsto[x p v]$. Thus the residual capacity is independent of scan order, even when the surviving labels differ. This is the [minimum rank construction for automata](https://arxiv.org/pdf/1704.08233#page=13) applied to observable futures. At least two classes survive exactly if some original pair has no merging word. A two-bit example keeps the first bit and allows the second to be cleared or replaced by a copy of the first.

**Physical boundary.** A command followed by the same preparation $p$ acts injectively on these classes. This supplies the [local register law](../../physics/quantum-mechanics/measurement#reset-origin) when the command is selected by the other registers. The preparation can itself destroy information, cost resources and leave just one class. A finite register alone cannot supply the nonrepeating clock required for calibration at every amplitude. The remaining physical problem is to identify the available controls and show why they protect a nontrivial distinction.

### Why can more control destroy memory? {#control-boundary}

Call a pair protected if no common sequence of commands makes its two states equivalent. Suppose one can route any ordered pair of distinct states to any other such pair with a **single word for both inputs**. The word may depend on the pairs. Being able to move each point separately does not suffice.

**[T]** Under this routing condition and decidable state equality, [a protected pair exists exactly when](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaControlBoundary.lean) at least one distinction is observable and every command is injective. This equivalence does not require a finite system.

* Route a protected pair to any distinct pair. If a subsequent command merged it, the concatenation would also merge the original pair.
* Conversely, injective commands leave two different states after any word. Route these states back to an observable pair. The original difference can still be read.

Selective exchanges on a connected graph suffice for this routing. They also make the [capacity bound attainable](../../physics/quantum-mechanics/measurement#heat-origin). Add **one** command merging two states to this repertoire. In a finite system a single preparation can now extinguish every observable distinction. Restricting access can therefore protect memory while making fewer records writable. The distinction between clearing a port and erasing the full state matters here. A transfer into a reservoir can clear the port while preserving the joint state distinctions.

## Which dynamics sustain their own activity? {#endogenous-selection}

A long run can be powered by a large initial stock. To distinguish a passing reserve from a recurrent mode, let the source itself supply both arguments of each action. Start at $x_0$ and record a finite list of nonnegative integer stocks.

$$
x_{n+1}=A(x_n,x_n),\qquad s_n=r(x_n)\in\mathbb N^d .
$$

**[P] Scope of the test.** Self-application is the deployment rule for this experiment. No outside scheduler picks the next action. Every configuration has a successor. A halt can be recorded as a fixed point. A change means a change of the declared readings. Two conditions matter.

1. Equal readings must predict equal next readings. This is equivalent to agreement on all future readings under repeated self-application. Include the controller phase if it matters. A hidden countdown can invalidate the test.
2. A later stock that is at least as large in every coordinate must agree with the earlier one. One way to derive this is a scalar account that strictly increases on strictly comparable stocks and never increases along a step. [Checking actual transfers](./law-selection#reproduction) gives such an account in a closed system of commensurate units.

**[T] Selection by continuation.** Scan the actual history until an earlier stock is covered component by component. No period or upper bound on stocks is given to the [search](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaStockOrder.lean). Termination follows from [Dickson's lemma](https://wikimpri.dptinfo.ens-paris-saclay.fr/lib/exe/fetch.php?media=cours%3Aupload%3Afinal.pdf#page=12). For the pair $i<j$ it returns, the second condition forces $s_i=s_j$. The first propagates that equality indefinitely. Hence the [exact decision](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaExistenceLaw.lean)

$$
(\forall n\ \exists m\ge n:\ s_{m+1}\ne s_m)
\quad\Longleftrightarrow\quad s_{i+1}\ne s_i .
$$

A change at the return recurs every $j-i$ steps. An unchanged reading there remains unchanged forever. A strict gain at the comparison instead invalidates the proposed account. It cannot be passed off as a return.

**What is selected?** The accepted starts form the largest subset closed under the source's own next step on which each step changes a reading. In the [Autogeny realization](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSurvivor.lean), the inherited organization is the set of stock profiles that occur arbitrarily late. Shifting the history by one step preserves it. The activity condition excludes an idle identity. For a finite cohort the starts still active after all individual decisions are exactly the persistent ones. A stock of $N$ units spent one at a time can imitate continued activity for $N$ steps. A common observation deadline cannot be chosen from dimension alone.

Actica admits both rest and motion. This law predicts persistence of the measured activity under the specified closure conditions. It does not select the initial state, rank the probabilities of survivors, imply reproduction of a separate individual or force the world to be active. The [removal experiment](../../reference/falsifiability#support-trial) tests whether a persistent source also regenerates its working conditions.

## Does finite memory force a unit of stock? {#stock-unit}

Take a fixed positive amount $b$. Prepare any part $x$ of it. After recording $x$, we may be asked whether any requested portion $u$ of $b$ can be withdrawn. The recorder must answer from its code alone. This tests a capacity of the source, not the number of digits on an external display.

**[P]** Use the scalar [amount scale](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaStockScale.lean) of the [local balance experiment](./law-selection#stock-origin). Here $u\le x$ means that an attainable remainder $r$ satisfies $x=u+r$. Include at least one nonzero amount. The question whether an amount is zero is decidable. For the capacity criterion also require a decision, for each nonzero amount, between an actual split into two positive parts and impossibility of such a split. This extra operation is explicit in the constructive proof.

**[T]** Under these conditions the following are equivalent.

1. For some $b>0$ a finite [record](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaStockCapacity.lean) suffices for every such withdrawal question.
2. For some $b>0$ there is a single number $n$ such that no positive portion fits $n$ times into $b$.
3. There is a unique positive unit $q$ such that every amount has a unique representation $kq$ with $k\in\mathbb N$.

Indeed, if $n$ copies fit, the $n+1$ preparations $0,u,2u,\ldots,nu$ demand distinct answers. The larger of two amounts can be withdrawn from itself alone among that pair. A recorder with $n$ codes fails. Conversely, if every positive portion splits, a smaller piece can be chosen repeatedly to fit any prescribed number of copies. A uniform limit therefore leads to an indivisible portion. Exact remainders make it the least positive one, and successive withdrawals of it must terminate. If a complete finite list of the positive parts of one stock is available, taking its minimum avoids the extra decision about splitting.

**Counterexample.** A single [two-port source](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaStockWitness.lean) shuttles any positive [rational amount](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaStockFraction.lean) back and forth. Every preparation pays its way, returns and determines the route. The phase fits in one bit. The amount cannot be recovered at arbitrary precision from that bit. The number of states for tracking a rhythm and the capacity for testing every possible withdrawal are distinct.

The conclusion concerns a stock of one kind. It assigns no physical size to the unit, gives no unit common to different materials and does not imply quantization of all observables. The familiar [discrete subgroup result](https://ocw.mit.edu/courses/res-18-011-algebra-i-student-notes-fall-2021/mit18_701f21_lect14.pdf#page=3) treats a scale already embedded in the real line. Here the operations on attainable amounts come first.

## Can a source distinguish amounts without a calibrated display? {#access-probe}

**[P]** Use the same Archimedean amount scale and exact remainders as above. Allow preparation of every part of a fixed stock $b>0$. Choose an allowed positive withdrawal $u$ and repeat it without replenishment. Each success removes exactly $u$. A refusal means the remainder is insufficient. Compare runs from preparations that can be made again. The menu is fixed independently of the preparation. This is a separate intervention from observing [ordinary transfers](./law-selection#access-horizon).

**[T] It suffices to distinguish zero from each positive part.** Repeated withdrawals separate every two amounts in this interval exactly when every positive amount can pay for at least one allowed withdrawal. To see necessity, compare it with zero. For sufficiency consider $x$ and $x+r$ with $r>0$. Choose a permitted $u\le r$. Repetition eventually fails on the smaller stock. At its first refusal the larger stock can still pay. The proof supplies a distinguishing trial for each pair. It gives no uniform time bound for a blind search through an infinite menu.

A **finite** menu with this property exists exactly when the entire scale has a unique generating unit. Its smallest request fits into every positive part of the preparation and hence into every larger stock. Repeated subtraction must terminate, and a nonzero remainder could pay once more. Conversely the unit alone works. [Lean proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAccessProbe.lean)

This route needs no general decision about splitting. It assumes access to withdrawals, exact subtraction and a reliable refusal signal. If the least request is two units, zero and one unit both fail immediately. The instrument misses a distinction that can matter to a different interaction.

## Which predictive distinctions reproduce themselves? {#predictive-renewal}

A door locks behind the source. It can still predict its surroundings exactly. Has it kept the ability to repeat the experiments that taught it those predictions?

**[T] Recoverability.** Work on the [predictive classes](./law-selection#predictive-memory) of a fixed experiment. A class is recoverable when, after each finite continuation, some further word returns the source to that class. The return word may depend on the continuation. This is equivalent to retaining the whole repertoire of outcomes reachable from that class. Return first and replay the desired program. Conversely, the initial class itself was available. Every descendant of a recoverable class is recoverable.

**[T] Entry under control.** Given a cover of size $N$, exhaustive finite lists of commands and probes, and decidable equality of replies, **one word** of length at most $N(N-1)$ takes every possible past into a recoverable class. Once there, after any finite disturbance from the same repertoire, a return to the class reached on entry takes fewer than $N$ steps. The destination can depend on the past.

Follow accessible classes until every further move admits a way back. A finite scan suffices because a class that becomes inaccessible cannot reappear farther along that route. Remove repetitions to obtain a path shorter than $N$. Now process the starting classes one at a time. From wherever the word built so far has sent the next class, append its own entry path. Earlier arrivals stay in recoverable regions. The [proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPredictRenewal.lean) uses the decision procedure on predictions. It needs no test for equality of physical states.

**[T] Entry under arbitrary action.** There is a uniform horizon after which every sequence has entered a recoverable region exactly when **every nonempty loop of predictive classes starts in a recoverable class**. In that case $N$ actions suffice. Otherwise a repeatable loop permits indefinite delay. For example a latch can wait or lock. One lock forces entry. Waiting can postpone it forever.

A fixed class qualifies for recovery even when it admits no further change. To guarantee a change remains available after entry from every past, each reachable class must admit some action changing its predictions. This condition is sufficient too. An absorbing class would stay fixed under any proposed entry program. None of these results guarantees the survival of all the original distinctions.

### What does the first finite regime cost? {#predictive-entry}

**[T]** Suppose the original predictions admit no finite cover. A particular interaction now leaves only finitely many possible predictive classes for the future. Keep the actions and readings fixed throughout. **No continuation can restore the original predictions.** Otherwise returning and then performing each old experiment would fit the entire original repertoire into the finite list. This is an irreversible loss of access. A hidden record may survive.

There is an exact one-step criterion for a finite command menu. After the interaction the current class must belong to some finite list of original classes closed under every command. Necessity follows by prefixing the later experiments with the interaction. For sufficiency, remove loops inside the list and enumerate only the short paths from the entry class. Extra entries in the list cause no problem. The [entry proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPredictEntry.lean) needs no finite menu for the impossibility of return.

This distinguishes two mechanisms. In the [copy network](./law-selection#predictive-wires) every recorded history can be undone. If the network has a finite predictor, that limit was already present in the contacts. In a source that actually enters a finite regime from an unbounded one, some former possibility must become inaccessible. Changing the detector between the two measurements would invalidate that inference.

### Two moving marks and a finite future {#predictive-pair}

**[P]** Put two marks at nonnegative integer positions $i,j$. One actor sends the same command to both marks of the receiver. Separate marks on the **actor** send an inward step. Coincident marks send an outward step. An inward step sends zero to one by reflection. An outward step always adds one. The detector reports whether the marks coincide and the parity of the first position. In self-application the actor is also the receiver. Both outside commands remain available for experiments.

**[T] Exact classification.** The [same binary action](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPredictPair.lean) satisfies the Actica embedding and reproduces a change of parity under the Autogeny test. We count possible future responses under all command sequences, including interventions off the self-application orbit. The number of predictive classes reachable from a preparation is

$$
N(i,j)=
\begin{cases}
2 & i=j\ \lor\ i\not\equiv j\pmod 2,\\
\infty & i\ne j\ \land\ i\equiv j\pmod 2.
\end{cases}
$$

Every command flips both parities. Opposite parities forbid contact. Coincidence persists because the two updates are identical. In either case only the alternating phase remains to predict.

For separated marks of equal parity, self-application produces contact within $\max(i,j)$ steps. Until contact each mark approaches zero and then alternates between zero and one. By that deadline both would be in the first two positions, where equal parity forces coincidence. Now move both marks out by an arbitrary distance **before** resuming self-application. The meeting is still possible, but no command can bring a mark back faster than one site per step. A finite set of predictive classes would give a uniform bound on the shortest route to a meeting from every such displacement. This contradiction proves the infinite branch.

After contact, self-application carries both marks outward forever. The coordinates keep growing while two predictive classes suffice. Along the way the source lost the ability to separate the marks. The [proof for arbitrary starting positions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPredictFusion.lean) derives the time bound and the loss of return with a fixed detector. Reflection makes the local action many-to-one. The choice of this interaction and the readout is a model assumption. The [experiment](../../reference/falsifiability#predictive-pair-test) separates it from free translation.

### What changes when sources exchange readings? {#predictive-contact}

**[P]** Both panels remain readable. At each step the joint command and the two current public readings determine both local commands before either component changes. If the local covers have sizes $m,n$, any family of mutually distinguishable joint histories has size at most $mn$. For a finite command menu there is a cover of this size, possibly with repeats. Equal pairs of local predictions produce the same commands and remain equal. Some pairs may never occur together.

**[T]** For arbitrary coupling, the old codes update exactly when every tied pair of reachable states stays tied after each joint command. Predicting the joint readings alone can be easier. These two requirements coincide if each local command can be imposed on both states being compared by one common joint command, separately for each side. A hidden bit copied into a register may spoil the old update rule while all public answers still agree. Enabling a later read of that register can also break the prediction. The [feedback proof and counterexample](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPredictContact.lean) distinguish the two failures. [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ActionPredictive.vr) separately checks the transport and composition rules under explicit local premises.

## Can the source itself force finite prediction? {#necessity-twins}

**[T] Two sources with identical self-application.** Prepare any nonnegative integer $x$. Read parity and whether $x=0$. A sender of matching parity advances the receiver to $x+1$. A sender of opposite parity moves it inward, reflecting zero to one. Compare two versions of that second interaction.

* Keep the result as it is.
* For a fixed $k\ge0$, leave results up to $k$ unchanged. Map each larger result to the member of $\{k+1,k+2\}$ of the same parity.

Every command flips parity. Both senders occur during autonomous evolution from zero. Both systems can steer any position to any other. Under self-application they agree at **all** times, following $x+t$. The [two action laws](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaNecessityTwin.lean) satisfy the joint Actica conditions and the Autogeny reproduction test with the whole state space viable.

The first system has infinitely many predictive classes. In the second, positions through $k+1$ have individual classes and all larger positions have just two, one per parity. That gives $k+4$. The difference survives every history. For any common preparation and every command sequence of length at most $k+1$, **all readings agree across the two versions**. From $k+4$, a sequence of length $k+2$ separates them. The claim ranges over a family indexed by $k$. Each fixed pair is distinguishable.

Even [birth in a separate region](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaNecessityBirth.lean) preserves this contrast. Copy $x$ to a blank site and run the commands there, keeping the original unchanged. Counting one unit per occupied site gives $1+2=1+1+1$ including one unit spent on the operation. This accounting puts no price on the precision needed to hold $x$. Neither this balance nor the autonomous orbit selects finite prediction.

### Which interaction becomes necessary at a deadline? {#necessity-selection}

**[T]** Return to the [two marks](#predictive-pair). Ask when the future **from the new preparation** can be handed to the [receiver with return](./law-selection#necessity-division). Take $a>0$. The exact conditions are $B\ge4a$ and either coincidence or opposite parities. Both surviving classes can restore the initial phase. Below this budget even the alternating phase cannot be preserved. The [joint proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaNecessitySelection.lean) also gives the same answer for [fixed absolute losses](./law-selection#necessity-loss) with $u=2a$ in this particular system.

For distinct positions of equal parity put $d=\max(i,j)-1$. When the budget suffices, a command word $w$ permits handoff exactly when

$$
\max_{v\ \mathrm{prefix\ of}\ w}
\bigl(\#\mathrm{in}(v)-\#\mathrm{out}(v)\bigr)\ge d .
$$

Before contact an inward step removes one unit of remaining distance and an outward step adds one. Once the marks coincide, no continuation separates them. This explains why the maximum over prefixes matters. At a deadline of $d$ steps the **only** successful word consists of $d$ inward steps. Self-application attains this time using only the coincidence reading. The [proof for all words](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaNecessityMeeting.lean) leaves the physical demand for a handoff explicit. A source allowed to keep moving outward can avoid it indefinitely. The earlier distinctions lost at contact cannot be recovered by returning the later two-class predictor.

## Does self-application select the larger share? {#division-choice}

**[T] What has to survive composition.** Suppose the two ports use the same comparison with their roles exchanged. At most one wins, unequal amounts produce a winner and an empty port cannot win. Under these conditions the following tests are [equivalent](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaDivisionRule.lean).

1. A winning side keeps its victory when a second unopposed winner joins it.
2. Combining any two comparisons won by the same side preserves that victory.
3. Exactly the larger share wins.

For if $x$ beats $y=x+d$ with $d>0$, the unopposed $d$ beats zero. Adding that victory to the first one would let $y$ beat itself. Conversely, addition preserves a strict advantage. This criterion concerns an entire comparison rule, including the pooled trials. On a capped apparatus the relevant sums must be accessible.

**[T] Independence.** Two [binary actions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaDivisionSource.lean) exchange their two registers under self-application. Both satisfy the joint Actica conditions and the Autogeny certificate on unequal pairs. On crossed inputs $(x,y)$ and $(y,x)$ with $0<x<y$, one puts $y$ first, the other $x$. Both preserve the sum on this comparison. The second favors the smaller positive side and still lets a nonempty side beat an empty one. It fails the first test above. Self-application alone leaves this interaction undetermined. A [shared transfer probe](./law-selection#division-probe) supplies an independent way to realize the first rule.

### A closed cycle can amplify every return {#division-cycle}

**[T]** In the [two-account source](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaDivisionCycle.lean), use integer amounts $c>0$ and $2c\le a$. The signal and its companion hold $2a$ in total. Self-application alternates indefinitely between

$$
(a+1,a-1)\quad\longleftrightarrow\quad(2c,2a-2c).
$$

Both the Actica action and the Autogeny certificate use this actual cycle. The first coordinate falls into two disjoint bands. Every return from $(c,2c]$ to the initial $(a,2a]$ amplifies the signal. Its companion pays the difference and recovers it on the next leg. The whole circuit needs no external supply. Changing the reference and encoding to start with the lower band admits a realization without net gain at the same total budget.

Thus even repeated return with exact conservation of the total does not determine the sign of the change at a single port. The [open delivery condition](./law-selection#division-delivery) removes the previous output before the next trial. Which boundary the apparatus actually implements is an [experimental question](../../reference/falsifiability#division-trial).

## When does a copy become a second recipient? {#receiver-control}

A source has just made a copy. Send one command to the copy and watch the original. If the original changes too, two occupied places may still carry a single controllable history. Even if today's reading stays put, the next experiment may reveal a change.

**[T] Birth leaves this open.** In [two realizations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReceiverBirth.lean) of Actica the action of every state on itself agrees. The same production step meets the Autogeny birth criterion in disjoint regions. A vacant place acquires a readable copy of the original number. Two external units pay for this birth in the specified accounting. On an occupied pair, self-application advances both numbers by one. But an addressed command advances or reflects just the chosen register in one device and drives both in the other. In the first, every pair of natural numbers is reachable. In the second, even allowing all embedded senders leaves the numbers equal. The untouched register's parity distinguishes the two devices in one trial.

**[T] An operational criterion without a prior division of the source.** Fix two groups of readings on one system and an initial preparation. Keep the full command vocabulary for both. Two histories agree for a group if every future word yields the same readings for that group. Require the following test for each elementary action and each group.

> Find a word of actual actions that has the same effect as the action on the selected group's future and leaves the other group's future unchanged. The word must work after every reachable history.

This [local condition](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReceiverFactors.lean) is necessary and sufficient for a single program to realize **any two requested programs separately**, uniformly over starting histories. Compile one action at a time. Agreement on all continuations survives the next action, so the replacements compose. In reverse, ask for one action on one side and the empty program on the other.

The joint predictive state is then exactly a pair of local predictive states. The readings together distinguish the joint class and every pair is reachable. No division of hidden states was assumed. Two genuinely variable recipients require at least two distinguishable futures on each side. The [birth example](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReceiverControl.lean) satisfies the criterion exactly for separate addressing. This is independence of control within the declared experiments. No statistical independence or independence of conscious subjects follows.

**[T] The price of independent control.** If the two groups distinguish $m$ and $k$ futures, the joint device must distinguish at least $mk$. With the [signal protocol](./law-selection#receiver-boundary), the [product bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReceiverPrice.lean) requires $mk\le N$ in the ordinary case and $mk\le N+1$ at the exceptional boundary. For two binary futures on each side and a finite transfer menu, the necessary signal cap is $B\ge16a$. This is a bound on a specific handoff protocol. It excludes costs of the controller, storage and timing.

### Can both recipients draw on the same stock? {#receiver-rights}

**[P]** At every delivery add the promised amount to a list. Keep it in the source. For every next request there must be a way to pay it now, preserving the ability to serve any remaining order. No future deposit may be counted in that test. Consider only the batch in which recipients defer collection. We do not assume that issuing new promises continues undisturbed during withdrawals.

**[T]** In a [pool with exact remainders](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReceiverRights.lean) this is equivalent to the sum of the claims fitting the current stock. Testing claims one at a time from the original state misses double spending. A second pitfall arises with nondeterministic payments. Passing each full order when told the order in advance can still require guessing the second request at the first payment. With a unique successor per payment these two order tests agree.

Write $L$ for outstanding claims and $v$ for free stock. A fresh input $z$ funds a new claim $t$ and leaves $u$ free. Cancellation gives

$$
L+t+u\le z+L+v\quad\Longleftrightarrow\quad t+u\le z+v .
$$

The [path proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReceiverLedger.lean) converts fully protected claims into actual delivery batches along the same receiver routes. For bounded readings a reusable buffer of size $B$ covers intermediate steps. Conversely, an exact pool can keep every delivered amount as a protected claim. Existence of a finite reserve agrees in the two models. The reserve sizes need not be equal. The [trial](../../reference/falsifiability#receiver-trial) tests control and payment separately.

## When does reproduction select independent control? {#autonomy-selection}

Imagine two surfaces that must line up to make a copy. Sometimes the material arrives in four strokes, sometimes in five. A pair locked in step can miss the second delivery forever. A pair that can correct a relative displacement can use both. **The same correction also makes separate control possible.** Successful reproduction tests alignment alone.

**[P] What the source supplies.** In the [return experiment](./law-selection#autonomy-slip), each transfer advances the prepared side by one pulse. Require both reference readings before the deadline. Keep a positive carrier, an empty place and a donor offering an equal amount of material plus one unit for production. The [birth operation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAutonomyBirth.lean) checks the transfer, copies the parent's description and preserves the parent. Each living parent gets one fresh offer per round. The child first participates in the next round. The description determines the response law. This assumes faithful inheritance, renewed preparations and supply per parent. The populations need different total supplies as they grow. Waiting, sensors and the cost of storing the description are outside the material balance.

**[T] What follows.** After one offer at each of two adjacent delays, [four living copies including the original](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAutonomySelection.lean) suffice to reconstruct separate commands from the recorded waits. Both groups must be active and the sensors calibrated. If the window covers a joint return, the converse holds. For any sequence of such long windows the [modulus](./law-selection#autonomy-modulus) determines the exact growth of a line. With $d_i$ the number of transfers in offer $i$, its size is

$$
N_x(n)=N_x(0)\,2^{H_x(n)},\qquad
H_x(n)=\#\{i\le n:g_x\mid d_i\}.
$$

Here the offers start at one. [Mixed populations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAutonomySource.lean) obey the same counting law with actual successes even under short deadlines. In the example, self-application of one Actica operation advances the whole population and toggles its next offer. The two offer types and the switch are specified in the operation. [Relative dominance](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAutonomyLine.lean) from equal positive counts occurs exactly when the difference in successes eventually stays above every fixed bound. Repeating only delays divisible by both moduli removes this advantage. An absent type stays absent.

### The same two rhythms in reverse order {#autonomy-order}

**[P]** Hold the sum of the periods at $2m$, with $m\ge3$. Alternate [two ways to move](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAutonomyStock.lean) the same $m+1$ units. Move two units together first and the rest singly, then in the next offer move everything singly. The delays are $m$ and $m+1$. The first display is exposed throughout the transfer. Let $h>0$ count the tests allowed, including the one at zero wait.

**[T]** The pair $(m,m)$ always doubles once per two offers. Move one unit of period to the other display. Both variants have separate control exactly for even $m$. With a full joint period to wait, the [growth factor](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAutonomyFilter.lean) of each variant is four for even $m$ and two for odd $m$. Fixing the period sum does not equalize the number of predictive states or the cost of building the displays.

For $m=2z+2$ the exact waits are as follows. An offer succeeds if the entry is strictly below $h$.

| Periods in order of exposure | Delay $m$ | Delay $m+1$ |
|---|---:|---:|
| $(m,m)$ | $0$ | impossible |
| $(m-1,m+1)$ | $(2z+3)z$ | $(2z+3)2z$ |
| $(m+1,m-1)$ | $(2z+1)(z+1)$ | $0$ |

The [first orientation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAutonomyDeadline.lean) meets at delay $m$ one pulse earlier than its mirror. Yet the [mirror](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAutonomyOrder.lean) wins alone for $(2z+1)(z+1)<h\le(2z+3)2z$, since it already meets at the other delay. That interval exists for every $z\ge1$. For odd $m=2z+3$ neither orientation ever meets at delay $m$. At the other delay the first waits $(2z+4)z$ and the mirror meets immediately.

### What can overturn the advantage? {#autonomy-conflict}

A [second interaction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAutonomyEncounter.lean) offers a check without counting periods. Two prior runs set two target parities. With one command, separate addressing can correct either single mismatch. Broadcast can correct two at once. Under [the same inheritance rule](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAutonomyRace.lean) each extra single mismatch relative to double mismatches doubles the ratio in favour of separate addressing. Reversing that excess favours broadcast. With two commands separate addressing can meet all requests. Each single mismatch then doubles its relative advantage.

The [experiment](../../reference/falsifiability#autonomy-trial) distinguishes the ability to control two futures, its use by local feedback and its advantage in a given environment. The two groups of readings, the birth condition and variation in the population are explicit inputs. These laws explain how an interaction can select separate control. They leave open the origin of the first variant, the division into two physical agents and the formation of their own goals.

## Can identical copies make different decisions? {#individuation-agents}

Two devices start with the same description, reading and rule. Each sends a pulse when its reading differs from the reference. At the reference it stops. Both receive the sum of the emitted signals. Can one decide to stop while the other keeps acting? Can it stay at rest while its partner finishes?

There are three separate tests.

1. **Different histories.** Did the [production step](./law-selection#individuation-birth) leave a usable difference?
2. **Independent control.** Holding one side's state and input fixed, can we vary the other side's state and input without changing the first side's next state? Can each side restore every local state within the declared range of disturbances?
3. **Different decisions.** Starting with the same disturbance on both sides, does the [source itself](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaIndividuationWorld.lean) ever issue different requests without an outside instruction?

**[T]** For separately timed inputs, a local action must preserve the peer's memory and its own result must depend only on its own input and memory. These conditions [characterize the decomposition](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaIndividuationLocal.lean) into two local transition rules. If the first condition holds and every pair of memories is reachable from one starting point, it suffices to check that acting on opposite sides in either order gives the same result. Without reachability, a hidden constant in the neighbour can affect a decision even when the actions commute.

### How a common signal can carry independent decisions {#individuation-channel}

**[P]** Use the two outputs of the exchange as cyclic lengths $m,n>1$. Each side announces its length once. Both receive the sum and subtract their own contribution. The resulting local pulse sizes are $n$ and $m$. The [channel](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaIndividuationBus.lean) combines the local requests $i,j$ into a single total $s=ni+mj$. Each side advances by the entire total and retains only its own remainder.

$$
((a+s)\bmod m,(b+s)\bmod n)
=((a+ni)\bmod m,(b+mj)\bmod n).
$$

**[T]** This explains the calibration. Every pulse invisible to the other receiver must be a multiple of its period, already when tested at rest. Subtraction produces the smallest positive such pulse on each side. The two sides can now [use their own readings](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaIndividuationAgent.lean) after every packet. Observing the raw total or intermediate motion can expose the other side's activity. Independence is relative to the stated memory and sensor boundary.

Write $g=\gcd(m,n)$. The [complete obstruction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaIndividuationLimit.lean) holds even for time-varying packets. If each contribution separately leaves the other side at rest, every finite history preserves both residues modulo $g$. A pair of valid targets is reachable precisely when both residues match their initial values. No adaptive selection of such packets can cross that boundary. Conversely, [a local comparison](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaIndividuationRepair.lean) suffices. Send one calibrated pulse on a mismatch and stop at equality. Every reachable pair is restored in at most $\max(m,n)-1$ control steps.

### Which histories produce agents that actually act differently? {#individuation-criterion}

**[P]** Consider the entire [family of operations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaIndividuationLinear.lean) $a\star b=da+b$ for positive integers $d$ and seed $x>0$. The inherited description remains $x$. The computed lengths are

$$
m=(d^2+d+1)x,\qquad n=(2d+1)x,\qquad
\gcd(m,n)=
\begin{cases}
3x & d\equiv1\pmod 3,\\
x & d\not\equiv1\pmod 3 .
\end{cases}
$$

The factor three comes from $4(d^2+d+1)=(2d+1)^2+3$. The transition never tests a residue of $d$. For unknown seed size an isolated period can come from either role. Once calibrated, for $d>1$ the older side has a period larger than its pulse size, the younger side a smaller one.

**[T]** Start at $(x,x)$ and take zero as the common reference. The two requests [differ at some step](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaIndividuationDecision.lean) exactly when $d\not\equiv1\pmod 3$. The first difference occurs before $2d+1$ completed packets. Until either side stops, both request one pulse. On this prefix a [simultaneous first return](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaIndividuationCoincidence.lean) in that window is impossible. When the condition fails, both keep requesting forever. The periods can nevertheless differ.

The [same condition](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaIndividuationOutcome.lean) is necessary and sufficient for correction between **all** phase pairs on the grid of multiples of $x$. For arbitrary integer disturbances the test also requires $x=1$. Under [a change of scale](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaIndividuationScale.lean) the number of packets is preserved for scaled inputs and targets. Signal amplitudes change.

Thus one paid birth can produce two operationally independent controllers under a common feedback policy. The [trial](../../reference/falsifiability#individuation-trial) checks what happens if a record is erased or a pulse mistuned. The cyclic response, access to past participation, exchange, retained reference and simultaneous update are explicit assumptions. Only birth is charged here. Separate intentions, subjective experience, unlimited energy and the physical origin of the two regions are outside this result.

## When do independent actions lead to different goals? {#own-goal-port}

Two controllers can act independently while pursuing the same outcome. The [two-phase experiment](#individuation-agents) gave both sides a reference of zero. Remove that reference. How can either side tell when to stop?

**[P]** Both sides inherit the description $x$ at birth. Test whether each can produce another copy. Each needs a fresh empty place and two units for production. The birth mechanism accepts a program matching its own description. Change only the connection to its input. Actions remain independent at packet boundaries in both experiments.

- With a direct connection, the current reading supplies the program. Both sides need $x$.
- If writing takes one working pulse, the port receives the reading **after** that pulse. Each side must first reach a state from which its own action will produce $x$.

**[T]** For period $m$, step $n$ and $0\le x<m$ there is exactly one such phase. Call it $u$. The other side exchanges the roles of period and step. Call its phase $v$ for $x<n$.

$$
u=(x-n)\bmod m,\qquad v=(x-m)\bmod n.
$$

In the family $a\star b=da+b$ with positive integers $d,x$, the goals differ exactly when $d>1$. In that case both differ from $x$. We can calculate $u,v$ from outside. Each controller needs only a local preview of whether a write would succeed after the pulse. It advances until ready and then holds. Iterating the source action on itself starts this preparation with a single paid birth. Neither controller receives a deadline.

An **own goal** here is a state a side maintains to keep its own action available. The ability to preview a write without consuming a blank and the ability to hold a phase are given. Why a source would favor reproduction over other opportunities remains open.

### What do two local decisions buy? {#own-goal-clock}

**[T]** Compare actual production times. Put $g=\gcd(m,n)$, $L=m/g$, $R=n/g$. From the shared phase $x$ the left side first becomes ready after $L-1$ advances and the right after $R-1$. The last pulse writes. More generally, if writing takes $h$ pulses, after $k$ advances the left port succeeds exactly when $L\mid k+h$. The delay is invisible on all such trials if and only if $L\mid h$.

With separate decisions the first side to reach readiness can wait for the other. If the two must advance or hold together, their common advance count including the write must be divisible by both return lengths. The common factor has already been divided out. The exact minimum times in ticks after birth, including the simultaneous write, are

$$
T_{\mathrm{local}}=\max(L,R),\qquad T_{\mathrm{common}}=LR.
$$

Periods 7 and 5 give **7 ticks versus 35**. Periods 21 and 9 give 7 versus 21. In the latter case returning to the imposed zero from one was impossible. Both sides can still reproduce. The experiment separates a loss of control from an unreachable reference.

A common command means the same binary decision for both sides. Even advance knowledge of the deadline cannot beat its bound. A central controller with two independent outputs can reproduce the local solution. The energy cost of preparation needs separate measurement.

[The sign of the next move](./internal-value#own-goal-sign) changes during preparation. The [discriminating trial](../../reference/falsifiability#own-goal-trial) changes the writing connection while keeping the channel fixed.

Here the test asked whether a copy could be made. Asking instead about a reply to an unknown future question reveals [when reproduction itself becomes a goal](./continuation-goal#motive-origin) and when conserving the stock helps more.

**Verification.** [Production](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOwnGoalPort.lean), [goal separation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOwnGoalSeparation.lean), [delay](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOwnGoalOrbit.lean), [self-application](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOwnGoalSource.lean), [deadlines](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOwnGoalClock.lean).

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
