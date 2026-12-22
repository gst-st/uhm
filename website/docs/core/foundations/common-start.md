---
title: Where does a common starting point come from?
description: How a moving probe compares two inputs, how separate recorders agree on an event and which distinctions a source has to remember.
---

Imagine three lamps on a wheel. The observers arrive separately. Each sees one lamp and nobody tells them which way up the switch is wired. Can they all start their next record at the same moment? A periodic wheel alone cannot guarantee this. The answer depends on the arrangement of contacts and on what a local detector can distinguish.

## Turning a discrepancy into motion {#comparison}

[P] Let $xz$ mean that $x$ acts on $z$ in a finite associative sector. Suppose every map $z\mapsto xz$ is injective. The circuit can reuse intermediate results and has a bound $N\ge 2$ on the number of states. It receives two inputs $x,y$ and a probe $z$.

[T] An injective motion on a finite set permutes it. Each period divides $N!$. The circuit builds $d(y)=y^{N!-1}$ using only compositions. For example, to advance from exponent $k!-1$ to $(k+1)!-1$, append $k$ copies of the product of the current result and $y$. There is no inversion or input equality instruction. Apply

$$
P_{x,y}(z)=x\big(d(y)z\big).
$$

[T] The probe stays fixed exactly for equal inputs, for every triple, **if and only if** $x\mapsto xz$ is injective for every $z$. Indeed $y(d(y)z)=z$, so a fixed probe means that both inputs acted alike on the same object. Conversely, if $xt=yt$, try the probe $z=yt$. It stays fixed, forcing $x=y$ under the proposed test. The law $xz=z$ shows why the first injectivity condition alone is insufficient.

## Reading the motion with one contact {#contact}

[P] For the remaining probe experiments use a finite group of available actions with a complete list of commands. We can sense a transition from dark to light and retain a bit. Prepare the probe by $a$, view it through $b$, undo the view, run the comparison and view it again through $b$. Reverse the trial before moving to the next pair of commands.

[T] Every trial restores the actual probe. No rising edge in the entire scan is equivalent to identical readings under all programs built from the two-sided action and the tested input. On a finite permutation, preservation of darkness implies its preservation on the return path. A constant sensor stays blind. On the six symmetries of a triangle the contact detects whether vertex zero is fixed. A fixed view misses a reflection. The complete scan distinguishes all six symmetries.

[T] To implement the lamp comparator, wire its two levels to the identity and the reflection fixing vertex zero. These are precisely two commands the fixed view confuses. The scan supplies each comparison between occupied slots of the recorder. The decision procedure works for any alphabet encoded by actions the scan separates. It presupposes a sensor, physical routing and storage for the samples.

## The exact condition for a common event {#epoch}

[P] The hidden motion is deterministic on $q$ states. Each line supplies one local reading per transition once connected. The same detector runs on each line. It must recover from arbitrary initial memory in a bounded time and then always report the current event $E$. With a clean initialization it can use only which readings of that line coincide. The chronological order of samples is available. The detector sees no step number or line identifier.

[T] Take all possible histories of $q^2+1$ readings, varying the initial state and the line. **A detector exists exactly when any two histories with the same table of local equalities end at the same value of $E$.** A sliding window and a table compiled from the finite model suffice. For necessity follow a pair of hidden states. Within $q^2$ transitions a pair repeats. Matching equalities extend around the repeated part. An ambiguous endpoint can recur beyond any proposed recovery time.

[T] Can the system choose an event without being told which one? On a single finite cycle with at least one line, form a graph of the realized tables. Join two tables when their histories can end at the same hidden state. A recurring common bit taking both values exists exactly when this graph is disconnected. Agreement propagates along every edge. Conversely, mark one component and leave the others unmarked. The construction chooses the component containing the least code, a convention for naming the mark. The finite model is used to build the detector.

| Contacts on the moving orbit of $x\mapsto 2x\bmod 11$ | Result |
|---|---|
| One line at each nonzero position, one contact per line | Every phase can give the same local history on a suitable line. A shared event has to be constant. |
| Three lines with contacts $\{1\},\{1,4\},\{1,4,5\}$ | Two equal readings followed by a change mark position $1$ on all lines, even with independent polarity reversals. |

[T] In the second layout three readings are optimal. In two readings only repetition and change can be distinguished. On the transition from 2 to 4 both occur on different lines. Agreement forces both decisions to coincide. Once the recorders settle, the next mark starts a fresh log despite different joining times and old records. The five samples beginning with that mark restore the [order of probes](./origin-of-choice#order) $[2,1,0]$. This reconstructs a recurring common origin within a shared sequence of transitions. Extensions to continuous time or to missed samples remain open.

Agreement on an epoch leaves a rate ambiguity. Two counters can both read zero at contact and advance by one and two units per joint cycle. A second matched event fixes their relative rate only under a constant-rate assumption. A third can test that assumption.

## What forces a distinction to survive? {#memory}

[P] Let a hidden preparation $x$ leave a record $W(x)$. The memory evolves by $L$ for an unknown delay. With no fresh access to $x$, choose one command $a$ and keep it fixed. In the coupled sector the next state of the probe is $x(az)$. Here continued activity means avoiding a stationary tail for every initial probe. Even a short repeating cycle qualifies.

[T] Motion continues exactly when $xa\ne e$. For an arbitrary deterministic motion, preserving the full list of continuing commands requires and suffices that histories meeting in memory have identical lists. In this group the command $d(y)$ separates $y$ from every other preparation. The full requirement therefore becomes

$$
L^iW(x)=L^jW(y)\ \Longrightarrow\ x=y .
$$

[T] To keep **one** continuation open in a finite memory, collect the possible preparations at each memory value $m$. The exact criterion is

$$
\forall m\ \exists y\ \forall n\quad L^nW(y)\ne m .
$$

[T] Choose $d(y)$ for the excluded preparation. If none is excluded, every command stops some possible trajectory. With static memory any nonconstant bit suffices. A bit that flips on every step fails under unknown delay even though each update is reversible. In the triangle example every two preparations have a common continuing command. The entire set has none.

[T] A working controller finds two reference preparations with different contact readings. It compares the unknown input with the first. If a difference is visible it can safely undo the first. Otherwise it can safely undo the second. The original probe is restored and continues moving. If the motion ignores the preparation entirely, one fixed command can suffice without a memory. The conditional necessity comes from incompatibility of future actions. The requirement to keep moving is explicit. An unconditional imperative to learn would need a further argument.

[Experimental test](../../reference/falsifiability#common-start) · [Proofs and reproduction](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#common-start)
