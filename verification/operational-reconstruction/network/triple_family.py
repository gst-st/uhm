"""Uniform two-shot exclusions on products of endpoint simplices.

A rational residual R is paid only once along an entire nominal chord.
The actual trial field cancels in one observation per summand. The
determinant then bounds both measured outputs and cancels out of the
comparison. No choice of positions on the chord enters the search.
"""
from collections import Counter
from fractions import Fraction as Q
from itertools import combinations, product
from math import comb, factorial, gcd, isqrt, lcm, prod
from operator import index

import numpy as np

from check_observed_noise import AXES, TRIPLES, require
import triple_chord as chord
import triple_pair_design as design

# A strict lower bound from the integer pair, independently checked below.
TARGET = Q(4994368923149319267, 10**22)
_PAIR = design._PAIR.astype(object)
_EYE = np.eye(35, dtype=object)
_G = _PAIR.T @ _PAIR
# The nonzero squared singular values of pair incidence are 3, 8, 15.
# Only a proposal: the verifier checks the kernel equations afresh.
_PROJECT = (3*_EYE-_G) @ (8*_EYE-_G) @ (15*_EYE-_G)
_V = np.linalg.qr(design._PAIR.T, mode='complete')[0][:, 21:]


def _integer(row):
    return tuple(map(index, row))


def _validate(a, b):
    require(len(a) == len(b) == 7 and min(*a, *b) >= 0 and sum(a) == sum(b) > 0
            and all(sum(row[i] for i in t) > 0 for row in (a, b) for t in TRIPLES),
            'expected equally scaled nonnegative endpoints with positive triple masses')


