---
title: What the source determines
description: Which claims about phase, geometry and the observer survive a change of readout on the same dynamics?
---

# What follows from the dynamics alone?

Hold every transition of a source fixed. Can two readings of this very source disagree about whether a phase exists? If they can, a theory of the underlying world must explain which distinctions persist when we change the observer.

## One source, two incompatible conclusions {#witness}

[T] Consider a realization of all thirteen Actica conditions, including a separate check of injectivity. Its commands translate two integer counters. Use the same starting state and identical actions throughout. Two readouts meet the same [response laws](#port) and agree on the first unit displacement.

| Change | Consequence |
|---|---|
| Read $4a^2$ | Two complementary switches are impossible. Any two nonzero displacements of the measured coordinate have a nonzero mixed response. |
| Read $4(a^2+b^2)$ | The reflection $S(a,b)=(a,-b)$ and exchange $T(a,b)=(b,a)$ are complementary. No third switch can send $(1,0)$ to a nonzero direction orthogonal to both axes, even with arbitrary command sequences. |
| Join two copies and add their readings | There is a phase shared by three complementary switches. The normalized responses lie on a sphere. |

The first two rows change only the port. The third changes the composition. All three have deterministic realizations. Even exact agreement with the sphere cannot settle the origin of quantum probability.

[Same source](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSwitchWitness.lean) · [Two copies](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSwitchDouble.lean) · [Construction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSwitchFour.lean)

## What is assumed {#port}

[P] Measure the change $q(x)$ of an integer reading after a word of actions $x$. Write $xy$ for executing $x$ then $y$. Actica connects declared actions to actual evaluation. Autogeny identifies histories when every continuation gives equal readings. Three additional conditions concern this port.

1. Compare increments of the same probe on two reachable preparations. Applying the same command to both preserves positive gaps and equalities of integer multiples of gaps. Every old gap is still obtainable from some pair.
2. Each command admits a continuation restoring the initial reading and all single-command increments there.
3. Some reachable preparation admits no continuation with a lower reading.

[T] The [response theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/SourceDescent.lean) gives a symmetric pairing additive in each word and a nonnegative size

$$
B(x,y)=q(xy)-q(x)-q(y),\qquad N(x)=B(x,x).
$$

The [squared distance](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/WordGeometry.lean) $d^2(x,y)=N(x)+N(y)-2B(x,y)$ vanishes precisely for histories with identical futures on this port. This geometry describes distinguishable preparations. A spacetime interpretation would require independent propagation and clock measurements.

**The finite case is decisive.** If this reading also has an upper bound, the entire relative response is zero. Indeed $N(x^n)=n^2N(x)$, whereas upper and lower bounds on the raw readings bound every second difference. Finite instruments can approximate this regime over a finite range. Extending it indefinitely needs an explanation of the growing resource.

[Exchange](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/SourceExchange.lean) · [Actual source](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSwitchSource.lean) · [Ceiling obstruction](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSwitchGeometry.lean)

## When a phase emerges {#order}

[P] A switch replaces each command by a word. It changes how a preparation is built. Appending two commands in opposite orders would leave all future readings unchanged. Calibrate each switch on command pairs by $B(Sa,Sb)=B(a,b)$ and $B(Sa,b)=B(a,Sb)$. A [two-output test](/docs/physics/quantum-mechanics/measurement#split-response) can establish this calibration.

[T] Let $D_S(x)=B(Sx,x)$. Switches compose from right to left. The following conditions are equivalent.

1. For every word of length at most two, $N(Sx\,Tx)=N(Sx)+N(Tx)$. We call these switches complementary.
2. The orders give opposite responses to every reference, $B(STx,y)=-B(TSx,y)$.
3. For $J=ST$, $B(J^2x,y)=-B(x,y)$.
4. Every word satisfies $D_S(x)^2+D_T(x)^2\le N(x)^2$.

Single commands remove the diagonal terms. Pairs make the remaining cross terms cancel. Additivity extends the test to all words. Moving the switches across the pairing gives the reversal law. For the bound, project onto the two switched words by signed repetitions. Conversely, combine $x$ with $Sx$ and with its inverse. Both preparations saturate the first component with opposite signs. The second must vanish on both, forcing $B(Sx,Tx)=0$. Only the switch test is finite for a finite alphabet. The port laws concern the full orbit.

[Calibration](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSwitchCalibration.lean) · [Equivalence](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSwitchOrder.lean) · [Bound and converse](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSwitchBound.lean)

## When is the phase shared? {#shared-phase}

[T] The pair $(B(x,y),B(Jx,y))$ rotates by a quarter-turn under $J$ on the first word. But $T$ reverses that orientation. Requiring $JT=TJ$ on a preparation forces its measured size to vanish.

A shared phase is an executable substitution $C$ preserving $B$, with $B(Cx,y)=-B(x,Cy)$, commuting with both switches on observable classes. **It exists exactly when a third calibrated switch $U$ is complementary to both.** Take $C=STU$. Passing a generator through the other two changes the sign twice. Conversely take $U=TSC$. This neither fixes an orientation nor gives continuous rotations.

For three complementary switches,

$$
D_S(x)^2+D_T(x)^2+D_U(x)^2\le N(x)^2.
$$

The three switched words have equal size and pairwise zero mixed terms. Combining them with their measured coefficients and applying Cauchy's inequality proves the bound. In the doubled example $U(a,b,c,d)=(d,-c,-b,a)$ and equality holds for every word. A related bound for quantum observables is [Wehner and Winter, Lemma 1](https://arxiv.org/pdf/0710.1185#page=3). Inferring a law for composing independent systems requires further tests, including [local tomography](https://arxiv.org/abs/1005.4870).

[Phase](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSwitchPhase.lean) · [Converse](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSwitchCompletion.lean) · [Sphere](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSwitchSphere.lean)

## The observer {#observer}

[T] Set $u=STx$, $v=TSx$, $N=N(x)>0$. The two sizes agree, yet $d^2(u,v)=4N$. For any common probe $z$,

$$
N(uz)-N(vz)=4B(u,z),\qquad N(uz)+N(vz)=2N+2N(z).
$$

The sum prevents any fixed continuation from reducing both sizes. The difference tells the source when feedback can help. This is [internal access](/docs/consciousness/foundations/interiority-theory#inner-test). The proof also gives a limit on the attribution of subjective experience.

[Access](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSwitchAccess.lean) · [Control](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSwitchControl.lean) · [Checks](/docs/reference/falsifiability#phase-test) · [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ResponseSwitch.vr)
