---
title: Which dynamics preserve a distinction?
description: From observable paths to a law of composition, its admissible actions and a two-port test of dephasing.
---

A detector reports the kind of change from one setting to another. Can it predict a later change after forgetting the settings themselves? Can two devices register the same result while their environment still records which path produced it? The first question constrains the algebra of operations. The second constrains the noise.

The two results use different inputs. The first requires only a calibrated table of reversible exchanges. The second adds a physical model of how records are made. The number seven enters only in the worked example.

The [two-intervention criterion](./two-interventions#two) derives the exchange structure directly from binary records under a local test on each question. The path argument below applies also when no questions have been selected.

## Reconstructing addition from visible paths {#paths}

Let $A$ be a finite set of visible ports. For each $a\in A$, one operation pairs up every port except $a$ in disjoint exchanges. No pair belongs to two operations. Counting edges shows that every distinct pair occurs once. Include an idle operation. To store the table, write $X=A\cup\{0\}$, make $T_a$ exchange $a$ with the formal symbol $0$ and let $T_0$ be the identity. Thus $T_a^2=I$ and $T_a0=a$. No experiment requires preparation of $0$.

**Test.** For each ordered pair of operations $a,b$, do all paths $x\to T_a x\to T_bT_a x$ with three visible entries have the same closing colour $c$? In other words, does $T_bT_a x=T_c x$ hold on that entire visible domain? A return has the idle colour.

**Theorem [T].** The test passes for all $a,b$ exactly when $a+b:=T_a b$ is associative on the completed table. It is then commutative with zero and $a+a=0$. The finite table is a vector space over $\mathbb F_2$, unique as a law in these labels. A choice of binary coordinates remains free.

**Proof.** Take distinct active $a,b$. Starting at $b$ gives a visible path, since $T_a b$ is neither $0$ nor $b$. Its closing colour $c$ is neither idle nor $a$ nor $b$. Starting at $c$ would end at $T_c c=0$ if all steps were visible. The first leg is visible, so the second must hit the hole. Hence $T_a c=b$ and $c=T_a b$. Reversing the paths gives $c=T_b a$. Idle and repeated operations already commute on their labels. On the three missing starts $0,a,c$, the composite and $T_c$ now agree directly, with outputs $c,b,0$ respectively. Thus $T_bT_a=T_{b+a}$ everywhere. Associativity gives the converse. The group has exponent dividing two, so the usual two scalar actions supply the vector space. ∎

For seven visible ports this gives three bits. The same criterion works at other sizes. It does not select seven. The [separate address bound](./operational-processes#address) adds error correction, a decoder and a signed interference experiment. Those hypotheses require their own evidence.

**Control.** Give the seven visible ports residues modulo 7 and use the reflection about the omitted port $a$ taking $x$ to $2a-x$. Here residue zero is visible. The hole is a separate symbol. Colours 0 then 1 take $1\to6\to3$ and $2\to5\to4$. The closing colours are 2 and 3. Every individual operation is reversible, yet a pair of colours fails to predict the result. This is the distinction between observing exchanges and observing their composition. The completed group structure is related to [thin association schemes](https://doi.org/10.1155/2014/842378). The test above uses only the punctured table.

## Which actions descend? {#actions}

With at least four completed labels, a deterministic action $F$ on visible inputs admits a prediction rule $g$ for the change alone precisely when it is affine with linear part $g$.

$$
F(x)+F(y)=g(x+y)
\quad\Longleftrightarrow\quad
F(x)=t+g(x)\ \text{on }A,\qquad g(a+b)=g(a)+g(b).
$$

Both requirements on the right are simultaneous. The equation on the left is universal over visible pairs, including equal inputs. To prove necessity pick $x$ outside $\{0,a,a+b\}$ and use the three visible ports $x,x+a,x+a+b$. The two middle contributions cancel. This gives additivity for all $a,b$. Fixing one input gives the constant offset. Substitution proves sufficiency. A permutation of the visible ports must have $t=0$, since the unique missing output of its affine extension is $t$. General actions may collapse distinctions. Compositions still admit prediction rules. Invertibility alone fails, as swapping 1 and 2 takes the equal binary differences of $(1,4)$ and $(3,6)$ to 6 and 5.

There is also a classical sign law. Suppose each port contributes a local sign bit $p(x)$ or $q(y)$, and in each run their sum modulo two depends only on $x+y$. Comparing with $(y,y)$ gives $p(x)+p(y)=w(x+y)+w(0)$ where $w$ is the sign of the result. The same three-port argument forces a **single** linear bit $\chi$ on both ports, up to constant signs. Conversely every such pair works. Randomizing this common bit gives a competing classical mechanism for the correlations below.

## What coupling two ports forces {#fusion}

Now assume a basis-preserving quantum channel in a calibrated frame. In an isometric dilation, a fixed pure basis state $|i\rangle$ can only go to $|i\rangle|v_i\rangle$ with a unit environment vector $v_i$. Thus coherences are multiplied by a Gram matrix. Conversely such vectors define an isometry. Use real overlaps here. Write $C(a,a')$ for a single-port multiplier and $v_{ab}$ for the environment mark of a two-port preparation. Two testable conditions suffice.

1. With any visible second input $b$ fixed, the overlap of $v_{ab}$ and $v_{a'b}$ equals $C(a,a')$.
2. Paths with the same result $a+b=a'+b'$ retain full mutual coherence. Their overlap is one. This includes the relative phase in the calibrated frame.

**Extension theorem [T].** These conditions hold exactly when $v_{ab}=w_{a+b}$ for unit vectors on the completed addresses, with translation-invariant Gram matrix $K(x,y)=f(x+y)$ restricting to $C$. The second port then has the same calibration automatically.

Indeed, full overlap identifies the two unit vectors. Every result occurs, including $0$ from $(a,a)$. For $d=x+y$, choose $a$ outside $\{0,x,d\}$. Compare the same first inputs $a,a+d$ with second input $a+x$ and then $a$. Both settings are visible and give $K(x,y)=C(a,a+d)=K(0,d)$. The converse follows by cancellation. The extra address is a joint result. No eighth single-port preparation was assumed.

Under independent identical noise the overlap between $(a,a)$ and $(a',a')$ is $C(a,a')^2$. In the range $0<C(a,a')<1$ this strictly contradicts condition 2. Common fluctuations can preserve this comparison while the individual coherences decay. Protection under collective noise is well studied in [decoherence-free subspaces](https://arxiv.org/abs/quant-ph/0301032).

### How to test the absence of a path record {#contrast}

For two different paths with one result, prepare an equal in-phase superposition. Undo the calibrated branch phases and recombine the paths. With normalized marks the probability in the antisymmetric output is

$$
P_- = \tfrac14\|v_{ab}-v_{a'b'}\|^2
    = \tfrac12(1-\operatorname{Re}\langle v_{ab},v_{a'b'}\rangle).
$$

It vanishes exactly when the two marks coincide. Thus condition 2 can be tested without access to the environment. This uses calibrated coherent preparation and detection, with no loss or selection of the successful trials. For a tree path the endpoint distance is at most the sum of the edge bounds $2\sqrt{P_-}$. A comparison with an upper confidence limit on each probability must use simultaneous coverage.

A table of compositions cannot determine dephasing rates. Holding that table fixed while halving every rate leaves all path identities intact and doubles the waiting time for the same dissipative change in a time-independent purely dissipative model. A time calibration must therefore enter the next calculation independently.

## From a snapshot to the generator {#generator}

**Label convention.** All numerical pairs below use binary words. In cyclic Fano numbering with first line $(1,2,4)$, positions $1,2,3,4,5,6,7$ correspond respectively to words $1,2,4,3,6,7,5$. Thus the first line has binary sum zero. This dictionary concerns incidence only. It introduces no choice of multiplication signs.

Use three binary coordinates, $f(0)=1$, and $\chi_\ell(k)=(-1)^{\ell\cdot k}$. For a **single time** the necessary and sufficient test is

$$
\lambda_\ell=\sum_{k\in X}\chi_\ell(k)f(k)\ge0
\qquad(\ell\in X).
$$

The eight sign vectors diagonalize $K$ by translation. Orthogonality gives the inverse and $\sum_\ell\lambda_\ell=8$. Draw one index with probability $\lambda_\ell/8$ and apply the same sign function on both ports. The expected relative sign is exactly $f(a+b+a'+b')$. This constructs a realization on any number of ports using the total address. It also shows why these data alone cannot establish a uniquely quantum origin.

For a **continuous time-homogeneous semigroup** starting at the identity, assume real attenuation with no mixing. Multiplication over time and continuity give $f_t(k)=e^{-t s_k}$ with $s_0=0$. For each nontrivial character $\lambda_\ell(0)=0$, so its right derivative must be nonnegative. Equivalently the rate kernel is conditionally negative on zero-sum vectors, the finite case of [Schoenberg's criterion](https://arxiv.org/pdf/1303.6780#page=4).

With $D_{k\ell}=\mathbf1_{\ell\cdot k=1}$ on nonzero labels, the resulting conditions are

$$
\gamma_\ell=-\frac32\sum_{k\ne0}\chi_\ell(k)s_k
=3\sum_{k\notin L_\ell}s_k-\frac32\sum_{k\ne0}s_k\ge0,
\qquad s=D\gamma/6 .
$$

Here $L_\ell$ is the three-point kernel of the linear form on visible labels. The inverse follows from $DD^\top=2I+2J$ with $J$ all ones. For sufficiency take independent Poisson counts in time, one per nonzero character with intensity $\gamma_\ell/12$. Each event flips the same character on both ports. A sign changing at rate $r$ has mean $e^{-2rt}$, giving exactly the displayed generator. The normalization agrees with the [Fano projectors](../../proofs/gap/fano-channel). Thus the **cone** of seven line intensities follows under the stated conditions. Neither the individual intensities nor an absolute clock are selected.

### When symmetry hides the mechanism {#symmetry}

One physical symmetry suffices. Let $R$ cycle the binary labels in the order $1,2,4,3,6,7,5$. This is multiplication by $X$ modulo $X^3+X+1$ in polynomial coordinates. It preserves addition. If a fixed instrument satisfies $r_{Ri,Rj}=r_{ij}$, then $s_{Rk}=s_k$ on a single orbit of length seven. The inverse forces **all seven intensities equal**. Conversely equal intensities give a constant rate. Merely changing the labels of the instrument and its parameters together does not give this symmetry.

In that case single-port rates cannot separate line noise from independent site rates. If the common site rate is $a$, the common line intensity $3a$ gives exactly the same decay $2a$. The two-port interference test remains discriminating against independent copies whenever the one-port contrast lies strictly between zero and one. Site versus line and independent versus common ports are different comparisons.

## A channel that fails only on composition {#witness}

Split the visible words into $A_1=\{1,2,3\}$ and $A_2=\{4,5,6,7\}$. Use the seven vectors $z_i=2(e_i-\mathbf1_{A_j}/|A_j|)$ for $i\in A_j$, with $\mathbf1_{A_j}$ the indicator vector. Half the squared distance gives rate 4 within either block between distinct words and $17/6$ across blocks. The one-port kernel is positive at every time. In fact, after positive diagonal rescaling its entries are $\exp(t\langle z_i,z_j\rangle)$, a sum of Gram matrices of tensor powers with nonnegative weights.

All equal-difference tests pass. Yet $\gamma_4=-1$ and the other six intensities are 6. At $t=6\log(100/99)$ the forced joint kernel has

$$
\lambda_4=1+3(99/100)^{24}-4(99/100)^{17}<-0.0147 .
$$

Even simultaneous errors of at most $0.002$ in each of the seven normalized readings add at most $0.014$ to this eigenvalue. This is a deterministic error margin with exact normalization. Statistical coverage and instrument bias need a separate calibration.

## An experiment with withheld outcomes {#experiment}

* Fix the labelled paths by testing composition **before** measuring attenuation. Predeclare the clock, phase reference, interventions and simultaneous error intervals. Test basis preservation, time composition and spectator dependence separately.
* Calibrate six pairs $(1,j)$ for $j=2,\ldots,7$ and $(2,3)$ for the remaining difference. Predict the other 14 unordered pairs without relabelling. Each nonzero difference occurs three times. A competing independent-site rate model $r_{ij}=a_i+a_j$ passes all equalities only at uniform rates. Indeed the three pairs of difference $k$ cover every site except $k$, so $3s_k=\sum_i a_i-a_k$. Comparing two sides of any binary line forces their opposite site weights equal.
* Select an attenuated pair by a preregistered rule on calibration data. Measure interference between the joint paths $(a,a)$ and $(a',a')$ on fresh runs. The predictions are 1 and $C(a,a')^2$. Include failed trials. To test the full exact condition compare a spanning tree in each fibre, 41 comparisons for 49 paths over eight fibres. With finite errors propagate the uncertainty along each tree or measure the pairs directly. A single agreement cannot certify all fibres.

A negative upper bound for one mode excludes the specified joint law. Rejection can localize a failed assumption only with independent controls. The experiment is prospective. Nothing here identifies a fundamental noise source in nature, selects the quantum postulate or proves that every physical system obeys the path test.

## Proof scope {#proofs}

[Lean and Verum sources](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network). Lean proves the path criterion, affine and sign laws, transport of marks, the finite spectral tests with denominators cleared, the generator inverse, the counterexample and its interval margin. Verum checks transport under action sequences and finite positive and negative controls. The Hilbert-space realization, continuous-time passage and experimental design are mathematical arguments on this page. No measurement is reported.
