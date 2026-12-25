---
title: When does a rule become a law?
description: Selection by future experiments, self-application and changes of scale. A sharp bound for compositions of arbitrary depth.
---

A signal advances one step if a command opens a gate. Now let the command act on itself before the next step. Can two devices with different gates become indistinguishable from far away? And will the agreement survive if each device uses the result of one experiment to set up the next?

There are three different tests. Can we forget a distinction without losing a future prediction? Does the same rule describe the system at a coarser resolution? Can a long calculation amplify differences too small to see in a single step? The third test can overturn a verdict based on the first two at finite precision.

For an arbitrary action table, [where does a threshold come from?](./source-selection) The same question determines which instruments can distinguish two sources while keeping them running.

[Convergence across orders](#common-limit) · [Changes of scale](#scale-transport) · [Limiting algebra](#latin) · [Feedback and order](#feedback-order)

## Which distinctions must survive? {#interval}

[T] Take the action $m(a,x)$ of [Actica](./first-event#pair) and the update $d(x)$ actually selected by [Autogeny](./selective-symmetry#production). Keep them separate. A resource can realize a successor other than the diagonal $m(x,x)$. Specify which pairs $E$ a proposed description must identify and which readings must remain predictable. This choice defines the question.

[T] Close $E$ under equivalence, substitution in **either** input of $m$ and application of $d$. Call the resulting relation $\operatorname{Cg}(E)$. At the other end let $F$ identify states that agree on every protected reading after every finite word of $m(a,-)$, $m(-,x)$ and $d$, including the empty word. Among congruences $R$, the admissible laws are exactly the interval

$$
\operatorname{Cg}(E)\ \subseteq\ R\ \subseteq\ F .
$$

[T] Each surviving identification gives executable operations on classes. The same reasoning handles repeated inputs and self-application by replacing the two occurrences in turn. A solution exists exactly when $E\subseteq F$. It is unique exactly when both ends coincide. With decidable readings one distinguishing word refutes a proposed pair, and absence of any such word suffices. For Boolean readings and at most $N$ pairwise distinguishable histories, depth $\max(0,N-2)$ suffices. This bounds word length. An infinite alphabet may still require infinitely many tests.

[T] When the required pairs include production versus update and update versus diagonal, the witnessed resource implements self-application on classes. Two successive quotients by nested admissible relations give the same class as the direct projection. For distinct carriers, comparing just their generators suffices for all expressions if both maps into a common system preserve action and update. Dropping either input role or the selected update can hide a failure.

For example, let one operation copy a hidden bit into an instruction register and another expose the register. Repeating either operation alone may leave the two initial reports identical. Executing the instruction and then exposing it separates them. This is how a mixed experiment removes a candidate law.

## Do different orders leave the same distinctions? {#common-limit}

Two switches control a pair of bits. One copies the first bit to both positions. The other copies the second. After any nonempty sequence the possible outputs are exactly $00$ and $11$. Yet one first switch keeps $01$ apart from $00$ and the other merges them. Even **the same set of final states** can encode different facts about the past.

[P] Fix a nonempty family of total deterministic actions on a nonempty carrier. Every finite sequence must be available. Choose the states before the comparison. They may already be [classes of future responses](#interval). For a word $w$, let $wx$ denote its result on $x$. Compare the partition of **initial** states induced by equality of results. Convergence here means that all sufficiently long words induce exactly the same partition. The actual outputs may continue to move.

Distinguish two relations.

$$
C(x,y)\iff\exists w\; wx=wy,\qquad
E(x,y)\iff\exists n\;\forall w,\ |w|\ge n\Rightarrow wx=wy.
$$

$C$ asks whether one experiment can erase a difference. $E$ asks whether every sufficiently long experiment must erase it. The switches show that $C$ can even fail transitivity. The pairs $00,01$ and $01,11$ can merge, but $00,11$ cannot. In contrast, $E$ is always an equivalence preserved by each action.

### Exact finite criterion {#finite-test}

**[T]** For $N$ states and a finite menu the following conditions are equivalent.

1. All sufficiently long words induce the same partition.
2. $C=E$.
3. Every action permutes the classes of $E$.

When they hold, the common partition is $E$ and every word of length at least $N-1$ already induces it. This is the best general bound.

**Proof.** Write $E_n$ for agreement after all words of length at least $n$. Start with equality. To obtain $E_{n+1}$, require the two successors under each possible first command to agree under $E_n$. Each strict change merges classes. Equality of consecutive partitions ends the recursion, so $E_{N-1}=E$. The chain of $N$ states with one command taking each state down one level until it reaches zero attains the bound.

If all long words agree on a partition, any collision can be extended into that range. Thus $C\subseteq E$. Conversely, this inclusion makes every collision a pair in $E$, and beyond the bound every pair in $E$ collides. Equivalently, if applying the same action puts two states in one class, they were already in one class. This is cancellation on classes. Iterating cancellation removes a whole word. On a finite set an injective action is a permutation.

The [executable test](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ScaleWitness.lean) checks cancellation at the [stabilization depth](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ScaleDepth.lean). The [proof on classes](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ScaleTail.lean) gives a further constraint. Every exact change of description with injective target actions must identify every pair in $E$. When the criterion holds, the quotient by $E$ retains the most information among all such descriptions.

**Two limits of the statement.** One repeatable injective command, including an idle command, makes $E$ equality. Then a single merging command precludes convergence. On an infinite carrier, subtract one down to zero on the natural numbers. Every pair eventually agrees, yet no finite depth works for all inputs. [Controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaScaleExamples.lean)

### A local test even on an infinite carrier {#arbitrary-scale}

**[T]** Fix a proposed depth $n$ and retain the nonempty action menu. A single law decides whether all words of length at least $n$ already induce the same partition.

$$
\forall a,x,y,\qquad E_n(ax,ay)\ \Longrightarrow\ E_n(x,y).
$$

This checks every command separately. Merely finding $E_n=E_{n+1}$ is weaker. It checks whether **all** commands together lose a pair. A single command could still erase what another keeps.

To prove sufficiency, once a word merges a pair, remove its commands from the end using the displayed implication. The starting pair belongs to $E_n$, so every word of length at least $n$ merges it. For necessity, compare a word beginning with $a$ and followed by $n$ actions with any word of length at least $n$. The common partition gives the implication. This [equivalence](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ScaleLimit.lean) requires no size bound. On an infinite domain the quantified check may itself require a proof.

### What survives without convergence? {#least-image}

**[T]** The rank of a word counts its distinct outputs. On a finite carrier choose a word of least rank. Prefixing and appending arbitrary words cannot increase this rank. No continuation can merge two members of the resulting image, since the rank would drop below the minimum. Each continuation therefore gives a bijection from the current image onto the next. This is the [minimum-rank argument from synchronization theory](https://arxiv.org/pdf/1511.03184#page=32).

The [construction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ScaleImage.lean) supplies an inverse between the two images. It need not be an executable reverse command. A history can avoid all minimum-rank words. If the [common partition exists](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ScaleLimit.lean), every minimum-rank word already induces it. Indeed, any pair in $E$ left distinct in its image would have to merge under a continuation.

### Two kinds of scale change {#scale-transport}

**[T] Grouping actions.** Replace commands by nonempty blocks of length at most $k$. Require every string of at least $k$ commands to begin with some allowed block. Parsing need not be unique. Both $C$ and $E$ are unchanged. A merging word can be padded to a block boundary. A word of length at least $kn$ admits at least $n$ successive blocks. Thus a uniform merger after $n$ blocks persists at the finer scale. The converse uses the positive block lengths. All blocks of a fixed positive length also preserve minimum rank. The clock phase can still disappear. A flip and an idle command look identical at two steps.

**[T] Grouping states.** Let $q$ be onto and satisfy $q(ax)=a'(q(x))$ for each declared command, keeping its label. For the finite system, the exact test is

$$
q(x)=q(y)\quad\Longrightarrow\quad E(x,y).
$$

Under this condition and only then, the induced map on persistent classes is bijective and intertwines every action. If the coarse outputs agree eventually, append at most $N-1$ more steps to erase the remaining difference in each fibre. In the other direction every fine agreement projects. [Time and state proofs](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ScaleBlocks.lean)

### The action can itself be an input {#latin}

[P] In the [object-level interface](/docs/reference/premises#scale-scope), admit all three kinds of contexts $m(a,-)$, $m(-,x)$ and the supplied update $d$. A physical source must justify the availability of both input roles and the resources for the update.

**[T]** On a finite nonempty carrier the common partition exists precisely when on the classes of $E$ the product is a **quasigroup** and the update is a permutation. Given any two of command, operand and result, there is exactly one value of the third. This follows by applying the permutation criterion to rows and columns. Substituting in the two positions successively makes the product well defined on classes. Every map preserving both operations into such a system factors uniquely through the projection. [Proof and factorization](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaScaleLaw.lean)

**A family with the same limit.** Take any such product and update on $Y$. Attach a nonempty register $H$. On pairs use

$$
((a,i),(x,j))\mapsto(m(a,x),p(a,x)),\qquad
(x,j)\mapsto(d(x),r(x)).
$$

Every choice of the register and the two writing rules gives the same persistent dynamics on $Y$. One step removes the old register value in every context. The first component separates all different initial values of $Y$ forever. This construction allows arbitrary rewrites, but rules out feedback from the old register. A register that can affect the first component has to pass the general test.

**What the foundations leave open.** With the same identity update and the same organizational reading of one bit, exclusive OR passes and conjunction fails. Both products have [paid realizations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaScaleExamples.lean) in the strict interface. The comparison uses the indicated payload sector. The full implementation also has depth and control data. Even requiring self-application as update leaves several widths. The [nonzero-address operation](./retention#trace-paid) has bijective rows and columns and fixes its diagonal at every positive binary width. Neither a particular dimension nor an associative product follows.

[Independent composition test](/docs/reference/falsifiability#scale-census) · [Verum proofs](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ScaleTail.vr) · [Finite controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ScaleTailControls.vr)

## Can choosing the order create a common law? {#feedback-order}

Two devices have the same two buttons. In each round both buttons must be pressed once. The only freedom is which one goes first. Can that freedom do the work of an eraser even when each button can be undone?

**A test with three positions.** Let $A$ exchange 0 and 1. Let $B$ send $0,1,2$ to $2,0,1$ respectively. The word $AB$ means $A$ first. It exchanges 1 and 2. The other order exchanges 0 and 2. Any fixed sequence of orders keeps the three starts distinct. Now read one bit before the round. Use $BA$ at 2 and $AB$ elsewhere. The three paths are

$$
0\to0\to0,\qquad 1\to2\to0,\qquad 2\to0\to0 .
$$

[T] No single round suffices even with full sensing. If the device keeps the sequence of order bits, the final position and that sequence jointly determine the start. Run the chosen permutations backwards. This separates equality of the controlled states from equality of the complete records. [Example](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/OrderLab.lean) · [Reconstruction of the input](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/OrderDynamics.lean)

### Deriving the law before choosing a controller {#order-law}

[T] Fix the tests that the law must support. Each primitive command must act on classes, interchanging adjacent commands must leave the class unchanged in every future context, and one complete round must keep different classes distinct. These requirements select a unique finest description up to renaming.

1. Identify $A(Bx)$ with $B(Ax)$ for every $x$. Close under equivalence and both commands. Adjacent interchanges generate all permutations of a word. The resulting classes support commuting actions. Write $D$ for their common round.
2. On these classes identify $u,v$ exactly when $D^n u=D^n v$ for some $n\ge0$. Either command transports this equality to another such equality, since both commute with $D$. If the next two classes coincide in this description, they already agree after one more round. This gives injectivity.

Call the resulting map $q$ and its round $T$. Every description meeting the three requirements factors uniquely through $q$, with both commands preserved. This construction works on infinite sets too. It can leave just one class. Order independence in [abelian networks](https://arxiv.org/abs/1309.3445) follows from local commutation rules. Here the primitive commands may disagree, and the first step determines exactly what must be identified. [Interchanges](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/OrderQuotient.lean) · [Universal property](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/OrderDynamics.lean)

**Different sources, same motion.** Attach the three positions above to any system with injective update $T$. Advance that system only on $A$. In a second implementation both buttons reset the position to 0, with the same external update. In both cases the construction recovers precisely equality of the external coordinate. One device needs feedback, the other needs one fixed round. The common motion can itself be periodic. Erasing the transients does not select a unique motion for nature.

### When can the source realize that description? {#order-realization}

[T] Write $F$ for the actual round. A stationary rule reads $h(x)$ and picks one of the two orders. Success at depth $n$ means

$$
F^n x=F^n y\quad\Longleftrightarrow\quad q(x)=q(y).
$$

The equivalence then holds at every later depth since $qF=Tq$ and $T$ is injective. This also covers sampling at any positive block length after convergence. On $N>0$ finite states it suffices to test $N-1$ rounds. Each strict change merges classes, and equality at consecutive depths stops further changes.

**Exact sensor test.** Seek nested sets $R_0\subseteq\cdots\subseteq R_n=X$. The first contains at most one representative per class. For each sensor value there must be **one** order taking every matching state in every $R_i$ into $R_{\max(i-1,0)}$. This includes keeping the first set inside itself. A successful rule supplies these sets as $R_i=F^{n-i}(X)$. Conversely, any such sets yield a rule by checking the two orders on each whole sensor fibre. The rule never reads the index $i$. [Construction and converse](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/OrderBands.lean)

With full sensing it suffices that each state has some path of length $n$ into the same thin set and each member has a step back into that set. Choose a step along a shortest path and a staying step inside. With injective branches, a sensor that can already be read from $q$ alone cannot merge any two states. The controller must use a distinction that will disappear from the final law. [Reachability](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/OrderReach.lean)

### How much internal rhythm does the source need? {#order-period}

[T] Allow auxiliary memory and full sensing. At a common positive depth $d$, a merger is possible precisely when one can choose a single endpoint per class reachable in exactly $d$ rounds from every member. Necessity follows by taking actual endpoints. For sufficiency give the source a cyclic register of $d$ positions. With $j$ rounds left, choose a branch that still allows arrival in $j-1$ rounds. Injectivity of the projected motion prevents a wrong class from reaching the same endpoint. From any initial phase a complete block finishes within $2d-1$ rounds. The surviving description includes the phase. The argument does not provide a physical clock for free. [Compilation and obstruction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/OrderPhase.lean)

**A sharp family.** On a ring of $2k+1$ sites take $A(x)=2x$ and $B(x)=x/2+1$ modulo $2k+1$. Division uses the inverse of doubling. The orders advance by one or two sites, so interchange identifies all sites. To merge sites while retaining an autonomous phase of period $p$, one needs exactly

$$
p_{\min}=k+1 .
$$

A return of the phase after merger forces a closed walk of length $p$ on the ring. For $1\le p\le k$ the displacement lies between $p$ and $2p$, too short to return. Conversely the sites $0,2,\ldots,2k$ followed by 0 form a cycle of length $k+1$. Each initial site can reach its required place on this cycle in $2k$ rounds, since all displacements from $2k$ to $4k$ are available. The full sensing test produces one stationary rule on position and phase. One named command advances the phase in either order. [Sharp bound in Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/OrderRotor.lean)

**Where memory is powerless.** Two orders can protect a distinction that the individual commands need not respect. No controller confined to these rounds can remove it. The [finite tests](/docs/reference/falsifiability#order-census) include this failure, successful switching, and a frozen phase control. The [strict realization](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOrderLoop.lean) checks the cost and organization of the two pulses. [Scope](/docs/reference/premises#order-scope)

### Does the observed dynamics itself require feedback? {#endogenous-feedback}

[T] Start with a deterministic update $F$ on a finite nonempty state space $X$ and a reading $h$. No controller or clock is given. Discard $|X|-1$ steps, enough for every start to lie on a cycle. Include all starts. Let $d$ be the least positive window length for which equal windows always give equal next readings. One can find it by comparing the attainable words, with $d\le |X|$.

Write two such words followed by their next symbols as $aub$ and $a'ub'$ with the same middle $u$ of length $d-1$. Then

$$
a=a'\quad\Longleftrightarrow\quad b=b'.
$$

Forward prediction gives one implication. For the converse, the shift on attained windows is onto because each has a predecessor on a cycle. It is therefore one-to-one. If $d>1$, minimality forces an actual pair with different first and last symbols. With binary readings the [return law](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EndogenousFeedback.lean) becomes $b=a\oplus g(u)$. Even when only one value of the oldest bit occurs, its observed successor fixes the correction on that middle. No prediction is certified for a missing combination.

At a fixed current reading, an exact predictive record must distinguish precisely the different attainable pasts of length $d-1$ or refine that partition. A shorter past can merge distinct futures. The [memory criterion and binary correction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EndogenousCarrier.lean) concern the recurrent part. A transient can erase information before any such return.

**What actually controls the actions?** Give two independently executable commands and compare both orders with $F$ on each state. A stationary switch using $h$ realizes $F$ exactly when each state permits at least one order and no two states with equal readings demand opposite orders. Feedback is necessary within this menu only if some states force each direction. The [construction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EndogenousCells.lean) leaves the true implementation unidentified where both orders agree. A return law alone does not establish a switch. [Physical test with the same contacts](./bond-genesis#memory-direction).

### Who programmed the address? {#pulse-diagonal}

[T] On a [faithful binary preparation system](./bond-genesis#pulse-cube), take one fixed sequence of preparation pulses. Suppose that it preserves the minimum cost of returning to the reference on every input. It fixes the reference, since only the reference costs zero. It commutes with every preparation, so it fixes every accessible state. **Such a sequence cannot even produce an active exchange.**

Now allow the current state to select a sequence. For any proposed evolution $C$, store at address $x$ a path back to the reference followed by a path to $C(x)$. Each row, held fixed, still commutes with every other row and cancels itself on repetition. Self-application executes $C$ exactly. If the return cost is conserved, this same table realizes all thirteen Actica clauses and a certified Autogeny update with that cost as its organization. The preparation addresses act on the same states as the diagonal update. The construction assigns a unit resource witness per production and makes no prediction about its physical supply.

This [joint realization and obstruction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPulseSource.lean) shows where an explanation could become circular. The whole law can enter through the state-to-address assignment. An independent constraint on that assignment needs a separate test. Even a single material state is compatible with the formal clauses. The growth of the abstract action levels does not guarantee a changing material reading. [Test for physical control](./from-action-to-physics#pulse-contact).

## Which action survives a change of order? {#contact-law}

[P] Send a probe through $a$ and then $b$. Write $A=L_a$, $B=L_b$, with the rightmost factor acting first. The organization we ask the pair to reproduce is the whole transformation $BA$ of external probes. Retain the second participant and let it act on the first. The ordered pair becomes $(b,L_b(a))$. This contact arrangement and the choice of what is conserved are experimental hypotheses.

[T] If the offspring acts by $C$, reproduction requires $CB=BA$. For reversible $B$ this fixes **one response** $C=BAB^{-1}$. It can be built from the two original actions and the inverse. It need not have a unique material name. No table of desired future responses enters this construction.

In the [joint realization](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactFormation.lean) the same operation evaluates contacts in Actica and produces pairs in Autogeny. A positive resource is required per step. The existence of a reproduction certificate for this organization is equivalent to

$$
L_{L_a(b)}(L_a(x))=L_a(L_b(x)).
$$

There is an independent test. Apply the crossing $(a,b)\mapsto(L_a(b),a)$ to three participants, first on positions 1–2, then 2–3, then 1–2. Compare with the opposite sequence 2–3, 1–2, 2–3. Agreement on every triple is equivalent to the displayed law. This is the familiar braid relation. With reversible rows the algebra is a rack. See [Szymik and Vik, §1](https://arxiv.org/pdf/2111.08998#page=3). Agreement on this overlap does not settle arbitrary schedules.

### Can two participants select one action without a leader? {#contact-choice}

[P] Assume $A^2=B^2=1$. Use the same finite [contact recipe](./bond-genesis#contact-growth) on the pair in both orders. A neutral choice must give exactly the same transformation of probes. The recipe has no other participants or participant-specific constants.

[T] **A neutral action exists exactly when $T=BA$ has an odd return on all probes at once. Whenever it exists it is unique.** For different responses it differs from both. A permutation of infinite order has no such return.

Run the two orders in parallel, renewing each pair by the same contact. At round $n$ the second responses are $T^nB$ and $T^{-n}A$. Equality holds exactly when $T^{2n+1}=1$. If the least positive period $m$ is odd, the first agreement occurs at $(m-1)/2$. If it is even, agreement is impossible. A [controller](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ContactDecision.lean) can compare responses on a separating panel and hold the first agreement. It is never given $m$. Failure to agree by a deadline alone proves no impossibility.

**Why branching cannot do better at finding a different neutral response.** Index actions by $R_i=T^iA$, so the seeds have indices 0 and 1. Contact replaces indices $i,j$ by $2i-j$. Reversing the inputs replaces $i$ by $1-i$ throughout any recipe. Equality requires $2i-1$ to be a period. If $i,j$ both work, $2(i-j)$ and the odd number $2i-1$ are periods. Their integer multiples imply that $i-j$ is a period too. Hence both recipes give the same action. This is an existence and uniqueness result, with no assertion of minimum circuit depth. The reflection formula also occurs in [Bergman's analysis of trajectories, §3](https://arxiv.org/pdf/2006.00641#page=5).

[Integer orbit](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ContactOrbit.lean) · [All finite recipes](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ContactChoice.lean) · [Construction on probes](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ContactRealization.lean) · [Physical test](./from-action-to-physics#contact-probe).

## Can conservation itself be tested by motion? {#return-law}

The pair can come back intact after several encounters while changing its effect at the first one. A sharper test lets a probe encounter a moving marker. **Can every probe return together with the marker and its next turn?** The test asks for a return to the starting state. It never compares the two transformations.

[P] Take a finite set of $N$ states. The same states serve as participants, marker positions and probe inputs. Choose two participants $a,b$ with $A=L_a$, $B=L_b$ and $A^2=B^2=1$. From $a$ every state must be reachable by these actions. For each $z$ and $s\in\{a,b\}$ prepare the two repeatable routes
$$
G=L_s L_z,\qquad H=L_{L_s(z)} L_s.
$$
Start the marker at $a$. On each step a probe at the marker takes $H$, every other probe takes $G$. The marker moves alternately by $A,B$, starting with $A$, independently of the probe. Only the probe, marker and next turn carry over. Start a separate run for every probe input. Each may take its own positive number of steps to return.

[T] **All runs return exactly when every row is a bijection preserving the operation.** In this setting every row then squares to the identity. The entire pair law follows from at most $2N$ ordered pair settings. The number of initial probe runs is at most $2N^2$. Run lengths are separate.

1. Suppose $G$ is onto and the marker is at $d$. If $H(d)\ne G(d)$, some other input $u$ has $G(u)=H(d)$. The two joint states merge in one step. Two different points on cycles of a deterministic map cannot merge. Thus $H(d)=G(d)$. Now the whole slice follows $G$, so all probe values reach the next marker position and still lie on cycles. No fresh preparation there is needed.
2. On a finite set the alternating marker is reversible. Every visited position has both a predecessor and a successor along the cycle. They give the two neighbours under the generators. The marker therefore visits exactly the component of $a$. For bijective $G$ the converse follows by taking a common multiple of the probe and marker return times. This argument allows arbitrary $H$.
3. **Why is the first step applicable to unknown rows?** Start with $z=a$. Whenever $L_z^2=1$, the reference route is bijective. The scan forces $L_{L_s(z)}=L_s L_z L_s$, another involution. Follow paths from $a$ to obtain the property for every row. The tests now show that both generators preserve the operation. Conjugation carries this property along the same paths. Hence $CB=BA$ for every renewed pair, including pairs outside the test list.

There is a further consequence. As soon as the transport law holds, **a path from $a$ to $b$ alone guarantees a neutral action**. Along this path the response starts at index zero. Conjugation by either seed takes an even index $j$ to $-j$ or $2-j$. At $b$ the same response has index one. Thus $R_{2k}=R_1$ for some integer $k$, giving an odd return of $BA$. No period was put into the scan.

[Moving marker](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EncounterScan.lean) · [Generation and odd return](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EncounterGeneration.lean) · [Actica and Autogeny](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaEncounter.lean) · [Access to a contact](./bond-genesis#joint-access) · [Single-pulse comparison](./from-action-to-physics#one-socket) · [Limits](/docs/reference/premises#route-limits).

## Can one step force a joint return? {#joint-law}

Imagine making a list of all pairs of readings possible immediately after an encounter. Apply the same action to both readings. **Does the resulting pair still occur on the list for that setting?** Another preparation may supply it. This test uses no clock and waits for no return.

[P] Take a finite nonempty table. Every state can reach every other by a word in the available rows. Prepare every marker and probe input $(d,x)$ for each fixed ordered setting $(z,s)$. Keep the routes $G,H$ above. Here the marker always advances by the second actor. The entire step is
$$
F_{zs}(d,x)=(L_s d,\ \begin{cases}H x&x=d\\ G x&x\ne d.\end{cases})
$$
Write $I_{zs}$ for its image. Call the list closed if $(u,v)\in I_{zs}$ implies $(L_t u,L_t v)\in I_{zs}$ for every $t$. Test each setting separately.

[T] **Closure is equivalent to the following inclusive alternative.** Either every starting pair returns under its own fixed step after some positive number of repetitions, or all actions commute. In the commuting case joint return holds exactly when all rows coincide. Thus a single observed dependence on order makes closure a necessary and sufficient test for joint return. Joint return itself is equivalent to bijective rows and $H=G$ at every setting.

1. The marker projection of each closed list contains one point and all its successors. It covers the whole set. Every row is therefore onto and, by finiteness, bijective.
2. At marker output $L_s d$ the only possible missing probe is $G d$. It is missing precisely if $H d\ne G d$. A full list at one marker propagates to every marker, since common actions permute probe values. Hence a defect leaves exactly one missing probe at **every** marker.
3. Common actions must carry these missing entries to one another. The missing probe as a function of the marker is $K=L_s L_z L_s^{-1}$. It commutes with every row, in particular with $L_s$, so $K=L_z$. A defect is possible only for an actor commuting with every row.
4. Start with an actor that fails to commute with some row. It has no defect for any second actor. Its successor has row $L_{L_s z}=L_s L_z L_s^{-1}$. If this commuted with every row, commuting with $L_s$ alone would make it equal to the original row, a contradiction. Reachability spreads the conclusion to the entire table. The step now acts by two permutations and the pair returns.

Conversely a returning pair has a predecessor, so every list is full. If all rows commute, transitivity already makes each row onto by propagation of its image. Common actions then preserve the coincidence test and commute with both routes, giving closure. Transport in this branch says $L_{L_s z}=L_z$, hence transitivity forces equal rows.

[Proof of the missing entry argument](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/OrbitImage.lean) · [Exact alternative](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/OrbitReturn.lean) · [Reproduction of the record](/docs/reference/premises#joint-record) · [Finding the two actors](./bond-genesis#pair-graph).

## When can a source forget the order of two histories? {#block-order}

Keep the actions inside each history in their original order. Include a length $n$ in the set $\mathcal{D}$ of admissible lengths if exchanging **any two** histories of exactly that length leaves every final probe unchanged. This is precisely the condition for reproducing their effect from a [record missing one bit](/docs/reference/premises#order-record).

[T] For reversible actions, if a least positive admissible length $h$ exists, then

$$
n\in\mathcal{D}\quad\Longleftrightarrow\quad h\mid n.
$$

Split a multiple into blocks of length $h$ and move them past each other. For the converse, take admissible lengths $n>0$ and $m+n$. Repeat one reference action $A$ to form $R=A^n$. Compare $R$ with $L_s A^{n-1}$. The two commute, so cancellation of the common prefix shows that $R$ commutes with every single action. Append $R$ to each of two arbitrary histories of length $m$. Their extended effects commute. Move the copies of $R$ together and cancel $R^2$. The length $m$ is admissible. Subtracting the largest multiple of $h$ now leaves an admissible remainder, necessarily zero. This argument needs neither a geometry nor a finite state space.

[T] On a reachable transport table with [production from two participants](./bond-genesis#degree-origin), a single comparison on all probes decides admissibility of length two. Write $A=L_a$, $B=L_b$. If $A^2$ commutes with $BA$, every row has the same central square $C$. The four seed products commute because $AA=BB=C$ and $(AB)(BA)=(BA)(AB)=C^2$. Transport expresses every generated row as a conjugate. In a word for that row replace each inverse $U^{-1}$ of a seed by $UC^{-1}$. The number of seed letters stays odd. A product of two such rows therefore splits into commuting pairs and powers of $C$.

If single actions sometimes fail to commute, this gives **exactly the even lengths**. For every odd length some pair of histories changes the response on some probe. An independent [phase test](./from-action-to-physics#common-phase) is still needed to infer the geometry.

[Propagation from the seeds](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ContactScale.lean) · [Divisibility proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ContactBlocks.lean) · [Reproduction at arbitrary lengths](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactScale.lean).

## Which return times does a source inherit? {#inherited-period}

Let $A=L_a$ and $B=L_b$. Compare the response of the second participant with its initial response after repeated exposure to the first. One can perform this experiment without holding the first carrier fixed. Apply the first participant simultaneously to itself and its partner,

$$
(x,y)\longmapsto (L_x x,L_x y).
$$

Transport gives $L_{L_x x}=L_x$. Thus the acting response persists and the second carrier after $k$ rounds is $A^k b$. Starting the marker at the actor gives exactly the same two readings under the [certified record](/docs/reference/premises#joint-record). A finite reversible table permits a search up to the carrier's first return. The response may return earlier.

[T] Under reversible transport, mutual reachability and production of all rows from $a,b$, for every $k$,

$$
L_{A^k b}=B
\quad\Longleftrightarrow\quad
A^k B=B A^k
\quad\Longleftrightarrow\quad
\forall s,t,\ L_s^k=L_t^k.
$$

Indeed $A^k$ already commutes with $A$. Commutation with $B$ extends by conjugation to all generated rows. Moving $a$ to any actor therefore preserves its entire power. Conversely a common power commutes with each actor. It may move a carrier while preserving its response.

The right side is independent of the generating pair. Even the actual Autogeny renewal $(a,b)\mapsto(b,L_b a)$ preserves the measured first period at every generation. A map commuting with $B$ and $BAB^{-1}$ commutes with $A$ too. This is a statement about the exposure experiment begun **after** renewal. The two operations count different steps. Waiting for more generations or changing the generating pair cannot shorten the period.

### Same carriers, arbitrary periods {#return-family}

[T] For every integer $h\ge 2$ put $N=2^h-1$. On the same residues modulo $N$ and with the same initial pair $(0,1)$, compare

$$
L_s x=2x-s,\qquad L'_s x=2s-x.
$$

Exchange the roles of the two inputs and the first return changes from $h$ to two. Both laws satisfy all thirteen Actica clauses in the contact realization, injective naming, distinct rows, joint and full contact reproduction, sensitivity to order, production and equal-age meeting.

Both multipliers are invertible because $N$ is odd. Choosing the actor reaches any target in one step. From neighbouring residues the action produces the next residue. Under the first law, after $k$ pulses the second participant has response index $2^k$. It returns at $h$. For $0 < k < h$ we have $1 < 2^k < N$. The second law reflects twice to the starting point. The formula constructs countermodels. It does not prescribe a size for a physical source.

The first response return and the [least length at which all blocks commute](#block-order) are different tests. A common power addresses repeated exposure to one actor. Arbitrary histories can mix actors.

[Self-contact and register](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnSource.lean) · [Invariant](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnInvariant.lean) · [All periods](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnFamily.lean) · [Selection](./bond-genesis#return-selection).

## Where does competition begin? {#shared-place}

A successor can preserve its organization without leaving a second copy. Even two sources that can each make a copy need not compete. The [independent population comparison](/docs/reference/premises#growth-premises) gives them separate resources. Here the same temporary carrier can be used by either source.

[T] In the [reserve dynamics](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/InquiryReserve.lean) a copy consumes one blank, recycling frees one. With no supply or recycling inside one contact, either request fits alone and the two fail together **exactly when one blank remains**. With zero blanks the obstacle is present even in isolation. With two blanks the two requests can coexist. The sources must still reach the same blank during overlapping occupancy. A count alone says nothing about contact.

[P] At a common opportunity each of two templates can use the place if its present response can replace its reference in every probe continuation behind the same injective partner. This requirement reduces by cancellation to a full response match. Assume that the comparison is implemented, its results arrive together, and the local device has only two request bits. It is deterministic, treats the two ports interchangeably, never grants an absent request or two simultaneous copies, and serves a sole request. A successful copy occupies the blank until release before the next opportunity. Copies do not enter the next contest.

[T] On a double request swapping the ports leaves the input fixed. Symmetry forces equal decisions. Exclusivity then forces both to wait. Serving a tie requires some additional distinction, for instance an earlier arrival, a persistent turn bit or a random input. Recycling permits the site to repeat this operation with one blank. Its total number of uses can grow while the number of live copies at the end of each round stays fixed.

### What protects a line against every supply pattern? {#supply-order}

Start the clocks together at a return and count pulses from one. Let $x_i,y_i$ indicate agreement of the two responses and $s_i$ the availability of the site. At a tie the two lose one opportunity each. Thus the difference between the counts of actual grants by pulse $n$ is exactly

$$
G_x(n)-G_y(n)=\sum_{i=1}^n s_i(x_i-y_i).
$$

This identity needs no independence or periodicity. With first return periods $p,q$, and a third contact of period $d$ opening the site on its own returns, it becomes

$$
G_x(n)-G_y(n)=
\left\lfloor\frac{n}{\operatorname{lcm}(d,p)}\right\rfloor-
\left\lfloor\frac{n}{\operatorname{lcm}(d,q)}\right\rfloor .
$$

[T] The first source never falls behind **at any horizon under any availability pattern** exactly when $p$ divides $q$. Then every opportunity for the second is also one for the first. If divisibility fails, use a separate copy of the second clock as the gate. The first can never win alone and the second wins by pulse $q$. The [family of sources](#return-family) realizes $q=p+1$ for every $p\ge 2$. Consequently no first period enjoys universal protection.

For periods two and three over six pulses a continuously available site gives two grants against one. Opening it only on returns of the third-pulse clock gives zero against one. These are counts of **temporary uses**. Inferring differential population growth requires following which copies survive and obtain resources next. Changing the relative starting phases, storing denied requests or resolving ties in another way changes the experiment.

[Lean derivation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSharedContact.lean) · [Experimental controls](/docs/reference/falsifiability#shared-test) · [Causal access to the stop](./bond-genesis#control-cut).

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

## Which conditions does a source renew by its own action? {#reproduction}

Suppose a source passes the [persistence test](./selection-of-dynamics#endogenous-selection). A pump can keep circulating a fluid while depending on a valve that it never repairs. What can we infer from the circulation itself?

**[P] An independent balance at each port.** Fix the boundary and a common unit before recording. Measure the transfers $F_{ij}$ from port $i$ to port $j$ and the losses $\ell_i$. Both are nonnegative integers determined by the current reading. The source withdraws before receiving. At every step require

$$
a_i=\ell_i+\sum_j F_{ij}\le s_i,\qquad b_i=\sum_j F_{ji},
\qquad s'_i+a_i=s_i+b_i .
$$

This excludes replenishment across the boundary. A missing power supply or a controller omitted from a predictive reading invalidates the corresponding physical interpretation. Fitting transfers to changes of stock alone would not test the law.

**[T] Why feedback becomes necessary.** Summing over ports cancels all transfers. On the recurrent part of the run the total returns, so every loss vanishes. Each port sends as much as it receives over a period. For a used edge $i\to j$, take all ports reachable from $j$ along used edges. Nothing leaves that set. If $i$ lay outside, the set would receive a strictly positive net inflow, contradicting balance. Hence a [return path](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaStockCircuit.lean) exists. The [actual run](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSelfSupply.lean) traverses its links in the required order, possibly on successive laps. This need not return the same individual particle.

**How much must be present first?** At each port describe a recorded block by its least starting stock and the resulting final stock. The [composition rule](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaStockWord.lean) follows by matching the output of one block to the input of the next. Here $z_+=\max(z,0)$.

$$
(a,b)\,;\,(c,d)=\bigl(a+(c-b)_+,\ d+(b-c)_+\bigr).
$$

All other feasible pairs add the same surplus at both ends. For a whole lap starting at the detected phase the result is $(m_i,m_i)$ at each port. Activity requires at least one positive $m_i$. Every positive requirement is drawn on and replenished. This computes the minimum for the recorded transfers. The source may decline to make them at that minimum.

**[T] One autonomous lap decides the test.** Prepare a state $y$ of the same source. Let $L$ be the detected period and $D_t(y)$ the full array of transfers and losses on step $t$ from $y$. Denote the reference lap by $D_t^*$. The following [criterion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRebuilt.lean) is exact.

$$
\operatorname{Regenerates}(y)
\quad\Longleftrightarrow\quad
r(y)=m\ \land\ \forall\,0\le t<L,\ D_t(y)=D_t^* .
$$

On the left, activity persists, each lap repeats the routing and restores the starting stocks, and each port reaches zero between withdrawal and receipt at least once per lap. The ports may empty at different times. On the right, no command is replayed externally. The first match forces a return by balance. Predictive completeness then forces every later match. A positive surplus would prevent that port from ever emptying during the lap.

The [support removal experiment](../../reference/falsifiability#support-trial) separates these claims. The necessity proved here concerns the routes of a sustained, closed process. The law does not explain why the process started, why these are the available actions, or how an unmeasured condition is produced.

### Can the working stock form from a different preparation? {#formation}

Start a second run from $z$ without altering the law of action. Can it ever enter the fully renewing mode at the chosen phase? The [decision procedure and start-up balance](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaFormation.lean) require no extra assumption about determination of the next reading. Under the stated metering law, $s_i+b_i-a_i$ already fixes it.

**[T]** Find the first return in the second run. Test each position strictly before the returning endpoint for the minimum $m$ and a match over the following $L$ steps. A success is necessary and sufficient for eventual entry. Every later candidate repeats an earlier reading with the same future. The test also catches a failure to *reach* a minimum that would work if prepared externally.

If entry occurs at step $t$, summing the local balance up to that point gives

$$
\sum_i r_i(z)=\sum_i m_i+\sum_{k=0}^{t-1}\sum_i\ell_i(k).
$$

If every port with $m_i>0$ started empty, then $t>0$. Some port with $m_j=0$ had to carry stock initially. Each initially empty working port must receive strictly more than it sends during start-up. For example, one unit can move from a third cell into the first and then shuttle between the first two forever. The circulation pattern forms internally. Its initial unit has a separate origin.

## Where does local balance come from? {#stock-origin}

Can the stock at a port be inferred without starting with a balance equation? Run different programs from the same preparation. Record each transfer at both ends and any loss at the paying end. Ask whether all these histories can be financed by one initial advance per port.

**[P] Operations and scope.** Each command applies the binary action to the current state. Any finite word is allowed. Returning to the same complete preparation allows the same program to be repeated with the same transfers. A clock, reservoir or controller that affects the result belongs inside this preparation. We work with finitely many ports and one kind of quantity. It admits associative, commutative addition with zero, cancellation and exact comparison by a remainder. Repeating any fixed positive portion eventually exceeds any fixed amount. The scale may still be arbitrarily divisible.

For a word $w$ from the reference preparation $o$, write $D_i(w)$ and $C_i(w)$ for the total debits and credits. The next command $a$ in the current state $x$ withdraws $d_i(a,x)$ before it deposits $c_i(a,x)$. No receipt comes from outside the declared transfers. The independent [prefix test](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaStockReturn.lean) is

$$
\exists B\ \forall w,a,i:\qquad D_i(w)+d_i(a,x)\le B_i+C_i(w),\qquad x=w(o).
$$

The same finite $B$ must cover every duration and every program. Increasing the advance with the duration would change the claim.

**[T] From one-sided solvency to exact equality.** Repeat a word that returns to $o$. A strictly positive deficit at any port eventually exceeds its advance. Hence each port receives at least as much as it pays. [Counting the two ends](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaStockPool.lean) of each transfer shows that the total received cannot exceed the total paid. Consequently every port balances on every such return, and the return incurs no loss.

Now suppose every reachable preparation can return to $o$. Close two histories ending at the same $x$ with the same return word. Cancelling the common tail proves that the remainder defined below is independent of the history.

$$
D_i(w)+V_i(x)=B_i+C_i(w).
$$

Append one command. [The local law follows](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaStockBasis.lean)

$$
d_i(a,x)\le V_i(x),\qquad
d_i(a,x)+V_i(A(a,x))=V_i(x)+c_i(a,x).
$$

Conversely, these equations imply the prefix test with $B_i=V_i(o)$. The advance fixes the reference level. An independent stock gauge must agree on one preparation path to each state. The other paths then test the prediction. A display alternating between one and two with zero transfers illustrates why this calibration matters.

**Where necessity ends.** In a returnable sector every reachable action can be closed into a loop. Permanent dissipation there contradicts the joint premises. Outside such a sector two paths can merge with different residuals, with no way of repeating the discrepancy. The [countermodels](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaStockWitness.lean) also include an active two-phase source sending one unit in the same direction forever. Its organization persists in the sense of the Autogeny certificate. No local stock can account for that record. Thus the Actica embedding and persistence of a phase do not supply the finite advance.

[When a unit exists](./selection-of-dynamics#stock-unit) · [Which transfers can be recovered](../../reference/falsifiability#transfer-layout)

## How long must a source pay its way? {#access-horizon}

A machine can move a unit out and back indefinitely on its usual cycle. One extra command can leave its rhythm intact and drain one port on each repetition. Can we tell which machine we have without operating it forever?

**[P] What the observer can ask.** Keep the action, boundary, scale and payment order of the [prefix test](#stock-origin). From repeatable preparations, measure both the debit and the receipt at each port for each possible next command. Include commands other than self-application. Identify two histories if these answers agree after every common continuation. Call the result a predictive class. This use of Autogeny retains the consequences of actions that the instrument can detect. Hidden routes can still differ.

**[T] Required distinctions.** Any record whose current code determines the answers and whose code can be updated on each command must separate different predictive classes. Otherwise the same code would give two answers after the same continuation. Conversely appending a command to a class is well defined. If a list of length $N$ covers all reachable classes, continuations of length below $N^2$ suffice to compare two histories. A longer experiment revisits a pair of classes. Deleting the intervening segment preserves both final answers. The [proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAccessProfile.lean) allows infinitely many underlying states. The cover needs independent justification. A quiet sample cannot establish it.

**[T] Exact test for an advance.** With the same cover, a proposed $B$ finances every program exactly when both tests pass.

1. For each prefix of length below $N$, the next withdrawal fits before its receipt.
2. For each decomposition $uv$ with $0<|v|$ and $|u|+|v|\le N$, compare the classes after $u$ and $uv$. If equal, the debits and receipts on $v$ must balance separately at each port.

A deficit repeats with identical readings even if the underlying state never returns. Paired transfers exclude a surplus without a deficit elsewhere. Conversely every long prefix contains such a balanced segment within its first $N$ steps. [Deleting it](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAccessLoop.lean) preserves the next payment test.

**When does any finite advance exist?** Keep test 2. The remaining necessary and sufficient condition is a common upper bound $b$ on individual withdrawals at reachable states. Necessity follows by summing all port accounts. No withdrawal can exceed the total initial advance. For sufficiency, $Nb$ at each port covers test 1. This is a safe allowance. Test 1 also checks smaller proposals. With finitely many representative preparations and debit options the [bound follows by addition](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAccessReserve.lean). An unlimited menu of immediately refunded deposits shows why one predictive class and perfectly balanced cycles alone do not suffice.

**[T] Return from every reachable class.** Return is available exactly when every forward-closed set entered from the start contains the start class. Apply this condition to all futures of the current class. With finitely many classes this is equivalent to the existence of a closed tour visiting them all. A suffix of that tour restores the initial predictions from a known class. A single word that resets every unknown class requires in addition that each pair can be merged by some common word. Alternating phases illustrate [the difference](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReachReturn.lean). With decidable equality on the chosen states and a complete finite menu of transitions, the [search](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnWitness.lean) gives a shortest route or exposes a reachable state that cannot return.

**Checking from one starting point.** Given return, replace test 2 by checking only words from the start that restore its predictions and have length below $2N$. To test a circuit, attach the same return suffix of length below $N$ with and without the circuit. Cancel the shared readings. By the [same argument](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAccessTour.lean), a funded history leaves a unique remainder per port in its predictive class. The local balance law thus holds on accessible classes. Recovering the full microscopic preparation is unnecessary. A finite length bound gives a finite enumeration only with a finite repertoire of commands and readings or verified representatives.

The [active countermodels](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAccessWitness.lean) keep the Actica action and a reproducing Autogeny organization. They independently allow a draining alternative, a funded irreversible latch and a hidden phase. The organizational certificate tracks the phase. It does not certify a material account or a complete instrument. See [the distinguishing intervention](../../reference/falsifiability#access-splice) and [the withdrawal test](./selection-of-dynamics#access-probe).

## When does interaction generate finite predictive memory? {#predictive-memory}

A pulse can disappear from a detector and still be on its way back. How much of the past must a source keep to predict **every** answer it can still obtain?

**[P] The experiment.** Fix a preparation, deterministic actions that can be composed in any finite order, and a family of readings. A refusal, if possible, needs its own response and next state. Actica supplies composition of applications. Autogeny identifies histories by the future distinctions the chosen actions can expose. The apparatus determines which actions and readings count. Here finiteness means a finite list of **attained** predictive classes covering all histories.

**[T] Two independent tests.** For a history $p$, form the row $R_k(p)$ of all readings after continuing it by at most $k$ actions, including the empty continuation. Finite predictive memory exists exactly when some common depth $k$ passes both tests.

1. A finite list of histories represents every possible row at that depth.
2. For every pair of histories, $R_k(p)=R_k(q)$ implies $R_{k+1}(p)=R_{k+1}(q)$.

The second test makes equality of rows stable under each next action. Induction gives agreement at arbitrary depth. Conversely a cover of size $N$ supplies a working depth $N^2$ by [pair deletion](#access-horizon). Repeating a row in a sample settles neither universal test. The [closure proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPredictClosure.lean) allows infinitely many actions and readings. A row itself may require infinitely many tests.

### Deriving the size from contacts {#predictive-wires}

**[P]** Start with all bits zero on a directed network. A command writes either bit at the single input $s$ or copies one bit along one available edge, preserving every other site. Each command is selectable. The single reader sees $d$. The network may be infinite. Equality of sites and adjacency are decidable. Let

$$
C=\{i\mid s\leadsto i\ \land\ i\leadsto d\}.
$$

Walks may revisit a site and may have length zero. A side branch belongs to $C$ if a signal can get back from it to the reader.

**[T] Exact size and recovery.** Three properties are equivalent. The set $C$ has a finite cover. The predictor has a finite cover. One fixed word restores the initial predictions after every possible history. For $m$ distinct sites in $C$ the minimum number of predictive classes is $2^m$, the shortest such reset takes $m$ commands, and any chosen class can be prepared from every past with at most $m^2$ commands. If $C$ is empty the reading is constant.

* Trace a disagreement back from the reader. It must come from a site that could receive a write and can influence the reader. Conversely a sequence of copies carries the bit at any such site to the reader. A probe of depth $k$ sees exactly the bits at directed distance at most $k$ from $d$, with unwritable bits fixed. [Influence](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPredictWire.lean) and [depth](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPredictDepth.lean).
* Order the sites by first visit along input walks. Prepare the last one through its predecessors, then restore those predecessors in reverse order. This [construction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPredictPlan.lean) realizes all patterns through one input. Clearing goes forward, once per site. Any omitted site can retain an isolated one. A finite list of representative histories touches only finitely many sites, so it must cover $C$. [Scope and shortest reset](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPredictScope.lean) and [exact count](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPredictCount.lean).
* With the command history in hand, [replay](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPredictReplay.lean) restores the **entire** store even on an infinite network. Write zeros and repeat only copies whose source was one in the original run. Each replayed copy now propagates zero. The cost never exceeds the history length. This explains how recovery can coexist with unbounded predictive memory.

The [binary action](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPredictSource.lean) uses the command of its left operand on the store of its right operand. Each result carries the next command to flip its own input. Self-application thus renews an alternating organization, and the embedded interventions preserve exactly the predictive classes above. The Autogeny certificate concerns that organization. The ports, availability of commands and local copy law remain explicit premises.

**[T] One edge changes the answer.** Put the input and reader at zero on $0\to1\leftrightarrow2\leftrightarrow\cdots$. There are two classes. Add $1\to0$. Each fixed depth still sees a finite segment, yet no depth suffices. In a bidirectional infinite star read and written at the centre, one step suffices but the rows have no finite cover. The [two obstructions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPredictGate.lean) coexist with the same self-application rule. See [which distinctions survive feedback](./selection-of-dynamics#predictive-renewal) and the [intervention](../../reference/falsifiability#predictive-return).

## How many futures can a physical handoff preserve? {#necessity-return}

Suppose two sources leave the same mark on a receiver. Could a later experiment reveal which source wrote it? The answer depends on what else crosses the boundary. A record of the discarded part of a signal can change the answer even when the signal itself is identical.

**[P] What counts as a faithful handoff.** After a command history $p$, let $R_p$ be the nonempty set of all allowed physical records. The receiver has only its current record and the next command or query. Its response and update relations may have several outcomes. Each call must have an outcome and **every** allowed outcome must be correct. The ideal source has deterministic readings and updates. For the counting results below take exhaustive finite command and query lists and decidable equality of readings.

**[T] Local criterion.** Such a receiver exists exactly when histories sharing a record agree on current readings and, for each occupied record $z$ and command $d$,

$$
\bigcap_{p\,:\,z\in R_p} R_{pd}\ne\varnothing .
$$

Indeed one actual successor must serve every possible origin of $z$. Conversely allow all such common successors. Induction over a continuation shows that a single shared record forces equality of the entire predictive class. This [argument](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaNecessityRelay.lean) is where composition of actions meets the Autogeny criterion of identity by future effects. It needs no finite menu. Pairwise intersections of successor sets alone would miss a three-way conflict.

### A bound set by the return itself {#necessity-division}

**[P] A divisible signal.** Use the [ordered stock scale](#stock-origin) with addition, cancellation, total comparison and the Archimedean property. A signal of size $2c_p\le B$ splits into two parts. The receiver gets the strictly larger part. Every such split, including a zero complement, is possible. Ties are excluded. There is no second record. Hence $R_p=(c_p,2c_p]$. Write $a=c_{\varnothing}>0$. No smallest unit or common absolute error is assumed.

Require one further interaction. After **each** history there must be **some** actual path of this receiver from an allowed $z\in R_p$ to a $t\in R_{\varnothing}$ with $t\le z$. The word and starting record can vary. Intermediate amplification is allowed. This compares endpoint amounts only. It says nothing about the total work spent or a return from every noise realization.

**[T] Exact [return criterion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaNecessityReturn.lean).** For $a\le B$, take the unique $N$ satisfying

$$
2^N a\le B<2^{N+1}a .
$$

A faithful realization with this return exists **if and only if** the following two conditions hold.

1. At most $N$ predictive classes are reachable.
2. From each history a continuation can restore the initial predictive class.

To see why, take the actual return. Its endpoint belongs to the final and initial record sets, so their futures coincide. Its starting amount satisfies $z\ge t>a$. If $c_p<a$, then $z\le 2c_p<2a$ and the starting class already equals the initial one. Otherwise the first doubling of $a$ strictly above $c_p$ lies in $(c_p,2c_p]$. There are only $N$ such marks. Each represents at most one class. Conversely assign the initial class index zero, give each other class a distinct index $i<N$ and use $(2^i a,2^{i+1}a]$. Starting at the upper endpoint, execute a restoring word. Every final record belongs to the initial band and fits within the starting amount. This constructs a relation, with no claim about the efficiency of manufacturing a decoder.

For example, with $B=8a$ there is room for **three classes**. The number counts futures, not bits. Doubling the available stock permits one additional class in this model.

**[T] Ordinary return leaves a loophole.** On the [unfolded ray](./selection-of-dynamics#necessity-twins), encode position $j$ by $(2^{-j-1},2^{-j}]$. A single bounded record survives every allowed split. Every position can return to the origin. The intervals shrink without a common positive lower bound, and there are infinitely many predictive classes. From sufficiently small records, return to the initial band requires net gain. The [counterexample](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaNecessityRelative.lean) uses exact rational amounts. The larger-part rule and the endpoint condition are independently testable physical hypotheses. Actica and Autogeny alone do not select them.

### What if losses have a fixed absolute range? {#necessity-loss}

**[P]** Let the nominal signal be $c_p+u\le B$ for fixed $u>0$. Any amount $0\le r<u$ may be diverted. Only the residual $z$ is recorded, so $R_p=(c_p,c_p+u]$.

**[T]** A faithful receiver exists exactly when the number of predictive classes is at most $M$, where $Mu\le B<(M+1)u$. Every band contains one of $u,2u,\ldots,Mu$. Consecutive disjoint bands realize the converse. No return is required. With at most $m$ auxiliary labels the upper bound is $mM$ provided every residual remains possible with some label. With the **exact** complementary amount, $z+r$ recovers the nominal signal. Even at $B=2u$ a rational signal can then carry the infinite ray using $u=1$ and $c_j=1/(j+1)$. See the [capacity proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaNecessityScale.lean), [two-port control](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaNecessitySplit.lean) and [experimental protocol](../../reference/falsifiability#necessity-trial).

## When can the act of copying serve as a measurement? {#division-probe}

Imagine a source able to set aside a second portion equal to what it keeps. Its own sequence of transfers can answer a new question. After a different division of the same total, which side can still afford that sequence?

**[P] What the apparatus can do.** On the [stock scale](#stock-origin), fix a transfer menu $G$ and a cap $B$. A request for $d\in G$ succeeds on $x$ exactly when there is a remainder $r$ with $x=d+r$. The remainder is unique by cancellation. Both sides use this operation. For every positive $q$ with $2q\le B$, the source can move from $(2q,0)$ to $(q,q)$ by forward transfers. This last requirement concerns **all** affordable sizes. It is stronger than reproduction of a single prepared source. It copies the amount, with no claim about copying an arbitrary organization.

**[T] What the available actions imply.** In a [forward transfer](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaDivisionAccess.lean), precisely the amounts that are finite sums of available portions can be moved, subject to the budget. Thus a successful equal division of $2c$ supplies a word of transfers costing $c$. Fix any such word before testing a new division $x+y=2c$. Use a temporary account on each side. Submit the same requests to both sides. On refusal stop that trial. Undo all successful transfers in reverse order, including the prefix before any refusal.

* If only one side finishes, release its restored amount.
* If both finish, recombine the two restored amounts. No tie is dropped.
* A failed refund is a fault. Only the released amount goes to the receiver. Neither the probe word nor the side that won is available for later prediction.

The [executable comparator](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaDivisionDevice.lean) restores both accounts exactly. A side finishes precisely when it can pay $c$. Both cannot fail. Two successes imply $x=y=c$. A single success picks the strictly larger portion. This derives the comparison from the ability to carry out a common action. The way the apparatus routes a success or tie remains a design condition.

The [complete output set](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaDivisionProbe.lean) is exactly $(c,2c]$. Indeed, for any desired output $z$ in this interval the complementary amount $r$ satisfies $z+r=2c$ and $r<c$. If positive, it can be moved by the word for equal division of $2r$. Zero needs no transfer. This is where replication at smaller scales enters. With another menu, [access in either order](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaDivisionContact.lean) to each unequal pair suffices and is necessary for this range. A common erasure symbol for every attainable tie would instead give a faithful receiver just **one** predictive class if ties are possible after every history.

### Why delivering a signal changes the law of return {#division-delivery}

**[P] Open delivery.** After any history, take any possible record $z$. Supply a fresh sample of that same amount on each trial. An actual command path must deliver an amount in the original output set. Remove the delivered amount. Only the remaining stock carries over. A local transition from signal and reserve $(x,r)$ to $(y,v)$ must satisfy $y+v\le x+r$. There is no other supply. For each history and record, one fixed finite reserve must support batches of every finite length. Paths and amounts may vary even across trials of the same batch. This is an existence requirement. It does not assume a policy that succeeds under every disturbance.

**[T] The endpoint inequality follows.** Let the original nominal amount be $2a>0$. If each delivery $t$ costs at least $z+g$ with $g>0$, then $n$ deliveries require at least $ng$ in reserve. The [batch proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaDivisionBatch.lean) uses the Archimedean property to rule this out. In particular every allowed input must satisfy $z\ge a$ since $t>a$.

There is a subtle boundary. Suppose a later band $(c,2c]$ has $c<a$. Then $a\le 2c$, and $a$ itself is an allowed input. No amount can lie strictly between $c$ and $a$, since it too would be an input below $a$. Consequently the gap from $c$ to $a$ is a least positive portion. Every delivery from $a$ would spend at least this gap. This rules out $c<a$ on both discrete and arbitrarily fine scales, without assuming either case. Starting at the possible input $z=2c$ now gives the required return with $t\le 2a\le z$. Other starting amounts can still be amplified.

**[T] Exact consequence.** Under the finite menus and equality test of the [handoff theorem](#necessity-return), for $0<a\le B$ and $2^N a\le B<2^{N+1}a$, such a realization exists exactly when at most $N$ predictive classes are reachable and each can return to the initial class. The [converse](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaDivisionService.lean) constructs a receiver with **one reserve of size $B$** restored after each delivery, for every history and input. This is an existence result across encodings. It places no uniformity requirement on a particular implementation. Compare the [closed circuit](./selection-of-dynamics#division-cycle) and [open delivery trial](../../reference/falsifiability#division-trial).

## Does reproduction have to work at every smaller scale? {#receiver-scale}

Suppose a device can move two or three units at a time. From a stock of four it can make two equal portions. It can also produce both possible readings, three and four. Ask it to send just one unit and it fails. **The reading hides which side moved.** The same distinction matters for deciding whether a smaller copy can be made.

**[T] When smaller copies are necessary.** Keep the [one-way contacts and refund test](#division-probe). Write $M$ for all finite sums of amounts in $G$, including the empty sum. Equal division of $2c$ is possible exactly when $c\in M$. Now require that for every unequal division of the same stock the winner can be at **either** port, with one common test word. This is [equivalent](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReceiverSmall.lean) to

$$
(0,c]\subseteq M .
$$

For each $0<u<c$ the order that sends the smaller part requires a word costing $u$. Run that word on $2u$ to reproduce the amount there. Conversely, these words also move every larger part up to $2c$ by first moving $c$ and then the remainder. This proves necessity for an experiment that can interchange the two roles. The act of making one copy alone does not impose that experiment.

**[T] What remains without that requirement.** Let $R_c$ be the set of readings actually produced. It may have gaps. For $c,d\in M$ with $0<c\le d$, the [exact overlap law](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReceiverOverlap.lean) is

$$
R_c\cap R_d\ne\varnothing\quad\Longleftrightarrow\quad d<2c .
$$

Each reading lies above its calibration and at most twice that value. If the intervals meet, the common reading $2c$ is real. The first device can recombine a tie. At the second setting the same transfer word run twice moves the winning portion. A receiver that sees only this amount has to predict the same future in both cases.

### Does the result extend to the birth of a copy? {#receiver-carrier}

**[P]** Fix the payload and vary the size of the carrier. In the [integer carrier model](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReceiverCarrier.lean) each occupied place holds $k>0$ units. The donor offers $v$ units of material and one unit for the production step. A legal transfer program must take $(k+v,0)$ to $(k,k)$. The source must keep its content and create an equal readable content in a previously blank, disjoint region. The cost of representing the payload and realizing the controller is outside this accounting.

**[T]** The balance of this birth forces $v=k$. For **every** payload, a birth with some admissible program is possible exactly when $k\in M$. Applying the same argument at every size up to $c$ makes the ability to exchange ports equivalent to births at all those sizes. With transfers of two and three, the same content can be copied on a carrier of size two and cannot be copied at size one, whatever the offer. This counterexample uses the Actica execution and the strict Autogeny birth test together. It concerns smaller preparations of the same content. It supplies no process for shrinking a running source.

### The one extra predictive class {#receiver-boundary}

**[T]** Keep the same command and test assumptions, stock scale and [delivery task](#division-delivery). Allow any menu of transfers. Every output of every allowed division must be accepted. The [exact criterion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReceiverLaw.lean) requires a reproducible reference $a\in M$, room $2a\le B$ and a path back to the initial predictive class from each class. For $2^N a\le B<2^{N+1}a$ the ordinary limit is $N$ classes. The limit becomes $N+1$ exactly when the [individual transfers](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReceiverMenu.lean) satisfy all three conditions.

1. The half $c$ exists, $2c=a$, and $c\in G$.
2. The only permitted positive transfers up to $a$ belong to $\{c,a\}$. The transfer $a$ itself is optional.
3. For every $g>0$ there is a transfer $t\in G$ with $a<t<a+g$.

**Why only one?** Every input must be at least $a$ to cover repeated deliveries. For a calibration below the reference, $2c<a$ is impossible. If $c<a<2c$ its readings overlap the reference, forcing the same predictive class. At $2c=a$ every reading must equal $a$. One more legal cut producing less would rule it out. Higher calibrations are covered by the marks $2a,4a,\ldots,2^Na$ through the overlap law, even if a mark itself is missing from a particular output set.

Every delivery from the boundary has a positive cost above the input. The cheapest surcharge among $m$ actual deliveries costs at most a share of the reserve, hence it must be possible to approach the reference from above. Near it the complementary portion lies strictly between $c$ and $a$. It cannot be sent. A sum of two or more positive transfers exceeding $a$ would be at least $a+c$. The winning portion must therefore be a single allowed transfer. This gives the [necessity proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReceiverBound.lean). Conversely, the [construction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReceiverBuild.lean) assigns ordinary classes to successive doublings, reserving the half for the extra class. It budgets intermediate steps and chooses a payable surcharge for the entire requested batch. A finite menu or a discrete scale excludes the exception.

**[T] A reversal.** On the nonnegative rationals let $a=2$, $B=4$, $G=\{1\}\cup[2,\infty)$. A [two-state cycle](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReceiverEdge.lean) works. The low reading is always two. A reserve of one covers any prescribed positive length $m$ by delivering $2+1/m$ each time from that reading. Add the single allowed transfer $1/2$. Now one and a half is a possible low reading. **No faithful two-class encoding survives at this budget**, even with a different receiver. If the controller may veto the new outcome, the task has changed. The result concerns support of all allowed outcomes, with the horizon announced in advance. It supplies no probability law or infinite-run guarantee. See the [receiver experiment](../../reference/falsifiability#receiver-trial).

## Can one pulse give two sides separate control? {#autonomy-slip}

A machine has a single button. Each press advances both displays. One wraps after three presses, the other after five. Press ten times to advance just the first display by one position. Press six times for the other. Both may move during a command. The relevant test is what each side can still do **after** the command, under every continuation.

**[P] The return experiment.** Start with any deterministic response to one repeated action. Specify two groups of readings, both changed in their predictive class by the first pulse. Two preparations start from the same reference. The left one receives $d$ pulses before the right one joins. Then both receive each pulse. Each side has a sensor whose reference indication coincides exactly with return to its original [predictive class](./selection-of-dynamics#receiver-control). Test before the next pulse, for $h$ tests. The [instrument](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAutonomyDock.lean) records the first successful wait $t<h$, if any. Preparing two ages is an experimental operation. Whether the same pair of readings can be commanded on one machine is a separate question.

**[T] Two observations can supply the commands.** Suppose the tests succeed at delays $d$ and $d+1$, after waits $t$ and $u$. The left side has returns of lengths $d+t$ and $d+1+u$. The right has returns of lengths $t$ and $u$. A return at the origin repeats after every history because all input words are powers of one action. The [following lengths](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAutonomyControl.lean) implement a single step on the indicated side and leave the other side's future unchanged.

$$
L=t+(d+u)u,\qquad R=d+1+u+(t+u-1)(d+t).
$$

For example, $L$ is a sum of right returns. Adding one left return gives $L+(d+1+u)=1+(d+t)+(d+1+u)u$. Thus it has exactly the left effect of one pulse. Both waits cannot vanish since the first pulse changes the left class. Each side can now choose whether to act using its own sensor. Executing either command preserves the other side's reading and decision. The rule that converts a reading into a decision is supplied separately. The construction needs no period estimates and makes no claim of shortest execution.

### What the failed meetings reveal {#autonomy-modulus}

**[T]** Ignore the deadline and write $D$ for the delays that can ever succeed. The [return algebra](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAutonomySlip.lean) gives an unusual converse. Every $d\in D$ is a period of the whole success pattern. Successful waits compose. To cancel a delay, repeat its successful preparation until the extra left displacement is a whole number of left returns. Hence two successes at relatively prime delays already give a success at delay one. That success supplies a joint positive return and a finite cover of the predictive states.

Given any positive joint return $r$, there is a [unique least positive successful delay](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAutonomyPeriod.lean) $g$ satisfying

$$
g\mid r,\qquad D=g\mathbb N,\qquad
\text{Local}\ \Longleftrightarrow\ g=1.
$$

One window of $r$ tests is enough. For [two periodic readings](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAutonomyClock.lean) of periods $a,b>0$, [the modulus](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAutonomyMod.lean) is $\gcd(a,b)$. This identifies the obstruction to [selection by reproduction](./selection-of-dynamics#autonomy-selection). A missed deadline and an impossible meeting have different consequences.

## What can differ when there is only one source? {#individuation-tree}

Take one reading $x$ and one binary action $\star$. Use the same reading three times. Two histories are already possible.

$$
(x\star x)\star x,\qquad x\star(x\star x).
$$

**[T] The test for variety.** At any fixed number of leaves, two trees have different readings exactly when one replacement of the displayed form, somewhere inside a tree of that size, can change the reading of the whole tree. The three arguments of the replacement can themselves be built from the seed. To locate the change, turn each tree into the same fully associated tree and compare consecutive outputs along the path. The [proof in Actica](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaIndividuationTree.lean) needs decidable equality of readings to extract a differing step constructively. The equivalence for agreement needs no such test.

For exact states, **all** evaluations at equal leaf count agree precisely when the operation is associative on the part generated by $x$. For a coarse sensor the surrounding actions matter. They can turn a previously invisible difference into a visible one. Equal leaf count measures uses of the initial value. The same intermediate result can be reused. Nothing here counts units of material.

### How can both histories actually occur? {#individuation-birth}

**[T]** In every [strict birth](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaIndividuationRole.lean) the original region already carried a valid organization before production. The copy region did not. Afterwards their local descriptions agree. Any identical readout of just those descriptions agrees as well. Given a faithful sensor of prior validity, one stored bit distinguishes the histories. Conversely, any distinguishable record with decidable equality lets us recover that bit on this pair. The birth criterion gives the contrast. Access to the contrast is a separate condition.

**[P]** In the [realization](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaIndividuationOrigin.lean), one region contains $x$, the other is blank. An offer of two units pays one unit for the new occupied place and one for production. Each region retains the same description $x$. Its working record combines the previous and current observations if both exist. Otherwise it takes the first observation alone. The two records after birth are therefore $x\star x$ and $x$. Each side combines its own record with the one received, in that order. This realizes both groupings above in the same event without a role label. Swapping the input histories swaps the outputs.

**[T]** If both sides forget participation and keep only the equal descriptions, any deterministic exchange symmetric under interchange keeps them equal. A distinction between the two results at this step requires the three-leaf test to succeed. Failure at three leaves does not exclude a distinction at greater depth for a general action.

This construction supplies a [test of separate agency](./selection-of-dynamics#individuation-agents). It assumes the availability of a blank region, a supplied production step, a local record and an exchange. Whether a physical source has these resources is an [experimental question](../../reference/falsifiability#individuation-trial).

## Physical scope and checks {#scope}

[P] To turn this into a test of a physical source, fix the independently observable steps, supply, readings, grouping and admissible compositions before collecting outcomes. Check the diagonal, displaced inputs and shifted grids. Reserve the neighbouring-input experiment at growing depth for a prediction. Failure there rejects the proposed scale law for that protocol. Actica and Autogeny alone allow different thresholds. They do not select an integer chain, a unique instrument or the laws of the observed Universe.

Related constructions include [syntactic congruences](https://arxiv.org/abs/1804.03011) and [coarse-graining of cellular automata](https://arxiv.org/abs/nlin/0508033). Here the source can act as its own command, and the depth of future composition is an independent experimental variable.

Lean checks the [interval](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaLawInterval.lean), [source](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaLawScale.lean), [exact laws](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/LawRescaling.lean), [limits](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/LawEmergence.lean), [depth](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaLawDepth.lean) and [path criterion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaLawPaths.lean). [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/LawSelection.vr) checks structural transport, rejection, composition across scales and construction from a path with supplied edge witnesses. Integer inequalities and the classification are proved in Lean.
