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

**An invisible direction for the uniform pair.** First suppose the other preparation $p$ has distinct entries. Put $a_i=1/\prod_{j\ne i}(p_i-p_j)$ and define
$$
y_{ijk}=a_i a_j a_k(p_i-p_j)^2(p_i-p_k)^2(p_j-p_k)^2,\qquad
z_{ijk}=(p_i+p_j+p_k)y_{ijk}.
$$
Lagrange interpolation at the seven nodes gives $\sum_k a_k f(p_k)=0$ for every polynomial of degree at most five, by comparing the coefficient of degree six. For fixed $i,j$ the factor multiplying $a_k$ in $y_{ijk}$ is quartic in $p_k$ and vanishes at $i,j$. Hence both $\sum_k y_{ijk}$ and $\sum_k z_{ijk}$ vanish. The first sum kills $A(p)z$, the second kills the uniform response. Summing the second over $j$ gives $2(Nz)_i=0$. This nonzero witness can be normalized. When populations tie, approach by distinct positive entries and take a convergent subsequence of unit witnesses. Both response matrices are continuous at the limit.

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
10^{11}p={}&(1026555970,2479789908,6038791953,10822018521,\\
&11364992600,14556049703,53711801345),\\
10^{11}q={}&(10736302640,8314154595,6355127990,31336563897,\\
&20090024829,9138977754,14028848295).
\end{aligned}
$$

[Integer elimination](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_free_pair.py) on $\ker N$ gives $4994368923149319267710207<10^{28}\gamma\le4994368923149319267710208$. At unit rate the worst-case error multiplier is below $2002.255$. In particular the restriction to two preparations is expensive. The 21-setting protocol above has a multiplier below $46.27$.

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

