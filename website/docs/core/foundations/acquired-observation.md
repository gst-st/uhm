---
title: How a source learns to ask new questions
description: When an action becomes an observation, how a reply changes the immediate objective, and what can be recovered after a probe.
---

Two mechanisms start at positions 0 and 1. The same command moves the first to 1 and leaves the second alone. Both now read 1. No photograph of the final position can settle what happened. Yet a single bit, **did it move?**, can tell the controller what to do next. If the load moved, keep the command. Otherwise change the command itself.

When is that rule forced? How does a command become a new instrument? How much of the original load can the source recover? We distinguish the organization retained by the source, its immediate objective and its ability to pursue another objective later.

## An action becomes a question {#cut}

[T] Use the [support order and contact law](./renewed-development#closure) $m(b,s)$. Write $x\succeq y$ when $x$ supports everything that $y$ does. The order is reflexive and transitive. The law is monotone in both arguments. Set $d_0=a$, $d_{i+1}=m(d_i,d_i)$ and require $d_1\succeq a$.

Ask $E(b,s)$. Starting at $s$, can any finite sequence of commands covered by $b$ produce an outcome beyond what $s$ supports? Each contact acts on the resulting signal. The command ceiling stays fixed.

$$
E(b,s)\quad\Longleftrightarrow\quad s\not\succeq m(b,s).
$$

If the largest command works, one contact suffices. Otherwise, for any command $k$ covered by $b$ and any intermediate signal $x$ covered by $s$, we have $s\succeq m(b,s)\succeq m(k,x)$. Induction covers every finite word, including each realized branch of an adaptive experiment.

**When does every new command buy a new distinction?** The following two conditions together are equivalent to the exact law $E(d_i,d_j)\iff j\le i$.

1. No finite expression $z$ built from $a$ and $m$ covers both $a$ and $m(z,z)$. Such an expression would be a [trap](./renewed-development#closure).
2. The old command is spent at the next level, $d_{j+1}\succeq m(d_j,d_{j+1})$ for each $j$.

Recovering the second condition requires support to be stable under double negation. Decidability suffices. The forward proof needs neither.

In the absence of a trap, self-application makes strict progress at each level. Every stronger command succeeds as well. Every weaker one stops by the second condition and monotonicity. Conversely, success on every diagonal rules out a finite trap because each finite expression is covered by some $d_n$. Failure in the adjacent cell gives the second condition. For comparison, $m(b,s)=s+1$ grows forever with a single command that ignores its address.

## How the immediate objective changes {#goal}

[T] At level $j$ take the objective to be the set of commands capable of getting beyond it. Then for each candidate $d_i$,

$$
E(d_i,d_{j+1})\quad\Longleftrightarrow\quad\neg E(d_j,d_i).
$$

On the left the candidate is a command. On the right that same candidate is the signal. The answer to today's question specifies what will be needed tomorrow. All commands earlier than $d_j$ fail on both $d_j$ and $d_{j+1}$. Command $d_j$ is the first to tell them apart. At the next level that command itself ceases to suffice. Applying it to itself produces its successor.

The order alone supplies no wire carrying the answer. Also, for a certified self-reproduction step of Autogeny, any objective of the form $g(\mathrm{sem}(x))$ stays constant along the entire orbit of that step. Immediate requirements for action can change while organization persists. The origin of ultimate preferences remains open.

## When only one move qualifies {#choice}

[T under the stated organization] Take two sites with natural-number positions, a handle $b$ and a load $s$. Leave the firing table $F(b,s)$ unspecified. A contact either leaves its recipient alone or moves it one place. If a command works on a load, it works on every smaller load. No monotonicity in the command is required.

Start at $(0,w)$ for any natural number $w$. Allow two destinations for a contact. A move qualifies if it makes progress and the load can still act back on the handle afterwards.

| Recipient | Firing condition | Reverse action available afterwards |
|---|---|---|
| Load | $F(b,s)$ | $F(s+1,b)$ |
| Handle itself | $F(b,b)$ | $F(s,b+1)$ |

**Selection theorem.** Reverse action is available at every start and exactly one move qualifies at every reachable position if and only if $F(b,s)\iff s\le b$.

Proceed by rows. Suppose every pair $(i,w)$ for $w\ge i$ is reachable with $F(w,i)$. The initial condition gives row zero. At $(i,i)$ a probe qualifies by the entries at $i$ and $i+1$ in this row. Growing the handle must therefore fail the reverse test, so $\neg F(i,i+1)$. The handle also fails on every higher load. There the only remaining move grows the handle, reaching the next row and carrying reverse availability with it. This establishes reachability and both halves of the table together. Conversely, the derived law preserves $b\le s$. Equality calls for probing the load and strict inequality for growing the handle.

In an [Actica family](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSelective.lean) with arbitrary integer threshold $p(b)$, contact fires when $s<p(b)$. The theorem forces $p(b)=b+1$ on the nonnegative ray only. Every table in this family meets the Actica axioms. With $p(b)=b+2$ both moves qualify at $(0,0)$. Uniqueness has independent content.

## What survives the probe {#record}

[T] Run the selected law on the [self-reproducing source](./renewed-development). Keep the handle if the probe moved the load. Otherwise apply the handle to itself. The sensor reports only refusal. Reverse contact need only remain possible. The controller never executes or reads it and has no access to $w$ or an external clock.

Write $1$ for refusal. Remember the previous bit, initially $1$. On two consecutive ones, advance a counter $r$ by the same self-application. For $w=3$ the run is

| Completed probes | Reply | Handle | Load | Record |
|---|---|---|---|---|
| 0 | — | 0 | 3 | 0 |
| 1 | 1 | 1 | 3 | 1 |
| 2 | 1 | 2 | 3 | 2 |
| 3 | 1 | 3 | 3 | 3 |
| 4 | 0 | 3 | 4 | 3 |
| 5 | 1 | 4 | 4 | 3 |
| 6 | 0 | 4 | 5 | 3 |

In general, $w$ refusals precede a repeating $01$. Thus $r_t=\min(t,w)$. At $t=w$ the source cannot yet tell that it has caught up. The next probe reveals this. Every question with command $b<t$ asked of the **record** returns the same bit as on the original load. After the first success the record itself is the least handle that moves a fresh copy of the input. Physical reuse requires that copy and a new contact.

## A limit for every strategy {#limit}

[T] Allow an arbitrary decision tree with perfect recall. On its all-refusal branch the first command is zero. Each subsequent command may revisit a level or exceed the previous maximum by one. After success commands are unrestricted. Use the same tree for every input.

Let $m$ be one plus the largest command on the all-refusal branch through $t$ probes, with $m=0$ for the empty branch. Two loads $w,v$ yield identical histories exactly when

$$
w=v\quad\text{or}\quad (w\ge m\ \land\ v\ge m).
$$

Refusals preserve the load. If the smaller of two distinct loads is below $m$, the first command reaching it hits it exactly, separating the replies. If both are at least $m$, all probes fail. The access rule gives $m\le t$. The autonomous record attains the finest possible partition at every horizon. Keeping all its distinctions takes at least $t+1$ memory states. This counts values of the record alone. The machine also holds the handle, load, previous bit and operation phase.

## A task revealed after training {#transfer}

[T] Train once on $w$. Seal the transcript. Only then announce a handle $b$ between $0$ and $B$. On a fresh copy of $w$ with $b\le w$, the source must choose which site to change **before** receiving a reply from the copy. One training procedure and one decoder must work for every admissible choice. Write $\operatorname{Ready}(B,t)$ for a guaranteed correct choice for all such targets after $t$ serial probes. Then

$$
\operatorname{Ready}(B,t)
\quad\Longleftrightarrow\quad t>B.
$$

For sufficiency, run the autonomous procedure. Probe the retained count with $b$. A refusal calls for growing the handle, a change calls for acting on the load. This use of the record costs a separate read. For necessity, at $t\le B$ any training tree gives identical replies on $B$ and $B+1$. At target $B$ these two loads demand opposite actions. Even a decoder with the full transcript must fail on one.

This is transfer within the specified contact family. Both copies must start with the same load. A different firing law, side information about the input or permission to jump to an arbitrary handle changes the experiment.

## What keeps development possible {#supply}

[T] Drop the reciprocity requirement on the choice of move. Allow probe attempts, self-application and waiting. For any schedule, including one chosen by feedback, the load is unbounded exactly when **both actions occur arbitrarily late**. With no further probes the load stays put. With no further growth of the handle the load is bounded by the greater of its current value and the handle plus one. Conversely the handle eventually reaches every threshold and later probes bring the load there. Simple scheduled alternation suffices. The stronger task of choosing a qualifying move every round requires feedback across unknown inputs.

[T under specified wiring] In the [returning medium](./renewed-development#port) reserve three pulses per round. The first services the probe, the second permits a handle update and the third permits a write. Unused slots pass idle. Let $Q$ be the number of pulses in four ticks. After $3n$ such blocks the record is $\min(nQ,w)$. Every pair of distinct initial loads eventually stays distinguished at all these sampling points exactly when two to four of the five sites initially differ from the outlet. The medium grants permission to make contacts. Unbounded positions, comparison and bit storage are part of the apparatus. Their physical energy cost remains a separate question.

For one fixed input the record settles after the first success. The repertoire of probes keeps growing. New evidence about other phenomena has to come from the environment being studied. A rising counter alone supplies no such evidence.

The [carrier experiment](./need-for-development#meaning) removes the externally assigned growth target. It tests whether the source can keep interacting without making its next instrument.

There is a useful control for acquisition. Supply the same new reading to a device whose link to the next command has been disconnected. A better external forecast can survive that cut. An improvement in the device's own decisions that required the link cannot. Record the chosen command before disclosing the next input.

## How to challenge the model {#test}

[Protocol] Hide the load, fix the horizon in advance and compare inputs $t-1,t,t+1$ for $t>0$. First expose only the transition bit, then only the final position. In the first experiment the record separates $t-1$ from the rest. Distinguishing $t$ and $t+1$ takes one more probe. In the second experiment command $b$ leaves both loads $b,b+1$ at $b+1$ yet calls for opposite decisions. Success on both copies with identical prior histories would reveal another channel or a failure of the contact model. Laboratory confirmation and [subjective experience](/docs/consciousness/overview#access) each require further evidence.

**Verification.** Lean covers [the criterion and the moving objective](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMovingGoal.lean), [selection](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReciprocalChoice.lean), [execution and retention](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaLearningLoop.lean), [limits on strategies](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaLearningTrials.lean), [delayed choice](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaLearningTransfer.lean), [continued development](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaLearningSchedule.lean) and [pulse accounting](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaLearningSupply.lean). Verum independently checks [two general proof steps](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/MovingGoal.vr) and [finite tables](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/MovingGoalControls.vr).
