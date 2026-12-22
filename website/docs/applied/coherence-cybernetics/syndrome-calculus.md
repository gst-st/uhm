---
title: Fault diagnosis and the Fano plane
description: When three checks locate a fault, what is lost by aggregation and what a perfect code actually proves.
---

# What can three checks tell us?

Seven sensors send a report. An alarm names the fourth sensor. If two bits could have changed, the first and second sensors together could have produced exactly that alarm. Even a perfect code needs a model of the faults.

## Reading a syndrome {#порог-d-min}

**T-245 [T].** In a binary linear code $C=\ker H$, let $h_i$ be column $i$ of the $r$-row check matrix. For a transmitted $c\in C$ and error $e$ the syndrome is $H(c+e)=He$. A single flip gives $h_i$. Thus no error and each single error are distinguishable exactly when all columns are nonzero and distinct. Equivalently $C$ has no word of weight one or two. This gives $n\le 2^r-1$.

### The seven addresses {#атом-верности}

**T-246 [T].** Assign the columns in cyclic order. The syndrome uses the same bit order as the columns.

| $i$ | A | S | D | L | E | U | O |
|---|---|---|---|---|---|---|---|
| $h_i$ | 001 | 010 | 100 | 011 | 110 | 111 | 101 |

For each pair the unique third column with $h_i+h_j=h_k$ completes a Fano line. For example $001+010=011$ over $\mathbb F_2$. Flips on A and S imitate a flip on L, and flipping all three leaves the syndrome zero. Applying a correction on L after the first two flips produces a different valid word. No decoder of this syndrome can distinguish those cases.

## Which assumptions select seven? {#теорема-сигма}

### Perfect correction and uniqueness (T-224) {#t-224}

**[T]** Let $C$ be any binary code of positive length $n$. Require disjoint radius-one balls (D1), coverage of the whole cube (D2), and more than two words (D3). Then

$$
(1+n)\,\# C=2^n,\qquad n=2^r-1,\qquad r\ge3.
$$

Indeed $1+n$ divides a power of two, and lengths one and three give one and two words. Every remaining length works. Use all nonzero $r$-bit columns as checks. This includes length 15.

Add a different requirement (D4). **All** codes satisfying D1–D3 at that length must be equivalent under coordinate permutation and translation. This selects seven.

*Proof of uniqueness.* At length seven translate one codeword to zero. Each pair of coordinates lies in exactly one weight-three codeword, since the word on that pair must lie one step from a unique codeword. The three lines through a point $p$ divide the other points into pairs $aa',bb',cc'$. Name the last pair so $abc$ is a line. Every other line away from $p$ takes one point per pair. Pair uniqueness forces $ab'c',a'bc',a'b'c$. Thus the lines can be labelled as in the table.

Let $A_j$ count codewords of weight $j$. Count words of weight $j$ in the disjoint balls, taking $A_{-1}=A_8=0$.

$$
\binom 7j=A_j+(8-j)A_{j-1}+(j+1)A_{j+1}.
$$

Starting from $A_0=1$ gives $(1,0,0,7,7,0,0,1)$. A set of four containing a line violates D1. Exactly $7\cdot4=28$ of the 35 four-sets contain a line because two lines meet in one point. The other seven are the line complements. All sixteen words therefore lie in the kernel of the displayed matrix, whose rank is three. This proves equality.

### Why uniqueness fails at fifteen and above {#башня-не-ширина}

Take the linear Hamming code $C$ of length $m=2^s-1\ge7$, a nonadditive function $f:C\to\mathbb F_2$ vanishing at zero and parity $\pi$. Vasil'ev's construction gives words

$$
(x+y,\ x,\ \pi(x)+f(y)),\qquad x\in\mathbb F_2^m,\quad y\in C.
$$

For different $y$ the sum of the first two block distances is at least three by the triangle inequality. For equal $y$ a difference of one bit in $x$ changes two block bits and the parity. Larger differences already cost four bits. The $2^m\#C$ radius-one balls thus tile the length-$2m+1$ cube by counting. The slice $x=0$ exhibits failure of additivity. Since the code contains zero it cannot be an affine translate of a linear code. This covers every higher length.

