---
title: When actions help or block each other
description: Use four preparations to distinguish a new response from a cheaper plan, a reversed transfer or the loss of a shared opportunity.
---

One place must be vacated. Another must be filled. One transfer may do both jobs. Ask instead to fill two places and the same unit becomes a reason for conflict. The second destination competes with the first.

Three different experiments are possible. Can two moves be executed in either order? Can their goals be met together, and at what cost? Can two preparations together activate a command that was silent after each alone? The answers can differ even on four sites.

## How to infer an elementary action {#law}

[T] Prepare a finite set of sites, each empty or marked. Represent a preparation by its marked set. A command $F$ is a repeatable map on the whole space of preparations. Test three properties.

1. Adding marks before the command preserves every mark that would have been present **after** the original trial.
2. Repeating the command restores the input.
3. At most one previously marked site becomes empty in a trial.

$$
X\subseteq Y\Rightarrow F(X)\subseteq F(Y),\qquad
F(F(X))=X,\qquad |X\setminus F(X)|\le 1.
$$

These tests hold exactly for an idle command or an exchange of two fixed sites. Indeed, the inverse preserves inclusion too. Minimal nonempty preparations must therefore map to minimal nonempty preparations. This permutes the sites, and inclusion in both directions determines every larger output. Return pairs the moved sites. Two different pairs would allow two simultaneous departures by marking one end of each. [Proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSingleContact.lean).

The number of marks is conserved by the [exchange law](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondTree.lean). The exchange graph can now be read off from singleton trials. Its edges are reciprocal. In a sector of fixed size the inclusion test is vacuous. A controlled exchange, a three-cycle and a double exchange each violate just one of the tests while conserving the count. [Independence](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaContactIndependence.lean) and [recovery of links](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMotionLaw.lean).

