#!/usr/bin/env python3
"""Numerical witnesses for the revised hierarchy/dynamics kernel.

Scope: finite-dimensional readout/certification examples, local polynomial
normal forms, and explicitly specified reduced dynamics. These checks validate
conditional identities and counterexamples. They establish no phenomenal,
clinical, biological, agency, or universal cognitive-depth conclusion.

Run: python3 website/scripts/check_hierarchy_kernel.py
Requires NumPy, as does the companion core numerical audit.
"""
import math
from itertools import combinations, product
import numpy as np

checks = 0

def check(name, actual, expected=None, atol=1e-9):
    global checks
    if expected is None:
        assert bool(actual), name
    else:
        assert np.allclose(actual, expected, atol=atol, rtol=1e-9), (
            name, actual, expected)
    checks += 1


def check_swallowtail_and_sextic():
    # An A4 stationary equation is quartic. Four simple roots alternate
    # maxima/minima; even this maximal root count gives only two minima.
    roots = np.array([-2., -1., 1., 2.])
    derivative = np.poly(roots)
    slopes = np.polyval(np.polyder(derivative), roots)
    check('A4 permitted quartic has no cubic term', derivative[1], 0)
    check('A4 stationary points alternate', slopes, [-12, 6, -6, 12])
    check('A4 maximum four simple roots yield only two minima',
          np.count_nonzero(slopes > 0) == 2)
    # Direct minimisation and scale ratios independently check the tuned model.
    v = 2.
    ts = np.array([-.01, -.0001])
    ms = (-ts / v) ** .25
    check('sextic stationary equation', ts * ms + v * ms ** 5, 0)
    values = ts * ms ** 2 / 2 + v * ms ** 6 / 6
    check('sextic minimum value', values, -(-ts) ** 1.5 / (3 * math.sqrt(v)))
    check('tuned sextic beta', np.log(ms[1] / ms[0]) / np.log(ts[1] / ts[0]), .25)
    hs = np.array([.01, .0001])
    critical_ms = (hs / v) ** .2
    check('sextic critical isotherm', v * critical_ms ** 5, hs)
    check('sextic delta', np.log(hs[1] / hs[0]) /
          np.log(critical_ms[1] / critical_ms[0]), 5)
    # Both potentials are Z2-even; the positive quartic changes beta.
    quartic_ms = (-ts / v) ** .5
    check('even positive quartic beta differs from tricritical beta',
          np.log(quartic_ms[1] / quartic_ms[0]) / np.log(ts[1] / ts[0]), .5)


def check_passage_and_memory():
    a, b, y0, yf = .7, .3, .001, .8
    xs = np.geomspace(y0, yf, 200000)
    integrate = getattr(np, 'trapezoid', None) or np.trapz
    quadrature = integrate(1 / (a * xs + b * xs ** 2), xs)
    exact = math.log(yf * (a + b * y0) / (y0 * (a + b * yf))) / a
    check('Riccati passage by independent quadrature', quadrature, exact, 2e-8)
    tuned_quadrature = integrate(1 / (b * xs ** 2), xs)
    tuned_exact = (1 / y0 - 1 / yf) / b
    check('a=0 inverse passage law', tuned_quadrature, tuned_exact, 3e-6)
    # Exponential convolution kernel K=(gain/tau) exp(-t/tau).
    gain, tau = 1., 2.
    matrix = np.array([[0., -1.], [gain / tau, -1 / tau]])
    expected = (-1 + np.array([1, -1]) *
                np.sqrt(1 - 4 * gain * tau + 0j)) / (2 * tau)
    check('exponential-memory roots', np.sort_complex(np.linalg.eigvals(matrix)),
          np.sort_complex(expected))
    check('oscillatory memory regime', 4 * gain * tau > 1)


def check_sampled_memory():
    # Compare both conventions to direct sums over the same nonconstant input.
    gamma, omega = 1.5, .7
    x = np.array([1., 2., 0., -3., .25])
    for h in (1., .19, .003):
        q = math.exp(-omega * h)
        held, rectangle = [0.], [-h * gamma * omega * x[0]]
        for left, right in zip(x, x[1:]):
            held.append(q * held[-1] - gamma * (1 - q) * left)
            rectangle.append(q * rectangle[-1] - h * gamma * omega * right)
        # Integrate each constant interval using the primitive of the kernel.
        direct, sampled = [], []
        for n in range(x.size):
            weights = np.exp(-omega * h * np.arange(n, -1, -1))
            direct.append(-gamma * np.diff(weights) @ x[:n])
            sampled.append(-h * gamma * omega * weights @ x[:n+1])
        check(f'held-input memory at step {h}', held, direct)
        check(f'rectangle memory at step {h}', rectangle, sampled)


