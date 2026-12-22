---
sidebar_position: 8
title: Non-Markovian dynamics
description: What a state remembers, how to test an exponential kernel and why oscillations of Gap and distinguishability differ.
---

# Non-Markovian dynamics

## Which record suffices? {#введение-память}

Two commands try to move marks into neighbouring sites. The first to arrive blocks the other. By looking at the marks later we can tell which command came first. Yet each command consults only the **current** arrangement. How can a Markov process remember the past?

## The same motion through two instruments {#два-взгляда-на-время}

[D] For a controlled Markov model, histories ending at the same state at the same time give the same distribution of the next state under the same imposed command. This property depends on the choice of state. A stored bit can belong to it.

[T] Take the [four-site example](/docs/core/foundations/first-bit#cycle). Command $A$ swaps sites 1 and 2, $B$ swaps 3 and 4. Each swap executes exactly when the result leaves at least one of the two middle sites empty. Read after each round of $A$ followed by $B$.

$$
1001\longrightarrow0101\longrightarrow1010\longrightarrow1001.
$$

Start at a uniformly random phase of the cycle. One instrument reads the four sites, another only the first. The full configuration determines the next one. On the second instrument, a reading of 1 preceded by 0 leads to 1, while a 1 preceded by 1 leads to 0. Both histories occur at the same time across trials. The last two readings suffice to identify the phase. Measuring only the current bit loses predictive power.

### When even a complete history loses the answer {#hidden-counter}

In the [counter experiment](./measurement-protocol#memory-swap) the observer sees both levels of the source and its switch at every step. The counter $x$ and the sensors used to prepare it are hidden. At readiness level $m\ge4$ every observed step so far can agree while the counters differ. Could a longer window recover the missing information?

[T] From this point keep full erasure and connect only thresholds 2 and 3. Each completed cycle adds two to $x$ and one to $m$. The first refusal occurs when $x>m$. Hence the number of **complete cycles** still possible is

$$
D_m(x)=\max(0,m+1-x).
$$

At level 4, counters 3 and 4 both permit the next cycle. After that cycle the states have $m=5$ with counters 5 and 6. Only the first permits another cycle. The bit saying “continue now” loses this difference. At the same initial level, counters 0 through 5 yield delays 5 through 0. An exact forecast at this point needs six distinguishable values, or three bits in a fixed-length binary register.

The [preparation and lower bound](/docs/core/foundations/continuation-goal#forecast) give exactly $m+2$ delays compatible with the same observed history. Larger counters all refuse immediately. Storing the delay itself suffices for this fixed future test, provided it can be initialized. **Capacity and access are distinct constraints.** Even unlimited storage of the two levels and switch cannot initialize that forecast. Recording the sensor events during preparation would change the observation model.

## 1. A memory kernel {#ядро-памяти}

### What the integral represents {#формализация-ядра}

[D] Consider one complex coherence $z=\Gamma_{ij}$ in a fixed frame. Suppress driving and phase rotation. One proposed reduced equation with zero initial memory is

$$
\dot z(t)=\int_0^t K(t-s)z(s)\,ds.
$$

The kernel weights earlier values in the derivative. Its sign, shape and time scale are inputs. A scalar equation alone cannot certify positivity of an entire matrix of coupled entries.

### Exponential kernel and T-94 {#экспоненциальное-ядро}

[T] For $K(t)=-\Gamma_2\omega_c e^{-\omega_c t}$ with both constants positive, one extra complex coordinate suffices. Differentiate its defining integral to obtain the [exact realization](/docs/core/dynamics/gap-dynamics#теорема-ядро-экспоненциальное).

$$
m(t)=\omega_c\int_0^t e^{-\omega_c(t-s)}z(s)\,ds,\qquad
\dot z=-\Gamma_2 m,\qquad
\dot m=\omega_c(z-m).
$$

The pair $(z,m)$ determines its own evolution. If we resume a run at time $t_0$, the old history contributes $e^{-\omega_c(t-t_0)}m(t_0)$ to $m(t)$. Setting $m(t_0)=0$ generally changes the experiment. For a held input $z=z_*$ over an interval $h$, the exact update of the filter is $m'=e^{-\omega_c h}m+(1-e^{-\omega_c h})z_*$. When both coordinates evolve freely, advance the pair together.

### Other kernels {#осцилляторное-ядро}

[T] A sum of $q$ exponentials can be implemented with $q$ such filters. Conjugate rates $\lambda\pm i\Omega$ give a damped cosine by averaging the two exponentials. Even an irrational ratio of frequencies requires only finitely many coordinates for a finite sum.

### Which time scale was measured? {#физиология-ядра}

[H] Identifying $1/\omega_c$ with a physiological time requires a calibrated clock, a readout of $z$, and a test that separates the source response from delay in the instrument. A sensor with its own exponential filter can introduce a pole into the recorded response.

## 2. What oscillates? {#осцилляторная-когеренция}

[T] Eliminate $m$ and write $z(t)=z(0)f(t)$ for $m(0)=0$. Then

$$
f''+\omega_c f'+\Gamma_2\omega_c f=0,\qquad f(0)=1,\quad f'(0)=0.
$$

For $\omega_c<4\Gamma_2$ the solution is

$$
f(t)=e^{-\omega_c t/2}\left(\cos\omega_r t+
\frac{\omega_c}{2\omega_r}\sin\omega_r t\right),\qquad
\omega_r=\sqrt{\Gamma_2\omega_c-\omega_c^2/4}.
$$

At equality $f(t)=(1+\omega_c t/2)e^{-\omega_c t/2}$. Above it the two roots are negative and distinct. In both cases $f$ decreases to zero. All these motions decay. A sustained cycle near a [Hopf bifurcation](./bifurcation#hopf) requires a different argument.

**[T] The phase Gap can stay constant.** Multiplication by a real nonzero $f$ preserves $\mathrm{Gap}_{ij}=|\sin\arg z|$ even when the sign flips. At $z=0$ the phase is undefined. Conversely a diagonal Hamiltonian rotates $z$ at constant magnitude and can make Gap oscillate. Unitary evolution preserves the trace distance of every pair of states.

### A test with two preparations {#мера-blp}

[D] Fix one family of quantum channels $\Lambda_t$ for both preparations and let $D(t)=\tfrac12\|\Lambda_t(\rho)-\Lambda_t(\sigma)\|_1$. The BLP measure maximizes the accumulated increases of $D$ over initial pairs. An increase for one pair gives a lower bound. [Breuer, Laine and Piilo](https://arxiv.org/abs/0908.0238)

[T] In two dimensions take $Z=\operatorname{diag}(1,-1)$ and

$$
\Lambda_t(\rho)=\tfrac{1+f(t)}2\rho+\tfrac{1-f(t)}2 Z\rho Z.
$$

This is a mixture of unitary channels. Indeed $E=(f')^2+\Gamma_2\omega_c f^2$ satisfies $E'=-2\omega_c(f')^2\le0$, hence $|f|\le1$. For the states $(|0\rangle\pm|1\rangle)/\sqrt2$ the distance is $|f(t)|$. In the oscillatory regime it falls to zero and rises again while the phase Gap of each state is zero wherever defined. No intervening channel acting only on the two identical reduced states can separate them.

### A quantitative check {#количественный-подход}

[T] Set $\Gamma_2=1$ and $\omega_c=2$ in the chosen units. Then $f=e^{-t}(\cos t+\sin t)$. The first zero is at $3\pi/4$ and the next distance maximum at $\pi$ is $e^{-\pi}\approx0.0432$. If each distance estimate has guaranteed absolute error at most $\varepsilon$, a measured rise exceeding $2\varepsilon$ certifies an increase. For statistical errors use simultaneous bounds covering the preselected times.

## 3. What could a grief trajectory test? {#циклы-горя}

### A report and a model variable {#горе-и-рост}

[I] Describing grief as coming in waves suggests a question about recurrence. To test a damped response, specify the report scale, reference time, baseline and observation law. A sign change of a centred report has a different meaning from a sign change of $z$. A decline in distress and a gain in functioning would need separate outcomes.

### Slow relaxation {#осложнённое-горевание}

[T] At fixed $\Gamma_2$, taking $\omega_c$ close to zero slows both oscillation and damping. Over a short record, persistent forcing or a drifting baseline can also mimic slow relaxation. The time $6/\omega_c$ reduces the exponential factor to $e^{-3}$. It supplies neither a recovery deadline nor a diagnostic threshold.

## 4. When could timing change an outcome? {#терапевтические-окна}

[T] In the linear model, add the same increment $\delta z$ at two different times without changing $m$. Compare each run with its undisturbed copy after the same lag $h$. Both differences equal $f(h)\delta z$ by superposition. Even with strong oscillations there is **no phase advantage for this outcome**. A phase-dependent benefit requires another response law or outcome. The model gives no treatment schedule.

## 5. Testing a record for missing memory {#связь-с-диагностикой}

[Pr] On a controlled device prepare histories with the same $z$ and different $m$. Release both under identical conditions. The predicted initial derivative difference is $-\Gamma_2\Delta m$. Verify that both preparations are available and that the sensor can resolve the difference. Infer $m$ from the earlier record alone.

Compare predictions using $z$ alone, the exponential filter and two earlier samples. Keep full runs together in [calibration and testing](./measurement-protocol#confirmatory). An omitted input or a sensor delay can also explain why a longer record improves prediction.

## 6. What a neural interpretation would require {#связь-с-нейронаукой}

### Neural correlates {#нейрокорреляты}

[H] A spectral peak could reflect a driving signal, an oscillatory mode or the recording filter. Calibrate the proposed [biological readout](./measurement-protocol#протокол-pi-bio) independently. Estimate both decay and frequency, then predict a response to a different input.

### Rhythm and EMDR {#emdr}

[I] An analogy between rhythmic stimulation and forcing an oscillator leaves the coupling, readout and outcome unspecified. Neither the mechanism of EMDR nor an optimal stimulation frequency follows from $\omega_r$.

### Pharmacological interpretation {#фармакология}

A change in a fitted pole can also result from altered inputs or measurement. The equations give no mapping from a substance or dose to a kernel parameter.

## 7. Memory and identity {#память-и-идентичность}

### What persists through an update? {#немарковость-и-идентичность}

[T] Return to $1001$. Trying $A$ first and then $B$ leaves $0101$. Reversing the order leaves $1010$. In each case repeating the blocked command preserves the record indefinitely. Repeating the successful command undoes it. Thus a Markov device can retain a distinction, disclose it to a reader and lose it under a particular intervention. The guarantee depends on which commands may follow. [Order and storage](/docs/core/foundations/first-bit#order)

[I] Personal identity raises a separate question about which continuities matter. Hiding three sites changed the Markov property of the record without changing the device. A change in fitted memory or an impairment of recall gives no mathematical criterion for loss of personhood, including in dementia.

### An interval without a report {#непрерывность-во-сне}

[Pr] To study retention across sleep, fix a distinction learned before sleep, the later recognition task, possible cues and a matched waking delay. A successful test concerns access after the interval. It does not establish continuity of experience throughout it.

## 8. How to check the reduction {#формальная-структура}

[T] For $\Re s>0$ the Laplace transform gives

$$
\widehat z(s)=
\frac{(s+\omega_c)z(0)-\Gamma_2 m(0)}
{s^2+\omega_c s+\Gamma_2\omega_c}.
$$

The denominator fixes the possible poles. The numerator records the preparation. For a resolved complex pair $-\alpha\pm i\beta$, the model requires $\omega_c=2\alpha$ and $\Gamma_2=(\alpha^2+\beta^2)/(2\alpha)$. The zero-memory initial slope and the response after restarting provide independent checks.

### Projection and the Nakajima–Zwanzig equation {#nakajima-zwanzig}

[T] In finite dimensions split a constant linear generator into blocks with $\dot x=Ax+By$ and $\dot y=Cx+Dy$. Integrating the second equation and substituting into the first gives the projection identity

$$
\dot x(t)=Ax(t)+Be^{Dt}y(0)+\int_0^t Be^{D(t-s)}Cx(s)\,ds.
$$

This identity is exact. The choice $A=0$, $B=-\Gamma_2$, $C=\omega_c$, $D=-\omega_c$ and $y(0)=0$ gives our scalar example. General projection leaves a local term, a preparation term and a matrix kernel. Deriving a single exponential for a physical source requires specifying those blocks.

### What to carry into the next experiment {#что-мы-узнали}

Specify the state seen by the controller, test which histories it merges and record actual replies to each command. On [exact models](./model-systems), compare a phase trace, an amplitude trace and the distance of two preparations before attributing any of them to memory.
