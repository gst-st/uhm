---
title: What survives an act?
description: A two-object counterexample to growth from A-8 alone, a transfer test for persistent distinctions and an exact condition for continued production.
---

A switch changes position twice. The switch, its controller and the available supply are now exactly as they were at the start. Did anything happen? Someone who watched can say yes. Someone arriving now needs evidence that survived both operations. Where could that evidence reside?

**Three questions have different answers.** Does reproduction preserve the organization of the source? Can the present reveal a particular past act? Can the source keep producing new distinctions under its own rule?

[T] The strict conditions admit **any specified deterministic update on an equality-decidable carrier** under self-application, even at a unique anchor. A separate [transport law](#pilot) links that update to the growing activation and gives an internal test for each completed stage.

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

[T] Let $p:X'\to X$ carry a record $f:X\to Y$ forward to $f\circ p$. Distinct records with the same target remain distinct for every target exactly when $p$ is an epimorphism. We use equality of 1-arrows here. The analogous problem modulo invertible 2-cells requires a separate test.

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
