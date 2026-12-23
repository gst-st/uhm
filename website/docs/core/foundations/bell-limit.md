---
title: What limits the strength of a correlation?
description: A sharp CHSH bound from reversible actions, an instrument that replays pairs of events and a test of what the right side can distinguish.
---

Two observers each have two buttons and see a plus or a minus. Can the answers always agree except when both observers press their second button, when they always disagree? Give the first observer a fair bit. Copy it to the second observer, flipping it only in the exceptional case. The rule works. Neither observer can discover the other setting from the frequencies of their own signs. The rule uses both settings to generate the pair.

**A second question changes the answer.** Suppose we can replay the records as actions. Can the right observer still see the same response to a *sequence* of their own two buttons, whichever preparation was used on the left? With the response laws below, the answer for this example is no. The amount by which the two readings must differ can be calculated in advance.

## Can the order of events alone enforce the bound? {#support}

[T] The [same space of records](/docs/core/foundations/possible-futures#joint) admits strictly positive rational assignments with any rational score $-4<S<4$ and identical uniform marginals. Even a completely known order of completion cannot exclude $S=3$. What must be tested is the connection between observed counts, responses to repeated actions and a common comparison across settings. The [global assignment problem](https://arxiv.org/abs/1102.0264) concerns an additional consistency condition across contexts.

[T] For the symmetric family the [converse construction](./selection-of-dynamics#interval) gives every possible common mixed response. At $S=8/3$ with total mass 12 the two right programs together can read 22, 24 or 26 in integer units. Matching the original table leaves all three open.

## Which readings count as evidence? {#data}

[P] For each setting pair $i,j\in\{0,1\}$ use four nonnegative integer masses $c_{ij}^{++},c_{ij}^{+-},c_{ij}^{-+},c_{ij}^{--}$ with the same total $D>0$. This includes rational probabilities after clearing denominators. Write $H_{ij}$ for the mass of agreements. The usual signed correlation and CHSH score are

$$
E_{ij}=\frac{2H_{ij}-D}{D},\qquad
S=E_{00}+E_{01}+E_{10}-E_{11},\qquad T=DS.
$$

[P] In each left preparation $i$ there is an instrument with an integer reading $q$ relative to rest, and three executable programs $A_i,B_0,B_1$. Concatenation means running one program after another. No simultaneous values of all four answers are assigned. Measure the change in the increment on a second pass. With a prior history $p$ this is

$$
Q_p(w)=q(pww)-2q(pw)+q(p),\qquad Q(w)=Q_{\varnothing}(w).
$$

[P] The physical assumptions apply to all words of the declared instrument.

1. For a given probe compare its next increments at two reachable preparations. A common command preserves positive gaps and every equality between repeated sums of two such gaps. Every old gap has a preimage among the gaps after the command.
2. Each command has a follow-up that restores the initial reading and the next increment of every single probe.
3. Some reachable preparation admits no further decrease by any continuation.

[T] Integer gaps then stay exactly the same. A change of scale would give a smaller positive gap by tracing the smallest gap either forward or back. The resulting law for the two ends of a word, restoration and the lower bound imply that $F(x,y)=q(xy)-q(x)-q(y)$ is symmetric and additive in both programs, erasers realize negatives, and $Q(w)=F(w,w)\ge 0$. A negative quadratic term would drive repeated readings below every floor. Additivity cancels $p$ from $Q_p$. See [exchange](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/SourceExchange.lean), [descent](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/SourceDescent.lean) and [word response](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/WordResponse.lean).

## How the signs enter the dynamics {#replay}

[P] Send each recorded plus to a reference cell as a pulse, each minus as its eraser. The cell obeys the same response laws. Measure its positive gain $k$ by repeating the positive pulse. Within a recorded pair choose any word over the left and right ports. Each event supplies its two signs for the entire replay of that word. Require the sum of cell responses over the events to equal $k$ times the response of the corresponding instrument program. **This is an independent condition linking two experiments.** A Bell table alone does not supply an instrument with this property.

[T] Either sign gives $k$ alone. Two opposite pulses give zero, two equal pulses give $4k$. Faithful replay of **all** words in each pair is equivalent to just three readings per pair

$$
Q_i(A_i)=D,\qquad Q_i(B_j)=D,\qquad Q_i(A_i B_j)=4H_{ij}.
$$

[T] Here $Q_i$ denotes the response in row $i$. The three tests fix both diagonal terms and the mixed term $F_i(A_i,B_j)=DE_{ij}$. Expanding the two words one letter at a time proves sufficiency. This construction never needs an event with two different right settings. The additional right-only experiment measures

$$
g=Q_0(B_0 B_1)-Q_1(B_0 B_1).
$$

[T] Under these conditions $g=0$ is equivalent to equality of the second differences for **every** future word of right buttons from the two prepared starts. This is the future equivalence of Autogeny for the specified readout. Equality of single-event marginal probabilities is weaker. If the preparations are prefixes on one instrument obeying the laws also across preparations, the identity $Q_p=Q$ gives $g=0$ directly.

## The price of exceeding the limit {#bound}

[T] Execute $mA_0-n(B_0+B_1)$ in the first row and $mA_1-n(B_0-B_1)$ in the second. The notation uses repetitions and erasers, with arbitrary integer $m,n$. Denote their measured responses by $U,V$. Expansion gives

$$
0\le U+V=2m^2D+n^2(4D+g)-2mnT.
$$

[T] At $m=T,\ n=2D$ this sum equals $2D(8D^2+2Dg-T^2)$. Thus

$$
\boxed{S^2\le 8+2g/D},\qquad
g=0\ \Longrightarrow\ |S|\le 2\sqrt 2.
$$

[T] For this sign convention $S=3$ forces $g/D\ge 1/2$. A positive gap alone does not imply a violation. The input-dependent weights eliminate a variable in the proof. A [finite test](../../reference/falsifiability#bell) can use fixed weights before collecting data.

A quick check of the normalization uses the four correlations $(1,1,1,-1)$. For unit vectors on one common real inner-product space the first three entries force all four vectors to coincide. The fourth entry then has to be $1$. The experimental burden is to justify the **common** response form across settings. Four separate pairwise fits pass this check one pair at a time.

## Three physically different requirements {#controls}

| What the experiment requires | Consequence |
|---|---|
| One setting-independent finite mixture of predetermined local answers | $\lvert S\rvert\le 2$ by adding deterministic scores. |
| Replay and the same right response on every continuation | $2\sqrt 2$ is the least upper bound for the absolute score. |
| Separate replay in each row and the same single-button statistics | The two-register source reaches $S=4$ and $g=4D$. |

[T] For sharpness take two integer counters. A command adds a displacement and the reading is four times the sum of their squares. Set $A_0=(t,0),A_1=(0,t),B_0=(u,v),B_1=(u,-v)$ with $u-v=1$ and $u^2+v^2=t^2$. For a pair of displacements $a,b$ give each agreeing outcome mass $\|a+b\|^2$ and each disagreeing one $\|a-b\|^2$. Both marginals are fair. Start at $(1,0,1)$ and with $s=u+v$ replace the triple by $(u+s+2t,v+s+2t,2s+3t)$. Then

$$
D=8t^2,\qquad S=2(u+v)/t,\qquad 8-S^2=4/t^2.
$$

[T] The sequence starts at $2,14/5,82/29,478/169$. Integer descent excludes equality at finite $D$. The model constructs joint pair masses, with no claim to a local hidden variable mechanism. In the opposite control the buttons move two registers. A preparation selects which register is read. The second right button advances one register and reverses the other. The two right responses together give 32 and 0 at $D=8$. Both constructions satisfy all thirteen Actica conditions and injectivity of representation. The second breaks the common response law across preparations.

## What the two limits force {#rigidity}

[T] A shared right response makes a second prediction. Write $b=F(B_0,B_1)$, measured as $(Q(B_0B_1)-2D)/2$. For $x=D(E_{00}+E_{01})$ and $y=D(E_{10}-E_{11})$, positivity on the signed trials gives $x^2\le D(2D+2b)$ and $y^2\le D(2D-2b)$. Multiplying and using $(xy-2D^2)^2\ge0$ gives $2xy+2b^2\le4D^2$. Thus

$$
S^2+2(b/D)^2\le8 .
$$

[T] As the score approaches the Tsirelson limit, the normalized mixed response of the right programs must go to zero. Their joint response tends to twice the individual response in the same units. Even a table below the limit can refute a proposed realization. At $S=14/5$ a measured $b/D=1/3$ would give $196/25+2/9>8$.

[T] Now allow different preparations and define $L=Q_0(B_0-B_1)+Q_1(B_0B_1)$. The parallelogram identity gives $L=4D-g$. Hence $T^2+2DL\le16D^2$. At $\lvert S\rvert=4$ both terms of $L$ must vanish. Zero separation means equality of the readings under **every** subsequent program, including ones outside the right dictionary. In the first preparation the two buttons become interchangeable. In the second their sequence acts like doing nothing. This is forced for every calibrated realization at that endpoint.

## Scope of the derivation {#scope}

[T] For counts of signed branches, [recurrent switching](./routing-and-replay#switch) derives the response law and reduces faithful replay to one self-pair measurement. The [three-register control](./routing-and-replay#debit) passes all pair replays with nonnegative repeated responses and shared right buttons while violating that law.

[P] The laws and the replay test impose a positive Gram structure on the measured correlations. This explains the connection to [Tsirelson's vector characterization](https://arxiv.org/abs/quant-ph/0404076). Other routes start with [a strongly positive joint quantum measure](https://arxiv.org/abs/quant-ph/0605008) or [macroscopic locality](https://arxiv.org/abs/0907.0372). Here positivity follows from the dynamics of repeatable commands. The choice of a channel, the dynamical laws and faithful replay remain physical hypotheses. No Hilbert space, tensor product or Born rule enters the proof.

[T] A nonzero response to a repeated word excludes a fixed upper limit on the readings if the laws hold at all lengths. The supplementary sequence test has to be physically available. Ordinary Bell runs alone cannot establish it. The bound concerns exact tables admitting this extension. Statistical errors require a separate sampling model. The derivation leaves open which physical interactions realize this extension and the rest of quantum theory.

[Proofs and reproduction](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#correlations-and-replay)
