---
sidebar_position: 10
title: Diagnosis with Uncertainty
description: Model checks, gate margins, and the distinction between numerical examples and physical measurements
---

# Diagnosis with Uncertainty

A diagnostic verdict depends on the observation family, thresholds and reconstruction. Report which latent distinctions the measurements can resolve.

## Input checks

Specify the frame, preparation, dynamics, time calibration, available controls, experiential extension and readout. Check Hermiticity, positivity and trace. Use the observation law $p_\rho(y\mid u)$ to construct the set $K$ of compatible records. If $K$ is empty, the data and the model disagree at the chosen tolerance. A failed search alone leaves feasibility open. With several compatible states the [requested verdict may still be unique](./reconstruction-identifiability#fiber-theorem).

## Four gate margins

$$
m(\rho)=(P-2/7,\ R-1/3,\ \Phi-1,\ D_{\rm diff}-2).
$$

For nonempty $K$, a record passes when the first margin is positive and the others nonnegative. Report acceptance if all pass, rejection if all fail, and **unresolved** if they disagree. The failed condition can differ from record to record.

[T] For example, suppose calibration restricts $K$ to $I/7$ and a uniform pure superposition, with the seven-dimensional proxy. The mixture fails the purity cut. The pure state fails reflection but passes purity, integration and differentiation, since $\mathrm{Coh}_E=13/49$. Every condition passes somewhere, yet no record passes them together. Combining the best margins independently would fabricate a positive verdict.

Name the proxy $D^{7D}=1+6\mathrm{Coh}_E$ explicitly. It does not replace an experiential entropy readout. $C=\Phi R\ge1/3$ is necessary but insufficient for the two scalar access gates. Phase Gap, purity alone, and maximal stress alone do not determine the complete verdict.

## Robustness of a verdict

For valid states with $\|\rho-\widehat\rho\|_F\le\delta$, $|P-\widehat P|\le2\delta$, $|R-\widehat R|\le14\delta$, and $|\Phi-\widehat\Phi|\le112\delta$. These conservative bounds use the quadratic identities, $P,d\ge1/7$, and difference-of-quotient estimates. Experiential readout requires its own regularity bound. A positive margin exceeding the corresponding error certifies a robust numerical conclusion.

Phase statistics require an amplitude floor on the measured entries: phase is undefined at zero and its error is not controlled by matrix norm alone. Small coherences must not produce a falsely confident phase verdict.

## Dynamic viability

The static domain $P>2/7$ is selected by the majority convention. A dynamic conclusion specifies the admissible domain, controls, disturbances, and time horizon. Prove invariance or a viability kernel with the required quantifier order. Distance to a static shell does not guarantee survival of an arbitrary controlled process.

Near a hyperbolic equilibrium analyse the full Jacobian on Hermitian trace-zero space. A linear dissipator's spectral gap does not replace this Jacobian. Nonnormal generators require a prefactor in exponential estimates; negative spectral real parts alone do not control transient amplification in the selected norm.

## Intervention and causality

An intervention specifies an admissible model change. Additional GKSL terms are permitted with nonnegative rates; a selected three-group description is not exhaustive uniqueness. Loss minimization guarantees safety only when a safe action exists and the full trajectory constraint has been proved.

A causal test fixes the target, gate, dissipation, inputs, resources, and preparation or models their joint variation. Correlation with recovery does not prove causation. A positive baseline rate cannot start $I/7$ through a closed gate.

## Examples and reporting

A synthetic matrix is a mathematical example, not a patient, organization, or conscious agent. Arbitrarily assigning symptoms to matrix entries cannot establish clinical classifications or scales. Physical use requires independent calibration and comparison with alternatives.

Report raw observations, model, parameters, frame, confidence set, four margins, numerical errors, and the precise scope of the conclusion.

<a id="аномалии"></a>
<a id="витальные-показатели"></a>
<a id="вывод-порогов"></a>
<a id="гедоническая-нестабильность"></a>
<a id="дерево-решений"></a>
<a id="заключение"></a>
<a id="кейс-пациент-а"></a>
<a id="логическая-фрагментация"></a>
<a id="моторная-некогерентность"></a>
<a id="обоснование-порогов"></a>
<a id="объяснение-ветвей"></a>
<a id="паттерны-отказов"></a>
<a id="подробные-показатели"></a>
<a id="пороги-мониторинга"></a>
<a id="пример-биологический"></a>
<a id="пример-восстановление"></a>
<a id="пример-ии"></a>
<a id="пример-организация"></a>
<a id="примеры-диагностики"></a>
<a id="принцип-асимметрии"></a>
<a id="принцип-корреляции"></a>
<a id="принцип-минимального-вмешательства"></a>
<a id="принцип-минимальности"></a>
<a id="принцип-производных"></a>
<a id="принципы-мониторинга"></a>
<a id="ригидная-когерентность"></a>
<a id="секторная-валидация"></a>
<a id="сенсорная-депривация"></a>
<a id="сигма-a"></a>
<a id="сигма-d"></a>
<a id="сигма-e"></a>
<a id="сигма-l"></a>
<a id="сигма-o"></a>
<a id="сигма-s"></a>
<a id="сигма-u"></a>
<a id="спираль-смерти"></a>
<a id="стратегии-восстановления"></a>
<a id="триада-жизнеспособности-эмпирическая"></a>
<a id="фано-иерархия-эмпирическая"></a>
<a id="чеклист-проектирования"></a>
<a id="что-мы-узнали"></a>
<a id="эмпирическая-валидация"></a>
<a id="энергетическая-смерть"></a>
