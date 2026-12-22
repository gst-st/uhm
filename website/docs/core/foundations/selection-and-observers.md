---
title: Why might observers agree on three dimensions?
description: Four independent source properties, dimension selected by deflection and five measurements that decide agreement on geometry.
---

Two instruments on one machine distinguish exactly the same positions. They always agree on whether the machine returned to its starting point. One instrument assigns equal length to two steps in different directions. The other judges one step longer. Adding the readings can hide the distortion completely.

Three questions arise. When does a reading support geometry at all? Which interaction selects three directions? How can we tell if one observer has stretched a ruler along just one axis?

## What the ability to act leaves open {#independence}

[T] Each of the [four source properties](./dimension-and-causality#source) is independent of the other three. In all four examples every command is a bijection of the full state set. Start at zero. In the last three, every state is reachable from every other and every command has a one-step undo.

| Failure | Available commands | Reading | Reason |
|---|---|---|---|
| Uniform return | $x\mapsto x\pm1$, $y\mapsto y+1$ | $x^2+y$ | The counter has an inverse transformation outside the menu. |
| Order | $x\mapsto x\pm1$, $x\mapsto -x$ | $x^2$ | Reflection reverses the order of step increments. |
| Closure of the scale | $x\mapsto x\pm1$ | $x^2+\max(0,x)$ | The positive step can yield $-1,2,4$, yet $2+2-4=0$ is out of reach. |
| Storage | $x\mapsto x\pm1$ | $-x^2$ | Readings fall without bound. |

Reading only the square on the first machine restores all four laws. Its hidden state still does not return. Each conclusion must therefore specify the observation channel.

## Getting all four properties from repeatable actions {#exchange}

[P] For a program $w$ write the change in an integer reading from the start as $q(w)$. Compare the increments of one probe $b$ on two reachable preparations.
$$
g_b(x,y)=\Delta_b r(x)-\Delta_b r(y).
$$
For each common command test three exchange rules. Positive gaps stay positive. Whenever $m g=n h$ for two gaps of the same probe and natural repetition counts, equality of the sums survives the command. Every former gap occurs after the command, possibly on another pair of preparations. Repetitions here are independent trials with preparation restored.

[T] These rules are equivalent to the pair law. For two positive gaps choose repetition counts equal to the magnitude of the other gap. This gives $h g'=g h'$. A contraction produces a smaller contracting gap by applying the command again. Expansion produces a smaller expanding gap by taking a preimage. Descent in the positive integers must end. Hence $g'=g$. Discreteness matters here.

[T] Given exchange, two more facts suffice.

1. Each command has a continuation restoring the reading and all single-step increments **at the start**.
2. There is a reachable history $w$ for which every finite continuation $u$ satisfies $q(wu)\ge q(w)$.

All four properties follow. The second test includes arbitrarily long continuations. To see why, choose a program $v$ so that the pair correction from $wv$ to any continuation vanishes. For every history $z$,
$$
q(w)\le q(wvz)=q(wv)+q(z).
$$
This gives a uniform lower bound. Repeating a restored program after another preparation now rules out a negative correction. Adding the correction from that preparation's undo rules out a positive one. The same undo consequently works everywhere, and the minimum is global.

[T] Exchange, return at the start and a common lower bound are exactly equivalent to the four properties. Given a procedure that finds a strictly improving continuation or certifies a minimum, the bound is equivalent to finding a step where descent stops on every ongoing execution. Constructively, excluding infinite descent already gives uniform return. With that procedure, exclusion yields the double negation of existence of a bound. Exhibiting a stopping step suffices for the bound itself.

A control shows why descent matters. On the integer plane allow $x\mapsto x\pm1$ and the shear $y\mapsto y+x$. Read $y$. Exchange holds and the shear fixes the start. At $x=-1$ its repetitions drive the reading down forever. The shear has no uniform undo.

## What selects three directions {#turn}

[P] For executable programs define
$$
K(x,y)=q(xy)-q(x)-q(y),\qquad S(x)=K(x,x),\qquad
D(x,y)=S(x)+S(y)-2K(x,y).
$$
Execute from left to right. The four properties make $K$ symmetric and additive in each argument, with $S$ nonnegative. Vanishing $D$ means agreement on all future trials. Perpendicularity means $K(x,y)=0$. A direction is live if $S(x)>0$.

[T] All four properties together allow [every natural growth exponent](./dimension-and-causality#dimension). Reordering programs supplies no new direction because their contributions commute for this instrument.

[P] Suppose the source has a second way to combine actions. Given two programs it produces an executable deflection $T(x,y)$. Fix the operation in advance. Measure $C(x,y,z)=K(T(x,y),z)$. Test the following laws on programs, including composites.

- The value of $C$ is additive in the first slot, invariant under cyclic rotation and zero when the first and last arguments coincide.
- There is a live perpendicular pair. Every such pair produces a live deflection.
- For mutually perpendicular $a,x,y$ the programs $T(a,x)$ and $T(a,y)$ are perpendicular.
- Every quadruple obeys the measured Jacobi identity
$$
K(T(x,y),T(z,t))+K(T(y,z),T(x,t))+K(T(z,x),T(y,t))=0.
$$

[T] Any live perpendicular pair $x,y$ gives a complete frame $x,y,T(x,y)$. For a complete finite alphabet the number of distinguishable preparations grows cubically both in radius and in allowed program length.

Why is there no fourth direction? For a mutually perpendicular quadruple use $xz$ to deflect $y,t$. Two diagonal terms in the expansion vanish. Exchanging the first arguments reverses sign, making two terms of the Jacobi identity equal. Cycling makes all three equal. Their sum vanishes, hence each vanishes. For an orthogonal triple the program $t=T(T(x,y),z)$ is perpendicular to the whole triple. Substitution and cyclicity give $S(t)=0$. A live $z$ perpendicular also to $T(x,y)$ would force the same square to be positive.

An [executable model](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TurnModel.lean) uses three signed step pairs and the sum of squares. Three probes determine the deflection. This witnesses consistency. The dimension proof assumes no coordinates, multiplication table or formula for the magnitude of a deflection.

## What repetition cannot build {#span}

[T] Start with any finite list of mutually perpendicular live programs. Allow the empty program, concatenation, undo, substitution by equivalent histories and extraction of any realizable integer root. Precisely, from programs $a,b$ already built, allow any program $w$ satisfying, for integers $n>0,m$ and every probe $t$,
$$
nK(w,t)=mK(a,t)+K(b,t).
$$
Only the first coefficient has to be positive. The second may have either sign.

A program can be built **exactly when** its pair response vanishes against every probe perpendicular to the initial list. There is a constructive alternative. Remove projections successively, multiplying by each direction's square before subtracting. If the residual is silent, run the steps backwards to obtain a construction. Otherwise the residual itself is an executable probe that detects the missing component.

Hence the two input programs alone cannot generate a live transverse deflection under these operations. This is a statement about closure of the chosen pair. The source may use other commands from the same alphabet.

[T] Let $\bar x,\bar y$ undo $x,y$. For every probe $t$,
$$
K(\bar x,\bar y)=K(x,y),\qquad
K(T(\bar x,\bar y),t)=K(T(x,y),t).
$$
Reversing every direction preserves the entire table of pairings. Yet the deflection of the reversed pair agrees with the original deflection and cannot undo it when live. A rule determined solely by this table and respecting all its symmetries cannot choose an oriented deflection. This identifies a property of interactions to seek independently of distances.

## Where seven differs {#seven}

[T] The oriented lines $123,145,176,246,257,347,365$ fix signs on the basis directions of the Fano plane. The axis tests for cyclicity, sign reversal and transversality pass. On $1,2,4,7$ the three Jacobi terms each equal $+1$. Over all $7^4=2401$ ordered quadruples the absolute residual is three exactly for four distinct labels with bitwise XOR zero. It is zero otherwise.

Under cyclicity and additivity, six verified rows of this table against all probes and a nonzero square on the seventh direction suffice. The residual is then $3S(e_7)$. This distinguishes a specific deflection law. Seven functional classes of a source do not by themselves specify spatial axes.

## Five measurements for two observers {#five}

[P] Instruments $s,t$ use the same finite alphabet. They may have different internal states. Each satisfies exchange, has a reachable minimum and sees at least one live direction. For each command the same restoration program works at the respective starts. Fix the units in advance and check the deflection laws on the pooled channel $q=s+t$.

Choose any live perpendicular pair $x,y$ on this channel and set $z=T(x,y)$. Measure five numbers on the first instrument.
$$
\begin{aligned}
&K_s(z,x),\qquad K_s(z,y),\qquad K_s(T(z,x),x),\\
&K_s(T(zy,x),zy),\qquad K_s(T(zx,y),zx).
\end{aligned}
$$

[T] All five vanish **if and only if** the observers share a geometry with cubic growth for both. There are positive integers $p,r$ such that for all histories $u,v$
$$
pD_s(u,v)=rD_t(u,v).
$$
The observers also agree on which histories are distinguishable by any future experiment. Raw readings can still differ after the distance scales agree.

The key is that a live direction cannot hide in a sum of two nonnegative squares. An undo transfers every equality between rows of the pooled pair response to each instrument. Consider the difference
$$
F(a,b)=S_s(z)K_q(a,b)-S_q(z)K_s(a,b).
$$
The first two tests make row $z$ vanish on a full frame. The third and fourth clear row $T(z,x)$. The fifth completes the check for $T(z,y)$. Integer repetition and undo clear projections without dividing programs into fractions. Additivity propagates zeros to all programs. An instrument that sees even one live direction must see the reference.

[T] Give the same machine positive diagonal weights $(1,2,1)$ and $(2,1,2)$ on the squared coordinates. All distinguishability classes agree. The readings add to three times the sum of squares on every word. Yet deflecting the sum of the first two axes by the third yields longitudinal contributions of $-2$ and $+2$. A pooled reading misses both errors.

[P] In a [control experiment](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/TurnSweep.lean) the first instrument has a symmetric matrix with diagonal entries in $\{3,4\}$ and off-diagonal entries in $\{-1,0,1\}$. The second completes it to $7I$. Strict diagonal dominance and positive diagonals make both positive definite. Of 216 pairs two passed and 214 disagreed. Checks at 24 additional positions per pair gave the same decisions. Omitting each measurement in turn yielded $4,4,4,2,2$ false agreements. This establishes the role of each test in this set. The shortest possible experiment remains a separate question.

## When deflection is unavailable {#comparison}

[T] Under the four properties and a shared complete finite alphabet, proportional squared distances are equivalent to agreement on the ordering of all program squares, including ties. Without a deflection law the dimension remains open.

A finite criterion is also available. Choose a reference $e$ with $S_s(e)>0$. Let the integer $R$ bound both reference squares and the first instrument's square of each program of length at most two. Set
$$
N=(2R+1)R^2+1.
$$
For each word $w$ of length at most two and each $0\le m\le NR+1$ compare within each instrument
$$
S(e^m)\le S(w^N).
$$
Agreement on all answers is necessary and sufficient. Squares of repeated programs grow quadratically in the repeat count. This grid separates distinct possible ratios of integer readings. The single and paired words then determine the entire form. If all single-command squares vanish on the first instrument, agreement requires the same of the second.

Agreement on individual axis lengths leaves cross terms free. Even on a two-dimensional plane the squared length $x^2+y^2+2cxy$ is positive definite for $-1<c<1$ and gives the same unit lengths for both axes. A sum probe reads $2+2c$ and resolves the ambiguity.

## What remains to be tested in nature {#scope}

A [source with cascades](./interaction-and-orientation#interaction) realizes deflection and supplies its laws. For a connected system obeying pulse cancellation and reciprocity, a [routing fork](./interaction-and-orientation#dimension) predicts a third direction. The [five-measurement protocol](../../reference/falsifiability#observer-test) remains available for other sources.

A finite sample of short histories alone cannot certify [laws on all continuations](./dimension-and-causality#boundary). A physical derivation must identify such a source independently of the expected dimension, relate commands to displacements of bodies and test stability across scales and [signal propagation](./dimension-and-causality#front).

[Müller and Masanes](https://arxiv.org/abs/1206.0630) study dimensionality through minimal direction carriers and continuous reversible interaction. The [classical cross product problem](https://arxiv.org/abs/1212.3515) imposes length and orthogonality rules in a real vector space. The starting quantities here are outcomes of finite programs. Growth, proportionality of distances and physical interpretation have distinct requirements.

[Proofs and reproduction](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#source-selection-and-common-observers) include the general Lean theorems, parametric Verum steps and numerical controls.
