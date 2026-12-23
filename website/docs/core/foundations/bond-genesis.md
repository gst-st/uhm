---
title: What forces motion and where memory comes from
description: A test on ordered networks, a four-site source, and the exact cost of freeing a cell by reversible exchange.
---

Before calling anything a cell, ask which difference the source can keep while other actions take place. Counting returns gives an answer. We can then ask about transport.

Imagine four sites occupied by two particles. We know neither particle's position. Can we predict that an exchange will change the signal? Can we make room for a record without dropping any information?

The first question depends on how a complete pass transports the contents of each site. The second depends on how many arrangements the medium allowed before the contact and how many it allows afterwards. A medium can be forced to change at every pass and still offer **no guaranteed blank cell**.

## What the starting principles decide {#source}

[T] Fix the same microscopic state, the same occupation count and the same preserved organization. There is a realization of the thirteen Actica clauses and a certified Autogeny update that leave the physical state at the anchor fixed forever. There is another with a moving three-cycle. The [two realizations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondOrigin.lean) use the same criterion of validity. The action witnessing change elsewhere in the actic structure need not equal the self-action at the chosen anchor.

We can therefore ask a sharper question. For what contact laws does every preparation with particles and vacancies have to move, even if we know nothing about their arrangement?

## Finding a cell before assigning coordinates {#pulse-origin}

[P] Start with a finite table of repeatable actions on distinguishable states. From one reference preparation we can reach every state and get back. A **private memory** for an action $a$ is a reading that all other preparation actions leave alone. Each occurrence of $a$ updates the reading by the same rule, using only its previous value. We impose no alphabet, reset, inverse or period.

[T] Follow every closed sequence of actions and count the occurrences of $a$. Let $g_a$ be the greatest common divisor of those counts. Then

* $g_a=1$ means that every private memory for this action is constant on the accessible states.
* For $g_a>1$ the largest such memory has exactly $g_a$ values. Read it by counting $a$ along any path from the reference to the state and taking the remainder modulo $g_a$. A cycle of size $m>0$ exists exactly when $m\mid g_a$.
* The maximal readings for different actions admit every joint setting. To prepare it, repeat each action the required number of times. There may still be different physical states with identical readings.

Why does this cover arbitrary update rules? Let $T$ update one private reading and let $u$ be its reference value. Two paths to the same state can be closed by the **same** return path. Their counts have the same remainder. Every loop count $n$ satisfies $T^n u=u$. If two counts restore $u$, the remainder on dividing the larger by the smaller also restores it. Euclidean reduction therefore gives $T^{g_a}u=u$. Every attainable reading is a function of the remainder. The possible irreversibility of the full dynamics does not enter this argument. [General factorization](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/PulseCounter.lean).

There is a [finite test](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/PulseOrigin.lean). For each edge $x\to y$, compare the chosen access to $y$ with the access to $x$ followed by that edge. Complete each with the chosen return from $y$. Take the gcd of the counts on these actual loops. The resulting residue advances correctly on every edge, so its modulus divides every return count. The answer is independent of the paths and the reference. Changing the reference can change the zero of the reading.

### When the cells describe the whole state {#pulse-cube}

[T] An exact binary description in which each declared pulse flips just its own bit exists **if and only if** each pulse cancels itself on repetition, the pulses commute, and no pulse's effect at the reference can be obtained using only the others. A double application gives a return count of two. An odd count on any loop would let us cancel pairs and reproduce the missing pulse with the others. This forces two values. Conversely, two histories with the same parities act identically by cancellation. [Construction and converse](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/PulseCube.lean).

For a counterexample, let a dial have four positions. One command advances it by one, another by two. The first has a private parity bit. The second has no private memory because it can be replaced by two advances. The bit merges opposite positions. A laboratory that can only read that bit cannot certify that it sees the entire state.

