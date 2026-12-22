---
title: When probes measure the same limiting distance
description: How to establish convergence, commonality and positive separation from first arrivals on cyclic networks.
---

Divide a ring into successively smaller cells. One probe takes 1 tick on the first link of each cell and 3 on the second. Another takes 3 and 1. Both register the same time between cell boundaries and different times at interior ports. With one turn as the unit of time, the discrepancy disappears as the cells get smaller. Distinct angular positions remain a positive distance apart. The construction below starts with local pulses and clocks.

## What must converge? {#criterion}

Attach the same endpoint labels across scales and specify the preparation, relay and detector. Use the first **attainable** delivery time for each ordered pair. For a unit-delay network where incoming pulses combine by Boolean union, local synchronous evolution supplies this minimum. For interfering signals, check which first arrivals the controls and detector can actually recover. A monitor that stops before any arrival records an incomplete observation. [First arrival in a network](./network-scales) · [Interference controls](../networks/cycle-observations)

[T] For one ordered pair, the following three tests together are necessary and sufficient for two calibrated probes to have a common **positive** limiting time.

1. At any requested precision all sufficiently late readings of the reference probe agree with each other within that tolerance. This is the Cauchy test over the whole tail of the measurements.
2. The two normalized readings approach one another to every requested precision.
3. Beyond some scale the reference reading stays above a fixed positive threshold.

Finite positive clock units may vary independently for each probe. The proof encodes their exact ratios by upper dyadic approximations with error strictly less than one place of the chosen precision. Upper rounding preserves the relay inequality, even for two legs each shorter than one such place. The limit is constructed as an equivalence class of Cauchy readings with its own order and addition. Idle preparation, relay composition and asymptotic agreement of outward and return times give the metric laws. One may identify labels at zero distance, or certify a positive separation for every distinct pair of original labels (with stable equality). [Limit and uniqueness](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/LimitMetric.lean) · [Arbitrary calibrated clocks](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ClockNormalization.lean)

## A finite certificate from the dynamics {#certificate}

At resolution $n$, let a macroscopic unit last $2^n$ fine ticks. To certify a comparison with the next resolution, realize every elementary passage by an actual itinerary in the other network, in each direction of comparison. A local inequality may credit time to the starting port and debit the final port. Credits at intermediate ports cancel, including on repeated loops. Let $E_n$ bound the remaining timing error for the whole transfer, expressed in the finer ticks. Write $t_n$ for the first arrival between two fixed labels. Then $|t_{n+1}-2t_n|\le E_n$.

Supply a nonnegative error reserve $R_n$ satisfying
$$
E_n+R_{n+1}\le 2R_n,\qquad R_n/2^n\longrightarrow0.
$$
[T] The intervals with centre $t_n/2^n$ and radius $R_n/2^n$ nest. They determine a unique limiting time. It is positive **if and only if** some finite measurement has $t_n>R_n$. A constant error bound $K$ permits $R_n=K$. When the ticks came from rounding calibrated readings, include the rounding error in the comparison budget. An independent lower-bound certificate is a register whose increase along each link is at most that link's delay and whose rise between the two ports exceeds the reserve. Such a register exists exactly when the first time exceeds the reserve. The first-arrival clock from the source attains the maximum possible rise. The scale-wide error certificate remains a premise of this finite test. [Local translations and error bounds](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/DynamicRefinement.lean) · [Common metric from these observations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/CommonGeometry.lean)

