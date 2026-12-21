---
sidebar_position: 1
title: Introduction to coherence cybernetics
description: Which distinctions must a controller retain? A safety criterion, two obstructions and a seven-dimensional example.
---

# Coherence cybernetics

A switch has two positions. In one, only the left command keeps the device running. In the other, only the right command works. A lamp glows green in both. The designer knows a safe response to **each state**. An operator who sees only the lamp has no guaranteed response.

Change one detail. A third command works in both positions. The lamp still cannot tell them apart, yet the operator can keep the device running. This is the starting question of coherence cybernetics. **Which distinctions must survive observation, memory and registration for a system to maintain itself?**

## Feedback from the available record {#feedback}

[P] Specify a region $V$ to maintain, which readings $o$ can occur at each state $s$, and the set $T(s,u)$ of possible successors under command $u$. A reading may include memory of previous commands and actual replies. Give a missing signal its own value if the controller can detect it. If there is no event to trigger the next step, [progress itself needs a model](/docs/core/foundations/access-and-risk#scope).

For every reading form two sets. Let $B(o)$ contain all states in $V$ that could have produced it. The second set contains the commands that keep the device going from *every* such state.

$$
K(o)=\bigcap_{s\in B(o)}
\{u\mid T(s,u)\ne\varnothing,\ T(s,u)\subseteq V\}.
$$

**[T]** A deterministic rule $k$ admits a next step for each possible reading and keeps all its outcomes inside the region exactly when $k(o)\in K(o)$ for every such reading. Assume every state in the region supplies at least one reading. The nonempty successor condition excludes a broken actuator that would otherwise pass the subset test. Induction now covers every finite run. This proves preservation at decision times. Recovery from outside, convergence, and safety between samples require further arguments.

A controller must sometimes respect renaming. Swapping the labels on two leads and their readouts should then merely translate the command. If a relabelling fixes the observation, the chosen command must also be fixed. Under the [transport assumptions and exact selection criterion](./sensorimotor#selection), this test on one reading per orbit together with membership in $K(o)$ suffices. Even two equally safe actions can fail it when a swap exchanges them and the lamp stays green.

In [the study of experience](/docs/consciousness/overview#episode) the same issue appears when a participant retains a distinction that a recorder loses. An observer who receives only the registered report must work with the whole set of compatible episodes. A change in what the participant can report need not change what they can use to act.

## When the task itself requires a bit {#one-history}

[P] A lamp repeats $1101000$. A request lists offsets where the lamp must be on. We can wait for a starting phase but must use **one start for the whole list**. A command proposes moving a request from offset 3 to 2. May the controller accept it?

| Current list | After the move | First possible start, counting from zero |
|---|---|---|
| $0,3$ | $0,2$ | $1$ |
| $0,1,3$ | $0,1,2$ | None |

[T] Both initial lists work at phase zero. For the first change, positions 1 and 3 are lit. For the second we need three successive lights, which never occur. A rule that accepts every feasible move must read the extra mark at 1 or its equivalent. A rule allowed to refuse everything can ignore it. [One common history](/docs/core/foundations/common-history#experiment)

[T] Require progress just for an isolated mark. The request $3$ must move, while $0,1,3$ must wait. Insert $0$ and then $1$. At one insertion the decision switches even if the controller may decline some feasible moves. This is a [control bit](/docs/core/foundations/first-bit#condition). Its location can depend on the policy. The proof forces sensitivity to context without specifying a memory circuit.

A further question concerns [future use of a record](./sensorimotor#future-record). Two histories can allow the same command now and require different decisions after one more step. The [measurement protocol](./measurement-protocol#phase-record) gives an example with an exact cost in readings.

## When the next objective changes {#objective}

At a given level list the commands that can still make progress. The [selection theorem](/docs/core/foundations/acquired-observation#goal) gives conditions under which today's failed tests identify exactly the commands that will work one level later. This calls for saving the transition bit before the two possible loads merge. A controller that stores every final position may already have lost the evidence.

There is a network test of the same requirement. In the [two-site contact law](/docs/core/foundations/need-for-development#cycle), a tie in reciprocal choice somewhere permits a two-event cycle on three sites. Test adjacent levels as well as self-contact. Perfect self-application can coexist with indefinite recycling at a fixed level.

A controller can [compare two recoveries](/docs/core/foundations/origin-of-need#race) by advancing both once and stopping on the first ready signal. Count attempts on each side independently when auditing it. If one side gets extra service, the controller may reverse their order.

[Replay without feedback](/docs/core/foundations/internal-value#clock) has an exact cost. For the first seven full-erasure cycles a deterministic controller without an outside clock needs 22 states. Even a perfect record can come from that controller. Perturb the remainder at the same query index to test actual dependence on the reply.

[Measure how long an option can keep winning](/docs/core/foundations/priority-revision#limit). When each recovery step writes once across the pair, every repeat spends at least one unit of the initial lead. A longer run rules out this wiring and timing together. Log the pre-probe traces, recovery contacts and first tie separately.

[Before compressing a controller’s memory](/docs/core/foundations/evaluation-criteria#experiment), test both its current decisions and how they change after a new contact. Log which two signals belonged to the same encounter. Storing each maximum independently can invent a capability. An unchanging test suite can eventually miss every reversal.

[Before reusing a decision](/docs/core/foundations/principle-revision#review), try to break it by adding one elementary demand to each stored test. Keep both the failed substitution and the new obligation it reveals. This local check suffices when those elementary operations generate all the allowed loads and the initial test remains available.

[Check the deadline](/docs/core/foundations/continuation-goal#conflict) before attributing a change of goal. A device can appear to sacrifice its own future when the same receiver would have started after one recovery cycle. Record the time of the read and both outputs.

Test the choice on two hidden initial loads with the same controller. A preset alternation can yield unbounded progress on both. Require each move to change a site and retain the possibility of reverse action and the correct first moves diverge. These are different engineering specifications.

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
