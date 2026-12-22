---
title: How the order of actions creates a third direction
description: A local pulse rule leads to orientation, a shared scale for observers and an exact criterion for cubic growth.
---

Send a single pulse. One command delivers it to one output. Another delivers it elsewhere. Both outputs differ from the input. We have yet to measure a length, choose axes or even count the ports on the device.

**[T] For the sources defined below, that fork suffices.** Connect the commands in either order. The pulse will reach the same fourth port with opposite signs. Comparing the two orders gives a third independent direction. All instruments with positive calibration see cubic growth in the number of distinguishable histories. Conversely, cubic growth makes a fork detectable at every port.

[Preparing an opposite signal](./sign-and-reciprocity) derives both transfer rules for a finite Actica sector using a return experiment, paired comparisons and tests for information loss. Below they can also be tested directly on a device.

## What the source must support {#devices}

[P] A port lets us inject and read a signal. The set of ports is finite and nonempty. Signals are integer valued and the response $R_a$ to a command is additive. The full finite menu is repeatable and closed under two operations.

* A cascade $ab$ feeds the output of $b$ into $a$. Hence $R_{ab}=R_a R_b$.
* Each device can be reversed, with $\bar{\bar a}=a$ and $\overline{ab}=\bar b\bar a$. Recovery of the input remains to be established.

[P] Write $e_i$ for a unit pulse at port $i$. Test two rules on the raw commands, including the available cascades.
$$
(R_{\bar a} e_i)_j=(R_a e_j)_i,\qquad
(R_a e_i)_j+(R_{\bar a} e_i)_j=0\quad(i\ne j).
$$
Reciprocity on the left also applies at the input itself. Cancellation on the right is required only between distinct ports. Together they mean that transmission between different ports changes sign upon exchanging input and output. Two ports share an edge if some command passes a nonzero pulse between them. Assume every port can be reached from a reference port along such edges.

## Why the scale becomes common {#transport}

[T] Write $E_a=R_a+R_{\bar a}$. Cancellation kills every off-diagonal entry. Each port still has its own multiplier $d_a(i)$. Pick any edge with transmission $r=(R_b e_i)_j\ne0$. Adding the cancellation tests on $ab$ and $\bar a b$ gives
$$
0=(E_aR_b+R_{\bar b}E_a)_{ji}=(d_a(j)-d_a(i))r.
$$
The two ends must have the same multiplier. Equality travels along paths to the entire source. This step uses closure under cascades and works even without reciprocity. On a connected device the local cancellation test is **equivalent** to every $E_a$ acting as a scalar.

## Where the interaction comes from {#interaction}

Distinguish two experiments. In the first, repeat the same preparation for each trial and add the differences between forward and reversed responses. For a history $x$ this gives
$$
D_x=\sum_{a\ \mathrm{in}\ x}(R_a-R_{\bar a}),\qquad D_{xy}=D_x+D_y.
$$
In the second, feed the output of one program into another. Reversing the cascade swaps the order and cancels two minus signs. Subtracting the reversed run gives
$$
D_{T(x,y)}=D_xD_y-D_yD_x.
$$
[T] The program $T(x,y)$ can be compiled into the original menu. Expand the product of differences into a sum of cascades. Reverse the command in every negative term. The result is a finite list of trials. No dedicated turn instruction is supplied.

