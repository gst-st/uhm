---
title: What rules out CHSH = 4?
description: A third action reveals hidden memory. Counting the effects of a reversible switch gives a sharp correlation bound and a test of faithful replay.
---

Two commands leave the display at zero. How can we tell whether they cancelled? Try a third command. If the answer differs from what the same command does at rest, the display has hidden a change that matters for the future.

This distinction separates three questions about the [four pairs of binary settings](./bell-limit#data). Can we rule out a perfect CHSH score? Can we bound it away from four? Can the instrument reproduce a record on every subsequent test of a pair? Each question needs its own experiment.

## What the source counts {#reports}

[P] Run a word of actions $w$ from a prepared start. The source offers a finite list of distinguishable reports. Write $q(w)$ for its length, with $q(\varnothing)=0$. Labels matter. If two positions are physically indistinguishable they cannot be counted twice without a readable tag. A port supplies a word $x$ and a word $u$ that restores all readings, $q(lxur)=q(lr)$ for every preparation $l$ and continuation $r$. Concatenation preserves order.

[P] For the two ports $(x,u),(y,v)$ form a single inventory with the signs of the executed branches attached. Its four masses, total, signed excess and correlation are

$$
(c^{++},c^{+-},c^{-+},c^{--})=(q(xy),q(xv),q(uy),q(uv)),
\quad D=\sum c,\quad C=c^{++}-c^{+-}-c^{-+}+c^{--},\quad E=C/D.
$$

[P] Each report contributes one unit. A statistical interpretation requires equal sampling of these units or an independent proof of the weights. The choice of signs in this construction is part of the recorded outcome. Counting outcomes of four separately normalized sign branches would change the experiment. The left and right labels specify commands of one machine. Spatial separation of the apparatus is an additional physical question.

## A source that passes every pair test {#debit}

[T] Consider three integer registers. Actions add to them. In each register mark all ordered pairs of addresses, including the diagonal, using the magnitude of the register. Pool the first two lists. Each pair in the third list removes one entry, stopping at the empty list. The registers keep their values. Thus

$$
q=\max(0,X^2+Y^2-Z^2),\qquad
Q(w)=q(ww)-2q(w)=2q(w)\ge0.
$$

[T] Subtraction undoes addition. Choose $A_0=(1,0,0)$, $A_1=(0,1,0)$, $B_0=(1,1,1)$ and $B_1=(1,-1,1)$. The counter reads only its three registers. Each of the first three pairs gives $(4,0,0,4)$ and the last gives $(0,4,4,0)$. Hence $D=8$, both marginal signs are fair, and $S=E_{00}+E_{01}+E_{10}-E_{11}=4$.

[T] Replaying an outcome uses the contrast between the two signs. The positive word executed twice represents that contrast. In any fixed pair, a train of $m$ left and $n$ right contrasts in any order gives $q=4(m\pm n)^2$. The minus sign occurs only in the last pair. The repeated response equals the sum of the per-event responses divided by the reference gain in the [replay experiment](./bell-limit#replay). This holds for every finite train and every admissible reference cell. Both rows use the very same right controls.

[T] The discrepancy first appears when we cross contexts. The word $-A_0,B_0$ leaves $(0,1,1)$ and no reports. Append $B_1$. The total is still zero. Yet $B_1$ from rest gives one report. The three-action inclusion–exclusion residual is $3$. The common evaluator satisfies all thirteen Actica conditions and the strengthened injection test. They admit this hidden memory. Nonnegativity of every individual $Q(w)$ and even perfect pair replay leave the composition of different pairs undetermined.

## When zero really means rest {#silence}

[T] Take a finite list of preparations covering all reachable classes of Autogeny and a finite list of tests separating those classes. Count how many preparation–test pairs change their answer when $w$ is inserted. A zero count means that $w$ preserves every tested future class. Any other preparation is equivalent to one on the list. Equivalence survives every continuation, including $w$. Thus, on this channel,

$$
q(w)=0\quad\Longrightarrow\quad q(lwr)=q(lr)\qquad(\forall l,r).
$$

[T] The implication alone suffices. If $x$ and $y$ always agree, both $xv$ and $uy$ have zero count. Each acts as rest inside every word. Insert $xu$ before $y$ and remove $uy$. This replaces $y$ by $x$ in any context. To replace $v$ by $u$, insert $uy$ before $v$, replace $y$ by $x$ and remove $xv$. Thus two right ports that always agree with the same left port have identical records against every other left port. Three perfect agreements and one perfect disagreement with positive totals are impossible. Relabelling ports or globally reversing the **reported** sign convention gives the other CHSH orientations when the corresponding restoring operations exist.

[T] This has no fixed quantitative gap. Use planar displacements and let a report be an ordered tuple of $k$ reports from the two lists of ordered pairs. Then $q=(X^2+Y^2)^k$ has exactly the same silent words for every positive $k$. With left steps $(1,0),(0,1)$ and right steps $(1,1),(1,-1)$, the large and small branch counts are $5^k$ and $1$. The marginals agree, yet

$$
S=4\,\frac{5^k-1}{5^k+1}\longrightarrow 4.
$$

[T] Already $k=2$ gives $48/13$. The common upper bound on a fixed finite panel does not extend to this family of instruments. The family tests exactly the zero implication, without assuming a finite panel.

## When a change of route preserves the response {#switch}

[P] Take two identical copies without cross-talk. A sign selects $x$ or its restoring word $u$. In one arrangement the first copy receives that word between $l$ and $r$, the second stays blank. In the other, the first copy executes $lr$ and the second receives the signed word. A report names one copy, one branch and one slot. Pool both signs. We compare the total number of reports, without demanding equality separately for either sign.

[P] Suppose a deterministic switch takes the complete list of reports on either route into that of the other route, up to equality of observable futures. Distinct slots in a list must have distinct futures. Every slot must return to its own future class after some positive number of switches. Return times may differ. This is a requirement on a physical extension of the source. A one-way reset would lose distinctions.

[T] If two reports merged, advancing to a common multiple of their return times would recover distinct classes from a single class. Thus both maps are injective and the finite totals coincide. Conversely, equal capacities allow an auxiliary two-lane register that flips the lane and keeps the slot number. This construction establishes the existence of a switch on numbered slots. It does not install one in a given source or certify the meaning of each label.

$$
q(lxr)+q(lur)=2q(lr)+q(x)+q(u). \tag{1}
$$

[T] Set $l=x$ with empty $r$. Restoration gives $Q(x)=q(x)+q(u)\ge0$. Apply (1) after $lx$ to find

$$
q(lxxr)-2q(lxr)+q(lr)=Q(x).
$$

[T] The source can now be tested for a term involving three blocks at once. Put

$$
M(x,y,z)=q(xyz)-q(xy)-q(xz)-q(yz)+q(x)+q(y)+q(z).
$$

[T] Doubling any block doubles $M$ by the second-difference identity. Doubling all three multiplies it by eight. Yet $q(xy)\le 2q(x)+Q(y)$ by (1) and $0\le q(x)\le Q(x)$. They imply $\lvert M\rvert\le6(Q(x)+Q(y)+Q(z))$. This envelope grows only fourfold since $Q(xx)=4Q(x)$. Iteration forces $M=0$ exactly. Consequently $F(x,y)=q(xy)-q(x)-q(y)$ adds in either argument. The floor and restoration make it symmetric and positive semidefinite on signed combinations of words. In this inventory model the all-context law (1) with restoration is equivalent to the [response laws](./bell-limit#data) in their algebraic form. The switch provides a physical test. Composition alone does not imply the law.

[T] There is a weaker sign test for integer instruments. If a strict decrease of successive increments must persist on each subsequent step, a floor on that orbit forbids even the first decrease. Eventually a decreasing integer increment would become negative and drive the reading below its floor. A cubic counter passes this test without satisfying the pair law. Conversely, given the pair law, nonnegative $Q$ is equivalent to a lower bound on the increments along each repeated program from each preparation. The raw readings may drift. A sign test alone cannot validate (1).

## One extra measurement for replay {#calibration}

[T] Write $a=Q(x)$ and $b=Q(y)$. Expansion gives $D=2(a+b)$ and $C=4F(x,y)$. If all four totals are the same positive $D$, each side has a fixed power across its two settings. The marginal counts are independent of the opposite setting. Measure one extra total $D_*$ with the first left port used on both sides. Then

$$
D_*=4a,\qquad
D_*=D\ \Longleftrightarrow\ a=b\ \Longleftrightarrow\
\mathrm{Replay},\qquad
S^2+8\left(\frac{D_*-D}{D}\right)^2\le8.
$$

[T] The contrast $xx$ has response $4a$. The two contrasts together give four times the number of agreements. Thus the self-pair test fixes the last free diagonal in the [three replay tests](./bell-limit#replay) for every setting. The inequality follows by testing the sum and difference of the right commands against the two left commands. For the planar pair counter, $(1,0)$ and $(2,0)$ give $D_*=8$ and $D=20$. Even a perfectly working switch cannot make this record replay faithfully.

## Four different totals {#bound}

[T] Allow every pair its own positive $D_{ij}$. The normalized correlation is $2F(x,y)/(a+b)$. Fix the right steps $y,z$, their powers $b,c$ and overlap $h=F(y,z)$. For a left step $x$ of power $a$ set $u=(a-b)/(a+b)$ and $v=(a-c)/(a+c)$. If $b+c>0$, Cauchy's inequality for the combination of the two right steps with coefficients $1/(a+b)$ and $\pm1/(a+c)$ gives

$$
(E_{xy}\pm E_{xz})^2
\le 2\pm\frac{4h}{b+c}
-\left(u^2+v^2\pm\frac{4h}{b+c}uv\right)
\le 2\pm\frac{4h}{b+c}.
$$

[T] The bracket is nonnegative because $2\lvert h\rvert\le b+c$. Use the plus sign in the first row and minus in the second. The overlap cancels, the sum of squares is at most four, and $S^2\le8$. When $b+c=0$ all correlations vanish. The proof clears denominators by integer repetitions and erasers. It requires neither faithful replay nor equal marginals. The constant is sharp even with faithful replay. A planar counter listing the ordered pairs of marks on each axis realizes [integer triangles](./bell-limit#controls) with $8-S^2=4/t^2$ and unbounded $t$.

Compare replay on the same input with replay after an intervening probe. Agreement only in the first case is compatible with a cached last answer. The second test needs a reference for the effect of the intervening probe itself.

## What the tests decide {#checks}

[T] [Three local tests](./source-and-sampling#local) characterize the possibility of switching. The installed switch and the sampling law have separate tests. With limited capacity the [deadline for a defect](./source-and-sampling#capacity) can be set before the experiment.

| Verified property | Consequence | Control |
| --- | --- | --- |
| Restoring moves, no signalling and a matched self total | The repeated response can still be negative | An eight-position dial has $S=4$ and $Q(1)=-1$ |
| Nonnegative repeated responses and exact replay inside each pair | A change can remain hidden after a zero reading | The three-register source has $S=4$ |
| Every zero word acts as rest | The specified perfect pattern is impossible | Ordered tuples allow $S$ arbitrarily close to $4$ |
| Restoring words and recurrent switching on every context | $S^2\le8$ even with different totals | The planar pair counter approaches the limit |
| The same switch and equal positive totals | A single self total decides all pair replays | A power mismatch lowers the bound |

[P] For the dial, a contact reports one slot at circular distance one or two from home. The two left steps are one and two ticks, the right steps five and one. This counterexample was located by finite search. Neither the upper bound nor its sharpness uses the search. The [experimental protocol](../../reference/falsifiability#routing) gives short ways to reject the hypotheses. It remains open which interactions realize the required switch and sampling law.

[Proofs, implementations and independent checks](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#route-switching)
