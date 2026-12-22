---
title: How can a copier make another copier?
description: One symmetric contact, the first correlations it creates and an experiment in which descendants reproduce an active network after the parent is removed.
---

Put two switches on an empty board. Each can copy a message from another wire. Can they put one another to work on a second board? Remove the first board, send a previously unseen message through the second and give it a third, empty board. This separates a stored record from the ability to repeat the operation.

## A direction without a preferred side {#contact}

[P] Take all binary configurations on $n$ sites. One deterministic update preserves the number of marks and commutes with **every** permutation of sites. The sites have no prescribed order or neighbourhood within this contact.

[T] There are at most two updates. One leaves everything alone. The other complements all bits exactly when half the positions are marked. Reversibility follows.

$$
H_n(q)=
\begin{cases}
\overline q,& 2\lvert q\rvert=n,\\
q,& 2\lvert q\rvert\ne n.
\end{cases}
$$

Swap two occupied sites. The input stays fixed, so their outputs must agree. The same holds for vacancies. Conservation then permits only the original configuration or its complement at equal counts. Every two configurations of equal weight are related by a permutation, forcing the same decision across the layer. At odd width only identity remains. At width two the alternative is a wire exchange. The first [branching](./copying-and-renewal#collision) contact with this symmetry has width four.

Group the sites in pairs. Follow $H_4$ by the same internal exchange on both pairs. The combined operation commutes with exchanging the two pairs.

| State of the pairs | Result |
|---|---|
| Both mixed | Both stay put |
| Both uniform | The pairs exchange places |
| One uniform, one mixed | The uniform pair stays put. The mixed pair reverses |

[T] Exactly one pair changes if and only if their internal equality tests disagree. For example, the same contact takes $(00,01)$ to $(00,10)$ and $(01,00)$ to $(10,00)$. The direction is a property of this encounter. Both equality tests survive the update. Repeating it on the same partners cannot create the role difference from equal roles. Choosing a pairing is additional structure.

## The first correlations {#moments}

[P] Use $H_4$ in the original site order. Prepare four independent bits with positive integer weights $a_i,b_i$ for one and zero. This covers every rational probability strictly between zero and one. Use signs $s_i=2q_i-1$, means $m_i$ and primes for outputs.

[T] Every pair product survives pointwise. Yet the difference of two means is multiplied by the product of the other two means.

$$
s'_i s'_j=s_i s_j,\qquad
m'_i-m'_j=m_k m_l(m_i-m_j),\qquad
\{i,j,k,l\}=\{1,2,3,4\}.
$$

If the first two bits differ, their difference reverses sign exactly when the remaining bits differ. If the first two agree the difference is zero. Independence factors the expectation. Thus every nonzero gap shrinks strictly. With $D(m)=\sum_{i<j}(m_i-m_j)^2$, conservation of the sum of the means gives the following exact balance.

$$
8\sum_{i<j}\operatorname{Cov}(s'_i,s'_j)=D(m')-D(m).
$$

[T] Output independence, stationarity of the input law and equality of all four odds $a_i/b_i$ are equivalent here. Otherwise the covariance sum is **strictly negative**. Individual pairs can have either sign. If all odds agree, the weight depends only on the number of marks and every conservative permutation preserves the law. A second application of the same contact undoes the first. Iterating the contraction formula would reuse independence after it has been lost.

An independent check reads eight output weights. Write $W_S$ for the weight with marks exactly on $S$. Check the three equalities below. Independence requires all three for any table. For this input family they are sufficient. Each may be the only one to fail. Outside this family, doubling the weight of 1111 in an otherwise uniform table evades all three checks.

$$
W_{\varnothing}\,W_{\{1,j\}}=W_{\{1\}}\,W_{\{j\}},\qquad j=2,3,4.
$$

## When does a state reproduce its action? {#operator}

Write $T_x(y)$ for the result when carrier $x$ acts on carrier $y$. Test the result on every further operand. This permits different physical states to have the same action.

[P] Suppose every $T_x$ is injective and the response of a product is the composition of the responses.

$$
T_{T_x(y)}=T_x\circ T_y
\quad\Longrightarrow\quad
\big(T_{T_x(e)}=T_x\ \Longleftrightarrow\ T_e=\mathrm{id}\big).
$$

[T] Cancel the common outer action. A substrate that reproduces even one operator reproduces all of them. If one $T_x$ is surjective, take a preimage of $x$ to obtain such a substrate. This proves existence. Finding or supplying a physical instance is a separate task.

For a concrete contact give each carrier two opposite rails and its own reference bit. Their order relative to the reference encodes one bit. Feed the first rail of the source, both rails of the receiver and the source reference to $H_4$. Exchange the first and last exits. The source returns intact. The receiver retains its reference and adds the source bit modulo two. On this sector the composition law follows. A passive receiver works even when its reference differs from the source's.

The thirteen Actica conditions allow this behaviour and alternatives. Take three states labelled 0, 1, 2 acting respectively by identity, the exchange of 0 and 1, and the exchange of 1 and 2. The actions are distinct and reversible. Reproducing identity would force the substrate to be 0, but operator 2 leaves 0 unchanged. This source fails composition and has no common substrate.

## A switch that can build another switch {#switch}

[P] The test now requires copying an **unrelated** message. Fix the connections before seeing the data. Use a physical data bit $x$, a control bit $p$, a receiving pair $(y,\neg y)$ and three scratch positions. Compare the first two bits to a common reference $r$. Make the following contacts, with all seven positions accounted for.

$$
\begin{aligned}
(a,b,c,d)&=H_4(x,p,r,r),\\
(e,u,v,f)&=H_4(c,y,\neg y,r),\\
(x',p',g,h)&=H_4(a,b,f,d).
\end{aligned}
$$

[T] The first contact brings the conjunction of the two deviations to the third wire. The second transfers it. The last undoes the first.

$$
(x',p',g,h,e)=(x,p,r,r,r),\qquad
(u,v)=(z,\neg z),\qquad z=y\oplus((x\oplus r)\land(p\oplus r)).
$$

Thus an enabled switch copies either message into a blank, and an inactive switch leaves the target alone. Among the eight initial scratch patterns, only $(r,r,r)$ implements this truth table for all inputs on this wiring. Three identical ticks of a fixed circuit suffice. Each tick advances three frames around a ring, applying the outer, inner and outer contacts at their respective locations. Empty companion frames return empty. With arbitrary companions the output is unchanged and six ticks restore every bit.

The external message can itself be the setting of a different switch. Let $p_i$ now denote the logical setting at site $i$. Wire the switch at $f(i)\ne i$ to enable the transfer of $p_i$ to the corresponding site on the next board. There is no need to fan out the original signal for simultaneous use. Visit every site once in any order. Each visit returns the source and the workspace. For an initial target $q$ the exact rule is

$$
B(p,q)_i=q_i\oplus(p_i\land p_{f(i)}).
$$

## A criterion for detached descendants {#descent}

[T] Start every generation with an empty board. Remove the parent and use the actual receiving wires as the sole controls. Define $p^{(0)}=p$. Following one chain of dependencies gives

$$
p^{(t+1)}=B(p^{(t)},0),\qquad
p_i^{(t)}=\bigwedge_{k=0}^{t}p_{f^k(i)}.
$$

All generations retain the entire response exactly when each active site has an active enabler. The first missing enabler at distance $d$ predicts the first failure in generation $d$. The sites that survive indefinitely form the largest subset closed under following the enabling links. On a finite board these paths lead to cycles. Two distinct switches suffice by enabling one another. A lone active site cannot persist in this layout.

This is a falsifiable distinction. A preloaded receiver can counterfeit success precisely when $q_i=p_i\land\neg p_{f(i)}$ everywhere. Run a blank-parent control on the same stock. During the contact the pair of boards is reversible. Along the line of descendants the parents have been removed.

For $n$ inputs and $m$ outputs provide two mutually enabling switches at each possible link. Their settings can encode **any** Boolean matrix $A$. Each output accumulates the enabled input bits modulo two. Both copies of a switch can be tested separately. For either copy the transmitted function is

$$
z_j=\bigoplus_{i=1}^n (A_{ij}\land x_i).
$$

[T] Behaviour on both channels is preserved across all generations if and only if the two settings agree at every link. A single input pulse reads an entire row. Removing one switch of a live link leaves the other able to pass a message in the parent. Both channels lose precisely that link in the first descendant. Every other link survives.

## The first working pair {#birth}

Fix the first two of four positions as the controls of two mutually enabling switches. Set the reference to zero. The other positions can be arbitrary. Test each control on an unrelated message and let every detached descendant repeat the test. The complete apparatus passes precisely for the prefix 11.

[T] Across one raw contact exactly one configuration enters the working set and one leaves it. They are $0011\to1100$ and its reverse. The initial pair in the first transition has no active switch. This experiment uses the same source to contact the four positions and then use the resulting material as an operator. All sixteen starting states count.

$$
\begin{aligned}
\Delta P(q_1=q_2=1)&=P(0011)-P(1100),\\
\Delta P(q_1=q_2=1)>0
&\iff \frac{a_3 a_4}{b_3 b_4}>\frac{a_1 a_2}{b_1 b_2}
\quad(P=\bigotimes_i P_i).
\end{aligned}
$$

The first line holds for every input law. The odds test needs independence. Unequal odds alone can create correlations without increasing the chance of a working pair. Choosing the two controls after observing the exit would change the question.

| Independent probabilities of a mark | Working before | Working after | Covariance of the two output bits, coded 0/1 |
|---|---|---|---|
| $(1/3,1/3,2/3,2/3)$ | $9/81$ | $24/81$ | $180/81^2$ |
| $(1/2,1/2,2/3,2/3)$ | $9/36$ | $12/36$ | $-9/36^2$ |

Both gains have the same sign while the two covariances have opposite signs. With full support a working pair already has positive probability before the contact and never reaches certainty after it. A first installation in an individual history, a change in population frequency and the maintenance of a lineage are three different observations.

## Starting with every switch off {#empty}

[P] Set the two control bits to zero with certainty. Let the two other positions carry independent bits $U,V$ with rational probabilities $u,v$ strictly between zero and one. The controls start independent, including independence from the supply. This preparation lies **outside** the positive four-input family used for the strict covariance test.

$$
H_4(0,0,U,V)=(U\land V,U\land V,U\land\neg V,V\land\neg U).
$$

[T] Both controls now carry the same random bit. When both supply sites are marked, both marks move to the controls. A lone supply mark stays where it was. The input control covariance was zero. For the resulting two bits $C_1,C_2$ the exact output law gives

$$
P(C_1=C_2=1)=uv,\qquad \operatorname{Cov}(C_1,C_2)=uv(1-uv)>0.
$$

With two independent fair supply bits, one out of the four equally weighted inputs starts an enduring link. The two supplies need no prior agreement. The preparation distinguishes sites that may carry marks from controls known to be empty. If all four positions start at zero the contact cannot move anything.

[T] Repeat this construction at every potential link of a finite matrix. For **arbitrary** supply patterns the installed links are exactly their intersection. Feed all the resulting wires, including unused supply positions, into the first scan. The receiving wires alone suffice for every later generation to implement this same matrix on new messages. The claim is deterministic given the two patterns. It makes no independence assumption between links, and offers no reason for a particular matrix to solve a given task.

Remove the parent and every channel that could still issue its commands. A descendant that acts once may have inherited a queued command. Asking it to produce a further active descendant tests transfer of the mechanism itself.

## What the construction requires {#scope}

In the Actica realization a carrier can be an operand or the address of an action. The contact address applies the four-site law. A board address runs the physical scan on the supplied receiver. Only the resulting receiver becomes the next actor. Satisfaction of all thirteen conditions is checked for this realization and for a source with no branching.

The model reproduces the **active configuration of a copying network**. It uses the same local contact for assembly and for the subsequent copying of messages. The potential connections, order of contacts, timing of removal, compatible stock and boundary between boards are specified. The [cost of fresh carriers](./copying-and-renewal#phase) still applies. The calculation does not establish that these supports assemble themselves or that physical nature selects this law. The identity update satisfies the same primitive symmetry and conservation conditions.

A separate experiment [recovers connections and tests blank renewal](./origin-of-the-medium). Retaining both boards makes their joint output the input to the next contact.

The distinction between a law of the medium and an organization reproduced in it matters in [conservative logic](https://www.cs.princeton.edu/courses/archive/fall06/cos576/papers/fredkin_toffoli82.pdf) and [cellular self-reproduction](https://fab.cba.mit.edu/classes/MAS.865/topics/self_replication/Langton.pdf). Here the observable is the full action on messages after detachment. A universal constructor would have to meet a stronger test.

[Experiments and rejection criteria](../../reference/falsifiability#loom) · [Formal proofs and independent checks](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#origin-of-the-copier)
