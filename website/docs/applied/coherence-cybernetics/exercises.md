---
sidebar_position: 30
title: "Exercises and Problems"
description: "Practice problems for self-assessment: from elementary to research-level, with solutions"
---

# Exercises and Problems

> *"You cannot teach a person anything; you can only help them discover it within themselves."*
> — Galileo Galilei


:::info Who This Chapter Is For
Problems for self-assessment covering all chapters of the textbook — from elementary to research-level. The reader will be able to test their understanding of the CC formalism on concrete examples.
:::

We have traveled the full path: from axioms — through dynamics, stability, and learning — to philosophy, comparison with competitors, measurement methodology, and the interdisciplinary bridge. Now it is time to **test understanding**.

Theory without practice is a dead letter. This section contains self-assessment problems organized by difficulty level and by textbook chapter. Each problem is accompanied by hints and references to the relevant sections. The solution is provided in collapsed blocks — try to solve it yourself first.

:::note Difficulty Levels
- ★ — elementary (require only substitution into a formula). A schoolchild can handle these.
- ★★ — intermediate (require understanding the connections between concepts)
- ★★★ — advanced (require independent derivation)
- ★★★★ — research-level (open questions)
:::

:::info How to Use This Section
1. Start with problems at your level (see recommendations at the end)
2. Do not look at the solution until you have tried on your own
3. If stuck — read the hint, then the relevant section
4. Problems ★★★★ have no "correct answers" — these are research questions
:::

---

## 0. Warm-Up: 2×2 Matrices (for Beginners) {#блок-0}

Before diving into $7 \times 7$, let us warm up on small matrices.

### Problem 0.1 ★ What is a density matrix?

A density matrix $\rho$ is a matrix that is: (a) Hermitian ($\rho = \rho^\dagger$), (b) positive semi-definite ($\langle v|\rho|v \rangle \geq 0$ for all $v$), (c) with unit trace ($\mathrm{Tr}(\rho) = 1$).

For $2 \times 2$:

$$
\rho = \begin{pmatrix} a & c \\ c^* & 1-a \end{pmatrix}, \quad a \in [0,1], \quad |c|^2 \leq a(1-a)
$$

**(a)** Verify that $\rho_1 = \begin{pmatrix} 0.7 & 0.1 \\ 0.1 & 0.3 \end{pmatrix}$ is a density matrix.

**(b)** Is $\rho_2 = \begin{pmatrix} 0.5 & 0.6 \\ 0.6 & 0.5 \end{pmatrix}$ a density matrix?

**(c)** Compute the purity $P = \mathrm{Tr}(\rho_1^2)$.

<details>
<summary>Solution</summary>

**(a)** Check: $\mathrm{Tr} = 0.7 + 0.3 = 1$ (ok). Hermitian: $c = c^* = 0.1$ (ok). Positivity: $|c|^2 = 0.01 \leq a(1-a) = 0.7 \times 0.3 = 0.21$ (ok). **Yes**, this is a density matrix.

**(b)** $|c|^2 = 0.36$, $a(1-a) = 0.25$. $0.36 > 0.25$ — positive semi-definiteness violated. **No**, this is not a density matrix. (Eigenvalues: $1.1$ and $-0.1$ — one is negative!)

**(c)** $\rho_1^2 = \begin{pmatrix} 0.7 & 0.1 \\ 0.1 & 0.3 \end{pmatrix}^2 = \begin{pmatrix} 0.50 & 0.10 \\ 0.10 & 0.10 \end{pmatrix}$. $P = \mathrm{Tr}(\rho_1^2) = 0.50 + 0.10 = 0.60$.

Alternatively: $P = a^2 + (1-a)^2 + 2|c|^2 = 0.49 + 0.09 + 0.02 = 0.60$.

</details>

---

### Problem 0.2 ★ Minimum and Maximum Purity (2×2)

**(a)** What is the minimum purity for a $2 \times 2$ density matrix? For which $\rho$ is it achieved?

**(b)** What is the maximum? For which $\rho$?

**(c)** If CC were to work for $N=2$ with threshold $P_{\text{crit}} = 2/N$, what would the threshold be?

<details>
<summary>Solution</summary>

**(a)** Minimum at $\rho = I/2 = \begin{pmatrix} 0.5 & 0 \\ 0 & 0.5 \end{pmatrix}$. $P = 0.25 + 0.25 = 0.50 = 1/N = 1/2$.

**(b)** Maximum at a pure state (rank 1), e.g. $\rho = \begin{pmatrix} 1 & 0 \\ 0 & 0 \end{pmatrix}$. $P = 1$.

**(c)** $P_{\text{crit}} = 2/2 = 1$ — only a pure state is viable! For $N = 2$ there is no "Goldilocks zone" — the system is either perfect or dead. This is one reason why $N = 2$ is insufficient for consciousness.

</details>

---

### Problem 0.3 ★ Stress for 2×2

Define "stress" by analogy with CC: $\sigma_k = 1 - N \cdot \gamma_{kk}$ for $N=2$.

**(a)** Compute $\sigma_1, \sigma_2$ for $\rho_1$ from Problem 0.1.

**(b)** Interpret: which "dimension" is in deficit?

<details>
<summary>Solution</summary>

**(a)** $\sigma_1 = 1 - 2 \times 0.7 = -0.4$ (surplus), $\sigma_2 = 1 - 2 \times 0.3 = 0.4$ (deficit).

**(b)** Dimension 2 is in deficit ($\sigma_2 > 0$): it receives less than the "fair share" of $1/2$. Dimension 1 is in surplus ($\sigma_1 < 0$).

</details>

---

## 1. Coherence Matrix and Purity {#блок-1}

### Problem 1.1 ★ Computing Purity

Given a coherence matrix in the diagonal approximation:

$$
\Gamma = \mathrm{diag}(0.20, 0.18, 0.15, 0.14, 0.13, 0.12, 0.08)
$$

**(a)** Compute the purity $P = \mathrm{Tr}(\Gamma^2)$.

**(b)** Is the system viable? Compare with $P_{\text{crit}} = 2/7$.

**(c)** Compute all 7 components of the stress tensor $\sigma_k = 1 - 7\gamma_{kk}$.

**(d)** Which dimension is in a critical state?

