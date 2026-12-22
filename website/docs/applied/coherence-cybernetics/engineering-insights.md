---
title: Which measurements can guide action?
description: Phase conventions, cycle tests, prediction under composition and the limits of a controller's own telemetry.
---

# Which measurements can guide action?

A phase alarm lights up after an instrument is recalibrated. Has the system changed? An operator needs to know which readings depend on the local reference and which can disagree even when all local tests pass.

## Reading a phase map {#карта-прозрачности}

[D] In a fixed orthonormal frame take a positive semidefinite state $\Gamma$ of trace one. Report populations $\gamma_{ii}$, magnitudes $|\gamma_{ij}|$ and, on nonzero entries, normalized phases $z_{ij}=\gamma_{ij}/|\gamma_{ij}|$. Read the pairwise gap as $g_{ij}=|\operatorname{Im}z_{ij}|$. An absent phase is missing data. Giving it a zero would merge a missing channel with a measured real correlation.

Under a change of phase reference $z_{ij}\mapsto u_i z_{ij}\overline{u_j}$ with $|u_i|=1$, the pairwise gap can take every value from zero to one. A cyclic product $z_{ij}z_{jk}z_{ki}$ stays fixed as the factors cancel. Even in a fixed frame a gap of zero merges the two opposite signs. The map cannot identify a psychological trait or a physical cause on its own.

**Error bound [T].** If $|\widehat\gamma_{ij}-\gamma_{ij}|\le\delta$ and $|\widehat\gamma_{ij}|>\delta$, the true entry is nonzero and

$$
|\widehat g_{ij}-g_{ij}|\le|\widehat z_{ij}-z_{ij}|
\le 2\delta/|\widehat\gamma_{ij}|.
$$

Insert $\gamma_{ij}/|\widehat\gamma_{ij}|$ between the two normalized entries and use the reverse triangle inequality. For a cycle product the error is at most the sum of these edge bounds by telescoping. If this uncertainty spans the alarm threshold, report the ambiguity. [Uncertainty in other indicators](./diagnostics)

## What the cycles tell us {#паттерны}

**[T]** Fix the diagonal, edge magnitudes and hence the graph of nonzero entries. Two phase tables agree up to local phase choices exactly when their products agree around the fundamental cycles of a spanning forest. To see this, choose one root phase per component, then set the other phases successively to make every tree edge positive real. Each remaining directed edge closes a cycle on which the product is now just that edge's normalized phase. Matching the products matches the entire calibrated matrix. This argument also works on disconnected supports.

### A blind spot in seven local checks {#фано-паттерны}

