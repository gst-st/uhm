---
sidebar_position: 7
title: "Premises of UHM"
description: "Operational primitives, selected state models and independently testable bridges"
---

# Premises of UHM

## What is available to the source? {#commands}

Actica supplies evaluations. Autogeny adds a specified form of reproduction. To obtain an experiment, state separately which evaluations have accessible names, which commands are executable, how a record persists and what observations determine success. [A source with a moving evaluation and no moving internal command](../core/foundations/common-history#outcome) separates these obligations. [Two sources agreeing on one history](../core/foundations/first-bit#start) show why feedback needs an intervention off that history.

### What the foundations actually constrain {#scale-scope}

[P] Keep the following levels separate when testing [convergence](../core/foundations/law-selection#common-limit).

| Level | What the argument uses | What still needs a witness |
|---|---|---|
| Foundations of Mathematics, §2.5 | An articulation is available to a later act, possibly erasure | That all distinguishing records persist |
| Diakrisis, ch. 12, and the strict Lean signature | In `SatAll13Act`, A-2 gives evaluation of identity on objects and a designated activation, A-4 evaluates a name on an object, A-7 compares objects for a chosen activation and embedding | Accessibility of the activation functor, functoriality of the naming map on higher cells and coherent comparison of functors in the stronger formulation |
| Autogeny | `SelfReproCert` implements a valid successor preserving the specified organization with the supplied resource | A supply in every round, equality with self-application, access to every context |
| MSFS, conditional AC/OC comparison | Operations transfer when the comparison descends and preserves them | Comparison maps on the proposed carriers and compatibility with the selected operations |

[T] For an arbitrary binary table and a deterministic update preserving the specified organization, the [strict construction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaScaleExamples.lean) realizes the table on a payload with decidable equality and the update by certified production. A pulse applies the binary table to a named payload and the prepared one. Depth and command data remain explicit. Therefore a property that fails for one such table cannot follow for **every** such payload from the strict conditions alone. This argument does not settle independence for the stronger functorial axioms.

[P] A time block is an executable word, not necessarily a named primitive. An identity evaluation need not be an available command. A family of ordered actions, a rule that restricts their order and a probability distribution over orders define different experiments. The [finite census](./falsifiability#scale-census) tests unrestricted ordered actions only.

### What can select an order? {#order-scope}

[P] Declare the two executable pulses, the obligation to use each once, the sensor before the first pulse, and all persistent registers. A rule choosing the second pulse after seeing a new result, a missing pulse or a reset of the phase changes the experiment. Finite synthesis assumes an exhaustive list of states and decidable equality of states and readings. The phase construction uses full sensing. The [minimum period](../core/foundations/law-selection#order-period) concerns a returning phase retained in the law. It is not a lower bound on every possible memory architecture.

[T] In the [Actica realization](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOrderLoop.lean), a description selects a two-pulse word from the current payload. The round costs two units of the specified word-length tariff. Its two constituent evaluations cost one each. Only a complete reproductive step increases depth. A reproduction certificate exists exactly when the designated organization is preserved at round boundaries. The initial depth remains a separate coordinate in the exact comparison. The model supplies the tariff and the available resource. It does not derive a source of energy or an obligation to install this controller.

## What counts as a cell or a contact? {#pulse-premises}

[P] The [return test](/docs/core/foundations/bond-genesis#pulse-origin) uses a complete finite table with repeatable labelled actions and tested paths to and from a reference. Its maximality applies to memories updated autonomously by one label and invariant under the others. The word “private” refers to that condition. A joint memory may retain information invisible to all these readings.

[T] A faithful binary chart requires cancellation on repetition, commutation and indispensability of the preparation pulses. These are equivalent to the chart, not consequences of the thirteen clauses. Removing redundant pulses can change the metric. Keep the same independently declared preparations across comparisons.

[P] The [control test](/docs/core/foundations/from-action-to-physics#pulse-contact) adds a common observation boundary, an injective action preserving the reference distance and at most two writable sites in a specified pair. It neither assumes nor guarantees a particular rule for manufacturing contacts. A [programmable diagonal](/docs/core/foundations/law-selection#pulse-diagonal) admits multiple incompatible choices.

## What determines the next action? {#contact-scope}

[T] All thirteen Actica conditions, injective naming and certified reproduction of the pair response admit two systems on the same three marks with identical self-application. In one, every action is idle. In the other, each participant fixes itself and interchanges the remaining marks. Only the latter generates a third action from the first two. Moreover, giving every participant the same fixed permutation passes the transport test with that arbitrary permutation as self-application. [Joint countermodels](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactFormation.lean) · [Uniform responses](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ContactLimits.lean).

[P] The [selection result](/docs/core/foundations/law-selection#contact-choice) fixes what reproduction preserves, which participant stays and which primitive contacts can actually be performed. It uses reversible rows, two self-inverse seeds and finite recipes without outside constants. A direct comparison needs both orientations, matched rounds, a separating set of repeatable probes and storage of the result. With full coverage a [single pulse](/docs/core/foundations/from-action-to-physics#one-socket) also suffices. In the resource model one unit pays for a contact. The experiments, storage and supply of that unit need separate physical accounting. There is no general requirement that a source possess this arrangement or prefer agreement.

### What a return can conceal {#route-limits}

[T] On bits let $L_a(x)=a\oplus x$. The pair returns after three renewals, every row is self-inverse and the nonconstant mark $a\lor b$ survives every renewal. The [same source](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaEncounter.lean) satisfies all thirteen Actica conditions with injective naming and has an Autogeny certificate for that mark. Yet the pair $(1,1)$ changes its action from identity to negation. Running either route alone always gives a return. Switching to the new route just on input one merges both inputs at zero.

[P] For a fixed switch $u$ on a finite probe space, take permutations $G,H$ and use $H$ where the bit is set and $G$ elsewhere. Reapply this rule to the current probe on every step. The observation after passage contains no route tag.

[T] Every input returns exactly when $u(x)=u(G^{-1}H(x))$ for all $x$. Equivalently the switch decision can be recovered from the output alone under either route. A disagreement at a shared output causes a collision or leaves a hole. A family of switches forces equality of **all** such route pairs precisely if it separates inputs. Otherwise exchanging two indistinguishable inputs escapes every trial. A spare bit recording the route can also preserve the entire input while the two outputs differ.

The [moving marker](/docs/core/foundations/law-selection#return-law) removes the need for independently set switches. It still requires a reproducible coincidence interaction, every initial probe, a marker unaffected by the probe and a closed state description. A record of the route in another degree of freedom changes the model. The hypotheses about what can be prepared, kept and read are physical questions.

[Return and separation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EncounterRecurrence.lean) · [Finest surviving distinctions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EncounterMemory.lean) · [Experimental controls](./falsifiability#scan-test).

### What exactly must reproduce? {#joint-record}

[P] In the [one-step experiment](/docs/core/foundations/law-selection#joint-law), a valid record contains a fixed setting, an actor and a possible output pair. Reproduction applies that actor once to each output. Its meaning consists of the setting, actor and bit indicating whether the two readings coincide. The goal of coincidence is separate. The cost counts one application per port. Supplying two applications, access to all inputs and the coincidence switch are physical assumptions.

[T] On a finite transitive table an Autogeny certificate for this record exists exactly when the one-step list is closed. A certificate supplies a valid successor for any actor written in the record. Conversely closure makes each row bijective, so the coincidence bit survives. With an order effect, this gives joint return and reproduction of the **entire response**. With a [connected graph of degree at most two](/docs/core/foundations/bond-genesis#pair-graph) this also gives distinct rows and return in the alternating scan, including its next turn.

Two sources satisfy all thirteen Actica clauses, injective naming, distinct rows, transitivity and reproduction of the record.

* On bits take $L_a x=a\oplus x$ and $z=s=1$. Starting at $(0,1)$ gives $(1,1)$, then $(0,0)$, then $(1,1)$ again. Each reading regains its own initial value separately. Their initial combination is lost. All actions commute.
* On pairs of bits use componentwise addition modulo two and $L_a x=a+J(x+a)$ with $J(u,v)=(v,u+v)$. Order matters and every joint state returns. Every action has order three. No pair of self-inverse actions exists.

These examples rule out both unconditional implications. Injective naming alone does not imply distinct response rows. The Actica realization, the type of record and its reproduction certificate play different roles.

[Exact bridge](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOrbit.lean) · [Countermodels](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOrbitExamples.lean).

### What is the cost of losing the order? {#order-record}

[P] Consider a second Autogeny experiment. The parent holds two programs in fixed, named slots and a bit saying which ran first. Each program describes its action on every probe. The child receives just the two slots. Giving a positive resource allows one write in a fixed order. Neither the parent, the timing nor the resource amount can transmit the missing bit. The meaning to be preserved is the complete composed response. This measures how many extra messages are needed once both programs are known. It assigns no physical energy to writing a bit.

[T] An exact decoder exists if and only if the programs commute for every allowed pair. Both histories have the same description. If one probe distinguishes the histories, any exact code for that pair requires at least two distinguishable messages, and one bit suffices. If all probes agree, the fixed order works and gives an Autogeny reproduction certificate.

There are two ways to apply the [degree theorem](/docs/core/foundations/bond-genesis#degree-origin) to finite sources. Start with the joint record above, reachability and sensitivity to order. Alternatively, require reversible individual actions and reproduction of the [full contact response](/docs/core/foundations/law-selection#contact-law). In the latter setting the three tests already imply reachability and sensitivity to order. Both routes require distinct starting participants. Neither prescribes a graph.

All thirteen Actica clauses and reproduction of both the joint record and full contact response allow [two or three neighbours](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBranchExamples.lean) and [four neighbours](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactClock.lean). The ability to discard order, the available repertoire and the absence of a separate phase must be established for the particular source. [Definitions and proofs](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactScale.lean).

### When does reproduction favour an earlier return? {#growth-premises}

What persists under a certified update is an organization. Counting its descendants requires a separate law of production. For example, the update can keep one successor forever at every pulse. Then a period of two has no numerical advantage over a period of three.

[P] In the following experiment each parent has one continuing line. A complete response match releases enough separate sites for $B$ continuations **in total**, including that line. Each descendant inherits the current phase and the action table. Contacts run at a common physical rate with independent resources. The comparison uses the whole fixed probe panel. We assume that copying, comparing and supplying the sites can keep up. The pulse rule sees the observed match only. It receives no period, graph or preferred law.

[T] Suppose the first line returns every $p$ pulses with yield $B$ and the second every $q$ pulses with yield $C$. The yields and both initial populations are positive integers. Over $pq$ pulses their numbers multiply by $B^q$ and $C^p$ respectively. Even including all incomplete cycles, the second line's share tends to zero exactly when

$$
B^q>C^p.
$$

Fixed start delays with survival during the wait and cyclic shifts of the initial phase do not change the test. At equal yield greater than one the shorter period prevails. With periods two and three, a yield of two for each gives eight against four after six pulses from one founder each. Raising only the second yield to three gives eight against nine.

In the [resistance theorem](/docs/core/foundations/bond-genesis#return-selection) a potential competitor is any finite transitive source with a generating pair of responses, an order effect, a reproducible joint record and a complete panel. Each comparison uses the same yield greater than one. A three-state reflection is an eligible competitor. This establishes resistance against the entire class. An actual population might lack that competitor. The argument supplies neither a mechanism of mutation nor a guarantee that a missing law will arise.

[Pulse counts](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnLineage.lean) · [Reproduction trace](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnSource.lean) · [First periods two and three](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnControls.lean).

### What if the pulse rates differ? {#unequal-pace}

[T] Keep the same yield $B>1$ per match, the same starting phase convention and the supply assumptions. At census $i$ let $s_i,t_i$ count the actual pulses of the two lines since preparation. The numbers of completed returns are

$$
U_i=\left\lfloor\frac{s_i}{p}\right\rfloor,\qquad
V_i=\left\lfloor\frac{t_i}{q}\right\rfloor.
$$

The second line's share tends to zero **if and only if for every gap there is a census after which the first line always leads by at least that gap**. The two populations from positive initial counts $m,n$ are exactly $m B^{U_i}$ and $n B^{V_i}$. If a fixed gap is missed infinitely often, the second fraction stays bounded away from zero on those occasions. Conversely every fixed initial disadvantage is overcome by a sufficiently large persistent gap. The same criterion works with actual counts of successful matches even for irregular response sequences when each match alone triggers multiplication.

For instance, a three-pulse cycle receiving six pulses per observation interval completes two returns. A two-pulse cycle receiving two pulses completes only one. At equal yield the three-pulse line wins. Censuses must include pauses and unproductive inputs. No common microscopic clock is needed, but the populations must be compared at the same observation events.

[Exact counts, all schedules and a reversal](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnPace.lean).

## What a returning signal presupposes {#memory-premises}

[P] For [predictive memory](/docs/core/foundations/law-selection#endogenous-feedback), supply a closed deterministic table, all possible starts and a probe. For [localization](/docs/core/foundations/from-action-to-physics#return-clock), also supply complete coordinates and independent interventions. A missing environment can imitate a hidden internal carrier.

[P] For [the tree experiment](/docs/core/foundations/bond-genesis#memory-clock), supply binary sites, active conservative contacts separating the two single-mark inputs, a tree and a repeated pass boundary. The fixed-stock clock uses all fillings with that stock. The full memory lower bound uses all fillings without a stock restriction. Direction control additionally connects the sampled bit to a choice between the pass and its inverse.

[T] The same conserved count admits a passive update. Neither the existence of matter, an energy supply, the passage of physical time nor the adoption of a particular control law follows from self-application and conservation alone.

## Starting from a laboratory {#как-читать}

A laboratory supplies typed preparations and processes, sequential and parallel wiring, and records for closed experiments. In the specified test class two preparations are operationally equivalent exactly when every allowed intervention gives the same record. Saying that a record is a probability distribution adds structure. A classical fair-coin laboratory with one fixed pointer can distinguish $n$ symbols for every finite $n$. The composition rules alone therefore determine neither complex amplitudes nor a seven-point alphabet. [Operational results](./network-results) · [Mathematical kernel](./mathematical-kernel).

## Choosing a state model {#аксиомы}

| Input | Content and scope |
|---|---|
| QG | Finite-dimensional complex density matrices and linear CPTP processes. A quantum realization of a physical instrument requires calibration. |
| A1 | A chosen open site on the density space, ordered by inclusion with covers by union. A sheaf on this site describes compatible local data. |
| A2 | A selected distinguishability geometry, such as the Bures angle. A topology alone does not fix its distances. |
| A3 | A designated seven-dimensional sector and labelled frame. Tensor composition of two such sectors has dimension 49. |
| A4 | A clock or frequency scale fixed by a physical procedure. Adding a scalar multiple of the identity to a Hamiltonian preserves density evolution. |
| A5 | A tensor clock, readings and a joint support constraint when using Page–Wootters conditioning. An axis label does not select a tensor factor. |
| Octonions | A real positive three-form, or a labelled and consistently oriented multiplication table. Its automorphism group and the symmetries of a marked instrument are different questions. |

## Conditions that imply a dimension bound {#посылка-сигма6}

The coding premise (Σ₆) requires perfect single-error diagnosis for a binary code with more than two words. A radius-one Hamming ball has $N+1$ elements. Perfect coverage implies $M(N+1)=2^N$ with $M>2$. Lengths $N=1,3$ have at most two words and the next candidate is $N=7$, realized by the Hamming code. A separate bound follows from a faithful complex representation of the **specified** algebra $\mathbb C\oplus M_3(\mathbb C)\oplus M_3(\mathbb C)$, which needs at least $1+3+3=7$ dimensions. The coding problem and the algebra are inputs to different theorems. [Dimension bounds](./mathematical-kernel).

### When the same register must do both jobs {#shared-register}

Let a perfect binary radius-one code have $M>2$ words of length $N$. Suppose its $N$ possible error locations and the no-error case must receive different addresses in **one** $k$-bit register. On all addresses require the [signed rectangle law](/docs/core/foundations/hypermathematics#линейная-несовместность). Then
$$
M(N+1)=2^N,\qquad N+1\le 2^k,\qquad k\le3.
$$
The first equality counts a partition. The second inequality counts addresses. The last is a consequence of the sign tests. The only possibility is $k=3$, $N=7$, $M=16$. No linearity or premise of choosing the largest admissible register enters the bound. [Lean, sharedRegister](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/SignObstruction.lean)

**Attainment.** Label the seven coordinates by the nonzero three-bit columns. The words with column sum zero form the kernel of a rank-three map. Its sixteen words cover every input at distance at most one, since each nonzero syndrome names exactly one coordinate to flip. Use the octonion signs on those same addresses.

**Controls.** Without perfect coverage the four words $00000,11100,10011,01111$ correct a single error at length five. With only two words, $000,111$ cover length three perfectly. With separate address spaces, the same column construction gives a length-fifteen code on four syndrome bits alongside a three-bit multiplication. A source must demonstrate the shared addressing and the two tasks independently.

[P] A separate route requires two testable properties of one device. The receiver must reproduce distinct effects from two outputs with their order erased. Two calibrations must be distinguishable by signs even under persistent inversion of one line. [The passage from switches to signs](/docs/core/foundations/hypermathematics#carrier-law) uses finiteness, the full return test, separating levels, transport of betweenness and two initial preparations. [Selection of three bits](/docs/core/foundations/hypermathematics#repeat-test) allows retries. Corrupting one reply while leaving its line intact gives a different task. Repeating a query can then be informative.

### What must pass through the channel? {#effect-channel}

[P] A reproduction certificate preserves its specified organization under the supplied conditions. It permits other distinctions to disappear. For a deterministic source, test whether the message determines all subsequent responses under the declared experiments. On [phases reached after repeats](/docs/core/foundations/retention#effect-return) this forces preservation of all present experimental distinctions, even with a constant organization label. A bound on the observed sample of messages is insufficient to infer a bound on the alphabet.

[P] In the two-carrier test the mode, the preparations and the unordered pair exhaust the information available for later tests. The [renewal criterion](/docs/core/foundations/hypermathematics#effect-renewal) also requires one update across contexts and the entire finite repertoire among possible successors. Persistence of a single lineage does not imply renewal of the repertoire.

### Does every action have a predecessor? {#repertoire-scope}

[P] Distinguish the set of external interventions, the set of outputs of autonomous production and the trace of one trajectory. For a finite address set the [capacity argument](/docs/core/foundations/retention#repertoire-cost) derives renewal from injectivity of physical production, executable preparations that preserve differences within one address, and an upper bound on hidden storage after the chosen window. The first condition is independent of injectivity of the Actica realization map. None of the three is guaranteed by a reproduction certificate.

[P] The [reduced width](/docs/core/foundations/hypermathematics#repertoire-rank) instead uses completeness of the unordered pair and transport of the interaction. These conditions admit partial loss. The complete channel here concerns the specified address and polarity experiments. The lower bound counts the entire physical state. A hidden tape can realize the bound only if later probes in that channel cannot use it to distinguish merged inputs. If they can, repeat the completeness test with the larger interface.

### What protects a trace and limits its storage? {#trace-premises}

[P] Record which readings production preserves. For total deterministic commands the [local criterion](/docs/core/foundations/retention#trace-test) is exact. With resources and partial commands, check the actual production map against the [Autogeny morphism](/docs/core/foundations/retention#trace-paid). Translation must be uniform on the two preparations. The proof covers common successful tests with supplied resources. To infer preservation of all physical differences one also needs separation on the declared state space.

[P] Establish a [common causal cut](/docs/core/foundations/retention#trace-cut) independently of the observed successes. Its width bounds the number of distinguishable profiles. An upper bound on the number of physical states requires separation too. A bound for the [reachable histories](/docs/core/foundations/hypermathematics#trace-width) needs separation only before production and a cut carrying the translated tests at the last step.

## Physical identifications {#гипотезы-отождествления}

<a id="мостовые-посылки"></a>
<a id="независимость"></a>
<a id="модели-независимости"></a>
<a id="слияние-p-кл0"></a>

| Premise | Additional data |
|---|---|
| (Cl₀) | Matter carries a representation of the octonionic Clifford operators. The axis and multiplication can be defined before choosing a physical matter field. |
| (P), (W₀) | (P) identifies spacetime tangent vectors with Hermitian forms on a spinor factor. (W₀) supplies the complex spinor factor used by the corresponding construction. Its physical interpretation requires a local spacetime model. |
| (FE), (GC) | (FE) supplies a weak action on selected coordinates. (GC) assigns the three nonconstant real harmonic pairs of a seven-tick clock to fermion families. |
| (SV), (SA), (UP) | Sector vacuum values, their asymmetry and a restriction on Yukawa interactions, respectively. No one of these quantities determines the others. |
| (RI) | Comparing two state representations up to a symmetry requires reversible identification and preservation of the specified structure. An encoder with unresolved observation fibres can fail the premise. |

<a id="посылка-кл0"></a>
<a id="посылка-p"></a>
<a id="посылка-w0"></a>
<a id="посылка-ri"></a>
<a id="t-347"></a>
<a id="t-350"></a>

T-347 relates the matter-module premise to an action of the multiplication satisfying the stated Clifford relations. T-350 distinguishes constructing a spinor carrier from obtaining the required action on it through transformations of the original seven-dimensional site. Already on one site the commutant of colour on $\mathbf1\oplus\mathbf3\oplus\bar{\mathbf3}$ is abelian. The weak action in a two-site construction uses independently chosen multiplicity. [Gauge representations](../physics/gauge-symmetry/standard-model).

## What fixes a rate or a target? {#свободные-параметры}

<a id="посылка-максфи"></a>
<a id="максфи-и-вариационные-принципы"></a>
<a id="снятые-посылки"></a>
<a id="безусловные"></a>
<a id="итог"></a>

Specify the Hamiltonian, dissipative rates, replacement target, feedback strength, gate, physical time unit and readout. The same finite incidence relation permits different rates and targets. For a replacement channel any fixed density matrix can be the target. A maximal-integration rule (MaxΦ) would select it only within a separately specified admissible set and objective. Calibrate physical rates on one set of trajectories and test predictions on others. [Model equations](./specification) · [Test design](./falsifiability).

## Normative commitments {#нормативные-основания}

The ethical model adopts concern for harm, agency, consent and equal consideration as normative inputs [N]. Identifying an indicator with a person's well-being is an empirical hypothesis. Preservation of a specified numerical score proves only that preservation statement. An unmeasured score places no restriction on a person's ethical standing. [Commitments and interpretation](../consciousness/ethics-meaning/value-consciousness).
