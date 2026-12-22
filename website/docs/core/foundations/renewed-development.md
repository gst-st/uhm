---
title: When a source outgrows its own commands
description: How to test for a new ability, when a single delivery implies recurrence, and how six reversible sites restore access to a conserved resource.
---

Imagine a machine that writes the next number each time a lamp lights up. After a million calls we have a million different results. Has the machine gained a single ability? Freeze the commands it had at the start and let it use them as often as it likes. If it can still reach every result, the numbers alone tell us very little.

**[T] Two quite different things can happen in the same machine.** A finite part returns exactly to its initial state and can supply another call. The part using that opportunity can acquire a command that no sequence of earlier commands can replace. Each claim has its own test.

## Where can development stop? {#closure}

Write $x\succeq y$ when $x$ supports everything tested below $y$. Take this preorder as given. In Actica the test is existence of an arrow from $x$ to $y$. A laboratory still needs a way of reading the distinction. Let $m(b,s)$ apply command $b$ to signal $s$. Assume increasing either argument preserves support. Start from $a$ with $m(a,a)\succeq a$.

Build finite expressions from the seed alone, using a result in either role. Denote the resulting closure by $G(a)$. A finite trap is a reachable state that covers both the seed and its own next product.

$$
d_0=a,\qquad d_{n+1}=m(d_n,d_n),\qquad
T(a)\ \Longleftrightarrow\ \exists z\in G(a)\quad z\succeq a,\quad z\succeq m(z,z).
$$

[T] [The exact criterion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSelfDevelopment.lean) is

$$
\neg T(a)\quad\Longleftrightarrow\quad
\forall i,j\quad (d_i\succeq d_j\ \Longleftrightarrow\ j\le i).
$$

A trap bounds every expression by induction on its two branches. Conversely every finite expression lies below some $d_k$. For $i<j$, the relation $d_i\succeq d_j$ would already make $d_i$ a trap. With no trap, even a different nonempty expression at each step escapes every earlier state's support. This last assertion allows incomparability between successive results.

[T] How can the source exclude a trap? In the preorder models with two labels per arrow, [A-8 supplies](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSupport.lean) a chain whose entire support has no single representative. Take its seed. Require comparability only for the first self-application and a finite construction of each next activation stage from its predecessor, using at least one contact and no outside constants. The first step cannot point down, since it would bound even the first activation. Each construction advances every diagonal test already passed. A generated trap would then lie below some activation stage and cover all stages. It would represent the whole support, a contradiction.

A-4 supplies monotonicity in the signal. Order preservation in the command, the comparison at the seed and [internal construction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaInternalActivation.lean) are additional bridges. A-8 alone can describe an operation that the source cannot build for itself.

## Can the old commands keep up? {#commands}

[T] Freeze the vocabulary at $b=d_i$. Allow every command and initial signal covered by $b$, any number of calls, even adaptive choice. For each length the strongest result comes from repeating the same command on the strongest signal.

$$
F_0=b,\qquad F_{r+1}=m(b,F_r).
$$

If $F_r\succeq F_{r+1}$, the bound holds forever. Without a trap, $d_{i+r+1}$ then escapes every word in that vocabulary. Saturation is a sufficient witness. The exact test for any target is whether some $F_r$ covers it. The [counter example](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaRecurrentSupply.lean) $m(b,s)=s+1$ reaches every later number with the first command alone.

[T] A sharper control comes from [two sources](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaProduction.lean) satisfying all thirteen conditions of Actica and certified self-production in Autogeny. On integer cells their commands agree whenever command and signal differ.

$$
m_k(b,s)=s+\mathbf{1}_{s<b+k},\qquad k\in\{0,1\}.
$$

With identical deliveries, $k=0$ always reproduces the same state. At $k=1$ a frozen command stalls after one advance. Using its product as the next command opens the next step. Both preserve the same organization on these cells. This [separation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnCases.lean) rules out an unconditional law of development from those axioms.

## When one delivery implies another {#recurrence}

[T] Consider completed contacts. On a pulse the source performs self-application. On refusal it holds. For an arbitrary pulse stream $p_t$ the exact condition for outgrowing every previous state is

