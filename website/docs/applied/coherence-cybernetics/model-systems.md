---
sidebar_position: 9
title: "Model Systems"
description: Five examples that separate purity, phase and predictive information in a fixed frame.
---

# Model Systems

The [memory example](./non-markovian) separates phase, magnitude and distinguishability. Here five exactly specified preparations and evolutions show what can be inferred from a matrix in a fixed frame. In particular, a phase can change while purity remains fixed.

---

## Why Model Systems Are Needed {#зачем-модели}

[T] One exact preparation that contradicts a proposed identity settles the question. For example, a universal relation between purity and the phase Gap would have to agree with both pure preparations below. They have different Gap profiles.

## Five cases {#пять-состояний}

1. The uniform mixture sets the lower bound on purity.
2. A uniform superposition attains the upper bound.
3. Changing phases leaves that upper bound attained.
4. Changing one pair tests positivity and sensitivity to the target.
5. A diagonal Hamiltonian separates recurrence from the time average.

:::note On notation
- $\Gamma$ — [coherence matrix](/docs/core/dynamics/coherence-matrix), $\gamma_{ij}$ — its elements
- $P = \mathrm{Tr}(\Gamma^2)$ — [purity](/docs/core/dynamics/viability#определение-чистоты)
- $\mathrm{Gap}(i,j) = |\sin(\theta_{ij})|$ where $\theta_{ij} = \arg(\gamma_{ij})$ — [Gap measure](/docs/core/dynamics/gap-operator#определение)
- $\hat{\mathcal{G}} = \mathrm{Im}(\Gamma)$ — [Gap operator](/docs/core/dynamics/gap-operator)
- Dimensions: $A{=}1, S{=}2, D{=}3, L{=}4, E{=}5, U{=}6, O{=}7$ (octonionic assignment: $O \leftrightarrow e_7$, $U \leftrightarrow e_6$ — see [dimensions.md](/docs/core/structure/dimensions))
- Fano lines: $\{1,2,4\}, \{2,3,5\}, \{3,4,6\}, \{4,5,7\}, \{5,6,1\}, \{6,7,2\}, \{7,1,3\}$ = $\{A,S,L\}, \{S,D,E\}, \{D,L,U\}, \{L,E,O\}, \{E,U,A\}, \{U,O,S\}, \{O,A,D\}$
:::

---

## 1. Uniform System: $\Gamma = I/7$ {#однородная-система}

[D] Take equal populations with every off-diagonal entry zero.

$$
\Gamma_{\text{unif}} = \frac{1}{7}\,I_7 = \frac{1}{7}\begin{pmatrix}
1 & 0 & 0 & 0 & 0 & 0 & 0 \\
0 & 1 & 0 & 0 & 0 & 0 & 0 \\
0 & 0 & 1 & 0 & 0 & 0 & 0 \\
0 & 0 & 0 & 1 & 0 & 0 & 0 \\
0 & 0 & 0 & 0 & 1 & 0 & 0 \\
0 & 0 & 0 & 0 & 0 & 1 & 0 \\
0 & 0 & 0 & 0 & 0 & 0 & 1
\end{pmatrix}
$$

### 1.1 Analytic Results [T]

| Quantity | Formula | Value |
|----------|---------|-------|
| Purity | $P = \mathrm{Tr}(\Gamma^2) = 7 \cdot (1/7)^2$ | $1/7 \approx 0.143$ |
| Entropy | $S_{vN} = \log 7$ | $\approx 1.946$ |
| Gap operator | $\hat{\mathcal{G}} = \mathrm{Im}(\Gamma) = 0$ | $0_{7 \times 7}$ |
| $\mathrm{Gap}(i,j)$ | $\gamma_{ij}=0$ | Phase undefined |
| $\mathrm{Coh}_E$ | $(1/7)^2 / (1/7) = 1/7$ | $\approx 0.143$ |
| $\kappa$ | $\kappa_b+\kappa_0/7$ | Under the selected law |

[T] Since $P=1/7+\|\Gamma-I/7\|_F^2$, this is the unique minimum. It fails the strict cut $P>2/7$. The imaginary part vanishes, but the phases of zero entries cannot be measured. Any zeros inserted there by software are a display convention.

### 1.2 Python Implementation

```python
import numpy as np


def uniform_system() -> dict:
    """Model 1: Maximally mixed state Gamma = I / 7."""
    gamma = np.eye(7, dtype=complex) / 7.0

    p = float(np.real(np.trace(gamma @ gamma)))  # 1/7
    eigs = np.linalg.eigvalsh(gamma)
    s_vn = float(-np.sum(eigs * np.log(np.clip(eigs, 1e-30, None))))

    # Gap operator = Im(Gamma) — zero matrix for a real diagonal state.
    gap_norm_sq = float(np.sum(np.imag(gamma) ** 2))

    E = 4
    off_e = np.abs(gamma[E, np.arange(7) != E]) ** 2
    coh_e = float((gamma[E, E].real ** 2 + 2.0 * np.sum(off_e)) / p)

    return {
        "p": p,
        "s_vn": s_vn,
        "gap_norm_sq": gap_norm_sq,
        "coh_e": coh_e,
        "viable": bool(p > 2.0 / 7.0),
    }


if __name__ == "__main__":
    r = uniform_system()
    print(f"P = {r['p']:.4f}, S_vN = {r['s_vn']:.4f}, Coh_E = {r['coh_e']:.4f}, viable = {r['viable']}")
    # Expected: P = 0.1429, S_vN = 1.9459, Coh_E = 0.1429, viable = False
```

---

## 2. Pure State: Uniform Superposition {#чистое-однородное}

*Question this model answers:* **what happens under absolute order — when all coherences are transparent (Gap → 0 for all channels)?**

If Model 1 is white noise, then Model 2 is a perfectly pure tone. All seven dimensions ring in unison, in phase, at equal amplitude. The result: maximum purity ($P = 1$) and zero Gap. This is the *absolute zero* of coherence cybernetics — ideal order, the absence of internal tension, crystalline transparency.

### 2.1 Definition [D]

A pure state with equal amplitudes and zero phases:

$$
|\psi\rangle = \frac{1}{\sqrt{7}} \sum_{i=1}^{7} |i\rangle
$$

Coherence matrix:

$$
\Gamma_{\text{pure}} = |\psi\rangle\langle\psi| = \frac{1}{7}\begin{pmatrix}
1 & 1 & 1 & 1 & 1 & 1 & 1 \\
1 & 1 & 1 & 1 & 1 & 1 & 1 \\
1 & 1 & 1 & 1 & 1 & 1 & 1 \\
1 & 1 & 1 & 1 & 1 & 1 & 1 \\
1 & 1 & 1 & 1 & 1 & 1 & 1 \\
1 & 1 & 1 & 1 & 1 & 1 & 1 \\
1 & 1 & 1 & 1 & 1 & 1 & 1
\end{pmatrix}
$$

All elements $\gamma_{ij} = 1/7$ — real and positive.

### 2.2 Analytic Results [T]

| Quantity | Formula | Value |
|----------|---------|-------|
| Purity | $P = \mathrm{Tr}(\Gamma^2) = \mathrm{Tr}(\Gamma) = 1$ | $1$ (maximum) |
| Entropy | $S_{vN} = 0$ | $0$ (minimum) |
| Phases | $\theta_{ij} = \arg(1/7) = 0$ | $0$ for all pairs |
| $\mathrm{Gap}(i,j)$ | $\lvert\sin(0)\rvert = 0$ | $0$ for all pairs |
| $\hat{\mathcal{G}}$ | $\mathrm{Im}(\Gamma) = 0$ | $0_{7 \times 7}$ |
| $\mathrm{Coh}_E$ | $((1/7)^2 + 2 \cdot 6 \cdot (1/7)^2) / 1 = 13/49$ | $\approx 0.265$ |
| $\kappa$ | $\kappa_b+13\kappa_0/49$ | Under the selected law |

[T] Purity reaches its maximum, yet $R=1/7$ misses the threshold $1/3$. All pair phases are defined here. Even though their initial Gap vanishes, a diagonal Hamiltonian with distinct entries immediately changes those phases. Stationarity requires a law of motion.

### 2.3 Remark on Coh_E [T]

The E-coherence of the pure uniform state is determined via the [HS-projection π_E](/docs/core/foundations/axiom-septicity#e-coherence-definition):

$$
\widetilde{\mathrm{Coh}}_E^{7D} = \frac{\gamma_{EE}^2 + 2\sum_{i \neq E}|\gamma_{Ei}|^2}{\mathrm{Tr}(\Gamma^2)} = \frac{(1/7)^2 + 2 \cdot 6 \cdot (1/7)^2}{1} = \frac{13}{49} \approx 0.265
$$

This is not the maximum E-coherence: achieving $\mathrm{Coh}_E = 1$ requires concentrating all coherence on the E-dimension.

### 2.4 Python Implementation

```python
import numpy as np


def pure_uniform() -> tuple[np.ndarray, np.ndarray]:
    """Model 2: Pure uniform superposition |psi> = (1/sqrt(7)) sum_k |k>."""
    psi = np.ones(7, dtype=complex) / np.sqrt(7.0)
    gamma = np.outer(psi, psi.conj())

    p = float(np.real(np.trace(gamma @ gamma)))  # 1.0
    theta = np.angle(gamma)                      # all zeros
    gap_matrix = np.abs(np.sin(theta))           # all zeros

    E = 4
    off_e = np.abs(gamma[E, np.arange(7) != E]) ** 2
    coh_e = float((gamma[E, E].real ** 2 + 2.0 * np.sum(off_e)) / p)

    print(f"P = {p:.4f}")
    print(f"Coh_E = {coh_e:.4f}")
    print(f"Gap (max) = {gap_matrix.max():.6f}")
    print(f"All theta_ij = 0: {np.linalg.norm(gap_matrix) < 1e-12}")
    return gamma, gap_matrix


if __name__ == "__main__":
    pure_uniform()
    # Expected: P = 1.0000, Coh_E = 0.2653, Gap (max) = 0.000000
```

---

## 3. Pure State with Fibonacci Phases {#фибоначчи-фазы}

*Question this model answers:* **can one have maximum order ($P = 1$) and simultaneously a nontrivial internal texture (nonzero Gap)?**

The answer is yes. And Fibonacci shows how.

Model 2 was perfectly transparent: all phases zero, Gap = 0. But purity is determined by *amplitudes*, and Gap by *phases*. Can we "rotate" the phases without changing the amplitudes and obtain a nontrivial Gap at $P = 1$? That is exactly what Fibonacci phases do — and the result is strikingly beautiful.

### 3.1 Definition [D]

A pure state with equal amplitudes and phases defined by Fibonacci numbers modulo 7:

$$
|\psi_F\rangle = \frac{1}{\sqrt{7}} \sum_{k=1}^{7} e^{i \varphi_k} |k\rangle
$$

where the phases are defined via Fibonacci numbers $F_n$ (mod 7):

| $k$ | Dimension | $F_k$ | $F_k \bmod 7$ | $\varphi_k = 2\pi \cdot (F_k \bmod 7) / 7$ |
|-----|-----------|-------|----------------|----------------------------------------------|
| 1 | A | 1 | 1 | $2\pi/7$ |
| 2 | S | 1 | 1 | $2\pi/7$ |
| 3 | D | 2 | 2 | $4\pi/7$ |
| 4 | L | 3 | 3 | $6\pi/7$ |
| 5 | E | 5 | 5 | $10\pi/7$ |
| 6 | U | 8 | 1 | $2\pi/7$ |
| 7 | O | 13 | 6 | $12\pi/7$ |

#### Why Fibonacci?

The choice of Fibonacci phases is not accidental. The Fibonacci sequence modulo 7 has period 16 (Pisano period $\pi(7) = 16$) and generates a rich yet ordered structure of phase differences. Three dimensions (A, S, U) turn out to be in phase ($\varphi_A = \varphi_S = \varphi_U$), creating a cluster of zero Gap. The remaining pairs have nonzero differences, generating a Gap texture with three distinct values: $|\sin(2\pi/7)| \approx 0.782$, $|\sin(4\pi/7)| \approx 0.975$, and $|\sin(6\pi/7)| \approx 0.434$.

This resembles a crystal: ideal order ($P = 1$), but with a nontrivial phase *lattice*.

### 3.2 Coherence Matrix [T]

Matrix elements: $\gamma_{kl} = \frac{1}{7} e^{i(\varphi_k - \varphi_l)}$. All $|\gamma_{kl}| = 1/7$. Phase of coherence:

$$
\theta_{kl} = \varphi_k - \varphi_l = \frac{2\pi}{7}\left[(F_k \bmod 7) - (F_l \bmod 7)\right]
$$

Index differences $(F_k \bmod 7) - (F_l \bmod 7)$ modulo 7:

$$
\Delta_{kl} = (F_k - F_l) \bmod 7
$$

Explicit table $\Delta_{kl}$:

| | A(1) | S(1) | D(2) | L(3) | E(5) | U(1) | O(6) |
|---|---|---|---|---|---|---|---|
| **A(1)** | 0 | 0 | 6 | 5 | 3 | 0 | 2 |
| **S(1)** | 0 | 0 | 6 | 5 | 3 | 0 | 2 |
| **D(2)** | 1 | 1 | 0 | 6 | 4 | 1 | 3 |
| **L(3)** | 2 | 2 | 1 | 0 | 5 | 2 | 4 |
| **E(5)** | 4 | 4 | 3 | 2 | 0 | 4 | 6 |
| **U(1)** | 0 | 0 | 6 | 5 | 3 | 0 | 2 |
| **O(6)** | 5 | 5 | 4 | 3 | 1 | 5 | 0 |

### 3.3 Gap Profile [T]

$\mathrm{Gap}(k,l) = |\sin(2\pi\Delta_{kl}/7)|$. Using values $\sin(2\pi n/7)$:

| $n \bmod 7$ | $\sin(2\pi n / 7)$ | $\lvert\sin(2\pi n / 7)\rvert$ |
|-------------|---------------------|----------------------|
| 0 | $0$ | $0$ |
| 1 | $\sin(2\pi/7) \approx 0.7818$ | $0.7818$ |
| 2 | $\sin(4\pi/7) \approx 0.9749$ | $0.9749$ |
| 3 | $\sin(6\pi/7) \approx 0.4339$ | $0.4339$ |
| 4 | $-\sin(6\pi/7) \approx -0.4339$ | $0.4339$ |
| 5 | $-\sin(4\pi/7) \approx -0.9749$ | $0.9749$ |
| 6 | $-\sin(2\pi/7) \approx -0.7818$ | $0.7818$ |

Full Gap matrix $\mathrm{Gap}(k,l)$:

| | A | S | D | L | E | U | O |
|---|---|---|---|---|---|---|---|
| **A** | 0 | 0 | 0.782 | 0.975 | 0.434 | 0 | 0.975 |
| **S** | 0 | 0 | 0.782 | 0.975 | 0.434 | 0 | 0.975 |
| **D** | 0.782 | 0.782 | 0 | 0.782 | 0.434 | 0.782 | 0.434 |
| **L** | 0.975 | 0.975 | 0.782 | 0 | 0.975 | 0.975 | 0.434 |
| **E** | 0.434 | 0.434 | 0.434 | 0.975 | 0 | 0.434 | 0.782 |
| **U** | 0 | 0 | 0.782 | 0.975 | 0.434 | 0 | 0.975 |
| **O** | 0.975 | 0.975 | 0.434 | 0.434 | 0.782 | 0.975 | 0 |

#### What the Gap matrix reveals

Let us look at this matrix with our eyes, not just formulas:

- **Cluster {A, S, U}** — three dimensions with zero mutual Gap. They are in phase and completely transparent to each other. This is the *coherence core* of the model.
- **L and O** — two dimensions with maximum Gap values (~0.975) relative to the {A, S, U} cluster. They are *most hidden* from the core.
- **E (Interiority)** — has the softest Gap values (~0.434) relative to most dimensions. Interiority is "semi-transparent" — partially visible, partially hidden.
- **D (Dynamics)** — uniformly distributed Gap (~0.434–0.782), a "mediator" between the cluster and the periphery.

These are not just numbers — they are the *architecture of an inner world*.

### 3.4 Connection to Fano Geometry [C]

Fano lines contain pairs $(k,l)$ with specific Gap values. For each line we compute the mean Gap:

| Fano line | Pairs | Gap values | Mean Gap |
|-----------|-------|------------|----------|
| $\{1,2,4\} = \{A,S,L\}$ | (A,S), (A,L), (S,L) | 0, 0.975, 0.975 | 0.650 |
| $\{2,3,5\} = \{S,D,E\}$ | (S,D), (S,E), (D,E) | 0.782, 0.434, 0.434 | 0.550 |
| $\{3,4,6\} = \{D,L,U\}$ | (D,L), (D,U), (L,U) | 0.782, 0.782, 0.975 | 0.846 |
| $\{4,5,7\} = \{L,E,O\}$ | (L,E), (L,O), (E,O) | 0.975, 0.434, 0.782 | 0.730 |
| $\{5,6,1\} = \{E,U,A\}$ | (E,U), (E,A), (U,A) | 0.434, 0.434, 0 | 0.289 |
| $\{6,7,2\} = \{U,O,S\}$ | (U,O), (U,S), (O,S) | 0.975, 0, 0.975 | 0.650 |
| $\{7,1,3\} = \{O,A,D\}$ | (O,A), (O,D), (A,D) | 0.975, 0.434, 0.782 | 0.730 |

:::tip Observation [C]
The Fano line $\{E, U, A\}$ has the **minimum** mean Gap (0.289) — it is the most "transparent". This is a consequence of $F_1 \equiv F_6 \equiv F_2 \equiv 1 \pmod{7}$: dimensions A, S and U share the same phase, and the Gap between them is identically zero.
:::

#### The golden ratio in the Gap texture?

An intriguing question: is there a connection between the Fibonacci sequence and the golden ratio $\phi = (1+\sqrt{5})/2$ in this model? Formally — no: we use Fibonacci *modulo 7*, which erases the asymptotics $F_n \sim \phi^n/\sqrt{5}$. However, the *arithmetic* structure of Fibonacci mod 7 (Pisano period, coincidences $F_1 = F_2 = F_6 \bmod 7$) inherits combinatorial properties of the golden ratio, generating an aesthetically beautiful Gap texture. This is one of those mathematical "rhymes" that is hard to call coincidence yet even harder to explain.

### 3.5 Summary [T]

| Quantity | Value |
|----------|-------|
| $P$ | $1$ (pure state) |
| $\|\hat{\mathcal{G}}\|_F^2$ | $\frac{2}{49}\sum_{k<l} \sin^2(2\pi\Delta_{kl}/7) \approx 0.4424$ ($\|\hat{\mathcal{G}}\|_F \approx 0.6651$) |
| $\mathrm{Coh}_E$ | $13/49 \approx 0.265$ (invariant of pure state with $\lvert\gamma_{kl}\rvert=1/7$) |
| $\kappa$ | $\kappa_{\text{bootstrap}} + \kappa_0 \cdot 13/49$ |
| Mean Gap | $\frac{1}{21}\sum_{k<l}\mathrm{Gap}(k,l) = \frac{7\sin\frac{4\pi}{7} + 6\sin\frac{\pi}{7} + 5\sin\frac{2\pi}{7}}{21} \approx 0.6351$ |

> **Numerical check.** Enumerating the multiset of phase differences gives the mean $0.6351$ and $\|\hat{\mathcal{G}}\|_F^2 = \sum_{k,l}(\mathrm{Im}\,\gamma_{kl})^2 \approx 0.4424$ in the table. The purity and E share are independent checks on the same preparation.


#### What we learn from this model

1. **Purity and Gap are orthogonal characteristics**: models 2 and 3 have the same purity $P = 1$, the same $\mathrm{Coh}_E = 13/49$, the same $\kappa$ — but radically different Gap profiles. Gap measures *phase texture*, purity measures *amplitude organisation*.
2. **Phases are character**: two holons with the same energetics ($P$, $\kappa$) can have entirely different "personalities" — different Gap patterns. Phases determine *which* pairs of dimensions see each other and which are separated by a barrier.
3. **Clustering**: Fibonacci phases generate a natural cluster {A, S, U} — three dimensions synchronised in phase. This suggests that in real holons, clusters of in-phase dimensions may be meaningful psychological formations.

#### Limitations

The model does not account for dynamics: the cluster {A, S, U} and the high Gap values of L, O are an *initial condition*, not a stable configuration. Under Fano dissipation the phase texture will evolve, and the question of which clusters are stable remains open.

### 3.6 Python Implementation

```python
import numpy as np


def fibonacci_phases() -> tuple[np.ndarray, np.ndarray]:
    """Model 3: Pure state with Fibonacci phases modulo 7."""
    # F_1 ... F_7 mod 7 (octonionic labelling: U = e_6 [idx 5], O = e_7 [idx 6])
    fib_mod7 = np.array([1, 1, 2, 3, 5, 1, 6])
    dims = ["A", "S", "D", "L", "E", "U", "O"]

    psi = np.exp(1j * 2.0 * np.pi * fib_mod7 / 7.0) / np.sqrt(7.0)
    gamma = np.outer(psi, psi.conj())

    p = float(np.real(np.trace(gamma @ gamma)))
    gap_matrix = np.abs(np.sin(np.angle(gamma)))

    print("Gap matrix:")
    print("    " + "  ".join(f"{d:>5}" for d in dims))
    for i, d in enumerate(dims):
        row = "  ".join(f"{gap_matrix[i, j]:5.3f}" for j in range(7))
        print(f"{d:>2}  {row}")

    # Squared Frobenius norm of Gap operator: ||Im(Gamma)||_F^2
    g_norm_sq = float(np.sum(np.imag(gamma) ** 2))
    print(f"\nP = {p:.4f}")
    print(f"||G_hat||_F^2 = {g_norm_sq:.4f}")

    E = 4
    off_e = np.abs(gamma[E, np.arange(7) != E]) ** 2
    coh_e = float((gamma[E, E].real ** 2 + 2.0 * np.sum(off_e)) / p)
    print(f"Coh_E = {coh_e:.4f}")

    # Mean Gap over 21 independent off-diagonal pairs
    iu = np.triu_indices(7, k=1)
    mean_gap = float(np.mean(gap_matrix[iu]))
    print(f"Mean Gap = {mean_gap:.4f}")

    # Canonical Fano-line analysis
    fano_lines = [
        (0, 1, 3), (1, 2, 4), (2, 3, 5), (3, 4, 6),
        (4, 5, 0), (5, 6, 1), (6, 0, 2),
    ]
    print("\nGap by Fano lines:")
    for i, j, k in fano_lines:
        mean_line = (gap_matrix[i, j] + gap_matrix[i, k] + gap_matrix[j, k]) / 3.0
        print(f"  {{{dims[i]},{dims[j]},{dims[k]}}}: mean Gap = {mean_line:.3f}")

    return gamma, gap_matrix


if __name__ == "__main__":
    fibonacci_phases()
    # Expected: P = 1.0000, ||G_hat||_F^2 = 0.4424, Coh_E = 0.2653, Mean Gap = 0.6351
```

---

## 4. A change in one pair {#алекситимия}

[D] Begin with diagonal $1/7$ and all off-diagonal entries $c>0$. Replace $\gamma_{SE}$ by $ic$ and $\gamma_{ES}$ by $-ic$. Hermiticity is preserved. This makes $\mathrm{Gap}(S,E)=1$ while leaving the modulus unchanged. A detector for the real part now receives zero. A detector for the imaginary part receives $c$. Which instrument is available matters. A psychological interpretation such as alexithymia would require an independent observation law and data.

:::warning Positivity check [T]
Write $d=1/7$ and $t=c/d$. Among the five remaining coordinates, four directions orthogonal to their sum have eigenvalue $d-c$. On the $S,E$ coordinates and the normalized sum of the other five the matrix divided by $d$ is
$$
\begin{pmatrix}
1&it&\sqrt5t\\
-it&1&\sqrt5t\\
\sqrt5t&\sqrt5t&1+4t
\end{pmatrix}.
$$
For $0\le t<1$ its leading two-dimensional block is positive definite. The Schur complement test thus reduces to the determinant $1+4t-11t^2-4t^3\ge0$. The polynomial first increases then decreases on the positive axis and has one positive root. At $t=1$ its determinant is negative, and for $t>1$ even the pair fails. Hence $c_{\max}\approx0.06769202$. The minimum eigenvalue is about $0.0162$ at $c=0.06$ and $-0.0260$ at $c=0.08$.

Since $P=d+42c^2$, the imaginary-pair family crosses the lower purity cut precisely at $c=1/\sqrt{294}$ and reaches only $P\approx0.33531$ at its positivity boundary. Raising $c$ cannot reach the upper cut $3/7$ along this path.
:::

### 4.1 E-coherence

E-coherence via [HS-projection π_E](/docs/core/foundations/axiom-septicity#e-coherence-definition):

$$
\widetilde{\mathrm{Coh}}_E^{7D} = \frac{\gamma_{EE}^2 + 2\sum_{i \neq E}|\gamma_{Ei}|^2}{\mathrm{Tr}(\Gamma^2)}
$$

[T] Both preparations give identical values of $\mathrm{Coh}_E$ because its formula uses only magnitudes.

| Quantity | Real pair | Imaginary pair |
|----------|--------|-------------|
| $\lvert\gamma_{SE}\rvert$ | $c$ | $c$ |
| $\theta_{SE}$ | $0$ | $\pi/2$ |
| $\mathrm{Gap}(S,E)$ | $0$ | $1$ |
| $\hat{\mathcal{G}}_{SE}$ | $0$ | $c$ |
| $\mathrm{Coh}_E$ | same | same |

### 4.2 Which law distinguishes them?

[T] If $\kappa$ depends only on $\mathrm{Coh}_E$, the initial rates agree. With target $M=|v\rangle\langle v|$ for $v=(|S\rangle+|E\rangle)/\sqrt2$, the overlaps $\operatorname{Tr}(M\Gamma)$ are $1/7+c$ and $1/7$. The purity derivatives from $\kappa(M-\Gamma)$ differ by $2\kappa c$. Replacing $M$ by $I/7$ gives equal derivatives. The choice of target decides whether the phase matters for this response.

### 4.3 Rank of the imaginary part

Use ordinary matrix rank $r_G$. The [opacity rank](/docs/core/dynamics/gap-operator#свойства) counts conjugate pairs of nonzero eigenvalues and equals $r_G/2$.

$$
r_G = \mathrm{rank}(\hat{\mathcal{G}})
$$

Only the $S,E$ pair contributes.

$$
\hat{\mathcal{G}} = c \cdot (|S\rangle\langle E| - |E\rangle\langle S|), \quad r_G = 2
$$

Spectrum: $\{0, 0, 0, 0, 0, +ic, -ic\}$. Minimal nonzero rank.

The rank need not grow with the number of imaginary entries. A real skew matrix $uv^\top-vu^\top$ has rank at most two even when every off-diagonal entry is nonzero.

### 4.4 Python Implementation

```python
import numpy as np


def imaginary_pair_model(c: float = 0.06) -> tuple[np.ndarray, np.ndarray]:
    """Single imaginary pair, with positivity checked below."""
    if not np.isfinite(c) or c <= 0:
        raise ValueError("expected a finite positive magnitude")

    # Base matrix: uniform diagonal + real off-diagonal coherences
    gamma = np.full((7, 7), c, dtype=complex)
    np.fill_diagonal(gamma, 1.0 / 7.0)

    # S = 1, E = 4
    S_IDX, E_IDX = 1, 4
    gamma[S_IDX, E_IDX] = 1j * c   # gamma_SE = +ic
    gamma[E_IDX, S_IDX] = -1j * c  # gamma_ES = -ic (Hermiticity)

    # Hermiticity and positive-semidefiniteness checks
    assert np.allclose(gamma, gamma.conj().T, atol=1e-12), "not Hermitian"
    eigs = np.linalg.eigvalsh(gamma)
    if eigs.min() < -1e-12:
        raise ValueError(f"negative eigenvalue {eigs.min():.6f}")

    p = float(np.real(np.trace(gamma @ gamma)))
    gap_se = float(np.abs(np.sin(np.angle(gamma[S_IDX, E_IDX]))))
    g_hat = np.imag(gamma)
    r_g = int(np.linalg.matrix_rank(g_hat, tol=1e-10))
    g_norm_sq = float(np.sum(g_hat ** 2))

    off_e = np.abs(gamma[E_IDX, np.arange(7) != E_IDX]) ** 2
    coh_e = float((gamma[E_IDX, E_IDX].real ** 2 + 2.0 * np.sum(off_e)) / p)

    # kappa = kappa_bootstrap + kappa_0 * Coh_E, with omega_0 = 1, kappa_0 = omega_0
    omega_0 = 1.0
    kappa = omega_0 / 7.0 + omega_0 * coh_e

    p_crit = 2.0 / 7.0
    print(f"min_eig = {eigs.min():.6f}")
    print(f"P = {p:.4f}, P_crit = {p_crit:.4f}, margin = {p - p_crit:.4f}")
    print(f"Gap(S,E) = {gap_se:.4f}")
    print(f"Gap operator rank r_G = {r_g}")
    print(f"||G_hat||_F^2 = {g_norm_sq:.6f}")
    print(f"Coh_E = {coh_e:.4f}")
    print(f"kappa = {kappa:.4f}")

    # Reference matrix with real entries
    gamma_normal = np.full((7, 7), c, dtype=complex)
    np.fill_diagonal(gamma_normal, 1.0 / 7.0)
    g_norm_sq_normal = float(np.sum(np.imag(gamma_normal) ** 2))
    print(f"\nComparison: ||G_hat||_F^2 normal = {g_norm_sq_normal:.6f}, imaginary = {g_norm_sq:.6f}")

    return gamma, g_hat


if __name__ == "__main__":
    imaginary_pair_model(0.06)
    # Expected: min_eig = 0.016233, P = 0.2941, margin = 0.0083,
    #           Gap(S,E) = 1.0000, r_G = 2, ||G_hat||_F^2 = 0.007200, Coh_E = 0.2163
```

---

## 5. Dynamical System with Rational/Irrational Frequencies {#динамическая-система}

*Question this model answers:* **how does Gap evolve over time when there are no losses — only pure coherent dynamics?**

The four previous models were *static* — we specified $\Gamma$ and computed its properties. Model 5 is the first *dynamical* one: we turn on a Hamiltonian and the matrix $\Gamma$ begins to evolve. This is like an ideal pendulum: perpetual motion without friction, without dissipation, without energy replenishment. Pure coherent dynamics.

### 5.1 Definition [D]

Consider [coherent evolution](/docs/core/dynamics/evolution) with a diagonal Hamiltonian:

$$
\Gamma(\tau) = U(\tau)\,\Gamma_0\,U(\tau)^\dagger, \quad U(\tau) = e^{-iH\tau}
$$

where $H = \mathrm{diag}(\omega_1, \omega_2, \ldots, \omega_7)$. The coherence matrix elements evolve as:

$$
\gamma_{kl}(\tau) = \gamma_{kl}(0) \cdot e^{-i(\omega_k - \omega_l)\tau}
$$

Phases of coherences:

$$
\theta_{kl}(\tau) = \theta_{kl}(0) - (\omega_k - \omega_l)\tau
$$

Gap evolves as:

$$
\mathrm{Gap}(k,l;\tau) = |\sin(\theta_{kl}(0) - \Omega_{kl}\tau)|, \quad \Omega_{kl} := \omega_k - \omega_l
$$

#### Independent frequencies

Only nonzero coherences have phases. The 21 pair frequencies satisfy $\Omega_{ij}+\Omega_{jk}=\Omega_{ik}$. At most six are rationally independent.

### 5.2 Return of a phase pattern

[T] If every active frequency is an integer multiple of $\omega_0>0$, all phases return modulo $2\pi$ after $2\pi/\omega_0$. The absolute sine already repeats after $\pi/\omega_0$. Two nonzero active frequencies with irrational ratio preclude any common positive period. Such a period would make both products with the period integer multiples of $\pi$.

### 5.3 The continuous time average

[T] Each individual pair with $\gamma_{kl}(0)\ne0$ and $\Omega_{kl}\ne0$ traverses its own cycle. Remove complete cycles from a long interval. The bounded remainder contributes a vanishing fraction, so

$$
\lim_{T\to\infty}\frac1T\int_0^T|\sin(\theta_{kl}(0)-\Omega_{kl}t)|\,dt
=\frac1\pi\int_0^\pi\sin u\,du=\frac2\pi.
$$

A zero frequency leaves a constant reading. Sampling once per cycle can also give a constant reading. The time average does not require irrational ratios.

### 5.4 Exact recurrence and memory

[T] Both frequency choices evolve by the same finite-dimensional rule $\Gamma(t+h)=U(h)\Gamma(t)U(h)^\dagger$. Even one periodic pair can hide a predictive distinction. Initial phases $\pi/4$ and $3\pi/4$ give equal Gap now, but give 0 and 1 after a phase shift of $-\pi/4$. Test [which readings suffice](./non-markovian#два-взгляда-на-время) separately from recurrence.

### 5.5 Two independent frequencies

[D] Set $\phi=(1+\sqrt5)/2$ and $H=\operatorname{diag}(0,1,\phi,\phi^2,2\phi,\phi+2,2)$. Since $\phi^2=\phi+1$, every frequency is an integer combination of $1$ and $\phi$. With all coherences present, these two occur and the phase pattern has no common period.

### 5.6 Python Implementation

```python
import numpy as np


def dynamic_system(
    rational: bool = True,
    tau_max: float = 200.0,
    dt: float = 0.05,
) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Model 5: Pure unitary evolution with rational or irrational frequencies."""
    phi = (1.0 + np.sqrt(5.0)) / 2.0
    if rational:
        omega = np.array([0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0])
        label = "rational"
    else:
        # All 7 eigenvalues distinct (phi^2 = phi + 1 != phi + 2)
        omega = np.array([0.0, 1.0, phi, phi**2, 2.0 * phi, phi + 2.0, 2.0])
        label = "irrational"

    # Initial state: pure with Fibonacci phases (Model 3)
    fib_mod7 = np.array([1, 1, 2, 3, 5, 1, 6])
    psi_0 = np.exp(1j * 2.0 * np.pi * fib_mod7 / 7.0) / np.sqrt(7.0)
    gamma_0 = np.outer(psi_0, psi_0.conj())

    tau_vals = np.arange(0.0, tau_max, dt)
    gap_history = np.empty((len(tau_vals), 2), dtype=float)
    p_history = np.empty(len(tau_vals), dtype=float)

    for idx, tau in enumerate(tau_vals):
        u = np.exp(-1j * omega * tau)
        gamma_t = (u[:, None] * gamma_0) * u.conj()[None, :]

        p_history[idx] = float(np.real(np.trace(gamma_t @ gamma_t)))
        gap_history[idx, 0] = float(np.abs(np.sin(np.angle(gamma_t[0, 1]))))  # Gap(A, S)
        gap_history[idx, 1] = float(np.abs(np.sin(np.angle(gamma_t[1, 4]))))  # Gap(S, E)

    print(f"Regime: {label}")
    print(f"Mean Gap(A,S) = {gap_history[:, 0].mean():.4f}")
    print(f"Mean Gap(S,E) = {gap_history[:, 1].mean():.4f}")
    print(f"Theoretical limit (2/pi) = {2.0 / np.pi:.4f}")
    print(f"P = const = {p_history[0]:.4f} (std = {p_history.std():.2e})")

    if rational:
        idx_period = int(round(2.0 * np.pi / dt))
        if idx_period < len(gap_history):
            diff = float(np.max(np.abs(gap_history[idx_period] - gap_history[0])))
            print(f"Deviation after period T=2*pi: {diff:.2e}")
    else:
        rounded = np.round(gap_history * 1e4).astype(int)
        unique_gaps = len({(int(a), int(b)) for a, b in rounded})
        print(f"Unique Gap configurations: {unique_gaps}/{len(gap_history)}")

    return tau_vals, gap_history, p_history


if __name__ == "__main__":
    print("=" * 50)
    dynamic_system(rational=True)
    print("=" * 50)
    dynamic_system(rational=False)
```

---

## Comparison Table {#сравнительная-таблица}

| Preparation | $P$ | Phase Gap | $\mathrm{Coh}_E$ |
|---|---|---|---|
| $I/7$ | $1/7$ | Undefined on zero entries | $1/7$ |
| Pure uniform | $1$ | $0$ | $13/49$ |
| Fibonacci phases | $1$ | Varies by pair | $13/49$ |
| One imaginary pair | $1/7+42c^2$ | Mean $1/21$ | $(1/49+12c^2)/P$ |
| Diagonal Hamiltonian | Constant | Mean in time $2/\pi$ per rotating pair | Constant |

The [four tests](./definitions) include $R\ge1/3$, so neither pure state passes. A diagonal unitary preserves the purity of the supplied preparation, whatever its initial value.

---

## Can the thresholds be attained together? {#минимальное-сознание}

[T] With $R=1/(7P)$ the two thresholds $P=2/7$ and $R=1/3$ cannot both be equalities. At $P=2/7$ we have $R=1/2$, and at $R=1/3$ we have $P=3/7$. The four margins do not vary independently.

[T] All four tests can pass together with the seven-dimensional proxy. Take the [Fourier preparation](./introduction#что-такое-кибернетика-когерентности). It gives $P=5/14$, $R=2/5$, $\Phi=3/2$ and $D^{7D}=83/35$. The result concerns a preparation. Keeping it in that region under intervention requires a separate policy.

Higher reflection requires a predictive self-model certificate. The [interiority hierarchy](/docs/consciousness/hierarchy/interiority-hierarchy) specifies the extra test.

---

## Numerical checks {#численные-эксперименты}

[Pr] Check eigenvalues before interpreting each preparation. For the fourth model compare $c=0.06$ with $c=0.08$, which must fail positivity. For the fifth, compare continuous averages with two sampling intervals, one matched to a pair period and another shifted away from it. Report the time horizon and residual in purity.

---

## Open Models: What Remains to Be Solved {#открытые-модели}

These extensions isolate additional model choices.

### 1. Nonlinear self-modelling

Choose $\varphi(\Gamma)=(1-P)\Gamma+P I/7$ and evolve $\dot\Gamma=\varphi(\Gamma)-\Gamma$. This nonlinear model is solvable. Its direction from $I/7$ stays fixed and $y=P-1/7$ satisfies $\dot y=-2y(y+1/7)$. Thus $y/(y+1/7)$ decays by a factor $e^{-2\tau/7}$. Use this identity to check a numerical integrator before adding further channels.

### 2. Model of Two Interacting Holons (priority: high)

Two holons $\Gamma_A \otimes \Gamma_B$ with tensor product state spaces ($N = 49$). How does the coherence of one affect the viability of the other? How is Gap transmitted? This is a model of *communication*, *learning*, *emotional contagion*.

### 3. Changing one population

[Pr] Decrease $\gamma_{EE}$ and compensate on another diagonal to preserve trace. Find the first loss of positivity. Since $|\gamma_{Ei}|^2\le\gamma_{EE}\gamma_{ii}$, any path reaching zero must suppress the off-diagonal entries in the E row too.

### 4. Periodic controls

[Pr] Replay the [same command schedule](./non-markovian#два-взгляда-на-время) from several hidden phases. Test whether the current reading predicts the next one.

### 5. Learning Model (priority: medium)

Gradual change of the *stationary* $\Gamma^*$ under the influence of external data. Connection to [learning bounds](/docs/applied/coherence-cybernetics/learning-bounds) (`T-109 [T]` Helstrom/Chernoff binary bounds through `T-113 [H]` unproved 7D minimality hypothesis) and optimal $n_{\text{opt}}$.

### 6. Meta-Holon Model (priority: low, high complexity)

A composite system $N = 7^2 = 49$ with hierarchical structure. The first step toward Theorem 9.1 (`CC-5 [T]` under weak coupling and positive margins). Computational complexity — $O(49^3) \approx 10^5$ — is still manageable, but analytic solutions are unlikely.

---

:::warning Computational complexity
For $k$ factors the joint matrix has $N^2=49^k$ entries. One conventional dense multiplication costs $O(N^3)=O(343^k)$. Computing purity from the entries takes $O(N^2)$, while a full simulation also depends on the number of steps, channels and the evaluation of the feedback law.
:::

---

## From a state to a prediction {#итого}

The first four examples fix a preparation. The fifth specifies an evolution. A further choice is what to observe and when. A period in the underlying motion may show up as a constant on a synchronised instrument.

### What We Learned {#что-мы-узнали-модели}

A phase estimate requires a nonzero entry. Equal magnitudes can hide different responses to a chosen target, and equal phase Gaps can hide different future readings. [Measurement protocol](./measurement-protocol)

:::tip Bridge to the Next Chapter
The five model systems are the "coordinate axes" of state space. In the [next chapter](./lagrangian) we examine the **effective Lagrangian formalism** of Gap theory (`T-75 [✗]` withdraws any universal derivation of a fixed six-term Keldysh action, framing it instead as a structured model ansatz `[D]`/`[H]`) and explore how symmetry-breaking potentials model opacity patterns.
:::

---

## References

- [Gap operator](/docs/core/dynamics/gap-operator) — definition and properties of $\hat{\mathcal{G}}$
- [Gap dynamics](/docs/core/dynamics/gap-dynamics) — bifurcations, non-Markovian dynamics
- [Viability](/docs/core/dynamics/viability) — $P_{\text{crit}} = 2/7$ (`T-5 [D]`) and survival conditions
- [Coherence matrix](/docs/core/dynamics/coherence-matrix) — the basic object $\Gamma$
- [Fano channel](/docs/proofs/gap/fano-channel) — proofs of coherence contraction (`T-2 [T]`)
- [Fano selection rules](/docs/physics/gauge-symmetry/fano-selection-rules) — geometry of the Fano plane
- [CC definitions](/docs/applied/coherence-cybernetics/definitions) — $\mathrm{Coh}_E$, consciousness measures
- [CC axiomatics](/docs/applied/coherence-cybernetics/axiomatics) — $\kappa(\Gamma) = \kappa_{\text{bootstrap}} + \kappa_0 \cdot \mathrm{Coh}_E$
- [Learning bounds](/docs/applied/coherence-cybernetics/learning-bounds) — `T-109 [T]` through `T-113 [H]`
- [Interiority hierarchy](/docs/consciousness/hierarchy/interiority-hierarchy) — levels of interiority and capability certificates
- [Implementation](./implementation) — computational code for models
- [Exercises](./exercises) — problems on model systems
- [Measurement methodology](./measurement) — from model to experiment


---

**Related documents:**
- [Model theory](/docs/applied/coherence-cybernetics/model-theory)
- [Definitions](/docs/applied/coherence-cybernetics/definitions)
- [Diagnostics](/docs/applied/coherence-cybernetics/diagnostics)
- [Applications](/docs/applied/coherence-cybernetics/applications)