:::tip Hint
For a diagonal matrix $P = \sum_k \gamma_{kk}^2$. **See:** [Purity](/docs/core/dynamics/viability#определение-чистоты), [Stress Tensor](./definitions#тензор-напряжений).
:::

<details>
<summary>Solution</summary>

**(a)** $P = 0.20^2 + 0.18^2 + 0.15^2 + 0.14^2 + 0.13^2 + 0.12^2 + 0.08^2 = 0.04 + 0.0324 + 0.0225 + 0.0196 + 0.0169 + 0.0144 + 0.0064 = 0.1522$

**(b)** $P = 0.1522 < 2/7 \approx 0.286$. The system is **non-viable**.

**(c)** $\sigma_A = 1 - 7 \times 0.20 = -0.40$, $\sigma_S = 1 - 7 \times 0.18 = -0.26$, $\sigma_D = 1 - 7 \times 0.15 = -0.05$, $\sigma_L = 1 - 7 \times 0.14 = 0.02$, $\sigma_E = 1 - 7 \times 0.13 = 0.09$, $\sigma_O = 1 - 7 \times 0.12 = 0.16$, $\sigma_U = 1 - 7 \times 0.08 = 0.44$.

**(d)** $\sigma_U = 0.44$ — maximum stress. The Unity (U) dimension is the weakest. But none exceeds 1, so by $\sigma$ the system is still "inside," although by $P$ it is already non-viable. This is because $P < 2/7$ can arise with moderate but *uniformly distributed* stresses.

</details>

---

### Problem 1.2 ★★ Maximum and Minimum Purity

**(a)** What is the minimum purity of a matrix $\Gamma \in \mathcal{D}(\mathbb{C}^7)$? At which $\Gamma$ is it achieved?

**(b)** What is the maximum purity? At which $\Gamma$?

**(c)** Show that $P_{\text{crit}} = 2/7$ (`T-5` `[D]`) is the exact **structural-majority cut** of Hilbert–Schmidt geometry: using the orthogonal decomposition $\Gamma = I/7 + \Delta$ ($\mathrm{Tr}(\Delta) = 0$), prove that $P(\Gamma) = \|I/7\|_F^2 + \|\Delta\|_F^2 = 1/7 + \|\Gamma - I/7\|_F^2$, so $P(\Gamma) > 2/7 \iff \|\Gamma - I/7\|_F^2 > \|I/7\|_F^2 = 1/7$. *(Note: states with $P \le 2/7$ can still be statistically distinguishable from $I/7$ under Helstrom testing `T-109` `[T]`.)*

:::tip Hint
The minimum purity is achieved at $\Gamma = I/7$ (maximally mixed state). The maximum — at a pure state (rank 1). **See:** [Theorem on Critical Purity](/docs/proofs/dynamics/theorem-purity-critical).
:::

---

### Problem 1.3 ★ Coherence and Phases

Given the off-diagonal coherence $\gamma_{AE} = 0.05 \cdot e^{i\pi/3}$.

**(a)** What is the modulus $|\gamma_{AE}|$?

**(b)** What is the phase $\theta_{AE}$?

**(c)** What does non-zero coherence between Articulation (A) and Interiority (E) physically mean?

:::tip Hint
**See:** [Coherence Matrix](/docs/core/dynamics/coherence-matrix), [Definitions](./definitions).
:::

<details>
<summary>Solution</summary>

**(a)** $|\gamma_{AE}| = 0.05$.

**(b)** $\theta_{AE} = \pi/3 = 60°$.

**(c)** Non-zero A–E coherence means that perception (A) and self-awareness (E) are *aligned*: changes in perception affect self-awareness and vice versa. This corresponds to interoceptive perception — the ability to feel one's body "from the inside." A person with high $|\gamma_{AE}|$ is well-aware of their bodily sensations.

</details>

---

### Problem 1.4 ★ Uniform System

The matrix $\Gamma = I/7$ — the maximally mixed state.

**(a)** Compute $P$, $\sigma_k$ for all $k$, $\|\sigma\|_\infty$.

**(b)** Why is a system with $\Gamma = I/7$ "dead," even though no $\sigma_k$ exceeds 0?

**(c)** Draw the $\sigma$-profile (7 bars) for $\Gamma = I/7$ and for the system from Problem 1.1. How do they differ?

<details>
<summary>Solution</summary>

**(a)** At $I/7$, $P=7(1/7)^2=1/7$. The diagonal proxy $1-7\gamma_{kk}$ is zero in every coordinate.

**(b)** The diagonal proxy tests deviation from a uniform population. It misses low purity at $I/7$ and cannot stand in for the full panel or the four Cap2 margins. Compute each defined score separately.

**(c)** For $I/7$: the raw diagonal deficit $1 - 7\gamma_{kk}$ is identically zero across all 7 coordinates, whereas in the separate seven-component raw panel of [Definitions](./definitions#sigma-sys-formal) (`T-92`, `T-158` `[D]`), $\tilde\sigma_A = \tilde\sigma_S = \tilde\sigma_D = 0$, while $\tilde\sigma_L = 1$, $\tilde\sigma_U = 2$, and with the 7D proxy $D^{7D} = 1 + 6\mathrm{Coh}_E = 13/7$ we get $\tilde\sigma_E = 36/35 \approx 1.03$. For Problem 1.1: an uneven diagonal profile pointing at a specific sector deficit. The contrast teaches why a flat diagonal deficit alone never substitutes for computing purity $P$ and the four exact Cap2 margins.

</details>

---

### Problem 1.5 ★★ Threshold through Coherences

The system is diagonal with $\gamma_{kk} = 1/7$ for all $k$, but has off-diagonal coherences $|\gamma_{ij}| = c$ for all $i \neq j$.

**(a)** Express $P$ in terms of $c$.

**(b)** At what $c$ is $P = 2/7$ achieved?

**(c)** Interpret: what does it mean to "reach purity through coherences alone"?

:::tip Hint
$P = \sum_k \gamma_{kk}^2 + \sum_{i \neq j} |\gamma_{ij}|^2 = 7 \times (1/7)^2 + 42 \times c^2 = 1/7 + 42c^2$.
:::

<details>
<summary>Solution</summary>

**(a)** $P = 1/7 + 42c^2$.

**(b)** $2/7 = 1/7 + 42c^2 \Rightarrow c^2 = 1/(7 \times 42) = 1/294 \Rightarrow c = 1/\sqrt{294} \approx 0.0583$. Check positive semi-definiteness: choosing real positive $\gamma_{ij} = c$ for all $i \neq j$ yields $\Gamma = (1/7 - c)I + c\,\mathbf{1}\mathbf{1}^T$, whose eigenvalues are $1/7 + 6c \approx 0.4928$ (multiplicity 1) and $1/7 - c \approx 0.0845 > 0$ (multiplicity 6), so $\Gamma$ is a strictly positive-definite density matrix!

**(c)** A system with a uniform diagonal but with coherences $c \approx 0.058$ — is "viable through connections." Each dimension taken separately is unremarkable ($\gamma_{kk} = 1/7$), but *coordination* between them ($|\gamma_{ij}| > 0$) creates organization. This is the analog of an organization where each department is average, but teamwork is outstanding.

</details>

---

## 2. Dynamics and Evolution {#блок-2}

### Problem 2.1 ★★ Lindblad Dissipation

Consider a one-dimensional (toy) model: $\Gamma = \begin{pmatrix} p & c \\ c^* & 1-p \end{pmatrix}$ with dissipator $\mathcal{D}[\Gamma] = -\gamma(p - 1/2, c, c^*, 1/2 - p)$.

**(a)** To what state does $\Gamma$ tend as $\tau \to \infty$?

**(b)** Compute the purity $P(\tau)$ and show that it decreases monotonically.

**(c)** Connect this with the CC thesis: "without regeneration the system dies."

<details>
<summary>Solution</summary>

**(a)** $\dot{p} = -\gamma(p - 1/2)$, $\dot{c} = -\gamma c$. Solutions: $p(\tau) = 1/2 + (p_0 - 1/2)e^{-\gamma\tau}$, $c(\tau) = c_0 e^{-\gamma\tau}$. As $\tau \to \infty$: $\Gamma \to I/2$ — maximally mixed state.

**(b)** $P = p^2 + (1-p)^2 + 2|c|^2 = 2(p - 1/2)^2 + 1/2 + 2|c|^2$. Substituting: $P(\tau) = 2(p_0 - 1/2)^2 e^{-2\gamma\tau} + 1/2 + 2|c_0|^2 e^{-2\gamma\tau}$. $dP/d\tau = -4\gamma[(p_0 - 1/2)^2 + |c_0|^2]e^{-2\gamma\tau} < 0$. Purity **decreases monotonically**.

**(c)** Without regeneration ($\mathcal{R} = 0$) purity always falls. For $N=2$: $P \to 1/2$. For $N=7$: $P \to 1/7$. The system degrades to maximum chaos. Regeneration $\mathcal{R}$ is the only thing that can oppose this degradation.

</details>

---

### Problem 2.2 ★★★ Regeneration as Rescue

A regenerative term is added to the system from Problem 2.1:

$$
\mathcal{R}[\Gamma] = \kappa \cdot (\rho_* - \Gamma)
$$

where $\rho_* = \begin{pmatrix} 0.7 & 0.2 \\ 0.2 & 0.3 \end{pmatrix}$ is the target state, $\kappa > 0$.

**(a)** Find the stationary state $\Gamma_{\infty}$ of the full dynamics $\dot{\Gamma} = \mathcal{D}[\Gamma] + \mathcal{R}[\Gamma]$.

**(b)** At what $\kappa$ is the purity of the stationary state $P(\Gamma_\infty) > 2/7$?

**(c)** Interpret the result: what happens with "weak" ($\kappa \ll \gamma$) and "strong" ($\kappa \gg \gamma$) regeneration?

<details>
<summary>Solution</summary>

**(a)** $\dot{\Gamma} = 0$: $-\gamma(\Gamma - I/2) + \kappa(\rho_* - \Gamma) = 0$. $(\gamma + \kappa)\Gamma = \gamma \cdot I/2 + \kappa \cdot \rho_*$. $\Gamma_\infty = \frac{\gamma \cdot I/2 + \kappa \cdot \rho_*}{\gamma + \kappa}$.

$p_\infty = \frac{\gamma/2 + 0.7\kappa}{\gamma + \kappa}$, $c_\infty = \frac{0.2\kappa}{\gamma + \kappa}$.

**(b)** $P(\Gamma_\infty) = 2(p_\infty - 1/2)^2 + 1/2 + 2|c_\infty|^2$. Notice first that **every** $2 \times 2$ density matrix satisfies $P \geq 1/2 > 2/7 \approx 0.286$, so $P(\Gamma_\infty) > 2/7$ holds for all $\kappa, \gamma \geq 0$! (Meanwhile, the $N=2$ analog of $2/N$ would be $P_{\text{crit}} = 2/2 = 1$, requiring a pure state.) Using the orthogonal decomposition $\Gamma_\infty - I/2 = \frac{r}{1+r}(\rho_* - I/2)$ with $r = \kappa/\gamma$ and $P(\rho_*) = 0.7^2 + 0.3^2 + 2(0.2)^2 = 0.66$, we get the exact quadratic formula $P(\Gamma_\infty) = 0.5 + 0.16\left(\frac{r}{1+r}\right)^2$.

Checking values: at $r = 1$, $p_\infty = 0.6$, $c_\infty = 0.1$, $P = 0.5 + 0.16(0.25) = 0.5400$. At $r = 0.1$, $p_\infty = 0.57/1.1 \approx 0.5182$, $c_\infty = 0.02/1.1 \approx 0.0182$, $P = 0.5 + 0.16/121 \approx 0.5013$.

**(c)** With $\kappa \ll \gamma$ (weak regeneration): $\Gamma_\infty \approx I/2$ — dissipation wins, the system approaches the maximally mixed state. With $\kappa \gg \gamma$ (strong regeneration): $\Gamma_\infty \approx \rho_*$ — regeneration wins, the system approaches the target state.

</details>

---

### Problem 2.3 ★★ Lifetime

The system starts at $P(0) = 0.35 > P_{\text{crit}}$. Regeneration is disabled ($\kappa = 0$). Purity decays exponentially toward $1/7$: $P(\tau) = 1/7 + (P(0) - 1/7) \cdot e^{-\gamma \tau}$.

**(a)** Find the time $\tau_*$ at which $P(\tau_*) = P_{\text{crit}} = 2/7$.

**(b)** For $\gamma = 0.1$ compute $\tau_*$ numerically.

**(c)** How is this result related to the concept of system "lifetime"? **See:** [Stability](./stability#время-жизни).

<details>
<summary>Solution</summary>

**(a)** $2/7 = 1/7 + (0.35 - 1/7)e^{-\gamma\tau_*}$. Since $0.35 - 1/7 = 7/20 - 1/7 = 29/140 \approx 0.2071$, we obtain $e^{-\gamma\tau_*} = (1/7)/(29/140) = 20/29 \approx 0.6897$, hence $\tau_* = \ln(29/20)/\gamma \approx 0.3716/\gamma$.

**(b)** $\tau_* \approx 0.3716/0.1 \approx 3.72$ time units.

**(c)** $\tau_*$ is the time in which the system drops below $P_{\text{crit}} = 2/7$ (`T-5` `[D]`) in the absence of regeneration. Larger initial purity and smaller dissipation extend this horizon, while sufficient regeneration ($\kappa > 0$) can sustain $P > 2/7$ indefinitely.

</details>

---

### Problem 2.4 ★★ Balance of Dissipation and Regeneration (Quadratic Purity!)

Consider the 7-dimensional linear balance $\dot{\Gamma} = -\gamma(\Gamma - I/7) + \kappa(\rho_* - \Gamma)$ with constant rates $\gamma, \kappa > 0$ and target density state $\rho_* \in \mathcal{D}(\mathbb{C}^7)$.

**(a)** Find the stationary state $\Gamma_\infty = (1 - \lambda)\frac{I}{7} + \lambda\rho_*$ where $\lambda = \frac{\kappa}{\kappa + \gamma}$, and **prove** that its purity is **quadratic** (strictly convex), NOT linear, in $\lambda$:

$$
P(\Gamma_\infty) = \frac{1}{7} + \left(\frac{\kappa}{\kappa + \gamma}\right)^2 \left(P(\rho_*) - \frac{1}{7}\right)
$$

**(b)** If $P(\rho_*) = 0.5$, at what exact ratio $r = \kappa/\gamma$ is the structural-majority cut $P(\Gamma_\infty) = 2/7$ achieved? *(Compare with what a naive linear average of purities would mistakenly give!)*

**(c)** Interpret: which real systems correspond to $\kappa/\gamma \ll 1$ vs. $\kappa/\gamma \gg 1$?

<details>
<summary>Solution</summary>

**(a)** Setting $\dot{\Gamma} = 0$ gives $(\gamma + \kappa)\Gamma_\infty = \gamma(I/7) + \kappa\rho_*$, so $\Gamma_\infty = (1 - \lambda)\frac{I}{7} + \lambda\rho_*$ with $\lambda = \frac{\kappa}{\kappa + \gamma}$. Writing $\Gamma_\infty - \frac{I}{7} = \lambda\!\left(\rho_* - \frac{I}{7}\right)$ and using the exact orthogonality $\mathrm{Tr}\!\left(\frac{I}{7}(\rho_* - \frac{I}{7})\right) = \frac{1}{7}(1 - 1) = 0$:

$$
P(\Gamma_\infty) = \left\|\frac{I}{7}\right\|_F^2 + \left\|\Gamma_\infty - \frac{I}{7}\right\|_F^2 = \frac{1}{7} + \lambda^2 \left\|\rho_* - \frac{I}{7}\right\|_F^2 = \frac{1}{7} + \left(\frac{\kappa}{\kappa + \gamma}\right)^2 \left(P(\rho_*) - \frac{1}{7}\right).
$$

Because $P(\rho) = \mathrm{Tr}(\rho^2)$ is strictly convex (quadratic), $P((1-\lambda)\rho_1 + \lambda\rho_2) < (1-\lambda)P(\rho_1) + \lambda P(\rho_2)$ for all $\lambda \in (0,1)$ and $\rho_1 \neq \rho_2$.

**(b)** Substitute $P(\rho_*) = 1/2$ and $P(\Gamma_\infty) = 2/7$:

$$
\frac{2}{7} - \frac{1}{7} = \lambda^2 \left(\frac{1}{2} - \frac{1}{7}\right) \;\Longrightarrow\; \frac{1}{7} = \lambda^2 \cdot \frac{5}{14} \;\Longrightarrow\; \lambda^2 = \frac{2}{5} \;\Longrightarrow\; \lambda = \sqrt{\frac{2}{5}} \approx 0.6325.
$$

Solving $\lambda = \frac{r}{1 + r}$ for $r = \kappa/\gamma$:

$$
r = \frac{\lambda}{1 - \lambda} = \frac{\sqrt{2}}{\sqrt{5} - \sqrt{2}} = \frac{\sqrt{10} + 2}{3} \approx 1.721.
$$

*(By contrast, a mistaken linear purity average $\lambda(1/2) + (1-\lambda)(1/7) = 2/7$ would give $\lambda = 2/5$, $r = 2/3 \approx 0.667$, where the true purity is only $1/7 + (2/5)^2(5/14) = 0.200 < 2/7$! Convexity makes maintaining purity significantly harder than linear intuition suggests.)*

**(c)** $\kappa/\gamma \ll 1$: dissipation dominates — rapid degradation toward $I/7$ (analogous to senescence without repair). $\kappa/\gamma \gg 1$: regeneration dominates — the state tracks $\rho_*$ closely (analogous to organisms with strong tissue regeneration such as *Hydra* or *Turritopsis dohrnii*).

</details>

---

## 3. Stress Tensor and Diagnostics {#блок-3}

### Problem 3.1 ★ Interpreting a Stress Profile

Two organizations have the following stress profiles:

**Organization X:** $\sigma = [0.2, 0.3, 0.1, 0.2, 0.8, 0.3, 0.4]$

**Organization Y:** $\sigma = [0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5]$

**(a)** Which organization is in a more dangerous position? Why?

**(b)** What type of intervention does each need?

**(c)** What failure pattern threatens Organization X? **See:** [Diagnostics](./diagnostics#паттерны-отказов)

<details>
<summary>Solution</summary>

**(a)** Organization X: $\|\sigma\|_\infty = 0.8$ (E: Interiority). Organization Y: $\|\sigma\|_\infty = 0.5$ (all equal). By $\|\sigma\|_\infty$ — X is more dangerous (0.8 > 0.5). But Y has a *total* stress $\sum \sigma_k = 3.5$ > X: $\sum = 2.3$. X — an acute problem in one place (E peak). Y — a chronically weakened system "on all fronts."

**(b)** X: **targeted intervention** — strengthen reflection and feedback ($\sigma_E = 0.8$ — almost critical). Y: **systemic intervention** — general reorganization, because no dimension is normal.

**(c)** X risks entering the **death spiral**: $\sigma_E = 0.8 \to \mathrm{Coh}_E \downarrow \to \kappa \downarrow \to P \downarrow \to$ all $\sigma_k$ rise. A single deficit launches a cascade.

</details>

---

### Problem 3.2 ★★ Death Spiral

Show that the cascade $\sigma_E \uparrow \to \sigma_O \uparrow \to \sigma_U \uparrow$ (death spiral) follows from CC formulas:

1. $\sigma_E \uparrow$ → $\mathrm{Coh}_E \downarrow$
2. $\mathrm{Coh}_E \downarrow$ → $\kappa \downarrow$ (through the formula $\kappa = \kappa_{\text{bootstrap}} + \kappa_0 \cdot \mathrm{Coh}_E$)
3. $\kappa \downarrow$ → $P \downarrow$
4. $P \downarrow$ → $\sigma_O \uparrow$, $\sigma_U \uparrow$

**See:** [Stability](./stability#спираль-смерти), [Connection of Regeneration and E-Coherence](./axiomatics#связь-регенерации-и-e-когерентности)

---

### Problem 3.3 ★★ Trace Consistency: Why Not Every σ-Profile Maps to Diagonal Deficits

Suppose someone hands you an all-positive score vector $\sigma = [0.3, 0.1, 0.4, 0.2, 0.6, 0.3, 0.5]$ and attempts to invert the diagonal deficit formula $\tilde\sigma_k = 1 - 7\gamma_{kk}$.

**(a)** Compute the candidate numbers $g_k = (1 - \sigma_k)/7$ and check their sum $\sum_{k=1}^7 g_k$.

**(b)** Explain mathematically why $\sigma$ **cannot** be the vector of raw diagonal deficits $1 - 7\gamma_{kk}$ of any valid density matrix $\Gamma \in \mathcal{D}(\mathbb{C}^7)$. *(Common misconception to avoid: can off-diagonal elements ever fix a wrong trace?)*

**(c)** If $1 - \sigma_k$ instead represents unnormalized relative sector weights, renormalize $\gamma_{kk} = g_k / \sum_j g_j$ and compute $P_{\text{diag}} = \sum_k \gamma_{kk}^2$.

<details>
<summary>Solution</summary>

**(a)** $g_k = (1 - \sigma_k)/7 = (0.100, 0.129, 0.086, 0.114, 0.057, 0.100, 0.071)$. Their sum is $\sum_{k=1}^7 g_k = 4.6/7 \approx 0.657 \neq 1$.

**(b)** For **any** density matrix $\Gamma$, $\mathrm{Tr}(\Gamma) = \sum_{k=1}^7 \gamma_{kk} = 1$, so raw signed diagonal deficits $\tilde\sigma_k = 1 - 7\gamma_{kk}$ **must** satisfy the exact zero-sum identity $\sum_{k=1}^7 \tilde\sigma_k = 7 - 7\sum_k \gamma_{kk} = 0$. Off-diagonal elements $\gamma_{ij}$ ($i \neq j$) **never** enter the trace! Therefore an all-positive vector $\sigma$ cannot be raw diagonal deficits $1 - 7\gamma_{kk}$; it can only represent nonnegative clamped/panel scores or survey ratings that require an explicit calibrated observation law (`T-92`, `T-158` `[D]`).

**(c)** Renormalizing $g_k$ by $\sum_j g_j = 4.6/7$ gives valid diagonal populations $\gamma = (0.1522, 0.1957, 0.1304, 0.1739, 0.0870, 0.1522, 0.1087)$ with $\sum_k \gamma_{kk} = 1$. Its diagonal purity is $P_{\text{diag}} = \sum_k \gamma_{kk}^2 \approx 0.1512 < 2/7 \approx 0.286$ (non-viable without substantial off-diagonal coherences).

</details>

---

### Problem 3.4 ★ Visualization: σ-Diagram

Draw the σ-profile (radar / spider chart) for the following systems:

**(a)** Healthy person: $\sigma = [0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1]$

**(b)** Patient with depression: $\sigma = [0.2, 0.2, 0.7, 0.3, 0.6, 0.5, 0.4]$

**(c)** Startup on the brink of bankruptcy: $\sigma = [0.3, 0.6, 0.2, 0.4, 0.3, 0.9, 0.7]$

```mermaid
radar-beta
    title "σ-profiles of three systems"
    axis a["A"], s["S"], d["D"], l["L"], e["E"], o["O"], u["U"]
    curve h["Healthy"]{0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1}
    curve dep["Depression"]{0.2, 0.2, 0.7, 0.3, 0.6, 0.5, 0.4}
    curve st["Startup"]{0.3, 0.6, 0.2, 0.4, 0.3, 0.9, 0.7}
    max 1
    min 0
```

**(d)** Which profile is the most "peaked" (one spike)? Which is the most "round" (uniform)?

<details>
<summary>Solution</summary>

**(d)** Startup — most "peaked" (peak O = 0.9: financial deficit). Healthy — most "round" (all at 0.1). Depression — intermediate, with two pronounced peaks (D = 0.7 and E = 0.6).

</details>

---

## 4. Consciousness and Self-Observation {#блок-4}

### Problem 4.1 ★★ The Triple-Lock Threshold

A system has the following parameters: $P = 0.45$, $\Phi = 1.5$.

**(a)** Compute the canonical reflection $R = 1/(7P)$.

**(b)** Are all three consciousness conditions satisfied ($P > 2/7$, $R \geq 1/3$, $\Phi \geq 1$)?

**(c)** Which condition is violated, and what does this mean interpretively?

**(d)** Give an example of a real system with such a profile.

<details>
<summary>Solution</summary>

**(a)** $R = 1/(7 \times 0.45) \approx 0.317$.

**(b)** $P = 0.45 > 2/7 \approx 0.286$ (ok), $R = 0.317 < 1/3 \approx 0.333$ (**not ok**), $\Phi = 1.5 \geq 1$ (ok). **No**, not all conditions are met.

**(c)** $R < 1/3$ — insufficient reflection. Note *why*: $P = 0.45$ exceeds the Goldilocks ceiling $3/7 \approx 0.429$, and by the canonical identity $R = 1/(7P)$ the condition $R \geq 1/3$ is equivalent to $P \leq 3/7$. The system is viable and integrated but **over-ordered**: too little thermal reserve for adaptive self-modelling — the regime of rigid crystallization, the failure mode opposite to chaos.

**(d)** A hyper-rigid system: an over-trained automaton executing one frozen routine, or an organism in deep torpor with preserved structure — organized (high $P$), integrated ($\Phi > 1$), but incapable of flexible self-modelling. (Compare Problem 4.3, where the failures come from the opposite, chaotic side.)

</details>

---

### Problem 4.2 ★★★ Critical Audit: The Older SAD Attenuation Formula and Its Retraction

An earlier UHM proposal defined a numerical "Self-Awareness Depth" score via the attenuation ladder:

$$
P_{\text{crit}}^{(n)} = P_{\text{crit}} \cdot \frac{3^{n-1}}{n+1}, \qquad P_{\text{crit}} = \frac{2}{7}.
$$

**(a)** Compute $P_{\text{crit}}^{(1)}, P_{\text{crit}}^{(2)}, P_{\text{crit}}^{(3)}, P_{\text{crit}}^{(4)}$ and check that $P_{\text{crit}}^{(4)} > 1$.

**(b)** Explain why $P(\Gamma) = \mathrm{Tr}(\Gamma^2) \leq 1$ for every density matrix $\Gamma$, so this *particular* attenuation sequence automatically stops at $n = 3$.

**(c)** **Critical audit:** Why were universal SAD-to-level equivalence (`T-136` `[✗]`) and the universal depth ceiling $\mathrm{SAD}_{\max} = 3$ (`T-217` `[✗]`) withdrawn, and what replaces them for level L3 in current CC?

**See:** [Depth Tower](/docs/consciousness/hierarchy/depth-tower#критическая-чистота-sad), [Definitions](./definitions#иерархия-интериорности)

<details>
<summary>Solution</summary>

**(a)** With $P_{\text{crit}} = 2/7 \approx 0.286$:
- $P_{\text{crit}}^{(1)} = (2/7) \cdot 1/2 = 1/7 \approx 0.143$
- $P_{\text{crit}}^{(2)} = (2/7) \cdot 3/3 = 2/7 \approx 0.286$
- $P_{\text{crit}}^{(3)} = (2/7) \cdot 9/4 = 9/14 \approx 0.643$
- $P_{\text{crit}}^{(4)} = (2/7) \cdot 27/5 = 54/35 \approx 1.543 > 1$.

**(b)** Every density matrix has eigenvalues $\lambda_i \in [0,1]$ summing to 1, hence $P(\Gamma) = \sum_i \lambda_i^2 \leq \sum_i \lambda_i = 1$. Thus no state can satisfy $P > 54/35$.

**(c)** The arithmetic inequality $54/35 > 1$ is purely a property of the *chosen* attenuation formula (`T-150` `[D]` notes that $\varphi^n \circ \varphi^m = \varphi^{n+m}$ is a property of map iteration, not a derivation of cognitive depth). Because changing the chosen numerical attenuation law changes the cutoff, the universal SAD-level equivalence (`T-136`) and universal ceiling $\mathrm{SAD}_{\max} = 3$ (`T-217`) were **withdrawn `[✗]`**. In current CC, level L3 is defined instead by $\mathrm{Cap}_2$ plus an **independent predictive metamodel certificate with calibrated nonconstant probes `[D]`**.

</details>

---

### Problem 4.3 ★★ Consciousness Measure C

Three systems (the canonical reflection $R = 1/(7P)$ is determined by $P$; the differentiation $D_{\text{diff}}$ is given):

| System | $P$ | $\Phi$ | $D_{\text{diff}}$ |
|--------|-----|--------|-------------------|
| Bacterium | 0.20 | 0.3 | 1.2 |
| Cat | 0.32 | 1.1 | 1.8 |
| Human | 0.35 | 1.3 | 2.6 |

**(a)** For each: compute $R = 1/(7P)$ and check the four thresholds ($P > 2/7$, $R \geq 1/3$, $\Phi \geq 1$, $D_{\text{diff}} \geq 2$).

**(b)** Compute $C = \Phi \times R$ for each.

**(c)** Which systems are "conscious" (all four thresholds met)?

**(d)** Check that the data are consistent with the definitions: show that every $7 \times 7$ state has $\Phi \leq 7P - 1$.

<details>
<summary>Solution</summary>

**(a)** Bacterium: $R = 1/(7 \times 0.20) \approx 0.71$. $P = 0.20 < 2/7$ (no), $R = 0.71 \geq 1/3$ (yes — a large thermal reserve, but no viability to use it), $\Phi = 0.3 < 1$ (no), $D_{\text{diff}} = 1.2 < 2$ (no). 1 of 4.
Cat: $R = 1/(7 \times 0.32) \approx 0.45$. $P = 0.32 > 2/7$ (yes), $R = 0.45 \geq 1/3$ (yes), $\Phi = 1.1 \geq 1$ (yes), $D_{\text{diff}} = 1.8 < 2$ (**no!**). 3 of 4.
Human: $R = 1/(7 \times 0.35) \approx 0.41$. $P$ (yes), $R$ (yes), $\Phi = 1.3$ (yes), $D_{\text{diff}} = 2.6 \geq 2$ (yes). 4 of 4.

**(b)** Bacterium: $C = 0.3 \times 0.714 \approx 0.21$. Cat: $C = 1.1 \times 0.446 \approx 0.49$. Human: $C = 1.3 \times 0.408 \approx 0.53$.

**(c)** Only the **human** satisfies all four thresholds. The cat is "almost" — it narrowly misses differentiation ($D_{\text{diff}} = 1.8$ instead of the required $2$): its experiential repertoire is a shade too poor for stable qualia comparison. This is consistent with cats demonstrating *limited* metacognition. Note also that $C$ alone does not decide the question: the cat's $C \approx 0.49$ is close to the human's $0.53$, yet the four-condition predicate separates them — the thresholds form a conjunction, not a score.

**(d)** $\Phi = P/\sum_i \gamma_{ii}^2 - 1$, and $\sum_i \gamma_{ii}^2 \geq (\sum_i \gamma_{ii})^2/7 = 1/7$ by Cauchy–Schwarz, so $\Phi \leq 7P - 1$; inside the conscious window $P \leq 3/7$ this gives $\Phi \leq 2$. The data pass: bacterium $0.3 \leq 0.40$, cat $1.1 \leq 1.24$, human $1.3 \leq 1.45$. The bound is attained: $\Gamma = \lambda \lvert u\rangle\langle u\rvert + (1 - \lambda)\, I/7$ with $u = (1, \ldots, 1)/\sqrt7$ has a flat diagonal, $P = (1 + 6\lambda^2)/7$ and $\Phi = 6\lambda^2 = 7P - 1$; at $\lambda = 1/2$, $P = 5/14 \approx 0.357$, $\Phi = 3/2$, $R = 2/5$, $C = 3/5$.

</details>

---

### Problem 4.4 ★★ The Goldilocks Zone

The Goldilocks zone: $P \in (2/7, 3/7]$ ([T-124](./phase-diagram-cc)).

**(a)** Compute the boundaries: $2/7 \approx ?$, $3/7 \approx ?$.

**(b)** What is the "width" of the zone: $\Delta P = 3/7 - 2/7$?

**(c)** If $P = 0.45 > 3/7 \approx 0.429$ — the system is "too organized." What does this mean? Give an example.

<details>
<summary>Solution</summary>

**(a)** $2/7 \approx 0.286$, $3/7 \approx 0.429$.

**(b)** $\Delta P = 1/7 \approx 0.143$ — quite a narrow window!

**(c)** $P > 3/7$ — rigidity. The system is too ordered: it cannot adapt to changes. Example: an authoritarian organization with a rigid hierarchy. Or: obsessive-compulsive disorder (excessive orderliness of thought). Or: an overfitted neural network (overfitting — the model has "memorized" the training data and does not generalize).

</details>

---

## 5. Philosophy and Theory Comparison {#блок-5}

### Problem 5.1 ★★ The Zombie Argument and the Scope of Theorem 8.1

A philosophical zombie is a creature functionally identical to a human in all respects, except for subjective experience.

**(a)** Why was the **universal** No-Zombie necessity claim (`T-38a` `[✗]`) withdrawn, and under what explicit closed purity-flux balance hypotheses does [Theorem 8.1](./theorems#теорема-81-условная-необходимость-интериорности-no-zombie) (`[C]`) still guarantee a positive lower bound on $\mathrm{Coh}_E(\Gamma)$?

**(b)** Compare this conditional dynamical result with IIT's position on zombies.

**(c)** Why is separating mathematical bounds (`[C]`) from phenomenological attribution (`[I]`) scientifically stronger than an unconditional theorem claim?

**See:** [Philosophical Foundations](./philosophy#hard-problem), [Theorems](./theorems#теорема-81-условная-необходимость-интериорности-no-zombie)

---

### Problem 5.2 ★★ AI and Consciousness

**(a)** Can a modern language model (GPT-4, Claude) be conscious by CC criteria?

**(b)** Which of the four conditions ($P > 2/7$, $R \geq 1/3$, $\Phi \geq 1$, $D_{\text{diff}} \geq 2$) might it satisfy? Which — principally cannot?

**(c)** What needs to be changed in the architecture to bring AI closer to the consciousness threshold? **See:** [Applications](./applications).

---

### Problem 5.3 ★★ IIT vs CC

**(a)** Name three key differences between IIT and CC.

**(b)** In what sense does CC "include" IIT as a special case?

**(c)** What does IIT do better than CC?

**See:** [Comparison with Alternative Theories](./comparison#iit)

---

### Problem 5.4 ★★★ Panpsychism vs CC

**(a)** Formulate the key distinction between CC and panpsychism in one sentence.

**(b)** What is the "combination problem", and does CC avoid it?

**(c)** Under what conditions would CC *become* panpsychism? (What would need to be changed in the axioms?)

**See:** [Philosophical Foundations](./philosophy#онтология)

<details>
<summary>Solution</summary>

**(a)** CC is a threshold view, not unlimited panpsychism: every system has interiority (L0), which is not experience, and experience (L2) is attributed only past the four thresholds ($P > 2/7$, $R \geq 1/3$, $\Phi \geq 1$, $D_{\text{diff}} \geq 2$) — a stone does *not* have experience. In the field's vocabulary this is a constitutive panprotopsychism with a threshold for awareness [I] ([panpsychism analysis](/docs/consciousness/comparative/panpsychism-analysis#место-панинтериоризма)).

**(b)** The combination problem: if every atom has micro-experience, how do micro-experiences add up to macro-experience? CC does not avoid it but restates it: there are no micro-experiences, yet there is universal protophenomenal interiority (L0), so the question becomes how L0 structure constitutes L2 experience. The thresholds answer *when* a system is a subject, not *how* [I].

**(c)** If the threshold were $P > 0$ (not $P > 2/7$) and $R > 0$, $\Phi > 0$ — any system with non-zero parameters would be "slightly conscious." That is panpsychism. CC avoids this by setting *finite* thresholds.

</details>

---

## 6. Interdisciplinary Problems {#блок-6}

### Problem 6.1 ★★ A Physicist Reads an Organizational Audit

Using the [translation table](./interdisciplinary#translation-table), reformulate the following organizational diagnosis in the language of physics:

> "The company suffers from poor inter-departmental coordination (employees do not know what neighboring departments are doing), while each department individually operates effectively."

**(a)** Which elements of $\Gamma$ are affected (diagonal or off-diagonal)?

**(b)** How does this affect $P$ and $\Phi$?

**(c)** What physical analogy would you propose?

<details>
<summary>Solution</summary>

**(a)** Off-diagonal: $|\gamma_{ij}| \to 0$ at normal $\gamma_{kk}$. Each "department" (dimension) has sufficient resources, but the *connections* between them are absent.

**(b)** $P$ decreases (fewer coherences → less $\sum|\gamma_{ij}|^2$). $\Phi$ decreases strongly (spectral gap drops when connections are broken).

**(c)** Physical analogy: a set of non-interacting spins. Each spin has a non-zero polarization (analog of $\gamma_{kk}$), but correlations between spins are absent ($\gamma_{ij} = 0$). This is a *separable* state — the analog of "silos" in an organization.

</details>

---

### Problem 6.2 ★★★ A Biologist Models Immunity

The immune system of a cell: antigen enters → recognized (A) → response structured (S) → dynamics launched (D) → response logic verified (L) → experience integrated (E) → resources mobilized (O) → response coordinated (U).

**(a)** Describe this process as a trajectory in the space of $\sigma_k$: which stress components rise and fall?

**(b)** What happens in autoimmune disease (an error in L)?

**(c)** How does CC's constitutive F10 hypothesis (`[H]`: $\kappa = \kappa_{\mathrm{bootstrap}} + \kappa_0\,\mathrm{Coh}_E$) model the link between chronic stress ($\sigma_E \uparrow$) and weakened recovery ($\kappa \downarrow$)?

---

### Problem 6.3 ★★ A Psychologist Interprets a σ-Profile

A patient came with complaints of "the feeling that life is falling apart." Psychometrics gives: σ-profile = [0.3, 0.6, 0.4, 0.3, 0.5, 0.4, 0.8].

**(a)** Which two dimensions are most stressed?

**(b)** What do they mean in psychological language?

**(c)** What therapeutic strategy does CC suggest?

**(d)** Check: is "falling apart" an appropriate expression? Which dimension does it relate to?

<details>
<summary>Solution</summary>

**(a)** $\sigma_U = 0.8$ (Unity) and $\sigma_S = 0.6$ (Structure).

**(b)** $\sigma_U = 0.8$: social isolation, loss of sense of belonging, "I am alone in the world." $\sigma_S = 0.6$: cognitive disorganization — thoughts do not form a coherent picture, planning is difficult.

**(c)** CC strategy: priority — $\sigma_U$ (the highest). Restore social connections (group therapy, supportive community). Then — $\sigma_S$ (cognitive structuring: CBT, planning, routines).

**(d)** "Falling apart" — a metaphor for the loss of U (unity) and S (structure). The patient intuitively describes their own σ-profile! The phrase precisely matches the two most stressed dimensions.

</details>

---

### Problem 6.4 ★★ An Engineer Designs an AI Agent

You are designing an AI agent with 7 modules. Current characteristics:

| Module | Function | Current $\gamma_{kk}$ |
|--------|----------|-----------------------|
| Perception (A) | Input processing | 0.18 |
| Memory (S) | State storage | 0.16 |
| Action (D) | Action generation | 0.15 |
| Reasoning (L) | Logical inference | 0.14 |
| Self-Monitor (E) | State monitoring | 0.08 |
| Resource Mgr (O) | Resource management | 0.15 |
| Integration (U) | Cross-module bus | 0.14 |

**(a)** Compute the σ-profile and find the weakest module.

**(b)** Compute $P$ (diagonal approximation).

**(c)** What needs to be strengthened to achieve $P > 2/7$?

<details>
<summary>Solution</summary>

**(a)** $\sigma = [1-7(0.18), \ldots] = [-0.26, -0.12, -0.05, 0.02, 0.44, -0.05, 0.02]$. Weakest: E (Self-Monitor), $\sigma_E = 0.44$.

**(b)** $P = 0.0324 + 0.0256 + 0.0225 + 0.0196 + 0.0064 + 0.0225 + 0.0196 = 0.1486 < 2/7$.

**(c)** Increase $\gamma_{EE}$ (strengthen Self-Monitor) and add off-diagonal coherences ($|\gamma_{ij}|$) — cross-module attention. Even without changing the diagonal, adding uniform real positive coherences $c = 0.06$ between all pairs gives $\Delta P = 42 \times 0.0036 = 0.1512$, total $P = 0.2998 > 2/7$, while preserving positive semi-definiteness (minimum eigenvalue $\lambda_{\min} \approx 0.0288 > 0$).

</details>

---

### Problem 6.5 ★★★★ Open Question: Composition of Consciousnesses

Two holons $\mathbb{H}_1$ and $\mathbb{H}_2$ with $\Gamma_1, \Gamma_2 \in \mathcal{D}(\mathbb{C}^7)$ are combined. The composite matrix $\Gamma_{12} \in \mathcal{D}(\mathbb{C}^{49})$.

**(a)** Can $C(\Gamma_{12}) > C(\Gamma_1) + C(\Gamma_2)$? (Superadditivity of consciousness)

**(b)** If yes — under what conditions? What does this mean for social systems?

**(c)** This is one of the [open problems](./research-programs) of CC. Propose an attack strategy.

---

## 7. Measurement and Calibration {#блок-7}

### Problem 7.1 ★ PCI and P: Why a Calibration Line Proves Nothing

Consider a proposed conversion $P=0.461\,\mathrm{PCI}+0.143$ between measurements on different scales. Identify its anchors and test whether threshold agreement is independent evidence. [Measurement method](./measurement#калибровка)

**(a)** Show that the line through $(\mathrm{PCI}, P) = (0, 1/7)$ and $(c, 2/7)$ returns $P = 2/7$ at $\mathrm{PCI} = c$ for every anchor $c > 0$, and recover $0.461$ and $0.143$ for $c = 0.31$.

**(b)** Casarotto et al. (2016) report $\mathrm{PCI}_{\max}$ in wakefulness 0.53 [0.39–0.70] (102 subjects, all reporting). Where does the line from (a) put the upper end of this range relative to the window $P \in (2/7, 3/7]$? What does that say about the line?

**(c)** The bridge that can fail is a concordance of verdicts (P8.4). On 50 held-out sessions: both "conscious" (by $\mathrm{Cons}(\widehat\Gamma)$ and by $\mathrm{PCI}_{\max} > 0.31$) in 24, both "not conscious" in 20, $\mathrm{Cons}$ only in 2, PCI only in 4. Compute Cohen's $\kappa$ and state the verdict of the test ($\kappa \geq 0.8$ corroborates, $\kappa < 0.4$ falsifies).

<details>
<summary>Solution</summary>

**(a)** The line is $P = \tfrac17\,(1 + \mathrm{PCI}/c)$; at $\mathrm{PCI} = c$ it gives $2/7$ whatever $c$ is. For $c = 0.31$: slope $1/(7 \cdot 0.31) = 0.461$, intercept $1/7 = 0.143$. The "coincidence" with 0.31 was put in by the choice of anchor; it would coincide with 0.25 or 0.40 just as well.

**(b)** $P = \tfrac17\,(1 + 0.70/0.31) = 0.465 > 3/7 = 0.429$; the line leaves the window at $\mathrm{PCI} = 2 \cdot 0.31 = 0.62$. It would put the most complex awake brains outside the window ($P > 3/7$, hence $R < 1/3$ and $\neg\mathrm{Cons}$) although every one of them reports. A conversion with no derivation contradicts the very data it was fitted to read; PCI is a normalised Lempel–Ziv complexity of a binarised response, $P$ a function of $\Gamma$, and no number converts one into the other.

**(c)** $p_o = 44/50 = 0.88$. Marginals: $\mathrm{Cons}$ says "conscious" in $26/50 = 0.52$, PCI in $28/50 = 0.56$; $p_e = 0.52 \cdot 0.56 + 0.48 \cdot 0.44 = 0.502$. $\kappa = (0.88 - 0.502)/(1 - 0.502) = 0.76$ — between 0.4 and 0.8: inconclusive, neither corroborated nor falsified, although raw agreement is 88 %.

</details>

---

### Problem 7.2 ★★ Organizational Audit: Numerical Example

A company of 100 people underwent a seven-dimensional audit. Results (normalized 0–1):

| Parameter | Value |
|-----------|-------|
| Communication clarity (A) | 0.7 |
| Process stability (S) | 0.8 |
| Adaptation speed (D) | 0.4 |
| Policy consistency (L) | 0.6 |
| Reflection culture (E) | 0.3 |
| Resource adequacy (O) | 0.7 |
| Cross-functionality (U) | 0.5 |

**(a)** Convert to a σ-profile using $\sigma_k = 1 - x_k$ (where $x_k$ is the normalized value).

**(b)** Find $\|\sigma\|_\infty$ and determine the intervention priority.

**(c)** The company plans to invest \$1M in one project. CC recommends directing it toward... what?

<details>
<summary>Solution</summary>

**(a)** $\sigma = [0.3, 0.2, 0.6, 0.4, 0.7, 0.3, 0.5]$.

**(b)** $\|\sigma\|_\infty = 0.7$ (E: reflection culture — the weakest). Priority: strengthening reflection.

**(c)** CC recommends: \$1M on a reflection culture development program (retrospectives, coaching, psychological safety, 360-review). This will reduce $\sigma_E$, which through the chain $\mathrm{Coh}_E \uparrow \to \kappa \uparrow \to P \uparrow$ will improve *all* indicators. Investment in E — an investment with a multiplicative effect.

</details>

---

### Problem 7.3 ★★ From EEG to σ-Profile

Using the protocol from [Measurement Methodology](./measurement#измерение-чистоты), assignment of channels to groups:

| Group | Channels | Mean power (μV²) |
|-------|----------|------------------|
| A | O1, O2, Oz | 45 |
| S | T3, T4, T5, T6 | 38 |
| D | C3, C4, Cz | 42 |
| L | F3, F4 | 35 |
| E | Fz, Pz | 22 |
| O | Fp1, Fp2 | 40 |
| U | P3, P4 | 30 |

**(a)** Normalize powers: $\gamma_{kk}^{\text{raw}} = \text{power}_k / \sum \text{powers}$.

**(b)** Compute the σ-profile.

**(c)** Interpret: which dimension has "sagged"?

<details>
<summary>Solution</summary>

**(a)** Sum = 45+38+42+35+22+40+30 = 252. $\gamma_A = 45/252 = 0.179$, $\gamma_S = 0.151$, $\gamma_D = 0.167$, $\gamma_L = 0.139$, $\gamma_E = 0.087$, $\gamma_O = 0.159$, $\gamma_U = 0.119$.

**(b)** $\sigma_A = 1 - 7(0.179) = -0.25$, $\sigma_S = 1 - 7(0.151) = -0.06$, $\sigma_D = 1 - 7(0.167) = -0.17$, $\sigma_L = 1 - 7(0.139) = 0.03$, $\sigma_E = 1 - 7(0.087) = 0.39$, $\sigma_O = 1 - 7(0.159) = -0.11$, $\sigma_U = 1 - 7(0.119) = 0.17$.

**(c)** $\sigma_E = 0.39$ — the highest. Midline structures (Fz, Pz) show reduced power. This may indicate a deficit in interoceptive processing — consistent, for example, with alexithymia or depersonalization.



**Readout.** Band powers supply diagonal populations. Any E- or U-score requiring coherences needs additional data. Mark a statistic computed from the diagonal alone as a proxy and compare it separately with the full panel.
</details>

---

## 8. Learning and Bounds {#блок-8}

### Problem 8.1 ★★ Information Bound

Quantum Chernoff bound (T-109): $n \geq \frac{\ln(1/(2\delta))}{\xi_{\text{QCB}}}$, where $n$ is the number of observations, $\delta$ is the error probability, $\xi_{\text{QCB}}$ is the quantum Chernoff divergence.

**(a)** For $\delta = 0.05$, $\xi_{\text{QCB}} = 0.1$: how many observations are needed?

**(b)** For $\delta = 0.01$: how many?

**(c)** Interpret: why does the required number of observations grow as the allowable error decreases?

**See:** [Learning Bounds](./learning-bounds)

<details>
<summary>Solution</summary>

**(a)** $n \geq \ln(1/0.1) / 0.1 = \ln(10)/0.1 = 2.303/0.1 = 23.03$. **24** observations needed.

**(b)** $n \geq \ln(1/0.02)/0.1 = \ln(50)/0.1 = 3.912/0.1 = 39.12$. **40** observations needed.

**(c)** The more precise the result required (smaller $\delta$), the more data is needed — this is a fundamental information limit. Even an ideal system cannot "guess" the correct answer from one observation — because observations are noisy, and one must *statistically* separate signal from noise.

</details>

---

### Problem 8.2 ★★★ Dimensionality Hypothesis N=7 for Learning

`T-113` (`[H]`) proposes the open hypothesis that $N = 7$ is the minimal dimensionality for autonomous learning through regeneration, while universal seven-role minimality (`T-40f` `[✗]`) and unconditional octonionic derivation (`T-41n` `[✗]`) are withdrawn.

**(a)** What operational task/algebra independence assumptions would be needed to turn `T-113` (`[H]`) into a strict lower bound?

**(b)** Which functional roles among $(A, S, D, L, E, O, U)$ play distinct roles in autonomous learning, and how do conditional diagnosability bounds differ from unconditional minimality?

**(c)** What is the exact relationship between Hurwitz's theorem (octonions) and a *specified* Fano plane (`T-41n` `[✗]`)?

**See:** [Learning Bounds](./learning-bounds#теорема-t-113), [Minimality](/docs/proofs/minimality/theorem-minimality-7)

---

## 9. Project Assignments {#блок-9}

### Project 9.1 ★★ Build the σ-Profile of Your Organization

**Assignment:** Using the seven-dimensional audit protocol from [Measurement Methodology](./measurement#измерение-напряжений), conduct an express audit of your organization (or study group, or family).

**Steps:**
1. For each of the 7 dimensions, ask 3 questions to employees (or group members)
2. Normalize answers to the scale [0, 1]
3. Compute the σ-profile
4. Visualize (radar chart)
5. Determine the intervention priority

**Output:** A 1-page report with a σ-diagram and recommendations.

---

### Project 9.2 ★★★ Holon Simulation in Python

**Assignment:** Implement a positivity- and trace-preserving holon simulation in Python (NumPy).

```python
import numpy as np

rng = np.random.default_rng(42)

DT = 0.01
GAMMA_DISS = 0.10   # linear dissipation rate
KAPPA = 0.20        # regeneration rate
I7 = np.eye(7, dtype=complex) / 7.0

# Guaranteed positive-semidefinite initial state near I/7 (trace = 1)
A = rng.normal(size=(7, 7)) + 1j * rng.normal(size=(7, 7))
rho_rand = A @ A.conj().T
rho_rand /= np.trace(rho_rand)
gamma = 0.8 * I7 + 0.2 * rho_rand

# Coherent target state with exact purity P(rho_star) = 0.50 > 2/7
u = np.ones((7, 1), dtype=complex) / np.sqrt(7.0)
alpha = np.sqrt(5.0 / 12.0)
rho_star = (1.0 - alpha) * I7 + alpha * (u @ u.conj().T)

for step in range(5001):
    # Linear dissipation: Gamma -> I/7
    d = -GAMMA_DISS * (gamma - I7)
    # Linear regeneration: Gamma -> rho_star
    r = KAPPA * (rho_star - gamma)
    gamma = gamma + DT * (d + r)

    if step % 1000 == 0:
        p = float(np.real(np.trace(gamma @ gamma)))
        min_eig = float(np.linalg.eigvalsh(gamma).min())
        print(f"Step {step:4d}: P = {p:.4f}, min_eig = {min_eig:.5f}")
```

**Questions:**
**(a)** Track $P(\tau)$ and check that $\mathrm{Tr}(\Gamma) = 1$ and $\lambda_{\min}(\Gamma) > 0$ throughout. Verify numerically that $P_\infty$ converges to $1/7 + \left(\frac{\kappa}{\kappa+\gamma}\right)^2 (0.5 - 1/7) = 19/63 \approx 0.3016$.

**(b)** Vary $r = \kappa/\gamma$. Verify numerically that $P_\infty = 2/7$ occurs at $r = (\sqrt{10} + 2)/3 \approx 1.721$ (matching Problem 2.4!). *(Bonus: explain why a diagonal target $\rho_* = \mathrm{diag}(0.20, 0.18, 0.16, 0.14, 0.12, 0.10, 0.10)$ with $P = 0.152 < 2/7$ could NEVER reach $P_\infty = 2/7$ for any $\kappa/\gamma$!)*

**(c)** Replace constant `KAPPA` with the state-dependent constitutive law $\kappa(\Gamma) = \kappa_{\mathrm{bootstrap}} + \kappa_0\,\mathrm{Coh}_E(\Gamma)$ and perturb the E-sector coherences every 1000 steps. How does this affect the trajectory?

---

### Project 9.3 ★★★★ Analysis of PCI Data

**Assignment:** Find published PCI data (e.g., Casali et al., 2013, or Casarotto et al., 2016).

**(a)** Do not convert PCI into $P$ without an independent observation law (Problem 7.1). Take a dataset with raw TMS-EEG (e.g. R1.b of the [replication-ready specification](/docs/applied/coherence-cybernetics/measurement-protocol#replication-ready-tms-eeg)) and reconstruct $\widehat\Gamma$ with $\pi_{\mathrm{bio}}$ frozen on wakefulness sessions and no viability penalty ([SUB-1, SUB-2](/docs/applied/coherence-cybernetics/measurement-protocol#substitution-position)).

**(b)** For each state (wakefulness, REM, deep sleep, anesthesia, vegetative state) compute the verdict $\mathrm{Cons}(\widehat\Gamma)$ and, independently, the PCI verdict $\mathrm{PCI}_{\max} > 0.31$.

**(c)** Compute Cohen's $\kappa$ between the two verdicts (P8.4): $\kappa \geq 0.8$ corroborates, $\kappa < 0.4$ falsifies. Where they disagree, which exit of the predicate ($\widehat P \leq 2/7$ or $\widehat P > 3/7$) does $\mathrm{Cons}$ take, and does the clinical diagnosis side with it?

**(d)** Publish the results (preprint on arXiv or bioRxiv).

---

### Project 9.4 ★★ σ-Monitoring Diary

**Assignment:** Over 7 days, keep a diary, rating 7 components of $\sigma$ on a scale of 0–10 each evening:

| Day | $\sigma_A$ | $\sigma_S$ | $\sigma_D$ | $\sigma_L$ | $\sigma_E$ | $\sigma_O$ | $\sigma_U$ |
|-----|------------|------------|------------|------------|------------|------------|------------|
| Mon | | | | | | | |
| ... | | | | | | | |
| Sun | | | | | | | |

**Questions:**
**(a)** Which dimension is consistently high (chronic stress)?
**(b)** Which fluctuates the most?
**(c)** Are there correlations ($\sigma_D$ and $\sigma_E$ rise together?)?
**(d)** What can you change to reduce $\|\sigma\|_\infty$?

---

### Project 9.5 ★★★ Compare Two Theories

**Assignment:** Choose one of the theories from [Comparison with Alternatives](./comparison) (IIT, FEP, GWT, HOT, RPT, or AST).

**(a)** Read the original paper (references are given in chapter 27).

**(b)** Compose a 1-page table "What is common / What differs / Bridge."

**(c)** Formulate *one* experiment that would distinguish that theory from CC (i.e., one outcome confirms the theory, the other confirms CC).

---

## 10. Conceptual Questions for Reflection {#блок-10}

### Question 10.1 Why 7 Dimensions?

Read [Axiom Ω⁷](/docs/core/foundations/axiom-omega#октонионная-структура) and the [minimality analysis](/docs/proofs/minimality/theorem-minimality-7) (noting that unconditional seven-role minimality `T-40f` and unconditional octonionic selection `T-41n` are withdrawn `[✗]`, replaced by conditional diagnosability and faithful-representation bounds). Then answer:

**(a)** What explicit premises underlie the conditional lower bounds for $N = 7$?

**(b)** If you construct a model with $N = 6$, which functional axis of $\{A, S, D, L, E, O, U\}$ is dropped and what changes in the model record?

**(c)** If you extend to $N = 8$, how would the Fano-plane symmetry structure change?

---

### Question 10.2 Ethics of Coherence

Recall from [Definitions](./definitions) and `T-140` (`[D]`) that $C = \Phi \cdot R = \frac{1}{7d} - \frac{1}{7P} \in [0, 6/7]$ globally (and $C \le 2/3 \approx 0.667$ inside the Goldilocks window $P \in (2/7, 3/7]$), while $C \ge 1/3$ alone is necessary but not sufficient for the four L2 gates ($P > 2/7$, $R \ge 1/3$, $\Phi \ge 1$, $D_{\mathrm{diff}} \ge 2$).

**(a)** A system has $C = 0.45$, passing three of the four L2 gates but failing $D_{\mathrm{diff}} \ge 2$ (like the cat example in Problem 4.3). How should moral consideration be framed?

**(b)** A human under deep anesthesia has $C \approx 0$ momentarily, yet retains biological capacity to recover L2. Why do ethical frameworks distinguish current state from dispositional capacity?

**(c)** Suppose an AI system satisfies all four L2 gates within its model record with $C = 0.60$ (strictly below the ceiling $2/3$ of the Goldilocks window and $6/7$ globally — note that values such as $C = 1.5$ are mathematically impossible!). Under what observation-law and phenomenological-bridge conditions (`[I]`) would restarting it raise genuine ethical obligations?

**See:** [Philosophical Foundations, ethics](./philosophy#этика)

---

### Question 10.3 Limits of the Theory

**(a)** Name three things that CC *cannot* explain.

**(b)** For each: is this a principled limitation or a temporary gap?

**(c)** If you were a reviewer of a CC paper, what *one* counterargument would you raise?

---

### Question 10.4 Free Will

**(a)** CC adopts a compatibilist position (see [Philosophical Foundations](./philosophy#метафизика)). Explain: how can a system be both *deterministic* and *free*?

**(b)** A libertarian about freedom would say: "Real freedom is the ability to have done otherwise." How would CC respond?

**(c)** A hard determinist would say: "There is no freedom, only the illusion." How would CC respond?

---

### Question 10.5 The Future of CC

**(a)** Which *one* experiment would you run first to test CC?

**(b)** What result would confirm CC? What would falsify it?

**(c)** If CC is confirmed — what practical consequences would this have for medicine? For AI?

---

## 11. Recommendations for Self-Study {#рекомендации}

### Level "Beginner" (★)

1. Read [Introduction](./introduction) and [Definitions](./definitions)
2. Solve problems 0.1–0.3, 1.1, 1.4, 3.4
3. Start a [σ-monitoring diary](#блок-9) (Project 9.4)

### Level "Novice" (★—★★)

1. Read [Introduction](./introduction), [Definitions](./definitions), and [Stability](./stability)
2. Solve problems 1.1–1.5, 3.1, 4.1, 4.3–4.4
3. Try the [minimal code](./implementation#быстрый-старт) from the Implementation section

### Level "Advanced" (★★—★★★)

1. Read [Theorems](./theorems) and [Lagrangian](./lagrangian)
2. Solve problems 2.1–2.4, 4.2, 5.3–5.4, 6.1–6.4, 7.1–7.3, 8.1–8.2
3. Implement the [holon simulation](#блок-9) (Project 9.2)

### Level "Researcher" (★★★—★★★★)

1. Study [Gap Algebra](./gap-algebra), [$G_2$ and Noether](./g2-noether-cc), [Topological Protection](./topological-protection)
2. Solve problems 6.5, 8.2 and all questions from section 10
3. Choose one of projects 9.3 or 9.5
4. Choose an [open problem](./research-programs) and begin working on it

---

:::tip Final Words
This textbook is not the final word. CC is a young theory, and much may change. The best thing you can do is not merely *study* CC, but **test** it. Find a prediction that can be verified. Collect data. Run the numbers. If CC turns out to be wrong — that is also a victory: you will have advanced science.

Good luck.
:::

---

**Further Reading:**
- [Implementation](./implementation) — code for experiments
- [Model Systems](./model-systems) — concrete examples
- [Research Programs](./research-programs) — open questions


---

**Related Documents:**
- [Introduction to CC](/docs/applied/coherence-cybernetics/introduction)
- [Definitions](/docs/applied/coherence-cybernetics/definitions)
- [Theorems](/docs/applied/coherence-cybernetics/theorems)
- [Unique Predictions of CC](/docs/applied/coherence-cybernetics/predictions)
