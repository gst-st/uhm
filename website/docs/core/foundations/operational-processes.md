---
title: Operational states and composition
description: Which state space follows from physical preparations, wiring and observable records?
---

## Before choosing a state space {#process}
First specify the experiments and ask which states they distinguish. The [Lean proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/OperationalProcess.lean) defines how to compare processes. The quantum model QG and the choice of seven labelled axes A3 are [separate assumptions](../../reference/premises).

Specify which preparations and devices can be built, their input and output ports, how they may be connected in sequence or side by side, and what record an experiment with all ports connected yields. A record can be an entire distribution of instrument histories. A single use of an unknown device occupies one hole in a circuit. Later devices may themselves implement adaptive policies if the laboratory supplies them. Extra copies of a preparation, joint effects and interventions with feedback each require an available device.

Two processes with the same ports are equivalent if replacing one by the other gives the same record in **every allowed completed circuit**. A state is the equivalence class of a preparation with no input port. This defines states before coordinates, topology, density matrices or a choice of dimension. Enlarging the laboratory can split a class.

## What is derived {#composition}

[T] Operational equivalence is preserved by serial and parallel wiring, on both sides. To see this, connect the proposed replacement to the rest of an experiment. The fixed neighbouring device together with that rest is already an allowed test of the replaced component. One can therefore compose the **classes** of processes exactly. Conversely, any rule identifying processes that permits those substitutions and preserves closed records can identify only pairs that pass every test. The resulting quotient is the coarsest such identification. Distinct classes are separated by the available tests in the sense that agreement on all of them implies equality. [Lean construction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/OperationalProcess.lean)

The premises supply the ports and the permitted wiring. Identities, associativity, interchange or causal independence in a physical realization must hold for its records. A law on representatives passes to the quotient; writing a pair of port labels does not establish the law. The quotient also retains joint preparations when the laboratory supplies them. Independent local preparations alone need not exhaust the joint state space.

For a joint preparation, the remote record is invariant under two local choices when both choices agree after discarding the local output and independent wiring obeys interchange. The proof allows correlations in the joint preparation and an arbitrary remaining test. Selecting the successful local outcomes changes the discard. A limit of physical networks requires its own control of signal propagation.

## What a record lets us decide {#decision-margin}

A sensor reports a hidden bit. One of its readings may be false. After one reading both bits remain possible. The next two readings will suffice if the first one is kept. If we keep only the set of possible bits, two more readings can leave us unable to decide. The distinction that matters is **which possibility has already spent its error allowance**.

### A common cost for the whole experiment {#residual}

[P] Fix a finite nonempty menu of terminal actions, a finite menu of probes $Q$, an initial list $H$ of possible pairs $(x,k)$ of hidden state and cost already incurred, and a depth $n$. An action can be acceptable in several states, and several actions can be acceptable in one state. Put any past information that affects the future or the verdict into $x$. At probe $q$ the report $b$ is binary. A given row specifies the successor $T_{qb}x$ and a nonnegative integer cost $c_{qb}(x)$. After the report use

$$
H_{qb}=[(T_{qb}x,k+c_{qb}(x)):(x,k)\in H].
$$

For ordinary substitutions, the correct reading costs zero and the other costs one. A probe can also disturb the source. These costs describe allowed deviations, not probabilities. Each physically continuing trial needs at least one feasible report at every reachable step. Encode a possible refusal explicitly. An empty branch carries no evidence that the probe can actually be run.

[T] Choose a reporting ceiling $C$. For terminal action $a$ write $L(a,H)$ for the minimum of $C$ and all $k$ in $H$ for which $a$ fails at $x$. Define

$$
V_0(H)=\max_a L(a,H),\qquad
V_{n+1}(H)=\max\left(\{V_0(H)\}\cup
\{\min_{b\in\{0,1\}} V_n(H_{qb}):q\in Q\}\right).
$$

A policy that stops within $n$ probes can guarantee an acceptable answer on every path costing at most $e<C$ **exactly when** $V_n(H)>e$. A value at the ceiling certifies all budgets below it. It does not locate the first failure above that range.

**Proof.** At a leaf a cheaper failure is exactly a listed counterexample. At a probe, a failing path uses one of the two reports. The cheaper branch fixes the margin. The two continuation plans may differ because the report is available before the next choice. Selecting the best continuation on each branch therefore achieves that minimum. Comparing these probes with stopping now exhausts the permitted first decisions. Induction gives an executable maximizing tree. In the reverse direction a score at most $e$ gives a failing start and path for every such tree, possibly a different path for each tree.

### What memory can discard {#compression}

[T] If two histories reach the same sufficient state, keep the cheaper one. Every future branch adds the same costs to both and ends in the same verdict. Each deletion preserves the score of **every** policy, even before optimization. This argument fails if the goal refers to an initial condition that has been erased from the state.

