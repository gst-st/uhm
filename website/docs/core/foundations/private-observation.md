---
title: What can a comparison learn on its own?
description: When a comparison can learn without risking a refusal, when a single initial answer suffices, and why the difference matters at seven and fifteen positions.
---

Two observers see the same reading. Both know the action law and remember everything they have seen. The first may try any command, including one that might leave the position unchanged. The second must guarantee before each probe that it will move the source. **This single difference can let the first observer learn to predict in a sector of fifteen positions while the second remains uncertain indefinitely.**

[T] Both protocols are compatible with the thirteen Actica conditions and Autogeny observation closure. Forbidding shared memory still permits fifteen positions. A bound of seven follows from a requirement on **how an observer starts learning**, even with unlimited private memory.

## What counts as learning {#contract}

Keep the [finite sector assumptions](./admission-of-actions#scope) [P]. Compare the two orders of distinct commands $p,q$. By the [line law](./internal-selection#selection),
$$
L=\{p,q,p\star q\},\qquad A(x)=[p\star(q\star x)=q\star(p\star x)]=[x\notin L].
$$
Assume a repeatable comparison readout that leaves the position unchanged. The finite action table and the command names are known. The current position is hidden. Success changes its class. Command $u$ refuses exactly at $x=u$.

Initially the two orders agree. The observer knows only that the position lies in $B\subseteq X\setminus L$. Each probe may depend on the entire private history and must succeed at every position still possible. After finitely many probes the observer must give the correct next reading for each command that would succeed. The final position may differ from the initial one. Predicting refusal is outside the task. Providing the list of successful commands in advance would identify the position by the single missing name.

## Which uncertainty can never be resolved? {#criterion}

Two positions belong to the same group, or orbit, if one can reach the other using commands on the line. For an outside position,
$$
C(x)=\{x,p\star x,q\star x,(p\star q)\star x\}.
$$
Positions within an orbit have the same [predictive memory](./internal-selection#memory) on successful moves. Positions in different orbits can be distinguished by a command that succeeds at both. Call an orbit full when every one of its positions is still possible.

**Criterion [T].** Learning with guaranteed success of every probe is possible exactly when
$$
\#\{C(x)\mid x\notin L,\ C(x)\subseteq B\}\le 1.
$$
Each orbit counts once. The proof extends to any nonempty closed stage in place of the line, with the sensor reporting whether the position is outside that stage.

**Necessity.** A command from a full orbit would refuse at one of its possible inputs. Every safe command takes the entire orbit to a full outside orbit, possibly itself. Successful transport preserves and reflects membership in the same orbit. Entering the line would require a command from the orbit itself. The reverse move supplies every preimage in the transported orbit. Thus two different full orbits stay distinct and keep giving the same reading. In every finite decision tree they reach the same answer despite requiring different forecasts.

**Sufficiency.** In each incomplete outside orbit pick one excluded position $u$. Its command is guaranteed to succeed. The next reading is disagreement exactly for inputs from the orbit under test. Repeating the command succeeds again and restores the starting position. The first hit identifies the orbit. If every test misses, only the one possible full orbit remains. If the initial reading was disagreement, the observer can immediately initialize the predictive memory shared by positions on the line.

## Why seven appears {#start}

[T] If the initial agreement was the only information, then $B=X\setminus L$. All outside orbits are full. Their number is $(N-3)/4$ for $N=|X|$. At least one exists by the premise of the experiment. Hence **learning to predict from agreement alone without risking a refusal is equivalent to having seven positions**. No single-bit update law was assumed.

At fifteen positions, agreement leaves three orbits of four. Two preparations with ten possible inputs each can differ in whether the observer can learn.

| Prior information | Full orbits | Guaranteed prediction possible |
|---|---:|---|
| Agreement only | 3 | No |
| Two positions excluded in one orbit | 2 | No |
| One excluded in each of two orbits | 1 | Yes |

The [discriminating experiment](../../reference/falsifiability#private-test) holds the number of possible inputs fixed.

## A single reading before exploration {#signal}

Allow the observer to read an extra binary question $f$ once and then disconnect it. Apply the criterion to each possible answer. Each answer class may contain at most one whole outside orbit.

For a [transportable question](./generation-of-seven#information) there is a simpler test [T]. On successful moves a given command either preserves every answer to the question or flips every answer. Write $\operatorname{Learn}(f)$ for the ability to learn after one reading. Then
$$
\operatorname{Learn}(f)\quad\Longleftrightarrow\quad
N=7\ \lor\ \exists i,j\in L:\ f(i)\ne f(j).
$$
If the question distinguishes two points on the line, the command connecting them flips its answer inside every outside orbit. Either answer immediately rules out part of every orbit. If the question is constant on the line, all line commands preserve its answer. In a larger sector there are at least three outside orbits, so two must have the same answer.

Every separating family of transportable questions contains a question distinguishing $p$ from $q$. One reading of a well-chosen question therefore suffices even in arbitrarily large finite sectors. Separation guarantees the existence of the question. The observer also needs a channel to read it [P].

**Two equally frequent signals.** In the fifteen-position control table, indexed from zero, actions combine one-based names by bitwise XOR except at a refusal on equal inputs. For the pair 0 and 1 the line consists of 0, 1 and 2. Take the lowest and third-lowest bits of $x+1$. Over the entire table each bit gives eight ones and seven zeros. The lowest bit varies within every outside orbit. The third is constant on the line and gives two whole outside orbits the same answer. Only the lowest bit enables learning. What matters is how a distinction cuts across the action orbits.

What lets a device continue after a refusal? For a [device triggered by change](./access-and-risk#criterion), one criterion covers both what the device can distinguish and which commands produce events even at a fixed point.

A risk guarantee must be checked before each probe. The permissible menu is the intersection of commands that move every state still compatible with the record. A run without refusals does not establish that this intersection contained the command chosen. Replay the same decision against each compatible preparation.

## What changes with the protocol? {#protocols}

- **Attempts allowed.** For every ordered pair of commands $a,b$ execute $a,b,b,a$. Each block restores the position. Words of length at most two distinguish every two positions using any nonconstant question. A single schedule of $4N^2$ attempts collects all these witnesses without resets or a refusal flag. Each pair keeps its own record. For fifteen positions this gives an upper bound of 900 attempts [T].
- **Restricted commands.** If only a closed stage $S$ containing the line is available, all positions outside it give identical histories. When agreement occurs inside the stage, each inside position is distinguishable. If the stage is the line itself, only membership can be distinguished [T].
- **Immediate prediction.** Without a private history the pair can request current readings from other pairs in addition to its own reading. For an outside command in a sector larger than seven, exactly two extra readings are needed in the worst case. On success,
$$
A_{pq}(u\star x)=[A_{pu}(x)=A_{p,\,u\star q}(x)].
$$
One extra pair cannot suffice even if chosen using the command and the local answer. A refusal requires retaining the previous reading. Applying this rule to attempts therefore requires knowing whether the move succeeded [T].

Autogeny closes the declared observation family under permitted continuations. That closure does not require prediction to start from agreement alone or each exploratory command to be guaranteed to succeed. Access and risk must be tested in the source before inferring a bound of seven.
