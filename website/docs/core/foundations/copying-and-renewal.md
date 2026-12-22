---
title: Where do copies and fresh carriers come from?
description: A test for copying in conservative dynamics, a reversible preparation cycle and the exact cost of keeping a finite program in circulation.
---

A mark cannot be in two places at once. A **difference** can. Start with three positions, written from left to right. If exactly one position is vacant, move the vacancy one place around a ring. Otherwise leave the positions alone. Apply the same motion again and again.

| Input bit | Initial | After one step | After two | After three |
|---|---|---|---|---|
| 0 | 001 | 001 | 001 | 001 |
| 1 | 101 | 110 | 011 | 101 |

Read the first two columns of bits after one step. Each carries the input. The third bit carries its inverse. Two steps later the last pair is ready for another transfer. The intermediate state matters. Reading the first bit indiscriminately at every instant would lose the message.

## What makes copying possible? {#collision}

[P] A position has two states. All joint configurations are admitted. The same reversible step acts on every input and preserves the total number of marks. A copying trial varies one input bit, keeps all other inputs fixed and checks the same output positions on both runs. No switch may be set from the unknown bit.

[T] **On any finite number of positions, exactly one of two cases holds.** Either the step is a fixed permutation of positions, or there is an input pair differing at one position for which at least two outputs reproduce that bit and a third reverses it. The other outputs may also change.

Send one mark through each port in turn. Reversibility gives a permutation of the singleton probes. If every probe remains present at its predicted output whenever other marks are added, conservation leaves no room for any other output. Otherwise add the marks one by one up to the first loss. Across this step at least one output falls while the total rises by one. At least two other outputs must rise. The edge at that first loss is the required experiment.

In particular every one- or two-position step of this kind is wiring. Any fixed circuit of such steps remains wiring, even with spare positions. A controller choosing the next connection from the data would itself be an additional interaction.

### The three-position test {#probe}

Let $p(i)$ be the exit of a solitary mark entering at $i$. Let $q(i)$ be the exit of a solitary vacancy in the same port. The empty and full states are fixed. Each map is a permutation. These probes exhaust the remaining states.

$$
\exists i\quad p(i)\ne q(i)
\quad\Longleftrightarrow\quad
\exists i\ne j\quad p(i)=q(j).
$$

[T] The test on the left detects broken symmetry under exchange of marks and vacancies. The right side gives a construction. Prepare a mark at $i$ and a vacancy at $j$. Put the unknown bit in the remaining position. The two inputs send their exceptional position to the same exit. Route that exit to the third position. The other two now carry the input bit. Conservation itself forces the last output and the contents of the starting pair, up to exchanging its two positions.

$$
(x,u,v)\longmapsto(x,x,w_x)
\quad\Longrightarrow\quad u+v=1,\qquad w_x=1-x.
$$

Each calibrated step returns to the starting configuration after six applications, possibly earlier. This follows from the two permutations of three elements. Five more forward applications therefore undo a transfer. In the ring example two suffice.

Requiring the step to commute with **every** port permutation rules out copying on three positions. A reflection about the occupied port fixes the input probe, so its output must lie on the same port. The vacancy probe obeys the same argument. Cyclic symmetry alone permits the ring motion. Both that motion and a uniform rotation without copying are realized by self-evaluation in sources satisfying all thirteen Actica conditions. The signature permits both branches.

## Where the blank comes from {#blank}

Use a calibrated step satisfying the transfer law above. The two positions of a receiving pair hold $y$ and its complement. For a given source bit $x$, the receiving pair may initially have either orientation. Can one fixed sequence of pulses and passive exchanges prepare it, preserving the bit and leaving no other trace?

[T] This is possible exactly when the allowed initial set has at most one orientation for each $x$. Two different orientations at the same input would have to merge under a reversible sequence. Conversely a partial functional relation extends to a Boolean function. A constant orientation needs only routing. If the orientation agrees with the input or its inverse, first align it by routing and then run the return path. An intact correlated record is thus a usable resource. If the old content varies independently and the visible result is fixed, the missing distinction must survive elsewhere.

## How a whole word becomes ready {#phase}

