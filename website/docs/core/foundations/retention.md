---
title: What survives an act?
description: A two-object counterexample to growth from A-8 alone, a transfer test for persistent distinctions and an exact condition for continued production.
---

A switch changes position twice. The switch, its controller and the available supply are now exactly as they were at the start. Did anything happen? Someone who watched can say yes. Someone arriving now needs evidence that survived both operations. Where could that evidence reside?

**Three questions have different answers.** Does reproduction preserve the organization of the source? Can the present reveal a particular past act? Can the source keep producing new distinctions under its own rule?

[T] The strict conditions admit **any specified deterministic update on an equality-decidable carrier** under self-application, even at a unique anchor. A separate [transport law](#pilot) links that update to the growing activation and gives an internal test for each completed stage.

[Which effects survive](#effect-retention) · [Sharp loss boundary](#effect-return) · [Detecting hidden channels](#effect-channels) · [When the repertoire persists](#repertoire) · [What protects a trace](#trace-law) · [Memory bound](#trace-cut)

## What the foundations require {#scope}

[P] In *Foundations of Mathematics*, chapter 2, §2.5, fixation 2.2 requires an articulation to leave something available for a subsequent act, possibly erasure. Fixation 2.3 distinguishes the occurrence of an act from the fate of its mark. Fixation 2.4 concerns possible continuations. Using these conditions to recognize a mathematical articulation already presupposes retention. Applying them to every physical interaction would require a separate argument.

[P] In *Diakrisis*, chapter 12, the orbit of an activation describes its iterates. Here we use the finite stages of A-8 in the strict two-category signature `SatAll13Act`. In *Autogeny* we use the typed production law and `SelfReproCert`. We do not identify the orbit of a designated operation with actual self-application, or a record of executions with part of the source.

## What self-reproduction preserves {#organization}

[T] Let $x$ be valid. Apply its description with the resource specified by the certificate. The production function returns exactly one valid successor $D x$ and preserves organization $s$. Recursion gives

$$
s(D^i x)=s(x),\qquad
s(x)\ne s(y)\ \Longrightarrow\ s(D^i x)\ne s(D^j y)
\quad (i,j\ge 0).
$$

[T] Even after different numbers of certified calls, a difference in initial organization survives. The same invariant makes the age of a single lineage unreadable from its organization. Already the initial state and its first successor have the same value. A record of age must distinguish states **within** one organizational class. The certificate specifies a suitable input at each stage. It does not supply that input.

[T] The switch can be realized in the full interface. Use a pair of bits $(u,v)$ and let each address exchange itself and $(u,1-v)$ in the [construction below](#root). The current state supplies the address. The first bit gives two different organizations. The second flips on every self-application. Each operation with fixed address is its own inverse. Debit one unit and return it after each success. The state and balance after two calls coincide with the initial pair. No Boolean test on that pair can distinguish zero calls from two. This comparison covers the complete modeled carrier and balance. A witness outside the system changes the experiment.

## Which consequences can a source afford to forget? {#effect-retention}

A controller discards the name of the last action. The next receiver inherits a message and starts work. Could two actions with different consequences have left the same message? On the first transfer they can. Once both histories have returned, the answer depends on whether another channel also carried information.

### What counts as a consequence? {#effect-profile}

[P] Fix the valid states, the readout, the interventions and a rule for supplying resources. Write $D$ for one actual production step with the certified description and resource. An experiment is a finite word of interventions and production steps. Include the empty word. The **response profile** of $x$ gives the reading after each word. Write $x\sim y$ for equality of profiles. This is the action closure of Autogeny. Prefixing a word by a step proves that $x\sim y$ implies $Dx\sim Dy$. The organization label need not distinguish these states or even be observable.

Let $q(x)$ be everything passed through the channel at the current step. Call the record complete for the chosen experiments if

$$
q(x)=q(y)\quad\Longrightarrow\quad Dx\sim Dy.
$$

This concerns the **next** state. It allows the current readings to disagree. A local test suffices. Exhibit a relation containing the successor pairs of equal messages. Related states must give the same reading and remain related under each intervention and production. Induction on words proves completeness. Conversely, equality of profiles is such a relation. A reused environment, a private clock or an informative resource can invalidate the test.

### A sharp boundary without a clock {#effect-return}

[T] Follow two production histories, starting from arbitrary valid states. Their ages may differ. If **each history has already repeated some message within its own prefix**, equal current messages imply equal current response profiles. If the entire channel admits at most $M$ messages, the conclusion holds after $M$ steps on each history, even for an infinite state space.

**Proof.** Suppose the same message appears at $i<j$. Completeness gives $x_{i+1}\sim x_{j+1}$. Further calls preserve equivalence, so the profile recurs with period $j-i$ starting at $i+1$. In particular the current phase, at or after $j$, recurs. If the two current messages agree, the two profiles agree after every common positive number of further calls. Take the product of the two return periods. Both profiles have returned to their starting values and therefore agreed there already. Among $M+1$ messages there is a repeat. This argument requires neither a common starting time nor an assumption that different effects must be saved.

The result specifies the minimum information at those phases. The profile itself suffices as an abstract record, and every complete record must distinguish different profiles. Microstates with identical profiles may still merge. No finite implementation of the entire profile is presumed.

**Why the initial interval matters.** For $M\ge1$ take a nonnegative counter, with the counter itself observable. Each call increases a separate depth and sets the new counter to the transmitted value

$$
q(u)=\min(M-1,\max(0,u-1)).
$$

From $M$ and $0$ the counters are $1$ and $0$ after $M-1$ calls. Both now send zero and reach the very same state. The full Actica signature and the reproduction certificate hold. The organizational label in this example is constant. Remove the upper cap and every counter value has a predecessor, yet for each $n$ the seeds $n+1$ and $0$ lose a distinction at age $n$. No finite uniform deadline survives. These are different seeds for different ages.

[Repeat and reflection](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EffectRetention.lean) · [First return and sharp cost](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EffectReplay.lean) · [Autogeny and experiments](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaEffect.lean) · [Strict source](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaEffectSource.lean) · [Boundary cases](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaEffectBoundary.lean) · [Verum, two periods](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EffectReturn.vr)

### How long must the receiver run? {#effect-schedule}

**A message determined by the reading.** Suppose the current phase has already been reached after a repeat and there are at most $M$ messages. If the message is a fixed function of the experimental reading and equality is decidable, store the current message. Run production until that message first reappears. The returned state has the original profile. At most $M$ steps including the transfer suffice. A wheel with $M$ distinct readings takes all $M$ steps to return.

**A message with extra tags.** The channel may attach a one-use tag invisible to the experimental probes. Even if the profile returns, waiting for that exact tag could take forever. Give the receiver the alphabet size and the stream of messages starting at transfer. It can keep a local count and store messages. It has no earlier history, model, access to other probes or copy of the carrier to rewind.

[T] The least uniform bound on the number of positive production steps to recover the starting profile under these conditions is

$$
T(M)=\max(M,2M-2),\qquad M\ge1.
$$

Read the messages at steps $0,\ldots,M$. Take any equal pair at $i<j$ and put $p=j-i$. The profiles at $i+1$ and $j+1$ agree. On returning phases the same number of steps can be cancelled on both sides, so the profiles at $0$ and $p$ agree. Stop at the first multiple of $p$ at or above $M$. If $p=M$ we are already there. Otherwise this takes at most $M+p-1\le 2M-2$ steps in all.

**Why no earlier guarantee works.** For $M\ge2$ compare two wheels of periods $M$ and $M-1$. Both begin the handoff in phase zero. The long wheel sends its phase. On the short one, zero normally sends $M-1$ and sends $0$ just once, at handoff. Every other phase sends its index. In each machine the message determines the successor phase. Both send the same prefix $0,1,\ldots,M-1$. Stopping before step $M$ would fail on the long wheel. A rule using only messages seen so far must also pass up the short wheel's first return. Its next chance is step $2M-2$. For $M=1$ the transfer itself takes one step.

For example, $M=4$ gives the same first four messages on both wheels. The short wheel returns at steps three and six. At step four it sends $1$ again, certifying period three. The receiver can stop at six. This is a bound on **physical replay**. Prediction can be faster. Each executed step still needs its supply. [Algorithm, causality and lower bound in Lean](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EffectSchedule.lean) · [Stopping test in Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/EffectReturn.vr)

### Where did the surviving information travel? {#effect-channels}

[T] A certified production call takes a state, a description and a resource. For two different organizations, replace these arguments in that order, one at a time. If both intermediate calls are admissible and return valid states, at least one replacement changes the output organization. If the state and resource replacements leave it unchanged, the description must carry the difference. Any compression preserving the organization on every admissible successful call must then separate the two descriptions at the common state and resource. The attribution can depend on the order of replacement.

Three machines can have the same display and price yet carry the distinction respectively in the state, the description or the supplied resource. A forbidden substitution and a permitted call with no result are separate outcomes. Neither gives two organizations to compare. The [channel controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaEffectChannels.lean) and [experiment](/docs/reference/falsifiability#effect-test) distinguish these cases. For two unlabelled carriers the same question determines [when signs become necessary](/docs/core/foundations/hypermathematics#effect-renewal).

## Can a source keep reproducing while losing its repertoire? {#repertoire}

Imagine a device that accepts any command. Every time it makes a successor, the successor starts in the same setting. The buttons still work. What disappeared is the ability to pass on different settings.

[P] Fix a finite set of addresses and one deterministic rule $F$ for the address produced from a prepared address. **Full renewal** means every address is a possible output of $F$. A single uninterrupted history need not visit every address. Even the identity rule renews the full set.

All thirteen Actica conditions and a reproduction certificate allow the [reset device](/docs/core/foundations/hypermathematics#effect-renewal). Actica distinguishes realizations of actions. The certificate preserves the specified organization. Neither requires the production step to distinguish every pair of inputs. What would make a reset impossible?

### Where would the lost information fit? {#repertoire-cost}

[P] Start with one preparation. A round consists of an intervention followed by production. Count every physical difference that can survive to the next round, including any record in the environment. Different rounds may have different spaces of states. Check three conditions.

1. Two distinct prepared states at the same stage never produce the same complete physical state. This local injectivity is an extra hypothesis. Actica's injectivity test for the map assigning actions to objects concerns a different map.
2. Each requested address can be set by one available command on the entire starting address class. Within that class the command preserves differences. The command can depend on the stage and the two addresses. It cannot depend on a private reading of the old state.
3. The output address follows $F$ on every prepared state. A separate copy of the request must be counted if it affects the physical result.

[T] Suppose $r$ distinct settings have the same successor address. After $n\ge 1$ rounds at least $r^n$ distinct physical states are reachable **at that one address**. Indeed, prepare each of the $r$ settings in turn on separate runs from each earlier possibility. Old differences survive within a choice. Different choices have distinct addresses just before production. The production step preserves all these differences. Its visible output is always the same. Repetition multiplies the count by $r$ at every round. Only the initial and the common return address need to allow these particular interventions.

**A finite test for full renewal.** If, at the end of even one such window, fewer than $2^n$ states fit at each address and all the interventions above are available, no two settings can merge. On a finite set injectivity gives full renewal. This argument uses neither a sign law nor an instruction to preserve the repertoire.

Two devices show what the bound costs. A blank tape can store the previous setting at every reset. With $r$ choices this gives exactly $r^n$ possible records. Supplying the tape is part of the model. Alternatively, let the intervention itself erase the old index. A [counter with just five states after three rounds](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/LayerRenewal.lean) can then reset while accepting either button and keeping production injective. An experiment must test the intervention too.

This is a count of distinct physical possibilities at a fixed stage, with no probability law, entropy production or energy scale assumed. An unobserved reservoir prevents the inference from visible storage alone. See the [exact cost for signed actions](/docs/core/foundations/hypermathematics#repertoire-rank) and the [branching experiment](/docs/reference/falsifiability#repertoire-test).

## Can a physical difference vanish without a trace? {#trace-law}

Try two preparations of a device. Its lamp is off in both. Pressing the same button would reveal a stored bit. Instead, let the device reproduce first. Can the descendant still tell the preparations apart?

**[T] Both outcomes are possible.** Take two bits $(u,v)$. The organization reads $u$. A paid pulse swaps the bits. Production increments the depth and sends $(u,v)$ to $(u,0)$. Thus $(0,0)$ and $(0,1)$ give different answers to the pulse but identical complete descendants. This [source](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaTraceShield.lean) satisfies the [thirteen Actica conditions and the Autogeny reproduction certificate](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaEffectSource.lean). There is no record elsewhere in the model. Requiring an external record would change the source.

### When an old experiment can be repeated later {#trace-test}

[P] Fix a deterministic system with total commands, including production $D$. Write $x\sim y$ when every finite command sequence, including the empty one, gives equal final readings on both preparations. Call the collection of these answers a profile. Assume that $D$ preserves the chosen immediate readings. The reproduction certificate provides this for the designated organization.

**[T] Exact test.** The implication $Dx\sim Dy\Rightarrow x\sim y$ holds precisely when for every command $a$,

$$
Dx\sim Dy\quad\Longrightarrow\quad D(ax)\sim D(ay).
$$

Indeed, the test propagates the initial agreement through the successive commands of any old experiment. At its end, preservation of the immediate reading removes the last production step. Conversely, recover agreement before production, apply $a$, then apply $D$. This [local criterion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaTraceDelay.lean) needs no finite state bound.

A sufficient mechanism is a translation of commands. For each $a$ one executable word $w_a$ must work for **all** preparations, with $w_a(Dx)\sim D(ax)$. The translator may know the command. It cannot read the erased input.

**[T] With finite capacity this translation is also necessary.** Given a code of at most $N$ values determining profiles, two of the first $N+1$ visits under production share a code. Cancel the common prefix using reflection of differences. Each starting profile returns in at most $N$ steps. For $N\ge 1$ a common return time is $N!$. Starting on the descendant, perform $N!-1$ productions, then $a$, then $D$. The construction proves existence. It gives no short running time or return of the microscopic state.

### Which differences does Autogeny protect? {#trace-paid}

[P] A command may need resources or fail. Require that the state map of an Autogeny morphism (`AutRealHom1`) agree with **actual certified production** on valid states. The morphism supplies uniform translations of programs and resources, preserves admissibility and commutes with successful production. Its existence for this particular map is a substantive condition. The two-bit eraser fails it.

**[T]** If one common sequence of programs and supplies succeeds on both inputs and yields different organizations, the translated sequence distinguishes their descendants. Otherwise deterministic execution from the same state would have two different results. [Induction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaTraceShield.lean) gives a witness after every finite number of reproductions, conditional on the supplies. A refusal on just one input is outside this argument. Even a source with the morphism can erase an extra display bit that no such test can expose. To protect every state, establish that every distinct pair admits a test.

**[T] One concrete way to establish separation.** On nonzero binary addresses let a pulse $a$ fix $a$ and take each other $x$ to $a\oplus x$. This is a specified control law, distinct from signed multiplication. Give the source any nonconstant binary reading. For $x\ne y$ put $z=x\oplus y$ and choose $u$ with a reading different from that of $z$. If $u=x$, pulse $x$ once. Otherwise pulse $u\oplus x$ then $u$. In either case the resulting pair is $(u,z)$. The [two-pulse bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TraceSimple.lean) is sharp. For three bits, the high bit cannot distinguish addresses 1 and 2 in one pulse. Pulses 5 then 4 yield 4 and 3. In the [paid realization](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaTracePort.lean), transfer of the experiments forces production to be injective on addresses. The test may depend on the pair, never on which member was prepared.

## What limits hidden memory? {#trace-cut}

A one-bit lamp can show a different bit tomorrow. Counting lamps alone misses the storage feeding them.

[P] For a fixed final address, trace every relevant answer back through a finite circuit of deterministic local operations. Mark $b$ binary values so that every path from preparation to an answer crosses a mark. **The values at those marks must be the same functions of the preparation across experiments.** The circuits may differ. Include environmental records, controllers and timing if they influence the answers. A fresh choice of which private bit to read for each question is not a common cut.

**[T]** Equal values at the cut force equal answers. Trace any disagreement backwards through an earlier input to the gate. It would have to reach a differing mark or an unblocked input. Both possibilities are excluded. Thus at most $2^b$ profiles can pass. Correlations can lower this number. Two copies of one bit carry at most two profiles. For the total system above, one may take $N=2^b$ if the cut covers the entire system. [Causal proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TraceBoundary.lean) · [Counting and return](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaTraceWindow.lean)

**[T] Joint bound.** Keep the interventions and address rule of the [branching experiment](#repertoire-cost). At each round represent the prepared states by valid source states so that actual production implements the layer transition. Require separation before production by common successful experiments and the morphism above. At the final address a common cut must carry the answers to the last translated experiments wherever they succeed. For $r$ distinct addresses repeatedly sent to one address over $n\ge 1$ rounds,

$$
r^n\le 2^b.
$$

The [proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaTraceCost.lean) counts only endpoints reached from one seed. If two endpoints have equal cut values, all successful distinguishing tests on their immediate parents would agree after translation. Separation makes those parents equal. No independent axiom of injective production or finite microscopic state space is needed. With all switches available, $b<n$ at each output excludes even a two-way merger.

**[T] Why one display gives no absolute ceiling.** In a [strict source](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaTraceWheel.lean) use a natural-number register, display its low bit and allow four unit-supply commands. They leave the register unchanged, divide by two rounding down, or append a zero or a one in binary. With at most $m$ commands, two values agree on every final display exactly when their low $m+1$ bits agree. Division exposes any differing bit in this range. No command can expose a higher bit faster. All $2^{m+1}$ profiles can be prepared from zero in $m+1$ appends. Here the register and supplies are explicit resources. A numerical limit for a physical device needs independent evidence of the available carriers and paths. Neither an energy per bit nor a universal conservation law follows from the count.

[Test the cut](/docs/reference/falsifiability#trace-audit) · [Verum transport and circuit checks](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TraceDelay.vr) · [Finite controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TraceDelayControls.vr)

## A two-object test of A-8 {#absorber}

[T] A-8 says that no single object represents the whole system of arrows obtained by passing along the activation stages. One reason might be inexhaustible growth. Another is **loss of distinctions**. Here is a complete example of the latter in the strict signature.

There are two objects $b,t$, both identities, an arrow $h:t\to b$ and an extra endomorphism $z:t\to t$. There is no arrow $b\to t$. The only 2-cells are identities. Composition and activation obey

$$
z^2=z\ne 1_t,\qquad h\circ z=h,\qquad
A(b)=A(t)=t,\qquad A(h)=A(z)=z.
$$

[T] Take $b$ as the anchor and identity command, $t$ as the activation command. Names and their embedding are identities. Use the same activation for A-6, A-7 and A-8. The objects visited are $b,t,t,\ldots$ and the backward arrows are $h,z,z,\ldots$. The first change is visible. On the tail, $1_t$ and $z$ are different at one stage but become the same after precomposition with $z$.

No object can represent the result. The candidate $b$ has no arrow to $t$, while stage one has one. The candidate $t$ has two distinct endomorphisms. Any two representatives of these endomorphisms merge on passage to a common later stage. An equivalence would then identify the two original arrows, impossible with discrete 2-cells. This verifies A-8 even though the objects stop changing after the first activation. The fact of reaching $t$ from $b$ is still visible. It is the distinction between **two arrows** that was erased.

[T] The model satisfies all thirteen conditions and even has injective names up to equivalence. Every diagonal application fixes its input. With the current object as both description and organization, any positive supply permits exact self-reproduction. The result concerns the specified strict signature. In particular no splitting of all idempotents is assumed.

## A unique anchor still leaves the internal law free {#root}

[T] Let $F:X\to X$ be **any** deterministic rule on a type with decidable equality, and let $s$ be a specified initial state. Write $m$ for the binary action and $D(x)=m(x,x)$ for self-application. There exists a strict thirteen-condition source with a unique anchor $e(s)$, an injective encoding $e$ and a common witness for A-6, A-7 and A-8, for which

$$
e(x)=(0,\operatorname{some}(x)),\qquad
m(e(x),e(x))=e(Fx),\qquad D^n e(s)=e(F^n s).
$$

[T] Use objects $(k,u)$ with $u$ either empty or carrying a value in $X$. A higher level has an arrow to every lower level. At the same level only equal objects have an arrow. A command adds its level and, for an address carrying $x$, exchanges $x$ and $Fx$ in the payload. The activation $(1,\varnothing)$ visits $(n,\operatorname{some}(s))$. No finite level covers them all. Self-application from the anchor stays at level zero and executes exactly $F$. Every fixed zero-level address is reversible.

[T] For every organization map $\sigma$ with $\sigma(Fx)=\sigma(x)$ the same trajectory is realized by certified self-production given the specified unit each time. One may take a constant map, but the switch above also has a nonconstant invariant. This is a construction **for each specified rule**. The rule is encoded in the action table. The construction proves that the axioms leave this choice open. It makes no claim that the source discovers the rule.

## When a distinction survives {#transfer}

[T] Let $p:X'\to X$ carry a record $f:X\to Y$ forward by $f\mapsto f\circ p$. Distinct records with the same target remain distinct for every target exactly when $p$ is an epimorphism. We use equality of 1-arrows here. The analogous problem modulo invertible 2-cells requires a separate test.

[T] If $p$ is epic, the identity of $X'$ is a new record exactly when $p$ has no strict inverse. Indeed, $f\circ p=1_{X'}$ gives $(p\circ f)\circ p=p$. Cancellation gives $p\circ f=1_X$. With every subsequent transfer epic, no later finite composition can merge the image of this new record with an old one. In the two-object example $z$ fails this test. Its identity is new for one transfer and loses this distinction on the next.

## A calibration for the source's own rule {#pilot}

[T] Write $x\succeq y$ when there is an arrow $x\to y$. Think of each $y$ as a question asked of the present. In the [preorder models with two 2-cells](./first-event#stages), A-8 gives a sequence $c_n=A^n a$ with $c_{n+1}\succeq c_n$ whose combined support is not that of any single object. It follows that $c_i\succeq c_j$ exactly when $j\le i$. No external register is needed to define the test. Whether the source can carry it out is a separate matter.

[P] How can we transfer that result to **self-production**? Work with this nonprincipal chain, or prove its nonprincipality separately. Represent a valid preparation by $a$. Require the representation to take each certified successor to an application of $D$ on the same ordered space. Put $d_n=D^n a$. Assume

$$
Da\succeq a,\qquad
A,D\ \text{monotone},\qquad DAx\succeq ADx,\quad ADx\succeq DAx .
$$

The last two comparisons mean that exchanging the order of the two operations preserves the answers to every support question. This is a law of the operations on the specified space. A few observations cannot certify it on an unbounded space.

[T] **Finite witnesses for equal support.** The two sequences can answer yes to exactly the same collection of questions over their lifetimes if and only if there are finite $p,q$ such that

$$
d_p\succeq c_1,\qquad c_q\succeq d_1.
$$

[T] Necessity follows by testing $c_1$ and $d_1$. Conversely, slide the successful $p$-step trial past one activation and repeat. A block of $p$ calls advances by at least one reference stage. Moving the upper comparison past successive activations gives a bound of $q$ stages per call. Induction gives

$$
d_{pn}\succeq c_n,\qquad c_{nq}\succeq d_n,\qquad
\boxed{d_i\succeq d_j\ \Longleftrightarrow\ j\le i}.
$$

[T] For the last equivalence, suppose an earlier state supports a later one. Monotonicity of $D$ propagates this return comparison along the entire tail. Every later question can then be answered at some point of a finite prefix. Its last state supports the whole sequence, hence the whole reference support. This contradicts nonprincipality. Thus on **every** call a new question first has a positive answer, and keeps it at all later stages. The indices count compositions in the proof. The question itself is about the state.

[T] Both controls matter. A constant update to the top of the integer model commutes with activation and passes every lower trial. It violates the finite upper test and stops changing immediately after the jump. For any chosen $k>0$, the autonomous rule $x\mapsto\min(x+1,k)$ agrees with the successor through the first $k$ calls starting at zero. It fails commutation at the cap. This self-application is realizable in a thirteen-condition source even with every fixed command reversible. The cap belongs to the example, never to the proof of the bound.

## How much symmetry is compatible with motion? {#symmetry}

[T] There is an algebraic way to obtain the comparison law. Let $m(x,y)$ be the action of address $x$ on $y$ and $D x=m(x,x)$. Suppose $m$ is monotone in both inputs and the selected activation preserves the operation,

$$
A(m(x,y))=m(Ax,Ay).
$$

[T] Setting $y=x$ gives $AD=DA$. With $Da\succeq a$ this gives the compatibility needed for the two trials. Extending the same symmetry to every command can destroy motion. Write $L_x(y)=m(x,y)$. If $L_x$ preserves the operation, substituting $x$ as its first argument gives

$$
L_x(L_x y)=L_{Dx}(L_x y).
$$

[T] If every state is an output of $L_x$, then $L_x=L_{Dx}$. If different addresses implement different functions, $Dx=x$. When every command meets these conditions, the entire diagonal is fixed. When just the designated activation meets them and has an internal address, it fixes that address. Consequently the address cannot lie on its own strictly growing reference orbit.

[T] The [integer source](./first-event#pair) at offset one realizes the distinction. Its top address shifts finite levels by one, fixes the endpoints, is surjective and preserves the operation. The address zero fails the displayed identity at input zero. The two sides give one and two. Thus the selected symmetry and a moving diagonal coexist.

[T] The [selection criterion](./selective-symmetry#intrinsic) recovers the unit step from the bare operation in this family. Even perfect agreement on the diagonal can hide a failure on two different inputs.

## Can the next call be paid for? {#supply}

[P] Consider a closed account of interchangeable units. State $x$ needs $c(x)$ units **before** it can use the certified input. A successful call returns $r(x)$ units. If the account falls short there is no successor. Assume a funded call is executed whenever requested. This supplies neither a clock nor a cause of the request.

[T] The least initial stock for $n$ consecutive calls obeys

$$
B_0(x)=0,\qquad B_{n+1}(x)=c(x)+\max(0,B_n(Dx)-r(x)).
$$

[T] A stock $B$ covers every finite prefix exactly when the initial pair $(x,B)$ belongs to some set of pairs closed under payment. Every member must afford the next debit and the updated pair must belong to the same set. This condition can be checked locally on a proposed invariant. Conversely, the pairs supporting every prefix themselves form such a set.

[T] When cost and return depend only on preserved organization, both are constant on the lineage. Then

$$
B_{n+1}=c+n\max(0,c-r),\qquad
(\forall n,\ B_n\le B)\ \Longleftrightarrow\ B\ge c\ \land\ r\ge c.
$$

[T] Combine this with the transfer theorem. Under its hypotheses **every requested finite prefix succeeds, preserves organization and records its stage** exactly under those two inequalities. In the integer model with self-application $i\mapsto i+1$, both comparison witnesses are one. A unit debit with no return gives exactly $B$ calls. With one unit returned, a single initial unit suffices for arbitrarily many. The same update supports both experiments. The return law is additional physics. This account neither identifies the units with energy nor derives their renewal from the certificate.

## Which act took place? {#event}

[T] Fix an initial state, a marked event on actual transitions and a readout. Let $H_0$ collect current readings after histories without the event, $H_1$ those after histories containing it. Include the empty history. A decoder of the event from the current reading requires $H_0\cap H_1=\varnothing$. If membership in $H_1$ is decidable, disjointness suffices. Equivalently, a correct decoder starts false and on each reachable transition returns the logical OR of its previous value and the mark.

[T] At an overlap any correct extension needs at least two distinct memory values over that reading. [One additional bit](./waiting#record) suffices and leaves the allowed replies unchanged. The observation may even give the entire state. In the integer machine, at zero, requesting self-application and requesting the next address both yield one. Recovering the stage does not tell us which command occurred.

Use two counts, the number of events and the number of different future responses still available. A two-state cycle supplies arbitrarily many events with at most two distinct predictive states. Continued activity alone gives no lower bound growing with the event count.

## Where the derivation ends {#boundary}

[P] A persistent distinction can now be traced to a specific transfer law, and indefinite capacity to a closed resource balance. The strict interface permits erasure, a stationary diagonal and exhaustion. A claim about the first physical occurrence would still have to explain why the relevant activation is realized by the source, why its resources recur, and why a further execution takes place. Assuming an endless sequence of requests would put that conclusion in the premises.

[Discriminating experiments](../../reference/falsifiability#retention) · [Proofs and checks](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#retention)
