---
title: Why separate actions can force memory to grow
description: A local test for unbounded predictive memory, a finite lower bound and a chain that recruits storage on demand.
---

Two switches have just four joint readings. Flip the first switch in one copy of the current reading and the second switch in another. Put both results at the back of a queue. Always process the oldest reading first. How much memory would a closed machine need to reproduce the answers?

**Even the first 447 answers require at least 65 different internal states.** Continuing forever defeats any fixed finite number of states. The same answers can be generated with a growing binary address. The first 447 fit in eight address cells.

The switches are an example. The reason for this result lies in how two actions compose, what survives each action and which signal returns next.

## What forces growth? {#local}

[T] Take the [self-acting source](./self-renewing-distinctions#source) with a finite alphabet, a single initial signal and two ordered returns per contact. Read the processed signal in full. A distinction counts when some future continuation gives different answers. The number of distinct futures encountered so far is the memory requirement.

$$
 q_0=s,\quad q_{2i+1}=L(q_i),\quad q_{2i+2}=R(q_i).
$$

Let the signal consist of two parts. Each action updates just its own part, independently of the other.

$$
 s=(a,b),\qquad L(x,y)=(f(x),y),\qquad R(x,y)=(x,g(y)).
$$

**Predictive memory grows without bound exactly when** $f(a)\ne a$ **or** $g(b)\ne b$. The individual updates may even erase their inputs. Together the two returns always recover the parent. Its first coordinate survives in the right return and its second in the left. Moreover the two orders of action agree. These are [consequences of the separation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnLocal.lean).

For instance, let both updates set their own bit to one. From $00$ the first seven replies are $00,10,01,10,11,11,01$. Both updates are idempotent. Long runs of $11$ keep getting interrupted. From $11$ the same rules give one constant reply forever.

## One meeting is enough {#meeting}

[T] In the more general case write $x\sim y$ when all equal-length paths from the two signals agree pairwise after some common depth. The [finite stable relation](./self-renewing-distinctions#criterion) obeys

$$
 x\sim y\quad\Longleftrightarrow\quad Lx\sim Ly\ \land\ Rx\sim Ry.
$$

Suppose the actions agree in both orders at even **one reached signal** $x=q_i$, possibly only modulo this relation. Their outputs occupy neighbouring positions.

$$
 q_{4i+4}=RLx\ \sim\ LRx=q_{4i+5}.
$$

A finite autonomous deterministic machine eventually repeats. On the stable classes this forces a unique successor. The adjacent match therefore propagates through the entire tail. Equivalence of the children then pulls that constant class all the way back to the initial signal. Conversely, if both returns of the seed stay in its class, induction keeps every reply there, and the raw output is eventually periodic. [Local criterion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnSelection.lean).

Hence one surviving change of class rules out repetition in the presence of that meeting. Without a meeting, both outcomes remain possible. Differences confined to inaccessible signals cannot decide the question.

## Why restarting differs from waiting {#reseed}

[T] A periodic source can generate the seed of an aperiodic one using its own actions. If a finite predictor exists, **every reached signal outside the initial class** starts a growing source when placed alone in a new queue with the same rules. Among the original seed and its two returns at least one starts a growing source exactly when at least one return leaves the initial class. [Seed theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnReseed.lean).

To see why, take the last class $y$ in one period of the second run, measured from its start. Then $Ly\sim y$ and $Ry$ is equivalent to the second seed. The first run also reaches this class, say at $j$. So $q_j\sim q_{2j+1}$. Uniqueness of the successor propagates the lag $j+1$, which pulls back to the start. Thus $Ry\sim q_{2j+2}\sim s$. Both seeds must belong to the same class if both runs repeat.

With $0\mapsto01,\ 1\mapsto20,\ 2\mapsto12$, starting from one gives the cycle $120$. Starting from either two or zero forces growth. Simply observing the same cycle one reply later keeps the pending queue intact. A restart requires a separate preparation. The theorem gives no probability of such a preparation.

## How much memory can an experiment detect? {#window}

[T] Suppose $q_u\sim q_{u+1}$ at $u\ge 1$ and the seed leaves its class under at least one action. Fix $B=2^k$. Every autonomous deterministic machine reproducing the first $(u+3)B-1$ answers exactly must visit **distinct states at all positions from zero through** $B$. Even a collision between the last two of these positions is impossible. [Finite witness](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCarrierWindow.lean).

A collision would put the machine on a cycle of length at most $B$ by position $B-1$. The two matching signals generate adjacent blocks of length $B$ at depth $k$. Agreement across these blocks tests a shift of $B$ on every phase of the cycle. The same shift must then work on the earlier blocks of the seed and both children. Pulling back through the blocks places all three in one class, a contradiction.

For separate actions $u=4$ suffices. Thus $7B-1$ outputs force at least $B+1$ states, even if the component alphabets are infinite. Any changing clock, counter or readable external memory must be included in the state. The bound concerns exact autonomous generation. A machine supplied with the position at each step faces a different task.

## How a carrier becomes usable {#carrier}

[T] Write $i+1$ in binary and omit its leading one. The remaining bits specify a path from the seed, with zero taking the left action and one the right. The [address machine](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPathAddress.lean) starts with an empty path and increments the path itself. It reproduces the entire reply stream. It has no input for time.

Model a cell as one token in three sockets. The positions encode an idle cell and two digits. A swap of sockets recruits the idle cell or flips a digit. The swaps are reversible and conserve the number of tokens in each cell.

$$
 \text{idle}=100,\qquad 0=010,\qquad 1=001.
$$

If idle and both marks must be distinct, three states with the same conserved quantity are necessary. With decidable equality and freedom to exchange states within that level, they suffice. At fixed input, a reversible write retaining the input and producing no other output can take only one prior cell state to the desired mark. An arbitrary unknown cell cannot replace a prepared one. [Local contact proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCarrierContact.lean).

A carry visits the low ones until it meets a zero or an idle cell. The latter becomes an active zero. At the end of a full chain the transition is refused, so the address never wraps. A [chain](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCarrierBank.lean) of $K$ prepared cells gives exactly $2^{K+1}-1$ readings. Adding a single cell doubles the number of readings and adds one.

## When supply keeps up {#supply}

[T] Let $C_i$ count all idle cells connected up to and including the delivery for position $i$, before reading that position. Deliveries contain no data. The chain starts empty, accepts the initial delivery and stops permanently on the first failed carry. Exact reproduction through position $n$ is possible in this chain precisely when

$$
 \forall i\le n,\qquad i+1<2^{C_i+1}.
$$

A simple controller requests one cell whenever the carry runs out of space. With immediate service this attains the minimum at every position, $C_i=\lfloor\log_2(i+1)\rfloor$. Requests occur at positions $1,3,7,15,\ldots$ as a result of the carry. No schedule of those indices is stored. [Supply and conservation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCarrierSupply.lean).

For separate finite components under the self-enabling rule, the [combined theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCarrierLaw.lean) requires both an initial change and timely supply for unbounded distinctions with this exact realization. For $7B-1$ replies the chain needs only $k+2$ address cells. The lower bound of $B+1$ states would require at least $k+1$ binary bits. A three-mode cell and a binary bit are different physical units. These estimates concern storage between readings and exclude the circuitry, work space and time needed to read and update it.

[P] This is a mechanism for expanding accessible storage in a medium. Connecting a cell transfers its token into the active system. Even with the same token count and the same swaps, two idle switches remain fixed while two occupied digit positions force growth. The model specifies access, preparation, ordering and readout. It supplies no universal law that creates fresh carriers, pays for transport or forces the active preparation.

What microscopic contacts actually force a change? The [exchange model](./bond-genesis#sweep) gives a criterion for arbitrary ordered networks and derives the supply of idle modes from restrictions on the initial configurations.

The lower bound counts distinguishable joint configurations. If a controller reads a separate clock with $k$ possible phases and has $m$ internal states, the composite has at most $km$ configurations. The same counting test constrains the product whenever the pair determines every future answer.

## Checks and background {#checks}

The [independent tests](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_carrier_choice.py) cover all 2,220 ordered rules with a seed on one to three symbols, including the counterexamples, plus 6,561 schedules of eight deliveries. Lean proves the general statements. Verum checks [two parametric proof steps](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/CarrierChoice.vr) and [three finite controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/CarrierChoiceControls.vr) with [independent specifications and mutations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/work_contracts.py).

Reading an index with an automaton and computing with conservative exchanges are established ideas. See [Byszewski and Konieczny](https://arxiv.org/abs/1705.08979) and [Fredkin and Toffoli](https://cqi.inf.usi.ch/qic/82_Fredkin.pdf). The question here is which local interaction forces a growing memory cost when the device must produce the index itself.
