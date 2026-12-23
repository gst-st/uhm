---
sidebar_position: 18
title: Sensorimotor Theory
description: Typed observation, admissible control, and conditional information bounds
---

# Sensorimotor Theory

The controller receives readings and issues commands. State reconstruction is optional. The choice of observations, controls, loss and safety constraints is part of the model [D]. Their physical calibration requires independent checks. See [the mathematical kernel](/docs/reference/mathematical-kernel) and [identifiability protocol](/docs/applied/coherence-cybernetics/reconstruction-identifiability).

## Admissible environmental influence {#теорема-полнота-трёх-членов}

A nonnegative sum of GKSL generators is again a GKSL generator. This closure allows additional channels beyond any chosen three-channel decomposition.

A signed difference of two generators need not itself be admissible. Validate the full controlled generator, including rate signs, target positivity and boundary regularity. State-dependent feedback is a density-preserving nonlinear law under the stated hypotheses; it is not one linear quantum channel.

## Observation and encoding {#теорема-кодирование-среды}

Specify a sample space $\mathcal Y$ and probability law $p_\rho(y\mid u)$ for each preparation or intervention $u$. An estimator $G:\mathcal Y^m\to\mathcal D_7$ outputs a candidate state and an uncertainty set. The map $G$ is a classical estimator, not a CPTP map between quantum matrix algebras. Positive parametrisation is useful but does not establish identifiability.

For a quantum instrument, specify completely positive outcome maps whose sum preserves trace. Their output traces give the outcome probabilities. Comparisons of encoders require common calibration and an observation law.

Calling Enc a functor requires explicit source and target categories, identity preservation, and compatibility with composition. A collection of state-indexed perturbations does not supply these laws automatically. An ordinary statistical model is sufficient when no categorical composition is used.

## When does a safe rule respect renaming? {#selection}

