---
slug: incompleteness-theorem
title: "Where a self-model loses a distinction"
authors: [uhm]
tags: [incompleteness, Lawvere, category-theory, theory, mathematics]
---

A machine stores a map of itself. On the map, two rooms share a single label. Ask the machine which room it is in and the map cannot help. Ask whether a fire exit is available and it might answer perfectly.

What exactly has been lost?

<!-- truncate -->

## Two tests of a map

Write $m(x)$ for the description of state $x$. A yes-or-no question $p$ can be answered from the description alone exactly when it has the same answer on any two states with the same description. Necessity follows by asking the same decoder twice. For sufficiency assign that common answer to each description that occurs.

Suppose now that the description is itself a state and one insists on asking **the same question unchanged** before and after applying the map. This requires $p=p\circ m$. If $m(x)\ne x$, the question “is this precisely $x$?” breaks the equality, provided that question is allowed. This is [the predicate separation result](/docs/core/foundations/consequences#неполнота-лоувера).

The difference matters. A map that swaps the labels of two rooms preserves all the information. Apply the same swap again to recover the room. The unchanged question can nevertheless give the wrong answer. Treating a relabelling as irreversible information loss would condemn a perfectly good map.

## Can the machine ask the missing question?

A stronger diagonal argument needs a table $E(x,y)$ of binary answers whose rows include every permitted question about the columns. When rows and columns have the same domain and the question $d(x)=1-E(x,x)$ is permitted, no row can represent it. At its own index that row would disagree with itself.

The burden is to show that the proposed machine has that table, that common domain and that permission to form a new question. None follows from storing a model of itself. Neither argument proves the arithmetic incompleteness of UHM.

A practical audit starts with a pair of states that the representation merges. Find a permitted intervention after which the required answers differ. That single witness tells the designer which distinction needs to be restored. [How to test future actions](/docs/reference/mathematical-kernel#operational-kernel).
