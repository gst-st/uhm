---
title: What starts an acting system?
description: A finite test for autonomous motion, an exact boundary for reusable storage, and the distinction between predicting a clock and predicting interventions.
---

A device can execute every exchange we request and stay completely still when left to itself. What would distinguish it from a device that starts on its own? Testing more sequences of external commands can miss the difference entirely.

## The missing measurement {#address}

[P] On a distinguished set of states $X$, a state can act as both address and operand. Write $m(a,x)$ for the result of addressing $a$ on $x$. Close the feedback path by using the current state in both slots, once per step.

$$
D(x)=m(x,x).
$$

[T] Let $F$ be a cyclic permutation of at least three states. Write $(u\,v)$ for the exchange of two **whole configurations**. Consider two address tables.

$$
m(a,-)=(a\,F(a)),\qquad
m'(a,-)=(F(a)\,F^2(a)).
$$

Both offer exactly the same transformations. Replace each address in a word for the second table by its successor to replay it on the first table, on every input. Each individual operation is its own inverse. Yet $D=F$ in the first table and $D'=\mathrm{id}$ in the second. In the second table the current address always exchanges two *other* states.

The two tables extend to sources satisfying all thirteen Actica conditions, action injectivity and homogeneity. The comparison concerns the embedded sector at depth zero. Thus the axioms, even supplemented by the whole repertoire of available operations up to relabelling, leave the autonomous trajectory undetermined. An experiment must preserve the correspondence between the preparation and the address it supplies. Renaming both slots together preserves the result.

[T] For a general finite table and a specified target, the exact obstruction is a set containing the start, closed under $D$ and disjoint from the target. A missed orbit supplies such a set. With $n$ states test times $0$ through $n-1$. A later first visit would repeat a state before the visit. Counting a target present at time zero as a hit is appropriate for availability. Recurrence requires positive time as well.

## When a cycle is forced {#cycle}

[T] Start with a finite set of at least two states. Each address exchanges one pair and leaves the rest alone. **No cyclic order is given.** Fix any test state $z$. Self-application visits every state from every start exactly when all four tests pass.

1. Externally addressed words connect every pair of states.
2. Distinct states have distinct successors under $D$.
3. If $a$ and $x$ both stand still under $D$, so does $m(a,x)$.
4. $D(z)\ne z$.

**Why the third test matters.** Suppose some $x$ stands still. A stationary address keeps it in the stationary set by test 3. A moving address $a$ exchanges $a$ and $D(a)$. Both move, since $D(D(a))=D(a)$ would imply $D(a)=a$ by test 2. So this exchange cannot touch $x$. The stationary set is closed under every command. By connectivity it is empty or everything. A single movement excludes the second case.

Now every command exchanges a state with its own successor. A finite injective map is a permutation. No such exchange can cross between two of its cycles. Connectivity leaves one cycle. Conversely one cycle gives all four tests, since each successive step can be requested explicitly. The proof also allows arbitrary actions at stationary addresses if test 3 still holds.

A five-state control shows what can go wrong. In address order $0,1,2,3,4$ use $(0\,1),(1\,2),(2\,0),(4\,0),(3\,1)$. The graph is connected. The closed step preserves distinctions and moves 0. But 3 and 4 stand still, and $m(3,4)=0$ moves. Only the first three states circulate.

[T] If the available exchanges already form a single ring and addresses name distinct edges, an injective closed step has exactly three possibilities on a ring of length at least three. It stops everywhere, traverses the ring forwards, or traverses it backwards. After one forward move, returning along that edge would reuse its address and stopping would merge two inputs. The direction propagates. One calibrated move selects the direction.

## Does the order of an intervention matter? {#order}

[T] On a connected table of single exchanges with at least three states, compare two trials from the same preparation. Apply a fixed address and then let the system take one step. In the other trial let it step first and then apply the same address.

$$
\bigl[\forall a,x\quad D(m(a,x))=m(a,D(x))\bigr]
\quad\Longleftrightarrow\quad
\bigl[\forall x\quad D(x)=x\bigr].
$$

Suppose the orders agree and $x$ moves to $y$. Address $x$ exchanges them. Commuting that exchange past the step gives $D(y)=x$. Any command moving one member must move the other, since leaving one fixed would leave its successor fixed as well. A single exchange must then swap the pair. No command can reach a third state from the pair. This contradicts connectivity. The argument needs neither finiteness nor injectivity of $D$. On two states both addresses can flip the bit, so every order agrees despite movement.

In the finite cycle test above, a single disagreement can therefore replace test 4. By itself it detects movement somewhere. The other tests are needed to infer traversal of the whole sector.

## Which contacts actually interact? {#response}

[P] Switch to a different level of description. Here the states are rows of bits. A single contact $H$ acts on four **positions** within a row. For any transformation $B$ of the full binary cube measure the XOR of output bit $k$ on the four corners of a face, varying inputs $i\ne j$. Write $e_i$ for a single marked position.

$$
B_k(x)\oplus B_k(x\oplus e_i)\oplus B_k(x\oplus e_j)
\oplus B_k(x\oplus e_i\oplus e_j).
$$

[T] Under conservation of the number of marks, some test is nonzero exactly when $B$ is more than a permutation of positions. If every face is flat, each individual response is independent of the background. The empty row stays empty. Each singleton gives one output mark and two singletons cannot give the same mark, since their joint input has weight two. These facts fix a permutation on every input. Reversibility additionally makes the test equivalent to the existence of a branching response to one input change.

