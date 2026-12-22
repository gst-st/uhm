---
title: How a source revises its rule of judgment
description: How a failed substitution changes the tests a source considers binding, why each review ends, and how two equally accurate rules can disagree after one shared encounter.
---

Two devices have acquired the same abilities. Ask either one which actions can replace which others. They agree on every answer and both are right. Give them **one identical new experience**. Before their next review, they will disagree on two decisions. What had differed all along was the evidence each device required before it would authorize a substitution.

We can follow the source as it discovers a flaw in its own rule. We will show why reviews keep recurring and why each one ends in finite time.

## What is the source promising to preserve? {#promise}

Suppose the source authorizes $u$ in place of $v$. Another task used to fit alongside $v$. Must it still fit after the switch? Merely checking that both offers work on their own can miss the conflict.

[P] Keep the [recovery mechanism](./evaluation-criteria#contact). A contact advances a receiver by one while its level does not exceed that of the sender. Encounter $i$ yields a record $(i-a,a)$, where $a$ is the amount retained. The first component measures the recovery before the final advance. Both components come from one encounter. A history $r$ holds one record per level starting at zero. Its joint capacity satisfies

$$
C_r(p,q)\iff\exists(x,y)\in r,\quad p\le x,\ q\le y.
$$

[T] This has a direct test. **One record** lets two fresh pairs make two changes each. That already suffices to keep any finite number of changes possible on each pair under suitable further control. If the condition fails, every record leaves at least one pair unable to make its second change.

[P] The source keeps its experience $r$ separate from a list $W$ of extra demands under which it undertakes to check substitutions. Initially it tests the offers in isolation, $W=\{(0,0)\}$. Its rule is

$$
u\succeq_{W,r}v\iff
\forall z\in W,\quad C_r(v+z)\Rightarrow C_r(u+z).
$$

Read the left side as “$u$ may replace $v$”. Addition acts component by component. Initially every pair of feasible offers is interchangeable. Extending $W$ can revoke an approval **while the entire history stays fixed**. One new obligation applies to every pair of offers, including ones never proposed before.

## How a new obligation arises {#review}

[P] The source can repeat an action on a copy, distinguish success from refusal and address either input separately. A self-contact advances level $i$ to $i+1$. For each stored test it tries this on each input in turn. At each resulting load $z$ it asks whether an approved substitution would cause a failure.

- On finding one, the source adds $z$ to its binding tests. The history $r$ stays fixed. Every proposal is now judged under the revised rule.
- If no such failure occurs, the source admits the next encounter. Now $r$ changes and the test list stays fixed.

Search order can affect which test is learned first. The implementation starts with the newest test and the first input. The offer search is finite. With the zero test present, both offers involved in any failure must be feasible in isolation, so the source need only enumerate what its records support.

**First failure.** After encounters $(0,0)$ and $(1,0)$ the initial rule allows $A=(1,0)$ to replace doing nothing. Now try to fit one more $A$ alongside. The original plan succeeds. The replacement would require $(2,0)$. The source records the extra demand $(1,0)$ and withdraws the approval. No ability has been lost.

## Why a one-step check suffices {#closure}

[T] With the zero test present the following conditions are equivalent.

1. Neither elementary shift of any binding test exposes a failure.
2. Every approval can be reused after either elementary shift of both offers.
3. Decisions agree exactly with [preservation of every continuation](./evaluation-criteria#standard).
4. For every extra demand, if both pairs could make two changes each before an approved substitution, afterwards a common record still allows them to continue for any finite horizon.

Testing $z$ after moving both offers is equivalent to moving $z$ itself. This gives the second statement from the first. Apply it $p$ times on one input and $q$ times on the other. At the end the zero test gives preservation of success at $(p,q)$. Conversely, checking all loads includes each binding test and both its shifts. The experiment on the two pairs supplies the last equivalence.

**Every** rule preserving immediate success and allowing reuse after both shifts must retract the particular false approval exposed in a review. This applies even if the rule is encoded as a program. To obtain the widest such relation we also need completeness. Every prohibition must have a distinguishing test. The construction supplies one for every refusal.

## Development and the cost of review {#growth}

[T] Each newly acquired test is itself feasible and was missing from the list. During review the feasible region stays finite and fixed. The number of unrecorded feasible tests strictly decreases. Every review ends. The search needs no estimate of when it will finish.

After review the source resumes [local repair of failed substitutions](./evaluation-criteria#repair). Deleting the steps that record new tests leaves exactly the original sequence of encounters. Thus no ability is lost and every fixed finite joint demand eventually stays feasible forever. This conclusion uses the particular recovery dynamics, including its initial orientation.

[T] With $n$ records in memory, exact judgment under this representation requires **at least $n$ explicit tests**. Take unit steps from zero to the latest record and then one step beyond. For each offer mark the binding tests it passes. That set shrinks strictly at every step. A heavier demand can only pass a subset. Equality would allow the same increment to be repeated indefinitely by reusing the substitution, impossible in a finite region. There are $n$ steps to the exit.

On $2p+q\le m$ the necessary and sufficient condition is to represent every price from zero to $m$. Missing price $k$ hides the failure of replacing $(0,m-k)$ by $(0,m-k+1)$. The minimum here is $m+1$. Other shapes cost more. After the encounters $(0,0),(0,1),(2,0),(1,2)$ exactly five tests are necessary and sufficient — $(0,0),(0,1),(0,2),(1,0),(1,1)$.

However far the source has progressed, another real withdrawal still lies ahead. By the time it approves further action after $n$ encounters, at least $n-1$ revisions have occurred. These counts refer to records and model transitions. They give no lower bound in bits for arbitrary programs or in units of physical energy.

Keep one future comparison out of the review. Two principles can explain every past rejection by assigning different authority to the same tests. An unseen substitution on which they disagree turns that ambiguity into a prediction.

## Distinguishing two rules that agree today {#experiment}

[T] Prepare two copies with the same history $(0,0),(1,0),(0,2)$. Each row below uses the minimum number of tests. Both lists represent prices $0,1,2$, so **all** current comparisons agree. Both copies admit the next encounter and obtain $(2,1)$.

| Binding tests | Can $2A$ replace $A$? | Can $A$ replace zero? |
|---|---|---|
| $(0,0),(0,1),(0,2)$ | Yes | No |
| $(0,0),(0,1),(1,0)$ | No | Yes |

Read the answers immediately after the shared encounter, before the next review. Load $(1,0)$ refutes the first substitution, load $(0,2)$ the second. After a full review both decision tables will agree again. The rule memories are prepared independently. The experiment does not require a deterministic program to take two paths from one state.

[T] More generally, after **any** valid prefix of length $L$ we can test for one binding load $(a,b)$ in a frozen rule. Offer $(L,L+1)$ in place of $(L+1,L)$. Set $x=L+a,\ y=L+b$. Append records $(0,i)$ up to and including level $x+y$, then $(x+1,y)$, followed by $(x-j,y+1+2j)$ for $1\le j\le x$. The sums advance one level at a time. The entire prefix survives. The only refuting load in this region is $(a,b)$.

Two lists give the same decisions on all such preparations exactly when their tests agree up to order and repetition. Uniform reuse under a fixed shift $h$ across all valid histories is equivalent to $h+W\subseteq W$. Passive observation of one trajectory need not identify the rule.

## What follows from the foundations {#scope}

[T] Two sources are realized in Actica and Autogeny. Both preserve the grades of the entire record history, the presence of the initial test and the absence of duplicate tests. One revises its rule. The other proceeds directly to each new encounter with the initial rule. It too masters every fixed finite demand, but its judgments cease to withstand reuse as the history grows. **Growing abilities alone do not force sound judgment.**

[P] The need to revise arises when the source reuses its approvals inside new actions and requires continued operation under such reuse. Tests on copies, independent inputs, room to store records and access to the next encounter are explicit assumptions. Preserving success under reuse remains a condition of the problem. The axioms do not require every source to adopt that aim or experience it as a value.

There are three levels here. Updating $r$ changes what the source can do. Updating $W$ changes what evidence it requires to approve a substitution. At the third level we still require safe reuse. Approving only identity substitutions would satisfy that condition too. The mechanism above recovers the most permissive rule consistent with it.

Which carrier should retain the ability to answer at all? [A swap experiment](./continuation-goal#experiment) separates a change of recipient from a restriction on the same offers.

## Machine checks {#proof}

Lean checks the [rule and its closure](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPrincipleLaw.lean), [preparation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPrincipleProbe.lean), [identifiability](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPrincipleIdentity.lean), [executable search](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPrincipleScan.lean), [termination and growth](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPrincipleLoop.lean), [lower bounds](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPrinciplePrice.lean), [primary realizations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPrincipleSource.lean), [forced withdrawals](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPrincipleForce.lean), [matched experiment](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPrinciplePair.lean) and [contact semantics](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPrincipleContact.lean). Verum checks [two logical implications](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/Principle.vr) and [finite cases](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/PrincipleControls.vr). An [independent simulator](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_principle.py) compares failures, updates and transfer with Lean execution.
