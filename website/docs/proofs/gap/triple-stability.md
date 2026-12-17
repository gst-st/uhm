---
title: "Recovering 35 triple weights under noise"
slug: /proofs/gap/triple-stability
description: "A sharp error bound, a 21-setting design and the optimum for integer percentages in population covariance measurements."
---

# How to measure the weights of all 35 triples {#design}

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

The [pair certificate](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_pair_design.py) uses integer elimination for the lower bound and an explicit weak direction for the upper bound. It covers all 5040 relative permutations for the fixed spectrum and 1848 neighbouring reallocations for the free pair, moving one unit between labels in either or both preparations. Global optimality of the free pair remains open.

**Independent check.** Fix the design, the error budget and a separate validation input in advance. Fit only on the design. For the validation input propagate the weight error through its measured operator and add the validation noise bound. A discrepancy above this sum rejects the joint assumptions about the instrument, the fixed cover and the error bounds. These results concern a specified covariance model. Its physical realization requires independent measurements.

## Verification boundary {#verification}

Lean proves the [least-squares inequality](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleLeastSquares.lean) given a minimizer, [necessity for any estimator](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleSharpness.lean), the [105-direction bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleCeiling.lean) and the [exact 21-setting guarantee](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleOptimal.lean). The formal energy is a sum, so its constant is $n\gamma^2$. The global ceiling in Lean takes the per-input bound as a premise. The integer polynomial expansion and exhaustive grid comparison are separate checks. Verum checks [finite identities](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_noise_contracts.py) and [signed sums for the 84 cubic coefficients](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleCubic.vr).

A [separate Lean certificate](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleLocalCertificate.lean) checks integer comparisons for the three local expansions and the cubic correction. Monomials occupy separate base-$2^{64}$ digits. Homogeneity eliminates the first variable. Remaining powers use radix 12 locally and radix 4 for the cubic. The last local variable enters linearly. The sum of both nonnegative sides at all ones is below $2^{63}$. Thus after adding $2^{63}$ per digit and subtracting the right side, each high bit survives precisely for a nonnegative difference. The reduction from these comparisons to the real inequality is proved in the text. The grid enumeration and [numerical solver](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_recovery.py) are checked outside the kernels.
