---
title: When does a rule become a law?
description: Selection by future experiments, self-application and changes of scale. A sharp bound for compositions of arbitrary depth.
---

A signal advances one step if a command opens a gate. Now let the command act on itself before the next step. Can two devices with different gates become indistinguishable from far away? And will the agreement survive if each device uses the result of one experiment to set up the next?

There are three different tests. Can we forget a distinction without losing a future prediction? Does the same rule describe the system at a coarser resolution? Can a long calculation amplify differences too small to see in a single step? The third test can overturn a verdict based on the first two at finite precision.

For an arbitrary action table, [where does a threshold come from?](./source-selection) The same question determines which instruments can distinguish two sources while keeping them running.

## Which distinctions must survive? {#interval}

[T] Take the action $m(a,x)$ of [Actica](./first-event#pair) and the update $d(x)$ actually selected by [Autogeny](./selective-symmetry#production). Keep them separate. A resource can realize a successor other than the diagonal $m(x,x)$. Specify which pairs $E$ a proposed description must identify and which readings must remain predictable. This choice defines the question.

[T] Close $E$ under equivalence, substitution in **either** input of $m$ and application of $d$. Call the resulting relation $\operatorname{Cg}(E)$. At the other end let $F$ identify states that agree on every protected reading after every finite word of $m(a,-)$, $m(-,x)$ and $d$, including the empty word. Among congruences $R$, the admissible laws are exactly the interval

$$
\operatorname{Cg}(E)\ \subseteq\ R\ \subseteq\ F .
$$

[T] Each surviving identification gives executable operations on classes. The same reasoning handles repeated inputs and self-application by replacing the two occurrences in turn. A solution exists exactly when $E\subseteq F$. It is unique exactly when both ends coincide. With decidable readings one distinguishing word refutes a proposed pair, and absence of any such word suffices. For Boolean readings and at most $N$ pairwise distinguishable histories, depth $\max(0,N-2)$ suffices. This bounds word length. An infinite alphabet may still require infinitely many tests.

[T] When the required pairs include production versus update and update versus diagonal, the witnessed resource implements self-application on classes. Two successive quotients by nested admissible relations give the same class as the direct projection. For distinct carriers, comparing just their generators suffices for all expressions if both maps into a common system preserve action and update. Dropping either input role or the selected update can hide a failure.

For example, let one operation copy a hidden bit into an instruction register and another expose the register. Repeating either operation alone may leave the two initial reports identical. Executing the instruction and then exposing it separates them. This is how a mixed experiment removes a candidate law.

## Let the source choose the large-scale table {#exact}

[T] Work inside the [threshold family](./selective-symmetry#family). For **every** function $p:\mathbb Z\to\mathbb Z$ the extended source satisfies the thirteen strict Actica conditions and injective naming. Its interior has the following operation.

$$
m_p(i,j)=j+\mathbf 1_{j<p(i)},\qquad p_k(i)=i+k,\qquad G_k=m_{p_k}.
$$

[T] A concrete Autogeny realization supplies one unit per update, takes the state as its own description and preserves the organization of interior cells. The position remains separately readable. This realizes $i\mapsto m_p(i,i)$ when supplied. An empty resource gives no successor. This construction specifies the mechanism and its supply explicitly.

[T] Start at address $i$ with signal $j$. At every step update the signal by the old address. Let $r=0$ hold the address fixed and $r=1$ update it simultaneously by self-application. Write $B_b(i,j)$ for the signal after $b$ steps. Group positions into cells of width $b\ge1$ and require a single unknown table $H$ to work for all positions and every choice of origin $s$.

$$
q_s(x)=\left\lfloor\frac{x+s}{b}\right\rfloor,\qquad
q_s(B_b(i,j))=H(q_s(i),q_s(j)).
$$

[T] This equation has a complete inverse. For some integer $K$ we must have

$$
H=G_K,\qquad p(i)=i+
\begin{cases}
bK-(b-1),& r=1,\ K>0,\\
bK,& r=0\ \lor\ K\le 0.
\end{cases}
$$

[T] To see why, place both inputs at right cell boundaries. The coarse output increments exactly when the signal moved at least once, determined by the largest threshold visited. This forces the shape of $H$. Now place the signal first where a whole block of increments is necessary, then where even one increment is forbidden. These two tests pin down the microscopic threshold. In the renewing positive branch the address contributes $b-1$ steps before the last comparison.

[T] Two scales of widths $b,d$ compose to width $bd$ with origin $s+bt$ for successive origins $s,t$. If a single coarse step must itself be a threshold gate, the required duration is exactly $b$, as seen by sending a sufficiently low signal through every phase. For the **same** law to survive even one width $b>1$, a held address admits only $G_0$. Renewal admits $G_0$ and $G_1$. Both work at all widths. Only $G_1$ advances on its own diagonal.

[T] A single grid can mislead. At $b=2$ the rule $p(i)=2\lfloor i/2\rfloor$ gives $G_0$ on the aligned grid. Shift by one. Inputs $(1,0)$ and $(2,0)$ now share the same coarse input $(1,0)$ and give different coarse answers, zero and one.

## Can a law emerge from an irregular source? {#limit}

[T] Now allow an arbitrary threshold with $|p(i)-i|\le C$. Define error as the **mean absolute difference** in coarse outputs over $b$ consecutive origins. Require convergence to zero uniformly in both inputs and the starting origin $a$. No distribution over sources or input data enters the test. The key identity counts every crossed boundary once.

$$
\sum_{s=a}^{a+b-1}|q_s(x)-q_s(y)|=|x-y|.
$$

[T] Let $A_n$ be the address after $n$ steps. Clip it to the interval $[j,j+n]$. The signal stays within $C$ of the resulting point. The address can move by at most one. If the signal falls too far behind it must advance. If it gets too far ahead the gate closes. This yields a complete alternative even when the proposed table $H$ is arbitrary.

- **Free motion.** The address updates and $p(i)>i$ everywhere. The only limit is $G_1$, with error at most $C/b$. Alternating offsets one and two give an example.
- **Bounded travel.** From every start the address advances at most $L$ steps in total, with the same $L$ for all starts. The only limit is $G_0$, with error at most $(C+L)/b$. This includes a held address and a renewing one stopped at each even site.
- **Coexistence.** A stop and arbitrarily long moving runs make a common uniform limit impossible. On the diagonal, start a sweep at $a=-i$. Both coarse inputs are zero throughout. A stationary address returns zero and one moving for the whole block returns one. Whatever $H(0,0)$ says, at least one experiment has mean error at least one at every width.

[T] Uniqueness can be tested without assuming a gate. At $i=bx$, $j=by$, the origins from zero through $b-1$ always give $(x,y)$. Two distinct integer answers there cannot both have mean error strictly below one half.

## The experiment that exposes a false law {#depth}

[T] Compose blocks into an expression of depth $h$. Each node acts on the results of two subexpressions. Self-application uses the same expression twice. Compare executing all blocks and then reading the result with reading the inputs and then executing $G_K$ throughout. Use one common origin at every node. If the single-block mean error is bounded by $c/b$ everywhere, the whole expression costs at most $hc/b$. The ideal fine operation

$$
J_K(i,j)=\max\{j,\min(j+b,i+Kb)\}
$$

commutes exactly with every grid projection to $G_K$. Its output changes by at most the larger of the two input errors. Hence depth controls the estimate even if the number of leaves grows exponentially.

[T] The estimate is sharp. Choose $p(i)=i+2$ with renewal. Begin with adjacent positions and combine overlapping neighbours at every level. At each layer the true positions advance by $b+1$, the ideal positions by $b$. The mean error is exactly $h/b$. At depth $b$ every grid reads a gap of one cell. The same source has the same self-motion as $p(i)=i+1$ and the same limiting rule in any fixed-depth test.

## A criterion for arbitrary depth {#paths}

[T] Assume renewal and $p(i)>i$ everywhere. No bound on $p(i)-i$ is needed here. To determine whether **all** expressions at width $b$ have mean error at most $c/b$ against $G_1$, follow a pair of integers. Start anywhere with $x\le u$. At each step choose a threshold visited by the actual address and any endpoint it reaches.

$$
(u,x)\longmapsto (u+b,z),\qquad 0\le t<b,\quad z\le p(x+t).
$$

[T] The bound holds **if and only if** every finite path ends with $x\le u+c$. Every expression produces such a path to its ideal and actual outputs. Conversely every path can be compiled into an expression with actual output $x$ and ideal output at most $u$. To reverse a tick ending at $z$, check whether the threshold reaches $z$. If so take $z-1$ as predecessor. Otherwise take $z$. Reversing a block that visits a sufficient threshold gives a strictly smaller predecessor. Repeating this construction reaches a leaf below the reference bound. A path crossing the bound therefore supplies an actual experiment.

[T] To have a **single** $c$ simultaneously for all widths including one, choose any finite family of jumps $i_\ell\to z_\ell$ with

$$
i_\ell+1<z_\ell\le p(i_\ell),\qquad
z_\ell\le i_{\ell+1}.
$$

[T] The necessary and sufficient condition is

$$
\sum_\ell(z_\ell-i_\ell-1)\le c .
$$

[T] Each block edge can be refined into unit edges. A unit path can discard backtracking by truncating a previous jump at the next departure. Conversely ordinary steps fill every gap between disjoint jumps. Thus the largest total excess, or its unbounded growth, decides the estimate. If all enhancements fit inside $[L,U]$ in the sense that $p(i)\le i+1$ or $L\le i$ and $p(i)\le U+1$, then $c=U-L$ suffices. A defect at one site can disappear even in arbitrarily deep compositions. A repeated defect may remain visible. A common rate across all widths is stronger than convergence alone.

## How doubling the scale can hide a failure {#resonance}

[T] Keep the same renewing source and use all grid origins. Change only the block width. Let the even addresses have one extra unit of reach.

$$
p(i)=i+1+\mathbf 1_{i\bmod 2=0}.
$$

[T] At **every even width** the mean error against $G_1$ is at most $1/b$ for every expression, regardless of its depth. Round the reference position $u$ up to the nearest even integer $q(u)$. If $x\le q(u)$, the last possible threshold is sampled at or below $q(u)+b-1$. That boundary address is odd, so no threshold can exceed $q(u)+b=q(u+b)$. The barrier renews itself.

[T] At **every odd width** there is no finite error bound uniform in depth. Start at zero. From an even $x$ the last comparison is at even $x+b-1$, so the path can reach $x+b+1$, again even. The reference advances by just $b$. Every repetition adds one to the gap. The construction above turns the path into an expression. In particular, averaging over origins does not remove this effect.

[P] Testing widths $2,4,8,\ldots$ alone would miss this failure at every stage. Preselect neighbouring widths $2^n$ and $2^n+1$ and grow the number of reuses along with the width. The [barrier and recurrence proofs](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaLawPhase.lean) also apply to sources without period two.

A finite error bound for each fixed depth need not control all depths. Even a displacement of $1/m$ per step tends to zero at each fixed depth as $m$ grows, yet gives unit error after $m$ aligned steps. A uniform claim must specify how the accumulated errors are bounded.

## Physical scope and checks {#scope}

[P] To turn this into a test of a physical source, fix the independently observable steps, supply, readings, grouping and admissible compositions before collecting outcomes. Check the diagonal, displaced inputs and shifted grids. Reserve the neighbouring-input experiment at growing depth for a prediction. Failure there rejects the proposed scale law for that protocol. Actica and Autogeny alone allow different thresholds. They do not select an integer chain, a unique instrument or the laws of the observed Universe.

Related constructions include [syntactic congruences](https://arxiv.org/abs/1804.03011) and [coarse-graining of cellular automata](https://arxiv.org/abs/nlin/0508033). Here the source can act as its own command, and the depth of future composition is an independent experimental variable.

Lean checks the [interval](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaLawInterval.lean), [source](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaLawScale.lean), [exact laws](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/LawRescaling.lean), [limits](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/LawEmergence.lean), [depth](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaLawDepth.lean) and [path criterion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaLawPaths.lean). [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/LawSelection.vr) checks structural transport, rejection, composition across scales and construction from a path with supplied edge witnesses. Integer inequalities and the classification are proved in Lean.