The [Fano triples](./syndrome-calculus#атом-верности) partition all 21 pairs of A, S, D, L, E, U, O into ASL, SDE, DLU, LEO, EUA, UOS, OAD. A complete graph on these vertices has $21-6=15$ independent cycle phases. Checking the seven line cycles misses eight independent directions. The seven checks are independent because no two use the same edge.

Here is a pair of physical state matrices in the stipulated model. Put $1/7$ on each diagonal and $1/49$ on every off-diagonal. In the second matrix reverse the signs on AS and SL in both directions. Each matrix is strictly positive since each off-diagonal row sum in magnitude is $6/49<1/7$. Every pair has gap zero in both matrices. Every Fano triple product is positive. The cycle ASD has opposite sign. A readout of that cycle separates the two states even after arbitrary local phase changes.

For a binary check, flip the signs on all $2^{21}$ subsets of edges in the first matrix. Diagonal dominance still holds. Local sign changes give $2^6$ distinct tables per orbit. Requiring all seven line products positive leaves $2^{21-7-6}=256$ inequivalent sign tables. This count concerns edge signs. The [line-sign code](./syndrome-calculus#калибровочная-теория) uses a different set of variables.

## Predicting a new pair {#цена-обобщения}

**[C]** Assume a task where the sign of a pair is $s_{ij}=v_i v_j$ for unknown node signs. On the observed graph such a representation exists exactly when every cycle product is positive. Necessity follows by cancellation. Sufficiency follows by propagating signs along a spanning forest as above. Provided the model fits, a missing pair has a unique prediction **exactly when its endpoints are connected**. Multiply the signs along any path between them. For different components, reversing all signs at the vertices of one component preserves the observations and reverses the answer.

A tree on seven vertices with six observed pairs predicts the remaining fifteen under this law, yet it cannot test the law. A triangle with one negative edge already refutes it. Hold out a cycle-closing edge, record the prediction before revealing its sign, then test on new connected and disconnected pairs separately. Other composition laws can predict data that defeat sign factorization.

**How many wrong readings can a prediction tolerate? [T]** Allow at most $e$ erroneous observed signs and require the missing pair $ij$ to be predicted on every admissible record. This is possible exactly when every cut separating $i$ from $j$ contains more than $2e$ observed edges. Two node assignments disagree on precisely the edges crossing the set of nodes whose signs changed. If they predict opposite signs for $ij$, this cut separates the endpoints. Above the bound no record lies within $e$ errors of both. Conversely flip one side of a smaller cut and divide the differing edges as evenly as possible between the two assignments to obtain a shared record. A tree therefore loses its guarantee with even one possible error.

### What a wrong command costs {#уверенная-ошибка-хуже-молчания}

A controller can need less than a unique prediction. For each compatible state list the commands that keep every allowed outcome inside the target. The [intersection of those lists](./introduction#feedback) determines whether immediate control is possible. If it is empty, include the cost and transition caused by an extra probe or by waiting. Silence is safe only if the transition law makes it so.

## Testing a forecast {#прогностика}

Under a fixed diagonal generator $H=\operatorname{diag}(\omega_i)$ and $\dot\Gamma=-i[H,\Gamma]$, a nonzero entry rotates by $e^{-i(\omega_i-\omega_j)t}$. Consequently $g_{ij}$ repeats after $\pi/|\omega_i-\omega_j|$ for unequal frequencies and stays constant otherwise. **Every cyclic phase product stays constant**. This motion changes individual readings while leaving the entire phase class unchanged. A measured change in a cyclic product beyond uncertainty refutes this evolution in the specified frame. Commensurate frequencies alone do not guarantee simultaneous zero gaps, since the initial phases must also align.

### Testing an intervention {#коррекция}

[T-257, H] A proposed external signal needs a measured exposure and a coupling law. Specify which rate or phase the intervention changes, the observation window and the predicted effect on an independent outcome. Compare against a control with the same sampling and preparation. A trend in a report can arise from a changed measurement rule alone. [Identifiability](./reconstruction-identifiability)

## Engineering a feedback loop {#глубина}

For each directed channel specify the message, units, writer, reader, maximum delay, missing-value behavior and an independent test of successful delivery. One subordinate per unordered pair of seven roles gives 21 slots. Three complete levels with distinct children give $21^3=9261$ leaves. This counts allocated slots. Shared children, directed links, recursion and time multiplexing change the count.

### Example of an independent check {#воркед-mixnet}

In a relay service, two nodes may both report successful forwarding while a message expires in the queue between them. Compare accepted inputs with independently recorded arrivals by a deadline in a controlled test. Count missing and delayed outcomes along with delivered ones. Such a test measures delivery, leaving any claim about anonymity to a separate protocol.

### What keeps a feedback loop from starting? {#закон-за-полом}

At $\Gamma=I/7$ the commutator vanishes. If the dissipative part also vanishes there and the update gate is closed, this state is stationary for the [specified evolution](./introduction#dynamics). With uniqueness of solutions it cannot leave on its own. Opening the gate still changes nothing if the target coincides with the state. Before attributing a threshold to learning capacity, record whether the actuator could write anything, whether the state changed and whether an independent readout could detect the change.