def endpoints(first, second):
    """Give both count vectors a common integer denominator."""
    p, q = _integer(first), _integer(second)
    require(len(p) == len(q) == 7 and min(p+q) >= 0 and min(sum(p), sum(q)) > 0, 'invalid counts')
    n = lcm(sum(p), sum(q))
    pair = tuple(tuple(x*(n//sum(row)) for x in row) for row in (p, q))
    _validate(*pair)
    return pair


def _proposal(a, b, penalty):
    rows = np.array((a, b), dtype=float)/sum(a)
    da, db = (rows @ design._NODE)[:, :, None]*_V
    m = np.hstack((da, -db))
    if penalty is not None:
        p = np.linspace(*rows, 9)
        ops = ((p[:, design._I]*p[:, design._J])[:, :, None]
               * design._PAIR/(p @ design._NODE)[:, None, :])
        m = np.vstack(((ops @ m).reshape(-1, m.shape[-1]), penalty*m))
    vecs = np.linalg.svd(m, full_matrices=False)[2][-1].reshape(2, 14) @ _V.T
    return tuple(_integer(_PROJECT @ np.array([int(round(x*2**44)) for x in z], dtype=object))
                 for z in vecs)


def _dot(u, v):
    return sum(x*y for x, y in zip(u, v, strict=True))


def _vertices(a, eps):
    """Extreme points of (1-eps) a + eps simplex(support(a))."""
    n, d = eps.numerator, eps.denominator
    for i in AXES:
        if a[i] > 0:
            yield tuple((d-n)*x+(n*sum(a) if j == i else 0) for j, x in enumerate(a))
            if not n:
                break


def _mul(row, v):
    return tuple((row[i]+row[j]+row[k])*x for (i, j, k), x in zip(TRIPLES, v, strict=True))


def _small(shot, residual, perturbation, cap, depth):
    # chord._row_bounds bounds the raw *counts* response at every point
    # of the closed panel. Divide out the common count scale, then pay
    # the perturbation of a single residual as in Family.transfer.
    scale = sum(shot[0])
    upper = max(chord._row_bounds(shot, (residual, residual)))
    a = Q(isqrt(upper)+1, scale)
    if (a+perturbation)**2 < cap:
        return 1
    if not depth:
        return 0
    left, right = chord._bisect(shot)
    i = _small(left, residual, perturbation, cap, depth-1)
    if not i:
        return 0
    j = _small(right, residual, perturbation, cap, depth-1)
    return i+j if j else 0


def _centre(a, b, eps):
    def bary(row):
        k = sum(x > 0 for x in row)
        return tuple((eps.denominator-eps.numerator)*k*x+eps.numerator*sum(row)
                     if x else 0 for x in row)
    return endpoints(bary(a), bary(b))


def verify(first, second, v, w, eps, *, target=TARGET, depth=6):
    """Return the number of closed panels, or 0 on any unresolved bound.

    Each endpoint varies independently toward *any* distribution on its
    support. The same h is used at every vertex, including crossed ones.
    """
    a, b = endpoints(first, second)
    v, w = _integer(v), _integer(w)
    depth = index(depth)
    require(type(eps) is Q and 0 <= eps < 1 and type(target) is Q and target > 0
            and depth >= 0, 'bad radius, threshold or depth')
    require(len(v) == len(w) == 35 and not np.any(_PAIR @ np.array((v, w), dtype=object).T),
            'invalid pair kernel witness')
    # Vertices are stored at scale denominator(eps) * sum(a). Thus X,
    # Y and the reference h all have this same scale. The two trial
    # vectors in the proof can equivalently be multiplied by it.
    h = tuple((x+y)*eps.denominator for x, y in zip(_mul(a, v), _mul(b, w)))
    aa, bb = tuple(_vertices(a, eps)), tuple(_vertices(b, eps))
    if any(_dot(h, _mul(row, trial)) < 0 for group, trial in ((aa, w),(bb, v)) for row in group):
        return 0
    a, b = _centre(a, b, eps)
    # Sup distance from the barycentre of a k-vertex probability
    # simplex is at most (k-1)/k. Interpolating preserves this bound.
    size = max(sum(x > 0 for x in row) for row in (a, b))
    radius = eps*Q(size-1, size)
    panels = 0
    for x, y in product([_mul(i, v) for i in aa], [_mul(j, w) for j in bb]):
        residual = tuple(i-j for i, j in zip(x, y))
        tangent = sum(k*(2*(i+j)-k) for i, j, k in zip(x, y, h))
        if tangent <= 0:
            return 0
        err = isqrt(15*radius.numerator**2*_dot(residual, residual))+1
        perturbation = Q(err, radius.denominator)
        n = _small((a, b), residual, perturbation, target**2*tangent, depth)
        if not n:
            return 0
        panels += n
    return panels


def certify(first, second, eps, *, stream=None, **kw):
    first, second = _integer(first), _integer(second)
    a, b = endpoints(first, second)
    require(type(eps) is Q and 0 <= eps < 1, 'bad radius')
    # Price both the operator energy and the error proportional to the
    # residual norm. None of these proposal weights is used at replay.
    for penalty in (None, (9*15)**0.5*float(eps), 0):
        v, w = _proposal(*_centre(a, b, eps), penalty)
        n = verify(a, b, v, w, eps,**kw)
        if n:
            if stream is not None:
                print(*first, *second, *v, *w, file=stream)
            return n
    return 0


def _spectra(n):
    """Ordered positive compositions and a fixed dark site. Remove rescalings."""
    for total in range(6, n+1):
        for cuts in combinations(range(1, total), 5):
            row = (0,)+tuple(j-i for i, j in zip((0,)+cuts, cuts+(total,)))
            if gcd(*row) == 1:
                yield row


def atlas(limit):
    """Canonical unoriented chords modulo joint relabelling.

    Both rational endpoints have one zero each, on different facets.
    First sort the seven ordered pairs lexicographically, then retain
    the smaller representative under simultaneous exchange of the rows.
    """
    n = index(limit)
    require(n >= 6, 'at least six counts required')
    spectra = tuple(_spectra(n))
    for a in sorted({tuple(sorted(row)) for row in spectra}):
        for b in spectra:
            for i in range(1, 7):
                q = b[1:i+1]+(0,)+b[i+1:]
                if any(a[j] == a[j+1] and q[j] > q[j+1] for j in range(1, 6)):
                    continue
                if tuple(zip(a, q)) <= tuple(sorted(zip(q, a))):
                    yield a, q


def multiplicity(a, b):
    rows = Counter(zip(a, b))
    return (1 if rows == Counter(zip(b, a)) else 2)*factorial(7)//prod(
        factorial(c) for c in rows.values())


def count(limit):
    """Independent labelled count by removing all proper divisors."""
    exact = {}
    for n in range(6, limit+1):
        exact[n] = comb(n-1, 5)-sum(k for d, k in exact.items() if n % d == 0)
    return 42*sum(exact.values())**2


def audit(limit=12, eps=Q(1, 1000), *, stream=None):
    """Reject incomplete coverage. One failed certificate keeps its family open."""
    import triple_free_pair as free
    require(free._above(free._scaled_system(free.RECIPE), TARGET), 'unattained target')
    labelled = panels = 0
    seen = set()
    unresolved = []
    for a, b in atlas(limit):
        require((a, b) not in seen and sum(a) <= limit and sum(b) <= limit and
                gcd(*a) == gcd(*b) == 1 and a.count(0) == b.count(0) == 1 and a.index(0) != b.index(0)
                and tuple(zip(a, b)) == tuple(sorted(zip(a, b))) <= tuple(sorted(zip(b, a))),
                'bad line representative')
        seen.add((a, b))
        labelled += multiplicity(a, b)
        k = certify(a, b, eps, stream=stream)
        if not k:
            unresolved.append((a, b))
        panels += k
    require(labelled == count(limit), 'incomplete orbit accounting')
    return dict(orbits=len(seen), labelled=labelled, panels=panels,
                unresolved=len(unresolved), first=unresolved[:1])


# Seed obtained by an unconstrained continuous search, not a bound.
# Start optimize(..., ordered=False, maxiter=95) in triple_pair_explore
# at ((1, 2, 3, 4, 5, 6, 7),(1, 2, 5, 4, 7, 3, 6))/28, sort the more concentrated
# shot, apply its permutation to both, and polish with free.propose.
SECONDARY = (
    (1825347286, 3598624524, 4028909914, 6254039353, 10019491141, 11755831943, 62517755839),
    (10039721437, 2688068183, 7272652647, 31679568553, 19612970988, 14612272404, 14094745788),
)


def secondary():
    """Certify the other strict peak, then exclude its whole chord independently."""
    import triple_pair_local as local
    import triple_free_pair as free
    proof = local.certify(SECONDARY)
    segment, error = chord.enclose(proof)
    require(proof['gain'][1] < TARGET and free._above(free._scaled_system(free.RECIPE), TARGET),
            'the two maxima are not separated')
    tube = Q(1, 200000)
    cover = chord.strict_cover((segment, segment), TARGET, tube+error)
    return dict(gain=proof['gain'], tube=tube, cover=cover)


if __name__ == '__main__':
    import sys
    if sys.argv[1:] == ['--secondary']:
        print(secondary())
        sys.exit()
    require(sys.argv[1:] in ([], ['--stream']), 'expected --stream or --secondary')
    result = audit(stream=sys.stdout if '--stream' in sys.argv else None)
    print(result, file=sys.stderr)
    require(result['unresolved'] == 0,'open families')