[T] Run the ring motion on each triple at the same tick. At a zero bit only the fixed configuration 001 can reach the required input. At a one bit the three possible locations of the vacancy form a cycle. A whole word reaches the prepared phase exactly when all its one bits start at the same phase and its zero bits are in the fixed configuration. Every reachable preparation occurs within the first three snapshots, including the initial one. Out-of-phase triples never synchronize by waiting alone.

[P] Now allow a coupling to a side register. Fix the phase $p$ of one reference vacancy. There are $k$ other vacancies, each with three independent possible phases. After alignment all must have phase $p$ and the reference must retain its phase.

[T] A reversible alignment needs at least $3^k$ distinguishable residual states, since all initial phase lists must remain recoverable. The bound is attained. In cyclic coordinates let $q$ be a follower and $z$ its register. Apply the same coupling to every follower.

$$
(q,z)\longmapsto(p+z,q-p)\pmod 3.
$$

Applying this twice restores both inputs. Starting with a register at zero gives common phase and stores the offset. The prepared register is a separate resource. This construction moves the need for preparation into a precisely measured place.

## What is inherited {#program}

Each bit uses two complementary positions. The first position of the parent and the receiving pair undergo the calibrated step. Its other position is untouched. A scan of equally long blocks returns the parent and a functioning child. A length mismatch fails.

[T] For the [source with feedback](./selection-and-inquiry#source), fix a supply range from zero through $m$. Encode a leading occupied bit, the feedback switch and a list of commands, one for each reading through $m$. Each command uses a run of ones terminated by a zero. A blank lacks the occupied bit. A damaged pair or missing command prevents execution. The readout of this source cannot exceed the supply. Thus a grandchild produced by the child alone gives the same command as the founder for **every deadline** on the declared range. The interpreter and available connections are shared infrastructure.

The [contact that admits a birth](./inquiry-and-reproduction#contact) now issues a request. Given enough blocks, the computed number of successful requests agrees exactly with the count of inherited copies. A shortfall rejects the trial. No table entry is inferred outside the transmitted domain.

## What can be renewed {#stock}

[P] Protect one working template. A transfer uses one ready carrier. Running the return path with a matching copy releases one. Any externally supplied ready carriers enter at their actual arrival times. The controller knows the roles of the blocks. An unobserved stream of new carriers is excluded.

[T] For each prefix ending at $i$, let $M_i$ count transfers, $R_i$ returns and $I_i$ arrivals. The minimum initial stocks of blanks and extra copies are

$$
B_*=\max_i (M_i-R_i-I_i)_+,\qquad
C_*=\max_i (R_i-M_i)_+.
$$

Both bounds can be met at once. The proof follows the actual blocks even when a step fails. For an infinite schedule the two deficits must be bounded over all prefixes. Without arrivals a finite block can repeat indefinitely exactly when it runs once and restores the initial store.

| Schedule with one blank and one protected template | Outcome |
|---|---|
| Transfer, return, transfer, return | Repeatable |
| Transfer, transfer, return, return | Stops at the second transfer |

This distinguishes sustained copying from unbounded accumulation. Each additional live copy still occupies a carrier. The time to return a block and competing uses of the template must be included in a physical schedule.

Count simultaneous copies at the same cut through the history. A single token passed successively through all sites gives a positive reading at each site at some time. At no cut does this establish two independently accessible copies.

## Scope {#scope}

The construction belongs to the setting of [conservative logic](https://www.cs.princeton.edu/courses/archive/fall06/cos576/papers/fredkin_toffoli82.pdf) and [reversible computation](https://www.cs.princeton.edu/courses/archive/fall04/cos576/papers/bennett73.html). The results concern distinguishable binary states. The conserved count is a model invariant. Identifying it with mass, energy or a thermodynamic cost would require a separate derivation and evidence.

Actica admits different interactions and starting distributions. The ring gives an autonomous copying orbit, its eligible preparations and a finite mechanism of inheritance. Its transfer apparatus is fixed. The [four-position experiment](./origin-of-the-copier#contact) tests the first correlations and the reproduction of the active circuit itself.

[Tests and rejection conditions](../../reference/falsifiability#renewal) · [Proofs and controls](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#copying-and-renewal)
