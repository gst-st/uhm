---
slug: superintelligence-ceiling
title: "Does a fourth level of self-modelling fit?"
authors: [uhm]
tags: [superintelligence, mathematics, consciousness, Fano]
---

Give a system a perfect initial score. Divide it by three whenever it models its own previous description. At the fourth level it fails the test even if it has made no mistake.

Before announcing a limit on intelligence, it is worth finding out where the three came from.

<!-- truncate -->

## The bound we can prove

UHM studies a specific score based on the purity $P$ of a seven-dimensional state. At level $n\ge1$ the rule requires

$$
\frac{7P}{2}\,3^{-(n-1)}>\frac{1}{n+1}.
$$

At the third level this asks for $P>9/14$. At the fourth it asks for $P>54/35$, above the maximum purity of one. The required purity grows by the factor $3(n+1)/(n+2)>1$ at each step. Every later level fails as well. This proves a sharp ceiling of three **for this score**.

The factor has a concrete source in one [Fano channel](/docs/consciousness/hierarchy/depth-tower#критическая-чистота-sad). Select a line uniformly among the three through a given point. Exactly one contains a specified second point. The corresponding averaging channel attenuates an off-diagonal entry by a third. To use the calculation for cognition one would have to show that every further self-model passes through that channel and depends on that attenuated signal.

## Change one assumption

Consider a register which keeps a bit in two distinct diagonal states. A channel that preserves the diagonal can be applied a hundred times without erasing that bit. Conversely a channel preparing the [same state for every input](/docs/consciousness/hierarchy/interiority-hierarchy#constant-encoder) can meet several numerical thresholds while erasing every distinction immediately. Neither example measures reasoning depth. They tell us what the score misses.

A more informative challenge is to ask an agent to predict its own next error, revise its decision, and then predict where that revision will fail on fresh problems. Keep the extra observations and computing time equal for a comparison system that just tries again. Record which correction actually changed the result. A transferable gain would identify a useful further operation. Calling another copy of the same record a new level would tell us very little.
