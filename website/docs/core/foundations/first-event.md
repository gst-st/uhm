---
title: Can the source stay still?
description: A test that distinguishes an available action from a change of the source, and a first reading from a first change.
---

A machine can print a different result on every request. Disconnect the operator. What makes the machine take even one step? A description of what **would** happen under each request leaves two questions open. Which request does the source issue to itself? What makes the request occur at all?

## What counts as an event? {#event}

[P] Let $m(b,x)$ be the result of applying the action named by $b$ to state $x$. As in the [feedback experiment](./autonomous-interaction#address), consider a closed step $D(x)=m(x,x)$. This identifies an address, an operand and a rule for their interaction. It supplies neither a clock nor an occurrence. Here motion means a change of state. No spatial coordinate is assumed.

[T] A-6 rules out a source where *every* operation fixes every input. It requires an activation $A$ and an input $x$ for which the realized operations $\rho(Ax)$ and $\rho(x)$ are inequivalent. **A source that stays still under every self-application is allowed.** Even a common witness for A-6, A-7 and A-8 and a certificate of self-reproduction allow it.

## Two sources that agree away from self-contact {#pair}

[T] Take the ordered integers with a lower and an upper endpoint. An arrow goes from a greater level to a lesser one, including equality. A finite address $b$ advances a finite input $x$ by one if $x<b$ and otherwise leaves it alone. The top address advances every finite input, the bottom address does nothing. All operations fix the endpoints. The physical test associated with $b$ asks whether this command would leave the input unchanged.

[P] Use the zero level as the anchor and the top operation as $A$. A naming map fixes the endpoints, sends finite levels to finite levels and commutes with $A$. On the integers this forces $p(i+1)=p(i)+1$, hence $p(i)=i+k$ in both directions. The free parameter is the name of zero. For finite arguments,

$$
m_k(b,x)=x+\mathbf{1}_{x<b+k},\qquad
D_k^n(x)=x+n\mathbf{1}_{k>0}.
$$

[T] At $k=0$ and $k=1$ the two conditions differ exactly at $x=b$. Any finite experiment that avoids equal arguments receives the same replies, even if it picks the next pair from the common transcript. Yet one closed law fixes every state and the other advances every finite state. A single test at the physical threshold $x+1$ separates the two replies to self-contact at $x$. Access to the naming map itself would also distinguish the sources. The conclusion concerns only the specified experimental access.

[T] The construction realizes the strict two-category signature `SatAll13Act` with two 2-cells on each arrow. Distinct addresses implement distinct functions. Both arguments respect the order. The top operation visits $0,1,2,\ldots$ in both models. Its stages reach all finite levels and the bottom, but no single object has just that reach. Closure of the operator family under arbitrary composition is **not** assumed. In particular two successive top commands advance by two, beyond the effect of any single command here.

## What self-production commits us to {#production}

[T] In the Autogeny model the description of $x$ is $x$. For one unit of supplied resource production evaluates that description on $x$. Zero resource gives no output. Organization distinguishes the two endpoints and the interior. An independent readout retains the exact level. Both laws preserve organization and satisfy `SelfReproCert`. The stricter `AutopoiemaBirthCriterion` requires a blank carrier to become occupied. That condition already entails a change. Appealing to it as the cause of the first change would assume part of the conclusion.

[T] Now allow only finite expressions built from a single seed $s$ using $m$, with no external constants. Two states are equivalent when every declared reading agrees after every finite word of commands. Require this equivalence to allow substitution also in the **address** slot. Stability in the operand follows from the definition. With $G(s)$ the set generated this way,

$$
D(s)\sim s\quad\Longleftrightarrow\quad
\forall y\in G(s),\ y\sim s .
$$

[T] Induct on the expression tree. If both children are equivalent to $s$, their result is equivalent to $m(s,s)$, hence to $s$. Conversely the first self-product is itself generated. Thus a visible A-6 pair inside $G(s)$ forces a first distinction if equivalence implies equivalence of realized operations. **Both** endpoints must be accessible. An externally available program cannot silently enter the tree.

## From possible actions to an ordered sequence {#stages}

[T] The [two-object example](./retention#absorber) shows why the restriction in the next argument matters. The same activation can witness A-6 at the anchor and A-8 while its object orbit stabilizes after a single change.

[T] Write $u\succeq v$ when there is an arrow $u\to v$. For the preorder models with the specified two 2-cells, A-8 for the chosen activation and anchor says precisely that the set of targets reachable from some stage $A^n e$ is not the set reachable from any one object. In the reverse implication of this equivalence the comparison maps retain each 2-cell label, using a common later stage. We make no such reduction for an arbitrary two-category.

[T] The co-step $Ae\succeq e$ propagates forward. If any earlier stage reached a later one, applying $A$ repeatedly would fold every subsequent stage back into a finite prefix. The last stage of the prefix would have the entire reach, contradicting A-8.

[P] Use **the same** $A$ for A-7 and A-8. The two existential statements alone do not guarantee this choice. Work with a skeletal source, so equivalent objects are equal. Require equality of the codes of two stages to imply reachability from the first stage to the second. Put $a=\iota(A)$ and $c_i=\iota(\rho(A^i e))$. By A-4 and A-7,

$$
m(a,c_i)=c_{i+1},\qquad c_i\ne c_j\quad(i<j).
$$

[T] If the action ever encounters its own name, $c_i=a$, then $D(a)=c_{i+1}\ne a$. The sequence is a sequence of possible evaluations. It need not have been executed, and $a$ need not be the initial state of the world.

## When rest is impossible and when it is forced {#height}

[P] Suppose $a\succeq c_0$ and $c_{i+1}\succeq c_i$. The latter concerns the **codes** and needs checking separately. A fixed address acts monotonically by A-4. If $a\succeq D(a)$, induction gives

$$
a\succeq D(a)=m(a,a)\succeq m(a,c_i)=c_{i+1}.
$$

[T] **One stage outside the reach of the name rules out rest.** There is a finite test when the interval from $c_0$ to $a$ admits a natural rank $r$ strictly increasing on distinct comparable points. Put $H=r(a)$. Stage $c_{H+1}$ must escape. Otherwise all preceding stages would fit in this interval with $H+1$ strict increases. This excludes even a downward step. The rank bounds chain length and allows infinitely many incomparable alternatives. The depth assigned to predicates in Actica does not supply this rank by itself.

[T] For sustained motion suppose each interval above $c_0$ with a given roof has such a rank. Assume $a$ and $D(a)$ are comparable, $D$ preserves order, and $D(u)\succeq m(a,u)$ for $u\succeq a$. Then the states $d_i=D^i(a)$ rise and $d_i\succeq c_i$. If $d_i\succeq d_j$ for any $j>i$, then $d_i\succeq d_{i+1}\succeq m(a,d_i)$. The same induction traps the entire chain below $d_i$, which its local rank forbids.

[T] **Rest can itself be necessary.** Suppose instead that $a$ is both the greatest element of a partial order and the least upper bound of the codes. Then $D(a)$ bounds every successor by monotonicity. It bounds the initial code through $c_1$. Hence $D(a)\succeq a$, while greatness gives the opposite inequality. Thus $D(a)=a$. The top command of the integer example realizes this case. The least upper bound property matters. A greatest element alone gives only $a\succeq D(a)$.

## Does a program implement its own repetition? {#double}

[T] There is another test which needs no order on the codes. Compare the result of applying the self-product of $a$ to $c_0$ with two consecutive applications of $a$. If they agree, then $D(a)\ne a$, since otherwise the first two replies $c_1,c_2$ would agree. More generally the following two laws are equivalent on the indicated arguments.

$$
\begin{aligned}
&\forall n,i\quad m(d_{n+1},c_i)=m(d_n,m(d_n,c_i))\\
&\qquad\Longleftrightarrow\quad
\forall n,i\quad m(d_n,c_i)=c_{i+2^n}.
\end{aligned}
$$

[T] The first application advances one stage. Induction doubles the advance. Substitution proves the converse. One fixed input $c_0$ now distinguishes all the names through their outputs, provided these codes can be read. The count concerns represented actions. Their physical duration and energy cost remain unspecified.

[T] The two routes to motion are distinct. On pairs of depth and label, let an address add its depth to the operand and update the label by any table with an idle row. Greater depths reach everything below, and at equal depths an object reaches only itself. Every depth-one address moves forever under self-application. For labels $0,1,2$ let row $1$ send $0,1,2$ respectively to $2,0,2$, leaving the other rows idle. At address $(1,1)$ and input $(0,0)$ the two tests return $(2,0)$ and $(2,2)$. Motion persists despite failure of doubling on the labels. Conversely, with a single label the law holds, yet the zero-depth seed stays fixed. Which state was prepared matters.

## What makes an allowed step inevitable? {#occurrence}

[P] Let $R(x,y)$ describe all allowed next states of the **complete** source. Count successive opportunities, without assigning durations. At a dead end repeat the final state to keep a record. At any other state the record must follow an allowed edge. Call these records complete and require at least one from $x$. A timer, resource balance or limit on waiting must be part of the state if it can affect later choices.

[T] Every complete history from $x$ contains a change exactly when

$
(\exists y\ R(x,y))\ \land\ \neg R(x,x).
$

At a dead end or with a self-loop the constant history is complete. Otherwise every history changes on the first opportunity. This allows nondeterministic alternatives and uses no probability measure. A requirement to eventually take a particular enabled edge would restrict the histories further.

[T] With $y=D(x)$ as the only successor the test reduces to $D(x)\ne x$. Keep the very same operation and also allow $y=x$. For any finite $N$ a history can agree with permanent rest through $N$ and then execute $D$ forever. Thus **no finite silent record** can distinguish permanent rest from all such delays. A law selecting which transitions occur carries physical content beyond a table of potential actions.

## Can there be a first moment? {#time}

[T] For a fixed deterministic step, if the complete initial state survives one step unchanged, it survives every finite repetition. On a history with a predecessor at every integer time, any changed step must have a changed predecessor. On the moving integer branch the test “does threshold $b$ leave the input alone?” switches exactly on arrival at $b$. The signal has a first change. The history has none.

[T] For a homogeneous flow $\Phi_{s+t}=\Phi_t\circ\Phi_s$, $\Phi_0=\mathrm{id}$, suppose every positive duration can be made up of finitely many copies of a shorter duration. There is no least duration at which the full state differs from its start. If the shorter step fixed the start, the whole duration would fix it. If subdivisions can be made arbitrarily fine, any initial interval of exact rest forces permanent rest. No continuity or reversibility is needed. On nonnegative rational durations the translation $x\mapsto x+t$ moves zero arbitrarily early, while the reading $\mathbf{1}_{x<1}$ first changes at one.

[P] The unresolved physical input is a rule that selects a realized history, its preparation and which distinctions can be registered. Counting possible evaluations supplies none of these. The deterministic argument about rest also cannot be applied to an incomplete state, a randomly timed transition or an externally varying law without further assumptions.

[What rules out waiting forever?](./waiting#deadline) When the state changes but the instrument remains silent, the first signal depends on hidden return paths and chain height.

[Was there a first event?](./past-and-work#past) A finite autonomous rule lets us test the past of a particular present state without selecting a time origin.

[Experimental tests](../../reference/falsifiability#first-event) · [Proofs and scope](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#first-event)