Testing only the empty background can miss an interaction. For even widths of at least six, complementing a row precisely at half occupancy passes every empty-background face test but acts on a half-filled row.

## Where the phase goes {#minimum}

[P] Use the [two complementary pairs and one reference](./origin-of-the-medium#loop). The two logical bits are $x,y$. The reference $r$ may have either polarity. A bar reverses one bit.

$$
E_r(x,y)=(x\oplus r,\overline{x\oplus r},y\oplus r,\overline{y\oplus r},r).
$$

Require one fixed step conserving total weight. For one auxiliary setting $u$ the five output positions must read $E_r(x\oplus y,x)$ on **all four inputs**. From every raw row of the same total weight the five positions must eventually read $E_r(1,0)$. Visits need not be simultaneous.

[T] At $00$ the five positions are unchanged. If the auxiliary setting is the only one of its weight, the entire row is fixed. It can never reach $10$. Therefore the auxiliary must have two distinct settings **at the same cost**. Zero or one extra binary position cannot do that. This argument works even for irreversible maps. It uses the specified port rule on $00$ and full coverage of the weight layer. Removing either changes the problem.

There is a second obstruction on five positions, independent of the port rule. Let $H$ complement its four positions exactly when two are marked. On the ten rows of weight two, *any* fixed finite composition of such contacts and passive permutations returns every input after a common number of repetitions at most six. No single target is visited from all ten starts.

To see this, adjoin a marked sixth position. Read the first five positions after complementing the whole row if its sixth bit is zero. On the balanced six-position layer exchanging position $i$ with the sixth position implements the contact on the other four under this reading. Every program lifts to a permutation of six positions. If a cycle of length five or four occurs, the remaining positions have periods dividing five or four respectively. Otherwise every period divides six. The extra coordinate is used in the proof only.

The resource convention matters. The [classification of reversible bit operations](https://arxiv.org/abs/1504.05155) allows free auxiliary bits. Here they are counted and the preparation must be reached from the raw layer.

## One repeating step {#machine}

[T] The lower bound is attained. Label the positions $a,b,c,d,e,f,g$. Apply four contacts in the order shown. Each reads the updated row. Finally permute the positions.

$$
H_{acde}\ \longrightarrow\ H_{bdfg}\ \longrightarrow\
H_{acdf}\ \longrightarrow\ H_{befg}\ \longrightarrow\
(c,e,b,d,a,f,g).
$$

The resulting permutation $F$ satisfies

$$
F(E_r(x,y),r,\bar r)=(E_r(x\oplus y,x),\bar r,r).
$$

At $y=0$ both output pairs record $x$. At $00$ the last two positions exchange roles. This is how a stationary logical reading can coexist with an advancing physical state. The next three steps from a prepared one give the following episode.

$$
(10,r\bar r)\to(11,\bar r r)\to(01,r\bar r)\to(10,\bar r r).
$$

[T] From **every** raw row of weight $3+r$ the first configuration in that display occurs within 34 steps. All delays from 0 through 34 occur exactly once per layer. The first return takes 35 steps. There are two such cycles, so 70 of the 128 rows can enter a calibrated episode. Conservation excludes the remaining 58. The full 35-step orbit can leave the paired encoding. Records are available at definite events. A permanent archive would require another argument.

The seven positions are minimal for this **specified interface**. They give no dimensional law for the universe. The fixed composition includes an internal order of contacts. It needs no changing external schedule, success detector, auxiliary reset or new carrier between steps. The Actica realization uses exchanges of neighbouring configurations of the resulting orbit. It gives the same closed trajectory. It does not identify each configuration exchange with an elementary four-position contact.

One check for a proposed reduction is to exchange two configurations before reading the clock. If two representatives of the same reduced state now give different readings, the reduction predicts free motion but loses the effect of that intervention.

## What survives a change of scale? {#scale}

[T] Let $q_i$ be a reading of a cycle of length $N$. Ask first whether agreeing readings always give agreeing next readings. If so, for some positive divisor $d$ of $N$,

$$
q_i=q_j\quad\Longleftrightarrow\quad i\bmod d=j\bmod d.
$$

Take the first positive return of the reading. Equality propagates forward. Reduction modulo this return leaves distinct phases, since a collision would give an earlier return by advancing both phases. Every divisor works by reporting the phase modulo that divisor. For 35 steps the choices are 1, 5, 7 and 35.

[T] Now require equal readings to give equal responses to **each available exchange**. On a connected set of exchanges, identifying even one pair forces every reading to agree. If a command moves one member of an identified pair, it either swaps both or leaves the other as a witness. Thus the whole class remains together under every command and connectivity exhausts the set.

Try a five-phase clock. Positions 0 and 5 agree. Waiting one step keeps them in agreement. Request the exchange of 0 and 1 instead. Their readings become 1 and 0. An observer may predict its clock perfectly and still lack a state description adequate for control.

[P] All statements above concern repeated evaluation in a chosen sector. No observation here establishes a physical first event, a duration in seconds, a distribution over starting states or a unique microscopic law. The paired sources settle the logical question of whether the stated Actica conditions alone force motion.

[Can the source stay still?](./first-event) An operation can reach ever new states on repeated trials while preserving its own name under self-application.

[Independent tests](../../reference/falsifiability#activation) · [Proofs and verification scope](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#autonomous-motion)