At each resolution the common unit can be tested by [cycles of shared probes](../core/foundations/composition-and-geometry#cycles). Even exact agreement of units at each level leaves convergence across resolutions open. Response geometry compares squared distances. Travel time compares durations directly.

[Growth dimension](../core/foundations/dimension-and-causality#scale) is preserved by two-way transfers of distinguishable preparations with uniform linear radius bounds and fixed additive slack. Equality of exponents alone cannot guarantee agreement of limiting distances.

[Five measurements](../core/foundations/selection-and-observers#five) decide proportionality of squared distances at one scale under the deflection laws. Passage to the limit still requires control of unit ratios and point identifications across scales.

[Transport along edges](../core/foundations/interaction-and-orientation#transport) explains how different ports of one device can share a scale. Across scales the argument requires an independently checked transport. It does not identify ports of different devices on its own.

## What a return experiment establishes {#returns}

Choose a destination, require a visit there, then measure the earliest return to the source. When the two minimal legs compose, this reads the sum of their first times. If, for every labelled pair, two probes agree on this sum up to vanishing normalized error, and **each probe** has vanishing outward/return bias, their one-way distances converge together whenever the reference converges. A common clock is required throughout.

On a strongly connected shared support, supply access and return paths to a root. Agreement of both probes on each access/return loop and the rooted loop for each actual link gives agreement on every directed closed trip. For an open trip any remaining timing difference then depends only on its endpoints. For the example with outward/return times $(2,2)$ and $(3,1)$, repeating this difference in macroscopic units gives identical closed-trip times and different one-way readings at every resolution. A separate failure occurs when probes agree only on one complete turn: two rings with quarter times $(2,2,2,2)$ and $(1,1,3,3)$ have the same circumference and incompatible distances even though both are reciprocal. [Cycle clocks](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/CycleDelays.lean) · [Ring counterexample](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/PeriodicLimit.lean)

## Measuring geometry by the failure of an action {#threshold-limit}

Consider the [late choice of a button](/docs/applied/coherence-cybernetics/sensorimotor#late-question) for two different launches. First verify that the memory can retain the bit. In a calibrated test inject all admissible timing errors or certify the response to the full set mathematically. A single subject's first error cannot measure the threshold below.

[T] Write $k_B(x,y)$ for the **smallest** integer error radius for which even the best rule loses its guarantee. For the receiver set $B$, the signal width $W_B$ gives
$$
k_B=\left\lceil W_B/4\right\rceil.
$$
At the same resolution let $G$ be the [first return through the other station](./network-scales#arrival-equivalence). For receivers $b,c$ put $v_i=T_{xi}-T_{yi}$. The precise cost of looking only there is
$$
G(x,y)-(v_b-v_c)=H(x,y,b)+H(y,x,c).
$$
Each term is a detour excess. Thus a pair of receivers sees the entire return precisely when both relays are fastest paths, ties allowed. Co-location with the endpoints suffices. It is unnecessary if shortest paths extend beyond them. The triangle inequality bounds the two terms by the returns from the respective endpoints to the receivers. Consequently
$$
G(x,y)-G(y,b)-G(x,c)\le 4k_B(x,y)\le G(x,y)+3.
$$

[T] At resolution $n$ let the common unit contain $2^n$ ticks. The receivers may move. Suppose each endpoint has an accessible receiver whose round-trip time divided by $2^n$ tends to zero. The bound forces $4k_B/2^n$ and $G/2^n$ to approach each other. Given the [Cauchy test](#criterion) for one return sequence, two such observers recover the same limiting pseudometric exactly when their calibrated failure thresholds agree asymptotically on every pair. Separation of distinct labels still requires a positive limiting gap. No reciprocal one-way time or spatial dimension follows from this result.

At zero noise in undirected graphs the separation test is related to [doubly resolving sets](https://arxiv.org/abs/math/0507527). [Distance difference representations](https://arxiv.org/abs/1806.05257) also arise in inverse geometry on Riemannian manifolds. Here the operational link uses directed first arrivals, an unknown launch, bounded errors and a separately tested memory. [Finite bound and transfer at the limit in Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaArrivalScale.lean)

## A continuum built from pulses {#models}

Use $N$ cells with the same total time per cell and permit different interior delays for each probe, cell and resolution. Between rational angular labels the normalized error from the shorter circular arc is at most $2/N$, uniformly over labels. The arc formula follows from the two physically available directions and a lower bound on every walk including repeated turns. For four-tick cells the construction extends to all infinite binary addresses. It identifies the two expansions of a dyadic cut and the two sides of the seam. Antipodes are positively separated. The station specified by the first $p$ digits is at most $2^{-p}$ away in the resulting metric. [From links to the observed arc](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/PeriodicLimit.lean) · [Infinite addresses and dense stations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/CircleLimit.lean)

With two independent ring coordinates, allow one coordinate to move on each tick. Actual paths split into the two coordinate trips and either trip can be executed while the other coordinate stays still. This yields the sum of the two angular distances and a separated metric on their product. Adding a diagonal step changes travel times even while individual axis tests continue to agree. This sensitivity is relevant when inferring geometry from an instrument's permitted actions. The broader study of stable norms provides precedents for large-scale geometry of periodic metrics. [Product dynamics](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ProductLimit.lean) · [Burago, Ivanov and Kleiner](https://doi.org/10.4310/MRL.1997.v4.n6.a2)

## A reference path cannot calibrate every distance {#triangle-test}

Consider three fixed ports. For the pairs $AB,BC,AC$ let the first probe measure $(1,1,2)$ ticks and the second $(2,2,3)$. Reciprocal links with these costs realize the distances by first arrival. Dividing the second clock by two fits the whole path $A,B,C$ edge by edge. The direct measurement gives $3/2$ instead of $2$. Repeating the network at every scale gives two nondegenerate limits and no common clock ratio. The shortcut is invisible if the protocol only measures the tree. This is a test of distance, distinct from [transport around a loop](../networks/cycle-observations#root).

## Ways to falsify the inference {#controls}

- **Slow drift.** A reciprocal two-station cycle has normalized first arrivals between 1 and 2. Two identical probes agree at every scale and the difference between successive readings tends to zero. Nevertheless the readings return to 1 and 2 at arbitrarily late scales. The all-tail Cauchy test rejects this model. [Pulse-level counterexample](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/DriftControl.lean)
- **Missing stations.** Agreement at named ports controls the whole network if the named ports cover it at sufficiently small cost in both directions. With uniform discrepancy $e$ on named pairs and coverage radii $r_1,r_2$, there is a correspondence covering both networks with distortion at most $e+2(r_1+r_2)$ in common ticks. To infer vanishing distortion, these errors must vanish after normalization. An unobserved remote branch can otherwise survive in the limit. [Coverage theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/MeshControl.lean)
- **Shortcuts and direction bias.** An independent first-arrival calculation on periodic grids measured 5,440 destination sites over four resolutions. A bounded endpoint correction gave decreasing error. A growing correction kept the one-way error at $1/8$ of a turn while preserving all constrained round trips. Adding a one-tick shortcut drove the normalized antipodal times from $1/32$ down to $1/256$. These are exact results on the specified simulated networks. [Reproducible experiment](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/limit_experiment.py)

The general construction yields a distance on the declared observations. A physical theory must independently establish the clock calibration, allowed transfers, resolvable modes, endpoint coverage and refinement law. Dimension, smoothness, signature and gravitational dynamics remain separate questions.
