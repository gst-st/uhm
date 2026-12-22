---
title: What triggers the next step?
description: An exact learning criterion that separates access to a reading from the ability to continue after a refusal. The minimum number of inputs exposed to a refusal.
---

Imagine a device with a single lamp. A command has no effect. The lamp stays on. **What tells the device to send the next command?** A researcher can check a clock. A device driven solely by changes in its own position will wait forever.

This matters for the choice between seven and fifteen positions. Keep every entry in the action table fixed. Changing how the next step is triggered can change what the device is able to learn.

## What a comparison can access {#scope}

[P] Work in the [finite Actica and Autogeny sector](./admission-of-actions#scope). Observational equals can replace each other in either slot of the action. Commands are distinguishable at each input, self-application preserves the class, and transportable binary questions separate classes. Two distinct commands have agreed in opposite orders on at least one input. On a set of positions $X$ of size $N$ we have
$$
L=\{p,q,p\star q\},\qquad A(x)=[p\star(q\star x)=q\star(p\star x)]=[x\notin L].
$$

The table is known. Any position outside the line is initially possible. As in the [private prediction task](./private-observation#contract), after finitely many probes the device must predict the next reading for every successful command from its final position. It receives no advance list of successful commands.

Specify two kinds of access [P].

- **Reading.** Given a closed set of names $S\supseteq L$, the device may compare arbitrary expressions built from these names and the current position. The position can appear repeatedly in both slots. Only Boolean answers leave the evaluator. They are available initially and after each event.
- **Progress.** Any command may be issued. A change in the joint state triggers the next step. Commands in $R$ also toggle an auxiliary bit. The device sees neither its value nor a refusal flag. There is no independent timeout.

[T] At a refusal $u=x$ every readout of position alone stays fixed. The toggle supplies an event even then. For either initial phase,
$$
(x,h)\longmapsto(u\star x,h\oplus[u\in R]),\qquad
\text{tick}\iff u\ne x\ \lor\ u\in R.
$$
Without a separate change, the requirement to finish the experiment forces each probe to succeed. A device capable of timing out already has another source of events.

## The exact boundary {#criterion}

[T] Close the readable names and the commands with an extra event under the action. Write $T=\langle S\cup R\rangle$. The condition for a finite exact predictor $\mathcal{P}$ is
$$
\mathcal{P}\quad\Longleftrightarrow\quad N=7\ \lor\ T=X.
$$
For an arbitrary nonempty closed stage in place of the line, with a reading that detects its exterior, the first alternative becomes $N=2|L|+1$.

**Why the boundary holds.** Two positions have the same complete record of passive comparisons exactly when they coincide or both lie outside $S$. A renaming preserving the action and fixing every available name can send any outsider to any other. Such a renaming preserves all equalities of expressions. Inside the named set, a singleton equality test suffices.

Consider all positions outside $T$. A command from the exterior would leave one of them without an event. An internal command permutes the exterior, preserving the entire uncertainty. This argument applies at every depth of the decision tree. A common forecast on the remainder requires it to lie in one [orbit of the line](./private-observation#criterion). If $t\in T\setminus L$ and $z\notin T$, then $z$ and $z\star t$ are outsiders in different orbits. For $T=L$ a single outside orbit gives exactly seven positions.

**How to attain it.** The device can immediately identify a readable name. Suppose a detector already predicts on a generated stage and returns to its input on a miss. Add a command $u\in R$ outside that stage. On a miss, issue it and check whether the new position is recognized. If not, issue $v=u\star b$ with anchor $b\in L$. If the first command refused, this takes the device onto the line. If the position is still unrecognized, undo the second command and run the old detector on the translated input. It recognizes the rest of the new layer. On a further miss, undo the first command. Iterating this construction yields a finite experiment.

## Why a reading and a name differ {#signal}

[T] Every transportable bit expressible by comparisons on a proper set of names is constant inside it. A command taking one insider to another also acts between two outsiders. There the answer stays the same. Transport of equality forces the same behavior inside. The only possible nonconstant bit is membership up to complementation, and it is transportable exactly when $N=2|S|+1$.

At fifteen positions, one independent new name extends the line to seven. The resulting membership bit cannot distinguish two commands on the line. A [supplied transportable reading](./private-observation#signal) that separates two of them already enables safe learning. Computing such a reading by comparisons alone requires names generating the whole sector. Routing a raw expression value to the actuator also changes the device. For instance, command $u=p\star x$ sends an outsider to $p$, and reading its label reveals $x=p\star u$.

A refusal that leaves the lamp unchanged need not be a free observation. Register three possible costs separately. The detector can miss the event, the next command can fail to launch, and the preparation can become unavailable. Counting affected inputs below prices only the last risk when each exposure carries a specified weight. If the trial simply hangs, assigning the refusal a bit would add an instrument.

## How many refusals are necessary? {#risk}

Now every attempt triggers a response. The device sees only the pair reading. Require exact prediction and restoration on **every** input. Protect a designated set $B\subseteq X\setminus L$ from any refusal.

[T] Such an experiment exists exactly when the protected set contains at most one entire outside orbit. At most one refusal per run suffices. With an initial message, apply the criterion separately to the protected inputs giving each possible answer. Even a false message leaves the constructed program accurate and restores the input. It can cost the guarantee of zero refusals.

To test an orbit, pick its representative $u$ and use the same partner $v=u\star b$. The table gives the full words including the return.

| First disagreement | Commands | Inference | Refusals |
|---|---|---|---|
| After the first command | $uu$ | In the target orbit | 0 |
| After the second | $uvv$ | Started at the representative | 1 |
| Agreement both times | $uvvu$ | In another orbit | 0 |

Test one unprotected representative per orbit except one. Infer the remaining orbit by elimination. Two fully protected orbits would make [refusal-free learning impossible](./private-observation#criterion) even without restoration.

[T] For nonnegative integer weights on inputs, sum the minimum weight in each outside orbit and subtract the largest minimum. With unit weights the smallest number of inputs incurring a refusal is $(N-7)/4$. At fifteen this is **two inputs out of twelve**. The probability depends on the preparation distribution.

The [discriminating test](../../reference/falsifiability#clock-test) separates readings, event delivery and restoration. All thirteen Actica conditions admit the fifteen-position table. Ruling it out by observation requires independent evidence for the access restrictions, the event mechanism and exact prediction on all inputs. The table assigns no physical damage to a refusal.