D4 quantifies over alternatives the device might never encounter. The [operational address argument](/docs/core/foundations/operational-processes#address) supplies a separate upper bound under interference and common-decoder assumptions.

## From pair measurements to node alarms {#протокол-сигма}

### The missing observation law (T-225) {#t-225}

**[T]** Summing 21 real pair readings over the seven Fano triples uses every pair once. The seven sums have rank seven by disjoint support, leaving a 14-dimensional kernel. Even exact coherence magnitudes cannot in general give the population bits. Distinct diagonal states have identical zero off-diagonals.

**[C]** Here is a model where the reduction works. Let $y_{ij}$ be excess loss relative to a baseline. Suppose $y_{ij}=d_i+d_j$ for node losses $d_i$. With point-by-line incidence matrix $N$, line sums $t$ then satisfy

$$
t=2N^\top d,\quad NN^\top=2I+J,\qquad
d=\tfrac14 Nt-\tfrac1{12}Jt,
$$

where $J$ has every entry one. The inverse follows because each point lies on three lines and each pair on one. Check all 21 residuals $y_{ij}-d_i-d_j$ before accepting the model. Adding $+\delta$ to one edge and $-\delta$ to another edge of the same line preserves every sum while violating the model.

If each sum has error at most $\eta$ within the additive model, each recovered loss has error at most $5\eta/6$ by the inverse row norm. Threshold only with a larger margin. Encode the changes from a known reference in seven bits. For zero or one changed bit the table gives the node and a nonzero syndrome flags a fault. More generally, for any allowed family of error patterns $E$, decoding is exact iff $(E+E)\cap\ker H=\{0\}$ for nonempty $E$. This follows by comparing two syndromes. A time average requires separate evidence of persistence, calibration and concentration around the correct value.

### When one check is missing {#lost-check}

[T] A known erasure of the last syndrome bit leaves four possible pairs of explanations. The prefix 00 means either no change or A. The other prefixes pair S with L, D with O and E with U. The table proves this by deletion. With zero or one fault allowed, a downstream controller can still guarantee a response exactly when the two possibilities in each pair have a [common safe command](./introduction#feedback). If even one pair requires opposite commands, a policy that always names a node cannot repair the lost bit.

[Measurement protocol](./measurement-protocol) · [Phase and control](./engineering-insights)

## Changing the fault space {#голей-федерация}

### A code for three blocks (T-228) {#t-228}

**[T]** Let $A$ extend the length-seven Hamming code by an even parity bit. Obtain $B$ by reversing the cyclic order of the seven positions. The lines are translates of $\{1,2,4\}$ modulo seven. Their negatives give the other orbit, as inspection of the seven translates shows. The weight census above gives $A\cap B=\{0,\mathbf1\}$. Both codes have only weights $0,4,8$. Form the Turyn sum

$$
(a+x,b+x,a+b+x),\qquad a,b\in A,\quad x\in B.
$$

The block sum recovers $x$, hence the dimension is 12. If one block vanishes, $x$ lies in the intersection. The other two blocks are equal or complementary words of $A$, giving total weight at least eight for a nonzero word. Otherwise each block has positive even weight. To get below eight all three would need weight two. Their pairwise sums lie in $A$, so their supports would have to coincide or be disjoint. The sum of all three would have weight two or six, impossible in $B$. Taking $x=b=0$ and $a$ of weight four attains eight.

Puncturing a parity position gives the binary Golay parameters $[23,12,7]$. Choose a weight-four block containing that position to attain seven. The radius-three balls tile since $4096(1+23+253+1771)=2^{23}$. Three independent seven-sensor units lack this guarantee unless they actually implement the joint constraints.

### Counting interfaces (T-232, T-239, T-242) {#t-232}

One bit per node in each of $m$ seven-node units plus one per adjacent interface in a chain gives $8m-1$ positions. Perfect one-error codes exist exactly for $m$ a power of two by T-224. Among nontrivial binary perfect codes correcting two or more errors, the [classification of perfect codes](https://www.aimsciences.org/article/doi/10.3934/amc.2008.2.223) leaves length 23, hence $m=3$ in this accounting. A different interface changes this arithmetic. For example, the independent rule $2b^{m-1}<7(m+1)$ gives maximum heights $5,3,2$ for $b=2,3,4$, since the ratio of the two sides increases with $m$ for $b\ge2$.

### Protecting an address (T-227) {#t-227}

A seven-level register embeds isometrically in three qubits by using the seven nonzero address basis states. In the [Steane construction](https://arxiv.org/abs/quant-ph/9601029) the rows of $H$ specify both $X$ and $Z$ stabilizers. Each row has weight four and pairs overlap twice, giving six independent commuting checks. Seven physical qubits encode one logical qubit. Undetected Pauli errors have both binary components in $\ker H$. The minimum nontrivial logical weight is three, attained by a line because the row space has no word of weight three. Three independent blocks therefore protect the address from a single physical-qubit error. Measuring the logical address of a superposition generally disturbs it. Reading a stabilizer syndrome is a different operation.

## When can an abstract defect be encoded? {#мост-msfs}

### The chart hypothesis (T-229) {#мост-починка}

**[C]** For a graded family of data suppose a chart covers the whole binary cube, sends equivalences onto $C$, and gives every datum grade $g(x)=d_H(x,C)$ at its label $x$. Suppose elementary repairs correspond to changing one bit. Distinguishing all errors of weight at most one around every codeword requires disjoint balls. Reaching all labels at grade at most one requires coverage. Together these properties say exactly that $C$ is perfect for one error. The label determines the corrected codeword. Uniqueness of the corrected *datum* also requires a unique lift. Seven follows only with D3 and D4.

### Composition and the covering radius (T-230, T-231) {#четыре-ступени}

If every pair of labels is realized by composable data, composition acts by XOR and equivalences compose, then $C$ is linear. Write $\rho=\max_x g(x)$. Then

$$
\forall x,y\quad g(x+y)\le\max(g(x),g(y))+1
\qquad\Longleftrightarrow\qquad \rho\le3.
$$

For $\rho\le3$, use subadditivity if both grades are at most one, and the bound by three otherwise. For $\rho\ge4$, split a shortest representative of a farthest coset into two nearly equal disjoint parts. Each has grade at most $\lceil\rho/2\rceil\le\rho-2$, contradicting the law. Repetition on five bits has radius two, so the law does not force perfect one-error correction. An effective chart with a supplied finite code decides grade zero by membership. To exclude such a chart one must prove undecidability of that very predicate.

### What counts as one step? (T-233) {#строгостная-дихотомия}

In the groupoid of two isomorphic objects with exactly one arrow between any ordered pair, each inclusion of a single object is an equivalence. The strict pullback of the two different inclusions is empty. The iso-comma object, allowing an isomorphism between the images, is terminal. Pulling either inclusion back strictly along itself also gives a terminal category. Failure to lift isomorphisms therefore permits a strict defect without forcing one for every pair.

### Products of defects (T-234) {#препятствие-произведений}

If representatives of all unit labels occur by grade one and that layer is closed under a product that adds their labels, every nonzero label occurs by grade one. With a grade-zero origin this gives $\rho\le1$. Ordinary existence of products leaves both closure of the layer and the label law to be proved.

### What an iso-comma object gives (T-240) {#заземление-p}

For $F:A\to B$ an equivalence and $G:D\to B$ any functor, the projection $(F\downarrow_{\cong}G)\to D$ is essentially surjective by essential surjectivity of $F$. Every arrow in $D$ between projected objects has a unique lift because the two comparison isomorphisms determine the required image in $B$ and $F$ is fully faithful. This proves equivalence of the projection. Whether the construction realizes a particular strict product or a binary chart needs its own proof.

### A test against incompatible composition (T-235) {#комплекс-мориты}

An idempotent operation $a\cdot a=a$ mapped to addition modulo two forces $\sigma(a)=\sigma(a)+\sigma(a)=0$. Thus a nontrivial additive chart cannot be obtained just by adjoining sets of axioms under union.

## The same geometry on the line side {#голономная-конструкция}

**T-236 [T].** Give each edge of a cycle a Boolean flip. The composite toggles by their sum modulo two. Reversing the local convention at a vertex changes both adjacent flips and preserves the sum.

### Detecting a change of line sign (T-237, T-238) {#калибровочная-теория}

Now put one sign bit $e_\ell$ on each Fano line. A convention change $c$ at the points adds $N^\top c$ to $e$ over $\mathbb F_2$. Label each line by the nonzero normal to its binary plane. Each point lies on the three lines whose normals are orthogonal to it. These three normals sum to zero. Hence $\operatorname{im} N^\top$ is contained in the Hamming code on the line labels. It contains the seven such triples, their complements and the all-ones word, since summing all seven triples counts every line three times. This exhausts all sixteen words. Thus three checks classify sign tables up to these changes, and a single changed line is recoverable given the reference class. A general separating profile can have a smaller image than a binary cube. Separation alone does not give the chart hypothesis.

### Algebra and readout (T-243, T-244) {#отбор-знака}

Labelling the imaginary octonion units by binary addresses gives $e_i e_j=\pm e_{i+j}$ for distinct nonzero indices. Signs require a multiplication convention. A positive multiplicative norm rules out zero divisors. Positivity alone fails on $\mathbb R^2$ under componentwise multiplication, where two unit coordinate vectors multiply to zero. If $e^2=1$ and $e\ne\pm1$, then $(1+e)(1-e)=0$. None of these algebraic tests specifies a physical channel that separates the seven errors. [A formal counterexample](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/OperationalProcess.lean)
