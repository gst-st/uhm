---
sidebar_position: 5
title: "Hypermathematics and the limit of signed multiplication"
description: "Three binary grades admit a unique sign law up to a change of basis. Two closed triangles obstruct a fourth independent bit."
---

# How many independent binary distinctions can this product support?

Write the result of combining two addresses as their bitwise sum. Keep one real coefficient at each address. A product of two basis elements reaches just one address with coefficient $+1$ or $-1$. Ask that the product of two signed pairs of distinct basis elements never vanish.

The answer is at most **three independent bits**, hence at most seven nonzero addresses. At the maximum, fixing a unit leaves only the freedom to change basis signs. The [obstruction](#линейная-несовместность) uses fifteen comparisons of products. The [uniqueness proof](#единственность-калибровки) explains why calibrating a basis is enough.

The restriction on cancellations carries physical content only if an experiment actually needs these pairs to remain distinguishable. A memory that merely stores bit strings has no such limit. Nor does existence of a maximum require a source to attain it. [Admission of actions](./admission-of-actions) · [Choice of seven](./why-seven)

[From actions to signs](#carrier-law) · [When one reading per line is necessary](#repeat-test) · [What amplitudes change](#поглощение)

## §1. Layer zero: the distinction {#слой-различения}

Use the two-element set $\Omega=\{\bot,\top\}$ as the alphabet of a single distinction. This is also the truth-value object of $\mathbf{Set}$. Connecting this binary test to a physical operation on a preparation is a further premise.

The binary alphabet is a model choice. Actica admits evaluations whose reports may have more than two values. To represent a family of reports by bits one must specify which tests recover them.

## §2. A doubling rule {#зеркальный-функтор}

Given an algebra $A$ with conjugation $x\mapsto\bar x$, the Cayley–Dickson construction forms

$$
\mathrm{CD}(A) = A \oplus A, \qquad (a,b)(c,d) = (ac - \bar{d}b,\; da + b\bar{c}), \qquad \overline{(a,b)} = (\bar{a}, -b).
$$

The displayed multiplication and conjugation define a particular doubling rule. Reading it as self-observation is a modelling choice. Each double carries an extra binary grading coordinate.

**Lemma 1 (the tower is the cube of distinctions) [T].** For every $k \geq 0$, the $k$-fold Cayley–Dickson algebra $\mathrm{CD}^k(\mathbb{R})$ has a basis $\{e_a\}$ indexed by $a \in \Omega^k = (\mathbb{Z}/2)^k$ with

$$
e_a e_b = F(a,b)\, e_{a \oplus b}, \qquad F(a,b) \in \{+1, -1\},
$$

where $\oplus$ is bitwise XOR. That is: $\mathrm{CD}^k(\mathbb{R})$ is exactly the **twisted group algebra** $\mathbb{R}_F[\Omega^k]$ of the group of $k$ independent distinctions — the multiplication *is* XOR of distinction-vectors, decorated by a sign field $F$.

*Proof.* Induction on $k$: writing bottom/top halves of $\mathrm{CD}(A)$ as grades $(a,0)$ and $(a,1)$, the four block-cases of the CD product each produce a single signed basis element with XOR-additive index (machine-verified for $k \leq 4$ at every entry). The sign field $F$ is read off the recursion. $\square$

The $2^k$ addresses label a basis. The algebra contains real linear combinations of those basis elements. Counting addresses thus measures the size of a frame, not the cardinality of the state space.

## §3. Independence and changes of sign {#закон-объёмов}

**Theorem (the volume law, T-278) [T].** In $\mathrm{CD}^k(\mathbb{R}) = \mathbb{R}_F[\Omega^k]$ for every viable stage $k \leq 3$, the three structural laws fail *exactly* on $\mathbb{F}_2$-linearly-independent tuples of grades:

| Law (arity $r$) | Statement on basis | Fails iff | Geometric meaning |
|---|---|---|---|
| conjugation ($r{=}1$) | $\bar{e}_a = -e_a$ | $\operatorname{rank}\{a\} = 1$ (i.e. $a \neq 0$) | the 1-volume form |
| commutativity ($r{=}2$) | $e_a e_b = -e_b e_a$ | $\operatorname{rank}\{a,b\} = 2$ | the 2-volume form |
| associativity ($r{=}3$) | $(e_a e_b)e_c = -\,e_a(e_b e_c)$ | $\operatorname{rank}\{a,b,c\} = 3$ | the 3-volume form |

For three-bit grades the sign comparing the two bracketings is $\Phi(a,b,c)=(-1)^{\det_{\mathbb F_2}(a,b,c)}$. Here $\Phi$ denotes the associator sign, separately from the integration score of a density matrix.

These tests concern homogeneous basis elements. Arbitrary sums need not associate or anticommute. For example, multiplying $1+e_a$ by $e_b$ in the two orders retains the same $e_b$ term even when $e_a$ and $e_b$ anticommute.

## §4. The last norm-composing stage {#терминальное-зеркало}

Here a viable stage means one whose chosen positive norm satisfies $N(xy)=N(x)N(y)$. This excludes zero divisors. Positivity of a norm alone says nothing about the product, as the direct-product counterexample in [T-244](/docs/applied/coherence-cybernetics/syndrome-calculus#отбор-знака) shows. The Cayley–Dickson construction continues beyond the last stage satisfying norm composition.

**Theorem (viability boundary; Hurwitz 1898) [T].** Composition holds at stages $k = 0,1,2,3$ ($\mathbb{R}, \mathbb{C}, \mathbb{H}, \mathbb{O}$) and at no further stage. The sedenions $\mathrm{CD}^4(\mathbb{R})$ contain zero divisors — machine witness: $(e_1 + e_{10})(e_4 - e_{15}) = 0$.

At the last norm-composing stage the number of nonzero addresses is

$$
|\Omega^3 \setminus \{0\}| = 2^3 - 1 = 7,
$$

The points and triples $\{a,b,a\oplus b\}$ are the [Fano plane](/docs/core/foundations/mathematical-foundations#алгебра). Its incidence permutations form $GL(3,2)$. The continuous automorphism group of the octonion multiplication is $G_2$ and generically mixes the coordinate axes. [Octonion algebra](/docs/proofs/minimality/theorem-octonionic-derivation)

**T-277, within the stated tower.** Choosing the last stage with a positive multiplicative norm yields seven nonzero grades. Identifying that address with the dimension of a complex physical state space, or postulating that a physical system reaches the maximal stage, requires additional evidence. [Historical septicity assumption](/docs/core/foundations/axiom-septicity) · [Operational test](/docs/core/foundations/operational-processes#address)

### The arithmetic of viability: what the base field must afford {#уровень-поля}

For Cayley–Dickson stages $k\le3$ over a field $K$ of characteristic different from two, the standard norm is a composition form. It has a nontrivial zero precisely when $-1$ is a sum of at most $2^k-1$ squares in $K$ (divide by one nonzero squared coordinate). Division on these stages is equivalent to anisotropy, hence to field level $s(K)\ge 2^k$, with $s(K)=\infty$ if there is no such sum. At $k=4$ the real sedenions already have zero divisors despite their positive sum-of-squares size. The composition premise matters.

**Ordered-field assumptions (T-284, T-286).** A Dedekind-complete ordered field is isomorphic to $\mathbb R$. Requiring every continuous self-map of a closed interval to have a fixed point imposes a substantive completeness condition. For instance on the rational interval $[0,1]$ use $(x+1)/2$ below the irrational cut $1/\sqrt2$ and $x/2$ above. This continuous rational self-map has no fixed point. In contrast the identity on the same interval has a fixed point. Closure of one chosen self-model thus leaves the scalar field undetermined. Putting a particular physical system under the stronger universal requirement remains open. [Historical fixed-point comparison](/docs/core/dynamics/gap-thermodynamics#неподвижная-точка-лавера)

## §5. What a change of signs preserves {#гипер-категория}

Write $F(i,x)=(-1)^{f(i,x)}$. All sums of addresses and exponents below are binary. Replacing $e_x$ by $(-1)^{p(x)}e_x$ with $p(0)=0$ adds $p(i)+p(x)+p(i+x)$ to $f(i,x)$. These terms cancel in the associator exponent
$$
\alpha(i,j,k)=f(i,j)+f(i+j,k)+f(j,k)+f(i,j+k).
$$
The five terms of the pentagon cancel in pairs after expanding each associator. That identity holds for every sign table. It cannot select which products preserve a norm. An arbitrary two-variable twist can change $\alpha$ and has more freedom than a change of basis.

### When does an action have to carry a sign? {#carrier-law}

Two known preparations receive the same command. They arrive together, without labels telling which came first. A receiver needs to reproduce a different effect for each command. Can it do so from this pair alone? This question can be decided before introducing amplitudes.

**[P] Visible switches.** At a reference port $o$, switch $S_x$ takes the display to $x$. Use one switch per port and check that $S_o$ does nothing. For every pair and every starting port, test
$$
S_x S_y S_x S_y z=z.
$$
**[T]** Taking $y=o$ gives involutions. Each product is its own inverse, hence the switches commute. Acting on the origin now gives $S_{S_x y}z=S_x S_y z$. Scan a complete finite list of ports. Each switch reaching outside the set already generated makes a disjoint copy of that set. An intersection would put the new switch inside by cancellation. The scan constructs a binary address for every port, with $S_i x=i+x$. Both the width $k$ and the coordinates are outputs of the scan. This test concerns the display. A hidden state need not return with it.

**[P] Resolving a port.** A second probe assigns a nonnegative integer level and separates states within each port. Any state can be moved to any other while preserving strict betweenness within a port, allowing reversal. Two preparations at the origin are distinguishable. The reference actions $T_i$ lift the visible switches, preserve distinctions and include the identity at zero.

**[T]** No level can lie strictly between two others at the same port. Otherwise take a triple with least middle level and move its middle state to the lower one. The image would be a triple with a lower middle. Transporting the two preparations therefore exhausts every port. Call the transported pair $L(x,0),L(x,1)$. An injective action permutes the pair. Measure which member receives the first input. The second output is then fixed by
$$
T_i L(x,b)=L(i+x,f(i,x)+b),\qquad f(0,x)=f(i,0)=0.
$$
The least-level argument uses well-foundedness. Integer levels extending without bound in both directions admit translations preserving betweenness and have no such minimum.

**When a preparation can act.** Check that $L(i,0)$ acts by $T_i$ and that $L(i,1)$ reaches the same visible port with a distinguishable result on every input. The second command must take the remaining slot. Thus
$$
L(i,a)L(x,b)=L(i+x,a+b+f(i,x)).
$$
Writing $L(x,b)$ as $(-1)^b e_x$ gives the signed basis law. Adding real amplitudes and extending by bilinearity still require a superposition experiment.

**Why the four signs are linked.** For two different commands $i,j$, ordered outputs already distinguish them. A collision after swapping can only come from input ports $u=x+i,v=x+j$. With input polarities $p,q$ it requires
$$
f(i,u)+p=f(j,v)+q,\qquad f(i,v)+q=f(j,u)+p.
$$
These equations have a solution exactly when the four entries sum to zero. Set $p=0$ and solve the first for $q$. Consequently reproducing distinct effects from the unordered pair is **equivalent** to odd parity on every such rectangle. The receiver tries both matchings, computes the displacement from the first input and checks both outputs. Any successful match gives the same command. If an independent tag survives, or two commands may have the same effect, this argument no longer forces the signs. At three bits every valid table has $\alpha(1,2,4)=1$. The two bracketings differ in sign, even though composition of maps is associative.

**What the foundations allow.** In a common model of all thirteen Actica conditions let $d=(x,b)$ and set
$$
(m,i,a)\cdot(n,x,b)=(n+m,i+x,a+b+f(i,x)).
$$
Any table with zero axes works. At resource one the self-description $(1,0,0)$ advances depth and preserves the entire label $d$, satisfying the Autogeny reproduction certificate. The certificate tests the label, with no extra validity or goal restriction. In the unsigned case $f=0$, the identity and the shift by $i\ne0$ give the same unordered pair on $(0,0),(i,0)$. In the three-bit case all sixteen tables below admit the receiver. The difference is **which effect must survive a loss of information**. Ordinary self-reproduction alone leaves that choice open.

[Switches](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/PortChart.lean) · [Polarity and recovery](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ActionPolarity.lean) · [Strict source and reproduction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCarrier.lean) · [Verum, local identities](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/CarrierLaw.vr)

### When renewal forces the signs {#effect-renewal}

Instead of asking the receiver to identify a command, let the source change it. Under reproduction a switch $i$ becomes $F(i)$. An independent mode bit is preserved as the organization. Test each command on the same known pair of inputs. Keep the mode and the two outputs without their order. The update $F$ is deterministic and common to all pairs. No other record influences later tests.

**[T]** Join two switches when some input pair gives the same unordered outputs. In the [strict source](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaEffectPair.lean) the record is complete for all later experiments exactly when $F$ takes the same value at both ends of every such edge. Indeed the next port reads $F(i)$ directly. Conversely that port together with the mode determines every later response. Hence $F$ is constant on each connected component of this graph.

Suppose every switch occurs again as a possible successor. This means $F$ is onto. On a finite set a merger would leave at least one switch without a predecessor. The graph therefore has no edges. By the [crossed-output test](#carrier-law) the rectangle sums must all be odd. Conversely, if they are odd, **any permutation** of the switches works. Their names need not stay fixed. This gives exactly the sixteen tables at three bits and none at four within this model.

Two controls delimit the claim. For unsigned shifts, commands $i,j$ give the same unordered outputs on the two positive inputs at $i,j$. Every pair conflicts. Only a constant update works. Such a reset preserves the independent mode, advances the depth and can run indefinitely with continued supply. Only one setting is passed on. External controls can still select every address. More generally the [return theorem](/docs/core/foundations/retention#effect-return) gives the separation test even without an update defined on switch names, if each tested phase is reached after a repeat and a common experiment measures the displacement.

**How much extra information changes the conclusion?** Given input ports $u,v$, a received pair leaves at most two candidate switches, $i$ and $i+u+v$. One bit saying whether the true switch is the smaller candidate suffices in a fixed ordering of addresses. The sender needs the input gap $u+v$. A tag computed from the command alone must separate every edge of the conflict graph. For unsigned shifts this requires a different tag for every command. [Lean, the tag and its decoder](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/PairAmbiguity.lean) · [Verum, finite controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EffectControls.vr)

### What survives when some switches disappear? {#repertoire-rank}

There are two ways to investigate renewal. With a [closed account of physical storage](/docs/core/foundations/retention#repertoire-cost), a shortage of hidden states rules out mergers. Together with completeness of the unordered pair this already forces the rectangle test. If storage is unknown, the interactions themselves can reveal exactly which addresses merge.

**[P] Transport of an interaction.** Keep the complete unordered channel above. Apply command $i$ to port $x$ with both polarities positive, then reproduce the result. In a second trial reproduce the two inputs separately, then let the resulting command act on the resulting port. Use the same reference preparations and supply at each call. Compare the final address and polarity. Agreement for all $i,x$ gives precisely

$$
F(i+x)=F(i)+F(x),\qquad f(i,x)=f(F(i),F(x)).
$$

In this device the equations extend to both polarities and give a morphism of Autogeny with zero drift. The state map is actual reproduction. The command map changes its address by $F$ and keeps its depth increment. Conversely such a morphism with these maps gives the test. The reproduction certificate alone says nothing about this comparison.

**[T] A test of the entire repertoire from self-application.** Put $H=\{d:f(d,d)=0\}$. Then

$$
F(i)=F(j)\quad\Longleftrightarrow\quad i+j\in H.
$$

Indeed, if $f(d,d)=0$, the pulse $d$ swaps the positive inputs at $0,d$ while the idle command leaves them in place. Without output order the two messages agree. Completeness forces $F(d)=F(0)$. In the opposite direction the interaction test gives $F(0)=0$ and carries the diagonal reading to the successor. A direction sent to zero must therefore give zero on the diagonal. Additivity now proves the equivalence.

Thus $H$ is a subgroup measured by a physical test. Shifting either input by a member of $H$ leaves the whole sign table unchanged. Outside $H$, the preparation at zero already witnesses a change. Full renewal is equivalent to every nonzero displacement having an observable effect on polarity in at least one context. **Checking just the generating switches can miss a loss.** In a two-bit device let $p$ be parity, $F(x)=(p(x),0)$ and $f(i,x)=p(i)p(x)$. Both generators flip the mode on self-application, yet their sum disappears. The device passes both tests.

**[T] One reduction, followed by a permutation.** The diagonal test gives the same answer before and after reproduction. Consequently $F^2(i)=F^2(j)$ implies $F(i)=F(j)$. The restriction of $F$ to its finite image is a permutation. Scanning this image by the [binary chart construction](#carrier-law) gives its width $d$. Two different addresses in the image cannot have an unordered collision, since completeness would merge them on the next step. The rectangle bound applies on this image. For a device with $k$ address bits the possible widths are exactly

$$
0\le d\le\min(k,3).
$$

For existence, restrict a valid three-bit table to $d$ independent coordinates. Read both arguments through a projection onto these coordinates and use zero extension to put the result of the projection back into the original address space. The interaction test commutes with this projection. An unordered collision projects to a collision on the smaller table and therefore gives the same successor. A large address space can thus coexist with a small repertoire.

**[T] Exact storage cost.** There are $2^{k-d}$ null displacements. Every address is the sum of one address in the image and one null displacement, uniquely, since the image maps bijectively to itself. If these null inputs can be prepared repeatedly without erasure and production preserves full physical differences, the zero address must accommodate at least

$$
2^{n(k-d)}
$$

states after $n\ge 1$ rounds. This is sharp at the address interface. For each output choose the first preimage in a fixed scan. Store just the offset between the actual input and this representative in a fresh cell. The output together with the cell recovers the input. Address shifts leave earlier cells intact. This construction supplies blank storage explicitly. It does not charge that storage to a fixed budget or assume that a physical source provides it.

[Interaction test](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRenewalLift.lean) · [Null directions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRepertoire.lean) · [Surviving chart](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRepertoireRank.lean) · [Width spectrum and controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRepertoireExamples.lean) · [Lower bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRepertoireCost.lean) · [Matching storage](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRepertoireTape.lean) · [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/Repertoire.vr) · [Experiment](/docs/reference/falsifiability#repertoire-test)

### How much of the hidden register must be readable? {#trace-width}

**[T]** Suppose each layer implements production by a [transport of successful experiments](/docs/core/foundations/retention#trace-paid). Before each production, common successful experiments separate the prepared states. Let a [common cut](/docs/core/foundations/retention#trace-cut) of $b$ binary values carry the translated answers at the final zero address. Keep the interventions on null displacements from the preceding argument. Their number is $2^{k-d}$. Substitution in the branching bound gives

$$
n(k-d)\le b.
$$

One missing address bit costs at least one additional bit of distinguishable storage per round. If $b$ stays fixed for arbitrarily long windows under these conditions, the width cannot drop. A tape that can store an input but can never affect the protected answers cannot account for this bound. Attaining equality requires an implementation of the probes as well as the storage. The [width theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaTraceCost.lean) uses the signed action hypotheses only to identify and count the merging inputs.

### Why one calibration suffices at three bits {#единственность-калибровки}

**T-281.** Fix a unit $e_0$. For distinct rows $i,j$ and columns $u,v$ satisfying $u+v=i+j$, require
$$
F(i,u)F(j,u)F(i,v)F(j,v)=-1.
$$
Indeed, in $(e_i+s e_j)(e_u+t e_v)$ the four outputs are distinct unless $u+v=i+j$. In the remaining case the coefficients are $F(i,u)+stF(j,v)$ and $tF(i,v)+sF(j,u)$. The two equations for their vanishing admit signs $s,t$ exactly when the displayed product is $+1$. In particular, applying the test to rows $0,i$ and columns $0,i$ gives $e_i^2=-1$ for $i\ne0$.

Take two solutions and let $d$ be the binary difference of their exponents. The zero row gives $d(i,x+i)=d(i,x)$. Using columns $x+i,x+j$ yields
$$
d(i,x)+d(j,x+i)=d(j,x)+d(i,x+j).
$$
Thus the sum of the differences along a path of **basis bit flips** survives swaps of adjacent flips and deletion of a repeated flip. Every path from zero to $x$ reduces to the same ordered list. Call its sum $p(x)$. For any step $i$, the displayed identity makes $d(i,x)+p(x)+p(x+i)$ invariant under all basis flips of $x$. At zero it equals $p(i)$ since the zero column vanishes. This proves the change-of-basis formula.

The octonion table supplies one solution by norm composition. Of the $2^7$ choices of basis signs, exactly $2^3$ additive functions change no product. Hence $16$ tables survive, in one orbit. [Lean classification](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/SignRigidity.lean) verifies an explicit table and both directions of the calibration criterion.

### Four readings recover the entire table {#four-readings}

Use the reference table in the proof. A negative sign is one bit. Set $d$ to the bitwise difference from the reference and fix $p(0)=p(1)=p(2)=p(4)=0$ by subtracting an additive function. Measure the signs at $(1,2),(1,4),(2,4),(1,6)$. Then
$$
(p(3),p(5),p(6),p(7))=(d(1,2),d(1,4),d(2,4),d(1,6)+d(2,4)).
$$
This recovers every other sign without fitting it. Three binary readings, even chosen adaptively, have at most eight possible transcripts and cannot separate sixteen tables. Four suffice **within the class**. A fifth, unused product can falsify the proposed table. Agreement on four entries alone cannot establish the class. The [finite Verum checks](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/SignObstruction.vr) test this decoding and invariance of the rectangle signs.

### How a sign error reveals its own position {#sign-code}

For a fixed valid table the relative sign $d(i,j)=p(i)+p(j)+p(i+j)$ is the same for all six ordered pairs on the line $\{i,j,i+j\}$. Read it once on each line. Label a line by the nonzero binary vector orthogonal to it. In order of labels $1,\ldots,7$, use the pairs
$$
(2,4),(1,4),(3,4),(1,2),(2,5),(1,6),(3,5).
$$
Put $(a,b,c,h)=(p(3),p(5),p(6),p(7))$. The actual readings are
$$
y=(c,b,a+h,a,b+h,c+h,a+b+c).
$$
The binary sum of the labels at which $y$ is one vanishes. Indeed each of $a,b,c,h$ contributes three labels whose sum is zero. A single flipped reading adds precisely its label to the sum. Undo that flip and apply the four-reading decoder. Thus the sixteen ideal reports form the binary Hamming code of length seven. Perfect coverage follows here from the product law and the chosen readout. It was an input to the [separate counting argument](/docs/reference/premises#shared-register).

**Why seven readings?** Even if each next binary question depends on earlier replies, a fixed hidden table produces $n+1$ different histories at depth $n$ under at most one flip. The first different error position separates them. A correct decoder needs disjoint histories for different tables, so $16(n+1)\le2^n$. This fails through six and is tight at seven. Early stopping with a worst-case bound can be padded by ignored questions. This proves an optimum for a fixed table under one binary substitution, with no assumption of independent errors.

**Transient errors and address width.** Reading each line at most once allows $(2^k-1)(2^k-2)/6$ queries because each line has six ordered generating pairs. At $k\le2$ there is at most one query. It cannot separate two calibrations under one substitution. With retries, three readings of the single line and a majority vote already protect one distinction. The restriction on retries matters for transient errors.

[Lean, reconstruction and width](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ReportCode.lean) · [Lean, adaptive bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ReportBound.lean) · [Verum, both decoding directions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ReportCode.vr) · [Independent control](/docs/reference/falsifiability#sign-control)

### When must every line be read exactly once? {#repeat-test}

A transient error changes one answer. A persistent fault reverses one physical line, including retries and the other five ordered pairs representing it. Allow no fault in either model as well. In all cases the frame and the table remain fixed.

**[T] Selecting the width without banning retries.** Require [recovery of the common instruction](#carrier-law) and the ability to distinguish at least two calibrations by product signs despite one persistent fault. The first task bounds $k$ above by three. At $k\le2$ even access to every entry of the table cannot solve the second task. The axes and diagonal are fixed. On any proper line the relative sign of two admissible tables is unchanged by exchanging the arguments or adding one to the other. At two bits the six orders form a single line. One fault on that line in the first apparatus exactly mimics the second. At three bits a line inversion changes exactly one of the seven readings. The decoder above corrects it. This proves $k=3$ for this pair of tasks, with no prior choice of width, perfect coverage or number of trials.

**[T] A fixed schedule, one transient error.** Require all sixteen tables to be identifiable with seven line queries. Let $m_l$ be the number of times line $l$ is queried. Changing one basis sign at a point changes the three lines through it. These two tables need at least three differing answers to correct one substitution. Sum the three bounds for the points on $l$. Every other line meets it once, and $l$ counts three times. Hence
$$
9\le 7+2m_l.
$$
Each line occurs at least once and the budget makes it exactly once. This conclusion uses the full family of tables. It cannot justify selecting that family in advance.

**[T] Adaptive queries, one transient error.** Read the first six lines in order. After $100000$ only $0000000$ and $1000011$ remain possible. Both have spent their single error, at the first or the sixth answer. Querying the first line again returns the missing seventh bit in either case. On every other prefix query line seven. Both branches of the repeat matter and the resulting tree is optimal. Adaptivity alone invalidates the fixed-schedule conclusion.

**[T] Adaptive queries, one persistent fault.** If the receiver must recover the table **and locate the fault**, every path visits every line. Otherwise flip the unvisited bit. Both reports are realizable, and a deterministic receiver sees identical answers but owes different results. A budget of seven forces a single visit to each.

If the table alone matters, omitting line $l$ requires the syndrome to be zero or $l$. Only then can both completions correct to the same table. Two different omissions would allow a double flip as well, so at least six visits remain necessary. A faulty line can be skipped only when the same line is skipped on the clean path for that table. Thus at most two of the eight fault scenarios save a visit. After six distinct readings, decode both completions and stop if they agree. This attains the exact minimum
$$
2\cdot6+6\cdot7=54
$$
summed over the eight cases for **each** table. The mean is $6.75$ only under equal weights. The worst case is seven. These are limits on information, with no implication that a physical reading consumes its carrier.

**Can the same carrier be reused?** Compare any nonzero $i$ with the idle command. Odd parity gives $f(i,x+i)+f(i,x)=1$. Thus $T_i^2$ restores the address and reverses the polarity, while $T_i^4$ restores the entire initial state. In the [Actica and Autogeny model](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCarrier.lean) a fifth application repeats the first answer for all 16 calibrations. Each step receives one unit of resource. Observation in this model preserves the output. A physical single-use restriction would require an additional mechanism such as destruction of the carrier upon reading.

[From switch tests to width](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/SwitchSource.lean) · [Physical faults](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/CarrierWidth.lean) · [Fixed order](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/LineSchedule.lean) · [Adaptive repeat](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/AdaptiveLine.lean) · [Fault location and exact cost](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/PersistentLine.lean) · [Verum, repeat test](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/CarrierLaw.vr)

## §6. Which symmetry survives a measurement? {#машинерия-измерений}

Fix the octonion product. The connected stabilizer depends on what must stay fixed. An oriented plane permits rotations in it. An ordered orthonormal pair fixes its vectors separately. T-279 distinguishes these restrictions.

| Element | Stabilizer in $G_2$ | dim | Its "sky" (orbit space) | Resonance [I] |
|---|---|---|---|---|
| one **axis** (dimension) | $\mathfrak{su}(3)$ (center 0, rank 2) | 8 | $S^6 = G_2/SU(3)$ | color-type stabilizer subgroup of one axis (cf. [T-275](/docs/core/foundations/mathematical-foundations#алгебра)) |
| Oriented two-plane | $\mathfrak u(2)$ | 4 | $G_2/U(2)$ | Rotations within the plane allowed |
| one **triad** (Fano line) | $\mathfrak{so}(4) \cong \mathfrak{su}(2){\oplus}\mathfrak{su}(2)$ | 6 | $G_2/SO(4)$, the associative Grassmannian | the machinery of one quaternionic context |
| the whole seven | $\mathfrak{g}_2$ (rank 2) | 14 | — | the octonion automorphism group |

**Fixed product.** Take distinct imaginary basis vectors $e_a,e_b$ and set $e_c=e_a e_b$ with the resulting sign. Let $D\in\mathfrak g_2$ preserve their plane. Then $De_c=0$.

*Proof.* $\mathfrak{g}_2 \subset \mathfrak{so}(7)$, so $D$ restricted to the invariant plane is skew: $De_a = \theta e_b$, $De_b = -\theta e_a$. Since $D$ is a derivation and $e_a e_b = e_c$, $e_a^2 = e_b^2 = -1$:

$$
De_c = (De_a)e_b + e_a(De_b) = \theta\, e_b e_b - \theta\, e_a e_a = -\theta + \theta = 0. \qquad \square
$$

Fixing both vectors fixes their quaternion subalgebra pointwise. A third vector in that subalgebra adds no constraint even if it is linearly independent of the first two. A unit vector orthogonal to that subalgebra completes a doubling basis. An automorphism fixing all three then fixes every basis product and is the identity.

## §7. Two ways to test a fourth bit {#анатомия-смерти}

T-280 concerns a specific sixteen-dimensional multiplication. The example in [§4](#терминальное-зеркало) refutes norm composition for that table. Could a different choice of the signs avoid **all** two-term cancellations?

### Two closed triangles give an obstruction {#линейная-несовместность}

**T-282 [T].** No four-bit sign table satisfies the rectangle tests. A unit, prescribed diagonal signs and the doubling construction are unnecessary here.

1. Multiply each column by its entry in row zero. This leaves every rectangle product unchanged and makes row zero positive. Use the normalized signs in $L_i e_x=F(i,x)e_{x+i}$.
2. Rectangles against row zero give $L_i^2=-I$ for every nonzero $i$. Testing columns $x+i,x+j$ and using these squares gives $L_iL_j=-L_jL_i$ for distinct nonzero rows. Composition here is composition of linear maps, so this step assumes no associativity of the underlying product.
3. Take $A=L_1L_2L_3$ and $B=L_4L_8L_{12}$, with indices written in decimal. Both binary sums are zero. Both products are therefore diagonal sign matrices and commute. Yet exchanging the two words takes nine interchanges, giving $AB=-BA$. Their invertibility makes this impossible over the reals.

The same obstruction applies in every larger binary register by restricting to four independent bits. It even occurs on **fifteen rectangles**. A triple $(i,j,x)$ below denotes rows $i,j$ and columns $x+i,x+j$.
$$
\begin{aligned}
&(1,4,1),(1,8,4),(1,12,13),\\
&(2,4,1),(2,8,7),(2,12,13),\\
&(3,4,0),(3,8,7),(3,12,12),\\
&(1,0,1),(2,0,1),(3,0,0),\\
&(4,0,4),(8,0,4),(12,0,0).
\end{aligned}
$$
Multiply their fifteen required products. Each table entry occurs an even number of times, so the left side is $+1$ and the right side $-1$. This is a sufficient set, with no claim of minimality. The two Lean theorems verify both proofs for arbitrary tables. Verum checks the local Boolean identities of the triangle proof. [Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/SignObstruction.lean) · [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/SignObstruction.vr)

## §8. What transfers to other models? {#поглощение}

**A four-bit counterexample.** Keep $e_0$ as unit, $e_i^2=-e_0$ for $i\ne0$ and $e_i e_j=\lambda(i,j)e_{i+j}$. List the 35 lines as increasing triples in lexicographic order. Assign magnitudes 2 through 36 in that order. Use positive signs for cyclic orders of the triple and negative signs for the reverse. Distinct nonzero addresses still anticommute. Every product of two pairs with coefficients $\pm1$ and distinct addresses within each pair is nonzero. Yet
$$
e_1e_2=2e_3,\qquad (5e_1-e_8)(5e_4+3e_{13})=0.
$$
[The check of all signed pairs and the exact zero](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/WeightedLines.lean) explains why measuring the response magnitude matters. Tests for cancellation with equal input magnitudes miss a separate channel of information in the output amplitudes.

The [shared-register theorem](/docs/reference/premises#shared-register) combines this upper bound with perfect one-error coverage. It singles out seven positions without a maximality postulate **if** both tasks use the same register.

## §9. A test for the source {#границы}

Prepare the signed pairs and verify the output addresses independently before using cancellation to infer a bound. A source with four bits can reject one required combination, retain multiple coefficients at an address or have a different composition law. Distinguish those cases experimentally. The obstruction alone fixes neither the size of a physical memory nor the depth of a [self-model](/docs/consciousness/hierarchy/depth-tower#критическая-чистота-sad).

**Registry:** [T-277 through T-287](/docs/reference/status-registry). **Related:** [Mathematical foundations §3](/docs/core/foundations/mathematical-foundations#алгебра) · [Octonionic derivation](/docs/proofs/minimality/theorem-octonionic-derivation) · [Depth tower](/docs/consciousness/hierarchy/depth-tower#критическая-чистота-sad) · [FANOS third order](/docs/applied/fanos/fanos-specification#third-order-blindness) · [Origin & the Source](/docs/physics/cosmology-phys/origin#источник).
