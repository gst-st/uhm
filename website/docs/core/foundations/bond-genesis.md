---
title: What forces motion and where memory comes from
description: A test on ordered networks, a four-site source, and the exact cost of freeing a cell by reversible exchange.
---

Imagine four sites occupied by two particles. We know neither particle's position. Can we predict that an exchange will change the signal? Can we make room for a record without dropping any information?

The first question depends on how a complete pass transports the contents of each site. The second depends on how many arrangements the medium allowed before the contact and how many it allows afterwards. A medium can be forced to change at every pass and still offer **no guaranteed blank cell**.

## What the starting principles decide {#source}

[T] Fix the same microscopic state, the same occupation count and the same preserved organization. There is a realization of the thirteen Actica clauses and a certified Autogeny update that leave the physical state at the anchor fixed forever. There is another with a moving three-cycle. The [two realizations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondOrigin.lean) use the same criterion of validity. The action witnessing change elsewhere in the actic structure need not equal the self-action at the chosen anchor.

We can therefore ask a sharper question. For what contact laws does every preparation with particles and vacancies have to move, even if we know nothing about their arrangement?

## A test on the whole network {#sweep}

[T] Each site is empty or occupied. A pass $F$ exchanges the contents at the endpoints of each contact in a given list, in order. The reverse list realizes $F^{-1}$. Start with the names of the sites and perform one pass. The resulting list tells us where each final value came from. Follow these names around their cycles.

**Every nonuniform filling changes if and only if the transport permutation has one cycle.** A fixed filling is constant along each cycle. If there are several cycles, filling just one of them gives an explicit stationary counterexample. The [criterion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondOrbit.lean) works on any finite network, including repeated contacts.

On a tree, using each edge once works in every order. Cutting the first edge separates two parts. Later contacts cannot return a particle across that cut. A fixed filling must therefore have matched values at the two ends. Remove this ineffective exchange and repeat. [Proof by conservation across cuts](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondTree.lean). Connectivity alone fails. On the triangle the order $(0,1),(1,2),(2,0)$ takes a particle at zero right back to zero. [Occupation theorem and counterexamples](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondActivation.lean).

## How a periodic motion forces an aperiodic response {#pulse}