Use the [feedback model](./introduction#feedback). Write $s\leadsto o$ when state $s$ can produce reading $o$. Include any stored information available to the controller in the reading. If sampling alters the plant, use the post-sampling state when specifying transitions. A command is safe at $s$ when it admits a successor and **all** its possible successors remain in the prescribed region $V$. Let $K(o)$ be the intersection of these command sets over the live states giving $o$. Take the observation alphabet to be the readings possible in the region. For a larger alphabet a total rule must respect renaming even on unused symbols.

[P] The allowed renamings act reversibly on readings and commands and are closed under composition and inverse. Each $g$ has a surjective map of states $s\mapsto gs$ satisfying

$$
gs\in V\iff s\in V,\qquad
gs\leadsto go\iff s\leadsto o,\qquad
gt\in T(gs,gu)\iff t\in T(s,u).
$$

These are tests on the controlled process. A change of labels that changes the wiring or hides a possible outcome can violate them. They imply $u\in K(o)\Rightarrow gu\in K(go)$. Indeed every compatible state and every successor after renaming has a preimage. A possible transition also gives a possible renamed transition.

Choose a representative $o_i$ for each orbit of readings. Supply an index constant on each orbit and, for each $o$, a route $g_o$ taking its representative to it.

**Selection criterion [T].** A safe deterministic controller with $k(go)=gk(o)$ exists precisely when one can supply a family of commands $u_i$ satisfying

$$
u_i\in K(o_i),\qquad \forall h,\quad ho_i=o_i\ \Longrightarrow\ hu_i=u_i.
$$

Necessity follows by evaluating the controller at the representatives. For sufficiency put $k(o)=g_o u_i$. If two routes arrive at the same reading, undoing the second after the first fixes the representative. This loop fixes its command, so the two routes give the same output. Taking one route followed by any further renaming proves the required equation. Safety follows by transport. The construction uses the supplied family and routes, including for infinite alphabets. It does not assume a choice oracle.

### Two independent failures {#obstructions}

| Data | What fails | What would change the test |
|---|---|---|
| Three states give one reading. State $i$ forbids only command $i$ among three. | Each pair shares a safe command. The intersection over all three is empty. | A second reading that splits this class into a singleton and a pair restores ordinary safe control. |
| Two commands keep one state safe. Their exchange leaves its only reading fixed. | Every deterministic rule is safe, yet none respects the exchange. | Add a physical orientation mark that also changes under exchange, or supply an invariant safe command. |

### What survives registration? {#relay}

Suppose a downstream recorder can return $r$ from $o$ whenever $C(o,r)$ holds. It has no other input. Then

$$
K_{\rm reg}(r)=\bigcap_{o:\,C(o,r)} K(o).
$$

Expand compatibility with a record as existence of an intermediate observation. Demanding safety for every compatible state gives exactly this intersection. If an implementation $f$ with $C(o,f(o))$ is supplied, every safe downstream rule pulls back to the safe rule $k\circ f$. Thus failure of ordinary safe control already at the original sensor transfers to this registration. Transfer of the *symmetry* obstruction additionally requires that the implementation commute with renaming. A recorder with independent memory or another clock needs a new state description.

The [Lean module](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/InquiryExperienceControl.lean) proves `Plant.feedback_iff` using [equivariant selection](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/InquirySymmetry.lean), finite-run preservation (`Plant.invariance`), the incompatible-pair obstruction (`Plant.collision`), the pullback (`Plant.relay`) and both examples. It treats deterministic policies on the supplied readings. Randomized policies, finding a smaller invariant region and discovering a memory update are separate questions.

## How long can we keep control? {#safe-horizon}

[P] Start from a known nonempty set $B$ of possible states in $V$ after the first observation. Allow the controller to remember its past commands and readings. Use a finite table of states, commands and readings. All restrictions on later outcomes, including spent resources and sensor errors, must be encoded in the state. Every state in $V$ admits a reading.

For a command $u$ that is safe for every $s\in B$, predict all its possible outcomes. Once reading $o$ arrives, retain exactly the outcomes that can produce it.

$$
B_{u,o}=\{t\mid t\leadsto o,\ \exists s\in B,\ t\in T(s,u)\}.
$$

[T] Begin with $\mathcal W_0$ containing all nonempty subsets of $V$. Keep $B$ in $\mathcal W_{h+1}$ precisely when some common safe command $u$ has $B_{u,o}\in\mathcal W_h$ for **every** reading with $B_{u,o}\ne\varnothing$. This is the exact test for guaranteed operation over $h+1$ further steps.

**Proof.** The first command must work for the entire current set. Each possible reading leaves exactly the alternatives in its updated set. The remaining strategy must work for all of them over the next $h$ steps. Conversely, store the updated set and use a witnessing strategy for it. This proves both directions by induction. The families decrease until a round removes nothing. Choosing one witness per remaining set then works indefinitely. Each discarded set has a finite horizon at which every strategy can fail.

In the [switch with a single reserve pulse](./introduction#feedback), let the correct left or right command preserve the position and charge, and let the wrong one leave $V$. Write $L_1,R_1$ for the charged states and $L_0,R_0$ for the spent ones. The reserve command maps each charged state to its spent counterpart and is unavailable afterward.

* With one green lamp, $\{L_0,R_0\}$ drops out in round one. The only common safe command on $\{L_1,R_1\}$ leads to that very set. The charged pair drops out in round two.
* With separate lamps after discharge the same command leads to one of two singletons. Each has a safe command that preserves it. The charged pair survives every round.

A probe therefore has two effects to account for. It can split the alternatives, and it can use up a way to act. The [single-run identification test](/docs/core/foundations/feedback-and-identification#four) gives a different failure where probing merges states irreversibly. If the controller has to respect renaming as well, check the [selection condition](#selection) on the surviving choices with the appropriate action on records.

## Can the same record be used again? {#future-record}

[P] Consider a deterministic device with a finite set of states $x$, commands $u$, a total transition $F_u(x)$ and protected readings $r(x)$. Include availability and refusal in the readings or transitions if they matter. For a proposed summary $q$, ask for functions on its values that compute both the readings and the next summary.

$$
r(x)=\bar r(q(x)),\qquad q(F_u(x))=\bar F_u(q(x)).
$$

[T] Such functions exist on the image of $q$ exactly when equal summaries imply equal readings and equal successor summaries for every command. Necessity follows by substitution. For sufficiency choose any representative and apply the equations. Both results are independent of the choice.

Start by grouping equal readings. Split each group by the groups reached under each command, then repeat until stable. After $h$ rounds two states are together exactly when every word of length at most $h$ yields equal final readings. Induct on the first command. Each strict refinement adds a group, so a finite table yields the coarsest exact summary. Keep a separating word for each split. In the [general law selection test](/docs/core/foundations/law-selection#interval), when a state can itself serve as a command, include substitution in both input positions and the actual renewal step.

**[T] A distinction can be needed for prediction alone.** A clock advances around $1100$ and reports its current bit. Phases 0 and 1 both show 1 and both allow the advance. One step later they show 1 and 0. The clock can run safely on a constant policy if all phases are allowed. Predicting the bit after arbitrary waiting requires four classes. [How to test a noisy clock](./measurement-protocol#phase-record)

## What must survive until the question? {#late-question}

A source must act on a past signal. Which property will matter is revealed only **after** the signal disappears. A good record can discard every detail that leaves all admissible answers unchanged.

[P] Fix finite candidate launches and receiver labels $B$. The calibrated template for launch $x$ is the row $T_{xb}$ of [arrival readings](/docs/geometry/network-scales#arrival-reconstruction) restricted to these receivers. In a new trial the entire row may shift by any integer. Each stamp may also change by up to $e$ ticks, with every combination allowed. No event marker, absolute timeout or other channel reaches the controller. Allow any deterministic writer and reader of the specified types.

For two launches put $v_b=T_{xb}-T_{yb}$ and
$$
W_B(x,y)=\max_{b,c\in B}(v_b-v_c).
$$
Set the width to zero without receivers. A common launch offset cancels, as do fixed receiver origins. The width is a pseudometric even for arbitrary templates. Reversing the pair exchanges the maximizers. For any fixed pair of receivers the contrast adds along an intermediate launch, so taking maxima gives the triangle inequality.

[T] **A packet can come from either launch exactly when $W_B(x,y)\le4e$.** To make the two packets agree, shift one template by a common integer until each discrepancy is at most $2e$. This is possible precisely when the intervals of radius $2e$ around all $v_b$ intersect. Then select any tick in the overlap of the two allowed windows at each receiver. This also proves sharpness at equality.

Let $g(x,q)$ be the required answer to a later question $q$. Suppose the written state undergoes a fixed map $h$ during storage. Correct action for all trials is possible exactly when

* any two launches with overlapping packets agree for every question,
* there are codes $m_x$ and a reader $r$ such that $r(h(m_x),q)=g(x,q)$ for all launches and questions.

For necessity use the same packet from either launch, then encode each clean template. For sufficiency scan the templates in any fixed order. A template fits if the spread of packet minus template is at most $2e$. Write the code of the first fit. All fits prescribe the same answers. A packet outside the model should flag a failed calibration. The proof gives a guarantee only on admitted packets.

### When can internal motion erase a distinction? {#arrival-memory}

[T] Now allow an unknown number of steps of a fixed internal transition relation, including zero. In the [binary experiment](/docs/physics/gravity/emergent-geometry#triangle-forecast), the exact memory requirement is two writable states with **disjoint reachable sets**, assuming membership can be decided. A common successor leaves the reader one state and the same question with two incompatible required answers. With disjoint sets, testing membership recovers the bit. Even a reversible flip fails if either zero or one hidden flip may occur. A readable parity counter changes this conclusion and belongs inside the state boundary.

[Packet and task proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaArrivalDecision.lean) · [Waiting dynamics](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaArrivalMemory.lean) · [From error tolerance to distance](/docs/geometry/common-limit#threshold-limit)

## How a silent sensor finds a new reading {#moving-reader}

Two inputs both give $00$. An observer may have lost their difference at reception, or the difference may still be present in a [moving record](/docs/core/foundations/bond-genesis#moving-record). To tell these apart, let the source change its own probe path. Then replace the original record with a fresh input and stop the search.

[P] Give three pairs the same reversible contact rows and transport law. Two available references $a,b$ act as involutions. Six contacts prepare the pairs from arbitrary contents.

| Pair | Consecutive contacts | Action after writing |
|---|---|---|
| Drive | $a,b$ | $P=L_b L_a$ |
| Reading head | $a,a$ | $Q=I$ |
| Signal trace | $a,x$ | $E=L_x L_a$ |

The input $x$ arrives once. Send $a$ through the trace, the head and the drive. Apply the same fixed test $D$ just before and just after the drive. Keep both bits in order,

$$
R_Q(x)=\big(D(Qz_x), D(PQz_x)\big),\qquad z_x=E(a).
$$

If either bit lights, leave the path alone. If both are dark, take the head's own renewal address $v$, pass it through the drive and feed it back. The controller sees neither the position of the target nor the number of past attempts. Between complete rounds each pair may renew independently any finite number of times. This construction assumes non-destructive probing, the two taps, the conditional connection, contact order and supply. A renewal inside a write or an arbitrary disturbance is outside the guarantee.

**Why does the head advance by two?** [T] For a head $(u,v)$ the new action is $Q'=L_{Pv}L_u$. Transport gives $L_{Pv}P=PL_v$. Cancelling bijections gives the exact criterion

$$
Q'=P^2Q\quad\Longleftrightarrow\quad PL_vP=L_v.
$$

Initially the second row of the head acts as $L_a$ by transport. It reverses $P$ because the two reference actions square to the identity. The head commutes with $P$. Both properties survive renewal and feedback. On a miss the next two readings therefore start exactly where the previous two ended. For any $k$ updates followed by inspection,

$$
\text{hit}\quad\Longleftrightarrow\quad
\exists j<2(k+1)\quad D(P^j z_x)=1.
$$

A missed orbit stays dark forever. A hit holds as long as the trace is retained and only the specified operations occur.

**The transfer test.** [T] Allow $D$ to light at most one point. After success on $x$, overwrite the trace with two fresh contacts $a,y$ and read before any further search. The same ordered answer as on a fresh $x$ occurs exactly when $z_x=z_y$. Indeed at least one tap was lit, and the route to that tap is injective. This compares two possible trials. No stored label or external success verdict enters the device. Mere waiting without feedback preserves every original reading.

[Contact algebra](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactRewire.lean) · [Controller](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactLoop.lean) · [Search](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactSearch.lean) · [Transfer](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactTransfer.lean)

### How to keep earlier discoveries {#retained-views}

A single retuned head can lose distinctions. Keep its working route and let a new pair of taps join only after a successful search. Each incoming signal is written once on a spare device. Use its probe value on all retained routes. If any tap lights, skip the search. Otherwise let the spare seek a response and retain it only on success. Record the ordered outputs of all retained routes on later challenges.

[T] **Two reports coincide exactly when the probe values coincide or every tap stays dark on both.** Each positive tap singles out one probe value. Two completely dark reports coincide component by component. Appending a route preserves every earlier distinction. The partition strictly improves precisely if the new route lights some member of a previously dark class containing at least two distinct probe values. Every arrival covered within its search budget remains distinguishable from every different probe value through all later additions. Its copies may renew independently.

This uses an expandable supply of devices, distribution of a common probe and ordered outputs. It proves no growth of storage at fixed material cost. With limited space, the [sharp route bound](/docs/core/foundations/bond-genesis#route-cost) matters.

[Accumulation and exact partition in Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactPanel.lean) · [Test with fresh signals](/docs/reference/falsifiability#moving-test)

## Which memories may be discarded? {#safe-exchange}

Let $p$ be the existing set of routes and $q$ its proposed replacement. Write $B(p)$ for the set of probe values for which all outputs of $p$ are dark. We require that every pair previously distinguished remains distinguishable. The new answer may have different bits. A downstream decoder tied to their old positions must be checked separately.

[T] With the single sensitive point and bijective rows above, the exact criterion is

$$
|B(q)|\le 1\quad\lor\quad B(q)\subseteq B(p).
$$

Indeed a lost distinction requires two different values dark after the change, at least one of which used to light a tap. This also explains a curious exception. A single previously recognized value may go dark without losing any distinction, provided nothing else is dark.

**A check by the source itself.** Drive a probe from the marker to its first return. For each position, compare the two arrangements before advancing. Remember whether the candidate has given a dark reading, whether this has happened twice, and whether any dark reading used to light a tap. Reject exactly when the last two flags are set. Stop before counting the marker twice. If the supply ends early, return no verdict. The [coverage requirement](/docs/physics/gravity/emergent-geometry#reference-orbit) matters. Without it the verdict concerns the visited orbit.

[Monitor](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactMonitor.lean) · [Decision theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactExchange.lean)

### Two probes per removed route {#reverse-witness}

Suppose we cannot establish the size of the world. Can we still replace a route safely? The source can ask the old route to produce the very inputs that would expose a loss.

[P] The source can route a probe through the drive and head in reverse order, reverse the order of the two constituent actions of each pair, and present the resulting probe to the proposed reader. To realize a reversed pair on a spare, retain the first emitted address until the second arrives, then write them in reverse order. This needs temporary storage, ordered contacts and a stable comparison window.

[T] The two initial references are involutions. Transport carries this property to each component of every retained head and drive produced by the [pilot construction](/docs/core/foundations/bond-genesis#pilot-stop). For a head $Q$ and drive $P$, the old route can therefore generate

$$
u=Q^{-1}a,\qquad v=Q^{-1}P^{-1}a.
$$

These are exactly the values that light the two taps. Feed both into $q$. Require at least one positive output on each, possibly at different taps. Repeat only for the routes being removed. If untouched routes remain, passing this check preserves every earlier distinction, even on an infinite domain. For a comparison of entire panels it is equivalent to preserving all previously positive values. Two probes per route are sufficient. They can coincide. The amount of work for each probe still depends on the proposed reader.

**Why pay for this stricter test?** An extra [silent sector](/docs/reference/falsifiability#hidden-trial) can leave every internal comparison unchanged. There a newly dark value collides with a fresh input. Preserving the positive responses is necessary and sufficient for safety in that extension. This conclusion relies on a single sensitive point. A broad detector with many preimages requires a different certificate.

[Inherited reversibility](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactReverse.lean) · [Replacement proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactWitness.lean)

### Recovering the old report when responses overlap {#report-decoder}

A sound may activate several receptors. A device that still responds to every sound can lose the ability to tell two sounds apart. We can test for this loss by trying to read the previous report from the new one.

[P] The detector is the same in both panels. A finite list of $m$ accessible sites includes every site where it fires. Extra sites are harmless. Each constituent action of both panels is its own inverse. The transport law still holds. The list needs separate justification. Returning to a reference does not establish its completeness.

1. Run the two paths of every old and new route backwards from each listed site. For $r$ routes counted across the two panels this gives $2mr$ probes before removing duplicates. This counts probes only. The work of reading both panels and storing reports is additional.
2. For every probe, record the **complete ordered pair of reports**, new followed by old. Reserve one entry mapping an all-dark new report to an all-dark old one. This represents the [silent sector](/docs/reference/falsifiability#hidden-trial).
3. Look up the first entry for each new report. If the returned old report disagrees with any entry under the same key, reject the change. Otherwise keep the table as a decoder.

[T] This test accepts exactly the changes preserving all distinctions in that extension, even for an infinite probe space. Every probe that lights a single output on either panel occurs in the list by inversion. All remaining probes give the reserved pair. Every table entry is realized in the extension. Hence a conflicting key witnesses a loss and an accepted table reconstructs every old report. A missing key at run time signals a violation of the model or the test conditions.

**What has the source gained?** Require a pair of supplied signals with equal old reports and different new ones in addition to a successful test. Feed both signals through the input contacts. A reserved row cannot count as an observation. With this rule a permutation of the outputs earns no gain. The test certifies a proposed change. It does not guarantee that the source can find one.

[General proof and executable decoder](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactDecoder.lean) · [Five positions](/docs/reference/falsifiability#overlap-trial)

## How a wrong prediction changes the next experiment {#learned-correction}

On a dial with five positions a device has learned to advance both its question and its answer by two. Starting at zero it asks about position two and commits to the answer two. The environment has reversed direction. The answer is three. What can the device do with the discrepancy before seeing the answer at four?

**Keep a rule through a delay.** [T] Use the [question and reply pairs](/docs/core/foundations/bond-genesis#learned-law). Two successive writes of $u,v$ to a spare pair produce $(v,L_v u)$ with action $L_v L_u$. Each subsequent renewal preserves that action. Send an anchor through the two carriers by two adjacent contacts. Both carriers emerge intact and the anchor carries the result. Each record can wait a different number of renewals.

[P] One write consumes one unit at the production interface. Preparing both pairs requires four successful writes. We need the two ports in order, a route back for repeated use, and a matching start $(x,H(x))$ in the new context. Acquisition costs and access to this anchor are separate. A renewal **between** writes can spoil the record. An unknown delay **after** the writes is harmless.

**Use the error as an operation.** [T] Let $D$ be the question step and $R$ any stored reply step. Put $y=H(x)$, predict $Ry$, then observe $z=H(Dx)$. Write the prediction and the return, in that order. The resulting pair acts by $E=L_z L_{Ry}$. On every test point,

$$
ER^2=L_z L_y,\qquad D^2=L_{Dx} L_x.
$$

Indeed $R^2=L_{Ry}L_y$ by the derived reflection law and $L_{Ry}^2=1$. No threshold, loss function or flag decides whether to update. If the old prediction holds, the correction acts as the identity. If it fails, the correction moves every probe. The corrected operation is exactly what directly writing the two new responses would produce. Keeping the old rule and error separately allows an intervention on each. The algebra by itself gives no accumulation of independent past tasks.

**The next test.** [T] Suppose $H$ preserves contacts. One correct step at any anchor then certifies the old step for every matched start and every future replay in that context. After either outcome the revised pair predicts $H(D^2x)$ before its disclosure. The new input differs from both $x$ and $Dx$. Squaring a generating step still reaches every point on this odd cycle, so the construction can repeat at every revision. For a fixed contact word the corrected response can itself [choose the next questions](/docs/core/foundations/bond-genesis#crossed-inquiry).

On the dial $E$ advances by two. Two old steps followed by this correction advance the prediction by one. At four the new answer is one, exactly the response of $H(x)=-x\bmod 5$. Swapping the records now makes one the next **question**, with predicted answer four. Another environment can agree at zero and two and differ at four. The assumption on $H$ carries real experimental content.

[Physical memory](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaInductionMemory.lean) · [Error identity](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaInductionCorrection.lean) · [New policy](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaInductionRevision.lean) · [Test with hidden returns](/docs/reference/falsifiability#learning-trial)

## Can experience grow without crowding out inquiry? {#experience-bank}

A second mistake can be familiar even if it looks different from the first. Suppose a correction moves a dial three places. A later discrepancy calls for six. Running the same operation twice already does the job. Comparing the two records directly would have wasted a slot.

**What the instrument needs.** [P] Use the [finite contact branch](/docs/core/foundations/bond-genesis#action-growth). Keep the question and reference drives available. Provide a spare pair, two uninterrupted writes per record, a return detector sensitive to one marked point, paths in both directions, working space for the search and access to the records. The instrument receives a fresh pair of replies to recognize a context. No label tells it which program to use.

1. **Try before storing.** Prepare the discrepancy on the spare pair. Compare a route of retained operations with it by following one path and reversing the other. A return to the marker certifies equal action everywhere on this branch.
2. **Distinguish failure from unfinished search.** Start with the empty route. Extend the known routes by each stored pair and keep one representative per effect. A match permits reuse immediately. A miss warrants a permanent write only when all one-step extensions are represented. Otherwise defer the decision. Each incomplete layer adds a new point and there are finitely many.
3. **Move the records.** Four adjacent renewals pass one pair through another. If the actions are $P,Q$, the passing pair keeps its effect exactly when $PQ=QP$. The contact branch supplies this commutation. After a full lap all the effects are back in order. Their carriers may have changed. Independent renewal delays after writing preserve each action.
4. **Keep testing.** At every completed round, advance along the reference scan. Try one representative of every reachable correction on the provisional answer, reversing each route before the next trial. Include the empty route. A line may be [recoded](/docs/core/foundations/bond-genesis#storage-bound) between rounds if its replacement can execute every old effect.

[T] Any previously reachable joint test occurs again after any prescribed delay in completed rounds. The reference orbit revisits the question and a complete search offers the old intervention there, even if the program now has a different length. The theorem requires no random draw of a lucky record. It requires the rounds to continue. Cutting off long programs, exhausting the workspace or dropping the marker can break the guarantee.

The exchange uses only adjacent contacts. The search also uses an ordered list, iteration and return wiring. Their autonomous construction from the contact law alone remains open.

[Exchange](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAccumulationRack.lean) · [Program replacement](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAccumulationAccess.lean) · [Admission](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAccumulationSweep.lean) · [Return to inquiry](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAccumulationPace.lean) · [Memory control](/docs/reference/falsifiability#growth-trial)

## Let arrivals set the pace {#self-timed-search}

Suppose the instrument has nine positions. All nine corrections are requested one after another. Then a full round goes by in silence. Should eight direct commands still occupy the memory?

[P] Give the instrument a recording phase, a work area for trying programs, and a separate phase for the [joint tour](/docs/physics/gravity/emergent-geometry#joint-tour). The controller can advance the scan, test for return and overwrite a spare pair. There is no supplied calendar of future calls.

1. Move a probe on every tick. On receiving $y,z$, write the discrepancy $L_zL_{R(y)}$ with a count of one. Silence extends the latest count. Ignore silence before the first call.
2. At the first return, close the last window. Include the previous repertoire in the search. Compare programs by the return of the marker. A word that exists but takes too many forward corrections is a late route. An incomplete search cannot certify a missing route.
3. Install a [smallest admissible list](/docs/core/foundations/bond-genesis#memory-choice). Retain its effects across rounds. Only the latest windows constrain speed. The instrument returns no answer through this port if no program fits the window.
4. Hold the list fixed for a complete tour. Repeat with the new list as the next starting memory.

[T] If the replies came from $H$ preserving contact, the chosen word $W$ implements the required correction on the whole orbit. From a fresh matched anchor $H(s)$ it gives $WR^2H(s)=H(D^2s)$. A cue still has to select the word. The two observations cannot establish the premise about $H$.

**What does the source gain by freeing a slot?** Under interchangeable slots and output turns counted separately, ask which further experiments still fit. One plan preserves every extra experiment available under another plan, for every stock of resources, exactly when it uses no more of either resource. For necessity, take a stock just sufficient for the second plan. For sufficiency, add the same extra demands to both. The selected list and the tour jointly attain both minima under the stated requirements. No exchange rate between memory and observations enters the choice.

This comparison charges permanent correction pairs and emitted pairs. It leaves out the working list, the extra moving probe, writes, reference moves, trial reversals and lookup. The exact search can examine exponentially many subsets. A deadline on elapsed time would require charging those operations too. The evidence for choosing the last round as the future workload is tested [separately](/docs/reference/falsifiability#organization-trial).

[Clock](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOrganizationRhythm.lean) · [Windows](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOrganizationPressure.lean) · [Transfer](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOrganizationContact.lean) · [Remaining experiments](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOrganizationReserve.lean)

## A probe that adjusts its own instrument {#self-scan}

Place three carriers in a row and let adjacent pairs [renew in both directions](/docs/core/foundations/bond-genesis#experimenter). Start with any probe $r$ followed by the two ends $a,b$ of a generating bond. Watch the first contact after every second passage. The same probe keeps coming back. The participant it meets changes.

[P] The sufficient conditions concern the source. Its carrier set is finite. Every position in state space is reachable from every other, order can affect the result, and the [joint record](/docs/reference/premises#joint-record) reproduces. The graph obtained by transporting the distinct ends of the bond together is connected with at most two neighbours per vertex. The certificate concerns the comparison used to test the model. The local update only takes two participants. The physical placement and supply of contacts remain assumptions.

[T] The [bond theorem](/docs/core/foundations/bond-genesis#pair-graph) gives a cyclic coordinate with an odd period $m$. In this coordinate $a=0$, $b=(m+1)/2$ and $L_i j=2i-j\bmod m$. The source runs without access to this coordinate. For an arbitrary triple the result of two passages is

$$
(r,x,z)\longmapsto(r,x-4(z-x),z-4(z-x)).
$$

Starting at the generating bond, the middle participant therefore takes the settings $-2k\bmod m$ after $2k$ passages. They cover every position once per period. For every initial probe there is a time when its neighbour has exactly the same value. The contact then leaves the probe unchanged. The return turns this quiet pair into a sensitive one. Holding the middle participant at its old setting now changes what the probe does next.

### Which part of the observation is acquired? {#material-test}

[T] Offer the current setting $x$ and an event $u$ to an ordinary pair. For **every** witness $t$ its action satisfies

$$
L_u(L_x t)=t\quad\Longleftrightarrow\quad u=x
$$

The stored pair retains this effect through any number of completed renewals. A mismatch physically moves the witness, which can participate in a further contact. There is no distinguished point or equality branch in the sweep.

For an observer able to register just motion versus rest on repeated specimens, each of the first $m-1$ settings separates some inputs tied by all its predecessors. After those settings all inputs are separated. The last setting adds no distinction. This counts the information in the test sequence. Reading the bit, retaining the answers and choosing which procedure to keep each require a physical mechanism. The closed triple cycles and by itself stores no cumulative transcript.

### Does the order have to be designed? {#order-diversity}

[T] In a finite system of bijective contacts, suppose every finite sequence of left and right contacts occurs arbitrarily late. Then every such sequence occurs arbitrarily late **starting at the initial triple again**. This suffices for the activation and its next test. Each contact word permutes the finite state set. A block that missed the required start can be extended by a word returning from its actual end, followed by the desired experiment. Each failure eliminates at least one possible starting state for the enlarged block. This argument needs no assumption of independent sampling. It gives no waiting-time bound. Merely repeating both contacts can miss the experiment forever.

[Scan](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaExperimentScan.lean) · [Distinctions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaExperimentInstrument.lean) · [Source conditions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaExperimentSource.lean) · [Return from a finite block](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaExperimentOrder.lean) · [Activation along a trajectory](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaExperimentOrders.lean) · [Controls](/docs/reference/falsifiability#experimenter-trial)

## Finding a question that changes what the source can see {#question-search}

A useful memory can be a way to prepare the next observation. Imagine pressing two keys on an instrument at rest. Both leave it entirely unchanged. Now let a third key set it vibrating. If one of the first two keys reverses the motion and the other lets it continue, the previous silence hid a difference in what they do.

[P] Use the [reversible contact experiment](/docs/core/foundations/bond-genesis#prepared-question). Retain the actions of a finite sequence of events, including those whose readings coincided. A path is an ordered use of these traces in either direction. Begin with the empty path and the old panel. No list of state names, target pairs or winning paths is supplied.

1. For each stored preparation and each recorded event, use the event as a reference for a return test. If two recorded events still have equal full reports but the test separates them, store this question. Keep the old answers. Run the comparison again with the finer reports.
2. If there is no split, try every one-step continuation of every retained preparation. The same return test recognizes duplicates. Keep one path to each new point even when the path has no immediate benefit.
3. Stop only if both checks fail to add anything. Running out of time, copies or carriers gives an unfinished search.

[T] A question is executable on a fresh trace. Its stored path and reference determine the response. The old report is a projection of the enlarged report for **every** future input. With a fixed archive the search through depth $k$ finds a split exactly when some allowed path of length at most $k$ splits two currently tied events. Two paths ending at the same point have identical continuations. Equality of their current lamp readings alone would be unsafe for pruning.

Let $M$ bound the number of reachable preparations and let $C$ count ordered pairs of recorded occurrences with equal initial reports, including self-pairs. Starting from the empty path the controller reaches rest within $M-1+C$ rounds. Each expansion adds a point and each accepted question removes at least one collision. These numbers occur only in the proof. A round may need many comparisons and temporary copies. The bound is on rounds, with perfect contacts and sufficient resources.

### What exhaustion means {#question-limit}

[T] At rest, two archived traces have identical reports exactly when their actions agree on every reachable preparation. For any newly formed contact, transport and reversal imply

$$
E_{L_x y}=E_x E_y^{-1} E_x.
$$

Thus substituting either of two such events into any nested contact expression built from the archive and the reference gives the same action on this orbit. This limits observation through the specified interface. It does not identify the actors outside the orbit.

[T] When a fresh trace arrives, apply it and its reverse to every representative path. The old orbit stays exactly the same if and only if all results are recognized. A new point reopens the search. An unchanged orbit can still receive a new action on its existing points. When restarting, retain the questions and compare the enlarged set of events. Discarding an old trace just because its report matched another can destroy a future discovery.

[Path generation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactFrontier.lean) · [Closure](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactExhaustion.lean) · [Selection](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactDiscovery.lean) · [Learning cycle](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactApprentice.lean) · [Classification](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactRepertoire.lean) · [Substitution](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactSubstitution.lean) · [New contacts](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactAperture.lean)

## What is a phase signal worth? {#phase-information}

Two controllers each receive one bit. Both see as many zeros as ones. Both restore the original response on half the trials. Would a second check help them equally?

[P] Use the [interrupted return experiment](/docs/core/foundations/from-action-to-physics#repair-capacity) with known first period $p\ge 2$. The response has changed. The receiver gets one symbol $r$ from a fixed finite channel. Let $w_{ir}$ be the known joint probability of interruption at phase $i\in\{1,\ldots,p-1\}$ and reception of $r$. This includes any noise in the symbol. Subsequent checks are exact and leave the response intact. Each reports only whether the original response has returned. Success requires a checked match, which stops the run. The receiver can issue arbitrary finite words of reversible actions obeying transport, including repeats of the original pulse. No other input carries phase information.

[T] Sort each column of joint probabilities in descending order as $w_{(1)r},w_{(2)r},\ldots$. The maximum probability of recovery with at most $q$ checks is

$$
S_q=\sum_r\sum_{j=1}^{\min(q,p-1)}w_{(j)r}.
$$

**Proof.** Fix the symbol and any independent random choices. Until the first match there is just one sequence of failures. At each check the accumulated word acts injectively on responses, so at most one initial phase can match there. The total mass captured for this symbol cannot exceed the sum of its $q$ largest entries, or the entire column if it is shorter. Averaging over random choices preserves the bound. For each symbol take the phases contributing to that sum. Sort their return times $p-i$ in increasing order. Repeat the original pulse and check at those cumulative times. This attains the bound.

Recovery is guaranteed across all cases of positive probability exactly when **each received symbol leaves at most $q$ possible phases**. Thus a single check suffices precisely when the signal determines the phase on this support. Without any phase information, if every changed phase can occur, a single check requires period two. The [capacity bound](/docs/core/foundations/from-action-to-physics#repair-capacity) allows the encoder to choose the partition. A fixed sensor can leave overlapping sets of possibilities.

[T] Each additional check adds the next largest entry from every column, counting missing entries as zero. Hence

$$
S_{q+1}-S_q=\sum_r w_{(q+1)r}\ge S_{q+2}-S_{q+1}.
$$

This diminishing gain applies to optimal plans on the same distribution. A learner might discover a useful strategy only on the third try.

For four equally likely changed phases of a five-pulse cycle, give the probability of receiving zero at phases one through four. The other symbol is one.

| Sensor | $\Pr(r=0\mid i)$ | $S_1$ | $S_2$ |
|---|---|---|---|
| Independent coin | $(1/2,1/2,1/2,1/2)$ | $1/4$ | $1/2$ |
| Exact pair | $(1,1,0,0)$ | $1/2$ | $1$ |
| Ambiguous middle | $(1,1/2,1/2,0)$ | $1/2$ | $3/4$ |

All three sensors send each symbol half the time. The last two agree at the first check and differ at the second. In the last row the second check adds just $1/8$ from each column. [How to separate a stored trace from a second check](/docs/consciousness/foundations/phenomenal-distinction#phase-report).

**Measurement limit.** Suppose calibration and test distributions $w,w'$ on the same phases and symbols have total variation distance at most $\delta$, so $\tfrac12\sum_{i,r}|w_{ir}-w'_{ir}|\le\delta$. Any fixed deterministic plan succeeds on a set of pairs. The change in its probability is bounded by the sum of the positive mass changes, equal to the total variation distance. Maximizing over the same plans in both directions gives $|S_q(w')-S_q(w)|\le\delta$.

The gain from one more check also shifts by at most $\delta$. In each column, no entry increases by more than the sum of all positive changes in that column. Sorting preserves this coordinatewise upper bound, even if phases exchange ranks. Apply it at rank $q+1$, sum over columns and exchange the two distributions. The bound is sharp. With one symbol and two phases, start at $(1,0)$ and shift mass $0<\delta\le 1/2$ from the first phase to the second. The gain from a second check rises from zero to $\delta$.

Obtain a bound on the distribution shift independently. Compare a lower confidence limit on held-out success with the upper calibration limit plus the shift allowance, accounting for uncertainty jointly. A phase absent from a finite sample may still be possible.

Lean proves [separation of phases and cancellation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnRepair.lean), [realisation by a schedule](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPhaseSchedule.lean) and [optimality, the support criterion and diminishing gains for integer counts](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPhaseWeights.lean). The three examples use eight equally weighted cases each, with two coin outcomes per phase. Dividing counts by their common total gives the probabilities above. The real-weight and calibration bounds use the finite sum proofs on this page. [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ResponseReturn.vr) checks the uniqueness of a phase at a successful check for a given message.

## Action and optimisation {#теорема-оптимальное-действие}

An action $u\in\mathcal U$ selects an admissible channel $\Lambda_u$, or a specified evolution segment. For a declared loss $\ell$,

$$
u^*\in\operatorname*{argmin}_{u\in\mathcal U}\ell(\Lambda_u(\rho)).
$$

For nonempty finite $\mathcal U$, an optimum exists by enumeration. For nonempty compact $\mathcal U$ and continuous objective, it exists by the extreme-value theorem. Neither hypothesis establishes uniqueness, convexity, global polynomial-time optimisation, or viability of the selected action. A safety guarantee requires a feasible safe action and a verified invariant condition on the full trajectory under the specified disturbances.

For the four-condition gate use $P>2/7$, $R\ge1/3$, $\Phi\ge1$, and the declared $D_{\rm diff}\ge2$. The selected seven-component stress panel is not equivalent to this gate. A minimax stress objective is a design loss [D].

## Can a safe action sequence reach the target? {#reachability}

**[T]** Fix a deterministic transition $F$, a safe set $S$ and a goal $G\subseteq S$. Put $W_0=G$ and

$$
W_{h+1}=W_h\cup\{x\in S:\exists a\in A(x),\ F(x,a)\in W_h\}.
$$

Induction on the horizon shows that $W_h$ consists exactly of states reaching $G$ safely in at most $h$ actions. A witness action reduces the least such horizon by one. For uncertain transitions with full state feedback, require a nonempty successor set contained in $W_h$ for the chosen action to guarantee success. With partial observation the choice must work across a whole information set. Minimizing the next stress score alone can fail even with perfect observations. A first action can lower stress and enter an absorbing state outside the goal, while another raises stress and reaches the goal on the following step.

**[Pr]** The [trajectory simulator](https://github.com/gst-st/uhm/blob/main/architecture/prime_radiant.py) samples policies under selected dynamics. Fix the initial distribution, policy, safety constraint and horizon before independent validation runs. If none of $M$ independent identically distributed trials succeeds, the exact one-sided 95% upper confidence bound on that policy's success probability is $1-0.05^{1/M}$, about 2.47% for $M=120$, since the probability of zero successes is $(1-p)^M$. A successful path may have zero probability under the sampled policy. To certify impossibility on a finite model, test the recursion above.

## Motor scores with a fixed target {#теорема-моторный-стресс}

Given a fixed target $\tau$ with $\tau_{kk}>0$, define the raw score

$$
s_k=1-\rho_{kk}/\tau_{kk}.
$$

Then $\partial s_k/\partial\rho_{kk}=-1/\tau_{kk}$. This is a coordinate derivative of a chosen score. If the target is $\tau(\rho)$, its derivative also contributes:

$$
ds_k=-\frac{d\rho_{kk}}{\tau_{kk}}+\frac{\rho_{kk}}{\tau_{kk}^2}d\tau_{kk}.
$$

The positive parts $\max(0,s_k)$ are bounded by one for valid positive populations, while raw scores may be negative. They measure population deficit, not the complete stress panel or all four gates. Equality with $1-7\rho_{kk}$ holds when the fixed target is $I/7$; no universal convergence to this target at $P=2/7$ follows. Simultaneous axis permutation preserves the indexed comparison. General $G_2$ conjugation changes the coordinate ratios.

## Valence and qualia {#гедоническая-валентность}

A score such as a directional change in purity or loss can be defined mathematically [D]. Its identification with pleasure, pain, perception or qualia is [I/H], requiring a readout and empirical bridge. The $\binom72=21$ complex off-diagonal entries form 42 real parameters in a fixed frame; this coordinate count is not a proof of twenty-one mutually independent sensory modalities or communication channels. A higher experiential extension cannot be reconstructed from these entries without a specified lift and observation law.

## Conditional information bound {#теорема-информационная-ёмкость}

For a classical label $X$ encoded in an ensemble $\{p_x,\rho_x\}$ on a seven-dimensional quantum register and measured with a POVM,

$$
I(X:Y)\le\chi:=S(\bar\rho)-\sum_xp_xS(\rho_x)\le\log_2 7.
$$

This is the Holevo bound for that encoding/measurement task [T]. Orthogonal pure signal states attain $\log_2 7$ with the matching measurement. For $n$ seven-dimensional registers carrying one message, even a collective measurement obeys $I(X:Y)\le n\log_2 7$ because their joint dimension is $7^n$.

The bound does not limit unrestricted classical sensor data, arbitrary external memory, or physical information per clock tick without an additional encoding/resource model. It also does not exclude tomography from repeated preparations: the sample count grows as accuracy increases. To infer a lower bound on required uses, specify the message entropy or discrimination task, error tolerance, and allowed side information. Identifying this bound with universal biological bounded rationality is unsupported.

[Watrous, Theory of Quantum Information, chapter 5](https://cs.uwaterloo.ca/~watrous/TQI/TQI.double.5.pdf) supplies the information-theoretic theorem. The physical identification of the register and one channel use belongs to the model.

## Joint systems and aggregation {#теорема-композиционность}

Two factors use $\mathcal D(\mathbb C^7\otimes\mathbb C^7)$. A chosen linear aggregation to one factor cannot be composed with itself when its output and input dimensions differ. The mean of marginals is a specified channel and discards connected correlations. A correlation-sensitive subject criterion needs additional data and an exclusion rule. Weak-coupling transfer of a margin requires a bound on marginal error, as in [Theorem 9.1](./theorems#теорема-91-фрактальное-замыкание); it does not establish universal scale invariance.

The full interface is reproducible only with its observations, preparation, controls, target, gate, physical time, loss, and uncertainty rules recorded. [The implementation](./implementation) gives a state-preserving numerical step for a specified family.

<a id="21-квалиа-тип"></a>
<a id="t-103-стратификация"></a>
<a id="гедонический-механизм"></a>
<a id="гранд-канонический-словарь"></a>
<a id="заключение"></a>
<a id="информационная-ёмкость"></a>
<a id="каноническое-включение"></a>
<a id="композициональность-enc-dec"></a>
<a id="моторный-стресс"></a>
<a id="мультимодальная-декомпозиция"></a>
<a id="предиктивная-структура"></a>
<a id="пример-робот"></a>
<a id="пример-хемотаксис"></a>
<a id="пример-человек"></a>
<a id="разобранные-примеры"></a>
<a id="реализация-enc"></a>
<a id="резюме"></a>
<a id="связь-с-результатами"></a>
<a id="следствие-кумулятивная-информация"></a>
<a id="следствие-минимальные-наблюдения"></a>
<a id="следствие-мультимодальная-декомпозиция"></a>
<a id="следствие-предиктивный-enc"></a>
<a id="следствие-факторизация-enc"></a>
<a id="сравнение-с-fep"></a>
<a id="сравнение-с-rl"></a>
<a id="сравнение-с-классическими-подходами"></a>
<a id="сравнение-с-управлением"></a>
<a id="среда-через-3-канала"></a>
<a id="темпоральная-интеграция"></a>
<a id="теорема-гедоническая-валентность"></a>
<a id="теорема-термодинамическая-трихотомия"></a>
<a id="термодинамическая-трихотомия"></a>
<a id="универсальная-архитектура"></a>
<a id="факторизация-enc"></a>
<a id="функтор-dec"></a>
<a id="функтор-enc"></a>
<a id="что-мы-узнали-сенсомоторика"></a>
