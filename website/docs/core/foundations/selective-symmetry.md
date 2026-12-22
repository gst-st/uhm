---
title: Which actions preserve the rule?
description: A test of self-application, an intrinsic classification of shifts and an obstruction to a symmetric choice of successor.
---

Move a threshold and a signal up by one. Will the same gate open? If the threshold is built by a device from its own address, moving the address need not move its threshold by one. The discrepancy can be invisible in every test where the device acts on itself.

## What is transported? {#names}

[T] For address $x$ and input $y$, write $m(x,y)$ for the result, $L_x=m(x,-)$ for the command and $D(x)=m(x,x)$ for self-application. Let $A$ be the activation under test. A-7 in [Actica](./first-event#pair) compares the transported **name** with the name after activation, up to equivalence. In the strict models below the naming and embedding maps are identities. This makes A-7 automatic for the designated command. Compare two further laws.

$$
\underbrace{A(m(x,y))=m(Ax,Ay)}_{\text{I}}
\quad\Longrightarrow\quad
\underbrace{A(Dx)=D(Ax)}_{\text{II}} .
$$

[T] Set $y=x$. The converse fails. Even II needs a reason beyond A-7. Requiring I for *all* commands can [freeze the diagonal](./retention#symmetry). Which ones pass, and can we find them from the response alone?

## An independent test {#test}

[T] Specify possible replies $R(x,y)$ containing $m(x,y)$. Suppose $A R(x,y)\subseteq R(Ax,Ay)$. A reading $t(y,z)$ distinguishes legal replies at each input and satisfies $t(Ay,Az)=t(y,z)$. Then I is equivalent to

$$
t(Ay,m(Ax,Ay))=t(y,m(x,y))\qquad(\forall x,y).
$$

[T] Both candidate outputs are legal at $(Ax,Ay)$. Their readings coincide exactly when they are equal. For injective $A$ and responses confined to $y,Ay$, the single bit $[m(x,y)=y]$ suffices. A fixed point of $A$ leaves only one distinct outcome. If a third reply is possible, two different changes can give the same bit. If $A$ merges inputs, the bit may change even when I holds.

## A family inside Actica {#family}

[T] On the integers with two endpoints, every command fixes both endpoints. The lower address acts as the identity and the upper as $A(j)=j+1$ on integers. At finite addresses use any $p:\mathbb Z\to\mathbb Z$.

$$
m(i,j)=j+\mathbf 1_{j<p(i)},\qquad
\begin{aligned}
\mathrm{I} &\iff \forall i,\quad p(i)=i+p(0),\\
\mathrm{II} &\iff \forall i,\quad (i<p(i)\iff i+1<p(i+1)).
\end{aligned}
$$

[T] For I, the unchanged bit compares the cuts $j<p(i)$ and $j+1<p(i+1)$ for every $j$. Different integer cuts have a separating input. Hence $p(i+1)=p(i)+1$ in both directions from zero. II samples only $j=i$. For any $p$, the source satisfies all thirteen strict conditions and injective naming, with a common activation for A-6 to A-8 and a nonprincipal chain from zero. The two bent examples below also have distinct command functions and are monotone in both arguments.

| $p(i)$ | $D$ on integers | I | Separating pair $(i,j)$ and outputs in order |
|---|---|---|---|
| $i+k$ | $A$ if $k>0$, identity otherwise | yes | none |
| $i+\max(0,i)$ | stays at zero, moves at one | no | $(0,0)\mapsto 1,2$ |
| $i+\max(1,i)$ | $A$ everywhere | no | $(1,2)\mapsto 3,4$ |

## Recovering the activation from the operation {#intrinsic}

[T] Forget the endpoint labels, order, origin and naming map. For **arbitrary** $p$, find all addresses $a$ for which $L_a$ is nonidentity and preserves the operation. A finite command $i$ always fails I on the upper address and input $p(i)-1$. The lower command is the identity. The upper passes exactly when $p(i)=i+k$ for constant $k$. Thus **existence of even one such command** forces the affine law and identifies the activation uniquely. Then $D$ is either this command or the identity. The unit step is determined before any origin is marked.

[T] For this affine law, among arbitrary maps preserving $m$, either injectivity or surjectivity suffices to give exactly the shifts $S_d(i)=i+d$ fixing the endpoints. They compose by addition. Marking zero leaves only the identity among these maps. There is a sharper test that allows *all* endomorphisms.

$$
D(0)\ne 0
\iff k>0
\iff
\bigl(\forall F,\ Fm=m(F,F)\ \land\ F(0)=0\ \Longrightarrow\ F=\mathrm{id}\bigr).
$$

[T] For $k>0$, $D=A$ so every endomorphism commutes with the step. Either zero maps to an integer and fixes the translation, or the whole integer chain maps to one endpoint. Each endpoint must also land at an endpoint. This gives exactly eight additional collapses. For $k\le0$ the constant zero map already refutes rigidity. At $k=0$ even clipping the integers at any ceiling $t$ and sending the upper endpoint to $t$ preserves the operation. The image is infinite. This is a classification of the indicated family, with no axiom selecting its offset.

## Evaluation and reproduction in Autogeny {#production}

[T] A typed Autogeny morphism $F:M\to N$ transports descriptions, successful evaluation, admissible inputs, successful production and organization. Hence evaluating a state's own description on that state successfully commutes with transport. But production also takes a **resource**. Let $P_M(x)$ consist of valid successors produced from $x$ with its own description by some admissible resource, preserving its organization. Then $F_S P_M(x)\subseteq P_N(F_Sx)$.

[T] Let $C,B$ supply resources $r_C(x),r_B(u)$ and actual updates $D_C,D_B$. Put $u=F_Sx$ and $q_u(r)=\operatorname{prod}_N(u,\operatorname{desc}_N(u),r)$. The exact test is

$$
F_S(D_Cx)=D_B(u)\quad\iff\quad
q_u(F_R r_C(x))=q_u(r_B(u)).
$$

[T] The two calls return the two displayed states successfully, so comparing the returns suffices. Uniqueness in $P_N(u)$ forces agreement for every certificate. Distinct resources can produce the same state. Equating their names would exclude valid transports.

[P] To apply this argument to an Actica activation, one must realize that activation by such a morphism and identify the diagonal with the selected update. Neither identification follows from A-7.

## When selection must break a symmetry {#selection}

[T] Let reversible transformations act compatibly on inputs and outputs and carry legal pairs to legal pairs. Supply a representative $b_i$ for each input orbit, an orbit index constant along each orbit, and a route $g_x b_i=x$. A legal deterministic rule $f$ respecting every transformation exists exactly when the following **family** exists.

$$
\exists (v_i)_i,\quad \forall i,\quad
v_i\in P(b_i)\ \land\ \forall h,\quad h b_i=b_i\ \Longrightarrow\ h v_i=v_i .
$$

[T] Necessity follows by taking $v_i=f(b_i)$. Conversely put $f(x)=g_xv_i$. For another route $k$, $k^{-1}g_x$ fixes $b_i$ and thus $v_i$. This proves independence of the route, including the route obtained by a further transformation. For an executable resource policy we also supply a function realizing any specified legal pair. Neither a global choice principle nor an implicit tie-breaker is needed.

[T] Take a bit $u$ encoding organization and a mark that is blank, left or right. Reflection fixes the blank and swaps the sides and the two resources. If production writes the side of its resource, both successors preserve $u$. Neither is fixed at a blank input. **Every deterministic choice breaks reflection.** If both resources erase the mark instead, the same reflection is respected even by a policy that always takes the left resource. Both examples are typed Autogeny objects.

Check self-application after relabelling both the instruction and its argument by the same permutation. Relabelling only the argument changes which instruction is being applied to itself and can manufacture an apparent asymmetry.

## From experience to action {#control}

[T] For a [recorded episode](../../consciousness/overview#episode), the input to a controller is the available reading. Intersect the safe commands over all preparations that can give it. An empty intersection rules out reliable control from that reading. A nonempty intersection can still lack an output fixed by all symmetries of the reading. The [two obstructions](../../applied/coherence-cybernetics/sensorimotor#selection) call for different experiments. A finer observation can separate preparations. A reference can distinguish otherwise interchangeable commands.

[P] These tests concern accessible distinctions and the actions they support. Identifying a report with subjective experience, selecting a particular physical source and explaining why an available action occurs remain separate questions.

[Experimental protocol](../../reference/falsifiability#selection) · [Proofs in Lean and Verum](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#selective-symmetry)
