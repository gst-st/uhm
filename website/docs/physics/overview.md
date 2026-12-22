---
sidebar_position: 1
title: Physics from operational experiments
description: Derivations, competing networks and explicit premises for physical models.
---

# What can a physical experiment decide?

Two devices produce the same infinite sequence of readings. Must they obey the same law? Prepare four positions in the state $1100$, with one for a mark and zero for a vacancy. One device exchanges the outer positions. The other does so only when the second position is occupied. Both alternate between $1100$ and $0101$ forever. Move the second mark one place to the right. From $1010$ the first device gives $0011$ and the second stays at $1010$. **One intervention separates laws that passive observation cannot distinguish.** [The two sources](../core/foundations/first-bit#start)

Both devices satisfy the thirteen conditions of Actica, the theory of actions in UHM. Both admit an Autogeny implementation, where the source uses available resources to perform the update. The choice of preparation decides which of these possibilities we can rule out.

We will use the same procedure for clocks, correlations and distances. **Declare what we can change, calibrate the readout, then predict a result on a different trial.** Keep the order of operations and record refusals. Dropping either can make physically different devices look identical.

## When does a law survive a change of description? {#hierarchy}

An [operational state](../core/foundations/operational-processes) collects preparations that the declared tests cannot distinguish. For a law to act on these classes, substituting an equivalent input must leave the output class unchanged. Test both slots of an action and the source's actual update. The [law selection theorem](../core/foundations/law-selection#interval) gives two limits on the identifications we may make.

$$
\operatorname{Cg}(E)\subseteq R\subseteq F.
$$

Here $E$ lists the pairs we want to identify. The lower bound closes them under equivalence, both substitutions and the actual update. The upper bound $F$ pairs preparations whose protected readings agree after every such finite continuation, including the empty one. Among equivalences **closed under these operations**, precisely those in this interval work. A solution exists exactly when $E\subseteq F$. It is unique exactly when the bounds coincide. One distinguishing continuation rules out a proposed pair.

The scale and duration of a test matter together. In a [renewing threshold model](../core/foundations/law-selection#depth), two rules have identical self-motion and the same large-scale limit at every fixed depth. On a specified sequence of neighbouring inputs the mean discrepancy over grid origins is $h/b$ cells for block width $b$ and depth $h$. Setting $h=b$ reveals a whole cell of disagreement at every origin.

## What follows from a common history? {#verdict}

A lamp flashes according to the repeating word $1101000$. Ask for flashes at several offsets from **one** starting phase. All 21 pairs of distinct offsets are possible, but only 7 of the 35 triples. For a binary signal of period $n$ with $r$ flashes, two requests of equal size can differ in feasibility exactly when $2\le r\le n-2$. [Counting the phases](../core/foundations/common-history#count)

Now let requests move along the edges of a finite connected graph. Suppose removing marks preserves admissibility, each isolated mark can move either way on an edge, and commands can only exchange its ends or wait. Whenever two arrangements of equal count differ in admissibility, **one outside mark must switch some exchange between motion and rest**. If every admissible exchange runs, two individually checked commuting involutions can even produce a three-cycle. The square of unchecked actions must have exactly three admissible corners. [Control and copying](../core/foundations/first-bit#condition) · [Three-step test](../core/foundations/first-bit#cycle)

## What makes one action come first? {#stock}

Two requests share a single place. The first occupies it. To transfer the place, try releasing it and then activating the second request. Now reverse the commands. If each unplaced request needs one borrowed unit, **without a spare only release first works**. One spare allows either order. Both completed transfers have zero net cost. The refusal exposes a constraint hidden by the final balance. [Contact experiment](../core/foundations/contact-order#host)

Can these costs be differences of a state energy? Measure the net cost of toggling each request in every background. On the full binary cube it suffices to check that undo cancels the cost and both routes around every square agree. This fixes energy up to a constant. On a three-dimensional cube missing two opposite corners, the surviving hexagon has no squares. The same checks can miss a net cost around the loop. Units of stock would also need a physical calibration before we could report joules. [Energy and deposits](../core/foundations/contact-order#field)

## What do the clocks measure? {#time}

Two shared encounters let neighbours compare the directions in which they read their records. In a connected comparison network, align the records along paths, identify shared events and combine the precedence relations. A common order exists exactly when there is no directed cycle. Reversing all the records preserves that answer. In a finite history the longest chain into an event gives its minimum rank. Converting that rank to seconds requires a clock. [Aligning records](../core/foundations/local-arrows#order) · [Selecting a direction](../core/foundations/selection-of-arrows#contact)

A reversible system can retain a measurable relation to an earlier event. The [double-delay experiment](./cosmology-phys/origin#delay) measures this relation by counting returns. For a mark to remain visible under **every** allowed continuation, a different test applies. There must be no path back from the final reading to the initial one in the graph of possible readings, including any available undo actions. [Persistent marks](../core/foundations/pending-and-arrow#arrow)

Timing an action can demand more evidence than identifying a period. On a four-position wheel, hide the start and allow one wrong bit in the record. With one final command to return to zero, a sensor reading $1100$ requires six samples and a sensor reading $1000$ requires seven. Both have period four. The difference comes from the minimum number of disagreements between records of distinct starts. [Return test and calibration](../core/foundations/common-history#trial)

## When does the time of a reply carry information? {#replies}

A pair of carriers has an output level that advances during recovery. A switch determines whether contact resumes when the levels meet. Call a pair live if it keeps changing under ordinary recovery. In the [specified dynamics](../core/foundations/continuation-goal#signal), two equal-length input sequences that both leave a pair live give the same final state. A readable difference at one deadline costs at least one live pair on some branch.

Use independent pairs with separate inputs, no repair, exchanges or replacements. To answer $k$ successive binary questions and retain at least $b$ live pairs on every branch requires exactly **$b+k$ initially live pairs** at minimum. Allow up to three steps per question, with a common deadline for its two replies. Now let the sender announce when to read. One ready pair can signal by completing one or two cycles and end ready either way. Changing the timing channel changes the bound. [Proof and control](../core/foundations/continuation-goal#reserve)

## What can a single check really restore? {#phase-channel}

A pulse returns to its starting port. The device may have finished a cycle, or a switch may have sent a spare pulse to the exit. Here is a way to tell these mechanisms apart on a bench.

[P] Use a switch with seven labelled ports. In one setting route a pulse at $x$ to $2x-s$ and in the other to $2s-x$, modulo seven, with $s$ the actuator setting. Check every entry of both tables before the test. Each port acting as $s$ has a different response even on the probe $0$, so in this device restoring the port restores the full response. From port $1$, successive pulses of action $s=0$ give

$$
1\to2\to4\to1,\qquad 1\to6\to1.
$$

[These two laws](../core/foundations/law-selection#return-family) share the same ports. The number seven here serves only to construct a control.

Interrupt the run after a change but before the return. Send the same start signal to the controller each time. Fix the sequence of switch settings before choosing the interruption. In a second set of trials inject each changed port directly at a common launch time with the same pulse shape. Check independently that this reproduces the response and breaks any dependence detectable by the declared tests on the preceding trial. Hidden records beyond those tests remain possible. Record every refusal, loss and extra pulse. Only the experimenter sees the port label at the final check.

[T] In the short cycle one more pulse suffices. In the long cycle **no fixed sequence works on both changed ports**. Every composition of these switches permutes the ports. For example, one pulse at $s=0$ sends $4$ home but sends $2$ to $4$. With a second check allowed, stop at the first hit and otherwise apply one more pulse. Both inputs now succeed. [General recovery bound](../core/foundations/from-action-to-physics#repair-capacity)

Try a different control. Exchange the input with a spare prepared at $1$. Both inputs now give the same visible success in one operation. Read the spare afterwards. It holds $2$ or $4$. The joint exchange is reversible and the discarded port contains the missing distinction. This violates the assumption that a fixed action is injective **on the observed responses**. A one-check success on both inputs therefore calls for testing the timing channel, the controller's record and the spare before inferring a short cycle. [Experimental conditions](../reference/falsifiability#return-test)

## How to distinguish competing models {#cross-doc}

| Experiment | Calibrate independently | Reserve for the test |
|---|---|---|
| [Common phase](../core/foundations/common-history#experiment) | Verify the repeating signal and the offset convention. | Replace offset 3 by 2. The pair $0,2$ occurs, the triple $0,1,2$ never does. Letting each offset choose its own start restores both. |
| [Exchange of records](../core/foundations/continuation-goal#experiment) | Run two copies from zero with full erasure for 14 steps, using sensors 2 and 3 on one and 3 and 4 on the other. Both reach level 4, with records 5 and 3. | Use identical sensors from now on and exchange only the records. Test threshold 5 immediately. The receiver continues in the copy now holding 5, the original in the one holding 3. Waiting for readiness and hiding the labels erases the distinction. |
| [CHSH correlations](./quantum-mechanics/measurement#bell) | Check the integer response laws and the replay of each pair of signs. | Compare a sequence of two right buttons across preparations. Equal single-button frequencies alone allow $S=4$. |
| [Travel time](./gravity/emergent-geometry#probes) | Fix the clock unit, thresholds and relay delays for every pair of probes. | [Exchange the probes](./gravity/emergent-geometry#clock-exchange) on the return leg. Two identical round trips can hide different one-way times. |

## Which physics requires additional assumptions? {#nav-map}

### Symmetry and interactions {#gauge}

Marking an octonionic axis gives an $SU(3)$ stabilizer. On one site its three inequivalent components each occur once. A commuting weak doublet requires extra multiplicity. The [two-site construction](./gauge-symmetry/standard-model) supplies it explicitly. A physical gauge theory also needs local matter, links and dynamics. [Octonions](./gauge-symmetry/g2-structure) · [Selection rules](./gauge-symmetry/fano-selection-rules) · [Charges](./gauge-symmetry/noether-charges) · [Running couplings](./gauge-symmetry/rg-flow) · [Confinement](./gauge-symmetry/confinement)

### Matter and spectra {#particles}

Seven clock positions give three real oscillation planes. Assigning them to particle families needs a field representation and interactions. A useful target would be a detector rate at energies withheld when fitting the couplings. [Generations](./particle-physics/fermion-generations) · [Yukawa matrices](./particle-physics/yukawa-hierarchy) · [Quark mixing](./particle-physics/ckm-matrix) · [Neutrinos](./particle-physics/neutrino-masses) · [Higgs field](./particle-physics/higgs-sector) · [Supersymmetry](./particle-physics/susy) · [Proton decay](./particle-physics/proton-decay)

### Geometry and gravity {#gravity}

[Five comparisons](../core/foundations/selection-and-observers#five) decide whether two instruments share a geometry with cubic growth under specified deflection and response laws. Identifying those directions with physical space requires a separate ranging experiment. The spectral action already uses a four-dimensional metric. [Geometry](./gravity/emergent-geometry) · [Einstein equations](./gravity/einstein-equations) · [Quantum gravity](./gravity/quantum-gravity) · [Vacuum energy](./gravity/cosmological-constant)

### Cosmology {#cosmology}

Initial conditions, energy scales and the mapping to observed quantities must be specified. Partial conjugation of one matrix axis can produce a negative principal minor, so this operation cannot protect a dark particle by symmetry. [Dark matter](./cosmology-phys/dark-matter) · [Geometric phase](./cosmology-phys/berry-phase) · [Initial conditions](./cosmology-phys/origin)

### Quantum readouts {#qm}

The seven-level model assumes complex density matrices, channels and the trace rule. A dephasing channel predicts averaged coherences. To predict a sequence of individual records one needs an instrument. [Unitary limit](./quantum-mechanics/qm-reduction) · [Measurement](./quantum-mechanics/measurement) · [Branches](./quantum-mechanics/many-worlds)

### Interpretation and regularization {#dual-aspect}

Measuring a phase requires a reference. Turning a regularized sum into a vacuum energy requires a physical spectrum and normalization. [Matrix entries](./dual-aspect/gap-semantics) · [Regularization](./dual-aspect/zeta-regularization)

## A joint measurement with a control {#open}

Prepare two real two-level systems with either of two labels. All nine products of local basis probes give the same statistics for both labels. In the [specified circuit](./quantum-mechanics/qm-reduction#72-что-реконструкции-значат-для-угм) a second controlled gate followed by local measurements reveals the prepared parity with probability one. Omit the second gate and either parity occurs with probability one half.

Calibrate the gates and detectors independently. Fix the error margin before revealing the labels of the test runs and keep failed trials. Agreement would show access to a distinction invisible to those local probes. Deriving the quantum state space, the observed Standard Model and gravitational dynamics from the common operations remains open. [Exact calculation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/verify_preparations.py) · [Physical premises](../reference/premises) · [Network results](../reference/network-results)
