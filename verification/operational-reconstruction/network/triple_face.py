"""A finite obstruction to a single separately affine weak field.

All ordered pairs of uniform five-site preparations have zero minimum gain.
No nonzero balanced separately affine field (including a matrix of trials)
can keep its RMS trace ratio at or below 1/100 on all these pairs.
"""
from fractions import Fraction as Q
from itertools import combinations, combinations_with_replacement, product
from math import lcm

import numpy as np

from check_observed_noise import AXES, TRIPLES, require
from triple_pair_design import _NODE, _I, _J, _PAIR

COORDS = tuple(product(AXES, AXES, range(len(TRIPLES))))


def orbits(split):
    """S2 x S3 or S4, fixing all remaining sites individually."""
    require(split in (2, 4), 'unknown stabilizer')
    colours = (0, 0, 1, 1, 1, 2, 3) if split == 2 else (0, 0, 0, 0, 1, 2, 3)
    groups = {}
    for n, (i, j, b) in enumerate(COORDS):
        sites = TRIPLES[b]
        key = (colours[i], colours[j], i == j, i in sites, j in sites,
               tuple(sorted(colours[k] for k in sites)))
        groups.setdefault(key, []).append(n)
    return list(groups.values())


def form(denominator=100, penalty=10**6):
    """Quadratic form for denominator² times energy minus squared norm.

    Coordinate (i,j,B) is the B entry of the field at corner (i,j).
    y is 25 times the field value, and each raw response is scaled by 30.
    """
    p = np.array([[int(i in s) for i in AXES] for s in combinations(AXES, 5)],
                 dtype=object)
    h = p.T @ p
    # A triple intersects every five-set. Active rows have mass 2 or 3.
    response = ((p[:, _I]*p[:, _J])[:, :, None] * _PAIR *
                (6 // (p @ _NODE)[:, None, :]))
    rows = (p[:, None, :, None]*response[:, :, None, :]).reshape(-1, 245)
    gram = (rows.T @ rows).reshape(7, 35, 7, 35)
    nodes = _NODE.T @ _NODE
    # The unscaled counts below are bounded by 2*15*15*21*6² and
    # 15² respectively. Use arbitrary precision for all rescaling.
    gram, h = gram.astype(np.int64), h.astype(np.int64)
    i, j, b = np.asarray(COORDS).T
    k, l, c = i[:, None], j[:, None], b[:, None]
    w = gram[i, b, k, c]*h[j, l] + gram[j, b, l, c]*h[i, k]
    y = (b == c)*h[i, k]*h[j, l]
    z = (i == k)*(j == l)*nodes[b, c]
    return denominator**2 * (w.astype(object) + penalty*z.astype(object)) - 1800*y


def compress(matrix, groups):
    """Sum over both orbits without assuming invariance of a representative."""
    order = np.concatenate(groups)
    starts = np.cumsum([0] + [len(g) for g in groups[:-1]])
    rows = np.add.reduceat(matrix[order], starts, axis=0)
    return np.add.reduceat(rows[:, order], starts, axis=1)


def positive(matrix, scale=10**4):
    """Strict positivity by Schur elimination with a lower matrix at every step."""
    require(matrix.dtype == object and np.array_equal(matrix, matrix.T), 'matrix')
    require(type(scale) is int and scale > 0, 'scale')
    a = matrix * scale
    least = None
    while len(a):
        pivot = a[0, 0]
        require(type(pivot) is int and pivot > 0, ('nonpositive pivot', len(a), pivot))
        least = pivot if least is None else min(least, pivot)
        # D - floor(vv'/p) exceeds the Schur complement by < 1 per
        # entry. Deduct the remaining dimension on the diagonal.
        a = a[1:, 1:] - (a[0, 1:]*a[1:, 0, None]) // pivot
        a.flat[::len(a)+1] -= len(a)
    return least


def ordered():
    """Hold one shot uniform. Evaluate the other at the 28 midpoints
    of an ordered simplex, in the basis of values at its seven vertices.
    """
    vertices = [[Q(int(k <= i), i+1) for k in AXES] for i in AXES]
    rows = {}
    denominator = 21
    for i, j in combinations_with_replacement(AXES, 2):
        p = np.array([(a+b)/2 for a, b in zip(vertices[i], vertices[j], strict=True)])
        mass = p @ _NODE
        a = _PAIR * (p[_I]*p[_J])[:, None] / np.where(mass, mass, 1)
        denominator = lcm(denominator, *(v.denominator for v in a.flat))
        rows[i, j] = a
    uniform = _PAIR.astype(object) * (denominator // 21)
    base = 1250**2 * (uniform.T @ uniform) - 2*denominator**2*np.eye(35, dtype=object)
    node = _NODE.astype(object)
    penalty = (1250 * denominator)**2 * (node.T @ node)
    g = np.kron(np.eye(7, dtype=object), penalty).reshape(7, 35, 7, 35)
    for (i, j), row in rows.items():
        scaled = row*denominator
        require(all(v.denominator == 1 for v in scaled.flat), 'nonintegral entry')
        a = np.array([[v.numerator for v in line] for line in scaled], dtype=object)
        block = base + 1250**2 * (a.T @ a)
        for u, v in product((i, j), repeat=2):
            g[u, :, v, :] += block
    return denominator, positive(g.reshape(245, 245), scale=1)


def check():
    matrix = form()
    return [(len(g), positive(compress(matrix, g)))
            for g in map(orbits, (2, 4))]


if __name__ == '__main__':
    print(check())
    print('ordered', ordered())