**Finite optimum.** Allow each of the twelve counts to move independently by at most $16$ units from this centre. The design in [the two rows above](#free-pair) is the unique maximizer among all $33^{12}=1\,667\,889\,514\,952\,984\,961$ such choices. This covers every grid point in the continuous local cube since $10^{11}2^{-33}+1/2<13$. The resulting gap satisfies $4.0709<10^{21}(\gamma_{\rm loc}-\gamma)<4.0710$. The experimental significance of this difference depends on preparation accuracy.

**Why curvature matters.** Restricting all displacements to $12$ units reduces the best gain by between $5.7945\cdot10^{-21}$ and $5.7946\cdot10^{-21}$. With the same denominator it pays to move one coordinate by $15$ units. The proposal separates the two directions that split the weak modes to first order. On the kernel of this derivative it prices distance by the curvature of $\operatorname{tr}(YD)$. This finds a more distant lattice point with a smaller loss of sensitivity. The enumeration below checks the result independently of that metric.

**Why twelve coordinates reduce to two strips.** Set $\tau=4994368923149319267/10^{22}$ and round $10^6\tau^2$ down to a multiple of $2^{-208}$. At this fixed level any design with $\gamma>\tau$ must have $D\succeq0$. In turn use each of four multipliers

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

The right side is bounded upwards over the count box. The [exact lattice enumeration](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_pair_rounding.py) encloses the two strips in an ellipsoid with outward rounding, verifies the integer basis change and completes squares with integer arithmetic. Only $143$ shifts satisfy both strip bounds. For $142$ of them a rational plane in the node kernel exhibits a direction below the trial level. An independent full inertia test on every finalist confirms exactly one pair above $\tau$.

**Freeing the denominator.** Fewer counts can give higher sensitivity. Add the common denominator $N$ to the twelve integer coordinates. The lattice search now seeks both a small displacement $n-Nx_*$ and a small splitting of the two modes. For $N=97\,476\,184\,945$ this gives

$$
\begin{aligned}
Np={}&(1000647599,2417204597,5886384013,10548890786,\\
 &11078161207,14188681920,52356214823),\\
Nq={}&(10465338221,8104320709,6194736320,30545686995,\\
 &19582989764,8908326857,13674786079).
\end{aligned}
$$

[Checking the original matrix](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_triple_free_pair.py) gives $499436892314931930676186<10^{27}\gamma\le499436892314931930676187$. The gap to the local optimum is below $1.66\cdot10^{-22}$. Even $N=17\,248\,348\,842$ admits a pair with $10^{27}\gamma>499436892314931927696982$, above every fixed-denominator design in the certified box. These are two feasible examples. Optimality over all denominators remains open.

**Two count totals, equal exposure.** Each setting is normalized separately. Let the totals be $N$ and $M=N+k$. The [proposal search](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_pair_rounding.py) translates the second block by $-kq_*$ before rounding, and ranks the two probability displacements with their own denominators. Using $N,M\le80\,000\,000\,000$ and $|k|\le128$ gives

$$
\begin{aligned}
N&=75\,058\,095\,472,\quad M=75\,058\,095\,376,\\
Np&=(770513363,1861283075,4532602228,8122800988,\\
&\qquad 8530346995,10925493670,40315055153),\\
Mq&=(8058464279,6240446084,4770038033,23520628029,\\
&\qquad 15079190002,6859542634,10529786315).
\end{aligned}
$$

$$
499436892314931930773449196 < 10^{30}\gamma
\le 499436892314931930773449197.
$$

Both totals are smaller than $97\,476\,184\,945$. The improvement in gain exceeds $9.72\cdot10^{-23}$. The local continuous peak still exceeds this pair by less than $6.86\cdot10^{-23}$. These are comparisons of mathematical precision. The [Lean executable](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/TripleCountReplay.lean) checks both intervals independently of the Python bordered matrix. It constructs $28$ node-balanced columns, verifies an identity minor, separately clears each column's denominators and tests the shifted Gram matrices by exact elimination. Each shot has weight $1/2$. The search does not exhaust the allowed count vectors.

### The whole line through the two preparations {#free-chord}

**Where could a better pair lie?** Let $p_*,q_*$ be the exact local maximizer above. Extend the line through them in both directions until a population first vanishes. Allow each preparation to move independently anywhere on this closed segment. The unique optimum up to exchange is $\{p_*,q_*\}$. The same holds if each shot can deviate from the segment by $10^{-16}$ in the maximum norm while remaining in the simplex. This includes extrapolation beyond either optimum and the diagonal where both settings coincide.

There is a reason to separate the choice of line from the two positions on it. Write $P$ for pair incidence and $D_p$ for the diagonal of triple masses. For positive rows put $z=D_pD_q u$. A common invisible direction exists precisely when some $u\ne0$ satisfies

$$
P D_p u=P D_q u=0.
$$

Indeed the measured rows divide out one diagonal, and zero pair sums imply node balance after multiplication by the other diagonal. These equations are linear in the two preparations. An invertible change of rows preserves their common solution space. [Lean proves both directions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleMix.lean) for strictly positive normalized inputs and outputs. A singular change gives two identical rows. Thus moving along a line can alter noise sensitivity even when it cannot restore lost information.

**A witness that moves with the experiment.** On each rectangle interpolate four node-balanced trial vectors $z_{ij}$ bilinearly. For one shot hold the other parameter at an endpoint. Write $x+y=1$, $x,y\ge0$ for the interpolation weights, $a,b$ for the two site populations of an observed pair, $m$ for one incident triple mass and $r_i=z_i/m_i$ for the two endpoint ratios of that component. Interpolate the weights $z_i$ before dividing by the mass. With $F=abz/m$ the exact error is

$$
\begin{aligned}
F-x F_0-y F_1&=xy\,\frac{x m_0 E_0+y m_1 E_1}{x m_0+y m_1},\\
E_0&=-(a_1-a_0)(b_1-b_0)r_0+
\left(a_0b_0\frac{m_1}{m_0}-a_1b_1\right)(r_1-r_0).
\end{aligned}
$$

Swap the endpoints for $E_1$. All triple masses on this chord are positive. Each summand therefore costs at most $\max(|E_0|,|E_1|)/4$ in absolute error. Add these five allowances to the absolute endpoint row sums. Convexity of the square bounds the energy by the interpolation of the resulting squared bounds. The other shot parameter enters this response linearly. With a common reference $v$, the denominator satisfies

$$
\|z\|^2\ge L(z)=2\langle v,z\rangle-\|v\|^2.
$$

Let $U_{ij}$ be the sum of the padded squares for both shots at a corner. If $U_{ij}<2\tau^2 L(z_{ij})$ at all four corners, then $\gamma<\tau$ everywhere on the rectangle. This also forces the interpolated witness to stay nonzero. [Lean derives this test for the original response](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleChord.lean). [Verum checks](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleMixture.vr) the bilinear identity, the quarter bound, the weighted error estimate and strict interpolation.

The [subdivision](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_chord.py) uses rational endpoints with error at most $10^{-22}$. Put $h=10^{-16}+10^{-22}$ and subtract $4h$ from the certified lower endpoint of the local gain to obtain $\tau$. The [perturbation theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleContinuity.lean) covers the entire tube. The [independent Lean executable](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/TripleChordReplay.lean) reconstructs the endpoint bounds from the dyadic root box and checks every split. In one replay $4931$ rectangles passed the strict test and $13$ lay wholly inside one of the two local boxes after allowing for $h$. The directions are numerical proposals, so the tree can vary. This result uses the local certificate and its analytic premises below.

### Excluding whole families of lines {#line-families}

**Two distinct peaks.** The gain has at least two inequivalent strict local maxima. The [interval calculation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_family.py) for the lower peak gives

$$
471692755128059942384830645\le 10^{30}\gamma_{\rm other}
\le471692755128059942384830646 .
$$

It uses the same Schur and curvature tests, with penalty $4$ and radius $2^{-33}$. The disjoint gain intervals rule out equivalence by relabelling or exchanging shots. A separate [strict cover](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_chord.py) excludes its entire chord plus a max-norm tube of radius $5\cdot10^{-6}$ around each shot. Every rectangle must pass the strict test, including the one containing the lower peak. These results use the interval evaluator and the analytic assumptions of the local proof.

**A single residual for a continuum of settings.** Let $p,q$ be endpoints, $r=ap+bq$, $s=cp+dq$, with nonnegative coefficients summing to one in each row. Assume all triple masses are positive, allowing individual zeros. Choose two pair-balanced vectors $v,w\in\ker P$ and a reference $h$. Write

$$
X=D_pv,\quad Y=D_qw,\quad R=X-Y,\quad
L=2\langle h,X+Y\rangle-\|h\|^2 .
$$

A sufficient test to exclude every pair at threshold $\tau>0$ is

$$
\langle h,D_pw\rangle,\ \langle h,D_qv\rangle\ge0,\qquad
\|A(t)R\|^2<\tau^2 L\quad\forall t\in[p,q].
$$

Only one variable remains in this test. To see why, use the two parts of a trial direction

$$
x=D_r(dv+cw),\qquad y=D_s(bv+aw),\qquad z=x+y.
$$

Both parts are node-balanced. The first vanishes in the first measurement and the second in the second. Their difference is $(ad-bc)R$. Therefore the summed energy of $z$ equals that of $R$ multiplied by $(ad-bc)^2$. Put $k=ad+bc$. Expanding the tangent lower bound at $kh$ gives

$$
\|z\|^2\ge k^2 L+4k\big(ac\langle h,D_pw\rangle+bd\langle h,D_qv\rangle\big).
$$

Since $(ad-bc)^2\le k^2$, for $k>0$ the two estimates give $\gamma<\tau$. At $k=0$ both shots repeat one endpoint and a single-shot kernel applies. [Lean proves the reduction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleFamily.lean) and [Verum checks the determinant and strict comparison](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleMixture.vr).

**Independent endpoint variation.** Keep $v,w,h$ fixed over two convex sets of endpoints. At any fixed actual shot $t$, the squared residual response is convex in the two endpoints, and $L$ is affine. Thus check all vertex pairs at *all possible actual shots*, including those on other chords in the family. For a nominal shot $t_0$ with $\|t-t_0\|_\infty\le e$, the extra allowance in the response norm is at most $\sqrt{15}\,e\|R\|$. The small residual controls the price of moving the line.

**Exact coverage.** Choose endpoints $p_0,q_0$ with precisely one zero each, at different sites, and reduced denominators at most $12$ independently. For each endpoint $u_0$ independently allow all mixtures of the form

$$
u=(1-\varepsilon)u_0+\varepsilon y,\qquad
\varepsilon=1/1000,\qquad y\in\Delta(\operatorname{supp}u_0).
$$

Every pair on every resulting chord has gain strictly below the [attained threshold](#grid) $\tau=4994368923149319267/10^{22}$. Each family needs $6^2$ vertex pairs. The segment joining the two barycentres gives $e=5\varepsilon/6$. The [search](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_family.py) proposes directions using singular vectors. The [independent Lean executable](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/TripleFamilyReplay.lean) accepts only integer directions satisfying all kernel, support and interval checks. It computes orbit sizes and rejects duplicates and incomplete coverage. This is a finite replay separate from the field proof.

There are $923$ primitive centres per facet, hence $7\cdot6\cdot923^2=35\,781\,018$ labelled oriented families, or $8778$ classes up to symmetry. The size of the remaining problem matters. In the product of two fixed endpoint facets these families occupy only $923^2\varepsilon^{10}=8.51929\cdot10^{-25}$ of the flat volume. The small simplices are disjoint because distinct rational centres differ by at least $1/144$ in some coordinate. This fraction concerns the endpoint coordinates, with no claim about a distribution of experiments.

### What can be excluded globally {#pair-cap}

Let $\Gamma_2$ be the supremum for two equally exposed preparations. The following bounds apply to the entire pair of simplices, including the limit at zero populations. The gap between them is open.

$$
\gamma_{\rm loc}\le\Gamma_2\le 11/800=0.01375.
$$

**A shared test direction on every pair of simplices.** Split the first coordinate into bins at $0.093,0.220$ and the second at $0.143$. Two of the seven labelled points must occupy the same one of the six cells. Call their sites $u,v$. For each shot use $a,b$ for their masses, $t=(a+b)/2$, $S=1-a-b$. On the ten edges of the five remaining sites solve the following equations simultaneously for both shots, with $x_{ij}=x_{ji}$.

$$
\sum_{j\ne i}\frac{x_{ij}}{t+p_i+p_j}=0.
$$

Multiply the five equations of a shot by $t/2+p_i$ and sum. Both shots give the very same equation $\sum_{i<j}x_{ij}=0$. Thus the ten rows are dependent, so there is a nonzero solution. Put $z_{uij}=x_{ij}$ and $z_{vij}=-x_{ij}$ with all other entries zero. This single direction is node-balanced and $\|z\|^2=2\|x\|^2$.

For an edge put $i,j$ for its two masses and $s=i+j$. Subtracting a multiple of the corresponding zero equation allows centring by $R$. Cauchy on the four neighbours of each remaining site cancels the factor $1/4$ from $(t-a)^2$ or $(t-b)^2$. Hence $\|A(p)z\|^2\le\sum_{i<j}x_{ij}^2 B$, with

$$
\begin{aligned}
R(c,k)&=\frac{2c+S}{2(c+S)(c+k)},\\
B&=(b-a)^2\left[
\left(\frac{ij}{(a+s)(b+s)}\right)^2+
\sum_{c=a,b}\sum_{k=i,j}
\left(\frac{ck}{t+s}\left(\frac1{c+s}-R(c,k)\right)\right)^2\right].
\end{aligned}
$$

Both sums count positions even when masses tie. For $L=85$ in the first shot and $L=123$ in the second, the [integer certificate](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_joint_ceiling.py) proves $16B\le (L/1000)^2$. By symmetry take $a\le b$ in one bin and $0\le i\le j$ with $i+j\le S$. Each of the three lower bins gives six simplices by coupling the ordered barycentric weights of the two triangles. Each of the two upper bins gives a simplex bisected along an edge. In all $22$ cases clearing the squared denominators leaves a homogeneous polynomial of degree $20$ with nonnegative coefficients.

Dividing by the two exposures and the doubled norm gives $(85^2+123^2)/(64\cdot10^6)$. Continuity covers zero populations. [Lean checks the reduction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleCollision.lean) from the five scalar inequalities and the common witness to the bound. The linear dependence argument, identification of the sparse rows, triangulation and coefficient evaluation remain outside that proof.

**A family test with no grid.** For any two labels $u\ne v$ the same construction gives

$$
64\gamma(p,q)^2 \le (p_u-p_v)^2+(q_u-q_v)^2 .
$$

Indeed, write $B=(b-a)^2 C$ with $C$ the bracket in the edge bound above. By symmetry take $a\le b$ and $i\le j$. In the five nonnegative variables $a,b-a,i,j-i,S-i-j$ clear the square of the common denominator of the entries in $C$. For $1-16C$ the homogeneous polynomial of degree $18$ has $4347$ positive coefficients and no negative ones. [Python](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_joint_ceiling.py) expands the factored numerator and [an independent Lean program](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/TripleContrastReplay.lean) uses the original difference of fractions. There is no division by $b-a$. The factor $16$ is sharp for this scalar inequality, since $i=j>0$ and $a,b\to0$ already give $1/16$ in the first term of $C$. The [Lean implication](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleCollision.lean) assumes this scalar inequality and the common sparse witness described above. [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleMixture.vr) checks propagation to two independent convex combinations.

Take $d=141/50000$. If the same two labels differ by at most $d$ at both ends of the chord, every point on it satisfies that inequality. Thus every pair has $\gamma^2\le d^2/32<\tau^2$, including boundary positions by continuity. For two individual shots the test applies directly, even when extrapolating to the chord endpoints would violate it.

**How much does this exclude?** Use normalized flat volume on two fixed distinct endpoint facets ($n=5$) or on the full product of input simplices ($n=6$). The respective fractions excluded are above $0.40\%$ and $0.57\%$. These measures have different domains. In either case a lower bound is

$$
21\big[1-(1-d)^n\big]^2-210\big[4n(n-1)d^2\big]^2 .
$$

In one simplex the complement of the strip for a fixed pair has volume $(1-d)^n$. Subtract $d$ from the larger coordinate in the two tails, which then partition the smaller simplex up to ties. With a fixed zero there is only one tail. Two different pair constraints form a forest on at most four sites. Root each component at the fixed zero if present, or at any vertex otherwise. Eliminate a free coordinate outside the forest using normalization. Integrate over the two children starting at the leaves, each over length at most $2d$. The remaining coordinates have volume at most $1/(n-2)!$ before normalization by $1/n!$. Squaring the resulting one-factor bounds and subtracting the $210$ pairwise overlap bounds gives the stated estimate. The volume argument is analytic. The rational comparisons are replayed independently.

### Geometry of all seven labels {#joint-packing}

The seven points must fit together. Raising a population also changes the mass available to all the other sites. To retain that dependence in the bound, keep the midpoint equations but centre each row at

$$
R_*(c,k)=\frac{2c+\max(S,2k)}{2(c+S)(c+k)},\qquad \phi(x)=x(1-x).
$$

The centre does not depend on the other neighbour. In the bracket $C$ this gives $16C_*\le S^2$ at unit total mass. Since $\phi(b)-\phi(a)=(b-a)S$, every pair of distinct sites satisfies

$$
64\gamma^2\le [\phi(p_u)-\phi(p_v)]^2+[\phi(q_u)-\phi(q_v)]^2.
$$

**Scalar certificate.** For $a\le b$ and $i\le j$ put $d=j-i$, $r=S-i-j$, $m=\min(d,r)$. Split by the signs of $d-r$ and $a-m$. Only $j$ can exceed half of $S$. In the nonnegative variables $|a-m|, b-a, i, |d-r|, \min(a,m)$ clear the squared denominators of $S^2-16(a+b+S)^2 C_*$. [Python](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_warp.py) and a [separate Lean executable](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/TripleWarpReplay.lean) obtain $9776,9198,7426,7172$ positive degree-20 coefficients on the four cones and no negative ones. The cones include their shared faces.

**Packing with two mass budgets.** Set $N=1200$ and $X_i=4N(\phi(p_i),\phi(q_i))$. All points lie in $[0,N]^2$. Some two are within $N/2$, giving $\gamma\le1/64$. The stronger conclusion $\gamma\le3/200$ uses the two-smallest-populations bound below. Indeed, if $\gamma>3/200$, then the mass $s$ of any two sites exceeds $11/500$ in each shot, since $(569/1280)(11/500)^2<(3/200)^2$. A disjoint pair gives the same lower bound on $1-s$. Hence

$$
4(\phi(a)+\phi(b))=4s(1-s)+8ab\ge4(11/500)(489/500)>1/12.
$$

With this coordinate-sum floor, two points must be within $12N/25$. This contradicts the required separation $32N\gamma>12N/25$.

For both radii split the square into nine equal squares. Two points in one square already suffice. Otherwise there are $\binom97=36$ choices of occupied squares. Use closed coordinate intervals. A lower endpoint $L$ charges at least $\lfloor2N-\sqrt{4N(N-L)}\rfloor$ units of the budget $4N$ on that axis. This uses the smaller inverse, even when a population exceeds one half. If the six other sites leave at most $M<2N$, cap the upper endpoint by $\lceil M(4N-M)/(4N)\rceil$.

If the orthogonal separation cannot exceed $Y\le D$, a distance above $D$ requires a gap above $\lfloor\sqrt{D^2-Y^2}\rfloor$ on this axis. When one ordering cannot achieve it, enforce the other. Split any unresolved box, keeping both halves. [Python](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_packing.py) visits $492$ and $4180$ boxes. [Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/TriplePackingReplay.lean) changes the order of the tests and visits $494$ and $4234$. Both exhaust the continuous boxes with outward rounding. [The field proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleCollision.lean) takes the sparse witness, scalar certificate and packing implications as premises. The finite replays run outside the proof kernel. The rank argument is analytic.

### Combining two subspace bounds {#nested-rank}

**Two nested subspaces.** Let $s=x+y$ be the sum of the two smallest populations in one shot. For any second shot,

$$
\gamma^2\le\frac9{32}s^2.
$$

Start with positive populations. The trace inequality derived below for intermediate populations holds for any $s>0$. Sort the other five masses in increasing order. Retain the first two difference rows, then the first three. The first restriction leaves at least one direction, the second at least two. Both subspaces constrain the same $\gamma^2$.

Set $\sigma=xy/s^2=\alpha(1-\alpha)\le1/4$. With $w_i,F_i,K_i$ as in the trace bound,

$$
(1+w_i)^2(1-2\sigma-K_i)=(1-4\sigma)(2w_i+1+2\sigma)\ge0 .
$$

Each $F_i$ decreases. In the last row for the pair $x,y$ each of the five entries is at most $xy/s=s\sigma$. Thus for $k=2,3$,

$$
\frac{\gamma^2}{s^2}\le (1-2\sigma)B_k+\frac{5\sigma^2}{2(k-1)},
\qquad B_k=\frac{\sum_{i=1}^k F_i(0)}{4(k-1)}.
$$

Both $B_k$ are convex in the ten coordinates $u_{ij}=2w_i/(w_i+w_j)$, $i<j$. The reverse coordinate is $2-u_{ij}$ and Cauchy on four neighbours makes the quadratic form in $F_i$ nonnegative. These coordinates lie in $[0,1]$ and satisfy $u_{ij}\le u_{ab}$ whenever $i\le a<b\le j$. Cut all ten at a common threshold $r\in[0,1]$. Averaging the arrays $\mathbf 1_{\{u_{ij}\ge r\}}$ in $r$ recovers the point. It suffices to check order-preserving binary arrays. Of $1024$ possibilities, $42$ qualify. The maximum of $(2B_2+3B_3)/5$ on them is $9/32$. Hence

$$
\gamma^2/s^2\le (1-2\sigma)\frac9{32}+\frac74\sigma^2\le\frac9{32}.
$$

At a boundary take limits after clearing $s$.

**Four-site budget.** If $\gamma>9/625$, every pair in either shot carries more than $2/75$ of the mass. Adding three pair bounds shows that every triple carries more than $1/25$. The remaining four sites have less than $H=24/25$.

Rescale both rows by setting $p'=p/H$ and $q'=q/H$. The response is homogeneous of degree one, giving gain $\gamma/H$. Each row now sums to $25/24$. The geometric bound only requires positivity and $i+j\le S=1-a-b$ for any two spectator sites. The quartet bound guarantees this. For any pair its rescaled mass $z$ lies between $1/36$ and $1-1/36$. The upper limit follows by adding a disjoint pair.

For $N=1200$ the packing budget on each axis is now $4N/H=5000$. Any two coordinates on one axis sum to at least $4Nz(1-z)\ge129$. The required distances strictly exceed $32N(9/625)/H=576$. This is impossible in all $36$ occupancy patterns. [Python](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_packing.py) closes $8934$ boxes and [Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/TriplePackingReplay.lean) visits $8942$ in a different order. Both programs independently enumerate the binary arrays and check the rational constants. The dimension count, trace bounds and passage from binary arrays to arbitrary populations are analytic.

[Lean derives the scalar bounds](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleNested.lean), including monotonicity, convexity, both row contributions and the floor on coordinate sums. [The connection to the original operator](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleCollision.lean) proves homogeneity and the final bound given the packing and sparse witness premises. Within a search cell, for each pair we can take $H$ to be the largest combined mass of those two sites and any two spectators over all vertices of both shots. Affinity extends this budget to the interior.

### Pair-specific mass budgets {#local-packing}

Take $x\le y$. The two smallest sites can carry little information even if their sum passes the preceding test. On the five triples through their common edge the coefficients are $f_i=xy/(s+h_i)\le M=2s\sigma/3$ since $h_i\ge y\ge s/2$. Extend the row by zeros. For the node incidence matrix $N$, we have $(NN^\top)^{-1}=I/10-J/90$ with $J$ all ones. The two distinguished node sums are both $\sum f_i$, the others are $f_i$. Hence

$$
\|\Pi_{\ker N}f\|^2=\frac{9\sum f_i^2-(\sum f_i)^2}{10}\le 2M^2.
$$

The slack in the numerator is $8\sum_i f_i(M-f_i)+2\sum_{i<j}(M-f_i)(M-f_j)$. We can use this projection since every trial is balanced. In the two trace bounds replace $5\sigma^2$ by $8\sigma^2/9$. Keep the same weights $2/5,3/5$ and use $\sigma^2\le\sigma/4$.

$$
\begin{aligned}
\gamma^2&\le s^2\left[(1-2\sigma)\frac9{32}+\frac{14}{45}\sigma^2\right]\\
&\le\frac9{32}(x^2+y^2)+\frac7{90}xy\le\left[\frac7{25}(x+2y)\right]^2 .
\end{aligned}
$$

The last comparison follows by expanding in $x,y-x$. If $\gamma>7/500$, every sorted pair $a\le b$ has $a+2b>1/20$. Every triple then exceeds $1/20$, every quartet has mass at most $H=19/20$ and each site has mass below $9/10$ by taking two disjoint triples in its complement.

Set $r=1/19$, $a'=a/H$, $b'=b/H$. Then $\phi(a')+2\phi(b')\ge r(1-r/2)$. For $b'\le r/2$ use the common factor $1-r/2$. For $r/2\le b'\le1-r$ use concavity of $2\phi$ at the endpoints. In the packing take $N=5700$, $K=4N$, $X=K\phi(a')$, $Y=K\phi(b')$. Thus $\max(2X+Y,X+2Y)\ge1168$ on each axis. The mass budget is $K/H=24000$ and the separation must exceed $D=32N(7/500)/H=2688$.

**Local contrast.** For each pair on each axis subtract the three smallest lower mass bounds outside that pair from $24000$ and cap the result at $K$. Call this $C$. It bounds the sum of the two masses $A,B$ in units of $K/H$ and any two others. Rescale each shot separately to this allowance. The zero equations for the common trial only change by a row factor. Thus the two components of separation can each be reduced to

$$
|A-B|\left(1-\frac{A+B}{C}\right).
$$

Indeed, on each axis rescaling by $C$ and then restoring the units gives $C|\phi(A/C)-\phi(B/C)|$. The common trial is unchanged, so the same Euclidean threshold applies to the two reduced components.

Taking both smaller inverse branches preserves the original gap and can only increase this bound. Indeed $(1-s/C)/(1-s/K)$ decreases with $s=A+B$ when $C<K$, and for $C=K$ the gap is unchanged. If the smaller inverses lie in $[l,u]$ with $2l<C$, put $d=\min(u,C/2)$. The contrast is at most $d(1-d/C)-l(1-l/C)$ by the shape of the parabola. For $2l\ge C$ no positive spectator pair fits. Take limits from positive populations to include the boundary.

[Python](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_packing.py) closes $18439$ boxes in $21$ patterns up to exchange. [Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/TriplePackingReplay.lean) visits $21536$ boxes for all $36$ patterns. Thus $\Gamma_2\le7/500$. The [scalar proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleDark.lean) and [separate rescaling](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleCollision.lean) use the trace, cut, witness and packing premises. The projection formula and the reduction to boxes are analytic. The two finite covers run outside the kernel.

### A correction shared by the two shots {#shared-transfer}

The pair test has an unused freedom. One can change the two entries on an edge by the **same** amount while retaining balance. In each shot set $d=a-b$, $D_e=(a+b)/2+i+j$ for spectator edge $e$, and take $S$ to be the largest spectator pair mass. Use subscripts $p,q$ to distinguish the shots. For the [common solution](#pair-cap) $x$ and any two real coefficients $c,f$ put

$$
w_e=\frac{x_e}{2}\left(\frac c{D_{p,e}}+\frac f{D_{q,e}}\right),\qquad
z_{uij}=x_e+w_e,\quad z_{vij}=-x_e+w_e .
$$

All other entries vanish. The incident sums of $w$ vanish at each spectator, hence its total also vanishes. Thus $Nz=0$ and $\|z\|^2=2(\|x\|^2+\|w\|^2)$. In the first shot write $s=i+j$ and

$$
\Delta_e=d_p-c-fD_{p,e}/D_{q,e},\qquad
h_e=w_e-\frac{d_px_e}{2D_{p,e}}=-\frac{\Delta_e x_e}{2D_{p,e}} .
$$

The two entries are $(a+s)x_e/D_{p,e}+h_e$ and $-(b+s)x_e/D_{p,e}+h_e$. The internal row gives $-ij\Delta_e x_e/((a+s)(b+s))$. On the row joining $u$ to the spectator of mass $i$, the terms in $x_e/D_{p,e}$ sum to zero. What remains is $ai\sum_j h_e(1/(a+s)-R_*(a,i))$ since the incident sums of $h$ also vanish. The same holds for $v$ with $b$. Cauchy over four neighbours cancels the squared factor $1/2$ in $h$. Thus [the scalar estimate](#joint-packing) applies separately to each edge with contrast $\Delta_e$. Exchange shots for the second contribution.

Put $\alpha=S/(a+b+S)$ in each shot, $X=\alpha_p d_p$, $Y=\alpha_q d_q$, $C=\alpha_p c$, $F=\alpha_q f$, $R_e=\alpha_pD_{p,e}/(\alpha_qD_{q,e})$. Summing the two contributions **before** maximizing gives

$$
64\gamma^2\le\max_e\left[(X-C-FR_e)^2+(Y-F-C/R_e)^2\right].
$$

At each corner of a signed rectangle for $(X,Y)$ try either $C=0$ or $F=0$. In each case the squared error is convex in the single remaining ratio, so both ends suffice. For each fixed $R_e$ the expression is jointly convex in $(X,Y,C,F)$. Interpolate both coefficients with the same weights as the coordinates. This gives **one** correction for all edges, even if different corners used different axes.

**Cover.** Above $11/800$ the weighted floor gives $a+2b>11/224$ for sorted pairs. Set $H=213/224$, $N=1200$ and multiply masses by $4N/H$. In these units the axis budget is $358400/71$, the weighted floor rounds down to $241$ and the required separation exceeds $39424/71$. For pair mass $t$ and lower bound $u_0$ on every spectator pair, write $B_0=5047$ and let $J$ bound $t+S$. Then

$$
\frac{(2u_0+t)(B_0-t)}{2B_0+3t}\le\alpha D_e
\le (J-t)\left(1-\frac{t}{2J}\right).
$$

The largest spectator pair carries at least two fifths of the remaining mass. The lower bound is checked at both ends in $t$ by clearing the positive denominator and using concavity. The upper bound decreases with $t$. Signed contrasts inherit the sign of the warped difference and the [local bound](#local-packing). Splitting into $3\times4$ rectangles leaves $\binom{12}7=792$ occupancy patterns. [Python](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_packing.py) visits $34210$ boxes and uses a common correction to close $8113$ of them. [Lean replay](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/TriplePackingReplay.lean) checks $34318$ boxes with the exact rational radius. Thus $\Gamma_2\le11/800$ by continuity from positive preparations.

[Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleTransfer.lean) proves the row identities, interpolation, and the final implication given the trial balance, length and edge bounds. The incidence construction and geometric reduction are analytic. The finite checks execute outside the kernel.

**A sharp scalar refinement.** Independently, for $m=\max(S,2k)$ and the opposite selected mass $d$ replace $R_*(c,k)$ by

$$
\frac{2c+m+(2S-m)d/(5(d+S))}{2(c+S)(c+k)} .
$$

With $T=a+b+S$ this gives $16(T^2+2ab)C_*\le S^2$ for the bracket with the modified centre. [Python](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_warp.py) and [Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/TripleWarpReplay.lean) find $9772,9198,7424,7172$ positive coefficients on the four cones and none negative. At $i=j=S/2$ the internal term alone forces any coefficient of $ab$ to be at most $2T/S+ab/S^2$, tending to $2$ as $a=b\to0$. This sharpness concerns the scalar family only. The global cover uses the unmodified centre.

### A six-site perturbation that follows the chord {#six-site}

Omit site $o$ and divide the other six into three pairs. Choosing one member from each gives eight triples, the vertices of a cube. Give adjacent vertices opposite signs $v_B=\pm1$ and put zero elsewhere. For endpoints $p,q$ write $P_B=m_B(p)$ and $Q_B=m_B(q)$. The trial is

$$
z_B=(P_B+Q_B)v_B,\qquad h=2-p_o-q_o,\qquad
\Delta_{BC}=P_BQ_C-P_CQ_B .
$$

Pair sums of $v$ vanish, so $Nz=0$. Each retained site occurs four times. Thus $\langle z,v\rangle=4h$ and $\|z\|^2\ge2h^2$. Each of the twelve active measurement rows corresponds to a cube edge $BC$. At $r=xp+yq$, $x+y=1$, $x,y\ge0$, its value up to sign is

$$
\frac{r_i r_j}{m_B(r)m_C(r)}(y-x)\Delta_{BC},
\qquad \{i,j\}=B\cap C .
$$

Both masses are at least $r_i+r_j$. The fraction is at most $1/4$. For **every pair of settings on the segment**, including repeats, we obtain

$$
32h^2\gamma^2\le \sum_{BC\text{ edge}}\Delta_{BC}^2 .
$$

At $h=0$ this gives no certificate. Otherwise the norm of the minor vector is convex in either endpoint separately, while $h$ is affine. The same matching must pass at every pair of vertices. The direction $z$ itself changes with the endpoints. [Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleTransversal.lean) derives the estimate from the incidence and mass identities. [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleMixture.vr) checks preservation of the strict norm bound under positive mixing. [Exact checks](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_triple_packing.py) compare all $105$ supports against the original rows.

**A uniform neighbourhood.** Suppose all twelve minors vanish. Independently replace the endpoints by $(1-e)p+eu$ and $(1-e)q+ev$, with arbitrary distributions $u,v$ and $0\le e\le1$. Put $s=1-p_o$, $t=1-q_o$, $a=1-u_o$, $b=1-v_o$. At two distinct pure sites in the support, exactly four minors have magnitude one. The rest vanish. Identical sites or an omitted site yield zero. By bilinearity and the triangle inequality,

$$
\|\Delta'\|\le 2e[(1-e)(sb+at)+eab]\le2e h',
\qquad h'=(1-e)(s+t)+e(a+b).
$$

Thus $\gamma^2\le e^2/8$. For $h'=0$ both shots concentrate at the omitted site and the entire operator is zero. The [pure-site check](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_transversal.py) covers $105\cdot49$ cases. Lean checks the expansion, weighted inequality and final implication given the pure-site decomposition. This excludes $e\le141/100000$ around every chord with a persistent loss described below. The radius denotes a fraction of arbitrary admixture. It is not a coordinate distance.

For the parabolic examples below with $a=28,34,52$, extend the line to both boundary facets. Independently mix $1/400$ of any distribution on the respective support into each endpoint. The exact vertex tests give $\gamma<0.000484$ throughout all three families. At $a=322$ no matching passes even at the central chord. This last failure distinguishes an inconclusive test from a proof of a better design.

### Why vertex gains are insufficient {#blind-midpoint}

**Every strictly positive two-shot design is the midpoint of two strictly positive designs with zero gain.** This includes the strict local maximum.

Call a pair of sites heavy in a row if it carries at least half the mass. Two heavy pairs must meet because the other sites have positive mass. We can select two disjoint pairs that are light in both rows. Number sites from zero. In the cycle $01,23,16,02,36$ consecutive pairs are disjoint. The pair $45$ is disjoint from all five. Colour a pair by the first row in which it is heavy, using a third colour if it is light in both. If no two disjoint light pairs existed, the colour of $45$ would be forbidden throughout the cycle. An odd cycle cannot be coloured with the remaining two colours.

In each row $p$ let $A,B$ be the masses of the selected pairs and $R=1-A-B>0$. Take $t>0$ no greater than any of the four populations. Construct two rows $u,v$ site by site for each $i$.

$$
(u_i,v_i)=
\begin{cases}
(t,2p_i-t) & i\in I,\\
(2p_i-t,t) & i\in J,\\
\big(p_i(1-2B)/R,\ p_i(1-2A)/R\big) & i\notin I\cup J.
\end{cases}
$$

Here $I,J$ are the first and second site pairs. Both rows are strictly positive, normalized and satisfy $u+v=2p$. The first design ties the populations on $I$ in both shots, the second ties them on $J$. The contrast bound gives zero in both cases. Lean verifies [pair selection](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleDisjoint.lean) and [the midpoint construction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleMidpoint.lean). Only the step from ties to zero gain uses the premises of the contrast bound.

Even exact gain values at the ends of a segment can both be zero while the best design lies inside. Excluding a region requires control of how the directions change together.

### Coupling weak response modes {#coupled-modes}

Let vertex $i$ supply two chord endpoints $p_i,q_i$ and vectors $v_i,w_i$ with zero pair sums. Mix all four objects with the same coefficients $\lambda_i$. The direction can now track the geometry. For each pair of vertices define

$$
\begin{aligned}
X_{ij}&=D_{p_i}v_j+D_{p_j}v_i,& Y_{ij}&=D_{q_i}w_j+D_{q_j}w_i,\\
U_{ij}&=D_{p_i}w_j+D_{p_j}w_i,& V_{ij}&=D_{q_i}v_j+D_{q_j}v_i.
\end{aligned}
$$

Write $L_h(z)=2\langle h,z\rangle-\|h\|^2$. It suffices to find a common $h$ satisfying the following conditions for every $i\le j$ and every actual setting $r$ on any chord in the family.

$$
\langle h,U_{ij}\rangle,\langle h,V_{ij}\rangle\ge0,\qquad
\|A(r)(X_{ij}-Y_{ij})\|^2 < \tau^2 L_h(X_{ij}+Y_{ij}).
$$

Indeed $\sum_{ij}\lambda_i\lambda_j X_{ij}=2D_pv$, and likewise for the other three expressions. At fixed $r$ the squared norm is convex and the right side affine. Average and apply the single-residual criterion to the doubled vectors. This proves $\gamma<\tau$ for any two settings on any such chord. Terms with $i\ne j$ capture the interaction between modes. [The Lean theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleCoupled.lean) carries out both interpolations and the passage to the original energy. [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleMixture.vr) checks the bilinear polarization identity.

[The search](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_coupled.py) uses all $14+14$ coordinates of the two kernels. In each of the four parabolic families $a=28,34,52,322$, independently mix up to $1/125$ of any distribution on the respective facet into each endpoint. All four families satisfy $\gamma<499/10^6$. Each certificate checks $36$ vertices and $666$ symmetric conditions. Its pairs of directions span a space of dimension $28$. This dimension concerns the span across the family and makes no claim about the multiplicity of the smallest singular value.

**All quadratic chords through the linear preparation.** On sites $i=1,\ldots,7$ consider nonnegative populations proportional to the values of a polynomial of degree at most two. These form a polygon in the simplex. At each vertex at least two populations vanish, so the roots must be neighbours or the two extreme sites. Each of the seven possibilities gives a vertex after choosing the sign.

Draw lines through $q_i=i/28$ and every vertex, extending to the opposite edges. This gives $14$ boundary points and $7$ sectors up to reversal. Both edges are fixed within a sector. Central projection between the edges is continuous and one-to-one, so the image of an interval lies between the images of its ends. For exclusion we let the endpoints move independently within these intervals. On splitting, we project the midpoint of the first interval afresh.

For any two settings sharing a chord through $q$ we obtain $\gamma<0.00045$. [The independent Lean program](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/TripleCoupledReplay.lean) reconstructed the sectors and checked $425$ nodes, $216$ leaves and $10\,804$ interval bounds. The certificate arithmetic runs outside the proof kernel. The vertex classification and central projection argument are analytic. Chords missing $q$ require a separate check. Even moving both settings by up to $10^{-5}$ each in max norm in the full simplex gives $\gamma<0.00049$ by continuity.

### When the positions of both shots matter {#residual-limit}

Fix the [rational pair](#free-pair) with denominator $10^{11}$. Even on the segment between its two rows, there is a strict limit to reusing one residual. For $v,w\in\ker P$ put $X=D_pv$, $Y=D_qw$, $S=X+Y$, $R=X-Y$ and $r(t)=(1-t)p+tq$. Consider the most favourable uniform ratio, dropping both cross sign conditions and replacing the tangent by the exact squared norm.

$$
\rho=\inf_{S\ne0}\max_{0\le t\le1}\frac{\|A(r(t))R\|}{\|S\|},
\qquad 0.0006813223<\rho<0.00068133 .
$$

**Lower obstruction.** Use $t=(0,382079/10^6,1)$ with relative weights $\mu=(20251,10^6,16534)$ and $\ell=6813223/10^{10}$. At these three settings the quadratic form

$$
\sum_{j=1}^3\mu_j\left(\|A(r(t_j))R\|^2-\ell^2\|S\|^2\right)
$$

is positive definite on the full $14+14$ coordinates. [Integer elimination](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_residual.py) and [independent Lean replay](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/TripleCountReplay.lean) check the rank of $P$, the basis of its kernel, exact column scalings and all leading minors. On the unit sphere of coefficients this form has a strictly positive minimum and $\|S\|^2$ is bounded above. This gives a uniform strict margin on the ratio. The three settings only test simultaneous inequalities. They do not change the experiment.

The same separation holds for any fixed nonnegative mixture of squared responses, normalized by the corresponding sum of squared norms. Add the quadratic inequalities with the mixture weights. A tangent can only reduce the available norm budget. [Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleCoupled.lean) proves the averaging implication and [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleMixture.vr) checks its order argument.

**Upper witness.** A least generalized eigenvector of the weighted problem proposes a single residual. Rounding, projection and the [mixed test](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/TripleCoupledReplay.lean) on the entire segment certify the strict upper endpoint including the signs. The threshold $\rho$ belongs to the proof method. A single uniform test cannot reach $\gamma_{\rm loc}$ even here. The [two-position construction](#free-chord) retains the dependence on both shots that the uniform test drops.

**A test for the actual pair.** For a hull of ordered pairs keep separate centres $p_0,q_0$ with a common maximum coordinate radius $e$. For each mixed term let $R=X_{ij}-Y_{ij}$. It suffices to check the two signs and

$$
\sum_{r\in(p_0,q_0)} \left(\|A(r)R\|+\sqrt{15}\,e\|R\|\right)^2
< 2\tau^2 L_h(X_{ij}+Y_{ij}).
$$

[Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleCoupled.lean) transfers each cost separately. The mixed test then applies at the two endpoints. This covers the joint hull of shot pairs only. It makes no claim about all positions between the shots.

In the [global search](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_coupled.py) this test runs before the whole-chord test. Around the rational control pair, mix each row independently with any probability vector at fraction $1/2000000$. The result satisfies $\gamma<0.0005$. Around the [second peak's rational seed](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_family.py) the same construction with fraction $1/50000$ gives $\gamma<0.000499$. Each product has $49$ vertices and $1225$ mixed conditions. Only the latter bound excludes a competing maximum.

### How the response changes across a whole product {#joint-secants}

A weak direction can rotate as both preparations vary. Give each corner $(p_i,q_j)$ a balanced trial $z_{ij}$ and interpolate it with the product weights $\lambda_i\mu_j$. To control the first shot, fix $j$ and write $z_i=z_{ij}$. The second shot uses the same table with the roles exchanged.

Fix an edge and one incident triple. At vertex $i$ let $a_i,b_i$ be the edge populations, $m_i$ the triple mass and $f_i=a_i b_i/m_i$ with value zero when the mass vanishes. Split the trial component into $u_i+v_i$, putting it entirely in $u_i$ at positive mass and in $v_i$ otherwise. A bar denotes the mean with weights $\lambda_i$. For $\bar m>0$ set

$$
F=\frac{\bar a\bar b}{\bar m},\qquad
r=\frac{\bar u}{\bar m}\in\operatorname{conv}\{u_i/m_i:m_i>0\},\qquad
t=\frac{F}{\bar m}\in[0,1/4].
$$

The ratio uses the weights $\lambda_i m_i/\bar m$. The last interval follows from $\bar a+\bar b\le\bar m$. At zero mean mass set all three quantities to zero. Only zero-mass vertices then have positive weight, so no interval for the active ratio is needed. Expanding the products of means gives an exact correction to linear interpolation.

$$
\begin{aligned}
D_{kl}&=a_k b_l+a_l b_k-m_k f_l-m_l f_k,\\
E_{kl}&=(f_k-f_l)(u_l-u_k)+D_{kl}r+(m_k v_l+m_l v_k)t,\\
F(\bar u+\bar v)&=\overline{fu}+\sum_{k<l}\lambda_k\lambda_l E_{kl}.
\end{aligned}
$$

When $m_k=0<m_l$ the correction is $m_l v_k t-f_l u_l$. Dropping $v_k$ would lose a contribution that can appear only in the interior. For example, let one vertex have all its mass outside the triple and the other split it equally between the two edge sites. A component equal to one at the first vertex and zero at the second contributes zero at both ends and $1/16$ at the midpoint.

For each $k,l$ add the five signed intervals on each edge before squaring. Call the resulting box of vectors $\mathcal C_{kl}$. Keep the same vertex pair across all $21$ coordinates. For $n$ vertices put $Y_i=A(p_i)z_i$ and

$$
c=\frac{n-1}{2n},\qquad
B_i=\sup_{C\in\{0\}\cup\bigcup_{k<l}\mathcal C_{kl}}\|Y_i+cC\|^2 .
$$

Since $\sum_{k<l}\lambda_k\lambda_l=(1-\sum_i\lambda_i^2)/2\le c$, the correction lies in the convex hull of these scaled boxes and zero. For one vertex it vanishes. Convexity of squared norm gives $\|A(\bar p)\bar z\|^2\le\sum_i\lambda_i B_i$. Averaging over the other shot is linear before squaring. Repeat in reverse order. It suffices to check at every corner, with a single $h$,

$$
B^{(1)}_{ij}+B^{(2)}_{ij}<2\tau^2 L_h(z_{ij}).
$$

The right side interpolates exactly and is bounded above by $2\tau^2\|z\|^2$ at the interpolated trial. Strictness rules out a zero trial and gives $\gamma<\tau$ throughout the product.

**Three tests in twelve dimensions.** Independently replace each row $p$ by $(1-1/d)p+y/d$ for arbitrary probability vectors $y$.

* Around the [rational control pair](#free-pair), $d=7500$ gives $\gamma<0.0005$.
* Around the [second seed](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_family.py), $d=300$ gives $\gamma<0.000499$.
* Around $(0,0,0,1,2,3,4)/10$ and its reversal, $d=50$ gives $\gamma<0.000499$, including faces with zero triple mass.

Only the last two bounds exclude an improvement on the leading pair. [Python](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_hull.py) proposes the fields numerically and accepts only by integer arithmetic and exact comparison. [Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleHull.lean) proves the identity, interval and averaging steps and joint implication. [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleMixture.vr) checks the aggregated identity. The mapping of the component intervals to the vector bounds is analytic. The [independent Lean program](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/TripleHullReplay.lean) checks all $147$ corners outside the kernel.

### Transporting a weak subspace {#moving-frame}

A pair of nearly invisible directions may exchange their order. Following just the smallest singular vector can then reverse a sign or swap the two directions. Instead fix a common coefficient space at the centre and transport its whole image. The result is an explicit field of trial subspaces with a verified rank and motion bound. It need not coincide with the exact spectral subspace away from the centre.

**Construction.** Let $M$ stack the two raw responses on the balanced space and put $G=M^\top M$. At the barycentre take orthonormal weak and complementary frames $U,V$, with diagonal blocks $\Lambda,\Sigma$ of $G$. The first variation of an invariant graph over $U$ is determined by

$$
\Sigma T-T\Lambda=-V^\top(\mathrm dG)U,\qquad
T_{ab}=-\frac{(V^\top(\mathrm dG)U)_{ab}}{\Sigma_{aa}-\Lambda_{bb}}.
$$

Indeed, insert $U+VT$ into the invariance equation, project onto $V$ and keep first-order terms. Only the gap to the complement occurs. If the split is degenerate the proposal is unavailable. Internal multiplicities are allowed. For the response coefficient $ab/m$ use $(b\,\mathrm da+a\,\mathrm db-(ab/m)\,\mathrm dm)/m$. A zero barycentric mass vanishes on the entire hull.

Use the affine frame $(U+VT)W$ as a proposal. Choose $WW^\top$ positive with trace one to reduce the first variation of the trace energy across population coordinates. The [implementation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_frame.py) solves the trace-constrained least squares problem. If the solution leaves the positive cone it stops halfway from the uniform metric to the boundary. Round the intercept and slopes once and project onto the node kernel. This gives a single affine map even for redundant vertices. All subsequent bounds use its actual integer columns. Neither a Taylor remainder assumption nor a uniform spectral gap on the cell is needed.

**How far can the subspace turn?** For corner frames $Z_i$, barycentric weights $w$ and $H=\sum_i Z_i$, write $Z(w)=\sum_i w_iZ_i$. Suppose that for all coefficient vectors $a$ and all corners

$$
\langle Ha,Z_i a\rangle\ge c\|a\|^2,\qquad
\|Ha\|^2\le L\|a\|^2,\qquad
\|(Z_i-Z_j)a\|^2\le B\|a\|^2,\quad c>0.
$$

Diagonal dominance of the symmetric part and maximum absolute Gram row sums suffice. The first bound survives averaging. Cauchy gives $c^2\|a\|^2\le L\|Z(w)a\|^2$, proving constant rank. Remove the common weights $\min(w_i,v_i)$ from two mixtures. The remaining mass on each side is $\delta=\frac12\sum_i|w_i-v_i|$. The normalized difference is a convex combination of vertex differences if $\delta>0$, and the displacement vanishes otherwise. Thus

$$
\|(Z(w)-Z(v))a\|\le\frac{\sqrt{BL}}{c}\,\delta\,\|Z(w)a\|.
$$

Taking the nearest vector in the other image can only lower this distance. Exchanging the two mixtures gives the same bound in reverse. This controls the two directional gaps of the images. The [Lean proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleFrame.lean) includes arbitrary common subweights and the zero remainder case.

**Testing the entire field.** Use the [same scalar quantities](#joint-secants) for each column, with the index now running over corners of the product. For each edge sum the following doubled coefficients over its five triples, keeping signs. Stack both shots into $2P_{ij}$.

$$
f_i u_j+f_j u_i+D_{ij}r+(m_i v_j+m_j v_i)t.
$$

The double mean of $P_{ij}$ is exactly $M(w)Z(w)$. Meanwhile $\|Z(w)\|_F^2=\sum_{ij}w_iw_j\langle Z_i,Z_j\rangle_F$. By convexity of squared norm the following bounds for every pair, including the diagonal, suffice for $\gamma<\tau$.

$$
\sup_{P\in[P_{ij}]}\|P\|_F^2<2\tau^2\langle Z_i,Z_j\rangle_F .
$$

Here the box uses the ratio intervals above. If every balanced column had at least the threshold gain, the sum of their energies would violate this inequality after averaging. [Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TriplePencil.lean) verifies the scalar identity, factorization, cross products and implication for the original gain given the row identities and bounds. [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleMixture.vr) separately checks the aggregated scalar reconstruction. The spectral construction, the assembly of the row intervals and the matrix bounds by row sums are analytic. The [Lean executable](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/TripleFrameReplay.lean) independently checks the integers outside the kernel.

With the same independent admixtures as above, the leading seed at $d=1500$ has $\gamma<0.0005$ and motion factor $\sqrt{BL}/c<1/8$. The second seed at $d=800$ has $\gamma<0.000499$ and factor below $1$. Each chart has rank $2$ on its entire domain. Together these tests cover $2450$ unordered corner pairs. Only the second threshold excludes improvement on the leading peak. The motion bounds concern the constructed trial images.

**Limit on large cells.** In a [diagnostic run](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_frame_scan.py) over the first $4096$ search cells, group all centre modes below the certified lower threshold. The ranks $1,2,3,4,5$ occurred $2224,1512,240,111,9$ times. Exact arithmetic confirmed the trace bound at every centre. In every cell at least one corner failed it for that initial chart. No cell was discarded by the frame test. These failures concern the chosen affine fields. They cannot certify a competing design.

### Why one chart fails at a positive threshold {#affine-barrier}

**Theorem.** Let $Z(p,q)$ be a nonzero matrix field on the product of simplices, affine in each argument separately, with any finite number of node-balanced columns. Let $S,T$ independently range over the five-site subsets and use $p=\mathbf1_S/5,\ q=\mathbf1_T/5$. At each of the $441$ pairs the two measurements have at most $20$ active rows together. Thus at least $8$ balanced directions are invisible at each pair. Yet at some pair

$$
\|A(p)Z\|_F^2+\|A(q)Z\|_F^2>2(1/100)^2\|Z\|_F^2 .
$$

The strict violation persists for nearby positive preparations. This rules out a global trace certificate of the preceding form even at more than twenty times the leading gain. It leaves open local charts, nonlinear fields and a point-dependent choice of coefficients within a frame. The number $1/100$ bounds the failure of a selection rule. It is **not** a lower bound on the optimum of the experiment.

**Proof by a finite quadratic form.** For one column write $x_{ij}=z(e_i,e_j)$, $y_{ST}=\sum_{i\in S,j\in T}x_{ij}=25z(p,q)$ and $L_S=30 A(p)$. On active incidences of edge and triple $B$, the entries of $L_S$ are $6/|S\cap B|$, hence integers. Use the forms

$$
\begin{aligned}
W&=\sum_{S,T}\big(\|L_S y_{ST}\|^2+\|L_T y_{ST}\|^2\big),\qquad
Y=\sum_{S,T}\|y_{ST}\|^2,\\
R&=\sum_{i,j}\|N x_{ij}\|^2,\qquad
Q=10^6\big[100(W+10^6 R)-18Y\big].
\end{aligned}
$$

The penalty is identically zero on admissible columns. If $Q$ is positive definite, summing it over the columns gives $100\sum W>18\sum Y$. Undoing both scales proves the claim by summing over the samples. A zero field at a sample contributes zero to both sides.

**Why two smaller matrices suffice.** The symmetric matrix of $Q$ commutes with simultaneous site permutations on the $1715$ coordinates $(i,j,B)$. If an eigenvector with nonpositive eigenvalue exists, take a nonzero coordinate. Outside the two marked indices one can permute four sites of the same membership in $B$, or two inside one membership class and three in the other. Indeed there are at least five unmarked sites. Permute the labels to put these blocks first, then average the vector over the corresponding subgroup. The chosen coordinate survives and the eigenvalue is unchanged. The subspaces fixed by $S_2\times S_3$ and $S_4$ therefore suffice. Their orbit indicators give matrices of orders $299$ and $202$.

At each positive pivot $a$ with cross column $v$ and trailing block $D$ of order $m$, continue with $D-\lfloor vv^\top/a\rfloor-mI$ using entrywise floor. This lies below the exact Schur complement in quadratic form order. Indeed the lost fraction matrix has entries in $[0,1)$ and its quadratic form is at most $(\sum|u_i|)^2\le m\|u\|^2$. Both runs give only positive pivots, with respective minima $370574301$ and $62032437$ in the displayed integer scale. [Python](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_face.py) sums both orbit indices using indicator arrays. The [Lean executable](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/TripleFaceReplay.lean) builds the orbits by transpositions, counts shared active edges and uses one representative per row orbit. [Kernel proofs](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TriplePivot.lean) justify rounding, elimination and aggregation given the entry and form identities. Symmetry reduction and conversion of the original measurements to the matrix are analytic. The finite runs execute outside the kernel.

### Sorting both shots still requires more than one chart {#ordered-barrier}

**Theorem.** Prescribe any two label orders, independently. Within this single product of order chambers every nonzero separately affine balanced field violates the trace inequality at threshold $1/2000$ somewhere with both preparations strictly positive and strictly ordered. The assertion concerns a field nonzero somewhere in the chamber. It does not require constant rank.

Fix the first shot at the uniform $u$. Order the second by decreasing population and write $v_i$ for the uniform distribution on its first $i$ sites. The seven vertices and all edge midpoints are $q_{ij}=(v_i+v_j)/2$ for $1\le i\le j\le7$. On this slice any affine column has values $y_{ij}/2$ with $y_{ij}=x_i+x_j$ and $x_i=z(v_i)$. Put $D=11179629901440$ and $L(r)=DA(r)$. The matrix of the following form on $245$ coordinates is positive definite.

$$
\begin{aligned}
&\sum_{i\le j}\left[1250^2\left(\|L(u)y_{ij}\|^2+\|L(q_{ij})y_{ij}\|^2\right)-2D^2\|y_{ij}\|^2\right]\\
&\qquad +(1250D)^2\sum_i\|Nx_i\|^2 .
\end{aligned}
$$

[Python](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_face.py) computes the common denominator from fractions. [Lean replay](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/TripleFaceReplay.lean) checks every active division on the prefix counts and obtains the same minimum pivot $49709604742252242536743392359$ by the [same elimination](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TriplePivot.lean) without symmetry reduction. Summing over columns gives a point among these $28$ with RMS trace ratio above $1/1250$ for every nonzero affine slice.

Now choose a strictly ordered first preparation $p$ with $\|p-u\|_\infty<10^{-4}$ for which the slice $q\mapsto Z(p,q)$ is nonzero. Such a slice exists since an affine function of $p$ vanishing throughout that open set would vanish throughout the chamber. Apply the uniform-shot certificate to **this very slice**, keeping its coefficients frozen. Changing only the measuring operator from $A(u)$ to $A(p)$ loses at most $\sqrt{15/2}\,10^{-4}$ in RMS trace ratio by the [closed-simplex bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleContinuity.lean) applied to each column. Thus the ratio exceeds $1/1250-\sqrt{15/2}\,10^{-4}>1/2000$. Moving the second shot slightly into the strict chamber preserves this strict inequality by continuity. This argument uses no bound on the derivatives of the chosen field.

### What continuity forces at pure corners {#face-obstruction}

There is a separate obstruction even for nonlinear fields when exact invisibility is required on every face with one pure shot. At $q=e_j$ the second operator vanishes. For a triple $B=\{u,v,w\}$ missing $i$, set $r_i=0,\ r_w=c\in\{1,2\}$ and the remaining five entries to one. For $t>0$ put $L=1+(5+c)t,\ p=(e_i+tr)/L,\ Z(t)=Lz(p,e_j)$. In row $uv$ the unnormalized masses of the five triples are $1+2t,(2+c)t,3t,3t,3t$. Hence

$$
\begin{aligned}
P_c(t)&=\frac{12(1+2t)L^2}{t}[A(p)z(p,e_j)]_{uv}\\
&=12t Z_{uvi}(t)+(1+2t)\left(\frac{12}{2+c}Z_B(t)+4\!\sum_{\ell\notin B\cup\{i\}}Z_{uv\ell}(t)\right).
\end{aligned}
$$

For continuous $z$ the right limits give $P_1(0)-P_2(0)=z_B(e_i,e_j)$. Let $E$ bound the absolute one-sided slopes of the measured rows with respect to $t$ on these rays, including the exchanged shots. Thus $|P_c(0)|\le12E$. Each coefficient outside either marked site is at most $24E$ in magnitude. If $i\ne j$, a triple through both marks is the only such triple incident at its third site. Node balance there bounds its magnitude by the sum over the other $14$ triples. Therefore

$$
\|z(e_i,e_j)\|_\infty\le336E\qquad(i\ne j).
$$

Exact invisibility forces zero at every such corner. A continuous frame of constant positive rank cannot meet this requirement there. For a separately affine field, $P_c$ is quadratic and $P_c(0)=3P_c(1)-3P_c(2)+P_c(3)$. Six finite measurements suffice for each missing coefficient. With off-diagonal corners zero, the value at the uniform first preparation with second shot $e_j$ is $z(e_j,e_j)/7$. Its pair sums must vanish. Only triples through $j$ survive, and each is isolated by its opposite edge. All diagonal corners vanish as well, so barycentric extension is zero everywhere. The last inference uses separate affinity.

[Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleFace.lean) proves recovery, the corner bound and vanishing from the cleared equations and uniform pair sums. The limit is analytic. [Exact rational tests](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_triple_face.py) check the six-sample functional on every basis coefficient, and the quadratic form above against direct row measurements.

### Further geometric obstructions {#other-obstructions}

Draw the seven points $(p_i,q_i)$ in the plane. Six on one line or five on one ray from the origin force $\gamma=0$. Exchanging the preparations by an involution with $1,2,3$ transpositions leaves at least $5,2,1$ invisible directions, respectively. These statements also constrain entire neighbourhoods through [bounds on the distance to the exceptional sets](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_pair_explore.py).

For the line obstruction let $V$ be the kernel of pair incidence and $D_p$ the diagonal of triple masses. With positive populations, $\ker A(p)=D_pV\subset\ker N$. The determinant of $[D_pV,D_qV]$ in fixed bases has degree $14$ in each row and changes sign under a site transposition. Indeed, this permutation swaps ten pairs of triples and one pair of sites, and the two basis changes on $V$ cancel. An invertible mixing of the two preparations multiplies the determinant by the fourteenth power of the mixing determinant. Choose the first mixed row constant on the six sites. Alternation then requires a Vandermonde factor of degree $15$ in the second row. This forces zero. Continuity covers vanishing populations.

Exchanging the two rows identifies each relative rank permutation with its inverse. Two numerical searches over the $2636$ resulting order regions found no better point. Each search samples a region and cannot exclude the rest of it.

A further [full-spectrum search](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_pair_explore.py) starts one path in each of the $2636$ order chambers. For singular values $s_i$ of the equal-exposure operator and $m>0$ we have

$$
\left(\sum_{i=1}^{28}s_i^{-2m}\right)^{-1/(2m)}
\le\gamma\le
28^{1/(2m)}\left(\sum_{i=1}^{28}s_i^{-2m}\right)^{-1/(2m)} .
$$

Use the limit at a zero singular value. Compare the sum with its largest term and with that term times the number of summands. Increasing $m$ concentrates weight on the weak modes while preserving equal weights on each tied subspace. The numerical proposal smooths the objective near zero. Candidates are compared on the original operator. The search found no improvement and does not exclude any whole chamber.

**How quickly does information return?** Hold a positive $q$ with distinct entries fixed. Normalize $p_i\propto1+\varepsilon q_i^d$ to unit mass. The same departure from a uniform input has very different effects depending on its direction.

$$
\gamma=\Theta_q(|\varepsilon|^{k_d}),\qquad
(d,k_d)=(2,4),(3,3),(4,2),(5,2),(6,2).
$$

In the alternating determinant, the coefficient of order $j$ has degree $14+dj$ in $q$. Division by the Vandermonde factor costs degree $21$. At $j=\lceil7/d\rceil$ the remaining symmetric polynomial has all nonzero coefficients of one sign in the monomial symmetric basis. [Exact interpolation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_pair_challenge.py) checks this on a full basis. The common kernel at zero has dimension one, so the order of the determinant is the order of the least gain. The constants need not be uniform as two entries of $q$ approach equality.

A diagnostic for arbitrary perturbations is the third central moment. Modulo the two affine directions, expand a perturbation in $q^2,\dots,q^6$. Divide the quadratic term of the determinant by the Vandermonde factor and normalize the resulting matrix $H$ by $H_{44}=6\sum_i q_i$, indexing by powers. Then

$$
\det H=-\frac{9261}{256}
\left(\sum_i(q_i-\bar q)^2\right)\left(\sum_i(q_i-\bar q)^3\right).
$$

The first four powers in this basis give signature $(2,2)$. When the third moment vanishes the fifth direction is in the radical after a change of basis. For an arithmetic progression the certificate exhibits a perturbation with cubic gain. This concerns conditioning near a singular pair. It does not establish where the maximum lies.

**A blind pair can look well separated.** In fact every positive $q$ with distinct entries admits blind partners arbitrarily close to uniform, even if the points lie on a strictly convex graph. Use unnormalized $p_i=1+\varepsilon q_i^2+c\varepsilon^3q_i^5$. With the normalization of $H$ above the pure fourth-order coefficient is $\sum_i q_i$, and $H_{25}=-21/4$. Dividing the alternating determinant by the same constant and Vandermonde gives

$$
\varepsilon^4\left(\sum_i q_i-\frac{21}{2}c\right)+O_q(\varepsilon^5),
\qquad 0\le c\le\sum_i q_i.
$$

The two endpoints have opposite signs for all sufficiently small positive $\varepsilon$. By continuity some intermediate $c$ makes the pair blind. Throughout the interval both orderings are fixed and no three points are collinear. A search that keeps only one representative per ordering can miss such a zero.

**Four exact losses on a single curve.** For $i=1,\dots,7$ take $q_i=i/28$ and $p_i=(a+3i^2)/(7a+420)$ with $a\ge-3$. The finite blind parameters are exactly

$$
a\in\{28,34,52,322\}.
$$

At each of these settings both preparations are strictly positive, all seven ratios are different, and precisely one direction in the weights is lost. The gain returns linearly with $|a-a_*|$. [Lean checks explicit witnesses](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleParabola.lean) for all four zeros, including node balance, both normalized responses and nonvanishing of the direction.

Only fourteen determinant columns depend on $a$, each affinely before normalization. Up to a nonzero factor the determinant is the product of the four linear factors and

$$
\begin{aligned}
T(a)={}&3a^6-610a^5+56651a^4-3007368a^3\\
 &+92001364a^2-1480240160a+9851950080.
\end{aligned}
$$

[Exact elimination](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_parabola.py) verifies the identity at the fifteen integers from $0$ to $14$ and checks ranks at the roots. [Lean proves](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleParabolaFactor.lean) the interpolation implication and $T(a)>0$ over the entire real line by a positive constant plus three weighted squares. The determinant samples and degree bound are external inputs. At $a=-3$ only one site is dark. On $\ker N$ the node identity below recovers every missing pair equation from the bright pairs, so the determinant test still applies.

**Can another measurement recover the missing direction?** For $a=28,34,52$ a single weight difference stays invisible everywhere on the positive part of the line. For $a=322$ any two distinct positive positions lose one direction, yet **any three distinct positive positions recover all the weights**. This statement concerns exact identifiability. It gives no uniform stability as positions coalesce.

To see why the positions can move, divide a common invisible vector by the product of the $k$ triple masses and call the result $u$. After cancellation the equations are $P\prod_{j\ne i}D_{r_j}u=0$ for each omitted setting $i$. The products omitting one factor form a basis of binary forms of degree $k-1$. Evaluation at the projective zero of each factor isolates its omitted product. Hence the nullity depends only on $k$ on a fixed line. [Lean proves the three-position equivalence](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TriplePersistent.lean) by two successive linear eliminations. The [integer rank checks](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_persistent.py) give $(14,1,1,1,1)$ in the first three cases and $(14,1,0,0,0)$ in the fourth, for one through five positions.

More generally put $R_B=m_B(p)/m_B(q)$ for triple masses at two positive settings. For each pair, five moment equations suffice to separate all distinct ratios by Vandermonde inversion. Thus after five positions only persistent directions remain. Within a ratio class $\lambda$, group sites by the values of $p_i-\lambda q_i$. Only triples with zero sum of those values occur. A pair determines the value of its third site, so each multiset of three values separates. In a group of size $n$ used $m$ times, the local condition is the kernel of incidence from $m$-subsets to $(m-1)$-subsets. The [finite check](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_triple_persistent.py) verifies the span and rank of the local alternating vectors for all $18$ possible sizes. Imposing the condition in each factor leaves the tensor product of these kernels.

Equivalently, persistence requires and suffices that three disjoint pairs can be chosen with equal values within each pair and zero sum across the three chosen values. Give the eight transversals alternating signs and multiply them by $m_B(q)$. On that support the two masses are proportional. For $a=28,34,52$ the respective matchings are $(16)(25)(34)$, $(17)(26)(35)$ and $(27)(36)(45)$. The general spanning argument and the numerical ranks are separate from the Lean implications.

**Two nearly dark sites.** Let $x\ge y$ be the two smallest populations of either preparation $p$. Then $\gamma^2\le(569/1280)(x+y)^2$, regardless of the other preparation $q$. To see why, take the kernel of the pair-versus-triple incidence matrix and multiply each component by its triple mass at $q$. These at least fourteen independent directions annihilate $A(q)$ and belong to $\ker N$ by the vanishing pair sums. Setting the ten bright rows of $A(p)$ to zero leaves a subspace of dimension at least four.

Write $R_{ij}=(A(p)z)_{ij}/(p_i p_j)$. Each incident triple contributes its weight once to $\sum_{j\ne i}(p_j+p_i/2)R_{ij}=0$. At a bright site of mass $h$ the remaining two outputs are multiples of $h(R_{ix}-R_{iy})$ with absolute multipliers summing to at most $(x+y)/2$. The [projection and coefficient calculations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_free_pair.py) bound the sum of squared norms of these five difference rows on $\ker N$ by 14 and the squared norm of the last row by $81(x+y)^2/1440$. Average over four orthonormal directions and both settings to get the bound.

**Intermediate populations.** For $1/35\le s=x+y\le1/20$ set $\alpha=x/s$ and $w_i=p_i/s$ at each of the five bright sites. Retain a set $I$ of $k\ge2$ such sites and set the other $5-k$ difference rows to zero. At least $k-1$ independent directions survive. For the four other bright sites $j$ define

$$
a_{ij}(d)=\frac{w_i}{w_i+w_j+d},\quad F_i(d)=\sum_j a_{ij}(d)^2-\frac{(\sum_j a_{ij}(d))^2}{10},
$$

$$
K_i=\frac{\alpha^2(w_i+2-2\alpha)^2+(1-\alpha)^2(w_i+2\alpha)^2}{(1+w_i)^2}.
$$

The projected difference row has squared norm at most $F_i(\alpha)+F_i(1-\alpha)$. Its two output multipliers have squared sum $s^2K_i/4$. Taking the trace on the remaining directions gives

$$
\gamma^2\le\frac{s^2}{2(k-1)}
\left[\frac{81}{1440}+\frac14\sum_{i\in I}K_i\big(F_i(\alpha)+F_i(1-\alpha)\big)\right].
$$

[The interval cover](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_pair_ceiling.py) sorts the five $w_i$ and splits closed intervals, preserving ties. It uses $s=1/(1+\sum_i w_i)$ and chooses the cheapest rows separately on each box. Each $K_i$ is separately convex in $\alpha(1-\alpha)$ and $w_i/(1+w_i)$. Each $F_i$ decreases in $d$ since $4\sum a^3\ge\sum a\sum a^2$. For the negative square use $-z^2\le c^2-2cz$ with any fixed $c$. Exact outward rounding gives $4115$ leaves with positive bounds, all below $64543/175000000$ for squared gain.

**Away from this face.** If $x+y\ge1/20$ for both settings, isolate both gaps $u=p_5-p_6$ and $v=p_6-p_7$ in the sorted spectrum of each. Group quartets by the numbers of their entries in the top five and top six. The four types have separate integer forms $H_Q$ and share a nonnegative quadratic multiplier $M$ in the seven gaps. The same clearing and coefficient test gives

$$
10^7t S_Q\le H_Q,\qquad
\sum_Q H_Q+(20(x+y)-t)M\le516344t^3.
$$

At $t=1$ the 105-direction bound gives $516344/(140\cdot10^7)$. If $x+y<1/35$ use the four-direction rank estimate. The intermediate cover closes the gap between the two regimes.

**Certified refinement.** A preparation error at most $h$ per coordinate changes the operator norm by at most $\sqrt{15}h$. For a single entry, after multiplying the difference by both triple masses, the three signed increments have nonnegative weights whose sum is at most the product of those masses. Each row has five possible entries and each column three. [Lean checks this estimate](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleContinuity.lean) for the original response. Hence the centre of a cell with radii $r_p,r_q$ gives a gain error at most $\sqrt{15(r_p^2+r_q^2)/2}$.

Sort only the first setting by simultaneous relabelling. Its simplex has uniform prefixes as vertices. Bisect a longest Euclidean edge of the product factors in a cell of highest upper bound. Each new edge has length at most $\sqrt3/2$ times the old maximum by the median identity. After 42 splits along a branch the maximum has shrunk by at least this factor. Using positive barycentres and enclosing each centre gain to within the cell diameter gives converging bounds. Any finite search retains an explicit gap unless its bounds coincide.

**Independent check.** Fix the design, the error budget and a separate validation input in advance. Fit only on the design. For the validation input propagate the weight error through its measured operator and add the validation noise bound. A discrepancy above this sum rejects the joint assumptions about the instrument, the fixed cover and the error bounds. These results concern a specified covariance model. Its physical realization requires independent measurements.

## Verification boundary {#verification}

Lean proves the [least-squares inequality](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleLeastSquares.lean) given a minimizer, [necessity for any estimator](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleSharpness.lean), the [105-direction bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleCeiling.lean) and the [exact 21-setting guarantee](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleOptimal.lean). The formal energy is a sum, so its constant is $n\gamma^2$. Verum checks [finite identities](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_noise_contracts.py) and [signed sums for the 84 cubic coefficients](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleCubic.vr).

The [Lean digit proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleRadix.lean) handles all carries, borrows and high digits. The [monomial decoder](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleSound.lean) uses homogeneity to recover the missing exponent. [Local comparisons](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleLocalCertificate.lean) and the [35 substitutions and cubic](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleGlobal.lean) use the same expressions as the ordered-field proof. The [final theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleBound.lean) derives $716\min_i p_i+2520 S(p)\le168$ and $2100n\gamma^2<n$ for positive preparations, with no per-input bound as a premise.

[Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleLift.vr) checks transport by nonnegative monomials and the assembly of the inequalities under explicit expansion identities and positive denominators. The [integer generator](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_lift_contracts.py) checks 7005 coefficient pairs outside its kernel. The stronger two-setting ceiling uses a separate polynomial certificate and an analytic subspace argument.

The [Lean evaluator](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleEnclosure.lean) recomputes the dyadic matrix products and derivatives from the frame, centre and three proposed matrices. [Executable replay](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/checks/TripleReplay.lean) compares every entry of the [summary](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleRecord.lean) and tests corrupt inputs. The kernel checks its signs and level bracket. [Interval arithmetic](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleIntervalArithmetic.lean), [row sums](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleRows.lean) and [diagonal dominance](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleDominance.lean) supply the bounds for [the root and the strict maximum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleStationary.lean). [The strip theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleStrip.lean) proves the necessary tangent inequalities. [An independent Lean computation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleGrid.lean) reproduces all four curvature checks. Before enumeration the joint replay compares all $28$ integers defining the two outward-rounded strips against the Python calculation.

Lean connects the [sparse incidence fold](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleSparseBox.lean) to the [original coefficients](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleResponseBox.lean). The [rational jet](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleJetBox.lean) is unique. For an increment $u$, coefficient $f$ and triple mass $m$ it satisfies the exact identity below.

$$
2\big(f(p+u)-f(p)-Df_p[u]\big)-D^2f_p[u,u]
=-\frac{m(p+u)-m(p)}{m(p+u)}D^2f_p[u,u].
$$

[Finite elimination](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleInverseBox.lean) constructs the inverse and bounds its error. [Block elimination](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleSchurBox.lean) and [variation formulas](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleVariationBox.lean) give the [interval system theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleSystemBox.lean) on the original fifteen coordinates. With enclosed inputs and a successful flag it gives enclosures of all assembled expressions for the residual, Jacobian and curvature. [Symmetry](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleHessianBox.lean) and [pullback of the sign](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleCurvatureBox.lean) justify the two successive changes of basis in the tilt test. A singular matrix could not pass that test.

[Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TripleInterval.vr) checks fourteen parametric implications, including the tilted bounds, affine errors and rounding allowance. Seven generated checks replay the signed rounding of the $28$ strip integers. The [generator](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_interval_contracts.py) supplies the numerators, bit tables and discarded-bit flags. The equality of the full computed summary to the record is checked by execution. The analytic identification of the assembled expressions with the Schur derivatives along whole segments, the secant conditions and compactness remain explicit proof obligations. The numeric inputs to the continuous upper bound, exact lattice enumeration and [numerical solver](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/triple_recovery.py) are outside the kernels. Global optimality remains open.
