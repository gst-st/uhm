---
title: How a source forms selective links
description: When shared contacts can reach one cell alone, how to discover a route without a wiring diagram and how the resulting routes let the source run its own experiment.
---

Imagine three cells and three contacts. Every contact reaches two cells at once. How can we write to one cell while preserving the other two?

The [experiment with autonomous memory](./autonomous-inquiry#cycle) assumed that selective writes were possible. Here we start with shared contacts. **An address is a reproducible sequence of actions.** A link forms when the source discovers such a sequence by its effects and retains it for later use.

## Before the first link {#physical}

[P] Separate signal delivery from the change in the contents of a cell. Signals belong to a finite [regular sector](./feedback-and-identification#experiment) $K$ with identity $e$. The contents belong to a finite sector $H$ that may differ from $K$. Both have group composition and inverses.

A pulse $p$ delivers a signal $g_p(i)$ to receiver $i$. An unreached receiver gets $e$. During a packet each receiver accumulates the product in transmission order.

$$
v_{\varnothing}(i)=e,\qquad v_{wp}(i)=v_w(i)g_p(i).
$$

At the end of the packet **one** shared command acts on the contents of every cell with $v_w(i)\ne e$. This command can be a left action or self-application. The other cells retain their contents.

Packet boundaries, an initially neutral signal, the identity test and a common delivery mechanism for both commands are part of the interaction law. If the command were applied after every pulse, intermediate erasure could be irreversible. The result below would no longer apply.

## When an address exists {#criterion}

[T] Start with the identity field and allow a single available pulse to extend any field already obtained. Each new field has a finite derivation. At saturation the fields form the least closed set containing the initial field. The order of processing does not affect this result provided every complete pass visits all rules. A cycle of rules without initial evidence generates nothing.

For a finite receiver set $I$ and a finite pulse alphabet the exact criterion for addressability is

$$
\forall i\in I\quad\exists v\text{ in the closure}:\quad
\{j:v(j)\ne e\}=\{i\}.
$$

This gives a finite test from the action table. Conversely a derivation of the field supplies the word itself. If a field repeats along a path, deleting the intervening segment preserves the outcome. Words of length strictly below $|K|^{|I|}$ suffice. This is a completeness bound. Exhaustive search can be expensive.

A source with no access to the fields can still search for words if it can test which receivers responded.

## The first experiment where order creates a link {#triangle}

[P] The contacts are the edges of a triangle. Each can transmit either of two signals $a,b$ that cancel themselves on repetition.

$$
a^2=b^2=e.
$$

[T] All three cells are independently addressable **if and only if** $ab\ne ba$. In that case the shortest address for each cell has length four.

Choose two edges meeting at the target vertex. Send $a$ on the first, $b$ on the second and repeat.

| Receiver | Local word | Final signal |
|---|---|---|
| First outer vertex | $aa$ | $e$ |
| Shared vertex | $abab$ | $(ab)^2$ |
| Second outer vertex | $bb$ | $e$ |

Since $(ab)^{-1}=ba$, the shared vertex has a nonidentity signal precisely when order matters. If the signals commute, the product of the three final signals is always the identity. Each pulse contributes twice, so a lone nonidentity signal is impossible at any length.

**Could a clever sequence of shorter experiments work?** For distinct nonidentity involutions and packets of at most three pulses, a receiver is silent exactly when its local word is empty or consists of two identical pulses. This holds under either order law. From equal initial contents every adaptive series of such short packets therefore produces the same changes in both systems. Even complete access to cell contents between packets cannot distinguish them. The fourth pulse within one packet changes what can be observed.

## How the construction scales {#scale}

[P] Allow each contact to reach any given subset of receivers and carry any signal in the sector. The signature of a receiver is the set of contacts reaching it. Consider a nonempty family $L$ of nonidentity signals with the following property.

$$
\forall x\in L\quad \exists y\in K:\quad [x,y]=xyx^{-1}y^{-1}\in L.
$$

[T] Given such a family, in **every finite network** all receivers are addressable exactly when their signatures are nonempty and pairwise distinct.

Necessity follows immediately. Nothing reaches an empty signature. Identical signatures always receive the same signals. For sufficiency start with one contact that delivers an element of $L$ to the target. Eliminate the other receivers one at a time. To eliminate a receiver, build a second word with the required $y$ at the target and the identity at that receiver. A distinguishing contact suffices if it reaches the target. If it reaches only the receiver of the pair, first send the signal on a target contact and cancel any unwanted response with the inverse pulse.

Take the commutator of the two words. The target retains a signal in $L$. The receiver being eliminated and all previously silenced receivers get the identity. Induction gives a selective word. The key is the ability to **repeat the isolation step** while retaining the means for another distinction. Word lengths may grow rapidly.

The use of commutators to isolate intersections occurs in [Barrington's group programs](https://homes.cs.washington.edu/~anuprao/pubs/CSE531sp22/chapter2.pdf#page=2). Here we examine when the step can be repeated and what follows for a given set of physical contacts.

## When six operations allow more than eight {#cube}

[T] Take three contacts and one receiver for each nonempty signature. The seven receivers are part of the experimental design. Their number provides no evidence for the [necessity of seven in UHM](./generation-of-seven).

The triangle has six symmetries. Commutation with a fixed reflection exchanges the two nontrivial rotations. They form a family $L$ as above. All seven receivers are addressable.

The eight symmetries of a square form a noncommutative group. Even allowing every symmetry on every contact, no cell has an address. **Removing any one cell makes all six remaining cells addressable.**

Write the final signal at signature $S$ as a vertex map $t\mapsto(-1)^{b_S}t+d_S$ modulo four. The parity of incoming reflections determines the sign. For every word the offsets obey

$$
d_{123}+d_1+d_2+d_3=d_{12}+d_{13}+d_{23}\pmod 4.
$$

For instance a pulse on the first contact changes exactly four terms. Each increment is the same offset with the sign accumulated so far. The four signs always have an even number of minuses. Hence the increments on the two sides agree modulo four. All offsets start at zero.

Suppose all but one receiver are silent. The offset equation leaves one term, which must vanish. The sign cannot change at just one site either. A nonzero linear function of three bits flips the sign on four signatures. The last receiver must therefore be silent too.

[T] For any collection of receivers with nonempty signatures on these three contacts and square signals, there is an exact criterion. **The target must have a unique signature and at least one of the seven signatures must be absent.** Other receivers may share signatures.

Why does one vacancy suffice? We can apply a half-turn to exactly two chosen signatures. First pair any signature with the triple intersection. For a two-input signature the four-pulse experiment gives a half-turn on their intersection, including the triple. For a singleton, apply a half-turn to the entire contact and repeat the experiment with each of the other two inputs. The turns cancel at both pairwise intersections and an odd number of half-turns remains at the triple intersection. Combining two such constructions cancels the common half-turn at the triple. If one signature of the desired pair is absent, only the target responds.

Removing a receiver here takes it out of the set of cells whose contents must be protected. Merely hiding an indicator while requiring its cell to remain unchanged achieves nothing.

The ability to isolate a pairwise intersection therefore need not extend to a triple intersection. This comparison depends on the specified delivery law. It gives no universal ranking of groups.

## Discovering a link without seeing the wiring {#calibration}

[P] The source can distinguish individual cell readings. The sensor $f$ is nonconstant. The operations on cell contents and the available commands are known. Pulse routing and the sensor table are hidden. During a probe the action and its inverse travel over the same link. Readings are exact and repeatable.

[T] For each candidate word try each left action $a\in H$. Compare the readings before and after the action and immediately apply $a^{-1}$. The pair restores all contents exactly. Each reached receiver must show a change in some probe. From any value $x$ a left action can reach any $y$, including one with a different reading. Trying all actions removes the need to know $x$.

Keep a word only if the intended cell alone responded over the series. Each of the three cells has its own candidate code. A saved word is tested again at every use. A failed code advances by one. Initial codes are arbitrary. With $m$ available pulses and packet width $n$, all words up to that length occur within $(m+1)^n$ rounds. An extra digit terminates the word. Until all three addresses pass, the source issues no experimental command or report.

If the wiring changes between rounds, each step either executes the command exactly or leaves the experiment unchanged. Progress requires a sufficiently long interval of stable wiring. Readings may change inside a probe. Preservation holds at the boundaries of completed reversible probes.

## From the first write to autonomous inquiry {#launch}

[T] Start in assembly mode without a control tree. The contents of the three cells, the address codes and the initial search depth are arbitrary. The executable model proceeds as follows.

1. The source discovers addresses by reversible probes. It preserves the subject and the previous record.
2. It [clears the work cell](./autonomous-inquiry#blank) through its newly acquired address. Starting from the identity each action produces its own name in the sector. Applying, reading and undoing each action supplies the response table.
3. From this table it [builds a restoring decision tree](./continued-inquiry#choice). If the current depth is insufficient the source increases it. The bound used in the proof gives no hint for path selection.
4. The acquired addresses deliver commands. The source checks the record by reading it back. Cells exchange roles without copying. After the first full cycle the record identifies the state **before link discovery** up to the chosen future tests.

With the stated access and a nonconstant sensor, entry into operation from assembly mode is equivalent to three conditions holding together.

| Condition | What prevents entry |
|---|---|
| Every cell has an address within the available width | No permitted word isolates a required cell |
| The work cell admits a common preparation | Some distinctions survive every attempted preparation |
| All required distinctions can be recognized in one run | Every strategy leaves some required pair unresolved |

The criterion concerns this three-cell organization. Failure of selective addressing leaves other encodings, such as distributed memory, open. One assembly round can contain many elementary actions. It has no prescribed duration in physical time.

## Where the first choice comes from {#symmetry}

[T] Ordered search already lets a source prefer one action over another. Remove this resource in a separate experiment. On residues modulo four the operations are addition and doubling. A lamp lights only at zero. Reflection $x\mapsto -x$ preserves both the law and the lamp readings.

With symmetric initial memory and reflection-equivariant command selection and writing, starts 1 and 3 produce identical histories of memory and readings of every length. This includes changing links if they form part of the memory. Yet two doublings clear an individual cell and an orientation mark can make the states distinguishable.

For one initial mark the exact criterion is that the mark be 1 or 3. Four shifts by that mark restore the state. The position of the flash among the four readings taken before the shifts determines the start. This positive construction starts with an empty transcript. A related question about the asymmetry available in observations arises in [leader election on anonymous networks](https://doi.org/10.1109/71.481599).

A route found with one background setting can borrow a neighbouring cell as a temporary control. Repeat the route with that cell changed, and read every affected cell at the end. A route that works only from one prepared background consumes that preparation as a resource.

## Scope {#boundary}

[T] Link discovery, calibration and operation are realized by the evaluation operation of Actica in a model satisfying all thirteen conditions and injectivity of representation. An auxiliary numeric coordinate is never read. The inert label remains inactive.

[T] Compare two sources with the same cells, sensor and selection rule. In both cases signals act on square vertices by $t\mapsto d-t\pmod 4$. The offset pairs are $(0,1)$ and $(0,2)$. Each cell contains a square symmetry and the readout gives the image of vertex zero. Both sources satisfy all the stated Actica conditions. At widths up to three, equal initial data give identical **entire assembly states** after any number of rounds. At every width of at least four the first source starts inquiry from arbitrary assembly data and the second never starts. The general Actica conditions thus leave the emergence of selective control undecided.

[P] The source has separate read ports, initial cell roles, packet accumulation, writable code storage, a probe order, a validation rule and a goal specifying the distinctions to preserve. The initial assembly state supplies no addresses known to work, sensor table or executable tree. Assembly is a distinguished mode. For an already assembled program [recovery from arbitrary admissible phases](./autonomous-inquiry#cycle) gives a guarantee relative to the first complete experimental boundary.

[Histories of repetitions](./origin-of-choice#order) can supply roles and probe order from the dynamics. [The memory requirement](./origin-of-choice#loss) determines which links qualify.

[Experimental test](../../reference/falsifiability#assembly) · [Proofs and reproduction](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#formation-of-links)
