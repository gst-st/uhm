---
sidebar_position: 1
title: "Emergent Geometry"
slug: /physics/gravity/emergent-geometry
description: "State distinguishability, the spectrum of three charges, and the operational conditions for a common distance."
---

# Emergent Geometry

The Frobenius and Bures metrics compare preparations. A physical distance compares locations through an operation such as timing a signal. These measurements can vary independently.

## A prediction in ticks {#probes}

Place stations A, B and C in order along a chain. Compare first arrivals with a fixed clock conversion for each probe and no unknown delay at a station. Both probes take two ticks on AB after calibration. The first takes three on BC. A common distance requires **three ticks on BC** for the second probe. Four ticks would rule out a single conversion factor if the difference exceeds the combined uncertainty.

What should AC give? If travel times add along this chain, the answer is **five ticks**. For instance, a detectable front can advance one cell per tick along a unique path with no waiting. A common metric by itself gives only $1\le d(A,C)\le5$ in these units. A shorter arrival could expose a shortcut.

Interference can hide an arrival. Reverse the sign of the amplitude on one arm and repeat. The leading amplitudes $a+b$ and $a-b$ can vanish together only if both paths are silent. With absolute intensity error at most $e$ and $\|a\|^2+\|b\|^2>2e$, a threshold between $e$ and $\|a\|^2+\|b\|^2-e$ separates at least one leading signal from the quiet baseline. Record every missed arrival. [Propagation and interference](../../geometry/response-metric)

With a complete catalogue of transfers, attainable finite costs and relay composition, minimum costs satisfy the directed triangle inequality. Zero cost exactly for coincident stations and reciprocity give a metric. A partial catalogue yields only upper bounds. Comparing resolutions requires testing paths from the actual entry ports and bounding cumulative error under refinement. [Change of scale](../../geometry/network-scales) · [Limiting metric](../../geometry/common-limit)

## Exchange the probes on the return leg {#clock-exchange}

Consider two ways to traverse the same link. Probe $P$ takes $(2,2)$ ticks on the outward and return legs. Probe $Q$ takes $(3,1)$. Both come back in four ticks. Even repeating either round trip indefinitely conceals the discrepancy. At the far end, let the arriving pulse trigger a pulse of the **other** kind. After subtracting the relay delay, one timer at the origin now reads **three ticks in one order and five in the other**. [Directed example in Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/CycleDelays.lean)

[P] For a bench test use two pulse channels on a fixed route. Launch at A, relay at B and read at A. Calibrate the launch, detection and turnaround delays separately for every channel combination on reference paths. Fix a common tick, thresholds, pulse shapes and the time window before opening the test route. Interleave the four combinations in random order. Report late arrivals and misses separately. If a required reading is missing, the four-time test is incomplete. A delay depending on the previous trial, a changing route or an unknown conversion latency can spoil the test.

Denote the corrected times by $T_{ij}$, with $i$ on the outward leg and $j$ on the return. The model assigns positive integer times $F_i,R_j$ to the two legs, independent of the choice on the other leg. It predicts

$$
T_{ij}=F_i+R_j,\qquad
T_{PP}+T_{QQ}=T_{PQ}+T_{QP}.
$$

**Reserve one mixed reading for the test.** If $T_{PP}=T_{QQ}=4$ and $T_{PQ}=3$, the model predicts $T_{QP}=5$. If the two pure times agree, agreement of just one mixed time with them is equivalent, under the model, to $F_P=F_Q$ and $R_P=R_Q$. Subtracting readings in the same column isolates the outward difference. Subtracting within a row isolates the return difference.

### A criterion with calibrated error {#mixed-bounds}

[T] For any nonempty finite family of probes and integer readings of at least two ticks, a split into positive leg times exists exactly when, for one reference probe $r$, every pair satisfies

$$
T_{ij}+T_{rr}=T_{ir}+T_{rj}.
$$

