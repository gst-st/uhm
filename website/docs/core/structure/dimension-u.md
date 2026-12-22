---
sidebar_position: 9
title: Unity (U)
description: Dimension VII — integration of all aspects
---

# Dimension VII: Unity (U)

Can a whole change while its parts look unchanged? Switch from an equal mixture of 00 and 11 to an equal mixture of 01 and 10. Individual bit frequencies stay fixed. Joint parity always distinguishes the preparations.

## Joint access and unity {#историческая-предтеча}

U denotes the role of integration. To study it, identify the accessible parts and a difference that only a joint reading can reveal. A seven-dimensional matrix also lets us compare off-diagonal and diagonal weight. These questions require different data.

### Seeing the difference {#интуитивное-объяснение}

The [two opposite-phase preparations](./dimension-a#артикуляция-количество) have identical diagonals and coupling magnitudes. Projection onto their normalized sum, $|A\rangle\langle A|$, gives identical probabilities. Projecting onto either preparation tells them apart perfectly.

## The U weight {#населённость-u}

The pure state $|U\rangle$ has $\gamma_{UU}=1$ and zero off-diagonal entries. A uniform superposition over the other six axes has $\gamma_{UU}=0$ and $\Phi=5$. Thus $\sigma_U=\max(0,1-7\gamma_{UU})$ and $\Phi$ answer different questions.

### Integration measure Φ {#мера-интеграции-φ}

$$
\Phi(\Gamma) = \frac{\sum_{i \neq j} |\gamma_{ij}|^2}{\sum_i \gamma_{ii}^2}
$$

where:
- Numerator — sum of squared moduli of **coherences** (off-diagonal elements)
- Denominator — sum of squares of **diagonal elements**

Diagonal states give zero. Equal sums give one. Writing $P=\operatorname{Tr}(\Gamma^2)$ and $d=\sum_i\gamma_{ii}^2$ gives $\Phi=P/d-1\le7P-1\le6$. Pure states with uniform diagonal attain six. The unobserved part of the diagonal matters when [inferring integration from seven deficits](../dynamics/viability#panel).

### Numerical example of computing Φ {#числовой-пример}

Consider a concrete matrix $\Gamma$ for illustration. Let $N = 3$ (simplified, for three dimensions):

$$
\Gamma = \begin{pmatrix} 0.4 & 0.2 & 0.1 \\ 0.2 & 0.35 & 0.15 \\ 0.1 & 0.15 & 0.25 \end{pmatrix}
$$

**Step 1.** Diagonal elements: $\gamma_{11} = 0.4$, $\gamma_{22} = 0.35$, $\gamma_{33} = 0.25$.

**Step 2.** Denominator (sum of squares of the diagonal):

$$
\sum_i \gamma_{ii}^2 = 0.4^2 + 0.35^2 + 0.25^2 = 0.16 + 0.1225 + 0.0625 = 0.345
$$

**Step 3.** Off-diagonal elements: $\gamma_{12} = 0.2$, $\gamma_{13} = 0.1$, $\gamma_{23} = 0.15$ (the matrix is Hermitian, so $\gamma_{ji} = \overline{\gamma_{ij}}$; here all are real for simplicity).

**Step 4.** Numerator (sum of squares of off-diagonal elements — each element counted twice, $i \neq j$):

$$
\sum_{i \neq j} |\gamma_{ij}|^2 = 2(0.2^2 + 0.1^2 + 0.15^2) = 2(0.04 + 0.01 + 0.0225) = 0.145
$$

**Step 5.** Result:

$$
\Phi = \frac{0.145}{0.345} \approx 0.42
$$

If instead $\gamma_{12} = 0.30$, $\gamma_{13} = 0.24$, $\gamma_{23} = 0.23$ (strong connections satisfying positive semidefiniteness: $\lambda_{\min} \approx 0.0645 > 0$, $P = 0.746$, $P_{\mathrm{diag}} = 0.345$), one obtains:

$$
\Phi = \frac{2(0.30^2 + 0.24^2 + 0.23^2)}{0.345} = \frac{2(0.09 + 0.0576 + 0.0529)}{0.345} = \frac{0.401}{0.345} \approx 1.16
$$

### What the cut requires {#теорема-порог-интеграции}

[D] Choose $\Phi\ge1$ to require at least as much squared weight off the diagonal as on it. [T] Since $d=P/(1+\Phi)$, the effective number of populated axes $1/d$ is at least two. With $R=1/(7P)\ge1/3$ it is at least $14/3$. Differentiation of a separate register needs [its own test](/docs/proofs/consciousness/conscious-window). At $d=1/7$ the cut reduces to $P\ge2/7$, including equality, while [strict majority](/docs/proofs/consciousness/operationalization#t-129) excludes equality.

### Which signs allow the cut? {#какое-содержание-берёт-порог}

Fix $\Gamma=I/7+cS$, $c\ge0$, with $S$ symmetric, diagonal zero and signs $\pm1$ elsewhere. Its trace and nonzero entries force $S$ to have a negative eigenvalue.

$$
\Gamma\succeq0\iff c\le\frac1{7|\lambda_{\min}(S)|},\qquad
\Phi=294c^2,\qquad \Phi_{\max}=\frac6{\lambda_{\min}(S)^2}.
$$

**T-315 [T].** Some admissible strength reaches $\Phi\ge1$ exactly when $S_{ij}=s_i s_j$ for $i\ne j$ with signs $s_i$. Such signs give $S=ss^\top-I$, hence $\Phi_{\max}=6$. Passing still requires $c\ge1/\sqrt{294}$. Each of the $2^7/2=64$ patterns admits a continuum of strengths.

**Sharp bound for all other signs.** Put $t=(\sqrt{65}-3)/2$. Conjugating by diagonal signs makes the first row positive off the diagonal, preserving the spectrum. Only the all-positive pattern in this frame factors. The [exact check](https://github.com/gst-st/uhm/blob/main/website/scripts/check_sign_ceiling.py) tests $S+tI$ for all $2^{15}$ choices of the remaining signs. At each positive pivot $a$ replace the trailing block $D$ by $aD-vv^\top$, where $v$ is the rest of that column. This preserves the test by completing the square. At zero a nonzero off-diagonal entry gives a negative minor, otherwise discard the zero row and column and record singularity. The identity $t^2=14-3t$ reduces every sign test to integers.

Only the all-positive pattern gives positive definiteness. Exactly $21$ cases give singular positive semidefiniteness, the other $32746$ have a negative eigenvalue. Thus $\Phi_{\max}\le6/t^2<1$ for all unbalanced patterns. One negative edge attains equality. On vectors constant on the two endpoints and constant on the remaining five vertices, the matrix is $\left(\begin{smallmatrix}-1&5\\2&4\end{smallmatrix}\right)$ with smaller eigenvalue $-t$. The endpoint difference has eigenvalue $1$, the four contrasts on the rest have eigenvalue $-1$.

**Predicting missing signs.** Under the factorization assumption the recorded signs must multiply to $+1$ around every observed cycle. The product along a path then determines the sign between its ends. With $k$ connected components including isolated vertices, $2^{k-1}$ full patterns remain. Each component has one free flip and the global flip changes nothing. A spanning tree suffices. Positivity alone leaves every pattern possible at sufficiently small strength.

### Connection with Integrated Information (IIT) {#связь-с-iit}

Separate the choice of a frame from the choice of parts. Computing $\Phi$ uses a specified frame. Testing separability requires tensor factors. A causal analysis further requires transitions under interventions. Those inputs cannot be read off a single number.

#### Testing the threshold {#теорема-эквивалентность-порогов}

Consider a product of two pure, uniform qubit superpositions. In the product frame the four diagonal weights are equal, $P=1$ and $\Phi=3$ using the same formula in dimension four. Distance to the product of the marginals is zero. Hence $\Phi\ge1$ does not even require nonzero correlation between subsystems.

#### Comparison with IIT {#сравнение-с-iit}

A comparison needs a common physical system, a map into each model, allowed interventions and a shared testable prediction. The distance to a product above is a separate control statistic. It does not define IIT.

#### Cost {#вычислительная-сложность}

Given a dense matrix of size $N$, summing $N^2$ squared magnitudes suffices. This cost excludes estimating the matrix, selecting a frame and analyzing causal dynamics.

### One inequality on the occupied support {#ворота-суть-одно-неравенство}

Zero populations force the associated rows to vanish. Restrict to positive populations $d_i$ and write $\Gamma=D^{1/2}KD^{1/2}$ with $D=\operatorname{diag}(d_i)$. On this support $K$ has unit diagonal and is positive semidefinite exactly when $\Gamma$ is. For $d=\sum d_i^2<1$,

$$
c_{\rm eff}^2=\frac{\sum_{i\ne j}d_i d_j|K_{ij}|^2}{1-d},\qquad
\Phi=c_{\rm eff}^2\frac{1-d}{d}.
$$

At $d=1$ the support has one axis and $\Phi=0$. Missing edges to unoccupied axes have no identifiable sign.

### What the test cannot see {#чего-ворота-не-читают}

Allow complex phases and change one pair in the all-positive pattern to $i,-i$. The triangle product through this edge changes. Nevertheless $S+zI$ is positive definite at $z=9/4$. On the last five coordinates the four contrasts give $z-1$. In the orthonormal basis of the first two axes and the normalized sum of the remaining five the leading determinants are $z$, $z^2-1$ and $(z^2-1)(z+4)-10z=185/64$. Therefore $c=1/(7z)$ is feasible and $\Phi=6/z^2>1$. The all-positive pattern at this same strength has identical populations and moduli.

Rephasing axes removes six edge phases on full support. The remaining $21-6=15$ cycle coordinates are invariant. The seven Fano lines read seven independent combinations because their edges are disjoint. Positivity may further restrict the allowed values. [Comparing cycles](../../networks/cycle-observations#root)

### Three sums {#три-суммы}

For the native definitions in a fixed semantic frame, put $d_i=\gamma_{ii}$ and
$$
s_1=\sum_i d_i^2,\qquad s_2=\sum_{i\neq j}|\gamma_{ij}|^2,\qquad
s_3=d_E^2+2\sum_{j\neq E}|\gamma_{Ej}|^2.
$$
The exclusion $j\neq E$ prevents counting the E population twice. Then exactly
$$
P=s_1+s_2,\qquad R=\frac{1}{7(s_1+s_2)},\qquad \Phi=\frac{s_2}{s_1},\qquad
\mathrm{Coh}_E=\frac{s_3}{s_1+s_2},\qquad D^{7D}=1+\frac{6s_3}{s_1+s_2}.
$$
Thus these native proxies, and $C=\Phi R$, factor through three real statistics. They are constant on each admissible fibre of $(s_1,s_2,s_3)$. This does not license changing forty-five independent coordinates arbitrarily: positivity, support and singular fibres constrain the allowed states. Permuting axes while fixing E preserves these sums; changing phases at fixed populations and magnitudes preserves them whenever the resulting matrix remains positive semidefinite.

These proxies do not read the Fano-line cycle phases. To show that a structural change affects one of their cuts, show which sum it changes. This limited factorization is useful, but is not the full augmented hierarchy: an independently specified $D^{\mathrm{ext}}=\exp S(\rho_E)$, experiential realization, self-model and probe certificates need not factor through these sums. The [canonical hierarchy](/docs/consciousness/hierarchy/interiority-hierarchy#типизированный-вход) retains those inputs explicitly.

### A limit on redistribution {#пол-которого-диагональ-не-перейдёт}

The cuts $\Phi\ge1$ and $R\ge1/3$ imply $1/7\le s_1\le s_2$ and $s_1+s_2\le3/7$. Hence $s_1\le3/14$ and $s_2\le2/7$. Above the latter limit no redistribution of populations at fixed $s_2$ can restore both conditions. A proposed redistribution must itself preserve positivity.

### What changes a decision? {#единственный-канал-структуры}

The flat family with all positive signs and $c=\sqrt2/(7\sqrt6)$ attains $s_2=2/7$, $P=3/7$ and $\Phi=2$. It lies **inside** the gap between the maxima in T-315. At fixed signs varying strength changes the decision. At fixed magnitudes changing phases can instead change what further increase is possible. The [seven stress readings](../dynamics/viability#panel) can miss even a change in $s_1$.

### What each instrument can see {#что-видит-каждый-прибор}

An observability claim names an observation model, frame, target and admitted state family. The following are algebraic inputs to the named diagnostics, not additive percentages of information.

| Diagnostic | Required state data | Scope |
|---|---|---|
| $P,R,\Phi,\mathrm{Coh}_E,D^{7D},C$ | The three sums above | Native proxies; no arbitrary extension spectrum |
| Population stress | Named populations and declared target | An unclipped fixed-target ratio can recover populations; clipping can lose them |
| Pair magnitudes | Individual complex-entry moduli | No oriented phase recovery |
| Pairwise Gap | Frame-referenced $\vert \sin\theta_{ij}\vert $ | Phase-dependent, with branch ambiguity; not a modulus |
| Seven Fano holonomies | Supported line-cycle phases | Seven independent cycle readings on full support |
| Complete phase passport | Actual support and an oriented fundamental cycle basis | $m-n+c$ cycle phases; missing support is not zero |

A full-rank state with all edges present has 48 coordinates in a fixed frame. Quotienting by axis rephasing leaves 42 local coordinates when the measurement permits that identification. An external phase reference may distinguish those states. A coordinate count cannot quantify information without a distribution and an error model.

The exact cycle fact remains: $K_7$ has cycle rank $21-7+1=15$. The seven edge-disjoint Fano triangles span seven independent directions, leaving eight outside their span. A spanning-forest cycle passport covers all 15, so those eight are not intrinsically unreadable. On sparse support the count and basis change; triangle readings alone need not suffice.

There is also an exact **Euclidean edge-space** projection identity. Give each oriented edge unit norm; each triangle vector has squared norm 3. Fano triangle vectors are orthogonal because their edges are disjoint. A non-line triangle meets three different Fano triangles in one edge each, so its projection has squared norm $3(1/3)=1$ and its residual has squared norm 2. Hence the residual-to-total norm ratio is $\sqrt{2/3}$. The fraction one third concerns the squared norm of the projection. It does not measure a fraction of holonomy modulo $2\pi$ or of information.

## One family as a test {#примеры}

Let $v$ have uniform amplitudes on the seven axes and $\Gamma_\lambda=(1-\lambda)I/7+\lambda vv^\dagger$ for $0\le\lambda\le1$. All seven deficits vanish throughout the interval. Yet $\Phi=6\lambda^2$.

### What disappears when couplings are lost {#распад-единства}

Erasing the off-diagonal entries gives $I/7$. The U weight survives. Phases and the differences readable by a phase-sensitive instrument disappear.

### Threshold and phase transition {#фазовые-переходы}

At $\lambda=1/\sqrt6$, $\Phi=1$ and $P=2/7$. Equality passes the integration test and fails strict purity. The function $\Phi$ is smooth here. A phase transition claim needs a separate dynamical signature such as a loss of stability.

### Octonionic context {#октонионный-контекст}

:::note Chosen octonionic correspondence [D/I]
The assignment $U=e_6\in\operatorname{Im}\mathbb O$ belongs to the declared oriented orthonormal frame. For a specified positive octonionic three-form, its stabilizer is $G_2$ [T]. This group identity does not uniquely assign functional names to axes or determine a physical encoder. [Reversible-identification assumptions](/docs/proofs/categorical/uniqueness-theorem#теорема-единственности) give a conditional comparison theorem. Incidence can constrain labels **after** the required marks are supplied; those marks and the remaining label convention are model data. The [structural derivation](/docs/proofs/minimality/theorem-octonionic-derivation) states the additional algebraic inputs, and [the frame discussion](./dimensions#октонионная-интерпретация) distinguishes its symmetries from physical gauge equivalence.
:::