These criteria depend on the actual repertoire. A cell here is a persistent physical distinction **if** the stated interventions are physically executable and the states distinguishable. They give no location in space or constituent material. [Testing the reading](/docs/reference/falsifiability#contact-sampling).

## Can a contact produce a new action? {#contact-growth}

[P] Identify what a participant $a$ does by its response $L_a(x)$ on every admissible probe $x$. Several participants can act alike. Start with two participants. A recipe uses either one or brings the results of two earlier recipes into contact. Every finite recipe is allowed. This defines the least closed repertoire. Its physical realization requires access to the operands and the ability to combine them.

[T] Suppose each response is reversible and the pair preserves its [effect on outside probes](./law-selection#contact-law) when one participant passes the other. Write $A=L_a$ and $B=L_b$. When $a$ acts on $b$, the resulting participant acts as $ABA^{-1}$. Test the two orders on the same input.

* If $AB=BA$, **no finite recipe** built from this pair can give a third action. At each contact the acted-on response survives unchanged.
* If $AB\ne BA$, one contact already produces an action distinct from both. Equality with $B$ would imply commutation. Equality with $A$ would imply $B=A$.

The criterion concerns responses. A change of carrier alone can be invisible to it. With a single seed $x$, every recipe has the form $D^k(x)$ where $D(x)=L_x(x)$ and $k$ counts the contacts down the right branch of the recipe. All these states have exactly the original response. With three or more seeds an already present third action can absorb a clash. [Proof and scope](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ContactTransport.lean) · [Choosing among the new actions](./law-selection#contact-choice).

## When can two participants actually meet? {#joint-access}

A probe visits a port every four steps. A second one visits it every six. Both keep returning. With phases $(0,1)$ they never meet. With $(0,2)$ they meet after four steps and then every twelve. A list of individual connections misses this difference.

[P] Let two local readings of **one autonomous state** increase by one modulo $p,q>0$ on each transition. Contact requires simultaneous zeros. Neither visitor waits. The step index counts transitions and never enters the switch.

[T] With initial phases $\alpha,\beta$, contact occurs exactly when
$$
\gcd(p,q)\mid(\alpha-\beta).
$$
There is then one visit in every interval of $M=\operatorname{lcm}(p,q)$ consecutive steps. A third reading of period $m$ sampled only at visits sees one residue class modulo $\gcd(M,m)$. It sees all phases exactly when this divisor is one. Missing readings can therefore come from the timing of access alone.

Record one bit per step for a single common period. **Each trace with a visit identifies the two starting phases. All incompatible starts share one silent trace.** Hidden states with the same phases also remain indistinguishable. If the source can repeat trials at each fixed delay, these traces describe exactly which changes escape the [return test](/docs/reference/premises#route-limits). For a source with other visit rules the periods and this criterion must be established separately.

[Visits and sampling](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/JunctionAccess.lean) · [Which switches separate inputs](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/JunctionSwitch.lean) · [An alternative with one moving marker](./law-selection#return-law).

## Where do the two self-inverse actions come from? {#pair-graph}

[P] Take a finite table with every state reachable from every other. Suppose that order has an observable effect and the [one-step list is closed](./law-selection#joint-law). Transport follows. Pick two distinct states $a,b$. Draw one undirected edge between them. Carry **both ends together** by each available action, keep every edge obtained and repeat until nothing changes. All states count, including isolated points.

[T] **Connectedness with at most two neighbours per vertex is equivalent to three properties together. Actors have distinct response rows, the chosen actions are self-inverse and those two actions reach the entire set from the first state.** This gives a test for each pair. The graph uses the entire repertoire to test whether two actions suffice.

**Why must different actors have different rows?** First build a shift $R$ along the edge using the source itself. Find a word taking $a$ to $b$. If it exchanges the ends, use the second edge at $a$. It is a transported copy of the seed. A preliminary exchange if necessary gives a word fixing $a$ and taking $b$ to the other neighbour. Follow it by the original exchange. Now $R a=b$ and $R b\ne a$. At every step there is just one way to continue without going straight back. Connectedness and finiteness give a complete tour.

On this tour an action either preserves direction or reverses it. A direction-preserving action would agree with a power of the shift on one edge and hence everywhere. Transport would repeat its row around the tour, contradicting the order effect. Thus $R L_x R=L_x$. It follows that $L_{R^k x}=R^{2k}L_x$. Each action is self-inverse because it reverses the tour. A product of two actions gives an even power of the shift, and multiplying a row by an even power gives another row.

The key is that **the shift itself is a word in the actions**. It preserves direction, so $R=R^{2j}$ for some $j$. If $L_{R^k x}=L_x$, then $R^{2k}=1$, hence $R^k=(R^{2k})^j=1$. Equal rows belong to the same point.

**How do two actions reach all states?**

* Transport gives $L_{L_x x}=L_x$. Distinct rows force $L_x x=x$. Each action preserves edges. At a fixed centre it permutes at most two neighbours. Its square fixes both ends of an edge. This fixes the next point along any simple path, since only one exit remains. The square fixes every state.
* An identity row would force a neighbouring actor to fix both ends of their edge by transport. Both rows would then coincide. Hence each action exchanges the neighbours of its centre. Two actions fixing the same vertex would agree on an edge and thus everywhere. Each has just one fixed point.
* Write $A=L_a$, $B=L_b$, $T=BA$. The first return of $a$ under $T$ has odd length $m$. Otherwise the halfway point would be a second fixed point of $A$, since $ATA=T^{-1}$. Now $T^{(m+1)/2}a$ is fixed by $B$, so it is $b$. Both ends of the seed edge are reachable. Transport expresses the action at each reached point by conjugation in the two generators. The exchange of neighbours now extends reach along every path.
* Conversely the [cyclic coordinates](./from-action-to-physics#reflection-table) turn the seed edge into a step of $(m+1)/2$ modulo $m$. Common actions preserve this step up to sign. Repeated translation gives all its translates. Twice the step is one modulo the period, so the graph is connected with degree two.

For transitive permutations on at least three states **two is the lowest possible degree at every vertex of a connected graph obtained this way**. Some vertex has two neighbours, and every action carries them to distinct neighbours. This bound does not guarantee a pair attaining it. The [nine-state test](/docs/reference/falsifiability#orbit-test) separates the two requirements.

[Deriving distinct rows](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/OrbitSeparation.lean) · [Rigidity](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/OrbitRigidity.lean) · [Reachability](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/OrbitReach.lean) · [Criterion and minimum degree](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/OrbitCriterion.lean).

## Why exactly two neighbours? {#degree-origin}

Can a source predict the shape of its contacts before anyone draws the graph? It can test which responses it can produce, whether two histories can meet and how much of their order a descendant must remember.

[P] Take a finite table in which every state can reach every other, order sometimes matters and the [joint record reproduces](/docs/reference/premises#joint-record). Thus the rows are permutations and transport holds. Fix distinct participants $a,b$. A neighbour still means an endpoint of a transported copy of this particular edge.

[T] **The graph covers the states in one connected component with exactly two neighbours at every state if and only if all three tests pass.** The tests use only responses. Connectivity matters here. Several disjoint cycles also give every point two neighbours.

1. **Production.** Starting with $a,b$, combine any two available results by the original action. Every response row of the source must occur among these expressions. Several carriers may still have the same response.
2. **Timing.** From any two starting states it must be possible to reach a common state in the same number of steps. The two trials may use different actors. The length can depend on the starting pair. This excludes exactly a [common clock](./from-action-to-physics#common-phase) that no choice of actor can change.
3. **Memory.** Compare the completed contacts $(a,a)$ and $(a,b)$ in both orders on every probe. Preserve the order inside each contact. The offspring must reproduce the result after losing the bit specifying which contact ran first. This one [order test](./law-selection#block-order) decides the same question for arbitrary completed contacts.

**How can we see this in the action itself?** Apply actor $a$ twice to $b$. After each step measure how the resulting participant itself acts on every probe. Under full production the first step must change the response. If it stayed the same, transport would give $AB=BA$ for $A=L_a$, $B=L_b$. Conjugating either of two commuting actions by the other leaves it unchanged. The entire repertoire would then contain only these actions and order would never matter.

The earliest possible response return is therefore at the second step. It is exactly equivalent to the third test. Indeed $L_{A^2 b}=A^2 B A^{-2}$. Return means $A^2 B=B A^2$, which is equivalent to commutation of the blocks $A^2$ and $BA$. The carrier may still differ from the original. Comparing its responses suffices.

**Why does a memory test restrict geometry?** The double action commutes with both seeds, hence with every response they produce by conjugation. Transport and reachability then give $L_x^2=A^2$ everywhere. The common square can still move the carrier.

Let $D(x)=L_x x$ be the change on self-contact. Transport gives $L_{D(x)}=L_x$ and makes $D$ commute with all actions. It is invertible. Equal images give equal rows, which cancel. A preimage of $x$ under its own row is also a preimage under $D$. Moreover $D^2=A^2$. In coordinates moving with this drift, $M_x=D^{-1}L_x$ fixes its centre and squares to the identity.

The production test now lets the two corrected seed actions simulate every corrected action. Equal-length histories have the same drift, which cancels at their meeting. Running one corrected history backwards therefore connects the two starts. The two corrected actions reach every state. Their odd return forces different states to have different corrected rows, since a doubled period on an odd cycle is already a period. But $D$ preserves the row. It must fix each state. The original actions consequently coincide with the corrected ones. The [pair theorem](#pair-graph) gives a single odd cycle. In its coordinates the seed edge has step $d$ with $2d=1$ modulo the period. Actions preserve this step or reverse its sign. Hence the only neighbours of $i$ are $i+d$ and $i-d$, and both occur.

Conversely, the graph forces two spanning reflections with distinct rows. Following their paths gives the expressions. One history can stay at its destination by self-contact while the other approaches. The repeated seed is the identity as a pair, so the order bit can be lost.

[Equivalence](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ContactDegree.lean) · [Autogeny certificates](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactScale.lean) · [Independent controls](/docs/reference/falsifiability#degree-test).

## What selects the earliest return? {#return-selection}

Imagine a contact cut short. A receiver is told that the response changed. It is told nothing about the phase, the number of pulses or the elapsed time. Can it restore the original response with one prepared sequence of actions, without taking a reading along the way?

[T] **Such recovery is possible exactly when the first return takes two pulses**, provided the first pulse changes the response and actions are reversible and obey transport. The sequence may be arbitrarily long. The input may have passed through arbitrarily many cycles.

If the second pulse still leaves a changed response, the first two interrupted states must be different in response. Otherwise cancelling one pulse would say that the first pulse changed nothing. The same recovery sequence cannot take these two responses to a single target. Transport and reversibility make every common sequence cancellable on responses. Conversely, with a return at the second pulse the responses alternate. One more pulse restores every disturbed input. The assumption that a disturbance has been signalled matters. A receiver that must also handle an unchanged input without being told cannot do this even in the alternating case.

**There is a second selection experiment.** Give each inherited line one continuation per pulse. When the response matches the original, allow the same total number of continuations greater than one in every line. Assume independent supplies and a common pulse rate. A line resists competition if no eligible rival can drive its share to zero.

[T] Under the [finite joint record assumptions](#degree-origin) with production and equal-age meeting, three statements are equivalent.

* The contact graph is connected with two neighbours per state.
* The receiver can restore every disturbed input without knowing its phase.
* The line resists every [eligible rival](/docs/reference/premises#growth-premises) at equal yield.

No experiment here requires measuring the graph to set a period. The two selection mechanisms have different consequences. A failed recovery rules out a device required to recover in every case. A declining population share can coexist with absolute growth. [Longer periods exist at every length](./law-selection#inherited-period). The base laws allow them. Which constraint operates in a particular physical source is an [experimental question](/docs/reference/falsifiability#return-test).

[Equivalence in Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnGate.lean) · [Information and recovery](./from-action-to-physics#repair-capacity).

## A memory whose parts keep moving {#moving-record}

A pulse arrives once. Later we want to try several ways of looking at it. Which part of a changing source could still supply the same sample?

[P] Use the [contact realization](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactFormation.lean) of Actica and Autogeny. Write $L_v u$ for the result of applying $v$ to $u$. A pair acts on a probe by $F(u,v)=L_v L_u$, with the rightmost action first. A contact with address $c$ produces

$$
C_c(u,v)=(c,L_c u).
$$

It needs one unit of resource. Zero gives no production. Ordinary renewal uses the pair's own second component as the address. The same production interface can take an incoming address. Assume transport $L_{L_c u}L_c=L_c L_u$. This is precisely the condition for ordinary renewal to preserve the response on **every** probe. A certificate for this organization forces the ordinary trajectory. Certification by itself supplies neither an external contact nor the resources for it.

[T] Two consecutive arrivals $a,x$ have a striking effect. Whatever the previous contents,

$$
C_x C_a(u,v)=(x,L_x a),\qquad F(C_x C_a(u,v))=L_x L_a.
$$

Every subsequent ordinary renewal preserves this answer. A probe at $a$ can recover $z_x=L_x(L_a a)$ after any finite number of renewals. This derives a writer and a repeatable readout from one operation. Local overwrite leaves the fate of discarded information outside this pair unspecified.

**What can go wrong?** Assume now that the rows are bijections. One arrival leaves the factor $L_u$ in the response. It cannot guarantee the same preparation across different initial rows. If a private renewal sequence intervenes *between* the arrivals, writing succeeds on all probes exactly when the first component just before the second arrival still acts as $L_a$. After writing, independent renewal counts no longer matter. A stable response also need not be accessible. Two inputs give distinct full responses exactly when their rows differ. A single reference probe may still give $z_x=z_y$, and a lamp can merge even distinct probe values.

The identity table $L_v u=u$ admits transport and renewal but records no input in its response. The [source assumptions](#source) therefore leave a genuine choice of contact dynamics. The next step is to [change the path to the lamp](/docs/applied/coherence-cybernetics/sensorimotor#moving-reader).

[Writing, retention and interrupted writes in Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactTrace.lean)

## How many routes must the source keep? {#route-cost}

Imagine seven sounds. Each lamp can single out one sound. With three pairs of lamps, six sounds have a positive signature. If you know that there are exactly seven, you can recognize the seventh by silence. Now let an eighth sound enter. Silence has lost its unique meaning.

[T] Take the [two-tap observer](/docs/applied/coherence-cybernetics/sensorimotor#moving-reader) with bijective rows and a detector sensitive at just one point. Each tap therefore lights on at most one probe. With $r$ retained routes at most $2r$ values can light anything. Every other value gives the same all-dark report. Thus separating $n$ different probe values needs at least $\lfloor n/2\rfloor$ routes. Lighting every value needs at least $\lceil n/2\rceil$. Both bounds apply to **any** choice of such routes. They count retained routes, not bits of arbitrary memory.

### A source that stops at the bound {#pilot-stop}

[P] The two reference actions square to the identity. Set $P=L_b L_a$. The detector lights exactly at $a$. Suppose the first return of $a$ under this drive occurs after $n$ steps. Only the proof knows $n$. To extend the conclusion to the whole domain, establish separately that the orbit visits all probe values.

1. Prepare the working reader with the second reference $b$ as its signal. The trace therefore supplies $P a$. No sample of a future test input is needed.
2. Read the two taps. At stage $i$, the reading head acts as $P^{2i}$. The pilot tests for return to $a$ at positions $2i+1,2i+2$. The same route applied to an ordinary probe tests positions $2i,2i+1$.
3. If the first pilot tap lights, only one new position remains. Stop without storing the route for discrimination alone. Store it and stop if every probe needs a positive response. If only the second tap lights, store and stop in either task. Otherwise store, advance by feedback and continue while a recipient is available.

**How does the source store a route?** A component pair $(u,v)$ emits its current description $v$, renews, then emits $L_v u$ and renews again. An arbitrary recipient taking these two contacts reaches the donor's new state. The donor keeps moving. Applying this to the three pairs copies the route with six incoming contacts, in addition to the donor's renewals. Contact supply, ordered delivery, independent recipients and a separate working reader are explicit costs. The construction requires no initial blank state.

[T] With $s$ available recipients, the stored counts for the two tasks are exactly

$$
\min(s,\lfloor n/2\rfloor),\qquad \min(s,\lceil n/2\rceil).
$$

The retained routes test consecutive positions starting at zero. A full orbit therefore attains the lower bounds. All but at most one probe light in the first task, all light in the second. The proof permits unrelated renewal counts between complete rounds. It does not authorize interruption between the two contacts of a write.

[Lower bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactCapacity.lean) · [Orbit](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactTour.lean) · [Physical transfer](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactRelay.lean) · [Attainment](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactRack.lean) · [When does the orbit cover the source?](/docs/physics/gravity/emergent-geometry#reference-orbit)

## Where does the experimenter begin? {#experimenter}

Imagine a probe crossing two parts of a device. On the way out they change the probe. On the return it changes both parts. Pass it through again. Would the device respond differently if we held just the first part at its former setting? This question has a precise answer before the device has a lamp, a score or a rule for choosing questions.

[P] Use the [moving pair](#moving-record). The contact of neighbours replaces $(r,x)$ by $(x,L_x r)$. This is the successor forced by every certificate of the pair realization in Autogeny. Assume bijective actions with $L_{L_x r}L_x=L_xL_r$. A contact consumes its resource. The three positions and access to adjacent contacts are physical premises. We first let the contact run left, right, right, left. The same operation runs on both legs. No component tests equality.

[T] Call a pair **quiet** when $L_{L_x r}=L_r$. Even a change of carrier label can be quiet. This is equivalent to $L_xL_r=L_rL_x$. A pair on its own keeps this property forever. With three positions one passage gives

$$
(r,x,z)\longmapsto(s,L_s x,L_s z),\qquad s=L_z(L_x r).
$$

The action of the entire device on any external probe stays $L_zL_xL_r$ after **each** adjacent contact. A single measurement through the whole device can therefore miss all its internal development.

### When a quiet pair becomes sensitive {#three-contact}

[T] Suppose the first pair is quiet. It becomes sensitive exactly when

$$
L_{L_x(L_z r)}\ne L_{L_z r}.
$$

The third participant must already interact effectively with both members. On the return the probe changes the action of the middle participant. At their next contact the middle participant changes the probe's action. This gives a physical feedback loop.

This local test also decides a question about networks of arbitrary size. Suppose applying any third action to one member of a quiet pair always keeps it quiet. Applying an action to both members preserves and reflects quietness by transport. Together these facts let us undo the comparison one step at a time along either history. Thus **any two lineages** keep their original relation through arbitrary histories of these contacts. Conversely a single failure of the local condition supplies the three positions for the passage above. This is a minimum in carrier positions. It need not take three distinct values. A given network may lack the needed meetings.

[T] To test whether the rewrite itself matters, keep the returned probe $s$ fixed and replace the new actor $L_s x$ by the old $x$ for the next contact. The two resulting actions differ exactly when

$$
L_{L_s(L_x s)}\ne L_{L_x s}.
$$

This is the activation criterion applied again, now to $(s,s,x)$. The second criterion can fail when the first succeeds. [The intervention and its controls](/docs/reference/falsifiability#experimenter-trial) distinguish the two.

[Initial obstruction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaExperimentOrigin.lean) · [Return and intervention](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaExperimentReturn.lean) · [Actual production](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaExperimentSource.lean) · [How an instrument scans its range](/docs/applied/coherence-cybernetics/sensorimotor#self-scan)

## When does a change of instrument count as learning? {#learned-law}

A device can change after every encounter and still have nothing useful to say about the next one. Expose two settings, keep their effects, then close the channel to the environment. Can the device produce a question it has never asked and commit to the answer? Would a different experience change its next question?

**What is supplied.** [P] Use the finite source of the [autonomous scan](/docs/applied/coherence-cybernetics/sensorimotor#self-scan). Its actions are transitive, order matters, the joint record can reproduce itself and the graph of a distinct bond is connected with at most two neighbours per vertex. Both settings and responses act by the same contact law. On exposure to $x$ a repeatable environment returns $F(x)$. We require access to both returns, two consecutive writes per pair and a matched starting point for replay. The initial reading can serve as that point if kept available. The existence of these connections is an additional premise.

**Where the questions come from.** [T] Let $a,c$ be the first two settings of the same scanner, for any starting probe. In the derived cyclic coordinate they are $0,-2$. Put

$$
D=L_c L_a,\qquad R=L_{F(c)}L_{F(a)}.
$$

Then $D$ advances by $-4$ and visits every point since the period is odd. The first fresh question $Da$ differs from both exposures. The joint device submits $D^n a$ and predicts $R^n F(a)$. Only the examiner needs access to the later returns. Neither the coordinate nor the period enters replay.

**Exactly what two readings teach.** [T] On this source, even allowing coincident answers,

$$
\bigl(\forall n\ge 0,\ F(D^n a)=R^n F(a)\bigr)
\quad\Longleftrightarrow\quad
\bigl(\forall x,y,\ F(L_x y)=L_{F(x)}F(y)\bigr).
$$

The contact identity gives $FD=RF$ by two substitutions. For the converse the complete orbit forces that same equation at every point. The two drives are reversible, so the correspondence extends to negative powers. On each orbit the contact of indices $i,j$ has index $2i-j$, including on the smaller response orbit. This proves the identity on every pair. In particular **any fixed finite sequence of the source's contacts** qualifies, by transport at each contact. The theorem also allows other responses.

One reading cannot suffice even for contact sequences. The empty sequence and $L_a$ agree at $a$ and differ everywhere else. With unrestricted responses any unexposed value can change without changing the evidence. The criterion classifies the worlds where extrapolation works. Two samples alone cannot certify membership.

[Path](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaInductionPath.lean) · [Converse](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaInductionCriterion.lean) · [Acquisition from the scan](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaInductionSource.lean) · [Limits](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaInductionLimits.lean)

### What makes an answer a new question? {#crossed-inquiry}

[T] Connect the retained reply pair to the question port and the original pair to the prediction port. Keep this wiring fixed across environments. For a contact-preserving response the crossed rule is correct exactly when

$$
FR=DF\quad\Longleftrightarrow\quad F^2D=DF^2.
$$

Combining the ordinary and crossed prediction laws gives $F^2D=F(RF)=(FR)F=DF^2$. Conversely, the square test makes the two candidate translations agree at $F^2(a)$. Translations agreeing at one point agree everywhere. This argument requires no inverse of $F$. Every contact word acts by a shift or reflection in the derived coordinate. Its square is a shift. In these worlds the two records can exchange roles without a third observation.

The orbit of $R$ **from the matched reply** is exactly the image of $F$. Thus the new questions cover the common carrier exactly when every state can occur as a reply. The square test implies both full coverage and correct crossed predictions. A constant response admits perfect ordinary predictions and a stationary reply orbit. On five sites $F(x)=2x$ visits every site yet fails the square test. Coverage and accuracy have to be measured separately.

[Strategy proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaInductionStrategy.lean) · [Correction by a measured error](/docs/applied/coherence-cybernetics/sensorimotor#learned-correction) · [Discriminating trial](/docs/reference/falsifiability#learning-trial)

## What has the source actually gained? {#action-growth}

The scanner already reaches every question. Counting visited states would give it a perfect score before it learned anything. **Hold the question fixed. Which changes of the proposed answer can the source now perform?**

[P] Keep the [two drives](#learned-law) and an initial matched reading. The reference environment $F$ preserves contact and $FD=RF$. A correction pair acts on the answer port alone. Its effects may be composed and repeated, including the empty program. This wiring specifies the available operations. Unrestricted access to arbitrary pairs would give the entire repertoire at the outset.

[T] Write $B$ for the effects of programs made from the retained correction pairs. Start at $(x,F(x))$. A scan applies $(D,R)$ and a correction leaves the question in place. Any interleaving gives exactly the following set $A(u)$ of available answers at question $u$.

$$
A(u)=\{W(F(u)):W\in B\}.
$$

In the derived odd cycle each pair acts as a translation. Push each correction past all further scan steps. Conversely the scanner reaches $u$ and every listed program can then run. These are available interventions. At most one proposed answer equals the actual return for a fixed deterministic experiment.

### A discrepancy that earns a place in memory {#useful-discrepancy}

In the next contact-preserving environment $H$, expose $y=H(x)$ and $z=H(Dx)$. The discrepancy between the predicted and observed returns prepares $E=L_zL_{R(y)}$. The [correction identity](/docs/applied/coherence-cybernetics/sensorimotor#learned-correction) gives

$$
ER^2=L_zL_y,\qquad H(D^2s)=ER^2H(s).
$$

[T] An old program $W\in B$ suffices on every matched start and for all repetitions exactly when $W=E$. One correct prediction on the doubled step already gives equality at one point. Both operations commute with the transitive scan, so equality spreads to the entire orbit. Thus three tests agree:

1. The repertoire already predicts this transition law from any matched start.
2. A program reaches $E(t)$ from one fixed marker $t$.
3. Admitting the discrepancy would leave the joint possibilities unchanged at every question.

If the tests fail, the joint possibilities grow at **every** question. The old programs still run. The same correction can serve environments with different initial readings. A new reading is needed to place the prediction, and two replies alone cannot establish that contact is preserved.

[Joint actions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAccumulationPair.lean) · [Equivalence of tests](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAccumulationGrowth.lean) · [Transfer and retention](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAccumulationRevision.lean) · [Source theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAccumulationEntry.lean)

### How much can grow and how little has to be kept? {#storage-bound}

[T] On $m$ sites, let $k$ count strict admissions starting from the empty correction list, with all earlier operations retained. Then

$$
3^k\le m.
$$

Indeed the old reachable set $A$ at the marker and its images $EA,E^2A$ are pairwise disjoint on a strict admission. A collision would synthesize $E$ or $E^2$ from the old actions by running back along an old word. Every word has odd period, so its inverse is a positive power and even $E^2$ generates $E$. Each strict step therefore at least triples the reachable set. The factor is sharp. On $27$ sites adding displacements $9,3,1$ in that order gives $1,3,9,27$ possibilities. Reversing the order fills the orbit in one step.

**A single retained correction pair suffices after recoding.** [T] Sweep one end of a pair along the question orbit. The pair $(t,D^it)$ acts as $D^{2i}$ everywhere. Find the first positive $i$ for which this effect can already be played by the old line. Such an index exists because the orbit returns. If the old line can realize $D^{2j}$ for $j\ge i$, it can also realize $D^{2(j-i)}$. Repeated subtraction leaves zero by minimality. Since $D^2$ visits every point, this exhausts the old operations. The selected pair generates exactly the same programs **up to their effects**.

This separates the number of discoveries from the number of permanent records. Recoding preserves all predictions expressible before the change and all joint tests in both directions. It can lose the original history and short routes. One pair is minimal for a nonidentity repertoire on this port. The reference drives, marker, temporary pairs and search space are additional resources.

[Odd period](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAccumulationOdd.lean) · [Growth bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAccumulationSize.lean) · [First return](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAccumulationStride.lean) · [Recoding](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaAccumulationCompact.lean) · [Working instrument](/docs/applied/coherence-cybernetics/sensorimotor#experience-bank)

## Which actions should stay within reach? {#memory-choice}

A pause makes it possible to put the entire repertoire into a single pair. If the next call is urgent, the source may still know the answer and take too many steps to produce it. **The order of the contacts gives the source a way to detect that difference.**

[P] Keep the finite [contact branch](#action-growth), the reference drives and a lamp that recognises just the marker $t$. On each advance of $D$ a port brings either two replies or silence. The first return to the marker ends a round. A pair of replies opens a window that lasts until the next pair or the end of the round. Include the opening tick and exclude the next arrival. Allow one forward correction per tick. This last rule specifies the throughput of the port. The device measures the gaps itself.

Let $B$ now contain all effects generated by earlier programs and the corrections from this round. A permanent list is admissible if

* its programs generate exactly $B$,
* each observed correction can run within its measured window on replay,
* one instruction in the list can sweep all of $B$ by repetition. For the identity alone, idling suffices.

The third condition gives the [explorer](/docs/physics/gravity/emergent-geometry#joint-tour) a single instruction to repeat. Its price can be measured. On a cycle of $15$ sites, moves by $3$ and $5$ together reach every site. Both must be stored to answer those two calls in one step. Neither can sweep the cycle alone. With this explorer a third pair is necessary and a move by $1$ suffices.

[T] **A shortest admissible list always exists and can be built from contact returns.** The measured scan length $m$ bounds the search for every effect. The pairs $(t,D^it)$ produce $D^{2i}$ for $0\le i<m$. Since $m$ is odd, this visits every translation. Test the effects against $B$ by returning a probe to its marker. Agreement there propagates to every start. Keep only the reachable ones.

Any competing list can now be written using these representatives. Replacing each command by its equal and removing duplicates preserves the length of every execution, including repetitions. Hence testing subsets in order of size finds the minimum even among lists made from arbitrary pairs. Existence follows by storing the observed corrections directly and adding one [generator](#storage-bound). Several minima can tie.

### What can be promised before the next interruption? {#unexpected-deadline}

[T] Write $M$ for the number of effects in $B$. If $k$ stored pairs must handle **any** one of these effects within $h$ forward steps, then

$$
M\le C(k,h),\qquad C(0,h)=C(k,0)=1,\qquad
C(k+1,h+1)=C(k,h+1)+C(k+1,h).
$$

Corrections commute. Count programs by their multiplicities, separating those omitting the first command from those using it at least once. This gives $C(k,h)=\binom{k+h}{h}$. Distinct counts can have the same effect. On nine sites two commands in three steps give ten possible counts and at most eight distinct positions. The [finite check](/docs/reference/falsifiability#organization-trial) tries every pair.

Both extremes are sharp. An arbitrary one-step call requires $M-1$ stored pairs, one per nonidentity effect. A single generator requires up to $M-1$ steps. A quiet round gives no evidence that silence will continue. The choice to prepare for every interruption or to serve the last measured rhythm requires a policy about future risk.

[Source theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOrganizationSource.lean) · [Complete catalogue](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOrganizationRepresentation.lean) · [Minimum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOrganizationMinimum.lean) · [Counting proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOrganizationCapacity.lean) · [Access limits](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaOrganizationLimit.lean)

## How a memory becomes a question {#prepared-question}

A trace can preserve how an event **would act on a different preparation**. A list of past readings can lose this information before learning begins.

[P] Use the contact realization above. Each row $L_x$ is an involution and the transport law $L_{L_x y}L_x=L_xL_y$ holds. A single detector recognizes the reference $a$ exactly. The source has ordered writes, reusable traces and carriers for temporary copies. It can route a probe through a sequence of pairs and compare the resulting bits. These are conditions on the organization of this source. Actica alone does not impose this organization.

[T] Two contacts with $a,x$ retain $E_x=L_x L_a$ through any number of subsequent renewals. If $E_x a=E_y a$, **every** fixed panel receiving just that probe produces the same report. Repeating that reading gives no advantage. A retained trace $u$ changes the experiment. First prepare $z=E_u a$, then let the next event act on $z$. The difference can now be real even when the original probes coincided.

How can the source detect a difference without inspecting $z$? Prepare by a path $W$ of stored actions or their inverses. Compare the incoming trace $y$ with a retained $x$ by testing

$$
D\big(W^{-1} E_x^{-1} E_y W a\big)=1
\quad\Longleftrightarrow\quad E_x(Wa)=E_y(Wa).
$$

Here $D$ fires only at $a$. The return path is built by reversing the order of the pairs and the two actions in each pair. Two successive emissions written in reverse order on a spare realize the reversed pair. No reversal of the source's history is required. Forward and return paths can have different renewal counts between completed writes.

### Why another kind of trace is sometimes necessary {#image-obstruction}

[T] Suppose **all** retained traces give the same state on the initial probe. Then even contacts nested to arbitrary depth cannot separate those actions on any preparation generated from that stock.

To see why, write $d(z)=L_z z$. Transport gives $d(L_x z)=L_x d(z)$ and $d(d(z))=z$ using the involutions. Hence $E_x a=d(L_x a)$ and all $L_x a$ equal one value $b$. Every retained row sends $a$ to $b$ and $b$ to $a$. Transport propagates agreement to every expression formed by contacting these two values. Every forward or reverse preparation stays inside this closure, which may contain more than the two starting points. This argument also covers $b=a$ and requires no identity $L_x x=x$.

For two events with the same initial probe a third trace with a different initial probe is therefore necessary in this interface. It suffices if its preparation exposes a difference. [Three traces can attain the bound](/docs/reference/falsifiability#echo-trial). Equal detector bits alone do not imply equal probe states.

[Echo proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactEcho.lean) · [One-image obstruction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactDiversity.lean) · [How the experiment is found](/docs/applied/coherence-cybernetics/sensorimotor#question-search)

## Who decides when to stop? {#control-cut}

A lamp lights when a receiver is ready. An engineer disconnects the wire that chooses the next command. The machine still recovers from every interruption. There may be a second wire from the lamp to the switch that **stops** the machine. The same command repeated a different number of times gives a different physical action.

[P] Fix the public preparation and the signal that an interruption changed the response. A circuit is a set of events with a well-founded causal order on each run. Mark every direct source of variation across runs, including phase, timing, random choices and private signals. At every unmarked event the values of its actual parents must determine its output across runs. A change of routing must itself have a cause. Each receiver transition is accounted for by the issued word. Every changed response is reachable at these settings.

[T] Suppose that on **one** terminating run no path from a marked event reaches a command or the decision to hand off the receiver, up to and including the stop. Inducting backwards through actual parents gives the same value at each of those ports on every run. Thus the whole executed word is fixed. Internal comparisons can be arbitrarily numerous.

Now put the repaired participant and the reference in turn into a contact with the same partner. After any numbers of certified renewals of the two pairs the comparison still tests $L_c L_{\rm out}=L_c L_b$. Injectivity of the partner's action cancels $L_c$. With the generation, order effect and reversible transport above, successful substitution by such a circuit is possible **exactly at period two**. One more pulse suffices. No rule makes a physical device perform exactly one measurement.

[T] Connect only the equality bit to the stop. Repeat the same action until the bit signals agreement. Every changed input of period $p$ now recovers within $p-1$ comparisons. The controller is never given the period or the phase. The [same class of sources](./law-selection#return-family) permits both wirings. A self-reproduction certificate specifies a valid successor. It leaves the wires to the stop port open.

[Local circuits and counterexample in Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaControlCut.lean) · [Test the wiring](/docs/physics/overview#phase-channel).

### How much must the surroundings remember? {#history-capacity}

[P] Draw a boundary around a repair apparatus. Include in its remaining state everything that can distinguish histories after repair, including timing, outgoing records, the bath, correlations and differences between carriers with the same public response. Start it in the same state. Assume that each completed interaction preserves distinctions jointly in the reply and that remaining state. This reversibility of the **whole operation** needs its own test. Reversibility of a contact on the receiver alone does not prove it.

[T] Let $H_n$ be the set of admissible input words of length $n$. Require one common public output history. If the remaining state can take $K_n$ distinguishable values, then

$$
|H_n|\le K_n.
$$

Indeed, equal outputs and equal remainders reconstruct equal last inputs and equal preceding states. Iterate backwards. The bound is sharp as a count of possible final records. Exchange each input with a fresh prepared blank and retain the occupied prefix. Realizing this construction needs the blanks and the exchange operation. It gives no estimate of their energy cost.

If any changed phase can follow **every** past history, cancellation distinguishes all $p-1$ inputs and $|H_n|=(p-1)^n$. A fixed bound on $K_n$ at every horizon then forces $p=2$ for a nontrivial response. This derivation even permits internal feedback. If the phase repeats from one interruption to the next, the same marginal range can give only $p-1$ histories. A persistent reference can then control a reversible swap of its own value with the target at every round.

**Where do the inputs come from?** A deterministic source with $M$ possible initial conditions, including its schedule, also satisfies $|H_n|\le M$. Hence a closed finite source cannot generate unrestricted phase words forever when $p>2$. Assuming those words for free would already exclude the longer periods upstream. In an open experiment measure separately the variability supplied at the input and the records carried away. For restricted histories use their actual count.

[Counting, construction and source bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPhaseRecord.lean) · [Noisy phase information](/docs/applied/coherence-cybernetics/sensorimotor#phase-information) · [Supply and competition](./law-selection#shared-place).

## A test on the whole network {#sweep}

[T] Each site is empty or occupied. A pass $F$ exchanges the contents at the endpoints of each contact in a given list, in order. The reverse list realizes $F^{-1}$. Start with the names of the sites and perform one pass. The resulting list tells us where each final value came from. Follow these names around their cycles.

**Every nonuniform filling changes if and only if the transport permutation has one cycle.** A fixed filling is constant along each cycle. If there are several cycles, filling just one of them gives an explicit stationary counterexample. The [criterion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondOrbit.lean) works on any finite network, including repeated contacts.

On a tree, using each edge once works in every order. Cutting the first edge separates two parts. Later contacts cannot return a particle across that cut. A fixed filling must therefore have matched values at the two ends. Remove this ineffective exchange and repeat. [Proof by conservation across cuts](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondTree.lean). Connectivity alone fails. On the triangle the order $(0,1),(1,2),(2,0)$ takes a particle at zero right back to zero. [Occupation theorem and counterexamples](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondActivation.lean).

## A clock in the distribution of marks {#memory-clock}

Mark one end of a line of three sites. Exchange the first two contents, then the last two. The new state is $(y,z,x)$. Viewed from the first site the mark vanishes, stays out of view and returns. It waited in the other two sites. No cell was added to remember it. What makes the signal come back on a line with no circular track?

[P] A contact acts on two bits alone, preserves the number of occupied sites and keeps the two placements of a single mark distinguishable. Empty and full pairs are forced. On the remaining two inputs there are exactly two permutations. Thus any **active** such contact must exchange the bits. The identity obeys both preservation laws too. The [contact classification](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EndogenousCells.lean) isolates the extra assumption of activity.

[T] Choose any ordering of the edges of a nonempty tree with $N$ sites. Repeat that same pass with one active contact per edge. The [single cycle of the sites](https://arxiv.org/abs/2010.14902) has two operational consequences.

* **Memory.** At any one site, $N$ successive readings recover the entire filling. If all binary fillings are available, no shorter history always determines the next reading. Even given the current bit, an exact predictor must distinguish at least $2^{N-1}$ records. Every assignment to the other sites gives a different continuation. Those sites also suffice. [Readout and lower bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EndogenousTour.lean).
* **Rhythm.** Fix the total number of marks $K$. A clock with $m>0$ phases is a function of the filling that advances by one cyclic step per pass on **every** filling with that stock. Such a function exists exactly when

$$
m\mid \frac{N}{\gcd(N,K)}.
$$

Indeed, if a filling returns after $p$ passes, count occupied readings over $Np$ steps in two ways. With $a$ marks seen in the first $p$ steps one gets $pK=Na$. Hence every return is a multiple of the reduced denominator. Repeat a block of length $N/\gcd(N,K)$ containing $K/\gcd(N,K)$ marks to attain the bound. A phase can be assigned around each orbit exactly when its length is divisible by $m$. [Counting proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EndogenousCount.lean) · [clock construction on the actual fillings](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EndogenousStock.lean).

On six sites with two marks, occupancies **100100** and **110000** in transport order have periods three and six. Three phases work across the whole sector. Six fail on the first filling. Include an empty filling and only one phase works across all starts. Different orbits can choose different zeros. Reading that phase may require the whole state.

### When a site chooses the direction {#memory-direction}

[P] Give one site a switch. Occupied means the forward pass $F$, empty means its inverse, the same contacts in reverse order. The choice is made once at the start of each pass. This changes neither the inventory of contacts nor the stock of marks.

[T] **Every mixed filling settles into an exact two-cycle within $N-2$ passes.** Until the controlling bit changes, the state keeps moving in the same direction. A contrasting bit must arrive within $N-1$ steps. At the first change the next pass undoes the last one. The same pair of states now repeats, with the controlling bit alternating. On a uniform filling the state stays still. The proof works for [any reversible orbit with a varying binary reading](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EndogenousTurn.lean).

This rhythm can destroy information. Write $b$ for the switch reading. The controlled update is injective precisely if $b(x)=1$ always implies $b(F^2x)=1$. Otherwise $x$ moves forward and $F^2x$ backward to the same $Fx$. With at least three sites, a lone mark at the switch gives this collision on every tree. Retaining the previous direction suffices to undo one step. Every exact inverse needs a record separating the two predecessors. This says nothing about the cost of repeatedly clearing that record.

The [Actica and Autogeny realization](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaEndogenous.lean) uses the actual updates and the same conserved count. It admits rest, transport and direction switching. The switch is an explicit coupling. The two-cycle follows from it. Its duration in seconds, a power supply and the existence of such sites in nature remain independent physical questions. [Tests and interventions](/docs/reference/falsifiability#memory-test).

### How much of the path must be stored? {#memory-ledger}

[T] Suppose the number of steps $t$ and the contact order are known. To undo the whole controlled run, count the forward decisions $c$. Starting from the final state $y$, apply $F$ exactly $t$ times and then its inverse $2c$ times. This works because the displacement from start to finish is $2c-t$. The counter records the run without influencing it.

**The $t+1$ counter values are necessary in the worst case whenever $N\ge 2t+1$.** Prepare a transport word starting with $t+1$ occupied sites and then $t$ vacancies. From this preparation $x$ take the equally charged starts $F^{2j}x$ for $0\le j\le t$. Each pass moves the exponent towards the boundary between $t$ and $t+1$. At the boundary it bounces. After $t$ passes all starts coincide at $F^t x$. They were distinct, so even a reader of the entire final state needs at least $t+1$ different records to undo them. [Construction and sharp bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EndogenousLedger.lean).

For example, a five-site transport word **11100** yields three different starts that merge in two steps. This is a bound on distinguishable side information for a known duration. It does not supply blank hardware, estimate energy loss or imply unlimited memory growth at fixed network size.

## How a periodic motion forces an aperiodic response {#pulse}

[T] A repeated pass on a finite network is periodic. Now specify a different organization of those same exchanges. At each contact, read the oldest pending signal and place the results of the forward and reverse passes behind the remaining signals, in that order. Start with the single signal $s$. This is the [two-return source](./self-renewing-distinctions#source).

$$
 q_0=s,\qquad q_{2i+1}=F(q_i),\qquad q_{2i+2}=F^{-1}(q_i).
$$

For any invertible $F$, even on an infinite alphabet, the replies have an eventual period **exactly when** $F(s)=s$. Suppose there were such a period. Recovery of a parent from its children pulls the period back to the seed and removes its factors of two. With an odd period every position can be represented as a left child. Its next signal is therefore determined by two inverse passes. Yet $q_4=q_5=s$. A determined successor would keep the sequence there, forcing the seed to be fixed. [Proof and finite test](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondPulse.lean).

With a changing seed, $7B-1$ exact replies require at least $B+1$ distinct predictive states for $B=2^k$. The growing object is the set of distinguishable futures. Retaining and ordering the pending signals is essential. A single finite rotor does not acquire infinite storage.

## Four sites with no prescribed bit {#patch}

[T] With two occupied sites out of four, exactly one of the last three has the same value as the first. Its location gives a three-valued reading. Exchanging all particles with vacancies preserves that reading. Together the reading and the first bit recover the entire [microscopic state](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondCell.lean).

| Positions | Mode | Forward passes to the idle port |
| --- | --- | ---: |
| 0011, 1100 | Idle | 0 |
| 0101, 1010 | Digit 0 | 1 |
| 0110, 1001 | Digit 1 | 2 |

One forward pass exchanges the second and third sites, then the third and fourth. The reading changes for every one of the six possible inputs. Each reaches the idle port within two passes. The two-return source remains aperiodic even if the first bit is never observed.

Stopping each patch on its first arrival frees a cell. The arrival delay now records which mode was present. At fixed first bit, any injective preparation with this same final patch requires at least three distinguishable side outputs. The three delays attain that bound. [First arrival and its price](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondCapture.lean). If the delays are discarded, this operation loses information.

## Which configurations can supply memory? {#energy}

[T] Group the first two and last two sites into pairs. Give both pairs the same integer-valued energy $e(n)$ at occupation $n$. The total is additive. Call a patch stable if neither the forward nor the reverse pass reduces that energy. These are explicit assumptions about the medium. All three readings communicate in one step in one direction or the other. Consequently stability at fixed total occupation two is decided by a single difference.

$$
 \Delta=e(0)+e(2)-2e(1).
$$

| Condition | All stable fillings |
| --- | --- |
| $\Delta>0$ | One particle in each pair. Either digit, no idle mode. |
| $\Delta=0$ | All three modes. |
| $\Delta<0$ | Both particles in one pair. Only the idle mode. |

For a positive difference, take three stable patches and allow controlled transfers between pairs. Their eight possible digit triples fit in the nine modes of two patches. The third can be made idle by a reversible transformation. All first bits remain in place. If the original interaction stays on, the final block energy increases by **at least** $\Delta$. Changing the interaction instead requires a separate account of the switching apparatus. [Energy proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondWork.lean). Stability alone does not explain relaxation into a stable state.

In the [shared host model](./contact-order#host), feasible assignments determine the energy gap in units of external stock. The same experiment reveals how scarcity constrains order and how much memory alternation requires.

## How to free a cell without an external record {#press}

[T] At fixed polarity of each patch, a reversible permutation of $k$ three-mode patches can free the first $j$ of them for every initial digit word precisely when

$$
 j\le k,\qquad 2^k\le 3^{k-j}.
$$

Necessity follows by counting. For sufficiency, match every permitted input to a different allowed output and extend this matching to a permutation. The [capacity theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondCapacity.lean) allows general permutations. Three patches are the minimum for the first blank. If all initial modes are allowed, no permutation can guarantee even one blank at a designated position.

Can neighbouring patches actually do it? Put three in a line. One gate tests a single mode of one patch and, on a match, swaps two of the last three sites of its neighbour. The first site is untouched. The [ten-gate sequence](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondPress.lean) frees the leftmost patch for every input with one particle per pair. Running the gates backwards recovers the entire input. The two other patches retain the distinctions lost at the first.

[P] An exhaustive search over this specific set of 36 gates establishes ten as the minimum. Search proceeds from the eight inputs together and backwards from every possible set of eight outputs with an idle first patch. A shorter path would have to meet within the two searched balls of radius five. This is a finite computation, separate from the Lean proof that the circuit works.

A freed cell can conceal a debt. Compare two runs that differ only in its initial contents. If the final local patch is identical and the full evolution is injective, the outputs outside that patch must differ. Record where this difference goes before counting the patch as reusable.

## What the source can actually sustain {#checks}

[T] Feed the released patches to the [address chain](./carrier-choice#supply). The [microscopic realization](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondMachine.lean) advances by site exchanges and returns the same readings as the self-acting queue through capacity. With $K$ blocks of three prepared patches it yields exactly $2^{K+1}-1$ readings before refusal. For example, eight blocks use 96 sites and yield 511 readings. This counts the address medium and its residuals only. The source, control, readout, energy supply and workspace are additional resources.

The supply comes from a restriction on initial relative positions and the ability to couple previously separate pairs, or from exporting phase information at capture. Neither route creates particles. An indefinitely long experiment still requires access to further material and account of the work performed. The model does not force an isolated universe to have either resource.

[Independent controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_bond_genesis.py) compare the executed Lean circuit against all 4,096 microscopic inputs, including configurations outside the operating sector. Verum checks [two relational implications](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/BondGenesis.vr) and [three finite tests](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/BondGenesisControls.vr) with [separate statement bindings and mutations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/work_contracts.py).

Related mathematical and physical ideas include [factorizations of cycles into transpositions](https://arxiv.org/abs/math/0106039) and [reversible concentration of polarization](https://users.cms.caltech.edu/~schulman/Papers/heat-engine.pdf). The bounds here concern every allowed input, with no probability law and no assumed temperature.
