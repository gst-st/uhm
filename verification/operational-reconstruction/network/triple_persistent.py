"""Which weight differences stay invisible along an entire preparation line?

Rows p and q may be supplied as positive rational counts. Write m_B(x)
for triple mass, R_B=m_B(p)/m_B(q), w_B=z_B/m_B(q) and V=ker P for
pair incidence P. At x=a*p+b*q the invisible directions satisfy
P(w/(a*R+b))=0. Normalizing x and the nonzero observed row factors do
not affect the kernel. Pair cancellation implies node balance of z.

At k distinct positions on a nonconstant line, divide w by the product
of the k denominators. The resulting v must satisfy R^j v in V for
0 <= j < k. Indeed the k products omitting one factor form a basis of
binary forms of degree k-1, by evaluation at each factor's projective
root. Thus nullity depends only on k. These spaces K_k descend with
K_{k+1} = {v in K_k : R v in K_k}, so any plateau lasts forever.
Five positions suffice since a pair row involves at most five distinct
ratios. Vandermonde inversion separates each ratio class in that row.
The persistent space consists precisely of w in V separately on each
ratio class, rescaled by m_B(q) to return to z.

Fix a ratio h, and partition sites by the values r_i=p_i-h*q_i. Only
triples of total r zero are allowed. Any pair fixes the value r of
its third site, so the multisets of three r values decouple. A value
used m times in a group of n sites supplies the local kernel of subset
incidence m -> m-1. Holding other sites fixed imposes just that local
condition in each factor. In bases extending the local kernels only
products of kernel vectors survive. The finite check below proves their
dimensions and spanning sets for all possible n,m. Their products are
exactly alternating transversals of three disjoint pairs with equal r
at the two ends of each pair and zero sum of the three chosen values.
"""
from collections import Counter
from fractions import Fraction
from itertools import combinations
from math import comb, gcd, lcm, prod
from numbers import Rational
from typing import NamedTuple

from check_observed_noise import AXES, PAIRS, TRIPLES, require
from triple_noise_contracts import matchings


def _rank(rows):
    """Incremental exact integer elimination, keeping rows primitive."""
    pivots = {}
    for row in rows:
        while any(row):
            k = next(i for i, x in enumerate(row) if x)
            if k not in pivots:
                divisor = gcd(*row)
                pivots[k] = tuple(x // divisor for x in row)
                break
            pivot = pivots[k]
            row = tuple(pivot[k]*x - row[k]*y for x, y in zip(row, pivot, strict=True))
    return len(pivots)


def _alternating(blocks, matching):
    """One sign per transversal, zero outside its support."""
    return tuple(prod(int(i in block)-int(j in block) for i, j in matching)
                 for block in blocks)


def _dimension(n, m):
    return max(0, comb(n, m)-comb(n, m-1))


def check_local_kernels():
    """Check both inclusions in the local span claim by rank and cancellation."""
    for n in range(1, 8):
        for m in range(1, min(3, n)+1):
            blocks = tuple(combinations(range(n), m))
            rows = [tuple(int(set(face) <= set(block)) for block in blocks)
                    for face in combinations(range(n), m-1)]
            vectors = [_alternating(blocks, pairs)
                       for sites in combinations(range(n), 2*m) for pairs in matchings(sites)]
            require(all(sum(x*y for x, y in zip(row, v, strict=True)) == 0
                        for row in rows for v in vectors), ('local cancellation', n, m))
            require(len(blocks)-_rank(rows) == _dimension(n, m) == _rank(vectors),
                    ('local dimension', n, m))


def _counts(row):
    row = tuple(row)
    require(len(row) == 7 and all(isinstance(x, Rational) and x > 0 for x in row),
            'expected seven positive rational weights')
    scale = lcm(*(int(x.denominator) for x in row))
    counts = tuple(int(x.numerator)*(scale // int(x.denominator)) for x in row)
    divisor = gcd(*counts)
    return tuple(x // divisor for x in counts)


def _masses(row):
    return tuple(sum(row[i] for i in block) for block in TRIPLES)


def _profile(p, q):
    """Compute persistent dimension from the independent local factors."""
    total = 0
    for h in set(map(Fraction, _masses(p), _masses(q))):
        r = tuple(x-h*y for x, y in zip(p, q, strict=True))
        sizes = Counter(r)
        patterns = {tuple(sorted(r[i] for i in block)) for block in TRIPLES}
        for pattern in patterns:
            if sum(pattern) == 0:
                total += prod(_dimension(sizes[x], m) for x, m in Counter(pattern).items())
    return total


def _witnesses(p, q):
    """Construct persistent z directly from the six endpoint differences."""
    masses = _masses(q)
    for sites in combinations(AXES, 6):
        a, b = sum(p[i] for i in sites), sum(q[i] for i in sites)
        for pairs in matchings(sites):
            if all(b*(p[i]-p[j]) == a*(q[i]-q[j]) for i, j in pairs):
                v = _alternating(TRIPLES, pairs)
                yield pairs, tuple(x*m for x, m in zip(v, masses, strict=True))


def _responses(x):
    """Clear denominators separately in each original observed pair row."""
    masses = _masses(x)
    for i, j in PAIRS:
        indices = [k for k, block in enumerate(TRIPLES) if i in block and j in block]
        scale = lcm(*(masses[k] for k in indices))
        row = [0]*len(TRIPLES)
        for k in indices:
            row[k] = x[i]*x[j]*(scale // masses[k])
        yield tuple(row)


class LineCertificate(NamedTuple):
    matchings: tuple
    witnesses: tuple
    nullities: tuple


def classify(p, q):
    """Check the span and return kernel dimensions for one to five positions.

    Each witness uses the original triple order. On a constant line all
    sampled rows coincide and the reported nullity stays at fourteen.
    """
    p, q = _counts(p), _counts(q)
    found = tuple(_witnesses(p, q))
    vectors = tuple(v for _, v in found)
    rows = [tuple(int(i in block) for block in TRIPLES) for i in AXES]
    nullities = []
    for a, b in ((1, 0), (0, 1), (1, 1), (2, 1), (1, 2)):
        rows.extend(_responses(tuple(a*x+b*y for x, y in zip(p, q, strict=True))))
        nullities.append(len(TRIPLES)-_rank(rows))
    require(all(any(v) and all(sum(x*y for x, y in zip(row, v, strict=True)) == 0
                               for row in rows) for v in vectors), 'invalid persistent witness')
    require(_profile(p, q) == _rank(vectors) == nullities[-1], 'persistent dimension mismatch')
    return LineCertificate(tuple(pairs for pairs, _ in found), vectors, tuple(nullities))


if __name__ == '__main__':
    check_local_kernels()
    q = tuple(range(1, 8))
    for a in (28, 34, 52, 322):
        result = classify(tuple(a+3*i*i for i in q), q)
        print('a =', a, 'nullities', result.nullities, 'zero-based matchings', result.matchings)