With a fixed number of marks this gives the familiar [token graph](https://arxiv.org/abs/0910.4774). For the routing results we also allow a fixed restriction to specified directions. That restriction is additional. Each [step](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMoveFlow.lean) transfers one mark along an allowed arrow into a vacancy. Unit cost counts transfers, with no identification of this count with physical energy.

## When the order is free {#moves}

[T] Suppose $e:a\to b$ and $f:c\to d$ are both possible now. Each survives the other exactly when their endpoints are disjoint. In that case both orders lead to the same state. With a common origin the first move takes the only available mark. With a common destination it takes the only vacancy there. The [shared-place experiment](./contact-order#host) is a special instance of this competition. A later move can remove the conflict.

For disjoint moves a particular direction first becomes possible after both exactly when it is an allowed $b\to c$ or $d\to a$. One move supplies its start, the other clears its end. Three disjoint moves can never all be indispensable for one such direction. In the reciprocal case the reverse direction was already open at the start.

Counting available moves can be misleading. Let $A$ count them, with subscripts indicating which moves have run. Let $m$ count arrows between two sites in either direction, with multiplicity. The mixed change is exact.

$$
A_{ef}-A_e-A_f+A_0=m(a,d)+m(b,c)-m(a,c)-m(b,d).
$$

Start both networks at $1010$ in the order $a,b,c,d$ with the same arrows $e,f$.

| Additional arrows | $A_0$ | $A_e$ | $A_f$ | $A_{ef}$ | Mixed change |
|---|---:|---:|---:|---:|---:|
| $b\to a,\ d\to c,\ d\to a$ | 2 | 2 | 2 | 3 | +1 |
| $a\to d$ | 3 | 1 | 1 | 0 | +1 |

In the first network a new move opens. In the second either probe closes the same opportunity. The count subtracts its loss twice, even though no moves remain. [Proof and both networks](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMoveEffect.lean).

## A command that wakes up only after both probes {#activation}

[T] Write the original state, the two separate preparations and their combination as $x,u,v,w$. For disjoint exchanges they form a rectangle. At each site the sum on one diagonal equals the sum on the other. Test the **same** command on the four inputs and retain the whole output.

$$
x+w=u+v\quad\Longrightarrow\quad F(x)+F(w)=F(u)+F(v).
$$

For a command that undoes itself, preserving inclusion is equivalent to fixing the empty input and obeying this implication for every rectangle. A binary sum determines the intersection and union. An order isomorphism preserves both. Conversely take a smaller input, its disjoint remainder in a larger input, their union and the empty set. The equality forces inclusion of the outputs. This holds even on infinitely many sites.

Thus any fixed sequence of such commands that leaves the first three preparations unchanged must also leave the fourth unchanged. This obstruction survives arbitrarily many steps and simultaneous exchanges. It concerns the full response. A nonlinear readout or a choice of different commands on different inputs can violate the displayed prediction.

One control bit suffices to cross the boundary. Exchange $a,d$ only when $b$ is marked. In the same four trials the inputs $1010,0110,1001$ stay fixed, while $0101\mapsto1100$. The command still conserves the number of marks, undoes itself and vacates at most one site. Adding a mark at the control site can now remove a mark elsewhere on output. This is a genuine joint activation. [General theorem and construction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaJointActivation.lean).

[T] There is a complete finite test under return. Check the empty input, then choose any two empty sites in any background and add a mark at neither, at each separately and at both. Check the diagonal sums. These small squares suffice because the change in each output bit on adding one mark is then independent of the other sites. At the empty input that change cannot be negative. [Local criterion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaLocalActivation.lean).

On four labelled sites there are 5,100 commands that conserve the count, undo themselves and vacate at most one site. Of these, 700 obey the rectangle law for every pair of disjoint transfers at fixed occupancy two. Only seven pass all 24 elementary squares across occupancy levels. They are the idle command and the six exchanges. These counts enumerate maps, with no probability law on the maps.

## The cost of meeting both goals {#price}

[T] Start every trial from the same preparation. Require the goals only at the end and leave all other sites free. Write $d(i,j)$ for the shortest directed path length, with infinity for a missing path. Let $S$ be the initially marked sites and $H$ the vacant ones.

**Clear one, fill another.** For $i\in S,\ j\in H$ the two individual costs and the joint cost are

$$
p=\min_{h\in H}d(i,h),\qquad q=\min_{s\in S}d(s,j),\qquad
D=\min\{d(i,j),p+q\}.
$$

There is a strict saving exactly when $d(i,j)<p+q$ for finite separate costs. Trace the delivered mark and the released vacancy backwards. If their traces meet, they give a path joining the two targets. Otherwise they pay for two separate paths. [Tracing lemma](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMotionPath.lean).

**Fill two different vacancies.** For $i,j\in H$ we obtain

$$
D=\min_{s,t\in S,\ s\ne t}\bigl(d(s,i)+d(t,j)\bigr).
$$

When both are separately reachable, the joint goal is impossible precisely if each has the same sole supplier. The costs add if distinct suppliers can both be chosen at their individual minima. Otherwise the joint solution, when it exists, costs extra. For two releases interchange marks and vacancies and reverse the arrows. [All deadlines](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMotionPair.lean).

## Why a whole network needs a different test {#network}

[T] With two marks and three empty destinations, any pair of destinations can be filled on a complete graph. All three cannot. On a finite directed graph fix a target test $Q$ and count one step per transfer. There is a plan of at most $n$ steps exactly when some final filling $y$ passes the test and some multiset $E$ of at most $n$ allowed arrows balances every set of sites $B$.

$$
|y\cap B|-|x\cap B|=\sum_{(i,j)\in E}
  \bigl(\mathbf 1_B(j)-\mathbf 1_B(i)\bigr).
$$

Execute an available arrow from the plan and remove it. The remaining balances are still exact. If none is executable, take the currently occupied sites as the test set. Nothing leaves, and no more marks could fit inside. Conservation then forces the target to have already been reached. Redundant circulation can be discarded. This explains why occupied intermediate sites do not require a surcharge. [Scheduling proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaFlowSchedule.lean).

With all contacts available, demands for marked and empty sites must be disjoint and fit the respective stocks. If $L$ required marks and $R$ required vacancies are missing, the exact cost is $\max(L,R)$. For two jointly feasible goals on disjoint sites there is a strict saving precisely when $L_1-R_1$ and $L_2-R_2$ have opposite signs. With overlap one must also count repeated unmet demands. [Capacity](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaDirectDemand.lean) and [exact saving with overlap](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaDemandSaving.lean).

## What the source can do on its own {#source}

[T] Fix a finite list of commands and a decidable goal. At each state find the shortest successful word, take its first step and stop changing the state on success. Ties use the list order. If success is impossible, stay put. The sets of states that can succeed within a given horizon grow until the first equality, then remain fixed. On $m$ sites the same [feedback rule](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMotionPolicy.lean) with [search horizon](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMotionHorizon.lean) $2^m$ therefore meets **every** feasible deadline from **every** preparation. The implementation stores a success bit and the next state for each preparation at each search depth. Lean proves agreement with exhaustive search at every depth, including the choice among ties. The state space still grows exponentially.

For elementary commands this rule runs both as diagonal self-application in Actica and as the certified update in Autogeny. They give the same state at every step. Success is equivalent to the balance test above on the recovered reciprocal graph. The stationary rule also satisfies the thirteen actic axioms, injectivity and the reproduction certificate with the same conserved count. The laws of the trials, the goal and the selection rule are explicit inputs. [Both realizations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMotionSource.lean).

How does a third site gain control over the exchange? The [first control bit criterion](./first-bit#condition) derives its role from restrictions on which marks can coexist.

For a numerical readout $f$, the contrast $f_{11}-f_{10}-f_{01}+f_{00}$ vanishes for any sum of separate contributions. Its sign depends on the readout scale. The appearance of a previously inaccessible outcome survives any one-to-one relabelling.

## How to test the distinction {#checks}

[P] Choose the probes, command, sites to read and goal before testing the pair. Prepare four independent copies. Verify that the four inputs form the rectangle, check both orders of the probes and keep the command fixed. Predict the fourth output from the first three at every site. A discrepancy rules out the stated class of fixed programs on these observed states. Hidden memory, an incomplete readout or a changing protocol can produce it too. Agreement on one rectangle cannot establish the universal law.

[Independent tests](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_motion_pair.py) compare the price formulas with legal state transitions on every loopless directed graph on four sites. Lean carries the general proofs. Verum replays [two parametric steps](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/MotionPair.vr) and [five finite checks](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/MotionPairControls.vr) with [separate contracts and negative controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/work_contracts.py).