The double pass $D_x^2$ equals its reversal. It is half the sum of the forward and reversed runs and hence scalar. Reciprocity gives $D_x^\top=-D_x$. Consequently
$$
D_x^2=-q(x)I,\qquad q(x)=\sum_j (D_x e_i)_j^2\ge0.
$$
Define $K(x,y)=q(xy)-q(x)-q(y)$. Expanding the square gives $D_xD_y+D_yD_x=-K(x,y)I$. This yields the [deflection laws](./selection-and-observers#turn), including
$$
D_{T(T(x,y),z)}=2(K(x,z)D_y-K(y,z)D_x).
$$

## Telling a fork from two names for one command {#dimension}

[T] Use $a,b$ also for single trials. Every pair satisfies
$$
q(T(a,b))=\delta(a,b)=4q(a)q(b)-K(a,b)^2.
$$
Strict positivity is equivalent to a fork at a fixed input. Recording destinations suffices even when pulse amplitudes and signs are hidden. A fork makes an exact prediction in the units of this protocol.

| Trial | First | Second | Sum of trials | Order contrast |
|---|---:|---:|---:|---:|
| Sign-reversed double pass | 4 | 4 | 8 | 64 |

The new direction is orthogonal to both original ones. Even repetitions, undo and all available integer roots of their combinations cannot produce it. Why is there no fourth direction? An operator orthogonal to both anticommutes with each, hence commutes with their product. If also orthogonal to the order contrast, it must both commute and anticommute with that contrast. The contrast has nonzero scalar square. Only the zero response remains.

Both program length and radius allow growth exponents 0, 1 and 3. On a connected source growth is cubic exactly when there are at least three ports. **There must then be exactly four.** Every pulse path compresses to a single command. Two destinations beyond the input force a further one, and all commands exhaust those four addresses. A connected instrument with three or five ports would immediately refute this model for that instrument.

## Why eight transformations appear {#eight}

[T] The round trip $R_{\bar a}R_a$ is scalar and equals $R_a^\top R_a$. Its multiplier is an integer sum of squares. A value above one would give unbounded gain under repetition in a finite menu. This leaves zero and one. The former extinguishes every signal. In the latter case each column sends the pulse to a single port with unit magnitude. A common diagonal leaves either $\pm I$ or a map squaring to $-I$.

For a fork $X=R_a,\ Y=R_b$ the second case gives $XY=-YX$. Any further map squaring to $-I$ either agrees up to sign with one of the two or anticommutes with both. It then commutes with their product and equals that product up to sign. The full list of nonzero maps is
$$
\pm I,\quad \pm X,\quad \pm Y,\quad \pm XY.
$$
This is the quaternion group $Q_8$. We count actions on signals. Labels can repeat and a zero command may also exist. The algebra is familiar from the [theory of quaternions and standard involutions](https://jvoight.github.io/quat-book.pdf#page=56). Here the pulse tests force its multiplication table. The [7/8 branch](./generation-of-seven) shares the cardinality and has a different composition law.

## What observers see {#observers}

[T] An instrument prepared with $v$ and read at $i$ reports $-(D_x^2v)_i=v_i q(x)$. For $v_i>0$ all such instruments agree on distinguishability under every continuation. Squared distances differ by a single factor. Reversing every command preserves all $q$ and $K$ but flips the sign of $K(T(x,y),z)$ when the input trials are relabelled consistently. Order defines a relative orientation. Lengths alone cannot select an absolute handedness.

Count distinct endpoints as well as paths. Three independent reversible unit shifts on an infinite integer lattice give cubic growth in the radius. Identifying one coordinate modulo a fixed period leaves all three local moves available but eventually gives quadratic growth.

## Where the argument stops {#scope}

* Drop sign changes in transmission. Keep the commands, cascades, reciprocity, destinations and squared amplitudes at every output for every input. The network stays connected and has the same fork. Cancellation fails. The order test now gives 0 instead of 64 and this readout identifies all histories.
* On the same four ports retain just one axis and its powers. The source splits into pairs. The common scale survives and growth becomes linear.
* Two independently controlled copies obey both local rules. A trial reads 4 in one bank and 0 in the other. Distances cease to be proportional.
* Restrict access to two programs and their sums. A scalar square is still possible. Without closure under cascades the order contrast can be unavailable.

The ability to act alone does not imply these premises. Dimension here concerns distinguishable histories. A physical interpretation requires independent identification of such a source, a link to displacements of bodies, [stability across scales](../../geometry/common-limit) and signal propagation tests. See the [test protocol](../../reference/falsifiability#pulse-test) and [machine proofs](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#orientation-from-raw-devices).
