---
sidebar_position: 5
title: "Hypermathematics and the limit of signed multiplication"
description: "Three binary grades admit a unique sign law up to a change of basis. Two closed triangles obstruct a fourth independent bit."
---

# How many independent binary distinctions can this product support?

Write the result of combining two addresses as their bitwise sum. Keep one real coefficient at each address. A product of two basis elements reaches just one address with coefficient $+1$ or $-1$. Ask that the product of two signed pairs of distinct basis elements never vanish.

The answer is at most **three independent bits**, hence at most seven nonzero addresses. At the maximum, fixing a unit leaves only the freedom to change basis signs. The [obstruction](#линейная-несовместность) uses fifteen comparisons of products. The [uniqueness proof](#единственность-калибровки) explains why calibrating a basis is enough.

The restriction on cancellations carries physical content only if an experiment actually needs these pairs to remain distinguishable. A memory that merely stores bit strings has no such limit. Nor does existence of a maximum require a source to attain it. [Admission of actions](./admission-of-actions) · [Choice of seven](./why-seven)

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

**Why three address bits?** Suppose we must distinguish at least two possible calibrations despite one arbitrary substitution, reading at most once per distinct line. There are $(2^k-1)(2^k-2)/6$ lines because each has six ordered generating pairs. At $k\le2$ there is at most one reading. An all-zero report can then be produced from either candidate. Four bits are [inconsistent](#линейная-несовместность), and the construction above works at three. This selection needs neither perfect coverage as a premise nor a preference for the largest algebra. It does require the signed product, distinct calibrations in a fixed frame and the ban on repeated line readings. Three repeated uses of the same binary channel with majority voting could otherwise protect a single distinction.

[Lean, reconstruction and width](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ReportCode.lean) · [Lean, adaptive bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ReportBound.lean) · [Verum, both decoding directions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ReportCode.vr) · [Independent control](/docs/reference/falsifiability#sign-control)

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

A one-dimensional grading gives $e_i e_x=\lambda(i,x)e_{i+x}$. It even allows zero coefficients. The rectangle test uses unit magnitudes. For example, change the single product $e_1e_2$ in a quaternion table to $2e_3$. The grading survives, but the original Euclidean norm no longer composes. A transfer of the theorem needs the coefficient rule as well as the addresses.

The [shared-register theorem](/docs/reference/premises#shared-register) combines this upper bound with perfect one-error coverage. It singles out seven positions without a maximality postulate **if** both tasks use the same register.

## §9. A test for the source {#границы}

Prepare the signed pairs and verify the output addresses independently before using cancellation to infer a bound. A source with four bits can reject one required combination, retain multiple coefficients at an address or have a different composition law. Distinguish those cases experimentally. The obstruction alone fixes neither the size of a physical memory nor the depth of a [self-model](/docs/consciousness/hierarchy/depth-tower#критическая-чистота-sad).

**Registry:** [T-277 through T-287](/docs/reference/status-registry). **Related:** [Mathematical foundations §3](/docs/core/foundations/mathematical-foundations#алгебра) · [Octonionic derivation](/docs/proofs/minimality/theorem-octonionic-derivation) · [Depth tower](/docs/consciousness/hierarchy/depth-tower#критическая-чистота-sad) · [FANOS third order](/docs/applied/fanos/fanos-specification#third-order-blindness) · [Origin & the Source](/docs/physics/cosmology-phys/origin#источник).
