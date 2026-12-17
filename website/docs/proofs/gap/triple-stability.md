---
title: "Recovering 35 triple weights under noise"
slug: /proofs/gap/triple-stability
description: "A sharp error bound, a 21-setting design and the optimum for integer percentages in population covariance measurements."
---

# How to measure the weights of all 35 triples

[Two preparations](/docs/proofs/gap/fano-channel#two-inputs) can distinguish any two covers in exact arithmetic. Yet the most weakly visible change of weights can disappear in the last digits of a measurement. The design problem is to make that change as visible as possible **before any data are collected**.

**Recommended protocol.** Lower the populations of two labels to $0.1\%$ each. Give each other label $19.96\%$. Cycle through all 21 choices of the pair with equal exposure. At unit rate an error of $10^{-4}$ in the measured covariance permits at most $0.004627$ error in the entire weight vector under the norm below. Even with arbitrarily many settings the worst-case multiplier can improve by less than one percent.

## What is held fixed {#noise}

Consider positive, normalized populations $p$ on seven labelled sites. A cover assigns weights $w_B\geq 0$ to three-element subsets $B$ with $Nw=\mathbf1$, where $N_{iB}=\mathbf1_{i\in B}$. The cover and rate $b>0$ are fixed. The rate is known. Subtract any known atomic contribution and retain each off-diagonal entry once. For $e=\{i,j\}$,

$$
s_B=\sum_{i\in B}p_i,\qquad A(p)_{eB}=\mathbf1_{e\subset B}\frac{p_i p_j}{s_B},
\qquad K_e(p,w)=b\big((A(p)w)_e-p_i p_j\big).
$$

Dividing the data by $p_i p_j$ amplifies noise at low populations. We measure error directly in the 21 raw entries. Give the $n$ settings equal shares of a fixed exposure. For data $Y_j$ define

$$
L(v)=\frac1n\sum_j\|Y_j-K(p_j,v)\|_2^2,\qquad \varepsilon^2=L(w),
$$

$$
\gamma^2=\min_{Nz=0,\ \|z\|_2=1}\frac1n\sum_j\|A(p_j)z\|_2^2 .
$$

The average is over preparations only. For unequal shares replace both averages by expectations with the same fixed weights. The design maximizes the smallest squared response $\gamma^2$ (E-optimality). No independence or noise distribution is required. The comparison assumes a common absolute error budget. Sampling variance dependent on populations, switching costs, rate drift and errors in the preparations require separate calibration.

## When recovery is stable {#criterion}

**Theorem [T].** Uniformly stable recovery over the reals is possible exactly when

$$
\ker N\cap\bigcap_j\ker A(p_j)=\{0\}
\quad\Longleftrightarrow\quad \gamma>0 .
$$

Indeed $NN^\top=10I+5\mathbf1\mathbf1^\top$. The allowed differences span 28 dimensions. The unit sphere there is compact. A null direction gives two different strictly positive covers by perturbing the centre $w^0_B=1/15$ in opposite directions. In particular, a uniform input paired with any one other input fails, however many times the two are repeated.

Minimize $L$ over covers. A minimizer $\widehat w$ exists by compactness. Along the feasible segment from the minimizer to the truth, the one-sided derivative at the minimum is nonnegative. Expanding the quadratic gives

$$
L(\widehat w)+b^2\gamma^2\|\widehat w-w\|_2^2\leq \varepsilon^2,
\qquad \|\widehat w-w\|_2\leq \frac{\varepsilon}{b\gamma}.
$$

This constant is sharp for any reconstruction rule. For a weakest unit direction $z$, choose two covers $w^0\pm h z$ with $h>0$ small. Their midpoint record is compatible with either truth at noise level $b\gamma h$. Every estimate misses at least one by $h$ or more. For an arbitrary feasible numerical output $v$, the triangle inequality gives the conservative bound $(\sqrt{L(v)}+\varepsilon)/(b\gamma)$.

## Reducing the search to one spectrum {#orbit}

For each measured pair compare the five possible third sites. Define

$$
f_{ij,k}=\frac{p_i p_j}{p_i+p_j+p_k},\qquad
S(p)=\sum_{i<j}\ \sum_{\substack{k<l\\ k,l\notin\{i,j\}}}(f_{ij,k}-f_{ij,l})^2.
$$

**Theorem [T].** Any design satisfies $140\gamma^2\leq \mathbb E S(p)$. Equal exposure to every distinct relabelling of one spectrum attains equality. Thus mixing spectra cannot beat the best single spectrum with all its relabellings, provided the number of settings is free.

**Proof.** Omit one label and partition the remaining six into three pairs. Choose one endpoint from each pair. Give the resulting eight triples alternating signs, changing sign on every endpoint swap, and assign zero elsewhere. Each such vector $z$ has squared norm eight. Its sums at each site and each pair vanish. Among the 105 vectors, a fixed triple occurs 24 times. Two triples sharing a pair occur together six times with opposite signs. Hence

$$
105\cdot8\gamma^2\leq\mathbb E\sum_z\|A(p)z\|^2=6\,\mathbb E S(p).
$$

Under permutation averaging let $T=\mathbb E f_{ij,k}^2$ and $H=\mathbb E f_{ij,k}f_{ij,l}$ for distinct labels. Write $D_{eB}=\mathbf1_{e\subset B}$. Counting shared pairs gives

$$
\mathbb E A^\top A=3(T-H)I+H D^\top D,\quad H\geq0,\qquad S(p)=420(T-H).
$$

All 105 directions cancel the second term. Each therefore attains the minimum.

## The sharp limit {#ceiling}

**Theorem [T].** For normalized positive preparations,

$$
S(p)\leq \frac1{15}-\frac{179}{630}\min_i p_i,\qquad
\gamma^2<\frac1{2100},\qquad \sup\gamma^2=\frac1{2100}.
$$

The supremum is approached by the 21 choices of two low labels of population $y$, the other five having $x=(1-2y)/5$. Take $0<y<1/7$. For this design the exact gain is

$$
\gamma^2=\frac{9h^2+6m^2}{21},\qquad
h=\frac{x(x-y)}{3(2x+y)},\qquad
m=\frac{xy(x-y)}{(2x+y)(x+2y)}.
$$

A high–high pair has three high and two low alternatives. A mixed pair has four high and one low. The low–low pair has identical alternatives. This gives $S=60h^2+40m^2$. Letting $y\downarrow0$ proves sharpness. Zero populations lie outside the preparation model.

### Integer certificate for the upper bound {#certificate}

Sort $p_1\geq\cdots\geq p_7$, put $t=\sum_i p_i$, $u=p_5-p_6$, $r=t-5u$. Group the 210 summands of $S$ by their 35 four-element sets $Q$. For a given set with populations $a\geq b'\geq c\geq d$, use gaps $f=(a-b',b'-c,c-d,d)$ indexed from zero. Put $j=|Q\cap\{1,\ldots,5\}|-1$. Thus $j$ is 1, 2 or 3 and $f_j\geq u$.

Let $S_Q$ be the sum of the six squared differences in the quartet. Use the [six explicit quadratic forms](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_ceiling.py) $A_j,B_j$ in upper triangular order, each mixed monomial included once. Define

$$
H_Q=r A_j(f)+5u B_j(f),\qquad
P_Q=\prod_{i\in Q}\Big(\sum_{k\in Q}p_k-p_i\Big).
$$

1. Substitute $X=f-u e_j$, $r=\sum_{i=0}^3(i+1)X_i+v$. Here $v$ sums the other three populations after subtracting $u$ from each of the first five labels. All six variables are nonnegative. Expand $(H_Q-360tS_Q)P_Q^2$. The denominators cancel. The three degree-eleven polynomials have respectively 2312, 2251 and 2283 positive coefficients and no negative ones. Since $P_Q>0$, each $H_Q$ bounds $360tS_Q$ from above.
2. Expand $R=24t^3-\sum_Q H_Q$ in the seven consecutive gaps with $p_8=0$. Of 84 coefficients, 79 are positive and five vanish. Every pure cube except $u^3$ has positive coefficient. Even $7R-716t^2 p_7$ has nonnegative coefficients. Sum the local bounds, divide by $360t$ and set $t=1$. This gives the stated inequality.

### Why all 21 pairs are necessary at the limit {#unique}

Extend the coefficients continuously to the closed simplex, assigning zero when a triple has zero mass. This is continuous since $0\leq f_{ij,k}\leq\min(p_i,p_j)$. The inequality $360t S+R\leq24t^3$ extends by continuity. At equality in the design ceiling every spectrum of positive exposure must therefore have $R=0$. The pure cubes leave only the gap $u$. Exactly five populations are $1/5$ and the remaining pair is dark.

Let $\lambda_e$ be the exposure share assigned to dark pair $e$. For an alternating vector defined by a matching $M$ of three disjoint pairs, the squared response divided by eight is

$$
\frac1{1800}\Big(1-\sum_{e\in M}\lambda_e\Big).
$$

Indeed, a dark pair in the matching cancels every row. Otherwise four rows survive with magnitude $1/30$, the difference between $1/10$ and $1/15$. One matching suffices for this count by relabelling. At the ceiling all 105 quotients must equal their average. Hence every matching has exposure sum $1/7$. Two pairs sharing a site can be completed by the same two pairs on the other four sites. Subtracting the matching sums equates their exposures. Disjoint pairs are connected by an intermediate pair. Thus $\lambda_e=1/21$ for every pair.

This [uniqueness argument](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleExposure.lean) also rules out approaching the supremum with fewer than 21 settings. For any fixed smaller count the closed space of preparations and exposure shares is compact and the smallest squared response is continuous. The result concerns the continuous limit. The minimum number of settings for the percentage grid is a separate question.

## Choosing an experiment {#protocol}

**Integer percentages.** If each population must be a positive integer percentage, the unique maximizing spectrum up to permutation is

$$
100p=(1,1,19,19,20,20,20).
$$

Equal exposure to the 210 distinct assignments attains $1/\gamma\approx50.22643$. The [exhaustive calculation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_experiment.py) checks 407,254 sorted spectra covering 1,120,529,256 labelled compositions. Each coefficient is enclosed between adjacent multiples of $2^{-25}$. For each pair use $5\sum_k f_k^2-(\sum_k f_k)^2$ with outward bounds. Discard a spectrum only if its upper bound falls strictly below an attained lower bound. Compare the remaining scores as rational numbers.

**Two settings only.** When both spectra must be permutations of $28p=(1,2,3,4,5,6,7)$, an optimum is $28q=(2,4,3,7,6,5,1)$. The gain lies between $118380463$ and $118380464$ in units of $10^{-12}$. The pair used in the exact inversion proof gives only $72123$ to $72124$ in the same units.

With freely chosen spectra the following pair gives $499004079<10^{12}\gamma<499004080$ and improves sensitivity more than 6900 times over the exact inversion example.

$$
1000p=(11,25,61,106,114,146,537),\qquad
1000q=(107,83,63,312,201,92,142).
$$

The [pair certificate](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_pair_design.py) uses integer elimination for the lower bound and an explicit weak direction for the upper bound. It covers all 5040 relative permutations for the fixed spectrum and 1848 neighbouring reallocations for the free pair, moving one unit between labels in either or both preparations.

## Two freely chosen preparations {#free-pair}

**A reproducible design.** Each row below lists seven integer counts in site order. Divide both rows by $10^{11}$. The high resolution specifies a rational point for checking the mathematics. An instrument with coarser control needs its own check after rounding.

$$
\begin{aligned}
10^{11}p={}&(1026555962,2479789912,6038791956,10822018525,\\
&11364992588,14556049695,53711801362),\\
10^{11}q={}&(10736302638,8314154596,6355127997,31336563909,\\
&20090024825,9138977755,14028848280).
\end{aligned}
$$

[Integer elimination](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_free_pair.py) on $\ker N$ gives $4994368923149319209764539<10^{28}\gamma\le4994368923149319209764540$. At unit rate the worst-case error multiplier is below $2002.255$. In particular the restriction to two preparations is expensive. The 21-setting protocol above has a multiplier below $46.27$.

### A strict local maximum {#doublet}

The two weakest modes meet. Differentiating just one of them loses the correct stationarity condition. In a fixed basis $W$ of $\ker N$ form

$$
G=W^\top\big(500000(A(p)^\top A(p)+A(q)^\top A(q))-\ell I\big)W,\qquad \ell=10^6\gamma^2.
$$

Use the twelve free probabilities $x$ and the Schur complement $D$ of a positive definite block of size 26. The [interval certificate](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_pair_local.py) encloses a unique zero of the following fifteen equations in a cube of radius $2^{-108}$. The last two variables specify $Y$, a symmetric $2\times2$ matrix with trace one.

$$
D=0,\qquad \operatorname{tr}(Y\,\partial_i D)=0\quad(1\le i\le12).
$$

For the residual $F$, centre $c$, cube $B$ of radius $r$ and approximate inverse $J$, the checker verifies $\|JF(c)\|_\infty+r\sup_B\|I-JF'\|_\infty<r$. This gives a contraction into the cube and forces $J$ invertible. At the zero there are exactly two active modes. With its level and multiplier held fixed, put

$$
\Phi(x)=\operatorname{tr}(YD)-2\operatorname{tr}(D^2).
$$

Throughout $\|x-x_*\|_\infty\le 2^{-33}$ the checks give $Y-4D\succ0$ and $\nabla^2\Phi\prec0$. At the root $\Phi=0$ and $\nabla\Phi=0$. Everywhere else in this cube $\Phi<0$, whereas attaining the same or a higher gain would require $D\succeq0$ and hence $\Phi\ge0$. Thus the maximum is strict in the continuum. Its gain satisfies

$$
499436892314931930841971805\le 10^{30}\gamma_{\rm loc}\le499436892314931930841971806 .
$$

### Which rounding is best? {#grid}

The first six entries of each row are free. The last restores the unit sum. Rounding the local maximum coordinate by coordinate on the grid with denominator $10^{11}$ gives the following centre in counts.

$$
\begin{aligned}
c_p={}&(1026555973,2479789907,6038791952,\\
&10822018514,11364992597,14556049688),\\
c_q={}&(10736302645,8314154594,6355127996,\\
&31336563911,20090024835,9138977750).
\end{aligned}
$$

**Finite optimum.** Allow each of the twelve counts to move independently by at most $12$ units from this centre. The design in [the two rows above](#free-pair) is the unique maximizer among all $25^{12}=59\,604\,644\,775\,390\,625$ such choices. This covers every grid point in the continuous local cube since $10^{11}2^{-33}+1/2<13$. The resulting gap satisfies $9.8655<10^{21}(\gamma_{\rm loc}-\gamma)<9.8656$. The experimental significance of this difference depends on preparation accuracy.

**Why twelve coordinates reduce to two strips.** Set $\tau=4994368923149319209/10^{22}$ and round $10^6\tau^2$ down to a multiple of $2^{-208}$. At this fixed level any design with $\gamma>\tau$ must have $D\succeq0$. In turn use each of four multipliers

$$
Y_\pm=Y\pm T/8,\qquad
T\in\left\{
\begin{pmatrix}1&0\\0&-1\end{pmatrix},
\begin{pmatrix}0&1\\1&0\end{pmatrix}\right\}.
$$

Here $Y$ is the dyadic centre of the multiplier box. On the hull of the count box and the expansion point the [checker](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_pair_grid.py) establishes $Y_\pm\succ0$, $Y_\pm-4D\succ0$ and negative definite Hessians for all four potentials. Each potential at a competing design must therefore be nonnegative and bounded above by its affine tangent. Write $L$ for linearization at the dyadic centre. Combining opposite signs gives

$$
\left|L\,\operatorname{tr}(TD)\right|\le 8L\Phi .
$$

The right side is bounded upwards over the count box. The [exact lattice enumeration](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_pair_rounding.py) encloses the two strips in an ellipsoid with outward rounding, verifies the integer basis change and completes squares with integer arithmetic. Only $56$ shifts satisfy both strip bounds. For $55$ of them a rational plane in the node kernel exhibits a direction below the trial level. An independent full inertia test on every finalist confirms exactly one pair above $\tau$.

### What can be excluded globally {#pair-cap}

Let $\Gamma_2$ be the supremum for two equally exposed preparations. The following bounds apply to the entire pair of simplices, including the limit at zero populations. The gap between them is open.

$$
\gamma_{\rm loc}\le\Gamma_2\le\sqrt{353/900000}<0.019805.
$$

**Geometric obstructions.** Draw the seven points $(p_i,q_i)$ in the plane. Six on one line or five on one ray from the origin force $\gamma=0$. Exchanging the preparations by an involution with $1,2,3$ transpositions leaves at least $5,2,1$ invisible directions, respectively. These statements also constrain entire neighbourhoods through [bounds on the distance to the exceptional sets](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_pair_explore.py).

For the line obstruction let $V$ be the kernel of pair incidence and $D_p$ the diagonal of triple masses. With positive populations, $\ker A(p)=D_pV\subset\ker N$. The determinant of $[D_pV,D_qV]$ in fixed bases has degree $14$ in each row and changes sign under a site transposition. Indeed, this permutation swaps ten pairs of triples and one pair of sites, and the two basis changes on $V$ cancel. An invertible mixing of the two preparations multiplies the determinant by the fourteenth power of the mixing determinant. Choose the first mixed row constant on the six sites. Alternation then requires a Vandermonde factor of degree $15$ in the second row. This forces zero. Continuity covers vanishing populations.

Exchanging the two rows identifies each relative rank permutation with its inverse. Two numerical searches over the $2636$ resulting order regions found no better point. Each search samples a region and cannot exclude the rest of it.

**Two nearly dark sites.** Let $x\ge y$ be the two smallest populations of either preparation $p$. Then $\gamma^2\le(569/1280)(x+y)^2$, regardless of the other preparation $q$. To see why, take the kernel of the pair-versus-triple incidence matrix and multiply each component by its triple mass at $q$. These at least fourteen independent directions annihilate $A(q)$ and belong to $\ker N$ by the vanishing pair sums. Setting the ten bright rows of $A(p)$ to zero leaves a subspace of dimension at least four.

Write $R_{ij}=(A(p)z)_{ij}/(p_i p_j)$. Each incident triple contributes its weight once to $\sum_{j\ne i}(p_j+p_i/2)R_{ij}=0$. At a bright site of mass $h$ the remaining two outputs are multiples of $h(R_{ix}-R_{iy})$ with absolute multipliers summing to at most $(x+y)/2$. The [projection and coefficient calculations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_free_pair.py) bound the sum of squared norms of these five difference rows on $\ker N$ by 14 and the squared norm of the last row by $81(x+y)^2/1440$. Average over four orthonormal directions and both settings to get the bound.

**Away from this face.** If $x+y\ge1/34$ for both settings, isolate both gaps $u=p_5-p_6$ and $v=p_6-p_7$ in the sorted spectrum of each. Group quartets by the numbers of their entries in the top five and top six. The four types have separate integer forms $H_Q$ and share a nonnegative quadratic multiplier $M$ in the seven gaps. The same clearing and coefficient test gives

$$
360000t S_Q\le H_Q,\qquad
\sum_Q H_Q+(34(x+y)-t)M\le19768t^3.
$$

At $t=1$ apply the 105-direction inequality. The alternative $x+y<1/34$ gives an even smaller bound by the preceding rank argument.

**Certified refinement.** A preparation error at most $h$ per coordinate changes the operator norm by at most $\sqrt{15}h$. For a single entry, after multiplying the difference by both triple masses, the three signed increments have nonnegative weights whose sum is at most the product of those masses. Each row has five possible entries and each column three. [Lean checks this estimate](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleContinuity.lean) for the original response. Hence the centre of a cell with radii $r_p,r_q$ gives a gain error at most $\sqrt{15(r_p^2+r_q^2)/2}$.

Sort only the first setting by simultaneous relabelling. Its simplex has uniform prefixes as vertices. Bisect a longest Euclidean edge of the product factors in a cell of highest upper bound. Each new edge has length at most $\sqrt3/2$ times the old maximum by the median identity. After 42 splits along a branch the maximum has shrunk by at least this factor. Using positive barycentres and enclosing each centre gain to within the cell diameter gives converging bounds. Any finite search retains an explicit gap unless its bounds coincide.

**Independent check.** Fix the design, the error budget and a separate validation input in advance. Fit only on the design. For the validation input propagate the weight error through its measured operator and add the validation noise bound. A discrepancy above this sum rejects the joint assumptions about the instrument, the fixed cover and the error bounds. These results concern a specified covariance model. Its physical realization requires independent measurements.

## Verification boundary {#verification}

Lean proves the [least-squares inequality](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleLeastSquares.lean) given a minimizer, [necessity for any estimator](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleSharpness.lean), the [105-direction bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleCeiling.lean) and the [exact 21-setting guarantee](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleOptimal.lean). The formal energy is a sum, so its constant is $n\gamma^2$. Verum checks [finite identities](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_noise_contracts.py) and [signed sums for the 84 cubic coefficients](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleCubic.vr).

The [Lean digit proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleRadix.lean) handles all carries, borrows and high digits. The [monomial decoder](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleSound.lean) uses homogeneity to recover the missing exponent. [Local comparisons](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleLocalCertificate.lean) and the [35 substitutions and cubic](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleGlobal.lean) use the same expressions as the ordered-field proof. The [final theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleBound.lean) derives $716\min_i p_i+2520 S(p)\le168$ and $2100n\gamma^2<n$ for positive preparations, with no per-input bound as a premise.

[Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleLift.vr) checks transport by nonnegative monomials and the assembly of the inequalities under explicit expansion identities and positive denominators. The [integer generator](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_lift_contracts.py) checks 7005 coefficient pairs outside its kernel. The stronger two-setting ceiling uses a separate polynomial certificate and an analytic subspace argument.

The [Lean evaluator](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleEnclosure.lean) recomputes the dyadic matrix products and derivatives from the frame, centre and three proposed matrices. [Executable replay](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/TripleReplay.lean) compares every entry of the [summary](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleRecord.lean) and tests corrupt inputs. The kernel checks its signs and level bracket. [Interval arithmetic](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleIntervalArithmetic.lean), [row sums](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleRows.lean) and [diagonal dominance](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleDominance.lean) supply the bounds for [the root and the strict maximum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleStationary.lean). [The strip theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleStrip.lean) proves the necessary tangent inequalities. [An independent Lean computation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleGrid.lean) reproduces all four curvature checks. Before enumeration the joint replay compares all $28$ integers defining the two outward-rounded strips against the Python calculation.

[Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleInterval.vr) checks the error propagation, inverse tail, contraction, uniqueness and Schur exclusion under explicit hypotheses. The [arithmetic replay](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_interval_contracts.py) is external. The link between the evaluated matrices and the recorded integers is tested by execution. The analytic realization of the Schur derivatives, compactness and scalar calculus are explicit inputs to the Lean argument. The exact lattice search and [numerical solver](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_recovery.py) run outside the kernels. No proof of global optimality on the two simplices follows.
