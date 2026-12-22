---
title: How do reversibility and the 7/8 branch arise?
description: Recovering return moves, unique refusals and the smallest experiment with a context-dependent order effect from observations.
---

At one setting of a device, two commands can trade places without affecting the outcome. At another setting, swapping the same commands changes the result. How many positions must we keep to reproduce both behaviours along with every operation internal to the experiment?

**Under the conditions below, seven are necessary and sufficient.** Every closed experiment exhibiting this variation contains a minimal one with seven distinguishable classes. When two copies move together, the smaller experiment has eight classes of change. The surrounding system can be much larger.

When each object preserves its class under self-application, a [single agreement of orders](./generation-of-seven#comparison) can suffice. This gives a growth law and explains why the first part generated with variable order dependence is minimal.

## What follows from the foundations {#source}

In Actica an object can act and be acted on. Apply the [Autogeny criterion](./stable-distinctions) to both roles. Two objects are equivalent when every declared probe agrees after every finite sequence of substitutions. At each step one can act on the object or let it act on a chosen argument.

Replacing the acting object and then the argument by equivalent representatives preserves equivalence of the result. Closure under continuations in each slot proves this. Hence a closed sector of classes carries an operation $m(p,x)$. A **refusal** means $m(p,x)=x$. No continuation can reveal a change. Hidden data might have changed.

All thirteen Actica conditions admit shifts on the natural numbers, where no positive shift undoes itself by repetition. In fact, an Actica model can realize an arbitrary local action table by adjoining an external idle object and a counter. When refusal profiles separate the state rows, contextual comparison keeps all table representatives distinct. This gives a limit on what the foundations imply [T].

## Which properties of the source are tested? {#premises}

1. **One carrier.** Fix a finite sector with decidable equality of classes. Each class is available in both roles and evaluation stays inside the sector. Its size is unspecified. Using the same carrier matters for counting refusals.
2. **Access and requests.** Every class can reach every other by successful moves. For two consecutive successes with different endpoints, require an admissible request for the same final result from the same start. Every realizer must represent a class of the sector and evaluate to the requested observable outcome. Admissibility of these requests is a separate condition [P]. A-9 supplies a realizer of an admissible request. A-4 connects evaluation to action. Shortening paths now gives a command from any class to any other. The command may depend on the start.
3. **Separation of effects.** Consider all binary questions $f$ on the classes satisfying, on every successful move,
   $$
   f(m(p,x))=f(x)\oplus b(p).
   $$
   For a fixed command the answer either always stays the same or always flips. Refusals impose no equation. Any two distinct commands must differ in $b$ for at least one such question [P]. Solve the binary linear equations of the transition table to find the questions. Neither a number of questions nor a coordinate system has to be specified.

The last condition can be tested without enumerating questions. A closed path of two successful steps must have equal labels. In a closed path labelled $p,q,p,s$ we must have $q=s$. Repeated vertices are allowed. Both tests follow by adding the changes around the circuit. A mismatch identifies two commands that every such question confuses.

In a finite sector with direct access where each command succeeds somewhere, the converse also holds [T]. The two circuit tests are equivalent to separation of effects. They also exclude a successful closed word of **any** length reducible by permutations and deletion of identical pairs to a single label or two different labels. Relations involving three distinct labels remain possible.

## Why return and refusal are forced {#transport}

**Return.** For a successful move from $x$ to $y$ there is a direct move back. The two-step test forces the labels to agree. The same return closes any other transition between these endpoints, so the successful label is unique.

**Consistency.** A successful sequence $p,q,p$ can be replaced by a single $q$. Its endpoints differ, since otherwise reversing the outer moves would turn the middle step into a refusal. Close the path by one direct move. The four-step test determines its label. This gives the local square law. If both commands work from the same start and the second works after the first, the first also works after the second and the outcomes agree.

**Refusal.** With $n$ classes, each position can reach all $n-1$ other targets, one command per target. Exactly one command leaves it observably unchanged. Passing from one refusal *at a position* to one position of refusal *per command* takes a dynamical argument.

Suppose $q$ takes $x$ to $y$ and refuses at $z$. Let $p$ take $x$ to $z$. If $p$ worked at $y$, we could start at $z$ and complete the sequence $p,q,p$. Shortening it would force the forbidden success of $q$ at $z$. Hence $p$ refuses at $y$. Two distinct stops of $q$ would give two different commands refusing at $y$. This rules out a second stop for each command that succeeds somewhere. When every command succeeds somewhere, finiteness gives a bijection between commands and stops.

For the converse about questions, adjoin a formal point and exchange it with each command's stop. The resulting total involutions commute. Their compositions are determined by the image of the formal point and form a Boolean group. A binary colouring can distinguish any nonzero displacement. First separate the origin from its translate, then extend the colouring to new cosets until the finite list is exhausted. Restricting to the original positions gives the desired question. The formal point is never a legal intermediate state of the experiment.

## Which system is minimal? {#atom}

To shrink the experiment we must say which operations stay with it. A command is **internal** to a set of positions if it refuses somewhere in that set. The set is closed when every internal command preserves it. Order dependence varies if the same two distinct internal commands agree in one order comparison and disagree in another inside the set. Both orders run the full commands, including refusals.

**One disagreement certifies activity of the entire repertoire.** Consider the start and the two single-command outcomes. If any command refuses at all three positions, uniqueness of the refusal at each position and the square law force the two orders to agree. Every command must therefore succeed at one of these three inputs. The refusal bijection now applies to the entire sector. Conversely, when order never matters and the sector is nonempty, one command refuses everywhere and every other command always succeeds.

* Two commands $i,j$ disagree at exactly three positions. These are their stops and the common image of each stop under the other command. Everywhere else swapping them preserves the outcome.
* Each point of agreement $u$ generates four further positions — the point itself, its two images and the common result of both orders. Reversibility and uniqueness of the label separate all four. The first pair preserves each part.
* Take the command refusing at $u$. It connects the two parts. To check closure under **every** internal command, translate the resulting block together with the formal point by that command. The formal point moves inside the block and the translation commutes with the three generators. Hence the whole block stays inside the enlarged set. Removing the formal point restores the convention that a refusal leaves the position unchanged.

There is a further guarantee. Whenever a successful transition has both endpoints in a closed set, its command's stop belongs there too. By the refusal transport rule, the command refusing at the endpoint takes the start to that stop. Thus extracting the block preserves **every** transition between its points [T].

**For two specified observations the block is unique.** Fix the pair, one start with disagreement and one with agreement. Any closed part keeping both starts and retaining both commands as internal must contain the entire triple and square. The resulting block itself keeps those data, so it is least under inclusion. The experiment needs no prior knowledge of stops. Different observations may pick out a different block.

Consequently each closed part with variable order dependence contains such a part of size $3+4=7$. No smaller one works. On these seven positions simultaneous motion by common successful words partitions ordered pairs into exactly eight orbits. In coordinates $r$ recovered from [refusal experiments](./why-seven), the change is $r(x)\oplus r(y)$. For each success of command $p$ this equals the code of its stop $r(s_p)$. Every simultaneous move preserves the difference. The extracted triple alone connects any two pairs with equal differences. Any two changes have representatives with a shared intermediate position and can be added. Zero represents two copies at the same position.

## Identifying the branch of the whole sector {#selection}

Write $D_{ij}$ for the set of starts at which exchanging two commands changes the outcome. Under the three source conditions the following are equivalent [T].

1. Order dependence varies in the sector and no proper closed part retains this phenomenon for any internal pair.
2. Some pair has a point of agreement and its disagreement set meets the disagreement set of every pair of distinct commands.
3. The sector has exactly seven classes.

In the second test the common point may depend on the other pair. To see what the test detects in a larger system, take a point outside the extracted seven. Use the commands stopped there and at the chosen point of agreement. Their disagreement set misses the original triple. Conversely, on seven positions every two disagreement sets meet. This gives an [order experiment](../../reference/falsifiability#order-test) without searching through all subsystems.

**A device with fifteen positions.** In the control model, name positions and commands by nonzero four-bit words. A command adds its word bitwise modulo two. If this would produce zero the position stays unchanged. Commands 1 and 2 disagree on $\{1,2,3\}$. Agreement at position 4 adds the square $\{4,5,6,7\}$. Choosing agreement at position 8 instead adds $\{8,9,10,11\}$. Both minimal blocks occur in the same device. Commands 4 and 8 disagree on $\{4,8,12\}$, disjoint from the first triple.

The closure experiment has a one-sided interpretation. Discovering an eighth distinguishable position refutes closure of the tested seven under the enlarged commands. Failing to reach it certifies a bound only after checking **every** transition of the proposed closed set. A larger source may contain that very set as a [proper subsystem](/docs/core/foundations/independent-distinctions#layers).

## Separating hypotheses from conclusions {#limits}

| Control | What survives | Where the inference breaks |
|---|---|---|
| Three positions | Direct access, four-step check and overlap | Command 0 takes 2 to 1 and command 1 returns. Repeating 0 ends elsewhere. |
| Five positions | Connectivity, both circuit checks and overlap | Going from 0 to 2 takes a detour through the hub. One command refuses at several positions. |
| Nine positions | Direct access, reversibility, unique stops and overlap | The successful circuit $8\to4\to7\to3\to8$ has labels $8,7,8,3$. |
| Family of size $2^k-1$ | Actica conditions, requests and both circuit tests | At $k=2$ distinct commands have no point of agreement. At $k=4$ there are disjoint disagreement sets. |

The entire family is realized inside models of the thirteen conditions. Binary addresses construct the controls. In the selection proof the addresses are recovered after observation. To assert seven for a particular physical system one still has to justify the sector, requests, separation of effects and minimality or measure the overlap condition. Relating the class count to physical dimension is a separate step.

The central Lean results are `ActicaSelection.fuse`, `ContrastSelection.information`, `ActionAtoms.selection`, `LocalChanges.localLaw`, `OrderWitness.least` and `ContrastSelection.joint`. Verum checks refusal transport, retention of internal transitions, closure of a generated region under commuting translations, circuit arguments and the five-position control. The [results table](../../reference/network-results) gives the scope of each claim.
