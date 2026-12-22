---
sidebar_position: 1
title: Introduction to coherence cybernetics
description: How to choose a safe command, test whether feedback matters and find the memory that changes which device keeps running.
---

# Coherence cybernetics

A switch has two positions. In one, only the left command keeps the device running. In the other, only the right command works. A lamp glows green in both. The designer knows a safe response to **each state**. An operator who sees only the lamp has no guaranteed response.

Give the operator a third command that holds the switch in either position indefinitely. The lamp still cannot tell the positions apart, yet the operator can keep the device running. **Which distinctions does the task require the controller to retain?**

To answer, start with the commands and their actual consequences. Then ask what information reaches the controller in time. The distinction may lie in the [current reading](#feedback), a [previous reply](#one-history) or a [record hidden from an observer](#objective). The [seven-dimensional example](#что-такое-кибернетика-когерентности) shows how even exact numerical indicators can lose it.

## Feedback from the available record {#feedback}

[P] Specify a region $V$ to maintain, which readings $o$ can occur at each state $s$, and the set $T(s,u)$ of possible successors under command $u$. A reading may include memory of previous commands and actual replies. Give a missing signal its own value if the controller can detect it. If there is no event to trigger the next step, [progress itself needs a model](/docs/core/foundations/access-and-risk#scope).

For every reading form two sets. Let $B(o)$ contain all states in $V$ that could have produced it. The second set contains the commands that keep the device going from *every* such state.

$$
K(o)=\bigcap_{s\in B(o)}
\{u\mid T(s,u)\ne\varnothing,\ T(s,u)\subseteq V\}.
$$

**[T]** A deterministic rule $k$ admits a next step for each possible reading and keeps all its outcomes inside the region exactly when $k(o)\in K(o)$ for every such reading. Assume every state in the region supplies at least one reading. The nonempty successor condition excludes a broken actuator that would otherwise pass the subset test. Induction now covers every finite run. This proves preservation at decision times. Recovery from outside, convergence, and safety between samples require further arguments.

What if the third command works **once**? It leaves the switch untouched but spends the only reserve pulse. After that the two positions again require opposite commands. If the lamp stays green, the operator can guarantee only one step from a charged start. If it shows the position after the pulse, the operator can keep applying the correct command. This [test on successive readings](./sensorimotor#safe-horizon) also works when we know only a set of possible starting states.

A controller may also have to respect renaming. If exchanging two leads and their labels leaves the reading unchanged, the chosen command must then survive that exchange. Even two equally safe actions can fail this test when the swap exchanges them and the lamp stays green. [Exact selection criterion](./sensorimotor#selection)

In [the study of experience](/docs/consciousness/overview#episode) the same issue appears when a participant retains a distinction that a recorder loses. An observer who receives only the registered report must work with the whole set of compatible episodes. A change in what the participant can report need not change what they can use to act.

## When the task itself requires a bit {#one-history}

[P] A lamp repeats $1101000$. A request lists offsets where the lamp must be on. We can wait for a starting phase but must use **one start for the whole list**. A command proposes moving a request from offset 3 to 2. May the controller accept it?

| Current list | After the move | First possible start, counting from zero |
|---|---|---|
| $0,3$ | $0,2$ | $1$ |
| $0,1,3$ | $0,1,2$ | None |

[T] Both initial lists work at phase zero. For the first change, positions 1 and 3 are lit. For the second we need three successive lights, which never occur. A rule that accepts every feasible move must read the extra mark at 1 or its equivalent. A rule allowed to refuse everything can ignore it. [One common history](/docs/core/foundations/common-history#experiment)

[T] Require progress just for an isolated mark. The request $3$ must move, while $0,1,3$ must wait. Insert $0$ and then $1$. At one insertion the decision switches even if the controller may decline some feasible moves. This is a [control bit](/docs/core/foundations/first-bit#condition). Its location can depend on the policy. The proof forces sensitivity to context without specifying a memory circuit.

Sometimes the evidence disappears during the move. In the [experiment with two loads](/docs/core/foundations/acquired-observation#record), recording whether the probe moved preserves a distinction lost in the final position. A controller that must [reuse a record](./sensorimotor#future-record) needs a way to update it from the command and the actual reply. The [clock experiment](./measurement-protocol#phase-record) counts how many readings suffice even with errors.

## When the next objective changes {#objective}

A device has one pulse. It can use it to recover or send it to another device. Tomorrow one of them will have to answer a question whose answer is still unknown. Test each device separately by varying the future input and checking whether its answer can change. A stopped device can emit a strong signal yet [fail this test](/docs/core/foundations/continuation-goal#signal).

[P] Give a fresh receiver a single chance to start at output level 5. The source is ready at level 4. Keeping the connection resets its output to zero, then recovery adds one per step up to 5. Opening the connection before contact gives an immediate output of 5 and stops the source for good.

| When the receiver samples | Keep the connection | Open the connection |
|---|---|---|
| Immediately | Only the source can answer later | Only the receiver can answer later |
| After five recovery steps | Both can answer later | Only the receiver can answer later |

[T] At the first deadline choosing who can still answer is unavoidable. At the second the source can serve both aims. The [general deadline criterion](/docs/core/foundations/continuation-goal#conflict) explains why the timing and the identity of the responding device belong in the record. If we record only the eventual arrival of one ready device at level 5, we cannot tell which action was taken.

What makes the choice change **at the same deadline**? In the [memory exchange experiment](./measurement-protocol#memory-swap) the source follows exactly the same visible trajectory on two runs. Exchanging only the hidden counters reverses the decision. The operational change of goal is a change in whose future responses are protected. A fixed rule acting on a changing memory explains the entire effect. We have no evidence here for a change in the rule itself or in ultimate values.


## A seven-dimensional example {#что-такое-кибернетика-когерентности}

[D] In one UHM realization let $f_j$ be the seven orthonormal Fourier vectors in a fixed frame, with entries $f_j(k)=e^{2\pi i j k/7}/\sqrt7$. Prepare

$$
\rho_j=\tfrac12 I/7+\tfrac12 |f_j\rangle\langle f_j|,
\qquad j=0,\ldots,6.
$$

Every diagonal entry is $1/7$ and every off-diagonal magnitude is $1/14$. Each state has eigenvalues $4/7,1/14,\ldots,1/14$. Using [the definitions](./definitions) gives

$$
P=5/14,\qquad R=2/5,\qquad \Phi=3/2,\qquad
\mathrm{Coh}_E=8/35,\qquad D^{7D}=83/35.
$$

All seven pass the same four numerical tests **when the declared differentiation measure is the seven-dimensional proxy**. An entropy-based extension would need its own readout. Choose the narrower task of keeping the preparation inside $V=\{\rho_0,\rho_1\}$. The two allowed unitary commands permute the Fourier vectors.

| Command | From $\rho_0$ | From $\rho_1$ |
|---|---|---|
| Swap vectors 1 and 2 | $\rho_0$ | $\rho_2$ |
| Swap vectors 0 and 2 | $\rho_2$ | $\rho_1$ |

**[T]** A display of all five numbers above merges the two columns of the table. The commands have disjoint safe domains within $V$. Every word of these swaps still produces the very same displayed numbers. Even [adaptive questions](/docs/consciousness/foundations/phenomenal-distinction#adaptive) using only this display cannot recover the initial index. If an independent preparation register supplies the correct index, choosing the swap that fixes it preserves the state indefinitely.

Could a new instrument help? On fresh preparations a measurement of $|f_0\rangle\langle f_0|$ gives a positive response with probabilities $4/7$ and $1/14$ respectively. The laws differ, yet both outcomes occur under either preparation. No finite series of these independent binary readings guarantees the correct command. In this experiment reliable preparation labels and statistical evidence carry different guarantees. The two-state target is a design choice. If the task were only to remain among all seven states, either swap would work.

## Where the evolution equation enters {#dynamics}

[D] A continuous-time model can supply transitions for the general feedback test. One family of controlled laws is

$$
\dot\Gamma=-i[H_u,\Gamma]+\mathcal D_u(\Gamma)
+a_u(\Gamma)\bigl(M_u(\Gamma)-\Gamma\bigr).
$$

Choose a Hermitian generator, a dissipative law, a nonnegative rate and a target state. Under [the stated regularity and preservation hypotheses](./theorems) the evolution stays in the density domain. The purity contribution of the last term is $2a_u(\mathrm{Tr}(\Gamma M_u(\Gamma))-P)$. It can have either sign. The name “regeneration” supplies no guarantee that the selected region survives.

Specify how long the command acts and which disturbances, measurement effects and timing errors can occur. Include their outcomes in $T$. If safety is required throughout the interval, exclude every command with a trajectory leaving the region even once. Use [trajectory bounds](./stability) to justify this step. Only then can [a numerical implementation](./implementation) be judged against the same task.

## How to test a proposed controller {#test}

1. Fix the task region and the actual inputs available at decision time. Keep independent labels for scoring.
2. Collect complete transitions for a finite model, or justify bounds on unobserved possibilities. A missing transition in a sample does not prove impossibility.
3. Compare the full record, the proposed display and a deliberately merged display. Record an incompatible class or the actual common commands. Repeat after admissible relabellings.
4. Test the chosen rule on new trajectories. A single permitted step leaving the region refutes a universal guarantee. A finite series of successes alone cannot establish it.

[Axiomatics](./axiomatics) distinguishes the model inputs from consequences. [Model theory](./model-theory) asks when a reduced description still predicts interventions. [Diagnostics](./diagnostics) treats uncertain reconstruction. [The empirical programme](/docs/consciousness/empirical/overview) addresses the further assumptions needed to connect a model to experience.
