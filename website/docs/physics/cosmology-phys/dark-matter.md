---
sidebar_position: 1
title: "Dark Matter Candidates in the Gap Model"
slug: /physics/cosmology-phys/dark-matter
description: Testing a proposed symmetry, the stability of a relic and the scale of a correlation length.
---

# Dark Matter Candidates in the Gap Model

A dark matter model has to specify what survives, how it was produced and how one would detect it. A proposed symmetry of a quantum register faces an earlier test. Does it even map every allowed state to an allowed state? [A three-axis counterexample](#теорема-11-2) rules out one proposed parity before any abundance calculation.

## A target for a relic abundance

Take $\Omega_{\rm DM}h^2=0.120\pm0.001$ as the reference in this example. Here $\Omega$ is a fraction of today's critical density and $h$ is the dimensionless Hubble parameter in the chosen convention. A stable neutral species accounting for all dark matter would have to reproduce this density within the combined uncertainties. A subcomponent would instead contribute only a fraction. We need the lifetime, production history and interaction rates to tell the two cases apart.

<a id="2-исключение-susy-кандидатов"></a>

## What does a large mass determine? {#2-exclusion-of-susy-candidates}

Consider a neutralino of $10^{11}$–$10^{13}\,\mathrm{GeV}$ or a gravitino near $10^{13}\,\mathrm{GeV}$. A thermal abundance calculation needs the population reached during reheating, the annihilation rate and any later dilution. A decay calculation needs accessible final states and couplings. The same mass can enter different calculations depending on whether a symmetry forbids the decay. [Supersymmetry](../particle-physics/susy)

## A test of the axion proposal {#3-qcd-аксион-из-компактификации-s121}

### Which phases transform together? {#31-определение}

A proposed axion uses phases between the coordinate triples $\{A,S,D\}$ and $\{L,E,U\}$. The [stabilizer of $e_O$](../gauge-symmetry/g2-structure) mixes all six real axes irreducibly. The complex triplet and antitriplet occur after complexification. The identification with those two real triples fails (T-48a [✗]).

The strong CP parameter involves both the gauge angle and the phase of the quark mass determinant (T-333). Even a real internal potential leaves the latter free. [Mass and gauge phases](../gauge-symmetry/confinement#тета-не-из-потенциала)

With an independent Peccei–Quinn sector and a QCD-dominated potential, the estimate $m_a\simeq\sqrt{m_u m_d}\,m_\pi f_\pi/[(m_u+m_d)f_a]$ gives about $3\,\mathrm{neV}$ at the chosen $f_a=2\times10^{15}\,\mathrm{GeV}$. An abundance or isocurvature test further depends on the initial angle, its fluctuations and the expansion history. Changing these can change the test at fixed $f_a$.

<a id="4-тёмные-alp-из-сектора-3-to-3"></a>

### When is an angle a field? {#4-dark-alps-from-the-3-to-3-sector}

When all coherences are nonzero, the 21 pair phases in a fixed frame are dimensionless. A mass spectrum requires a spacetime field at each point, a kinetic normalization and a potential whose curvature can be evaluated at the vacuum. A [periodic field](../gravity/cosmological-constant#wgc-quintessence-boundary) illustrates how those inputs enter.

## Can a symmetry protect a relic? {#53-o-parity}

### A three-axis test {#теорема-11-2}

Let $\sigma$ conjugate the entries touching the $O$ axis and leave every other pair unchanged. It squares to the identity and preserves every population and coherence magnitude. These tests miss the sign of a three-axis determinant. Prepare $\psi=(1,1,i)/\sqrt3$ on $(O,a,b)$ with all other amplitudes zero. On this support we obtain

$$
\rho = \frac{1}{3}\begin{pmatrix} 1 & 1 & -i \\ 1 & 1 & -i \\ i & i & 1 \end{pmatrix},
\qquad
\sigma(\rho) = \frac{1}{3}\begin{pmatrix} 1 & 1 & i \\ 1 & 1 & -i \\ -i & i & 1 \end{pmatrix}.
$$

Expanding the determinant of the $3\times 3$ principal block of $\sigma(\rho)$ gives

$$
\det [\sigma(\rho)]_{Oab} = \frac{1}{27}\Bigl[1(1 - 1) - 1(1 + 1) + i(i + i)\Bigr] = -\frac{4}{27} < 0.
$$

**[T]** The output has a negative principal minor. Partial conjugation fails to preserve the density space and cannot define the proposed parity (T-163 [✗]). Global conjugation preserves positivity and acts on every pair.

## What production must explain {#54-details-of-ckr-production-of-the-o-relic}

Suppose a stable species $X$ has number density $n_X(a_*)$ at scale factor $a_*$, its comoving number is conserved afterwards and it is nonrelativistic today. In natural units $n_Xa^3$ is constant and the present energy per particle is approximately $m_X$. For present critical density $\rho_{c,0}$ the cold limit gives

$$
\Omega_X h^2 = \frac{h^2 m_X n_X(a_*)}{\rho_{c,0}}\left(\frac{a_*}{a_0}\right)^3.
$$

Choosing $m_X\sim10^{13}\,\mathrm{GeV}$ and inflationary $H_I\sim4\times10^{13}\,\mathrm{GeV}$ leaves $n_X(a_*)$ to be calculated from the production and reheating model. Fitting it to $0.12$ uses up the abundance measurement. A scattering test needs a cross section with units of inverse energy squared. The combination $G_N^2m_X^2m_N^2$ alone is dimensionless.

## Stability from a supplied field symmetry {#z2-dm-audit}

A different proposal assigns each field a sign $P_{\rm DM}=(-1)^{3(B-L)+2s}$ using baryon number, lepton number and spin. If the sign is conserved by every interaction and the vacuum, a single odd particle cannot decay solely into even particles. Stability of a particular candidate then depends on the absence of lighter allowed odd final states.

Adding a fermion singlet of $\mathrm{Spin}(10)$ illustrates the distinction. It carries no charge under that group. Its mass, interactions with the thermal bath and reheating temperature must still be fixed to compute a relic abundance. A scan over selected multiplets and thresholds cannot establish uniqueness among all possible field theories. [Field content and scales](../gauge-symmetry/rg-flow#spin10-two-loop-rg)

<a id="6-итоговый-кандидат"></a>

## An independent comparison {#6-summary-candidate}

Use a common field model for the abundance and a detector spectrum. Fix the production history, local incident flux, exposure and detector response independently. Compare counts in energy bins excluded from the calibration, including bins with no events. An excess or deficit beyond the stated uncertainty challenges that combination of assumptions. Deriving the particle and its interactions from network operations remains open [Pr].

## A scale test for the correlation length {#t-14}

**T-14 [C].**
Suppose a model correlation length $\xi_F(\mu)$ satisfies the scale equation

$$
\frac{d\ln \xi_F}{d\ln \mu} = -1 + \eta_F
$$

with **constant** assumed exponent $\eta_F$, UV boundary condition $\xi_F(M_P) = \ell_P$, and evaluation at the IR scale $\mu = H_0$. Integrating yields

$$
\xi_F(\mu) = \ell_P \left(\frac{M_P}{\mu}\right)^{1 - \eta_F}.
$$

Use $\ell_P=1.616\times10^{-35}\,\mathrm m$, $M_P=1.22\times10^{28}\,\mathrm{eV}$ and $H_0=1.44\times10^{-33}\,\mathrm{eV}$ in energy units. The two signs give very different answers.

| $\eta_F$ | $1-\eta_F$ | $\xi_F(H_0)$ |
|---|---|---|
| $+5/42$ | $37/42$ | $7.64\times10^{18}\,\mathrm m\simeq248\,\mathrm{pc}$ |
| $-5/42$ | $47/42$ | $2.45\times10^{33}\,\mathrm m$ |

With rounded inputs $\ell_P=10^{-35}\,\mathrm m$ and $M_P/H_0=10^{61}$ the positive choice gives about $177\,\mathrm{pc}$. The exponent $-5/42$ in [T-12](../gauge-symmetry/rg-flow#rg-подавление) describes a scalar coupling. Assigning either sign to a correlation length requires its own dynamics.

<a id="8-фальсифицируемые-предсказания"></a>

### How to test the exponent {#8-falsifiable-predictions}

Before comparing distances, define the measured correlation, the estimator of its length and the physical meaning of $\mu$. Use two independent scales. The ratio $\xi_F(\mu_2)/\xi_F(\mu_1)=(\mu_1/\mu_2)^{1-\eta_F}$ cancels the common normalization. A single fitted length cannot perform this test.
