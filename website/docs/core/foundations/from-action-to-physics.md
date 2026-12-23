---
title: Can actions supply their own clocks and distances?
description: When a network admits a common phase, a bound on influence and a mobile charge. Tests separating pair interference from an amplitude model.
---

Each pair of sites has a clock. Connect two pairs without changing the rule at either one. One wiring preserves a common phase. In another wiring even a device reading the entire network cannot recover a nontrivial phase. What matters is the role of the shared site.

## What can be inferred before a clock is chosen? {#reach-test}

[T] A stable record must preserve the set of reachable record classes. For finite decidable data this requirement also suffices to construct a source. [The converse construction](/docs/core/foundations/possible-futures#lift) treats the acting object and its target in the same language. It does not determine a physical duration or identify the reachability of preparations with signal propagation.

## What counts as an event {#source}

[P] Start with preparations, successive commands and binary questions. In a deterministic experiment with complete finite lists of commands and questions, identify two preparations if the answers agree **after every possible continuation**, including the empty one. The finite decision procedure needs a proven upper bound on the number of distinguishable states. This is a special case of [composing experiments](./operational-processes#composition).

[T] Every command sequence projects to a path of classes. Each such path can be executed from any representative of its starting class. Count one event exactly when the class changes. A lamp may stay dark while a change takes place if a later test can reveal it. The order of application and the choice of elementary commands are inputs. No physical duration has been assigned.

### Which differences survive a long history? {#persistent}

[T] Counting an event and identifying its enduring consequences require different comparisons. Two states can give different readings now and become identical under every sufficiently long continuation. The [common partition test](./law-selection#finite-test) determines when the surviving distinctions are independent of the order of future actions. Under its finite hypotheses the remaining actions permute the classes. The permutation can keep moving even after the partition has stabilized.

[P] Before reading a physical clock from this quotient, check whether the grouping of steps retained its phase. Observing a toggle only every second step loses every tick although the two initial settings remain distinct. [Scale tests](./law-selection#scale-transport)

### A clock used by the source {#internal-cycle}

[T] The order of two actions can carry information about a transient state. On a [ring of five positions](./law-selection#order-period), the two orders advance by one or two sites. A controller that retains a periodic phase and removes the initial position within each phase needs at least three phases. A two-step return could advance at most four sites. Three phases suffice, with a return along the route $0\to2\to4\to0$. The bound measures the internal period required for this task. It supplies no unit of physical duration.

### A rhythm, a clock and a place to remember {#return-clock}

[T] Suppose one preparation cycles in two steps and another in three. A probe separating all the phases repeats across the experiment after six steps. Yet **no nontrivial clock can tick on both trajectories**. Its number of phases must divide both two and three.

The distinction is general for a finite deterministic source. Two delays are observationally identical on the tail if and only if they agree modulo the least common period of the readings. This period exceeds one exactly when the probe detects a change somewhere on a cycle. [Observed phase](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EndogenousPhase.lean). A clock computed from the full state, ticking even during transients, exists exactly when its size divides every state return time. One assigns an origin on each cycle and extends the phase backwards along the incoming paths. [State clock](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EndogenousClock.lean). Neither test measures elapsed seconds.

**Where did a difference go while the reading was silent?** Assume the state is completely described by a finite set of independently writable ports. Change just one port at the start. If the two runs later agree everywhere visible and still later disagree again at the original port, at the quiet instant there must be a differing hidden port on a route out and back. Every space-time cut blocking all such routes must carry a difference. The [path theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EndogenousPath.lean) traces actual differences. A one-step dependency may be witnessed in another context. A loop in a diagram alone is insufficient, since two identical XOR outputs cancel on the next step.

The [contact experiment](./bond-genesis#memory-clock) realizes all three tests. A fixed pass stores a history in other sites. Letting a site choose direction produces a faster rhythm in long orbits and can erase the distinction between two pasts. [What the readings alone force](./law-selection#endogenous-feedback).

### From preparations to an active contact {#pulse-contact}

[P] Use the [exact cell test](./bond-genesis#pulse-cube) on the preparation pulses. Measure distance $d(x,y)$ by the least number of these pulses taking $x$ to $y$. Keep this calibration fixed when testing a further closed action $C$. Count every pulse once. The reference $s$ sets the zero. The test does not assign a duration or an energy to a pulse.

[T] This distance equals the number of disagreeing sites. Each pulse changes one site and the list of disagreements supplies a shortest path. Any map fixing $s$ and preserving **all** distances can only permute the sites. Its values on the one-pulse preparations determine the permutation. [Metric and rigidity](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/PulseMetric.lean).

[P] Test three conditions independently. The action $C$ is injective. The least return cost to $s$ is unchanged at every input. Over all preparations only two sites $i,j$ can change. Other sites may influence the outcome. These conditions can fail separately.

[T] The unchanged exterior cancels from the return cost. This forces conservation of the sum on the pair. For each fixed background, the endpoints **00** and **11** are fixed. Injectivity leaves either rest or exchange for **10** and **01**. Prepare **10** on that background and read the second output. It gives the unique background-dependent permission to exchange. **Activity requires both permission and unequal contents.** [Contact and selector](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/PulseContact.lean).

There are three equivalent ways to detect a switch.

1. A pulse outside the pair and the contact give different results in opposite orders on some input.
2. Some pairwise distance changes.
3. Some two inputs at distance one give outputs at distance three.

Indeed, if the permission varies, move between two backgrounds one pulse at a time. Somewhere one step reverses permission. Hold everything else fixed. On that three-site slice the third bit selects exchange or rest, with a polarity inferred from the two outcomes. At mixed payloads the original difference survives and **both** data sites acquire a difference. Conversely, a fixed exchange preserves all distances. [Equivalence](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/PulseSwitch.lean) · [transport to the original action table](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/PulseMechanism.lean).

The controlled exchange is familiar from [Fredkin and Toffoli's conservative logic](https://dspace.mit.edu/entities/publication/19826ace-4422-4f48-b134-5be130d5bcf5). Here the test recovers its location and polarity on a slice. Several controls can participate globally. A one-pulse contrast growing to three need not indicate a physical coupling if the two measurements used different delays. [Matched-delay control](/docs/reference/falsifiability#contact-sampling).

### Predicting an unobserved contact {#contact-probe}

[P] Hold back every trial in which a participant acts on itself. For each participant $a$, record only the outcomes of acting on $x\ne a$. If the complete action is a permutation, one output is missing. That output must be $L_a(a)$. An injective open row with exactly one omission has a unique reversible extension. Even on a finite carrier, deleting one more entry can leave two possible involutions. [Reconstruction and counterexample](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/OpenContact.lean).

[T] A stronger prediction uses only **two** open rows. Given two different self-inverse responses, assume the [pair law](./law-selection#contact-law). Two realizations agreeing on those rows agree on all responses generated by these participants, even if the remaining tables differ. In the successive pair experiment the two inputs to every contact are distinct. No hidden self-contact is ever called. [Transport across realizations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ContactFormation.lean).

On three marks let each participant fix its own mark and interchange the other two. The first two participants in either order produce the third response in one round. Attach a passive colour to each participant and keep the colour of the one acted upon. The two orders still produce the same action, yet **no recipe gives the same coloured carrier** in both orders. Each result retains the colour of the rightmost input. [Controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ContactLimits.lean) · [Experiment](/docs/reference/falsifiability#contact-trial).

### How can one socket compare two results? {#one-socket}

[P] Use the [return law](./law-selection#return-law) and two self-inverse actions $A,B$ whose paths from $a$ reach all probes. Prepare a single pulse at $a$. Put $T=BA$. Send the pulse through $T$ once, and start the ordered pair at $(a,b)$. On each [joint visit](./bond-genesis#joint-access) inspect the launch port.

* If occupied, hold the state and present the second participant.
* Otherwise renew the pair once and send the pulse through $T$ twice. Between visits both wait.

[T] At comparison round $n$, counted from zero, the pulse is at $T^{2n+1}a$. If a power of $T$ fixes one point, it fixes both neighbours because conjugating by either generator reverses $T$. This propagates along all paths. **One returning pulse thus certifies agreement of the two orders on every probe.** The device runs only one order. It reads a local bit and emits a participant whose action is the unique neutral response. The carrier name can depend on the order.

With the spanning return tests passed, a report occurs exactly when the two visitors can meet. The visit for round $n$ occurs within the first $(n+1)M$ transitions when joint visits have spacing $M$. This bound counts complete rounds as single steps. It requires synchronizing the pulse with the pair, storing both between visits and physically routing the pulse. A [controlled contact](#pulse-contact) can write the local bit into an empty receipt using a prepared unit and a calibrated control. Reset and supply are additional costs.

**Failure control.** Let $A$ fix all three ports and $B$ exchange the last two. A pulse at the first port always comes back. On the other two ports every odd power still exchanges them. One socket certifies its own component only.

[Propagation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EncounterOrbit.lean) · [Pulse and receiver](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EncounterSocket.lean) · [Device and timing](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EncounterLatch.lean) · [Complete inference](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaEncounter.lean).

### A prediction for every entry in the table {#reflection-table}

[T] Once a pair passes the [graph criterion](./bond-genesis#pair-graph), label states by repeatedly applying $T=L_b L_a$ from $a$. Stop at its first positive return $m$. Write $q(i)=T^i a$. This one walk visits every state exactly once before returning. The entire table must obey
$$
m=|X|,\qquad m\equiv 1\pmod 2,\qquad q((m+1)/2)=b,\qquad
L_{q(i)}(q(j))=q(2i-j).
$$
Indices are taken modulo $m$. Indeed transport gives $L_{q(i)}=T^i L_a T^{-i}$ and the first action reverses the walk. This is the familiar law of reflections on an odd cycle. Both the coordinates and their period come from the actions. Nothing here selects seven.

For example, if the walk gives five states in the order $a,u,v,b,w$, the action at $v$ must send $u$ to $b$. One can make that prediction using only the first two actors and test it on an independent trial. Establishing the full criterion separately requires access to the other rows.

[Coordinate theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/OrbitConverse.lean) · [From reproduction to the alternating scan](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOrbit.lean).

### Can the same responses hide an extra clock? {#common-phase}

A pulse advances a pointer by one division regardless of who acted. Two runs starting at different pointer positions stay apart at equal ages, even if either can visit every state given enough time. This distinction matters for the [two-neighbour criterion](./bond-genesis#degree-origin).

[T] On a finite set with reversible actions, two independently driven runs can meet at equal age from **every** starting pair exactly when every reading $c$ with a common predecessor rule $p$ is constant. The rule is

$$
p(c(L_s x))=c(x)\qquad\forall s,x.
$$

To see necessity, apply $p$ backwards from the meeting. To detect any obstruction, take $c(x)$ to be the set of starts that can meet $x$ at equal age. Membership survives one step on both sides with any two actors. Indeed, repeating those actors returns the pair simultaneously by finiteness and reversibility, after which the original meeting is available. Conversely, prepend the two steps to any meeting of the successors. Thus $p(S)=L_r^{-1}(S)$ works with any fixed reference actor $r$. If two starts cannot meet, this reading separates them because each can meet itself.

Consider nine states with both coordinates taken modulo three. The action is

$$
L_{(u,r)}(v,t)=(2u-v,t+1).
$$

The action depends only on $u$. The second coordinate always advances. Starting from the contact $((0,0),(1,1))$, the neighbours of a state are precisely the four points differing in both coordinates. Forgetting the second coordinate gives a triangle. In both descriptions any two completed contacts commute. The [order experiment](./law-selection#block-order) alone cannot distinguish these geometries.

[Phase theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ContactPhase.lean) · [Nine-state model](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactClock.lean).

### How much information does recovery require? {#repair-capacity}

[P] Use the [first response return](./law-selection#inherited-period) $p$. Interrupt a run after an unknown number of pulses between the first change and the first return. An encoder with access to the phase can send one of $m$ messages. After receiving it, the device can apply arbitrary finite sequences of available actions. It may check the response against the original at most $q$ times, stopping on success. A miss reveals nothing else. No replacement carrier, hidden phase input or irreversible reset is available. The count concerns messages and tests. It places no upper bound on the duration of a sequence.

[T] Exact recovery from **every** such interruption is possible precisely when

$$
p-1\le m q.
$$

There are $p-1$ distinct changed responses. If two agreed, the common prefix could be cancelled to give an earlier return. For each message, follow the branch of successive misses. At any one checkpoint the cumulative action is injective on responses, so the checkpoint can restore at most one of the starting phases. This proves the bound even if the device can try any actor in the repertoire.

For sufficiency group the remaining waiting times $1,\ldots,p-1$ into consecutive groups of at most $q$. Send the group index. Repeat the original action up to the first candidate in that group and then check after each pulse until the response returns. The plan needs the period for calibration. The [blind recovery](./bond-genesis#return-selection) in the shortest case works without a phase counter.

For example, a five-pulse cycle can recover with two messages and two tests. One message instructs the receiver to check at delays one and two, the other at three and four. A single message means **zero phase bits**. There must still be a way to know that the input changed. A physical system that can overwrite states or observe more than agreement can escape this bound.

[Proof and construction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnRepair.lean) · [Protocol](/docs/reference/falsifiability#return-test).

## How much history survives in the present? {#clock}

[T] Suppose every class is reachable from a common start. A clock of period $p$ reads the current class and advances by one per event. It exists exactly when any two histories from the start ending in the same class have equal lengths modulo $p$. Use $p=0$ for an exact count and $p=1$ for a vacuous reading.

On a finite network compute the shortest length $d(x)$ from the start. Over all transitions that change class take
$$
D=\gcd_{x\to y}\bigl(d(x)+1-d(y)\bigr).
$$
Exactly the periods $p\mid D$ work. Extending a shortest route by one step must agree with the shortest route to the new endpoint. Conversely, the residue of the shortest length itself supplies the clock. Any start reaching all classes gives the same answer. This use of the [graph level method for computing a period](https://www.math.clemson.edu/~shierd/Shier/markov.pdf#page=12) also covers systems without return paths. Even an acyclic fork can lose its clock if two branches rejoin after two and three steps.

[T] In the [calibrated Actica sector](./admission-of-actions#scope), suppose commands are distinguishable at each input, self-application preserves the class, transportable questions suffice and two distinct commands have agreed in opposite orders somewhere. Enable every command everywhere. Every other class is one step away. Returns in two and three steps leave only $p=1$. Every numerical reading on classes that never decreases along actions is constant. Increasing the number of classes gives neither a range of distances nor an arrow of time in this model.

[T] Direction can be tested separately from counting. After a transition, return is impossible exactly when some property was false at the start, holds at the end and is preserved by every allowed step from every state satisfying it. Reachability from the endpoint itself supplies a witness. If every step has an available reverse step, no such transition exists.

## When local clocks agree {#wiring}

[P] Take a finite network with at least one ordered pair of distinct sites. Each site is vacant or occupied. One pair is selected per command. All configurations are admissible. The reversible local rule fixes $00$ and acts by
$$
10\longrightarrow01\longrightarrow11\longrightarrow10.
$$

[T] **A common nontrivial phase exists exactly when no site occurs first in one pair and second in another.** Its period is three. Give first sites weight 1 and second sites weight 2. The sum of the weights of occupied sites modulo three advances by one on every change.

Necessity holds for arbitrary readings of the entire configuration. Oppositely oriented pairs allow a two-step return. With three distinct sites and a shared site in opposite roles, the two pairs permit
$$
010\to110\to101\to011\to010.
$$
The same starting configuration also admits a three-step return. No period greater than one fits both. Two pairs sharing their first site preserve the phase. The number of neighbours alone cannot explain the loss.

## How far can influence travel? {#cause}

[P] The next experiment needs independently settable coordinates. Change only one while holding the command fixed. Draw $i\to j$ if this changes the next reading at $j$ in some setting of the other coordinates.

[T] On the full finite product these arrows give the smallest graph supporting exact local updates. If a difference appears elsewhere after $n$ commands applied identically to both preparations, there is a path of length at most $n$ to that site. The converse fails. Two branches copy one bit and a receiver adds their outputs modulo two. Either input matters in isolation, yet their joint change cancels. Here a step counts a command, including a command that leaves the class unchanged.

## How to measure distance {#distance}

[T] A route between states takes at most $k$ events exactly when every natural-valued reading $f$ increasing by at most one per event satisfies
$$
f(y)\le f(x)+k.
$$
If the test fails, a witness is the shortest length from $x$ capped at $k+1$. Assign the cap to unreachable points too. Joining paths gives the triangle inequality. A metric requires mutual reachability and equal minima in opposite directions. This distance is between states. A [common geometry for different probes](../../geometry/common-limit) needs a further test across scales.

## What moves? {#matter}

[P] Admit adjacent replacements $ab\to cd$ in any unchanged surroundings along a chain. Choose a vacuum symbol $v$. Seek an additive quantity $q$ valued in an abelian group.

[T] Conservation on all histories is equivalent to a current $J$ for each replacement satisfying
$$
q(a)=q(c)+J,\qquad q(d)=q(b)+J.
$$
Generate a group on the symbols, set the vacuum to zero and impose all balance equations. Every such charge factors through this group. To transport a nonzero marker $x$ to the right across **any** number of vacant sites two conditions are necessary and sufficient. Its image in the group must be nonzero, and a two-site history $xv\leadsto vx$ must exist. Without the second condition a charge can be immobile. A related question concerns [conservation laws in cellular automata](https://arxiv.org/abs/math/0111014).

Swapping neighbours and the three-step rule above give precisely the same reachable positions for an isolated marker. Intermediate configurations are unrestricted. The inverse is unavailable as a separate command.

| Rule | Right by $n$ places | Back | Additive marker |
|---|---|---|---|
| Swap | $n$ | $n$ | Number of occupied sites |
| Cycle | $n$ | $2n$ | Always zero |

[T] These are exact minima. In the cycle the step $11\to10$ forces any marker charge to vanish when the vacuum charge is zero. Moving a pattern and transporting a conserved quantity can therefore be distinguished. Mass and the particle spectrum remain open.

## What would make a response quantum? {#response}

[P] Allow alternatives to be enabled together at fixed preparation and exposure. Let $r(s)$ be the integer yield for a list of enabled alternatives. Prepend each new activation. Measure
$$
B_{ab}(s)=r(abs)-r(as)-r(bs)+r(s).
$$

[T] Vanishing third differences on **all** admissible backgrounds are equivalent to this correction being independent of background. The closed, single and pair settings then reconstruct the whole table. Symmetric pair corrections are equivalent to order independence. Testing only the empty background misses even a detector that first fires on four activations.

Suppose repeated activation has no effect and the two preparations agree on which of the future switches are already on. Equivalence for all continuations then holds exactly when the current readings and each single activation reading agree. The same pair correction propagates equality to the next step.

[T] Now require the response above baseline to equal the squared norm of a vector sum. Take baseline 0, single readings $4,4,4$, pair readings $14,14,2$ and triple reading $18$. The third difference vanishes. All pairwise Cauchy bounds hold strictly. Yet weights $(-1,1,1)$ give
$$
12-6-6-6=-6.
$$
A squared norm cannot be negative. Lean checks this witness and the necessary condition for finite integer vectors with a common positive scale. The same contradiction applies to real and complex vectors.

[H] Which physically allowed compositions of experiments force joint positivity? The [strong positivity argument](https://arxiv.org/abs/2011.06120) starts with a decoherence functional. Here such an object would have to emerge from the composition rules. A pair correction alone remains compatible with a classical device with memory. Actual experiments must also control for [changes to the paths themselves when switching](https://arxiv.org/abs/1308.2022).

One way to test a proposed reconstruction is to keep single-device responses fixed and change the wiring. A prediction for the new composite tests the composition rule. Reconstructing a fresh set of parameters from each composite would lose precisely this test.

## When two readings suffice {#inverse}

[P] Change the protocol. Actions can now be repeated and undone. They compose as an abelian group. The reading $Q$ is integer-valued with $Q(0)=0$ and $Q(x)\ge 0$. Require the third-difference law to cover repetitions and inverses as well. For any three actions it reads
$$
Q(x+y+z)+Q(x)+Q(y)+Q(z)=Q(x+y)+Q(x+z)+Q(y+z).
$$
Testing distinct switches alone cannot establish this law.

[T] The correction $C(x,y)=Q(x+y)-Q(x)-Q(y)$ is additive in each argument. This is a familiar property of [quadratic maps of groups](https://arxiv.org/abs/0707.0371). It yields two measurable effects. The difference $Q(x)-Q(-x)$ adds under composition. The sum $S(x)=Q(x)+Q(-x)=C(x,x)$ satisfies the parallelogram law
$$
S(x+y)+S(x-y)=2S(x)+2S(y).
$$

[T] **To decide whether any future probe separates two states, measure the transition between them in both directions.** The exact criterion is
$$
S(x-y)=0\quad\Longleftrightarrow\quad
\forall z,\ Q(x+z)=Q(y+z).
$$
When both readings vanish, repeating that action changes the response by a constant amount at each step. A nonzero increment would eventually produce a negative reading in one direction. For the converse, undo each preparation in turn. A single zero can mislead. On integer actions $Q(n)=n(n-1)$ gives zero for one step and two for its inverse.

[T] For three actions $a,b,c$ with the preceding table the law forces
$$
Q(-a+b+c)=Q(-a)-10,\qquad Q(-a)\ge 10.
$$
The bound is sharp. Let the three actions increment individual integer coordinates $u,v,w$. Write $F(t)=t(t-1)$ and $G(t)=2F(t)+t^2$. The response
$$
Q(u,v,w)=G(u+v)+G(u+w)+3(v-w)^2+F(-u)+F(v)+F(w)
$$
is nonnegative on the entire lattice, matches all eight original readings and gives $Q(-a)=10$. Reversible commands can have different readings in opposite directions. Their sum supplies a squared length on distinguishable states. A physical metric still requires identifying the actions available to the source and calibrating different probes.

The [reversal experiment](../../reference/falsifiability#inverse-test) tests the predicted difference without fitting the coordinates of this realization.

The [derivation from ordered actions](./composition-and-geometry#positive) tests when symmetry of the pair correction and nonnegativity of its diagonal arise without assuming an abelian group of commands. Each instrument must meet the conditions independently.
