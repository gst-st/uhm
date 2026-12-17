"""Exact gain certificates and outcome-free design of two triple probes.

The squared gain uses mean energy in 21 raw off-diagonal entries at unit
rate, divided by energy in the 35 weights, restricted to the 28-dimensional
node kernel. NumPy proposes winners and weak directions. All comparison
certificates are checked over the integers. SciPy is needed only to repeat
the optional continuous search, whose global optimality is not claimed.
"""
import argparse
from fractions import Fraction
from itertools import permutations
import json
from math import factorial, lcm
from operator import index

import numpy as np

from check_observed_noise import AXES, PAIRS, TRIPLES, require

SPECTRUM = tuple(i + 1 for i in AXES)
PUBLISHED = (1, 3, 2, 6, 4, 7, 5)
# Published candidate, in permille. The optional search proposes new inputs
# independently of these values. All its output also has to pass certification.
PROPOSAL = ((11, 25, 61, 106, 114, 146, 537), (107, 83, 63, 312, 201, 92, 142))
_NODE = np.array([[int(i in b) for b in TRIPLES] for i in AXES])
_PAIR = np.array([[int(i in b and j in b) for b in TRIPLES] for i, j in PAIRS])
_I, _J = np.array(PAIRS).T
_BASIS = np.linalg.qr(_NODE.T, mode='complete')[0][:, len(AXES):]


def kernel():
    """An orthonormal basis of the node kernel for numerical proposals."""
    return _BASIS.copy()


def operator(p):
    """Map weight differences to measured K_ij differences for i < j."""
    p = np.asarray(p, dtype=float)
    if p.shape != (len(AXES),) or not np.all(p > 0) or not np.isclose(
            p.sum(), 1.0, atol=1e-13, rtol=0):
        raise ValueError('expected seven positive probabilities summing to one')
    return (p[_I] * p[_J])[:, None] * (_PAIR / (p @ _NODE))


def gain(p, q):
    stacked = np.vstack((operator(p), operator(q))) @ _BASIS
    return float(np.linalg.svd(stacked, compute_uv=False)[-1] / np.sqrt(2))


def _normalize(counts):
    x = np.asarray(counts, dtype=float)
    return x / x.sum()


