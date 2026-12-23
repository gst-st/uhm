---
sidebar_position: 2
title: Theory of Interiority
description: "What spectra, distances and recorded histories can tell us about reports of experience."
slug: /consciousness/foundations/interiority-theory
---

# Theory of Interiority

## "What Is It Like to Be a Bat?"

Thomas Nagel’s question invites us to separate a bat’s ability to distinguish two echoes from what hearing them is like for the bat. Suppose we can predict exactly which way it will turn. We could still ask which features of the echoes matter to it, how it compares them and what would count as evidence for our description of its experience.

The [two-aspect interpretation](./two-aspect-monism) motivates a model [I]. We choose a register, describe its state and ask whether those data predict independent judgements. In a study with human participants these might include which sound seems louder and which two sounds seem most alike. The first mathematical question is whether our measurements even determine the proposed register.

## Which differences can the observer use? {#inner-test}

[T] Take the [two preparations](/docs/core/foundations/phase-and-access#observer) $u=STx$ and $v=TSx$ of equal positive size. An observer who reads size after appending available probes is blind to the order for **all** probe sequences exactly when $B(u,z)=0$ for each available probe $z$. Reversing the reference along with the preparation also erases the contrast.

Suppose the source can instead read the raw register and apply $u$ and $vv$. Starting from unknown $w\in\{u,v\}$, append $u$. If $q(wu)-q(w)>q(u)$ append $vv$, otherwise stop. The comparison succeeds only on the first branch. Every future reading then agrees with the baseline in both cases. Hidden states need not coincide.

This is a test for access through action. An extra bit with no effect on any present or future response admits no decoder from these observations. To interpret access as felt experience one must supply independent grounds for the attribution.

[Proof](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSwitchSource.lean)

## Reduced Matrix of Experience {#редуцированная-матрица-опыта}

In the $7\times7$ state $\Gamma$, E is one labelled axis. A partial trace requires a tensor product. Reading one population and six coherences does not supply that product.

### Definition

Choose a total state $\rho_{\rm tot}$ on a specified tensor product $\mathcal H_E\otimes\mathcal H_{\rm rest}$ and define
$$
\rho_E=\operatorname{Tr}_{\mathcal H_{\rm rest}}\rho_{\rm tot}.
$$
A declared lift may supply $\rho_{\rm tot}=\mathcal E(\Gamma)$; alternatively it is measured independently. The lift, factor and calibration are part of the augmented record. A compression is a different construction and requires conditioning on a nonzero weight.

For the native one-dimensional axis, $P_E\Gamma P_E=\gamma_{EE}P_E$ normalizes to $P_E$ whenever $\gamma_{EE}>0$. Its spectrum is then $\{1\}$ and its entropy zero; at zero weight the conditional state is undefined. In particular $\gamma_{EE}=0.20$ is a weight, not a nontrivial normalized spectrum.

### What determines the spectrum?

[T] The product $\Gamma\otimes\sigma$ has native marginal $\Gamma$ for **every** state $\sigma$ of the second register. That register can therefore be pure or mixed for the same native data. A [choice of total dimension](/docs/core/structure/dimension-e#rho-e-7d-42d) alone leaves the register and its preparation unspecified.

Conversely, the partial trace generally loses correlations. To show that a record suffices for a proposed target, check that the target agrees on all preparations giving the same record. This [criterion](/docs/applied/coherence-cybernetics/reconstruction-identifiability#fiber-theorem) applies even when the record includes the native coherences and a history.

For a normalized register state on $\mathcal H_E$, the spectral theorem gives an orthonormal basis with
$$
\rho_E|q_i\rangle=\lambda_i|q_i\rangle,\qquad
0\le\lambda_i\le1,\qquad\sum_i\lambda_i=1.
$$

The numbers are spectral weights. At a repeated eigenvalue the state determines the entire eigenspace and leaves the choice of basis inside it free. Reading a weight as intensity or a subspace as a quality is a proposal [I/H] that needs a separate test.

## Numerical Examples of Computing $\rho_E$ {#числовые-примеры-rho-e}

Fix $\Gamma$ and choose a six-dimensional second register in the diagonal state with the listed spectrum. Tracing out the first factor of the product returns exactly that diagonal state.

| Register | Spectrum in decreasing order | $\lambda_1/\lambda_2$ |
|---|---|---|
| A | $(.17,.17,.17,.17,.16,.16)$ | $1$ |
| B | $(.52,.23,.11,.07,.04,.03)$ | $52/23$ |
| C | $(.38,.30,.15,.09,.05,.03)$ | $19/15$ |

### How concentrated is the spectrum? {#геометрия-спектра}

For $\lambda_2>0$ the ratio of the two largest weights is invariant under unitary conjugation of this register. Both $(1/2,1/2,0,0,0,0)$ and the uniform six-component spectrum give 1. The first is supported on two dimensions and the second on six. Even the effective dimension $\exp S(\rho_E)$ differs, taking values 2 and 6. A native $G_2$ transformation preserves the ratio only if the chosen lift and readout guarantee it.

[H] If the ratio predicts a narrower attentional focus, specify how to measure selectivity and test the prediction on new stimuli. A model using only this ratio must predict equal selectivity for the two spectra with ratio 1.

## Four components of a record

[D/I] We use four fields to describe a history $z_{\le\tau}$ up to time $\tau$. The names of the fields express their proposed roles in the model.

$$
\mathrm{Exp}(z_{\le\tau}) := (\mathrm{Intensity}, \mathrm{Quality}, \mathrm{Context}, \mathrm{History})
$$

### Spectral weights and intensity

[D] Define $\mathrm{Intensity}(\rho_E)$ as the ordered list of eigenvalues with multiplicity. For the spectrum $(0.6,0.3,0.1)$ the first mode carries twice the weight of the second. The sum of the weights is always one. Even a change that makes every sound seem louder cannot increase all the weights at once. A model of absolute loudness must say how it predicts a rating under that constraint.

### Spectral projectors and quality

The canonical spectral record is
$$
\rho_E=\sum_{\lambda\in\operatorname{Spec}(\rho_E)}\lambda P_\lambda,
\qquad \mathrm{Quality}_{\rm sp}(\rho_E):=\{(\lambda,P_\lambda)\}.
$$
Each $P_\lambda$ projects onto the complete eigenspace for the distinct eigenvalue $\lambda$. For simple eigenvalues it is a rank-one ray $P_\lambda=|q_\lambda\rangle\langle q_\lambda|$. At a degeneracy, rotating a basis within that eigenspace changes individual eigenvectors without changing $\rho_E$; those rays are not identified by the state. Near a degeneracy, resolving separate modes requires a spectral-gap/error bound. The full-state metric below avoids this choice altogether.

A separately calibrated quality-ray map may take values in $\mathbb P(\mathcal H_E)$; it need not select eigenvectors. Rays identify nonzero vectors differing by a nonzero complex scalar, and normalized representatives differ by phase. Interpreting these data as timbre, colour or character is an empirical bridge [I/H], not a consequence of diagonalization. See [spectral readouts and degeneracies](/docs/proofs/categorical/categorical-formalism#3-функтор-f-на-объектах).

### Context

[D] Keep the six labelled [coherences](/docs/core/dynamics/coherence-matrix#недиагональные-элементы-когерентности) incident on $E$ in a fixed frame.

$$
\mathrm{Context}(\Gamma) := (\gamma_{EA},\gamma_{ES},\gamma_{ED},\gamma_{EL},\gamma_{EO},\gamma_{EU})
$$

[I/H] Each proposed connection below needs an independent observation of the corresponding judgement.

| Coherence | Proposed interpretive modulation **[I/H]** |
|-----------|-------------------------------------------|
| $\gamma_{EA}$ | Attention — how actively the system processes interiority content |
| $\gamma_{ES}$ | Structural context — bodily sensations, spatial grounding |
| $\gamma_{ED}$ | Dynamic context — temporal unfolding, rhythm of experience |
| $\gamma_{EL}$ | Logical context — conceptual framing (at L2) |
| $\gamma_{EO}$ | Emotional tone — connection to basic dispositions |
| $\gamma_{EU}$ | Unity — how much experience is integrated into a unified "self" |

### History

[D] Fix a recording window $T_{\mathrm{mem}}>0$. Retain the time associated with every reading so that reversing the order generally changes the record.
$$
\mathrm{History}(\tau,T_{\mathrm{mem}})=h,\qquad
h(s)=\rho_E(\tau+s),\quad -T_{\mathrm{mem}}\le s\le0.
$$

An investigator may have the whole trajectory while the system itself can consult only its current state. The converse is also possible. In the [forecast experiment](/docs/core/foundations/continuation-goal#forecast) even the full observed history of the pair omits a separate counter used by the device. A forecast of habituation or surprise should specify which record the predictor actually receives and test its added value over the present state alone.

## Projective Space of Qualities

[I] In one proposed readout each quality label receives a point in the projective space $\mathbb{P}(\mathcal H_E)$. Multiplying a vector by any nonzero complex scalar preserves the same ray. For normalized representatives this freedom reduces to global phase. The space of rays is

$$
\mathbb{P}(\mathcal{H}_E) := (\mathcal{H}_E \setminus \{0\}) / \sim
$$

with the equivalence relation

$$
|\psi\rangle \sim |\phi\rangle \quad \Leftrightarrow \quad \exists c \in \mathbb{C}^*: |\psi\rangle = c|\phi\rangle
$$

For $\dim(\mathcal H_E)=n$ this gives the following properties.

| Property | Description |
|----------|-------------|
| Compactness | $\mathbb{P}(\mathbb{C}^n)$ is compact |
| Connectedness | $\mathbb{P}(\mathbb{C}^n)$ is connected |
| Isomorphism | $\mathbb{P}(\mathbb{C}^n) \cong S^{2n-1} / U(1)$ |
| Dimension | $\dim_{\mathbb{R}}(\mathbb{P}(\mathbb{C}^n)) = 2n - 2$ |

For finite $n$, this projective space is path-connected and compact. Compactness gives a finite $\varepsilon$-net for every $\varepsilon>0$, not a finite number of states: for $n>1$ there are uncountably many rays. For $n>1$ the FS diameter is $\pi/2$; for $n=1$ the space is one point. A continuous path in the mathematical space does not prove that a physical system can traverse it under its actual controls.

## Fubini-Study Metric {#метрика-фубини-штуди}

A participant might report that red is closer to orange than to blue. To turn that judgement into a test we need a map fixed independently of the answer.

Choose a complex inner product and the Fubini–Study geometry on its ray space. The formula below uses **unit-normalized representatives**; for arbitrary nonzero representatives divide the overlap by $\|\psi\|\,\|\phi\|$. The [enriched-Yoneda results](/docs/proofs/categorical/categorical-formalism#enriched-yoneda) then apply to this specified metric space. This is not a consequence that Čencov–Petz forces a unique quantum metric: [Petz classifies a family](/docs/core/foundations/mathematical-foundations#ченцов-петц), and a psychological metric still needs calibration.

The distance between two rays is

$$
d_{FS}([|\psi\rangle], [|\phi\rangle]) := \arccos(|\langle\psi|\phi\rangle|) \in [0, \pi/2]
$$

where $[|\psi\rangle]$ is the equivalence class of vector $|\psi\rangle$ in $\mathbb{P}(\mathcal{H}_E)$.

**Numerical example.** Let $|q_{\text{red}}\rangle = \begin{pmatrix}1\\0\end{pmatrix}$ and $|q_{\text{orange}}\rangle = \begin{pmatrix}\cos 15°\\\sin 15°\end{pmatrix}$. Then:

$$d_{FS} = \arccos(|\cos 15°|) = 15° \approx 0.26 \text{ rad}$$

And for $|q_{\text{blue}}\rangle = \begin{pmatrix}0\\1\end{pmatrix}$:

$$d_{FS}(\text{red}, \text{blue}) = \arccos(0) = \pi/2 \approx 1.57 \text{ rad}$$

The assigned vectors have that distance ordering. Their colour names are illustrative; the ordering becomes a prediction about perception only after independently calibrating the colour-to-ray map.

For unit representatives $d_{FS}=0$ means the rays coincide and $d_{FS}=\pi/2$ means they are orthogonal. For a differentiable normalized local representative the line element is

$$
ds^2 = \langle d\psi|d\psi\rangle - |\langle\psi|d\psi\rangle|^2
$$

## Full Metric on the Experiential Space

Fix an experiential register of dimension $n$, a native E-projector $P_E$, a common clock/window $[-T,0]$ with $T>0$, and a record
$$
X=(\rho_E,C_E,h),\qquad C_E=P_E\Gamma(I-P_E),\qquad
h\in C([-T,0],\mathcal D(\mathbb C^n)),\quad h(0)=\rho_E.
$$
Here $C_E$ is the native E-star written as a matrix, distinct from the scalar $C=\Phi R$. Define the Bures distance on normalized register states by
$$
F(\rho,\sigma)=\left(\operatorname{Tr}\sqrt{\sqrt\rho\,\sigma\sqrt\rho}\right)^2,
\qquad d_B(\rho,\sigma)=\sqrt{2(1-\sqrt{F(\rho,\sigma)})}.
$$
It is a metric also at repeated eigenvalues and rank-deficient states; the smooth tensor formula needs stricter hypotheses. See the [Bures state-space construction](/docs/proofs/categorical/categorical-formalism#631-bures-топология-на-densitymat).

One valid product metric on these records is
$$
d_{\mathcal E}(X_1,X_2)=\sqrt{d_\lambda^2+\alpha d_B(\rho_1,\rho_2)^2+\beta d_C^2+\gamma d_H^2},
$$
where
$$
d_\lambda=\|\operatorname{sort}\lambda(\rho_1)-\operatorname{sort}\lambda(\rho_2)\|_2,
\quad d_C=\|C_1-C_2\|_{\rm HS},\quad
d_H=\frac1T\int_{-T}^0\|h_1(s)-h_2(s)\|_{\rm HS}\,ds.
$$
Take fixed $\alpha,\beta,\gamma>0$. Component triangle inequalities followed by the Euclidean triangle inequality prove the product triangle inequality. The Bures term separates current states; the context norm separates contexts; zero history integral implies equality everywhere for continuous histories. With merely measurable histories, quotient by equality almost everywhere. The spectral term is optional and redundant for separation, but may express a calibrated weighting of spectral changes. On physical systems or augmented records with further hidden fields this is only a pseudometric unless the descriptor is injective.

The old sum of distances between arbitrarily indexed eigenrays is not a state metric: for $\rho=I_2/2$, the bases $(|0\rangle,|1\rangle)$ and $(|+\rangle,|-\rangle)$ give a sum $\pi/2$ although the state is unchanged. Spectral projectors and $d_B(\rho,\rho)=0$ remove that ambiguity. FS remains valid for separately declared individual rays.

:::warning Calibration and data coverage
Weights, register choice, clock units and context mapping are model inputs fixed before confirmation. Align actual timestamps and preserve missing intervals; interpolation is an additional model, and a missing history cannot be silently replaced by zero distance. The mathematical metric does not determine a psychological dissimilarity scale.
:::

:::info Conditional joint transport [T]
Let $U$ be a native unitary and $V$ a unitary identification of the two experiential registers, applied to both compared records. Require
$$
\Gamma_a'=U\Gamma_aU^\dagger,\quad P_E'=UP_EU^\dagger,\quad
\rho_a'=V\rho_aV^\dagger,\quad h_a'(s)=Vh_a(s)V^\dagger\quad(a=1,2),
$$
with the same time coordinate, weights and declared semantic mapping. Then $C_a'=UC_aU^\dagger$, so all distances above are unchanged by unitary invariance of spectra, fidelity and the HS norm. If the native E-axis is held fixed, require $UP_EU^\dagger=P_E$; a general $G_2$ rotation need not satisfy this. A compatible lift/readout must establish the register relation; it does not follow from native covariance alone. Different clocks or morphologies require their own validated transport, not an automatic equality of phenomenal geometry.
:::

## Levels of Completeness of Description

These are levels of detail of the **selected descriptor**, distinct from the capability levels of the [canonical hierarchy](/docs/consciousness/hierarchy/interiority-hierarchy#типизированный-вход).

| Description | Data | Mathematical scope |
|---|---|---|
| Spectral | Sorted eigenvalues with multiplicity | Does not determine the register state |
| Register | $\{(\lambda,P_\lambda)\}$, equivalently $\rho_E$ | Determines the specified normalized register, including degeneracies |
| Contextual | $(\rho_E,C_E)$ | Adds the declared native E-star |
| With history | $(\rho_E,C_E,h)$ | Adds the recorded trajectory on the common window |

Completeness here is relative to those recorded fields. A claim about the entire augmented state or phenomenal target requires separate identification on its observation fibres.

## The Isospectrality Problem

Distinct register states can have the same spectrum. For example, $\rho_1=\operatorname{diag}(3/4,1/4)$ and $\rho_2=H\rho_1H^\dagger$ with the Hadamard unitary $H$ are different matrices with the same eigenvalues. Their corresponding spectral projectors differ and $d_B(\rho_1,\rho_2)>0$.

Thus the spectrum alone does not identify the state, while the weighted projectors do. At a degeneracy a change of eigenbasis within one eigenspace does **not** produce a different state. Reading isospectral distinctions as “equal intensity, different quality” is a testable interpretation [I/H] after the readout is fixed, not a deduction about two experiences from the eigenvalue equation alone.

## What would a quality prediction look like?

The [L2 predicate](/docs/proofs/consciousness/interiority-hierarchy) requires $A_1$, strict $P>2/7$, $R\ge1/3$, $\Phi\ge1$ and the chosen $D_{\rm diff}\ge2$. These are properties of the model record. What a person will say about an individual stimulus requires a further prediction.

### The colour red [I/H]

Have the participant match the shade and rate brightness separately. Vary the background while holding the central light fixed. Calibrate a map to rays on one set of displays. On new displays, ask whether the nearest ray predicts the chosen match and whether a spectral weight predicts brightness. A single high weight cannot identify a shade without a rule relating a mode to that shade. Repeat after adaptation to test whether the recorded history improves prediction.

### Pain [I/H]

A person can describe a pain as sharp or dull and also rate its strength. Compare descriptions at similar reported strength, then compare strength ratings within one description. A model using only strength should fail to separate qualities at the same rating when it assigns identical records. Test whether adding a ray or context improves prediction on held-out reports. An unavailable report leaves that comparison unresolved.

## The E-Slice and the Full Content (T-301) {#e-срез-и-полнота}

The E-slice is a descriptor of the specified $\rho_E$, together with a chosen native context and history. Neither the native label E nor a general Yoneda statement supplies the extension, a unique spectral basis at degeneracy or a proof of phenomenal completeness.

- A full-rank native state has **48 real coordinates**: seven real populations with one trace relation and 21 complex coherences. “28” counts mixed real/complex slots, not independent real parameters. The [21-pair taxonomy](/docs/consciousness/phenomenology/qualia-structure#двадцать-один-и-семь) remains a selected interpretation.
- Every supported oriented cycle gives a diagonal-rephasing invariant. The seven Fano holonomies $H_p=\arg(\gamma_{ij}\gamma_{jk}\gamma_{ki})$ are seven selected readings, not the only invariants: full $K_7$ has cycle rank 15; sparse support requires its own cycle basis. Missing support is not a zero angle.
- The [qualia passport](/docs/consciousness/phenomenology/qualia-structure#паспорт-квалиа) retains state/frame provenance, support, readout, extension and uncertainty. L2 refers to the chosen $A_1$ plus all four Cap$_2$ conditions of the [canonical hierarchy](/docs/consciousness/hierarchy/interiority-hierarchy#типизированный-вход), not an R/Phi pair gate or phase reading alone.

These are complementary typed records. Whether they identify a target quality requires an observation model and a justified empirical bridge; no counting argument supplies the bridge.

## Connection to Neuroscience

[H] A proposed neural correlate needs measurements independent of the reports it is meant to predict. Specify how the neural signal is encoded in $\Gamma$, how $\rho_E$ is obtained and which observations would count against the prediction. For example, if the largest spectral weight predicts arousal, compare it with an independent assessment of arousal across new sessions. A successful test of that prediction would still leave content identification open.

Likewise $\Phi$ measures relative off-diagonal weight in a specified basis. Rotating to an eigenbasis sets it to zero for the same state. To compare it with functional connectivity we need both a fixed basis and a measurement of connectivity made independently of that basis choice.

## Unity of Experience

### The Binding Problem

Show a red ball moving right and a blue ball moving left. Someone may correctly name both colours and both directions yet pair them incorrectly. Can a model predict **which colour went with which direction** beyond its success on the separate features?

### Candidate UHM Binding Hypothesis [H]

UHM proposes that declared native E–U coherence and register integration can be predictors of a specified binding response [H]. These are mathematical diagnostics before they are psychological explanations.

For a **fixed measured basis of the normalized experiential register**, write $r_{ab}=(\rho_E)_{ab}$ and define
$$
\Phi_E:=\frac{\sum_{a\ne b}|r_{ab}|^2}{\sum_a r_{aa}^2}.
$$
This preserves the integration formula while identifying its actual state and basis. The denominator is positive for a normalized state. This is distinct from the native global $\Phi$; a one-dimensional compressed E-axis gives $\Phi_E=0$. Choosing an eigenbasis makes the numerator zero, so the basis cannot be selected afterwards to support a binding claim.

The complex number $\gamma_{EU}$ has no ordered comparison with zero. Possible declared real predictors are
$$
b_{EU}=|\gamma_{EU}|,\qquad
\chi_{EU}=\frac{|\gamma_{EU}|^2}{\gamma_{EE}\gamma_{UU}}\in[0,1]
\quad\text{if }\gamma_{EE}\gamma_{UU}>0.
$$
The bound follows from the positive $2\times2$ principal minor. At zero denominator PSD forces the coherence to vanish, but the normalized ratio remains undefined. A signed real part requires a separately fixed phase reference. Neither a positive magnitude nor a threshold on $\Phi_E$ proves a unified self or clinically identifies dissociation.

A testable binding proposal declares the response (for example a cross-modal matching judgement), the fixed encoder/register basis, calibration uncertainty and candidate predictor before outcomes. Compare held-out responses and controlled changes against models using the separate populations, global $\Phi$ and task difficulty. Preserve null results, missing data and source changes; do not fit a “dissociation threshold” to the confirmation labels. Replicated predictive or intervention evidence would support that particular bridge, not an unrestricted clinical or phenomenal identification.

:::note Relation to the chosen hierarchy
$C=\Phi R$ uses native global integration; it contains neither $b_{EU}$ nor $\Phi_E$ as a separate term. L2 requires $A_1$ and all four Cap$_2$ conditions, including strict purity and the declared differentiation mode. The binding proposal adds an empirical target and protocol; it is not a replacement gate.
:::

## Structure of the Experiential Space

```mermaid
graph LR
    subgraph Input["Components"]
        I["Spectral weights {λᵢ}"]
        Q["Spectral data {(λ, Pλ)}"]
        C["Context {γₑᵢ}"]
        H["History ρₑ#40;τ#41;"]
    end
    subgraph Output["Result"]
        Exp["Exp#40;z≤τ#41;"]
    end
    I --> Exp
    Q --> Exp
    C --> Exp
    H --> Exp
```

The spectral weights lie in the simplex $\Delta^{n-1}$. A separately chosen ray readout takes values in $\mathbb P(\mathcal H_E)$. The weighted spectral projectors determine the entire register state.

## Computing the record

| Operation | Complexity | Note |
|-----------|------------|------|
| Eigenvalues of $\rho_E$ | $O(n^3)$ | Standard diagonalisation |
| Fubini-Study metric | $O(n)$ | Inner product |
| Full metric $d_{\mathcal{E}}$ | $O(n^3+Mn^2)$ | $M$ sampled history matrices with the HS integrand; specified quadrature |

If the sampling step $\Delta\tau$ divides the window and both endpoints are included, $M=1+T_{\mathrm{mem}}/\Delta\tau$. Record the quadrature rule and preserve missing observations. A sampled trajectory can miss a difference between samples.

Which of these fields can the system use to predict its own next response? [Self-observation](./self-observation) distinguishes that test from calculating $R$ or $C$ on the investigator’s record.
