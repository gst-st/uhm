---
title: Why does seven appear first?
description: When action closure forces seven states and eight changes, why growth can continue and what an observer can infer from inside.
---

Two distinct commands give the same result in either order. What happens if we keep the commands, the starting position and everything they can generate by acting on one another?

**Under three testable properties of the source, exactly seven classes emerge.** The construction contains no instruction to stop at a minimum. Closure requires the seventh position and the available operations cannot produce an eighth. Eight enters a different count, the ways in which the positions of two copies can differ.

This bound concerns what the experiment generates. Establishing the size of the entire source takes a separate test.

## Action and information {#information}

Consider a finite deterministic sector with decidable equality. As in the [return law](./action-origin#source), an object can occupy either slot. Autogeny identifies results when all declared probes agree after all allowed continuations. The sector must be closed under the action $m(p,x)$. A command succeeds when its result differs from the input.

What properties of the source let us start with **one comparison**? There are three tests [P].

1. **Distinguishing acting objects.** At any fixed preparation different commands produce distinguishable results. Comparisons include all continuations. In Actica this tests whether evaluation reflects distinctions between acting objects. A-4 transfers the test to the action table.
2. **Transporting distinctions.** Consider a binary question on positions. For any two successful applications of a command, the answers agree before the move exactly when they agree afterwards. Collect all questions that pass this test for every command. Together they must distinguish every pair of positions. Different pairs may use different questions.
3. **Self-application.** An object acting on itself preserves its observable class, so $m(x,x)=x$. This constrains how the two roles are related. Availability in both slots alone leaves that relation open.

The second test restricts the questions available for transport. An arbitrary probe might distinguish classes with the help of further actions while failing this test.

## From a single agreement to all moves {#comparison}

Let $p\ne q$ and suppose that at position $y$ we observe
$$
m(p,m(q,y))=m(q,m(p,y)).
$$

At position $p$ the same two orders must **disagree**. By the first and third properties, $q$ succeeds there. Applying $p$ afterwards also succeeds, whereas in the opposite order the first move leaves the position unchanged. The argument also applies at $q$. The agreement point therefore differs from both acting objects. For any pair of different commands, one of these three positions differs from both. At that start both commands succeed separately.

At a fixed start the map from commands to outcomes is injective. Both roles use the same finite carrier, so the map is surjective. Every target can be reached in one step. This argument dispenses with the assumption that A-9 admits particular requests.

On the successful domain of a command, a transportable binary question either always flips or always preserves its answer. This follows by preserving and reflecting equality on two values. Two successful commands from a common start have different endpoints. A question separating those endpoints assigns them different changes. This derives [separation of effects](./action-origin#premises), hence return, the local square law and a bijection between commands and refusal points [T].

There is also a converse. On any nontrivial finite carrier, distinguishing the acting objects, transporting distinctions and having a common trial for each pair are together equivalent to direct access, the two- and four-step circuit tests and a success for every command. A common trial means that both commands succeed separately from one start. This criterion does not require self-application.

## The growth law {#growth}

Address a command by its refusal point. Write $a\star b$ for the result of applying to $b$ the command that refuses at $a$. Under self-application this is the original operation. In general this changes how commands are addressed, so using the original objects requires justification.

Suppose $W$ is already closed under all internal actions. A new position $u\notin W$ arrives. The entire closure after this single arrival is the disjoint union [T]
$$
W' = W \;\sqcup\; \{u\} \;\sqcup\; \{u\star x\mid x\in W\}.
$$

* Every new image is forced because both the command and its argument are available.
* If an image of an old position belonged to the old part, reversing the interaction within that part would recover the new position. Distinct old positions have distinct images by reversibility.
* The enlarged part is closed. For distinct old arguments the square law gives $(u\star x)\star(u\star y)=x\star y$. Combining an old position with a new image, again with distinct original arguments, gives $x\star(u\star y)=u\star(x\star y)$. Equal arguments are handled separately by return and refusal.

Every point of the new layer outside the old part generates the same extension. This is the exchange law. A position already implied by the current closure adds nothing. After $r$ independent arrivals there are $2^r-1$ classes. Independence here means only that an arrival lies outside the current closure.

| Independent arrivals | Positions | Available observations |
|---|---|---|
| 1 | 1 | The internal command can only refuse. |
| 2 | 3 | Two different internal commands disagree in every position. |
| 3 | 7 | The same pair can now exhibit both agreement and disagreement. |
| 4 | 15 | The original seven persist. Other closed sevens become available. |

In the [fifteen-position control](./action-origin#selection), supply addresses $1,2,3,4,2,7,8$. The successive closure sizes are $1,3,3,7,7,7,15$. Position 3 is new to the record but was already generated by 1 and 2. Substituting 15 for the last input 8 gives the same final set.

This gives **minimality at first appearance**. In every history processed one arrival at a time with full closure after each, the onset of variable order dependence takes the system from three positions to seven. Repetitions and implied positions do not affect the result. Batch arrivals or observations of the final picture alone can hide the intermediate stage.

In the single-agreement experiment the original objects $p,q,y$ generate at most seven positions. Their closure contains the observed agreement and the derived disagreement, so it has [at least seven](./action-origin#atom). The generated part consists precisely of the values of all finite expressions in these objects. It retains the original action in both slots. At onset there are already [eight classes of simultaneous change](./why-seven) with realizable composition.

**Counting check.** For three independent binary generators the completed span has $2^3$ words. Removing its zero leaves seven occupied labels. Adding a fourth independent generator creates a disjoint translate of the entire span, including a new representative for its zero. That adds eight positions in one step. The distinction between generated and accessible labels can be tested by [a single fixed command](/docs/core/foundations/independent-distinctions#demand).

## Why growth need not stop {#limits}

Growth can be tested by a [joint request](./independent-distinctions#demand). The same command must change every old position. Success requires an independent input. Starting from seven, a [further test](./independent-distinctions#layers) after that arrival can establish a lower bound of 31 positions.

A [return-step test](./internal-selection#selection) detects an organizational stopping condition. Requiring an order comparison to update from its own reading and the successful command closes the accessible dynamics at seven once agreement occurs. Reading comparisons jointly removes this bound.

Dynamics using only the positions already obtained and their internal commands stays inside the generated part. For arbitrary command names, self-application is equivalent to requiring that **every** part closed by refusal addresses is also closed under the original action of its own objects. Singletons suffice to prove necessity.

The thirteen Actica conditions and the Autogeny closure rule alone do not imply the three properties. Each property has an independent control exhibiting agreement of two distinct commands [T].

| Property removed | What happens in an Actica model |
|---|---|
| Distinct commands remain distinguishable at every start | On five positions the commands swap the hub with individual leaves or exchange pairs of leaves. Different commands can refuse at the same point. Transportable questions distinguish the positions. |
| Transportable questions suffice | On four positions each input distinguishes the commands. Swapping two offsets breaks return. |
| Self-application | On fifteen positions each command is assigned a different refusal address. Iterated self-application visits all fifteen from every start. The internal sevens survive under refusal addresses. |

There are arbitrarily large models even **with all three properties**. In the control family of nonzero binary words, adding leading zeros embeds a small sector into a larger one. This embedding preserves the action, all original preparations, questions and words of arbitrary finite length in both roles. No rule given only these records can distinguish a standalone seven from a seven embedded in a larger system.

For a history exhausting the sector, global minimality is equivalent to having no new independent arrivals after the onset of variation. Physical interpretation therefore requires evidence that the available interactions are exhaustive. The duration of observation cannot supply that evidence.

## What one probe can distinguish {#probe}

With access to the full repertoire, any nonconstant probe with decidable equality of responses can separate any specified pair of distinct classes in at most two attempts. Any ordered pair of distinct positions can be sent to any other such pair by a common word of length at most three. Both bounds are sharp [T].

The word depends on the chosen pair. These bounds give no guarantee of identifying an arbitrary unknown position with two bits. Here attempts may include refusals. The eight orbits of change arise under a different rule requiring every step to succeed on both copies. Full observability therefore coexists with the inability to infer external extensions from internal experiments.

The [test protocol](../../reference/falsifiability#growth-test) separates checks of premises, new transitions and the boundary of the sector. The main Lean results are `InformationLaws.singleComparison`, `GeneratedClosure.generated`, `FirstVariation.censusCrossing`, `UniversalProbe.source` and `VariationLimits.noClassifier`. Verum independently checks steps of extension, exchange and transport along a joint path. Lean verifies the full classification and countermodels.