def _scaled(p, q):
    """Return D and D[A(p); A(q)], for a common positive integer D."""
    inputs = [tuple(map(index, x)) for x in (p, q)]
    for x in inputs:
        require(len(x) == len(AXES) and min(x) > 0, ('positive counts required', x))
    den = [[sum(x) * sum(x[i] for i in b) for b in TRIPLES] for x in inputs]
    scale = lcm(*den[0], *den[1])
    # Object arrays and Python ints avoid fixed-width overflow.
    rows = [[x[i] * x[j] * (scale // d) if i in b and j in b else 0
             for d, b in zip(row, TRIPLES)]
            for x, row in zip(inputs, den) for i, j in PAIRS]
    return scale, np.array(rows, dtype=object)


# N Nᵀ = 10 I + 5 J, and every block has three sites. C = 10 I - NᵀN + J
# annihilates the row space of N and is 10 I on ker N. Check this without
# depending on the rank decisions or rounding of the numerical QR.
_N = _NODE.astype(object)
_C = 10 * np.eye(len(TRIPLES), dtype=object) - _N.T @ _N + 1


def _positive_definite(a):
    """Sylvester criterion by symmetric fraction-free elimination."""
    prev = 1
    for i in range(len(a)):
        pivot = a[i, i]  # determinant of leading (i+1)-square block
        if pivot <= 0:
            return False
        for j in range(i + 1, len(a)):
            for k in range(i + 1, j + 1):
                value = pivot * a[j, k] - a[j, i] * a[k, i]
                a[j, k], remainder = divmod(value, prev)
                require(remainder == 0, ('non-exact Bareiss step', i, j, k))
        prev = pivot
    return True


def _above(scale, matrix, bound):
    # On ker N the tested quadratic form is
    # 100 * (||D A z||² * denominator² - 2 ||z||² * D² * numerator²).
    # The penalty fills the other seven dimensions without coupling them.
    a = matrix @ _C
    gram = (bound.denominator**2 * (a.T @ a)
            - 2 * (scale * bound.numerator)**2 * (_C.T @ _C) + _N.T @ _N)
    return _positive_definite(gram)


def _below(scale, matrix, direction, bound):
    # Round only the proposed witness. Everything after that is exact.
    z = _C @ np.array([round(float(t) * 2**40) for t in direction], dtype=object)
    require((z @ z) > 0 and not np.any(_N @ z), 'invalid kernel direction')
    y = matrix @ z
    return (y @ y) * bound.denominator**2 < 2 * (z @ z) * (scale * bound.numerator)**2


def _weak(p, q):
    a = np.vstack((operator(_normalize(p)), operator(_normalize(q)))) @ _BASIS
    _, s, vt = np.linalg.svd(a, full_matrices=False)
    return float(s[-1] / np.sqrt(2)), _BASIS @ vt[-1]


def bounds(p, q, digits=12):
    """An exact open interval for the gain of two positive integer recipes."""
    scale, a = _scaled(p, q)
    value, direction = _weak(p, q)
    step = 10**digits
    t = int(value * step)
    low, high = Fraction(t, step), Fraction(t + 1, step)
    require(_above(scale, a, low), ('lower bound failed', p, q, low))
    require(_below(scale, a, direction, high), ('upper bound failed', p, q, high))
    return low, high


def _inverse(q):
    return tuple(q.index(i) + 1 for i in SPECTRUM)


def verify_permutations():
    """Reduce by relabelling axes and swapping the two inputs.

    With equal exposure and a common spectrum, simultaneous relabelling
    fixes p in increasing order. Swapping probes then inverts q. Enumerate
    every relative permutation and deduplicate only these inverse pairs.
    """
    require(np.array_equal(_N @ _N.T, 10 * np.eye(len(AXES), dtype=object) + 5),
            'unexpected incidence Gram matrix')
    require(not np.any(_N @ _C), 'bad projection')
    p = SPECTRUM
    orbits = [q for q in permutations(p) if q <= _inverse(q)]
    require(sum(1 + (q != _inverse(q)) for q in orbits) == factorial(len(p)),
            'incomplete permutation orbit coverage')
    ranked = sorted(((_weak(p, q), q) for q in orbits), key=lambda item: -item[0][0])
    best, runner = ranked[0][1], ranked[1][1]
    top_low, _ = bounds(p, best)
    _, next_high = bounds(p, runner)
    require(top_low > next_high, 'no certified separation')
    for (_, direction), q in ranked[1:]:
        scale, a = _scaled(p, q)
        require(_below(scale, a, direction, next_high), ('unseparated candidate', q))
    return {'optimal': best, 'inverse': _inverse(best),
            'orbits': len(orbits), 'other_upper': str(next_high)}


def best_permutation():
    """One canonical maximizer as a tuple of seven positive counts."""
    return verify_permutations()['optimal']
# The optimizer only sees the forward map and normalization. There are no
# observed populations, cover weights or noisy responses among its arguments.
_ENDS = np.array([[int(i in edge) for i in AXES] for edge in PAIRS])


def _inputs(logits):
    x = np.exp(logits.reshape(2, len(AXES)))
    return x / x.sum(axis=1, keepdims=True)


def _gains_and_gradients(logits):
    """Singular gains and a directional model for the epigraph search.

    For a nonzero entry, d log A[ij,b] / d logit[h] equals
    [h in ij] - p[h] - [h in b] p[h] / mass[b]. Each simple singular
    value has derivative u^T(dA)v. At ties the chosen singular frame is
    just a search heuristic. The final inequalities use no derivatives.
    """
    x = _inputs(logits)
    mass = x @ _NODE
    a = np.stack([operator(row) for row in x])
    stacked = a.reshape(-1, len(TRIPLES)) @ _BASIS
    u, s, vt = np.linalg.svd(stacked, full_matrices=False)
    u = u.reshape(2, len(PAIRS), -1)
    v = _BASIS @ vt.T
    row = (u * (a @ v)).transpose(0, 2, 1)
    column = (u.transpose(0, 2, 1) @ a) * v.T
    grad = row @ _ENDS - x[:, None, :] * (
        row.sum(axis=2, keepdims=True) + (column / mass[:, None, :]) @ _NODE.T)
    return s / np.sqrt(2), grad.transpose(1, 0, 2).reshape(len(s), -1) / np.sqrt(2)


def _moves(recipe):
    """Original input plus all positive recipes one count transfer away."""
    yield recipe
    for i, j in permutations(AXES, 2):
        if recipe[i] > 1:
            row = list(recipe)
            row[i] -= 1
            row[j] += 1
            yield tuple(row)


def _neighbors(pair):
    for p in _moves(pair[0]):
        for q in _moves(pair[1]):
            if (p, q) != pair:
                yield p, q


def _refine(inputs, units):
    """Largest-remainder rounding, then explore simultaneous transfers."""
    recipe = np.floor(inputs * units).astype(int)
    for old, row in zip(inputs, recipe):
        row[np.argsort(row - units * old)[:units - row.sum()]] += 1
    require(np.all(recipe > 0), 'resolution too coarse for the proposed pair')
    current = tuple(tuple(map(int, row)) for row in recipe)
    score = gain(*map(_normalize, current))
    while True:
        best, candidate = max((gain(*map(_normalize, pair)), pair)
                              for pair in _neighbors(current))
        if best <= score:
            return current
        score, current = best, candidate


def verify_neighbors(pair):
    """Strict optimum among simultaneous single transfers on the two inputs."""
    low, _ = bounds(*pair)
    candidates = [(p, q, *_weak(p, q)) for p, q in _neighbors(pair)]
    count = (1 + (len(AXES)-1) * sum(i > 1 for i in pair[0])) * (
        1 + (len(AXES)-1) * sum(i > 1 for i in pair[1])) - 1
    require(count == len(candidates) == len(set(_neighbors(pair))),
            'incomplete unit-transfer neighborhood')
    upper = Fraction(int(max(t[2] for t in candidates) * 10**12) + 1, 10**12)
    require(low > upper, 'not a certified local maximum')
    for p, q, _, direction in candidates:
        require(_below(*_scaled(p, q), direction, upper), ('unseparated neighbor', p, q))
    return {'neighbors': count, 'neighbor_upper': str(upper)}


def search(q, units=1000):
    """Explore the positive simplex starting from the fixed-spectrum winner."""
    from scipy.optimize import minimize

    p0 = np.array([_normalize(SPECTRUM), _normalize(q)])
    start = np.log(p0.ravel())
    start -= start.mean()
    # An additive shift of logits is immaterial. This box includes every
    # positive recipe with the requested resolution, plus a neighbourhood.
    limit = np.log(units)
    scale = 1000.0  # express the singular values in thousandths for SLSQP

    def constraints(y):
        return scale * _gains_and_gradients(y[:-1])[0] - y[-1]

    def derivative(y):
        grad = _gains_and_gradients(y[:-1])[1]
        return np.column_stack((scale * grad, -np.ones(len(grad))))

    objective = np.r_[np.zeros_like(start), -1.]
    result = minimize(lambda y: -y[-1], np.r_[start, gain(*p0) * scale],
                      jac=lambda y: objective, method='SLSQP',
                      bounds=[(-limit, limit)] * len(start) + [(0, None)],
                      constraints=[dict(type='ineq', fun=constraints, jac=derivative)],
                      options=dict(maxiter=300, ftol=1e-10))
    require(result.success, result.message)
    inputs = _inputs(result.x[:-1])
    inputs = inputs[:, np.argsort(inputs[0])]
    return _refine(inputs, units)


def report(pair):
    low, high = bounds(*pair)
    return {'counts': pair, 'lower': str(low), 'upper': str(high),
            'gain': gain(*map(_normalize, pair))}


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--search', action='store_true',
                        help='repeat exploratory SLSQP and certify its rounded candidate')
    args = parser.parse_args()
    fixed = verify_permutations()
    results = {'fixed_spectrum': fixed, 'published': report((SPECTRUM, PUBLISHED)),
               'winner': report((SPECTRUM, fixed['optimal'])),
               'proposal': report(PROPOSAL), 'local_check': verify_neighbors(PROPOSAL)}
    if args.search:
        results['search_candidate'] = report(search(fixed['optimal']))
    print(json.dumps(results, indent=2))
