---
sidebar_position: 1
title: "The Unitary Regime of the Seven-Level Quantum Model"
description: "The unitary regime of a specified quantum model, its seven-level state space, finite clocks and contextuality."
---

# The Unitary Regime of the Seven-Level Quantum Model

Start with a complex Hilbert space, density operators, a specified Hamiltonian and a time parameter. The quantum premise (QG) supplies CPTP channels and, under the Markovian assumptions, GKSL dynamics. Finite-dimensional Bures topology alone does not recover the physical operator algebra or its composition rule. Which experiments justify those choices? The unitary limit tests the supplied equation. The two-rebit experiment below tests the choice of composition law. [Operational states and composition](/docs/core/foundations/operational-processes#process)

## Contents

1. [Connection to L-Unification](#1-связь-с-l-унификацией)
2. [Switching off dissipation and regeneration](#2-предельный-функтор)
3. [Category of Quantum-Mechanical Systems](#3-категория-qm)
4. [The restricted category equivalence](#4-функтор-редукции)
5. [Proposed classification of physical systems](#5-таксономия)
6. [Finite clock readings and conditional states](#6-дискретность-времени)
7. [What reconstruction requires](#7-прецеденты-реконструкции)
8. [Kochen–Specker Contextuality in the Holon Space](#8-контекстуальность-кш)

## 1. Connection to L-Unification {#1-связь-с-l-унификацией}

The model supplies three terms for the generator of $\Gamma$. The name “logical Liouvillian” refers to an interpretation of the dissipator. A subobject classifier supplies characteristic arrows. Representing those arrows by Hilbert-space effects, choosing coupling strengths and providing a physical clock each need additional structure. [Evolution equation](/docs/core/dynamics/evolution) · [Classifier proposal](/docs/core/foundations/axiom-omega)

## 2. Switching off dissipation and regeneration {#2-предельный-функтор}

**Theorem 2.1 (unitary regime).** Set all dissipative rates and the regenerative coupling to zero in the specified equation. With $H=H^\dagger$ in energy units, the remaining equation is

$$
\dot\Gamma=-\frac{i}{\hbar}[H,\Gamma]+\mathcal D[\Gamma]+\mathcal R[\Gamma]
\quad\longrightarrow\quad
\dot\Gamma=-\frac{i}{\hbar}[H,\Gamma].
$$

For constant $H$, $\Gamma(t)=e^{-itH/\hbar}\Gamma(0)e^{itH/\hbar}$. A pure initial state stays pure, and the representative $\psi(t)=e^{-itH/\hbar}\psi(0)$ obeys the Schrödinger equation. The projector leaves the phase of this representative free. Setting the rates to zero is an independent assumption. With the corpus definition $R=1/(7\,\mathrm{Tr}\,\Gamma^2)$ one has $R\ge1/7$ even at purity one. [Reflection measure](/docs/consciousness/foundations/self-observation#мера-рефлексии-r) · [Regenerative coupling](/docs/core/foundations/axiom-septicity#структурный-анзац-kappa0)

## 3. Category of Quantum-Mechanical Systems {#3-категория-qm}

**Definition 3.1 [D].** Here an object of $\mathbf{QM}$ consists of a finite-dimensional Hilbert space, a self-adjoint Hamiltonian and an initial density operator. The arrows compare initial states. A unitary $U$ must satisfy $U\rho_1U^\dagger=\rho_2$. Comparing dynamics would add $UH_1=H_2U$. For example, two different Hamiltonians can start from the same state and give different later probabilities.

**Theorem 3.1 [T].** For a category of holons whose arrows act by linear CPTP channels taking the specified input state to the specified output state, forgetting additional structure gives a functor to $\mathbf{DensityMat}_7$. Its object is $(\mathbb C^7,\Gamma)$ and its arrow is the underlying channel. Identity and composition are precisely those of the channels. If a controller updates a state-dependent coupling, this argument requires a channel description including the controller and its records. [Process category](../../proofs/categorical/categorical-formalism#1-категория-densitymat)

## 4. The restricted category equivalence {#4-функтор-редукции}

Consider the state category of seven-level density matrices with $P=\operatorname{Tr}\Gamma^2>2/7$ and all unitaries carrying one state to another. Let a full subcategory also require $\Gamma_{EE}>0$ on a marked axis. The inclusion is an equivalence. Every trace-one state has a positive diagonal entry, and a unitary permutation moves such an entry to the marked axis. The inclusion preserves every allowed arrow between its objects. Isomorphism classes are classified by the spectrum.

The restriction matters. The state $I/7$ has purity $1/7$. An isometry preserves the spectrum up to zero padding, so it embeds any qubit or qutrit state above the threshold, while $I/4$ falls below it. Comparing dynamical systems would also require intertwining their Hamiltonians. [Category definitions](/docs/proofs/categorical/categorical-formalism#категория-голономов-hol)

## 5. Proposed classification of physical systems {#5-таксономия}

The proposed association of unitary evolution with elementary particles, dissipation with open systems and regeneration with life is an interpretation. A qubit coupled to a bath can decohere. Neither a measured purity nor a choice of $\Omega$ specifies which bath or feedback apparatus is present. A classification by $R$ needs an independent procedure for identifying the system and measuring its dynamics.

## 6. Finite clock readings and Page–Wootters conditioning {#6-дискретность-времени}

Choose a clock with $N$ pointer labels and cyclic shift $V|k\rangle=|k+1\bmod N\rangle$. Its readout set is $\mathbb Z_N$ by construction (cf. `T-38b`). With energy levels $\hbar\omega_0 k$, consecutive Fourier-clock readings are spaced by $2\pi/(N\omega_0)$. Conditioning a joint clock–system state on such a reading requires a specified tensor product, state and clock measurement. The Page–Wootters constraint is a further input. With $N=7$ and a six-level system this model has dimension 42. At fixed $\omega_0$ the readings become dense on a circle as $N$ grows. Finite dimension alone gives neither a universal chronon nor a continuum time law. [Clock algebra](/docs/core/structure/dimension-o#алгебра-часов) · [Page–Wootters construction](/docs/proofs/dynamics/emergent-time)

## 7. Reconstructions of quantum theory {#7-прецеденты-реконструкции}

Removing two terms recovers unitary dynamics inside the chosen quantum model. The Hilbert space and probability rule already enter the calculation. In a reconstruction one asks which physical requirements on preparations, transformations, measurements and composition would force those choices. The [operational construction](../../core/foundations/operational-processes#alternative) permits competing state spaces. The [CHSH bound](./measurement#bell) under a replay law constrains one set of correlations and leaves the full state space open.

### 7.1 Which tests fix the joint state? {#71-реконструкции}

**Local tomography** means that the joint probabilities of all products of allowed local effects determine the composite state. Equal marginal distributions are much weaker. For example, two fair bits can always agree or always disagree. Their local marginals coincide, while comparing the two records from each run distinguishes the preparations.

For two real two-level systems each local symmetric matrix space has dimension three. Products span nine dimensions. A real symmetric $4\times4$ matrix has ten independent entries before trace normalization. Can an apparatus detect the tenth direction? The experiment below asks this question with a second gate, holding the local readouts fixed.

Reconstructions that use local tomography, reversible transformations or purification rely on different physical assumptions. Testing one composition rule leaves the other assumptions open. A seven-dimensional Euclidean ball used in a reconstruction also differs from the 48-dimensional space of full-rank density matrices on $\mathbb C^7$. [Hardy](https://arxiv.org/abs/quant-ph/0101012) · [Dakić and Brukner](https://arxiv.org/abs/0911.0695) · [Masanes and Müller](https://arxiv.org/abs/1004.1483) · [Chiribella, D'Ariano and Perinotti](https://arxiv.org/abs/1011.6451) · [Ball models](https://arxiv.org/abs/1111.4060) · [Höhn and Wever](https://arxiv.org/abs/1511.01130) · [Review](https://arxiv.org/abs/2011.01286)

### 7.2 An experiment with two rebits {#72-что-реконструкции-значат-для-угм}

A rebit is a two-level system with a real Hilbert space and real symmetric density matrices. Assume independent local $X$ and $Z$ eigenstate sources and analysers, a fair coin, the real tensor product, the Born rule and a coherent controlled-NOT gate. Draw a private bit $t$. For label $b$, prepare the first port in the $X$ eigenstate labelled $t$ and the second in the $Z$ eigenstate labelled $t\oplus b$. Forget $t$ and apply the gate. Its action takes $X\otimes Z$ to $J\otimes J$ under conjugation, with $J=\left(\begin{smallmatrix}0&-1\\1&0\end{smallmatrix}\right)$. Thus
$$
\rho_b=\frac{I_4+(-1)^bJ\otimes J}{4}.
$$

Every symmetric local product effect has equal expectation on the two states. A single joint measurement distinguishes the labels perfectly. Apply the same gate once more, measure $X$ and $Z$ locally, and take their parity. The probability of the prepared parity is one. Omit the analyser gate and each parity has probability one half. Reading the control in $Z$ before the preparation gate erases the difference completely. This comparison depends on availability of the specified coherent interaction. [Circuit, local tests and exact controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/RebitExperiment.lean) · [Real local tomography](https://arxiv.org/abs/1005.4870)

For real symmetric $A,B$, $\operatorname{Tr}(AJ)=\operatorname{Tr}(BJ)=0$. This explains the blind direction of the nine product probes. More generally a jointly symmetric difference is invisible to all products of real local projectors exactly when partial transposition on one port negates it. For two rebits this kernel is spanned by $J\otimes J$. If complex local effects are available, $iJ$ is Hermitian and $(iJ)\otimes(iJ)=-J\otimes J$ reveals the distinction locally through correlations. The gate experiment tests the sufficiency of the **declared local probes**. Its statistics alone do not select real or complex quantum mechanics. [Operational alternatives](../../core/foundations/operational-processes#alternative)

The nonlinear feedback law also depends on operational resources. A fixed environment, channel and partial trace produce an affine map. On the specified canonical ray, the exact nonlinear target requires repeated preparations and heralded success. [Resource bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/feedback.md)

## 8. Kochen–Specker Contextuality in the Holon Space {#8-контекстуальность-кш}

The Fano-line projectors $\Pi_\ell=\sum_{i\in\ell}|i\rangle\langle i|$ commute. The populations $p_i=\Gamma_{ii}$ give one classical distribution reproducing all of their contexts. Additional bases can test contextuality.

**The rays.** Take the seven coordinate rays of $\mathbb R^7$ and the eight rays $\tfrac12(e_a\pm e_b\pm e_c\pm e_d)$ on each of the seven complements of Fano lines. These weight-four supports give the $63$ rays of $E_7$, or $126$ unit vectors counting signs. They form $135$ orthogonal bases, each ray in $15$ bases. Of $1953$ distinct pairs, $1008$ have noncommuting projectors. [Enumeration and numerical feasibility check](https://github.com/gst-st/uhm/blob/main/website/scripts/check_core_numbers.py)

**T-201′ [T].** No assignment of zeroes and ones to these rays puts exactly one 1 in every basis. The obstruction is independent of the state. Every orthogonal subset extends to a basis in this family. To check extension, start with each ray and recursively append every ray orthogonal to the whole current set. All maximal sets have size seven.

**Proof.** A proposed assignment selects one coordinate ray $e_o$. On a four-point support $P$ containing $o$, fix the sign at $o$ positive. The eight rays split by parity of the number of minus signs into two orthogonal bases of that four-plane. Complete each with the same three outside coordinate rays, all valued zero. Thus each parity class has one selected ray.

For each $j\in P$ other than $o$, exactly one other support $Q$ contains $o,j$. Indeed two Fano lines avoid both points, and their complements intersect exactly in that pair. Any selected ray on $Q$ forces both selected rays on $P$ to have its sign at $j$. Opposite signs would make the two rays orthogonal.

To see that this orthogonal pair occurs in a tested basis, write $P=\{o,j,a,b\}$ and $Q=\{o,j,c,d\}$. Add a copy of each ray with both signs outside the intersection reversed. Add the remaining coordinate axis. The four points $a,b,c,d$ also form a line complement. On this support choose opposite relative signs to the original pair on $a,b$ and on $c,d$. The two possible relative signs between those blocks give the last two orthogonal rays.

Applying the sign constraint at every $j$ makes the two selected rays on $P$ identical, contradicting their different parities. $\blacksquare$

**A smaller test.** One can reproduce a critical family of 36 bases by a finite search. List the coordinate rays first, then supports in [line order](../gauge-symmetry/g2-structure#октонионное-умножение-и-g2). Order each support by increasing index and the sign patterns lexicographically with $+$ first. List the bases as increasing tuples of ray indices in lexicographic order. Try deleting each basis in turn, keeping the deletion whenever the remaining equations still admit no assignment. To decide feasibility, select one ray in a remaining basis and remove all bases it covers, forbidding every other ray in those bases. Try every permitted choice. The resulting 36 bases admit no assignment, and deleting any one of them permits one. This tests irreducibility under deletion. Other deletion orders can yield smaller families.

A physical test requires the ability to implement the selected bases and to identify the same projector across different settings. The commuting line readout alone cannot do this. In reconstruction G3 the scalar subcontext covers every context in the proposed dense topology. Sheafification there identifies all spectral characters. A physical realization must preserve the distinctions used by the test. [Ruuge’s construction](https://arxiv.org/abs/0906.2696) · [Context checks](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/verify_context.py)

**Related models and definitions**

- [Physics Correspondence](/docs/proofs/physics/physics-correspondence)
- [Quantum Measurement](/docs/physics/quantum-mechanics/measurement)
- [Evolution of Γ](/docs/core/dynamics/evolution)
- [Emergent Time](/docs/proofs/dynamics/emergent-time)
- [Axiom Ω⁷](/docs/core/foundations/axiom-omega)
- [Coherence Matrix](/docs/core/dynamics/coherence-matrix)
- [Dimension O](/docs/core/structure/dimension-o)
- [Critical Purity](/docs/proofs/dynamics/theorem-purity-critical)
- [Categorical Formalism](/docs/proofs/categorical/categorical-formalism)
- [Physics — Overview](/docs/physics/overview)