def check_constant_encoder():
    # Candidate witnesses at the L2 gate, including a blind replacement channel.
    rho = (np.eye(7) + np.ones((7, 7))) / 14
    check('constant state spectrum', np.linalg.eigvalsh(rho), [1/14]*6 + [4/7])
    purity = np.trace(rho @ rho)
    diagonal = np.diag(rho) @ np.diag(rho)
    interior = (2 * (rho[4] @ rho[4]) - rho[4, 4]**2) / purity
    reflection, integration = 1/(7*purity), (purity-diagonal)/diagonal
    diff = 1 + 6*interior
    check('constant state readings',
          [purity, diagonal, reflection, integration, interior, diff],
          [5/14, 1/7, 2/5, 3/2, 8/35, 83/35])
    check('constant state clears proxy gates', interior > 0 and purity > 2/7
          and reflection >= 1/3 and integration >= 1 and diff >= 2)
    a, b = (np.outer(x, x) for x in np.eye(7)[:2])
    check('perfectly distinct inputs', np.trace(a @ b), 0)
    check('sole surviving record is identical', np.trace(a)*rho, np.trace(b)*rho)

    # Same scores, different commands. Conjugate the actual states instead
    # of reading the answer off the permutations in the cybernetics table.
    basis = np.fft.ifft(np.eye(7), norm='ortho')
    projectors = [np.outer(x, x.conj()) for x in basis.T]
    family = np.array([(np.eye(7) + 7*p)/14 for p in projectors])
    check('constant preparation is the zero phase', family[0], rho)
    check('all seven share populations and coherence magnitudes', abs(family), rho)
    reads = [np.trace(projectors[0] @ f) for f in family[:2]]
    check('projective probe separates laws without disjoint outcomes', reads, [4/7, 1/14])
    safe = []
    for i, j in ((1, 2), (0, 2)):
        permuted = basis.copy()
        permuted[:, [i, j]] = basis[:, [j, i]]
        unitary = permuted @ basis.conj().T
        updated = unitary @ family @ unitary.conj().T
        check('commands preserve all displayed statistics', abs(updated), rho)
        safe.append([any(np.allclose(state, target) for target in family[:2])
                     for state in updated[:2]])
    check('no common safe command', safe == [[True, False], [False, True]])


def check_return_windows():
    # Enumerate observed words directly, independently of the distance bound.
    def feasible(mask, n, errors, target_modulus):
        replies = {}
        for start in range(4):
            clean = sum(mask[(start+k) % 4] << k for k in range(n))
            command = -(start+n) % target_modulus
            for count in range(min(errors, n)+1):
                for flips in combinations(range(n), count):
                    record = clean ^ sum(1 << k for k in flips)
                    if replies.setdefault(record, command) != command:
                        return False
        return True

    for mask in product((0, 1), repeat=4):
        for e in range(3):
            # Truncate only the numerical cross-check. The unbounded claim is
            # proved separately using identical rotations or the Lean theorem.
            first = next((n for n in range(4*e+4) if feasible(mask, n, e, 4)), None)
            expected = (None if mask[:2] == mask[2:] else
                        4*e + (2 if sum(mask) == 2 else 3))
            check(f'exact return for {mask}, e={e}', first == expected)
            if mask in ((0, 1, 0, 1), (1, 0, 1, 0)):
                first_even = next((n for n in range(2*e+2) if feasible(mask, n, e, 2)), None)
                check(f'even return for {mask}, e={e}', first_even == 2*e+1)


def check_uniform_phase():
    # Deterministic quadrature of a uniform ANGLE, not a uniform sine magnitude.
    theta = np.linspace(-np.pi, np.pi, 1000000, endpoint=False)
    gap = np.abs(np.sin(theta))
    check('uniform-angle Gap mean', gap.mean(), 2 / np.pi)
    check('uniform-angle Gap variance', gap.var(), .5 - 4 / np.pi ** 2)
    check('Gap cannot have uniform distribution mean',
          abs(gap.mean() - .5) > .1)


def check_operational_tower():
    # Commuting states in a declared common output space; Bures is computed
    # directly from diagonal spectra. This is a data-certificate witness only.
    targets = [np.array([.7, .3, 0, 0, 0, 0, 0]),
               np.array([.3, .7, 0, 0, 0, 0, 0])]
    def bures(p, q):
        return math.sqrt(max(0., 2 * (1 - np.sqrt(p * q).sum())))
    spread = bures(*targets)
    epsilon = spread / 3
    predictions = [p.copy() for p in targets]
    for order in range(1, 5):
        error = max(bures(p, q) for p, q in zip(predictions, targets))
        check(f'nonconstant exact order-{order} data certificate',
              error <= epsilon and spread > 2 * epsilon)
        # Chosen forgetting maps are identities on the common output space.
        check(f'chosen order-{order} compatibility',
              all(np.array_equal(p, q) for p, q in zip(predictions, targets)))
    # Any constant fit has maximum error >= spread/2 by triangle inequality;
    # the concrete midpoint also fails the chosen tolerance.
    midpoint = (targets[0] + targets[1]) / 2
    check('constant midpoint fails nontrivial-response certificate',
          max(bures(midpoint, q) for q in targets) > epsilon)
    # Powers of each map commute with themselves, but two independently chosen
    # models need not commute with the declared forgetting map.
    upper_output = targets[0][[1, 0, 2, 3, 4, 5, 6]]
    lower_output = targets[0]  # lower model and forgetting are identities
    check('inter-level compatibility is an additional predicate',
          not np.array_equal(upper_output, lower_output))


if __name__ == '__main__':
    check_swallowtail_and_sextic()
    check_passage_and_memory()
    check_sampled_memory()
    check_constant_encoder()
    check_return_windows()
    check_uniform_phase()
    check_operational_tower()
    print(f'Hierarchy kernel: {checks} scoped numerical checks passed.')
