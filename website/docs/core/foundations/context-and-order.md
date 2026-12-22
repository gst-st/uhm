---
title: When two actions suffice
description: How to identify a closed system with two return tests, detect independent switches and distinguish calibrations with a joint experiment.
---

Two commands give different results when their order changes. Can those commands reconstruct the entire device? Sometimes they reveal only part of what it can do. The difference is particularly hard to spot when every single-command measurement agrees.

**[T] There is an exact boundary for a finite Actica sector.** Two return experiments identify a closed system of eight actions. If a common next step preserves every undirected link, every pair with detectable order dependence generates such a system. The remaining degrees of freedom can be separated. Their presence can be tested independently.

[Memory for order](./order-and-memory) derives step preservation from a condition on compression and detects it from the distribution of doubles.

## Two experiments before geometry {#pair-test}

[P] Take a [closed sector](./sign-and-reciprocity#source) with an idle command $e$, consistent composition and distinguishability of commands at each preparation. Comparisons include every admissible future substitution. These properties require checks beyond the 13 Actica axioms. As in function composition, the first command executed in $ab$ is $b$.

Find two commands with $ab\ne ba$. Compare the following three-step sequences with single actions.

$$
aba=b,\qquad bab=a.
$$

[T] These two equalities are necessary and sufficient for the pair to play the role of two generators of the quaternion group $Q_8$. Associativity alone gives $(ab)^2=a^2=b^2$. Write $j$ for the common square. It differs from the identity since otherwise the commands would commute. Since $a^2=b^2$, the square commutes with both commands. Conjugation by the second inverts the first, so $j=j^{-1}$. The product table closes on

$$
e,\ a,\ b,\ ab,\ j,\ ja,\ jb,\ ba.
$$

Why are the eight states distinct? Any collision would give an incomplete stable record of the table. By the [shared loss criterion](./sign-and-reciprocity#pair) it would identify both orders, contradicting the first experiment. From any preparation, repeating the two original commands reaches exactly eight distinct outcomes. For arbitrary words, equality of outcomes in the table is equivalent to equality of outcomes in Actica itself.

Order dependence alone is weaker. A rotation and a reflection of a triangle are order sensitive, yet no pair of its symmetries passes both return tests with distinct orders.

## A common continuation at both endpoints {#transport}

Call two preparations neighbours under command $a$ if one application of the command takes one to the other in either direction.

[P] **Preservation of a step.** Apply the same command $b$ to both preparations. Require that the results are still neighbours under $a$. The direction may change. The test covers every action in the sector, including composites.

[T] Testing the identity and its neighbour suffices. The exact condition is

$$
\forall a,b\quad ab=ba\quad\lor\quad aba=b.
$$

For distinct orders, exchanging roles gives the second return. Pick any such reference pair. Ask whether a trial command commutes with the first and with the second. There are four possible profiles. Two commands have the same profile exactly when their difference commutes with the **entire** sector. Such actions are called central. Repeating any central action returns to the start. All other actions have the same square $j$, independently of the reference pair.

[T] Every command can be written as an action from the eight-element group and a central remainder. The group already includes the central exchange $j$. To separate it from the remaining switches, choose a binary question on the centre that adds answers modulo two and distinguishes the exchange from the identity. Existence of this question is proved on the finite list of commands. Given that choice, the decomposition is unique and the two coordinates multiply independently. The result is a direct product

$$
G\simeq Q_8\times K,\qquad z^2=e,\quad zw=wz\quad(z,w\in K).
$$

The switch group $K$ may be trivial. This class is known in the [theory of Hamiltonian 2-groups](https://www.cs.uleth.ca/~morris/Research/Color%20Automorphism%20Group-jaco-final-revision.pdf#page=5). Here the decomposition is derived from repeatable actions. The machine proof does not invoke the external classification.

## When the sign is shared {#selection}

[T] Under step preservation, all stable binary questions taken together leave exactly two preparations at each port. They differ by $j$. This holds even in the presence of independent switches. Those switches give additional ports.

Can every central action be obtained by rearranging commands alone? Take a program that returns to the identity. Allow arbitrary permutations with the same command multiplicities. Each adjacent swap either preserves the outcome or changes it by $j$. Both possibilities occur. Thus reordering a returning program has at most two possible outcomes, regardless of length. Length three already suffices to see both.

The following statements are equivalent in this class.

* Every central action can be obtained by permuting some returning program.
* Every command returning to the identity in two applications gives either $e$ or $a^2$ after one step.
* The reference pair generates the entire sector. There are no independent switches.
* Any two incomplete stable records share a lost distinction.
* Forward and reverse pulses [cancel between distinct ports](./sign-and-reciprocity#laws).
* There is exactly one way to assign all commands to the eight-element group, preserving products, fixing that group and leaving a central remainder.

Together, step preservation and generation of all central actions by reordering are **necessary and sufficient** for the joint record of binary questions to be the finest of all incomplete stable records. Neither the ports nor their count need to be specified in advance. Given a table of $n$ commands, the test uses $O(n^2)$ table lookups. This bound excludes acquisition of the table and verification of observational completeness.

## An experiment separating two calibrations {#contrast}

Calibrate the same reference group of eight. Consider two different extensions to the entire source that preserve products and leave a central remainder. Use the [double-pass instrument](./interaction-and-orientation#observers) with a unit preparation at all four ports, reading at the starting port of the reference group.

[T] Every single-command reading agrees. So do the readings of arbitrarily long programs confined to the reference group. Yet some central switch $z$ is interpreted as the identity by the first calibration and as the exchange by the second. Take any command on which they disagree and use its remainder under the first calibration.

| Trial | First calibration | Second calibration |
|---|---:|---:|
| Only $a$ | 4 | 4 |
| Only $za$ | 4 | 4 |
| Sum of the two drives on a common preparation, then a second pass | 16 | 0 |

In the last row, add the forward-minus-reverse responses **before** the second pass. Cascading the commands would be a different experiment. In one case the amplitude doubles and its square quadruples. In the other the contributions cancel. A single instruction is insufficient for this meter. Two suffice to distinguish any specified pair of different calibrations. The separating trial depends on the pair.

A joint reading needs a common preparation. Combining the first switch measured on one subpopulation with the second on another leaves the joint frequency undetermined. Even two half-frequency marginals allow either perfect agreement or perfect opposition.

## Scope checks {#controls}

Every ordered pair of commands was tested on five finite tables. The short test was compared with direct exploration of reachable states and return counts.

| Source | Order matters | Both returns with distinct orders | Entire source |
|---|---:|---:|---|
| $C_2^3$ | 0 | 0 | No |
| Triangle symmetries | 18 | 0 | No |
| $Q_8$ | 24 | 24 | Yes |
| $Q_8\times C_2$ | 96 | 96 | No |
| $Q_{16}$ | 144 | 48 | No |

In the fourth case two fixed interpretations of the extra switch agreed on 16 single trials. Of 256 ordered pairs, 24 distinguished them. In the fifth case the interaction occurs inside the source even though step preservation fails globally.

These results give a [discriminating experiment](../../reference/falsifiability#paired-calibration) and [machine-checked criteria](https://github.com/gst-st/uhm/tree/main/verification/operational-reconstruction/network#context-and-order). The shared three-dimensional geometry concerns distinguishable histories of the specified instrument. The Actica axioms alone do not select such a physical source.