$$
\bigl(\forall i\ \exists j>i:\ x_i\not\succeq x_j\bigr)
\quad\Longleftrightarrow\quad
\neg T(a)\ \land\ \bigl(\forall i\ \exists j\ge i:\ p_j=1\bigr).
$$

[T] Suppose now that the medium updates autonomously by a fixed function, stays in a list of $N$ distinguishable states, and the pulse depends only on its present state. A state repeats no later than step $N$. Everything from that repetition on cycles. **One delivery at or after step $N$ is necessary and sufficient for recurrent supply.** For an injective update any single delivery suffices, since we can cancel the common prefix back to the start. A one-way switch can spend its sole pulse at entry. A reversible shift over all integers can leave the only working outlet behind forever.

To test whether a growing repertoire actually improves observation, compare the [finest partitions available before and after a contact](./acquired-observation#limit).

## A physical return path in a discrete model {#port}

Use five sites $a,b,c,d,e$ and an outlet $q$. The [four-site contact](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/InquiryProduct.lean) complements all four bits exactly when two are marked. It preserves the mark count and is its own inverse. Contact $a,c,e,q$. A change of the outlet delivers one enable. The source senses the change without retaining the carrier. Repeat the contact on its actual output. The borrowed mark returns. At opposite polarity a vacancy travels instead.

[T] The [five-site motion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/InquiryCarrierLoop.lean) alone has a blind spot. With the outlet empty, rows $01010$ and $10010$ both have two marks. The first is silent, the second delivers once in three ticks. One fixed change of connections eliminates this dependence on preparation. After each loan and return, apply the same contact to $a,b,c,e$, then to $a,c,d,e$, and route the resulting row in order $a,c,e,b,d$. Repeat unchanged.

[T] Let $w$ count the five sites initially opposite to the outlet. [All six sites](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaReturnPort.lean) return exactly after four ticks. At least one transfer occurs in that interval exactly when $2\le w\le4$. At weight two there are ten placements. Only three put both marks among the three selected sites. Any fixed injective rearrangement preserving weight can cover at most three inputs per attempt. Three attempts can cover at most nine. **Four is optimal** for this port with these preparations. Each attempt includes several elementary contacts.

[T] There is also a separate size bound. On paired inputs $(x,\neg x,y,\neg y,0)$ any fixed five-site word of these contacts and permutations produces an affine bit at each wire, by the [balanced lift](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/InquiryLift.lean). No single wire can report $x\land y$ on all four inputs. One extra empty outlet does it in one contact. This bound concerns that encoding and a raw single-wire answer.

A recurrence of the stock count alone does not imply recurrence of delivery. Keep the count fixed and alter which sites can reach the port. Delivery depends on the reachable stock together with the state of the routing mechanism.

## What the loop pays for {#test}

[T] Count the pulses in the first four ticks as $Q$. At the end of block $n$ the [coupled execution](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPoweredGrowth.lean) is exactly $(d_{nQ},s_0)$, where $s_0$ is the original six-site configuration. If a sink keeps each delivered mark, the total taken over any horizon is bounded by the initial stock. Access renews through return. Sustained net expenditure requires another supply.

The model prescribes the local contact, wiring, nondestructive readout and execution of successive ticks. It does not price the drive, sensing or unbounded source memory. A finite returning medium cannot by itself provide indefinitely many distinguishable states. The mechanism makes no claim of net creation of matter or free energy.

[Adding a receiver](./available-work#control) gives a tight bound on extraction and shows how a single observation changes the attainable result.

[P] Fix the wiring and both sources before the trial. Run every initial row at both polarities, record each outlet before and during the loan, and predict later blocks from the first. Then freeze the command and separately divert the returned marks. A changed row after four ticks, a missing transfer in the stated range or a frozen command crossing its bound would falsify the corresponding implementation.

Lean proves the unbounded statements. The [production sweep](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/DevelopmentSweep.lean) and [independent tests](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/test_development.py) check finite executions. Verum checks [two induction steps](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/Development.vr) and the [transfer, layer reduction, polarity and orbit](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ReturnPort.vr) with [mutation controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/development_contracts.py).
