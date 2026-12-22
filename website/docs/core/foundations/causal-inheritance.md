---
title: How a lineage remembers what a fixed signal path forgets
description: Three measurable counts determine whether a difference is inherited, matters in an encounter and changes relative growth.
---

One interaction forgets every command after three returns on a fixed signal path. Use that very same interaction at two addresses and one descendant still carries the original difference at every generation. The branch that carries it changes. No one has to know which branch to choose.

**[T] What is necessary depends on what must continue.** Keeping one difference alive, gaining an unbounded advantage over a control, and housing all descendants are three experimentally distinct demands.

The same admitted source allows changes to wiring, delivered resources or contact times without changing the action law. The outcome changes. Actica and Autogeny on their own therefore do not force population growth. The following results characterize what is required when a difference actually propagates and brings a reproductive advantage.

## What passes to the next generation? {#transmission}

[T] [Certified self-production](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSelfTrace.lean) preserves the organization read by the semantics of Autogeny. Any trait determined by that organization follows it. For a command difference we can test inheritance directly. The [local response](./reciprocal-contact#retention) is monotone in both ordered inputs and satisfies

$$
m(i,i)=i+1,\qquad m(i,j)\ge j .
$$

[T] At age $i$ a carrier has two ordered registers. Start the trial at $(i,i+1)$ and the control at $(i,i)$. Each address receives its corresponding register. A visit uses the [reciprocal test](./causal-selection#birth) with partner $q$. Address $y$ offered $x$ yields one child exactly when both renewals succeed.

$$
q(x,y)=y+1,\qquad q(y,x)=x+1 .
$$

[T] Each successful address sends the two parental registers through a common response with the same signal, chosen from the two addresses. The response and signal can differ between children and generations. [The local calculation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaTransmission.lean) leaves exactly three possibilities at the next age. The registers are both younger, both older, or distinct in the original order. Once equal they remain equal. For distinct inputs and signal $j$ the other input $k$ must satisfy $m(k,j)=k+1$ to transmit the difference. Only that one off-diagonal entry is tested.

The comparison fixes a common finite list of visits at each age for every parent in both populations. It may be empty. Each visit supplies two potential addresses and a separate pair of updates per successful address. We assume no storage outside the registers that could restore a lost command, no new founders, and no competition for a single-use input within this count. The schedule does not inspect the two runs to select their wiring.

## Three counts predict selection {#threshold}

[T] At each generation $t$ test the encounters on a single pair. Let $B_t$ count children from equal registers, $D_t$ the number of partners rejecting an unequal neighboring pair, and $A_t$ the number of children of a distinct pair whose registers still differ. Equality at either end gives the same baseline. Let $N_t$ count all trial carriers, $G_t$ those retaining the difference and $C_t$ all controls. Each starts at one. [Counting the actual offspring](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaInheritance.lean) gives

$$
G_{t+1}=A_tG_t,\qquad C_{t+1}=B_t C_t,\qquad
N_{t+1}=B_tN_t+D_tG_t .
$$

[T] A missing generation ends both populations. With visits at every step the relative gain is a product with factors $1+(D_t/B_t)(G_t/N_t)$. Thus the trial eventually exceeds every fixed multiple of the control exactly when

$$
\sum_{t\ge 0}\frac{D_t}{B_t}\,\frac{G_t}{N_t}=\infty .
$$

[T] Lean uses the [exact integer block test](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/InquiryStream.lean) with baseline $B_tN_t$ and increment $D_tG_t$. Necessarily $A_t>0$ at every step and $D_t>0$ arbitrarily late. These two requirements alone still allow a bounded ratio.

**[T] [Sharp threshold](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaTransmissionThreshold.lean).** For constant counts the complete criterion is

$$
B>0,\qquad D>0,\qquad A\ge B .
$$

[T] At equality one surviving channel per baseline descendant suffices. More generally, any fixed integer $K\ge 0$ with $D_t+K A_t\le K B_t$ at every step gives $N_t+K G_t\le(1+K)C_t$. This proves a ceiling from local measurements alone.

## When a pair produces its own next addresses {#relay}

[T] Use one operation per generation for both the encounter and the transmission. Each address is its own common signal. Let the younger address act on both registers and the older one do the same. Keep the products at each successful address. There is no switch that first inspects the outcomes. The [return theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReciprocalRelay.lean) says that the next adjacent pair occurs among those products exactly when

$$
(q(i,i+1),q(i+1,i))\ne(i+2,i+1).
$$

[T] If both crossed calls renew their own recipients, the command is immaterial on both addresses. Otherwise monotonicity and retention force one address to give the two next stages. This same failure of interchangeability costs the merged control one child. Repeated at every step, the test is necessary and sufficient for unbounded advantage. A carrier with both next addresses then exists in the population at every depth. This derives a supply of address **values**. Performing both trials and providing physical places for their outputs remain separate issues.

[T] In the [production test](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPaidRelay.lean) we supply an actual resource to each signal. Both self-calls must give their successors and one common signal must return the distinct pair. On an ordered realization where successful self-calls certify usable resources and these also enable the crossed commands, indefinite success is equivalent to both the local return condition at all ages and usable delivery at every visited stage. A possible resource in a certificate does not guarantee delivery.

## A memory distributed across descendants {#switch}

[T] Consider the [alternating operation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRouteModels.lean). With an even younger stage only the older signal transmits the difference. With an odd younger stage only the younger signal does. Every single command following a signal that advances one stage per step has forgotten its start after three steps. In the two-address experiment the continuing branch switches sides.

[T] [Exact examples](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaInheritanceCases.lean) give two different outcomes. Add a second visit using the same partner but let its new registers only follow the signal. In both experiments exactly one carrier remains distinct forever. The second experiment has twice as many restrictive encounters.

$$
\begin{array}{c|c|c|c}
(B,D,A)&G_t&C_t&N_t\\ \hline
(1,1,1)&1&1&t+1\\
(2,2,1)&1&2^t&3\cdot 2^t-2
\end{array}
$$

[T] In the first experiment the relative advantage grows forever even though the fraction retaining the distinction tends to zero. In the second the ratio stays below three. Additional encounters have made inheritance too rare relative to ordinary reproduction. The same proofs give a schedule of changing operations that all fail individually on a sufficiently long run, and an operation that can preserve a difference forever yet loses it if both branches receive the wrong signal.

## How much must be replenished? {#capacity}

[T] Require a separate place for each simultaneous carrier. Let $P_t$ be the census, $R$ the initial capacity including blanks, and $I_t$ the cumulative number of additional places supplied by the census. The [conservation law](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/InquiryReserve.lean) and the [capacity theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCapacity.lean) give

$$
P_t\le R+I_t .
$$

[T] For a single census the bound is attainable as an occupancy statement. It says nothing about writing the correct payload or meeting earlier deadlines. For the alternating operation starting with one occupied place and no blanks, keeping all trial descendants at generation $t$ requires exactly $t$ extra places. With a positive control population, any unbounded advantage forces unbounded inflow from outside the accounted stock.

[T] The cost of [full mixing](./causal-selection#selection) is much higher. In a nonempty pool with two founders per entry, every ordered encounter yields at least one child. Even if every difference is erased,

$$
P_{t+1}\ge P_t^2,\qquad R+I_t\ge P_t\ge 2^{2^t}.
$$

[T] A finite closed stock can instead support repeated copying and [recycling](./copying-and-renewal#stock). Sequential reuse and simultaneous expansion have different resource laws. No universal energetic price per action or mechanism producing matter follows here.

[Resource return and the source’s own development](./renewed-development) can be tested in one circuit. It shows when a single pulse implies repeated supply and how to check whether a new command escapes the old vocabulary.

To test inheritance, exchange the environments of two descendants while holding their transmitted records fixed. A difference that follows the environment alone can recur in every generation without crossing a single parent–offspring link.

## A test that can fail {#test}

[P] Fix the visits, wiring, delivery and census times before recording the descendants. Measure the three counts on single pairs. Withhold later generations. Compare both whole populations with the prediction. Reverse the active signal, remove one visit round and block one resource delivery separately. Recovery after complete merger would reveal another causal channel or an incorrect claim of merger.

[Direct production](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/TransmissionSweep.lean) checks entire lists of children. [Independent tests](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_transmission.py) vary both responses and routes. Lean proves the general results. Verum separately checks the [growth bound and capacity step](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/Transmission.vr) and the [local two-stage cases](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/TransmissionControls.vr).
