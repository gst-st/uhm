---
title: When does a lasting difference leave more descendants?
description: A population can generate the very contacts that favor memory. Two controlled interventions predict which lineages prevail and in what proportions.
---

Change a command once. Leave all subsequent signals alone. Will the difference still affect what happens a thousand steps later? And why should an interaction that preserves this influence leave more copies?

**The participants can create the conditions of their own selection.** A lineage that keeps two responses distinct can renew both recipients. As a partner, that same lineage can prevent other lineages from using one response for both. Its descendants then supply more of those encounters. No birth rule asks how good a memory is.

## Change only the command {#intervention}

[T] Use the [local dynamics and closed return path](./reciprocal-contact#route). A stage is a position on the executed ray. Commands and signals are ordered. The response $m(i,j)$ is monotone in both, obeys $m(i,i)=i+1$ and retains $m(i,j)\ge j$. Write $U_m(i,j,t)$ for the command after $t$ returns.

$$
U_m(i,j,0)=i,\qquad U_m(i,j,t+1)=m(U_m(i,j,t),j+t).
$$

[T] Begin at age $s$. Prepare both commands $s,s+1$. Give them the **same signal** $s+b$, once with each choice $b\in\{0,1\}$. Each choice of signal defines an orientation. Call the two outputs within one orientation the offers. One follows its own renewal exactly. The other either follows its own renewal too or merges with the first. After a merger, identical future inputs keep them together.

[T] Write $S_m(s,t)$ when at least one of the two choices still distinguishes the commands at step $t$. Persistence means this holds at **every** finite horizon. Loss means there is a finite step where both choices have merged. A difference between two signals would not establish a causal effect of the command.

**[T] The [two-probe theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCausalHorizon.lean).** A surviving distinction at step $t$ is equivalent to the following family of predictions. For every $s\le i<j$ and depth $v$ with $j+v\le s+t+1$, the commands $i,j$ differ at that depth on at least one common signal chosen from $i,j$. The surviving one-step offset can be shifted along the ray and extended to larger gaps by monotonicity. The starting pair gives the converse.

[T] Thus persistence separates every pair of commands on the tail at every depth. The probe may depend on the pair. This gives no guarantee of an unlimited number of simultaneous readings on one fixed signal. If the feedback response settles and has [no final loss of tracking](./renewal-feedback#last-loss), persistence from zero is equivalent to the settled response depending on the command anywhere.

## How a contact produces a copy {#birth}

[T] Each partner supplies its own law $q$. A fresh copy of the offer $x$ and a recipient at $y$ interact in both directions. One child is counted at that address if both products realize their addressed successors.

$$
J_q(x,y)\iff q(x,y)=y+1\ \land\ q(y,x)=x+1 .
$$

[T] At generation $t$ the recipient addresses are $s+t$ and $s+t+1$. Each receives its corresponding offer. A parent gets 2 children with this partner if the offers are still different. If they have merged, the parent gets 1 plus a second only when the partner accepts the unequal neighboring pair. This calculation [reduces to production calls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCausalContact.lean) in the constructed Actica and Autogeny realizations. Copying the parent's law and signal choice to each successful address is a separate inheritance assumption.

[T] Let $M_t$ be the number of partners, counting copies. Let $D_t$ of them refuse the unequal pair. A merged orientation produces $B_t=2M_t-D_t$ children per parent. An intact orientation produces $B_t+D_t$. The same partners meet all parents, each on its own provisioned copies. Neither expression is used to decide a birth.

## Which interactions prevail? {#selection}

[T] Seed each law with one founder of each orientation. Sum the two inherited lines to get its population $X_m(t)$. Say $r$ prevails over $q$ if for every positive integer $k$, eventually $X_r(t)>kX_q(t)$ at all later times. Both populations may keep growing.

**[T] Common external environment.** With a nonempty finite supply each round, [unbounded advantage](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCausalSelection.lean) requires and suffices that $r$ persists, $q$ suffers a loss, and

$$
\sum_{t\ge 0}\frac{D_t}{B_t}=\infty .
$$

[T] More precisely, Lean uses the [integer block criterion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/InquiryStream.lean). From every starting time there must be a finite block whose sum is at least one half. All denominators are cleared. The reason is that an intact orientation gains a factor $1+D_t/B_t$ over a merged one. A finite head start cannot create unbounded advantage once both have merged.

**[T] Closed population.** Start with $n$ entries, allowing repetitions. Every copy meets every copy in the current population as a partner, including its own lineage. The offspring become the entire next population. There is no external sequence of partner types. The [classification](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCausalPool.lean) now has only two conditions.

$$
r\succ q\quad\Longleftrightarrow\quad
(\forall t,\ S_r(s,t))\ \land\ (\exists u,\ \neg S_q(s,u)).
$$

[T] Why did the third condition disappear? If a difference survives one more step, [the neighboring contact test](./reciprocal-contact#contact) forces that law to reject the unequal pair now. One of its orientations has filled every address so far. Call that count $H_t$. No orientation can have more. Hence $D_t\ge H_t$ and $M_t\le 2nH_t$. This gives $B_t+D_t\le4nD_t$ in every round. The carriers of the difference themselves keep the encounters that matter from becoming too rare.

[T] This mechanism admits a finite test. Suppose $q$ has lost the distinction by generation $t$ and $r$ still preserves it at generation $t+u$. Then

$$
\frac{X_q(t+u)}{X_r(t+u)}\le 2\left(1-\frac{1}{4n}\right)^u .
$$

[T] The merged lineage gets at most $1-1/(4n)$ of the full growth factor at each step. It could start the window with two full lines, while the competitor has at least one. For two founding laws the ratio after six generations is at most $2(7/8)^6<1$. The bound holds even if the competitor loses its distinction at the very next step.

[T] Closure here concerns the composition of the population. Fresh trials, a common age, equal exposure, independent provision and faithful inheritance still have to be justified for an application. This model does not derive a closed energy budget, mutation or the first arrival of a persistent interaction from the primary axioms.

The [imperfect transmission experiment](./causal-inheritance#threshold) lets offspring change their responses. It separates the need to transmit a difference, the need for accessible contacts and the supply of new carriers.

## A finite prediction and its limit {#forecast}

[T] Suppose a certified deterministic context has at most $N$ modes. The mode at the signal stage and the signed input gap must determine whether the response follows the command's own renewal. This requirement concerns the entire law. A fit to the observed prefix cannot certify it. A repeated mode makes the remaining tracking tests repeat at a fixed gap. The two probes at depth $N$ therefore decide persistence.

[T] If at least one resident persists, a [sharper result](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCausalShares.lean) gives the relative abundance of each finite-mode law. Let $d_m$ count the orientations still distinct at their certified horizon. Lean bounds the residual in integer arithmetic. For every positive $k$, eventually

$$
d_mH_t\le X_m(t),\qquad k\bigl(X_m(t)-d_mH_t\bigr)<H_t .
$$

[T] In a finite catalogue with certified modes and at least one persistent entry, limiting shares are proportional to $d_m$ per entry. Two surviving orientations against one give a limiting ratio of two to one. Multiplicity at founding matters. Loss of relative share need not mean physical extinction.

[T] The horizon is sharp. Let $m_\infty$ advance the signal once, with one additional step when the command is older. In $m_K$ allow that additional step only at signals below $K$. Starting at zero, the two laws agree for every command on all signals below $K$. The finite law has a certificate with $K+1$ modes. It passes the test at $K$ and fails at $K+1$. No fixed finite horizon settles the question for unrestricted laws.

## Two ways to challenge the mechanism {#controls}

[T] **Can a forgetful environment select for persistence?** Yes. The [alternating partner](./reciprocal-contact#controls) loses all command distinctions in three returns and immediately rejects every pair of adjacent stages. Even a stream consisting entirely of this partner selects persistence. A partner that only renews its signal accepts every pair, removing the advantage.

[T] **Is one refusal per generation enough?** Even two can fail. Keep two alternating partners and add $(t+1)(t+3)-1$ permissive ones. The [exact cumulative multiplier](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCausalControls.lean) of an intact orientation against the merged reference over $n$ rounds is $2(n+1)/(n+2)$. It stays below two forever.

Measure births per initial participant and per encounter separately. Doubling the number of contacts while halving the yield per contact preserves total births. Only a record of both factors reveals which intervention changed the result.

## Reproducible trial {#trial}

[T] In the closed model start $m_\infty$ and the signal-only rule with equal stocks at stage zero. The first law's share is 50% at founding, 50% after one round, 53.85% after two and 70.58% after five. These are exact integer counts reported as rounded shares. They describe the model.

[P] Fix the starting age, partner access, provision and mode certificates before observing descendants. Record raw offers and both partner products. Withhold later ages. Predict the contact counts and population shares. Replace the pool with permissive partners and repeat with diluted restrictive contacts. An advantage under completely permissive contact would expose an unaccounted path to reproduction.

[Lean execution](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/CausalPoolSweep.lean) compares production calls to the compressed counts. [Independent finite controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_causal_pool.py) exercise mixed populations, delays and horizon limits. [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/CausalPool.vr) separately checks the persistence of a merger, the aggregation bound and propagation of an upper bound after loss. The full selection and limiting-share theorems are Lean proofs.
