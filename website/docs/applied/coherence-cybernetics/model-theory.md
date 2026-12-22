---
sidebar_position: 5
title: Model theory of coherence cybernetics
description: Which models realize the assumptions, when readings carry their own dynamics, and what a translation must preserve.
---

# Model theory of coherence cybernetics

A device stores the diagonal of a density matrix. It can answer every question about that diagonal now. Can it predict the same measurements after a command? The [two superpositions](./axiomatics#reduction) have identical diagonals and opposite replies after a common change of basis. This is a failure of a proposed reduction that one can check inside the model.

## What has to be interpreted? {#что-такое-теория-моделей}

### The scope of a formal claim {#кк-как-формальная-теория}

A signature specifies the kinds of objects and operations in the language. An interpretation supplies sets, functions and relations for them. It is a model of the stated axioms if each axiom holds in that interpretation. An empirical application additionally identifies preparations, physical interventions and readouts. Agreement with the mathematical axioms alone cannot validate this last step.

### A minimal signature {#что-такое-сигнатура}

[D] For deterministic experiments with a fixed set of available commands, take states $S$, readings $O$, commands $A$ and the following data.

### Functions and predicates {#определение-сигнатуры}

| Symbol | Interpretation |
|---|---|
| $b:S\to O$ | What is available now, including any memory the rule can consult |
| $T:A\times S\to S$ | Effect of one command, written $T_u(s)$ |
| $V\subseteq S$ | Region to maintain |
| $k:O\to A$ | Candidate controller |

The sentence $\forall s\in V,\ T_{k(b(s))}(s)\in V$ is meaningful before we know whether it is true. A noisy sensor or a choice of possible successors requires a different signature, as in [the feedback criterion](./sensorimotor#selection).

## Exhibiting a model {#что-значит-иметь-модель}

### A finite interpretation {#определение-стандартной-модели}

Let $S=\{0,1,2\}$ and $V=\{0,1\}$. The two commands exchange 1 with 2 and 0 with 2 respectively. Take $b(s)=s$. A controller choosing the first command at 0 and the second at 1 preserves the region. Its choice at 2 is unrestricted. With a constant reading every controller fails on at least one live state.

### Matrix realization {#функция-интерпретации}

The first three states of [the Fourier family](./introduction#что-такое-кибернетика-когерентности) realize this transition table. A preparation label updated after each swap implements the first reading. The displayed scalar scores implement the constant one. In the wider [typed model](./definitions) one must also supply a frame, generator, measurement law, times and any experiential extension used by a test.

### What has been established? {#нетривиальность-стандартной-модели}

A finite example witnesses consistency of these particular requirements. It also shows that the same transitions and the same live region permit opposite answers about the existence of feedback when the observation law changes. The seven-axis matrix assumptions alone do not specify that law.

## Soundness, completeness and scope {#корректность-полнота-введение}

Soundness of a proof system means that deductions from the premises hold in every model of those premises. Completeness of a calculus for a semantics and completeness of a particular theory are different questions. The second asks whether each sentence or its negation is derivable.

### What can be decided here? {#гёделевский-контекст}

On a finite table with decidable equality and explicit lists, one can enumerate all controllers and check all permitted steps. With $m$ readings and $n$ commands there are $n^m$ functions to check. Intersecting the safe sets reading by reading avoids enumerating these functions. For a renaming constraint apply [the orbit test](./sensorimotor#selection).

### Why the signature matters {#границы-доказуемости}

Whether a theory can express arithmetic and how it is axiomatized have to be established before applying incompleteness results. Even in a small example, restricting to viable preparations does not settle every sentence. With the observation law left free, the sentence “all live states have the same reading” holds for one interpretation above and fails for the other.

### Alternative models {#нестандартные-модели}

If every numerical and operational symbol has the same interpretation in two descriptions, adding a fresh predicate for “felt” leaves all old sentences unchanged, regardless of its extension. A further premise relating that predicate to the old language would constrain the extensions. Even uniqueness of the original structure up to isomorphism could not fix an unconstrained new predicate.

## Exact reduction under intervention {#переводимость}

[T] Consider a deterministic model and a proposed compression $q:S\to Q$ onto the retained records. There exist reduced readings and updates satisfying

$$
b=\bar b\circ q,\qquad q\circ T_u=\bar T_u\circ q\quad(u\in A)
$$

if and only if

$$
q(x)=q(y)\ \Longrightarrow\
b(x)=b(y)\ \land\ \forall u,\ q(T_u x)=q(T_u y).
$$

Necessity follows by substitution. Conversely define the reading and each updated record using any input with the given record. The implication makes these definitions independent of the input and surjectivity supplies the entire domain. Induction extends the equations to every word. If the reduced model must also decide membership of $V$, require equal membership on each fibre.

The [Fourier display](./introduction#что-такое-кибернетика-когерентности) predicts its own constant future perfectly while losing membership of the two-state region. Since the two live states require incompatible commands, that display cannot support safe control. Conversely, a single command safe throughout the region allows control even if the display cannot predict its own next value.

### A stochastic reduction {#stochastic}

[T] For a finite transition kernel $P_u(x,z)$, exact prediction of the next compressed state from $q(x)$ alone requires and suffices that
$$
\sum_{z:q(z)=r}P_u(x,z)=\sum_{z:q(z)=r}P_u(y,z)
$$
for every $u,r$ whenever $q(x)=q(y)$. Necessity follows by starting at either state. The common sums define a stochastic kernel on records, proving sufficiency even for commands chosen from the record history. For example, two states can reach the same two records with probabilities $(0.9,0.1)$ and $(0.1,0.9)$. Their possible outcomes agree, so a worst-case safety check can merge this step. A probability forecast cannot.

### A category of experiments {#зачем-нужны-категории}

Fix the command and reading alphabets. Use only states, readings and updates for this construction. Take experiments as objects and maps satisfying the two equations above as arrows. Identity maps satisfy both equations. Composing two maps preserves each equation by substitution. This gives a category. Requiring surjectivity selects its quotient maps for these experiments.

### Which translations are functors? {#функторы-как-переводчики}

For each experiment identify states giving identical readings after every word. This equivalence is stable under each further command by prepending it to a word. An arrow sends equivalent states to equivalent states because it preserves readings after every word. It therefore induces a map on classes. Applying this construction to an identity or a composite gives the identity or composite on classes. This is a functor to the reduced experiments. [Adaptive observation](/docs/consciousness/foundations/phenomenal-distinction#adaptive) gives the same indistinguishability test for terminating questionnaires.

### Comparison with global access {#функтор-в-gnw}

To test whether a distinction is broadcast, specify several readers and their interventions. A report by one reader and successful use by another are distinct observations. A threshold on differentiation alone specifies neither route.

### Comparing theories {#кк-как-метатеория}

A similar name for an integration score does not supply causal transition laws. An entropy identity does not provide a generative model and an update rule. The former unconditional claim that IIT, FEP and GNW are functorial projections of this matrix model is withdrawn. [Comparing theories](../../consciousness/comparative/consciousness-theories) requires explicit common observations and rival predictions.

## Spectra and experience {#зачем-категория-опыта}

A function of the spectrum can be constant or informative. Purity is one example. A proposed target that differs for two isospectral states **cannot** be recovered from eigenvalues alone. In the other direction, constancy on each spectral class defines an exact decoder on the realized spectra. The two pure states in the opening example have the same spectrum and different responses. Their test excludes a spectral decoder for that response.

### The limit of this deduction {#природа-категориального-разрыва}

Even a constant functor into a category with an object exists. A blanket prohibition of all spectral functors would be false. For a specific target one must also supply the maps on arrows. Spectral projectors, a retained history and context can help with different tasks. Degenerate eigenspaces have no distinguished eigenbasis supplied by the state alone. The [experiential realization](../../consciousness/foundations/two-aspect-monism#теорема-единственность-фв) and its interpretation require further data.

### How to compare explanations {#сравнение-с-другими-теориями}

Hold the initial records fixed and intervene where the proposed reduction predicts equality. A different subsequent reading refutes the exact reduction. If the same report is compatible with two states that have no common safe action, every controller using only that report fails on at least one of them. A noisy empirical version needs explicit tolerances and uncertainty. [Proposed experiments](../../consciousness/empirical/practice-models) illustrate why retaining a question in ordinary memory can imitate a predicted report statistic.

## Conclusion {#резюме}

A reduced model may be sufficient for reading, prediction, or safe intervention. The relevant test depends on the task. Each claim about subjective experience needs an additional argument connecting the recorded distinctions to the person who experiences them.