Choose $k$ minimizing $T_{kr}$. Set $F_i=T_{ir}-T_{kr}+1$ and $R_j=T_{kj}-1$. The identities give the required split. Every other split shifts all outward times by one common offset and all return times by its opposite, preserving positivity.

For two probes, give each corrected reading an independently specified interval of allowed integer ticks $I_{ij}$, with lower end at least two. Allow every combination within those intervals. The positive split is compatible with the data exactly when

$$
(I_{PP}+I_{QQ})\cap(I_{PQ}+I_{QP})\ne\varnothing.
$$

The sum of two integer intervals contains every integer between the sums of their endpoints. Choose any common sum and split it separately on the two sides. A split with probe-independent times on each leg exists exactly when **all four intervals share an integer**. For shared calibration errors these tests on outer intervals can still rule out a model. A positive fit must also respect the joint error constraints. [Exact criteria and offset ambiguity in Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMixedClock.lean)

This measures directional differences between probes on the tested route. It leaves the outward and return split sensitive to clock synchronization. Both probes can share a local anisotropy, and opposite changes on successive segments can cancel. Move the relay to intermediate stations, change direction and repeat at finer resolutions. Inferring a common metric tensor would additionally require a local law relating delays to displacements, enough independent directions to identify its coefficients and evidence of a [stable limit](../../geometry/common-limit#criterion).

## The same distances, different actions {#triangle-forecast}

Two devices return a pulse in 12 ticks between **every** pair of distinct stations. In one of them a receiver can always tell where a fresh signal started. In the other, the very same pair of sensors can lose that information completely.

[P] Use stations $A,B,C$. A hidden launch at $A$ or $B$ produces two local first-arrival stamps, at $B,C$. The writer sees only their difference. After both stamps disappear, an independent bit selects which button means $A$. The internal state may undergo an unknown finite sequence of allowed moves before that question. The reader gets the resulting state and the button mapping. Neither the waiting sequence nor the launch clock is supplied.

### Predict the action before showing a signal from A {#held-out-launch}

Measure the first travel times around $A\to B\to C\to A$ and $A\to C\to A$ by forced consecutive legs. Use an explicit local marker at each relay and independently remove its processing delay. Check stationarity, reset and the ability to concatenate first trips. Denote the totals by $L$ and $G$ in the [arrival model](../../geometry/network-scales#arrival-reconstruction). Calibrate the difference of the two sensor stamps once on a reference launch at $B$. Keep the $A$ record on the free network sealed.

[T] Relative to this baseline the predicted difference for $A$ is
$$
\Delta=L-G=d(A,B)+d(B,C)-d(A,C)\ge 0.
$$
The shared return leg cancels. The same quantity is the difference between the two sensor contrasts, since $d(B,B)=0$. This prediction needs no estimate of the unknown launch time.

With exact calibration and any integer error up to $e$ ticks in each stamp, all combinations allowed, **guaranteed action after waiting is possible exactly when**

1. $L>G+4e$.
2. The controller can write two states whose [possible successors never overlap](../../applied/coherence-cybernetics/sensorimotor#arrival-memory) during the wait.

The two candidate intervals for the difference have radius $2e$ each. Equality lets them touch. When disjoint, classify by interval, store the corresponding state and read the late mapping. We assume that the possible successors are decidable and that the controller can implement this write and read.

| Network in ticks | $G$ | $L$ | $\Delta$ | Guarantee with $e=1$ and a stable bit |
|---|---|---|---|---|
| 6 on every link | 12 | 18 | 6 | Yes |
| 4 around the triangle, 8 in reverse | 12 | 12 | 0 | No, even with perfect timing |

In the second network a signal taking the direct link from $A$ to $C$ ties a signal going through $B$. Only the first time is available. Move the receiver at $C$ to $A$ and keep the wiring otherwise unchanged. Now the separation is the pair return of 12 in **both** networks. Erase the controller's bit during the wait and both guarantees disappear.

[Blind test and negative controls](/docs/reference/falsifiability#arrival-test) · [Finite examples in Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaArrivalTrial.lean) · [Joint theorem with internal dynamics](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaArrivalMemory.lean)

## What the observer can recover from a circuit {#moving-geometry}

[P] Fix the physical time unit before the trial. Use exact integer arrivals and stable clocks. A receiver now sends just the residue

$$
r_x=(\phi+T_{xB}-T_{xC})\bmod n
$$

to a [moving reader](/docs/applied/coherence-cybernetics/sensorimotor#moving-reader). The unknown relative offset $\phi$ is common to training and challenge. A common launch time cancels. Use an odd ring of size $n=2m+1$, contacts $L_s(t)=2s-t\bmod n$, references $0,1$ and a detector at zero. Here $L_s$ denotes an action, while $L$ alone denotes the measured circuit time.

[T] The drive adds two. The probe at inspection position $j$ carries $2(r_x+j)\bmod n$. Since two is invertible, the first hit is at $j=(-r_x)\bmod n$. The two taps cover successive positions. Thus $m$ feedback updates plus final inspection suffice for every input and no smaller worst-case budget suffices for this controller. For $n>1$ the input $1$ first lights at $j=n-1$. This tests every odd size, including composite ones.

Expose the source once to a launch at $A$. After acquisition, challenge the frozen path separately with fresh launches at $A$ and $B$. [T] For every fixed offset, arbitrary original contents and arbitrary finite private renewals, the ordered answers agree exactly when

$$
(L-G)\bmod n=0.
$$

Indeed the path separates the trained probe from every different value. Multiplication by two loses nothing here, and the packet difference equals the independently measured detour modulo $n$. The mechanism never receives the calibration totals. The zero difference can have two origins. The timing contrast may vanish in the network, or the instrument may wrap a nonzero contrast to zero. Vary the modulus to tell these cases apart. The [error bound](#held-out-launch) for unwrapped times cannot be used unchanged for a noisy residue.

[Sharp cost in Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactSweep.lean) · [Circuit criterion in Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactTriangle.lean) · [Discriminating test](/docs/reference/falsifiability#moving-test)

### What the placement of the two references forces {#reference-orbit}

[T] The [memory bound](/docs/core/foundations/bond-genesis#pilot-stop) counts points on an orbit. Can we deduce anything about the orbit itself? Assume bijective contact rows, transport and two involutive references. Let $P=L_b L_a$ and suppose the drive first returns $a$ at step $n$. At this stage no ring coordinates, reflection formula or parity have been specified.

Transport gives $L_{P x}P=P L_x$. The reference relation $P L_a P=L_a$ then gives, by induction,

$$
L_{P^i a}=P^{2i}L_a,\qquad z_{P^i a}=L_{P^i a}(L_a a)=P^{2i}a.
$$

If $b=P^i a$ with $0\le i<n$, then $P=P^{2i}$. At $i=0$ the period is one. Otherwise $2i-1$ is a positive return strictly below $2n$. The only such return is $n$, so

$$
2i=n+1.
$$

Thus the position of the second reference is forced and the period is odd. Doubling the index separates all indices on this orbit. When the orbit spans the domain, the minimal reader distinguishes the **original inputs**, including inputs absent during construction. The observation law has been derived for this organization. Selecting a particular odd size would need further evidence.

**Check the coverage premise.** On nine sites with $L_s(t)=2s-t\bmod 9$, choose references $0,3$. The drive visits $0,6,3$ and returns to zero. A controller can check this cycle perfectly while losing a distinction between $1$ and $7$ elsewhere. Even returns are also possible on a partial orbit when the second reference is outside it. [Test for a hidden sector](/docs/reference/falsifiability#hidden-trial).

[Placement and raw signals in Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactParity.lean) · [Realizations and failure case](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactBench.lean)

### Which distances survive a learned change of probe? {#reply-distance}

[T] Draw a directed edge from each setting to the next under $D$. Do the same for $R$ on the replies. Under [exact transfer](/docs/core/foundations/bond-genesis#learned-law) every path projects to a reply path of the same length. The shortest directed distance between the images can only decrease or stay fixed. All distances on the source cycle survive exactly when the response is injective. A collision sends positive distance to zero. Conversely, with injectivity the correspondence of the two orbits preserves every first arrival. This distance counts steps of an instrument. Identifying it with a physical length would require independent calibration.

[Bounded arrival proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaInductionArrival.lean)

### Same reachable states, different effort {#program-distance}

Return to the same question. Count how many stored corrections have to run before a given candidate answer can be reached. Use positive repetitions, charge one unit per correction and allow the empty route. Concatenation gives the triangle inequality. The cost is directed since the return route can take more steps.

On nine positions, retain moves by three and by one. The candidate three places ahead costs one move. Retain only the unit move and it costs three. All nine positions are still reachable. Thus [exact recoding](/docs/core/foundations/bond-genesis#storage-bound) can preserve every intervention and still remove some experiments from a short time window. The [paired trial](/docs/reference/falsifiability#growth-trial) checks the length of each returned route against a separate shortest-path calculation. Treating this cost as a spatial distance would require a calibration of the instrument.

**An exact deadline test.** [T] Work on the same finite contact branch. Choose one marker. For each old correction, ask whether its image of the marker can be reproduced in at most one new correction. This finite test is necessary and sufficient to retain every reachable result at every starting point within every old step budget.

Necessity follows by setting the budget to one. Conversely, each successful test supplies either the empty route or a replacement instruction. Equality at the marker propagates to the whole orbit. Substitute the replacements in any program. No substitution increases length. Consequently, a single pair cannot preserve all deadlines if two distinct nonidentity corrections were directly available. The [proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAccumulationBudget.lean) also shows that the count of strict acquisitions survives recoding.

### A tour that uses every reading {#joint-tour}

[P] Start at $(x,F(x))$ with $FD=RF$. Keep the [chosen commands](/docs/core/foundations/bond-genesis#memory-choice) fixed. Let $q$ generate the corrections and let an extra probe start at the marker. At each turn emit the current question and candidate answer. Advance the extra probe by $q$. When it returns, apply $(D,R)$ to the pair. Otherwise apply $q$ only to the candidate answer.

[T] Suppose the scan has period $m$ and the correction has period $M$. Each question occurs in a block of $M$ readings. The first $M-1$ moves traverse the other candidates at that question. A scan then carries the last candidate into the next block. That block starts one correction behind the preceding block, relative to the reference. No reset is needed.

After $m$ blocks this shift cancels. Indeed $q^m$ fixes every position because the corrections are translations of the same cycle. Both the pair and the extra probe return to their starting states. Exactly $mM$ distinct pairs were emitted, exhausting the [available interventions](/docs/core/foundations/bond-genesis#action-growth). One pair per turn makes this the shortest possible complete display. The switch reads only the return signal. It needs neither period. This is a geometry of tests the device can perform. Which candidate the environment confirms is a separate measurement.

[Motion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaTourMotion.lean) · [Return](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaTourCycle.lean) · [Coverage and minimum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaTourCover.lean) · [Switch](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaTourLamp.lean)

### An unchanged external response can hide a new internal probe {#hidden-probe}

Assign two configurations distance zero whenever the complete device acts identically on all through-going probes. The [neighbouring contacts](/docs/core/foundations/bond-genesis#experimenter) then keep the entire trajectory at distance zero. Yet an internal participant can gain sensitivity. A distance built from the outer response alone cannot distinguish these internal configurations. To compare the geometries specify which local interventions are available to both observers.

### Which distances can the source measure for itself? {#probe-ball}

[T] In the [contact experiment](/docs/applied/coherence-cybernetics/sensorimotor#question-search), keep the anchor and the recorded events fixed. Count one use of a trace or its inverse as one step. The list after $k$ expansions contains exactly one path to each point reachable in at most $k$ steps. Its length is the size of the ball about the anchor in the graph of preparations. The first layer containing a point gives its shortest distance from that anchor. The source measures coincidence by return. It needs no coordinates.

[P] This distance counts operations in the specified alphabet. Retaining a composite as a new unit can shorten distances without adding points. A larger set of reachable preparations and a faster traversal of the same set are experimentally different claims. Agreement on this count alone cannot establish a common physical metric or spatial dimension.

## When do two instruments agree on three directions? {#directions}

Count distinguishable preparations reached by programs of increasing length. Give both instruments the same complete finite command alphabet and fix the units before adding their readings. Each integer channel must satisfy [exchange and restoration](../../core/foundations/selection-and-observers#exchange), admit a reachable minimum and see a nonzero direction. For each command one program must restore both instruments at their respective starts. If the sum obeys the [deflection laws](../../core/foundations/selection-and-observers#turn) with a live perpendicular pair, [five measurements](../../core/foundations/selection-and-observers#five) on one instrument decide whether squared distances are proportional on every history and both counts grow cubically.

For example, weight the three squared coordinates by $(1,2,1)$ on one instrument and $(2,1,2)$ on the other. The sum weights all axes equally. The first two axes have ratios $1/2$ and $2$ between instruments. No common scale exists. Interpreting these directions as physical displacements still requires independent signal tests.

## 1. Space as a Structure of Distinctions

Two distinct stations can prepare identical matrices. Their Frobenius distance is then zero even if a signal takes several ticks to travel between them.

### 1.1 Pre-metric from Coherence

For $M$ labelled preparations, pulling back the Frobenius distance gives a pseudometric on the labels.

$$
d_{\mathcal{G}}(m, n) := \|\Gamma_m - \Gamma_n\|_F = \sqrt{\mathrm{Tr}\!\left((\Gamma_m - \Gamma_n)^2\right)}
$$

Restricting the matrix to selected coordinates defines another readout. There is no invariant real spatial triplet of the six non-clock axes (§4.3).

### 1.2 A spectrum of charges

**T-117 [T].** Average two uniformly bounded single-site observables over $M$ tensor factors. Operators on different factors commute, leaving at most $M$ terms divided by $M^2$ in the commutator of the averages. Its norm is $O(M^{-1})$. A probability law for fluctuations needs separate assumptions on the state and correlations. [Commutator bound](/docs/proofs/physics/emergent-manifold#теорема-коммутативность-макроалгебры)

**T-119 [T].** Choose the three commuting generators of the specified maximal torus of $\mathrm U(3)$. The joint spectra of their averages become dense in an octahedron. Center at its interior origin and scale by $\sqrt M$. The allowed values now approximate every point of $\mathbb R^3$. Choosing the minimal unitization of $C_0(\mathbb R^3)$ gives spectrum $S^3$. A distance on this spectrum still depends on a Dirac operator $D$ through the [spectral construction](/docs/proofs/physics/emergent-manifold#теорема-эмерджентное-пространство)

$$
d_{\text{Connes}}(x, y) = \sup\{|f(x) - f(y)| : \|[D, f]\| \leq 1, \; f \in \mathcal{A}_{\text{macro}}\}
$$

---

## 2. Pre-metric on the Space of States

### 2.1 Frobenius metric in finite dimension

:::tip Theorem 4.1 [T]
The space $\mathcal{D}(\mathcal{H})$ of density matrices with metric

$$
d_F(\rho_1, \rho_2) := \|\rho_1 - \rho_2\|_F = \sqrt{\mathrm{Tr}\!\left((\rho_1 - \rho_2)^2\right)}
$$

is a complete metric space.
:::

**Proof.** The Frobenius norm is the Hilbert–Schmidt norm, inducing a complete metric on $\mathcal{L}(\mathcal{H})$. Restriction to $\mathcal{D}(\mathcal{H})$ (a closed subset) preserves completeness. $\blacksquare$

Spatial localization would require an independently specified map from preparations to physical positions.

---

## 3. Information Geometry

### 3.1 Accuracy of parameter estimation

On a smooth family of full-rank states, define the symmetric logarithmic derivatives by $\partial_i\rho=\{\rho,L_i\}/2$. The corresponding quantum Fisher information matrix is

$$
g_{ij}^{(F)}(\rho) = \frac{1}{2}\mathrm{Tr}\!\left(\rho\{L_i, L_j\}\right)
$$

For $n$ independent preparations and a locally unbiased estimator of the parameter vector, the quantum Cramér–Rao bound at a regular point with invertible $g^{(F)}$ gives

$$
\mathrm{Var}(\hat{\theta}_i)\ge \frac{[(g^{(F)})^{-1}]_{ii}}{n}.
$$

A single measurement need not attain all these bounds simultaneously. An [isolated pair of levels](./einstein-equations#теорема-информационно-гравитационная-взаимность) gives an exact phase example.

### 3.2 Minimality of the Bures metric {#единственность-метрики-бюреса}

The Petz family contains many quantum metrics contractive under channels. Fix a common normalization on commuting states. The symmetric logarithmic derivative metric is minimal in that family [T]. With the Bures distance convention below, its infinitesimal squared length is four times the Bures one, $g^{(F)}=4g_{\rm Bures}$. Comparing metrics with different normalizations would change the inequality by a constant factor.

$$
d_B(\rho_1, \rho_2) = \sqrt{2\left(1 - \mathrm{Tr}\sqrt{\sqrt{\rho_1}\rho_2\sqrt{\rho_1}}\right)}
$$

A calibration of physical length would have to relate these state measurements to the signal experiment.

### 3.3 From Information Geometry to the Spacetime Metric

The finite internal data used in the product triple are

$$
(\mathcal{A}_{\text{int}}, \mathcal{H}_{\text{int}}, D_{\text{int}}) = \left(\mathbb{C} \oplus M_3(\mathbb{C}) \oplus M_3(\mathbb{C}), \; \mathbb{C}^7, \; D_{\text{Gap}}\right)
$$

A KO-dimension-six grading would have two subspaces interchanged by an antiunitary and hence of equal dimension. Seven is odd, ruling out that Standard Model bimodule (T-178 [✗]). In a product the internal operator and the manifold Dirac operator act on different factors. The latter encodes the Riemannian distance. [Module test](../../proofs/physics/bimodule-construction#бимодульная-конструкция)

| Level | Metric | Space | Determines |
|---------|---------|--------------|------------|
| Quantum | $d_B(\rho_1, \rho_2)$ | $\mathcal{D}(\mathbb{C}^7)$ | State distinguishability |
| Spectral | $d_{\text{Connes}}(x, y)$ | $\Sigma^3$ | Spatial distance |
| Full | $ds^2 = g_{\mu\nu}dx^\mu dx^\nu$ | $M^4$ | Spacetime metric |

---

## 4. Emergent Dimensionality

### 4.1 Charge-Fluctuation Product $\mathbb{R}\times S^3$ [C]

Two combinations of the chosen charges generate the colour Cartan subalgebra. Interpreting these internal labels as positions [I] would require explaining how spatial and internal transformations act on the same measured states. A Coleman–Mandula argument additionally needs its scattering hypotheses. T-118 obtains a real coordinate by refining a depth mesh about a receding basepoint. The mesh and its calibration remain inputs. [T-118–T-120](/docs/proofs/physics/emergent-manifold#теорема-эмерджентное-время)

### 4.2 Inputs to the product construction

| Question | Answer | Theorem |
|--------|-------|---------|
| Why is the charge spectrum three-dimensional? | Three independent commuting charges have fluctuation spectra filling $\mathbb R^3$ (two carry colour). | T-119 [T] |
| What fixes a Lorentzian signature? | The product has a one-dimensional clock factor. A Lorentzian realization requires metric and causality data. | T-53 [C] |
| How is the four-manifold constructed? | Combine the depth clock and the minimally unitized charge algebra on a supplied Riemannian metric/spinor bundle. | T-120 [T] |

### 4.3 Sector Decomposition

With $\mathrm{SU}(3)=\mathrm{Stab}_{G_2}(e_O)$ the real representation is $\mathbb R e_O\oplus\mathbb R^6$, with irreducible complement. Only after complexification does it split as $\mathbb C e_O\oplus\mathbf3\oplus\bar{\mathbf3}$. A choice of real and imaginary coordinate axes breaks this symmetry. The colour-singlet spin factor in T-48c has a determinant of signature $(1,3)$ under its stated algebraic inputs. Its identification with physical spacetime requires the additional locality premise. [T-48c](/docs/core/foundations/spacetime#теорема-48c)

---

## 5. Connection with General Relativity

### 5.1 Spectral Action

For a closed four-dimensional Riemannian spin geometry and a fixed internal operator take $S_{\rm spec}=\mathrm{Tr}\,f(D^2/\Lambda^2)$ with a smooth rapidly decreasing cutoff. Keep the leading volume and scalar curvature terms in the large-$\Lambda$ expansion and write them in the Euclidean convention

$$
S_{\rm grav}=-\frac{1}{16\pi G}\int_{M^4}(R-2\Lambda_{\rm CC})\sqrt g\,d^4x .
$$

This is the volume and Einstein–Hilbert part of the heat-kernel expansion. Other coefficients can include curvature-squared and internal-field terms. Their content depends on the supplied triple and cutoff. A Standard Model matter action needs its fermion module, representation and couplings. The seven-dimensional register supplies none of that spectrum. [Spectral action and matter inputs](/docs/physics/gravity/quantum-gravity#теорема-полное-спектральное-действие)

### 5.2 Summary of Results

| Result | Status | Theorem |
|-----------|--------|---------|
| Product $\mathbb R\times S^3$ | **[T]** for the selected algebras on supplied Riemannian data | [T-120](/docs/proofs/physics/emergent-manifold#теорема-произведение-троек) |
| Einstein–Hilbert term from spectral action | **[T under supplied product geometry, elliptic Dirac operator and cutoff]** | [T-65](/docs/physics/gravity/quantum-gravity#теорема-полное-спектральное-действие) · [Einstein equations](/docs/physics/gravity/einstein-equations) |
| Positive physical $\Lambda_{\rm CC}$ | **[H]** The chosen matrix readout is positive away from $I/7$ for positive scale. | [T-71](./cosmological-constant#теорема-лямбда-положительна) |
| Lovelock classification | **[T]** under the four-dimensional metric and differential hypotheses | [T-121](/docs/proofs/physics/emergent-manifold#теорема-лавлок-замыкание) |
| Spatial spectrum $S^3$ | **[T]** for minimal unitization. A round metric and global $k=+1$ slicing need additional symmetry and global conditions **[C]**. | [T-120b](/docs/proofs/physics/emergent-manifold#следствие-вакуумная-топология) |

### 5.3 What Lovelock's classification assumes

In four dimensions the classification under the stated locality, covariance, symmetry, divergence and differential conditions gives linear combinations of the Einstein tensor and the metric. It leaves the coefficients free. Higher-curvature terms can change the differential order. [Field equations and limitations](./einstein-equations#34-ограничения-аргумента-лавлока)

## 6. A test after calibration

Use [independent probes](../../geometry/response-metric) to determine whether one distance fits the travel times. Change the resolution and check the [limiting distances](../../geometry/common-limit) on the same routes. A model of gravity must also predict how the calibrated readings change when we move a source. This last experiment can distinguish models sharing the initial metric. [Network results](../../reference/network-results) · [Field equations](./einstein-equations)
