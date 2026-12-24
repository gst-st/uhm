---
sidebar_position: 2
title: "Quantum Measurement"
description: "Quantum instruments, the Born pairing, dephasing and the operational cost of feedback."
---

# Quantum Measurement in UHM

Predicting a recorded outcome requires a preparation, an instrument with labelled outcomes and a probability rule. Here those inputs come from finite-dimensional quantum mechanics. A device that resolves two preparations defines a distinction the observer can actually use. For example, the controlled gate in the two-rebit experiment exposes a distinction invisible to all local record histories. [Two-rebit experiment](/docs/physics/quantum-mechanics/qm-reduction#72-что-реконструкции-значат-для-угм) · [Operational records](/docs/core/foundations/operational-processes#process)

## 1. Statement of the Measurement Problem {#1-постановка-проблемы}

For an ideal measurement of a pure state $|\psi\rangle = \sum_k c_k |a_k\rangle$, three questions arise. Which coupling selects the basis $\{|a_k\rangle\}$? Why should the relative frequency approach $|c_k|^2$? What singles out one recorded result? We can specify an instrument to calculate the probabilities and conditional states while leaving the origin of those rules open.

## 2. The specified measurement instrument {#2-измерение-из-omega}

A subobject $S\hookrightarrow X$ in a topos has a characteristic arrow $\chi_S:X\to\Omega$. A Hilbert-space instrument is a family of completely positive operations whose sum preserves trace. Identifying an arrow with the operation $\Gamma\mapsto P_k\Gamma P_k$ requires a representation and a choice of instrument. Even a fixed observable allows different state updates.

**Lüders instrument.** Choose mutually orthogonal projectors with $\sum_k P_k=I$. Then the operation, probability and conditional state for the recorded outcome $k$ are

$$
\mathcal I_k(\Gamma)=P_k\Gamma P_k,\qquad
p_k=\operatorname{Tr}(P_k\Gamma),\qquad
\Gamma_k=\frac{\mathcal I_k(\Gamma)}{p_k}\quad(p_k>0).
$$

Cyclicity of the trace and $P_k^2=P_k$ give $\mathrm{Tr}\,\mathcal I_k(\Gamma)=p_k$. Replacing $\mathcal I_k$ by $U_k\mathcal I_k(\,\cdot\,)U_k^\dagger$ leaves these probabilities unchanged and can change the conditional states. Summing the operations describes discarding the outcome record.

Test the difference on a qubit. Prepare $|0\rangle$ and read the computational basis twice. A Lüders instrument gives $00$ with certainty. Apply a bit flip after each readout and the first result stays zero while the second becomes one. This tests the state update using exactly the same first-outcome statistics.

## Does a split response determine frequencies? {#split-response}

[P] Require the total and both outputs to satisfy the [response laws](/docs/core/foundations/phase-and-access#port). For every command pair impose $B_+(a,b)+B_-(a,b)=B(a,b)$. For every command $a$ test $d_+^2(a,Sa)=0$ and $N_-(a\,Sa)=0$.

[T] The two zeros give $B_\pm(Sx,y)=\pm B_\pm(x,y)$ by additivity. Thus $S$ preserves the total pairing and can be moved between its arguments. The two strengths are fixed by $2N_\pm(x)=N(x)\pm D_S(x)$.

What a detector counts remains open. The same outputs $8,32$ at $(1,2)$ yield shares $1/5$ and $1/17$ for linear and squared counts respectively. A common register $g:\mathbb N\to\mathbb N$ with $g(1)>0$ preserves all active ratios if independent batches pool by $g(a+b)=g(a)+g(b)$, since induction gives $g(a)=a\,g(1)$. This extra condition still leaves the individual outcome and its sampling law unspecified.

[Splitter](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSwitchSplitter.lean) · [Counts](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSwitchDetection.lean)

### From one reference pulse to Born frequencies {#born-transfer}

What can be predicted before looking at counts? Take two signed controls $z=(x,y)\in\mathbb Z^2$ and a reference $e=(1,0)$. Let $w(z)$ be a repeatable integer reading on a separate meter. The meter need not measure a squared amplitude by definition. Keep it distinct from the register of individual events.

**[P] Calibration.** Zero input reads zero, $c=w(e)>0$, and a quarter turn leaves the reading unchanged. A two-port circuit adds and subtracts the controls. Readings of separated ports add. Test $(e,0)$, then $(z,e)$, with one common gain $m/n$, $n>0$. Each setting can run indefinitely with a bounded buffer and no unmetered loss or supply. If the input and output sums are $I,O$, the buffer changes by $mI-nO$ each time. Both the circuit and the repeated-run condition are physical hypotheses.

**[T] Why a square?** Repetition forces the increment to vanish. The reference sends one pulse to each output, so $m=2n$. Writing $f_y(x)=w(x,y)$ gives

$$
f_y(x+1)-2f_y(x)+f_y(x-1)=2c.
$$

On the first axis the initial readings are $0,c$. The recurrence fixes the whole axis, including negative inputs. Rotation fixes the other axis. At $(0,1)$ the two neighbouring values coincide by rotation, so $w(1,1)=2c$. This fixes the adjacent row, its rotated column and then every row. The result is exactly $w(x,y)=c(x^2+y^2)$. Conversely this law passes the whole calibration, even with an arbitrary second pulse. Without rotation $x^2+2y^2$ passes the balance test. Without balance $(x^2+y^2)^2$ passes rotation. [Equivalence and counterexamples](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBornChannel.lean)

**[P] Register.** During each step port $i$ receives the independently measured amount $r_i=w(z_i)$. Exactly one port reports, with the same measured debit $q$ for every report. Bound the accumulated discrepancy of **each** port over all returns, including repetitions. Bounding only the grand total would let one port pay for another indefinitely.

**[T] Counts.** On any return of length $N>0$, with $H_i$ reports, [transfer](../../core/foundations/selection-of-dynamics#transfer-origin) forces $qH_i=Nr_i$. Summing determines the previously unspecified debit. For nonzero total input,

$$
q=\sum_j r_j,\qquad
\frac{H_i}{N}=\frac{|z_i|^2}{\sum_j |z_j|^2}.
$$

Every additive, shift-invariant evaluation supported on this orbit gives these same shares after normalization. [A returning switch](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBornSource.lean) implements the law as an Actica action. For deposits $a,b$ it adds $b$ modulo $a+b$ and reports the second port on wraparound. Sampling every $a+b$ steps from zero misses every such report when $a>0$. A rule for choosing a phase is indispensable for interpreting one trial. [Sampling test](../../reference/falsifiability#born-trial)

**What this covers.** A specified circuit may form $z_i=\sum_k\overline{v_k}u_{ik}$ before metering. Separate preparation and effect components add **after** metering. This yields the [mixed-state ratio and the seven-level readout bound](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaBornReadout.lean) when the total output is calibrated. The pure port theorem allows any finite number of ports. A common denominator cancels in rational ratios. Arbitrary complex amplitudes require a further extension, for instance continuity of normalized readings away from zero total input. The following experiment replaces the assumed turn symmetry with tests of the circuit and its balances. [Verum proofs of the structural steps](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ActionBornLaw.vr)

The [effect-space theorem of Busch](https://arxiv.org/abs/quant-ph/9909073) starts with a probability assignment on quantum effects. Here the starting data are a circuit and repeated readings. The conclusion concerns that particular class of instruments. The general instrument model below still takes the probability rule as input.

### Can the meter acquire phase symmetry from feedback? {#phase-origin}

Build the [two outputs from one comparison](/docs/core/foundations/selection-of-dynamics#contact-origin). Choose a reproducible pulse. Repetitions and comparison with the blank implement [signed pulse counts](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPhaseWord.lean). Neither infinite order of the pulse nor distinct phases are assumed. The meter must give the same answer for preparations that are indistinguishable under all the declared comparisons.

**[P] One device, two connections.** Keep the zero, positive reference, separated-port additivity and bounded buffer above. Two contacts in parallel compare two pairs component by component. Inside a single pair one contact instead acts on its two entries. Use the same measured gain in both connections. The reference run with one blank input fixes this gain at $2$. For a passive leg with charged input $I$ and output $O$, demand $kO\le B+kI$ for every repetition count $k$, with some finite reserve $B$ for that setting. This permits losses and excludes a continuing unmetered supply. The response must repeat identically and any reset cost must be included.

**[T] A single reference direction suffices.** Omit the rotation assumption. The external scan against $e$ still fixes the second difference of every row. Consequently $w(x,y)-c(x^2+y^2)=a_y+b_y x$. On the first axis this residual vanishes at zero and one, hence everywhere. Now feed the two outputs of the internal contact straight back.

$$
(t,0)\longrightarrow(t,t)\longrightarrow(2t,0),\qquad
4ct^2\le 2w(t,t)\le 4ct^2.
$$

The two bounds follow from passivity of the second and first passes respectively. Change the sign of the first entry by comparing with the blank, retaining the second entry. Require passivity of this operation in both directions at unit gain. It forces $w(-t,t)=w(t,t)$. Each row $y=t\ne0$ now has two distinct zeros of its affine residual. Thus $w(z)=c|z|^2$ and $w(-y,x)=w(x,y)$. Conversely the square passes every leg. [One-axis proof and independent controls](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPhaseEcho.lean)

This also forces [distinct pulse counts](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPhaseFrame.lean). If two counts coincided, their nonzero difference would read zero on the first axis. Every nonzero generated pair has period four under the constructed turn. A finite register cannot pass the exact unbounded protocol. The conclusion is restricted to the generated signals.

[The event-count theorem](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaPhaseExperiment.lean) combines these tests with the independent register conditions above. The square alone says nothing about which port reports next. The result fixes a reading on a lattice. A continuously tunable physical phase, the availability of the contacts in nature and the coupling to single events each need independent evidence. [Alternative experiment and rejection criteria](/docs/reference/falsifiability#address-trial)

### What rules out a continuing hidden supply? {#reset-origin}

**[P]** Test the capacity to reset an arbitrary register with $b>1$ values to a known blank. A supplied blank can accept one unknown symbol. Count every auxiliary register, control and discarded record in the boundary of the apparatus. Require only that for a fixed drive $t$ the local update $x\mapsto F(x,t)$ separates distinct inputs. Compute the drive from registers other than the one being overwritten. This restriction matters. Reading the target itself allows the destructive update $F(x,x)=0$ even when every fixed drive is reversible.

**[T]** From the final configuration one recovers the unchanged registers, hence the drive and the original target uniquely on its image. [Every finite program](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaResetCircuit.lean) therefore preserves distinctions of the whole configuration. Repeating one such program supplies the [cancellation property of the clock](../../core/foundations/selection-of-dynamics#delay-origin). The same argument constrains its capacity to reset.

Suppose one use supplies $i$ blanks and delivers $o$ resets. Run $k$ uses on independent data. Let $h>0$ count initial hidden states and $j$ bound the final ones. Every allowed initial hidden state must work with every input string. [Counting distinguishable configurations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaResetCapacity.lean) gives

$$
h b^{ko}\le j b^{ki},\qquad o\ge i\ \Longrightarrow\ j\ge h b^{k(o-i)}.
$$

A single batch with $j<h b^k$ precludes even one extra reset per use at integer rates. The threshold is [sharp for encodings](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaResetBound.lean). A fresh tape of $k$ symbols can hold the missing inputs. A visible return alone puts no bound on that tape.

**Link to frequencies.** Fix [one input and output convention](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaResetBoundary.lean) for the whole experiment. A nonblank input cannot already count as a cleared output. Admit a charge only if a program clears all possible inputs with the given supply. For the external comparison, test both directions of the resource conversion. For the internal contact, test only the two successive passes and the two polarity trials. These conditions [imply the required balances](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaSharedClock.lean).

For the event register, require a forward conversion for each port and a single reverse conversion for their **aggregate**. Each actual debit is then at most its allocation. The reverse trial prevents their sum from falling short, so every port saturates its allocation. [This fixes the packet and Born ratios](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaResetCounts.lean) for the tested window with positive total response. A reverse trial per port is unnecessary.

**Physical scope.** The unit here is a reset capability. The proof supplies no conversion to joules. Matching a meter and a recorded debit to independently executable resets is a physical hypothesis. Choosing those conversions after seeing the counts would restate the answer. [Discriminating tests](../../reference/falsifiability#delay-trial)

### How much energy does a record require? {#heat-origin}

The [surviving distinctions](../../core/foundations/selection-of-dynamics#frame-origin) tell us how many alternatives a register can carry. To price a transfer we need a second observation. Measure a signed debit on each transition of the reservoir, with a positive sign for energy leaving it. Use one reference state with specified outward paths and possible returns from every state. If the net readings of **all** closed walks at the reference are bounded, repeating a loop forces its net reading to vanish. The negative outward reading then defines a path-independent level $E$. [Rescaling all readings](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaShellCost.lean) preserves this law and the transition table. Identifying a reading with energy in joules still requires independent calibration.

**[T]** Let $g(E)$ count distinguishable configurations at that level. Start with all of them and every independent string of $m$ binary symbols. Clear the string by a common injective operation, leave no other variable record outside the reservoir, and deposit exactly $q$ on each run. Then

$$
2^m g(E)\le g(E+q).
$$

Every input needs a different final record at the measured level. Use the count **within each conserved sector**. A prepared blank, correlations with the input, a variable debit or a side record change the counting problem. In particular the bound prices clearing under these conditions, not holding an existing bit.

**When does the bound suffice?** Include the work store in the joint state. Fix total energy and all other conserved labels. Suppose a command can swap the endpoints of each edge of a connected graph of joint configurations while fixing every other configuration. [Swaps along a path](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaShellControl.lean) implement any endpoint exchange. One word then realizes any injective assignment of finitely many inputs to the allowed outputs. [Pointwise reachability alone fails](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaShellProgram.lean). Rotations of a square take any corner to any other, yet no rotation maps two adjacent inputs onto opposite corners.

**Example.** Take $N$ distinguishable two-level cells of equal gap $\Delta>0$ and additive energy. With $r$ excitations, $0\le r\le N$, [counting the configurations](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaCellBath.lean) gives

$$
g_r=\binom{N}{r},\qquad (r+1)g_{r+1}=(N-r)g_r,\qquad
2g_r\le g_{r+1}\ \Longleftrightarrow\ 3r+2\le N .
$$

For $N=10$, the successive counts from $r=2$ are $45,120,210,252$. Under the exchange condition the least nonnegative deposit to clear one independent bit is $\Delta$ from $r=2$ and $2\Delta$ from $r=3$. If only $K$ cells can change, every frozen pattern must pass separately. The worst case puts as many excitations as possible in the active cells. The one-step criterion becomes $3r+2\le K$.

This is an exact finite-level test. [Thermal Landauer bounds](https://arxiv.org/abs/1306.4352) concern entropy and heat with additional assumptions on the initial reservoir and dynamics. No temperature, universal price per bit or probability rule follows here. [Test with restricted access](../../reference/falsifiability#heat-trial)

## 3. The Born rule {#3-правило-борна}

The trace pairing is the probability postulate used here. Positivity and completeness of the projectors give $p_k\ge0$ and $\sum_kp_k=1$. For a pure state and $P_k=|a_k\rangle\langle a_k|$ this gives $|\langle a_k|\psi\rangle|^2$. Gleason’s theorem starts with a normalized, noncontextual, orthogonally additive probability assignment on the projectors of a complex Hilbert space of finite dimension at least three. Each such assignment has a unique representing density operator. Identifying the projectors with available tests and the representing operator with the preparation are physical premises. The topology of the state space supplies neither measurement frequencies nor the trace pairing.

## 4. Connection to Self-Observation ($\varphi$-Operator) {#4-связь-с-самонаблюдением}

Given Kraus operators with $\sum_m K_m^\dagger K_m=I$, the channel $\varphi(\Gamma)=\sum_m K_m\Gamma K_m^\dagger$ describes evolution averaged over the labels. Monitoring a specified Kraus realization yields an instrument. For example, discarding a fair random choice of $I$ or $Z$ gives the same qubit dephasing channel as measuring $Z$ and discarding its outcome. The fair coin and the measurement have different records. Interpreting a monitored channel as self-observation requires a physically accessible record and a way to test what it reports. [Self-observation](/docs/consciousness/foundations/self-observation)

## 5. Decoherence {#5-декогеренция}

Take a purely dissipative GKSL generator with real diagonal $L_m=\mathrm{diag}(\ell_{m1},\ldots,\ell_{mN})$ and constant rates $\gamma_m\ge0$. Direct substitution gives

$$
\Gamma_{ij}(t)=\Gamma_{ij}(0)e^{-r_{ij}t},\qquad
r_{ij}=\tfrac12\sum_m\gamma_m(\ell_{mi}-\ell_{mj})^2.
$$

The populations stay fixed. A coherence decays exactly when at least one positive-rate operator distinguishes its two indices. If every pair is distinguished, the limiting state is the diagonal mixture. A single outcome requires a recorded instrument. This dephasing semigroup is unital, so $D(\Gamma(t)\|I/N)=\log N-S(\Gamma(t))$ cannot increase. A reset to a pure state shows why the entropy conclusion cannot be extended to all CPTP channels. [Entropy and time](/docs/proofs/dynamics/emergent-time#7-теорема-о-стреле-времени)

## 6. Preferred Basis Problem {#6-предпочтительный-базис}

For the specified dephasing generator the fixed algebra consists of blocks indexed by the joint eigenvalue lists of the positive-rate $L_m$. Rank-one blocks select pointer rays up to phases and permutations. Conjugating every $L_m$ rotates the fixed algebra. A noncommuting Hamiltonian can also move a diagonal state out of it. An experiment must calibrate which rays the actual coupling preserves.

## 7. Measurement and regeneration {#7-живые-системы}

For a selected target $\sigma$ and fixed rate, the replacement channel below gives a controlled example of feedback towards a target. Applying this description to an organism requires an independent measurement of the target, rate and response.

<a id="73-self-consistency-condition"></a>
<a id="73-условие-самосогласованности"></a>

### 7.1 Self-consistency of a specified map

:::tip Fixed replacement channel
Fix $\sigma\in D_7$ and $0<k\le1$ independently of the input. The linear operator map

$$
T_{k,\sigma}(X)=(1-k)X+k\operatorname{Tr}(X)\sigma
$$

is CPTP and has the unique fixed state $\Gamma^*=\sigma$. On states, the fixed-point equation reduces to $k(\sigma-\Gamma)=0$. Moreover

$$
T_{k,\sigma}^n(\Gamma)=\sigma+(1-k)^n(\Gamma-\sigma),\qquad
\|T_{k,\sigma}(\Gamma)-T_{k,\sigma}(\eta)\|_F=(1-k)\|\Gamma-\eta\|_F.
$$

The fixed target $\sigma$ and weight $k$ are independent of the input. If a controller instead estimates them from measurements on each preparation, its data, update and resource costs become part of the experiment.
:::

## 8. No-Signaling {#8-запрет-сигнализации}

Let a fixed local channel $\Phi_A$ be CPTP and act as $\Phi_A\otimes{\rm id}_B$ on a jointly prepared state. Completeness of its Kraus operators gives the marginal identity

$$
\operatorname{Tr}_A[(\Phi_A\otimes{\rm id}_B)(\Gamma_{AB})]
=\operatorname{Tr}_A\Gamma_{AB}.
$$

Multiplying the difference by a scalar depending on the current marginal leaves its partial trace zero. This tests the unconditioned marginal in the stipulated joint update. For a nonlinear map $F$ the preparations $\sum_k p_kF(\rho_k)$ and $F(\sum_k p_k\rho_k)$ can disagree. A physical extension must specify which records are retained, how mixed preparations compose, and what inputs the apparatus receives. The marginal identity alone does not prove no-signalling for arbitrary adaptive protocols. [Joint update](/docs/proofs/physics/physics-correspondence#88-прочтение-вынуждено) · [Ensemble test](/docs/proofs/physics/physics-correspondence#85-ансамблевая-независимость)

**G4.** Let a source independently repeat $\rho_y=(1-y)I/d+y\Theta$ with the same unknown $0\le y\le1$ and known rank-one projector $\Theta$. For $d\ge3$ and fixed $0\le\mu<1$, the canonical feedback test asks for $\rho_{g(y)}$ on a reported success with

$$
g(y)=\mu+(1-\mu)\frac{(d-1)y^3}{1+(d-1)y^2}.
$$

One instrument must work for every $y$ with positive probability of success. The minimum worst-case number of inputs per attempt is three when $\mu\ge(2d-3)/[(d-1)(d+3)]$ and four otherwise. For $d=7$ the threshold is $11/60$. No finite input bound suffices for deterministic exact output throughout the ray. At $\mu=1$ the output is the known $\Theta$ and requires no input. [Proof and assumptions](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/feedback.md)

## 9. How much coherence can a detector see? {#quantum-darwinism-fiber}

Take two orthogonal pointer states. Each leaves a pure record in each of $M$ initially independent fragments. Write $a$ for the initial off-diagonal amplitude and $c$ for the common magnitude of the overlap of the two possible records in one fragment. Each fragment traced out multiplies the magnitude of the cross term by $c$. An observer with the pointer and $k<M$ fragments retains a cross term of magnitude

$$
|a|\,c^{M-k}.
$$

For $0<c<1$ and $a\ne0$ the residual is nonzero at any finite size. For orthogonal records, $c=0$, losing even one fragment makes the reduced superposition and mixture identical. This explains why the two cases require different interference tests. Neither calculation selects an individual outcome. If the global unitary commutes with the Hamiltonian, mean energy is conserved by that separate assumption. [Interference test](./many-worlds)

## 10. What does replay add to a Bell experiment? {#bell}

A different model starts from four tables of sign pairs. Each setting pair $i,j$ has the same positive integer total $D$ and agreement count $H_{ij}$. Set $E_{ij}=2H_{ij}/D-1$ and $S=E_{00}+E_{01}+E_{10}-E_{11}$. To test the proposed mechanism, one also needs an instrument that executes words of commands. Its reading $q$ gives a second difference $Q(w)=q(ww)-2q(w)+q(\varnothing)$.

Assume integer readings, the [exchange and restoration laws](../../core/foundations/bell-limit#data) on all words and a reachable minimum in each preparation. Use a reference cell with those laws and positive gain. Replay a plus as a pulse and a minus as its eraser, retaining the same sign pair throughout each word. Faithful [replay](../../core/foundations/bell-limit#replay) within each pair is then equivalent to three comparisons in row $i$

$$
Q_i(A_i)=Q_i(B_j)=D,\qquad Q_i(A_iB_j)=4H_{ij}.
$$

Reserve the word $B_0B_1$ for a separate trial. Its two commands use only the right instrument. With $g=Q_0(B_0B_1)-Q_1(B_0B_1)$ the [conditional bound](../../core/foundations/bell-limit#bound) is

$$
S^2\le 8+2g/D.
$$

At $g=0$ the **second differences** agree on every word of right buttons. Then $2\sqrt2$ is the least upper bound of $|S|$, unattainable at finite integer $D$. At $S=3$ we must find $g/D\ge1/2$. Equal single-button frequencies alone allow a [two-register example](../../core/foundations/bell-limit#controls) with $S=4$ and $g=4D$.

Even a score below $2\sqrt2$ can rule out a proposed common response. For $g=0$ put $b=(Q_0(B_0B_1)-2D)/2$. The [stronger inequality](../../core/foundations/bell-limit#rigidity) $S^2+2(b/D)^2\le8$ excludes $S=14/5$ together with $b/D=1/3$. These are tests of the sign tables **and** the replay instrument. Applying them to finite data requires a [sampling model](../../core/foundations/source-and-sampling#clock) and [uncertainty rule](../../reference/falsifiability#bell).

**Related models and definitions**

- [Seven-level quantum model](/docs/physics/quantum-mechanics/qm-reduction)
- [Physics Correspondence](/docs/proofs/physics/physics-correspondence)
- [Axiom Ω⁷](/docs/core/foundations/axiom-omega)
- [Evolution of Γ](/docs/core/dynamics/evolution)
- [Self-Observation](/docs/consciousness/foundations/self-observation)
- [Emergent Time](/docs/proofs/dynamics/emergent-time)
- [Dimension L](/docs/core/structure/dimension-l)
- [Critical Purity](/docs/proofs/dynamics/theorem-purity-critical)
- [Physics — Overview](/docs/physics/overview)
