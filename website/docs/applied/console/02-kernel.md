---
sidebar_position: 2
title: "02 · The kernel specification"
description: Proposed numerical routines for a seven-axis estimate, missing phases, model-dependent outputs and validation tests.
---

# 02 · The kernel specification

[design] The kernel operates on a versioned estimate. Each output should say what was measured, what was supplied by the model and what remains unresolved.

## §1. Representation of Γ {#представление}

Use a versioned estimate for numerical inputs.

- `gamma`: a $7\times7$ complex Hermitian matrix, PSD, unit trace — axis order fixed as $[A,S,D,L,E,O,U]$.
- Store covariance in an explicit real basis of the traceless Hermitian space, with a mask of unresolved coordinates. At zero magnitude a phase coordinate is singular. Missing covariance means unknown uncertainty.
- Record the source of each entry. Measurements and self-reports use separate labels.
- `t`: timestamp, for trajectory assembly.

**Validation and projection.** Reject missing or nonfinite matrices as estimates. A reflection prompt without measurements bypasses the numerical path. For a proposed repair in Frobenius norm, take the Hermitian part $(A+A^\dagger)/2=U\operatorname{diag}(\lambda)U^\dagger$ and return

$$
U\operatorname{diag}\bigl(\max(\lambda_i-\tau,0)\bigr)U^\dagger,\qquad
\sum_i\max(\lambda_i-\tau,0)=1.
$$

[T] In this basis, discarding off-diagonal entries of a candidate state preserves positivity and trace and can only reduce squared distance. The remaining least-squares problem on the probability simplex gives the common shift $\tau$ by the multiplier for unit sum. For eigenvalues $(0.8,0.4,-0.2,0,0,0,0)$ the nearest spectrum begins $(0.7,0.3)$. Clipping and renormalizing gives $(2/3,1/3)$ instead. Keep the input, correction size and altered coordinates. A repaired state can disagree with measured data.

## §2. Eleven numerical outputs {#инварианты}

Each routine requires the relevant coordinates and model inputs. Omit any result that depends on an unresolved quantity unless a bound over its possible values is supplied.

**Purity $P$ [T].** Compute $\operatorname{Tr}(\Gamma^2)\in[1/7,1]$. This is unitary invariant. The [structural cut](/docs/core/dynamics/viability) $P>2/7$ is a convention (T-5 [D]).

