---
title: Where do connections and blank carriers come from?
description: Recover sites from a finite action table, test which signals can be routed, and recover a blank without supplying a new carrier.
---

A box has commands and distinguishable states. There is no diagram on the lid. Can we find places inside it, learn which ones can exchange a signal, and free a receiver when every place is already in use?

A **blank** is a physical configuration on which copying works. It can contain marks. Two equal records can release one of their carriers while the other retains the record. With two different records that same process can run forever without freeing either carrier.

## A position is a repeatable distinction {#cuts}

[P] Record the complete deterministic transition table on a nonempty finite set. Use a family of elementary probes with a directed path between every pair of states. One reproducible convention takes every command with no fixed point as a probe and every other command as an executor. This rule survives renaming. Other experimental choices can give different geometries. Count each probe as one step.

Let $d(x,y)$ be the shortest number of probes taking $x$ to $y$. Work backwards from the destination to find these distances. A missing path is reported separately. For a move from $x$ to a different state $b$, ask which destinations $z$ it brings strictly closer. Compare the answer with that for a reference state $o$.

$$
C_{xb}(z)=[d(b,z)<d(x,z)],\qquad
p_{xb}(z)=C_{xb}(z)\oplus C_{xb}(o).
$$

[T] Identify identical answer tables. Each remaining test is a **port**. Together they distinguish all states. Take the first step of a shortest route between two states. It brings the destination closer and cannot bring the starting point closer to itself. Comparing with the same reference preserves the difference.

Call the probes **thin** if every move that changes the state changes just one port. With thin probes, the following conditions are equivalent.

* Every assignment of bits to ports occurs.
* At every state, every port can be changed by a single probe.

For sufficiency, set one port at a time. For necessity, choose a destination differing at just that port. A first step towards it supplies a separating test, which must be that port. A line of three states has two cuts and only three of the four assignments. A directed triangle can change two cuts at once.