For the bit experiment take $C=2$. After reading one the alternatives are $(0,1),(1,0)$. Two further readings permit a majority decision. Replacing both costs by zero restores the original ambiguity. The suffix $01$ can then be explained by either bit. At the start $V_2=1$ and $V_3=2$. A separate error allowance at each branch would change the experiment.

The result also applies when the goal is coarser than identification. Three possible states may respectively allow only $\{a,b\},\{b,c\},\{c,a\}$. Every pair shares a reply, yet no action works across the record. A pairwise discrimination test alone misses this obstruction.

[Constructive optimizer and proof in Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/DecisionMargin.lean) · [Finite controls in Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/DecisionMargin.vr) · [Experiment](../../reference/falsifiability#shared-budget)

## A model that tests the strength of the premises {#alternative}

Give a classical cell an alphabet of $n$ symbols. Allow relations as devices, existential composition along wires, Cartesian product on parallel ports, and a possible/impossible detection record. The model satisfies associative serial composition and interchange. Every subset of symbols can be prepared and every equality filter can be measured. Two preparations are operationally equal exactly when they have the same support. Thus a cell has $2^n$ support states, for **every** finite alphabet size. Independent of this count, a single classical readout identifies each prepared symbol without error. In two cells, preparing equal or opposite fair bits gives identical single-port statistics; comparing the pair separates the preparations. [Model and proofs](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/OperationalProcess.lean) · [Finite joint-readout controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ProcessControls.vr)

This countermodel bounds the conclusion from wiring and observable equivalence. The selected quantum realization in the numerical corpus takes complex density matrices and admissible channels as input (QG). To derive it one must identify further operational properties, verify them for the proposed primitive processes and construct a representation preserving composite experiments. A test for local tomography compares agreement on all product effects with agreement on joint effects. Real quantum theory gives a concrete competing composition law; in the two-rebit example a joint effect distinguishes preparations whose product statistics coincide. [UHM reconstruction and examples](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/README.md) · [Hardy and Wootters](https://arxiv.org/abs/1005.4870) · [Chiribella, D’Ariano and Perinotti](https://arxiv.org/abs/1011.6451)

Ordinary probabilities also admit a competitor. A finite tree of fair coin draws implements a stochastic device, with failed selections counted in the full probability. Sequential devices condition on the emitted symbol; parallel devices use independent draws. The complete closed record gives an exact rational probability. A cell can store and read each of any number of distinct classical symbols, and independent draws can be interchanged. Probability, closure under these compositions and exact records therefore still leave the choice of quantum state space open. The classical probabilities embed as diagonal preparations in a complex model of adequate dimension. An eight-symbol cell with exact decoding already exceeds the capacity of a complete seven-dimensional register under a common measurement. [Probabilistic construction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/RandomProcess.lean) · [Eight-message bound](../../consciousness/empirical/practice-models#capacity)

## Why seven is a separate question {#address}

[T under specified operations] Perfect binary correction of one error with more than two codewords implies $N\ge7$ (length $15$ also satisfies it). Both **binary perfection** and **alphabet size** are load-bearing premises: without exact sphere-packing perfection, single-fault binary coding already works at $N=5$ (the $[5,2,3]_2$ code: $4$ codewords, $d_{\min}=3$), and over a ternary alphabet the Hamming $[4,2,3]_3$ code is already perfect at $N=4$ ($9$ codewords, $d_{\min}=3$). On a separately specified signed interference circuit, the `NoDarkPairs` hypothesis encodes signed-XOR interference visibility in both settings on every prescribed rectangle and forces $k\le3$. If the same address register permits decoding all error positions and no error, then $N+1\le2^k$. Together these bounds force $8\le N+1\le2^k\le8$, attained by an explicit encoder and decoder. Physical implementation of that interference test and sufficiency of that address remain hypotheses. This selects the size of that operational address; identifying the whole space of physical preparations with complex seven-dimensional quantum states (QG) is a separate modelling postulate. [Proof and witness](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/AddressFusion.lean) · [Premises](../../reference/premises)

## Toward physical laws {#physics}

The [dynamics of distinctions](./dynamics-of-distinctions) start one step earlier than a binary address. A test on visible transitions reconstructs addition. Requiring paths with the same result to leave the same environment mark then restricts the admissible joint noise.

The network results start from specified local updates and compare signals after compositions and changes of scale. Locality on a discrete network can bound how soon a detector responds. Limits of different probes define a common nondegenerate distance under calibrated agreement, control of refinement errors, reciprocity and separation. A physical identification requires a network law that enforces these properties and an independent measurement. The limiting distances on the constructed rings and their products do not pick a Lorentzian spacetime, matter content or gravitational dynamics. [Network results](../../reference/network-results) · [Physics programme](../../physics/overview)

A [two-source comparison](../../networks/reference-comparison) separates what repeated preparations determine from what a calibrated reference reveals.