[T] A repeated pass on a finite network is periodic. Now specify a different organization of those same exchanges. At each contact, read the oldest pending signal and place the results of the forward and reverse passes behind the remaining signals, in that order. Start with the single signal $s$. This is the [two-return source](./self-renewing-distinctions#source).

$$
 q_0=s,\qquad q_{2i+1}=F(q_i),\qquad q_{2i+2}=F^{-1}(q_i).
$$

For any invertible $F$, even on an infinite alphabet, the replies have an eventual period **exactly when** $F(s)=s$. Suppose there were such a period. Recovery of a parent from its children pulls the period back to the seed and removes its factors of two. With an odd period every position can be represented as a left child. Its next signal is therefore determined by two inverse passes. Yet $q_4=q_5=s$. A determined successor would keep the sequence there, forcing the seed to be fixed. [Proof and finite test](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondPulse.lean).

With a changing seed, $7B-1$ exact replies require at least $B+1$ distinct predictive states for $B=2^k$. The growing object is the set of distinguishable futures. Retaining and ordering the pending signals is essential. A single finite rotor does not acquire infinite storage.

## Four sites with no prescribed bit {#patch}

[T] With two occupied sites out of four, exactly one of the last three has the same value as the first. Its location gives a three-valued reading. Exchanging all particles with vacancies preserves that reading. Together the reading and the first bit recover the entire [microscopic state](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondCell.lean).

| Positions | Mode | Forward passes to the idle port |
| --- | --- | ---: |
| 0011, 1100 | Idle | 0 |
| 0101, 1010 | Digit 0 | 1 |
| 0110, 1001 | Digit 1 | 2 |

One forward pass exchanges the second and third sites, then the third and fourth. The reading changes for every one of the six possible inputs. Each reaches the idle port within two passes. The two-return source remains aperiodic even if the first bit is never observed.

Stopping each patch on its first arrival frees a cell. The arrival delay now records which mode was present. At fixed first bit, any injective preparation with this same final patch requires at least three distinguishable side outputs. The three delays attain that bound. [First arrival and its price](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondCapture.lean). If the delays are discarded, this operation loses information.

## Which configurations can supply memory? {#energy}

[T] Group the first two and last two sites into pairs. Give both pairs the same integer-valued energy $e(n)$ at occupation $n$. The total is additive. Call a patch stable if neither the forward nor the reverse pass reduces that energy. These are explicit assumptions about the medium. All three readings communicate in one step in one direction or the other. Consequently stability at fixed total occupation two is decided by a single difference.

$$
 \Delta=e(0)+e(2)-2e(1).
$$

| Condition | All stable fillings |
| --- | --- |
| $\Delta>0$ | One particle in each pair. Either digit, no idle mode. |
| $\Delta=0$ | All three modes. |
| $\Delta<0$ | Both particles in one pair. Only the idle mode. |

For a positive difference, take three stable patches and allow controlled transfers between pairs. Their eight possible digit triples fit in the nine modes of two patches. The third can be made idle by a reversible transformation. All first bits remain in place. If the original interaction stays on, the final block energy increases by **at least** $\Delta$. Changing the interaction instead requires a separate account of the switching apparatus. [Energy proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondWork.lean). Stability alone does not explain relaxation into a stable state.

In the [shared host model](./contact-order#host), feasible assignments determine the energy gap in units of external stock. The same experiment reveals how scarcity constrains order and how much memory alternation requires.

## How to free a cell without an external record {#press}

[T] At fixed polarity of each patch, a reversible permutation of $k$ three-mode patches can free the first $j$ of them for every initial digit word precisely when

$$
 j\le k,\qquad 2^k\le 3^{k-j}.
$$

Necessity follows by counting. For sufficiency, match every permitted input to a different allowed output and extend this matching to a permutation. The [capacity theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondCapacity.lean) allows general permutations. Three patches are the minimum for the first blank. If all initial modes are allowed, no permutation can guarantee even one blank at a designated position.

Can neighbouring patches actually do it? Put three in a line. One gate tests a single mode of one patch and, on a match, swaps two of the last three sites of its neighbour. The first site is untouched. The [ten-gate sequence](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondPress.lean) frees the leftmost patch for every input with one particle per pair. Running the gates backwards recovers the entire input. The two other patches retain the distinctions lost at the first.

[P] An exhaustive search over this specific set of 36 gates establishes ten as the minimum. Search proceeds from the eight inputs together and backwards from every possible set of eight outputs with an idle first patch. A shorter path would have to meet within the two searched balls of radius five. This is a finite computation, separate from the Lean proof that the circuit works.

A freed cell can conceal a debt. Compare two runs that differ only in its initial contents. If the final local patch is identical and the full evolution is injective, the outputs outside that patch must differ. Record where this difference goes before counting the patch as reusable.

## What the source can actually sustain {#checks}

[T] Feed the released patches to the [address chain](./carrier-choice#supply). The [microscopic realization](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBondMachine.lean) advances by site exchanges and returns the same readings as the self-acting queue through capacity. With $K$ blocks of three prepared patches it yields exactly $2^{K+1}-1$ readings before refusal. For example, eight blocks use 96 sites and yield 511 readings. This counts the address medium and its residuals only. The source, control, readout, energy supply and workspace are additional resources.

The supply comes from a restriction on initial relative positions and the ability to couple previously separate pairs, or from exporting phase information at capture. Neither route creates particles. An indefinitely long experiment still requires access to further material and account of the work performed. The model does not force an isolated universe to have either resource.

[Independent controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_bond_genesis.py) compare the executed Lean circuit against all 4,096 microscopic inputs, including configurations outside the operating sector. Verum checks [two relational implications](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/BondGenesis.vr) and [three finite tests](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/BondGenesisControls.vr) with [separate statement bindings and mutations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/work_contracts.py).

Related mathematical and physical ideas include [factorizations of cycles into transpositions](https://arxiv.org/abs/math/0106039) and [reversible concentration of polarization](https://users.cms.caltech.edu/~schulman/Papers/heat-engine.pdf). The bounds here concern every allowed input, with no probability law and no assumed temperature.