**Reflection $R$ `[D]`.** `R = 1.0 / (7*P)`. Unitary invariant. Range $[1/7, 1]$; the normalised proximity to $I/7$. Consciousness band $R \geq 1/3$ (equivalently $P \leq 3/7$; [self-observation](/docs/consciousness/foundations/self-observation#формы-r)). This is the *canonical* $R$; do not confuse it with $R_\varphi$ (below) — the two are distinct working forms and the kernel exposes both under their own names.

**Self-model quality $R_\varphi$ `[T]`.** Requires an explicitly specified self-model map $\varphi$. For the **linear anchor-mixing** family ([T-249](/docs/proofs/categorical/formalization-phi#дф-производная)),

$$\varphi_{\mathrm{lin}}(\Gamma) := R(\Gamma)\,\Gamma + (1 - R(\Gamma))\,I/7 = (1-k)\,\Gamma + k\,I/7, \qquad k = 1 - R(\Gamma) = 1 - \frac{1}{7P(\Gamma)},$$

then `R_phi = 1 - fro(gamma - phi_lin(gamma))**2 / fro(gamma)**2`, which reduces identically to $R_\varphi = 1 - (1 - R)^3 \in [0, 1]$ and is unitary-invariant. Do **not** conflate $\varphi_{\mathrm{lin}}$ (weight $R$ on $\Gamma$, $1-R$ on $I/7$) with the **coherent dephasing-anchor** map $\varphi_{\mathrm{coh}}(\Gamma) := (1-R)\,\mathcal{P}_\alpha(\Gamma) + R\,I/7$ or the **anchored** map $\varphi_J(\Gamma) := (1-R)\,\mathcal{P}_\alpha(\Gamma) + R\,|\psi\rangle\langle\psi|$ ([T-334](/docs/reference/status-registry)). Where a trained anchor $\rho_\theta$ is supplied ([formalization of $\varphi$](/docs/proofs/categorical/formalization-phi#механизмы-rφ)), $\varphi_\theta(\Gamma) = R\,\Gamma + (1-R)\,\rho_\theta$ is evaluated instead.

**Integration $\Phi$ `[D]/[T]`.** Computed directly from the canonical fixed-frame coherence ratio of [dimension-U](/docs/core/structure/dimension-u#мера-интеграции-φ) and [T-129](/docs/proofs/consciousness/operationalization#t-129):

$$\Phi(\Gamma) = \frac{P - P_{\mathrm{diag}}}{P_{\mathrm{diag}}} = \frac{\sum_{i \neq j} |\gamma_{ij}|^2}{\sum_{i=1}^7 \gamma_{ii}^2}, \qquad P_{\mathrm{diag}} = \sum_{i=1}^7 \gamma_{ii}^2.$$

Algorithm: `P_diag = sum(diag(gamma).real**2); Phi = (P - P_diag) / P_diag`. Because $\mathbb C^7$ has prime dimension $7$, it admits **no** nontrivial tensor factorisations or bipartitions; $\Phi$ is an $O(1)$ fixed-frame algebraic ratio, **not** an enumeration over bipartitions and **not** invariant under arbitrary unitary rotations. Range $[0, 6]$, obeying $\Phi \leq 7P - 1$ (hence $\Phi \leq 2$ inside the conscious window $P \leq 3/7$); access criterion $\Phi \geq 1$ `[D]`, which algebraically implies $P \geq 2/7$ (`T-129 [T]`).

**Differentiation $D_{\mathrm{diff}}^{7D}$ `[D]`.** In the native 7D state space, the kernel computes the canonical **7D native proxy** of [operationalization](/docs/proofs/consciousness/operationalization#t-128):

$$\mathrm{Coh}_E(\Gamma) = \frac{\gamma_{EE}^2 + 2\sum_{j \neq E} |\gamma_{Ej}|^2}{P} = \frac{\|\pi_E(\Gamma)\|_F^2}{P} \in [0, 1], \qquad D_{\mathrm{diff}}^{7D}(\Gamma) = 1 + 6\,\mathrm{Coh}_E(\Gamma).$$

Algorithm (with axis $E$ at index `4` in $[A,S,D,L,E,O,U]$): `coh_E = (gamma[4,4].real**2 + 2*sum(abs(gamma[4, j])**2 for j != 4)) / P; D_diff_7D = 1.0 + 6.0 * coh_E`. Range $[1, 7]$; working threshold $D_{\mathrm{diff}}^{7D} \geq 2$ `[D]`. Fixed-frame (depends on axis $E$). The spectral von Neumann measure $\exp S_{vN}(\rho_E)$ is defined **only** when an extended experiential register $\mathcal H_E$ with an explicit tensor factorisation and partial trace $\rho_E$ is supplied; it is **never** equated with $\exp S_{vN}(\Gamma)$ on the full $7\times 7$ matrix $\Gamma$ (at $|E\rangle\langle E|$, $D_{\mathrm{diff}}^{7D} = 7$ while $\exp S_{vN}(\Gamma) = 1$; at $I/7$, $D_{\mathrm{diff}}^{7D} = 13/7$ while $\exp S_{vN}(\Gamma) = 7$).

**Gap map [D].** On a resolved nonzero entry return $|\sin\arg\gamma_{ij}|$ in the specified frame. Distinguish zero magnitude, a signal below resolution and a missing phase. The optional [operational convention](/docs/core/dynamics/gap-operator#конвенция-нулевой-когерентности) assigns $\mathrm{Gap}_{\rm op}=1$ below a declared cutoff. Keep the mask with that display value. It carries no measured angle. [Phase error bound](/docs/applied/coherence-cybernetics/engineering-insights#карта-прозрачности)

**Mandalagram `[D]`.** A pure reshape: the 7 populations `diag(gamma).real` and the 21 coherences `(magnitude, phase)` laid on the 7-node / 21-edge chart ([coherence matrix](/docs/core/dynamics/coherence-matrix), [Gap diagnostics](/docs/applied/coherence-cybernetics/engineering-insights#фано-паттерны)). No computation, only layout — this is the render model the UI consumes.

**Archetype `[T]/[D]`.** Threshold the diagonal at $\tau$ (default mean population $1/7$) to a 7-bit word $\{p_i > \tau\} \in \{0,1\}^7$, then syndrome-decode to the unique nearest codeword among the **16 codewords of the Hamming code $H(7,4)$** ([T-224](/docs/applied/coherence-cybernetics/syndrome-calculus#теорема-сигма)). Returns the codeword id (0–15) plus the margin to the nearest neighbouring codeword. Keep this strictly distinct from the **9 nonempty orbit types** of axis subsets under the finite Fano collineation group $\mathrm{GL}(3,2)$ ([T-256](/docs/reference/status-registry), [Mathematical kernel](/docs/reference/mathematical-kernel)) — neither classification is a $G_2$ orbit partition of thresholded diagonals.

**Mode [D].** Require a specified [generator decomposition](/docs/core/operators/lindblad-operators#триадная-декомпозиция). For its three rate terms $F_i$ one possible display uses $\|F_i\|_F/\sum_j\|F_j\|_F$ when the denominator is positive. These are shares of total magnitude. Opposite terms can cancel. Compare $\sum_iF_i$ with the observed rate over a calibrated interval, accounting for discretization and observation error. Two snapshots alone cannot identify the terms.

**Meaning `[D]`.** `Meaning = P * D_diff_7D * Phi * R_phi` — a chosen composite scalar indicator (per [Meaning](/docs/consciousness/ethics-meaning/meaning#пиковый-потенциал), infinitely many monotone products exist and there is no unique canonical scalar of meaning). Returned both as the scalar and as its four factors, so the UI can show *which* factor is smallest.

**Freedom `[D]` (conditional `T-89 [T]`).** Given an **explicitly supplied $C^2$ potential $V$** on a smooth domain in the 48-real-dimensional state space and a critical point $\Gamma_*$, define the [Hessian score](/docs/consciousness/ethics-meaning/freedom#количественная-мера):

$$\mathrm{Freedom}_V(\Gamma_*) := 1 + \dim\ker\operatorname{Hess}_{\Gamma_*} V \in [1, 49].$$

Numerically, the kernel forms $\operatorname{Hess}_{\Gamma_*} V$, computes its eigenvalues, and evaluates `Freedom = count(abs(hessian_evals) < tol) + 1`, returning the count together with the flat eigenvectors. By [T-89](/docs/consciousness/ethics-meaning/freedom#количественная-мера) (`[T]` under the Morse–Bott hypothesis), the nullity equals the tangent dimension of a smooth critical manifold; without Morse–Bott regularity, higher-order terms can eliminate flat paths despite zero quadratic modes. If no potential $V$ is supplied, `Freedom` is returned as `null`. The score is neither CPTP-monotone nor a standalone measure of personal agency without an independent policy-repertoire model.

## §3. Confidence propagation {#доверие}

[C] For a smooth scalar function and a calibrated covariance $\Sigma$, the first-order delta method gives $\operatorname{Var}(\widehat f)\approx\nabla f^\top\Sigma\nabla f$. This approximation can fail at a projection boundary or when the first derivative vanishes. Thresholded words and Hessian nullities can jump. For those outputs report the possible values across the uncertainty set, or mark them unresolved. A missing covariance never implies zero error.

## §4. The optical-construction guardrails {#гардрейлы}

Before any readout is released, the kernel runs three guardrail checks ([Mathematical kernel](/docs/reference/mathematical-kernel), [Reconstruction identifiability](/docs/applied/coherence-cybernetics/reconstruction-identifiability)) and attaches the verdicts:

1. **Chart type (`T-256 [T]+[I]`).** Which of the 9 nonempty Fano collineation orbit types and which state sectors does this reading actually resolve? A questionnaire estimate resolves populations and magnitudes but is phase-blind; the kernel tags which sectors are trustworthy for *this* estimate, so downstream code never reads a phase-dependent Gap value off a phase-blind anchor.
2. **Anchor licence (`T-257 [H]`).** If any external signal fed the estimate, does it carry an identified physical coupling model (light/sleep timing, physiological telemetry) or is it an unmodelled ephemeris/natal claim? Under the coupling-channel hypothesis ([T-257](/docs/applied/coherence-cybernetics/engineering-insights#карта-прозрачности), [Status registry](/docs/reference/status-registry)), unmodelled planetary/natal inputs are rejected at ingestion as an architectural policy, not silently used.
3. **Formal gate [D].** Check the [four margins](/docs/applied/coherence-cybernetics/implementation#пороговые-значения) over compatible estimates. Preserve the distinction between failure, uncertainty and incompatible evidence. Passing this model test gives no direct verdict about a person's health or ability to act.

## §5. The internal API {#api}

The kernel exposes one entry point and a typed readout:

```
readout = kernel.evaluate(estimate: GammaEstimate,
                          prev: GammaEstimate | null,
                          model: ModelSpec | null,
                          potential: PotentialSpec | null = null) -> Readout
```

[design] The model supplies the frame, self-model and optional generator terms. Return values or bounds with their source, resolution mask, uncertainty method and correction flags. Keep a separate unavailable result for each missing dependency. The same calculation can be reused across instruments only if their inputs have the stated meaning.

## §6. Testing and numerical discipline {#тесты}

[Pr] Test the implementation against known states and incompatible inputs.
- **Analytic identities** checked against random density matrices to $\sim 10^{-12}$, including $R_\varphi = 1-(1-R)^3$ for the linear anchor-mixing family $\varphi_{\mathrm{lin}}$ (`T-249 [T]`) and $\Phi \leq 7P - 1$ (`T-129 [T]`).
- **Boundary states** hitting exact canonical values: at $I/7$, $P = 1/7$, $R = 1$, $\Phi = 0$, $D_{\mathrm{diff}}^{7D} = 13/7$; at $|E\rangle\langle E|$, $P = 1$, $R = 1/7$, $\Phi = 0$, $D_{\mathrm{diff}}^{7D} = 7$; at the uniform pure state $|u\rangle\langle u|$, $P = 1$, $R = 1/7$, $\Phi = 6$.
- **Unitary-invariance tests (strictly scoped):** under random $U \in U(7)$ (and in particular $G_2 \subset SO(7) \subset U(7)$), the oracle verifies invariance **only of true unitary/spectral invariants** — $P(\Gamma)$, $R(\Gamma) = 1/(7P)$, the spectrum (eigenvalues) of $\Gamma$, and $R_\varphi(\Gamma)$ for $\varphi_{\mathrm{lin}}$.
- **Frame-dependence and covariance tests:** explicit negative tests verify that fixed-frame quantities ($\Phi$, $\mathrm{Coh}_E$, $D_{\mathrm{diff}}^{7D}$, Gap map, Hamming $H(7,4)$ codeword) are **not** basis-invariant under generic unitary or $G_2$ rotations, while transforming covariantly under axis permutations (and preserving the $H(7,4)$ code under $\mathrm{GL}(3,2)$ Fano collineations).
- **Monotonicity tests:** monotonicity of the composite Meaning indicator in each of its four factors.

A build that fails any oracle does not ship — the readout's authority rests on the kernel computing the corpus's exact definitions without smuggling in false invariances.

**Where this leads.** [03 · Anchors and estimation](/docs/applied/console/anchors) specifies how a real `GammaEstimate` is produced from each of the three evidence types, with the full self-audit instrument and the measurement-bridge mathematics.