[T] If a hidden binary cube has all its single flips available at every state and every probe changes exactly one bit, the computed distance counts differing bits. A step towards a target reduces that count by one. The tests recover exactly the original coordinates up to naming and polarity, even when a command acts on different bits in different states. The reconstruction algorithm receives only the table and reference. This is related to [distance cuts in partial cubes](https://arxiv.org/abs/0704.0010). The separation argument here permits directed paths.

## A wire is a program {#routes}

[T] Two ports have a pure exchange if **one fixed word** of executive commands swaps their readings on every input and restores all other readings. The intervening states may differ. On a square, bitwise translations can take each corner to its transpose separately. A translation fixing the origin fixes every corner. None swaps the axes. In contrast, the two operations below realize the swap in the order $f,g,f$.

$$
f(x,y)=(x\oplus y,y),\qquad g(x,y)=(x,x\oplus y).
$$

[T] Search entire transition tables in parallel. With $N$ states, a shortest realizing word has length strictly below $N^N$. Two identical prefix transformations would allow deletion of the interval between them. Checking individual reachability first saves work. The bound is a finite decision argument and grows very quickly.

A path of $k>0$ available exchanges implements a pure end swap in at most $2k-1$ exchanges. Send the first endpoint along the path and undo the approach after the last exchange. For distinct origins and distinct destinations, simultaneous delivery by exchanges is possible exactly when each requested pair belongs to one component. Positions outside the two lists are restored. This is a [routing problem on occupied vertices](https://dspace.mit.edu/entities/publication/0db49735-d581-4f1f-868f-0870e17aeadf). A graph of **single-command** swaps can miss connections made by words.

Changing the reference flips a set of coordinates. Allow a swap that may also invert both transported values, with sign bit $r$. For a reference shift $h$ the new sign is

$$
r'=r\oplus h_i\oplus h_j.
$$

[T] A state calibrates **all** signed exchange words to pure exchanges exactly when each such word fixes that state. A common fixed point of the executive commands suffices. Requiring all probes to fix it would collapse a connected survey to a singleton. Two opposite signs on one pair obstruct calibration. If a calibration exists, all others differ from it by one common reversal per connected component of signed links, subject to the resulting state actually existing.

## A free carrier from two occupied ones {#loop}

[P] Choose five distinct positions $a,b,c,d,e$. Apply the [symmetric conservative contact](./origin-of-the-copier#contact) to four of them. It reverses the four bits exactly when two are marked. Follow it by a permutation.

$$
(u,v,w,t)=H_4(a,c,d,e),\qquad T(a,b,c,d,e)=(v,w,t,b,u).
$$

The reference bit $r$ can have either value. Encode two records $x,y$ by complementary pairs relative to that reference.

$$
E_r(x,y)=(x\oplus r,\overline{x\oplus r},y\oplus r,\overline{y\oplus r},r).
$$

[T] The second pair contributes exactly one mark to the contact. The other two selected bits differ exactly when $x=1$. Consequently the first bit leaving the contact is always $r$. It supplies the reference for the next operation.

$$
T E_r(x,y)=E_r(x\oplus y,x).
$$

| Input records | Output records | Physical use |
|---|---|---|
| $10$ | $11$ | Fill the free receiver |
| $11$ | $01$ | Release the first carrier and retain the second copy |
| $01$ | $10$ | Return the record to the first carrier |
| $00$ | $00$ | No active record arises |

The whole operation has an inverse on all 32 inputs. Mapping all four possible input pairs to just two states with one fixed blank would destroy reversibility. Equal records have redundancy. Their equality is exactly the condition for the first output to be blank.

[T] For two banks of any equal finite width a single reference suffices. Visit every pair of records once, passing along the **actual output** of the reference wire. Every visit restores it. Any complete order gives the same answer. The scan on two encoded banks agrees on installed matrices with the switch apparatus in the [copier experiment](./origin-of-the-copier#switch).

[T] The extra position is necessary for a nonempty bank in this coding and gate family. On the four input wires $(x,\bar x,y,\bar y)$, changing both inputs reverses every wire. Every permutation and every symmetric mark-preserving contact, of any arity, commutes with total reversal. Each output must reverse, but parity stays the same. Even using the other pairs fails when all pairs carry identical inputs. For two banks of $n>0$ bits the exact requirement here is $4n+1$ positions. The bound concerns fixed physical output rails, with no external parity decoder or input-dependent choice of contacts.

## Can the device find a working arrangement without reading its input? {#windows}

Call a row live when it encodes one of $10,11,01$ under either polarity. Repeating $T$ preserves membership in that set. It cannot turn a bad pairing into a good one. Try a full cycle and then rotate just four of the five positions. Keep the second position in place.

$$
R(a,b,c,d,e)=(c,b,d,e,a),\qquad D=R\circ T^3.
$$

[T] For an arbitrary raw row $z$ a working entry occurs among the first four rounds exactly at weight two or three.

$$
\bigvee_{j=0}^{3}\operatorname{live}(D^jz)
\quad\Longleftrightarrow\quad |z|\in\{2,3\}.
$$

All live rows have those weights. On these layers three ticks restore even an invalid pairing, so each round simply rotates the four positions at its boundary. Locate the two **minority** symbols. If one occupies $b$, rotate the other to $c$. Otherwise the two are neighbours or opposites on the four-cycle. A rotation puts them at $a,c$ or $a,d$ respectively. The three resulting pairs of minority positions give $01,11,10$. Four rounds return the complete initial row. For instance, $11000$ first works at the fourth entry.

$$
11000\ \longrightarrow\ 01001\ \longrightarrow\ 01010\ \longrightarrow\ 01100.
$$

[T] Four is optimal for this entry test. Of the 32 rows, 20 have usable weight and only six are live. Each fixed injective map can send at most six distinct inputs into those six states. Three maps cover at most 18. The bound counts entry times on the five sites. It does not price primitive commands or cover a controller with extra memory.

Every successful round visits both a duplicate and a free carrier. The procedure has no sensor, branch or reset. It guarantees a **visit**. Keeping the result, removing a board or detecting the successful instant requires a further interaction.

## When a whole board becomes available {#boards}

[T] For two installed binary switch matrices $P,Q$, a complete scan followed by exchange implements

$$
(P,Q)\mapsto(P\oplus Q,P)\mapsto(Q,P\oplus Q)\mapsto(P,Q).
$$

A blank occurs exactly when $P=0$, $Q=0$ or $P=Q$. For example, start with one link active on the first board and a different link active on the second. Each link will have an empty site on one side at some time. Neither board will ever be empty.

For the [two-switch apparatus](./origin-of-the-copier#switch), allow the two switches of a link to disagree, while retaining complementary physical rails and the prepared workspace. At a single link the two pairs change by

$$
((a,b),(c,d))\mapsto
((c\oplus ab,d\oplus ab),(a,b)).
$$

[T] Individual periods are 1, 2, 3 or 4. The full period divides 12, with equality already on two links. For emptiness, six phases suffice. A link of period four never clears, and the other vacancy patterns repeat after two or three steps or stay constant. Intersect the times of vacancy of the first side across **all** links modulo six. This intersection is nonempty exactly when a whole board can be freed. The second side repeats the first one tick later. The simpler shared-reference scan agrees with this device on installed matrices. It does not implement the same fault dynamics.

A blank at a known site and an unknown blank somewhere on the board have different uses. A permutation fixed in advance cannot send either of two alternative single blank positions to one target. A locator, a record of the position or a restriction on preparation changes that problem.

## How rare is a new blank? {#scarcity}

[T] Count ordered settings of the two boards on $n$ links. Each link has four switches across both boards. Count all $16^n$ settings, keeping the rail coding and workspace fixed. Write $B_n$ for the count that ever has a blank, including the initial instant, and $J_n$ for the count starting with **both boards occupied** and later freeing one.

$$
\begin{aligned}
B_n &= 6\cdot4^n-4\cdot3^n-3\cdot2^n+2,\\
J_n &= 4\cdot4^n-4\cdot3^n-3\cdot2^n+3.
\end{aligned}
$$

Each link either forbids vacancy, imposes no condition, or demands one parity or one residue modulo three. Combining links intersects these requirements. Draw the six times in a grid with two rows for parity and three columns for the residue. The admissible times form the empty set, one square, a row, a column or the entire grid.

For each square there are $4^n$ compatible settings. Count all six squares. A full row counts three times, so subtract two per row, each compatible with $3^n$ settings. A full column counts twice, so subtract one per column, each compatible with $2^n$ settings. The single all-empty setting now has weight $6-4-3=-1$, requiring a correction of two. Finally, either board can start empty in $4^n$ settings, with exactly one overlap. Removing those gives $J_n$.

| Links | All settings | Ever blank | Newly freed |
|---|---|---|---|
| 1 | 16 | 8 | 1 |
| 2 | 256 | 50 | 19 |
| 3 | 4096 | 254 | 127 |
| 10 | 1 099 511 627 776 | 6 052 190 | 3 955 039 |

The fraction $B_n/16^n$ is at most $6/4^n$. This becomes a frequency prediction only under uniform sampling. **Faithful copying changes the preparation.** A pair of identical, nonempty installed matrices releases a blank on the next scan at every width. The contrast isolates the contribution of inherited agreement. It supplies no law for how often such agreement arises.

## What the source itself supplies {#source}

[T] Two tests answer different questions.

* With five connected positions, a symmetric nonidentity conservative four-site response realizable on all backgrounds and a route from the selected quartet to that contact, the required contact can be brought to the four selected positions and the routing undone. The program returns all outside positions at each tick boundary. The proof compiles the entire cycle into the original commands.
* The direct test searches ordered placements of five distinct recovered positions. It demands all 32 preparations and searches a uniform word for each of $T$ and $R$, leaving the exterior intact. It succeeds exactly when such a placement and both words exist. The words are shortest **for the returned placement and each specified operation**. Other realizations may use fewer commands or different encodings. This test also admits devices without separate swap commands.

In the finite control the table has 32 states and eight commands. Five single flips supply the probes. The remaining commands are the four-site contact, the rotation and a passive three-cycle. The search recovers a three-command tick and a one-command rotation. Replaying them on all inputs checks the effect independently of the search. This is a reconstruction test on a deliberately constructed table.

The [Actica realization](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMedium.lean) evaluates the probes and program letters through the same action source. All thirteen conditions and action injectivity hold. Replacing the executive responses by identity keeps those conditions and the same designated probe geometry, yet destroys every exchange between distinct positions.

The dynamics can determine an operational medium once a sector, a probe convention and a reference are specified. It can make a blank available again without an incoming stream of blank boards. These facts do not force the existence of a nontrivial sector, the choice of this local law or a clock that executes the word. The five-site cycle frees capacity by retaining one copy. It does not increase the number of physical carriers.

[When does the source run a program on its own?](./autonomous-interaction#cycle) The decisive link is between a prepared state and the address it supplies for the next action.

[Experiments and rejection criteria](../../reference/falsifiability#medium) · [Proofs and independent checks](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#origin-of-the-medium)
