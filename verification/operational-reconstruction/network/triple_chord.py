"""Rigorous two-shot exclusion on a Cartesian product of chords.

Every rectangle has its own bilinear field of node-balanced trial vectors.
Only proposals are floating point. All bounds, comparisons and the cover
use integers or fractions. A rejected proposal never eliminates a point.
"""
from fractions import Fraction as Q
from math import lcm
from operator import index

import numpy as np

from check_observed_noise import PAIRS, TRIPLES, require
import triple_pair_design as design

_ROWS = tuple((i, j, tuple(k for k, b in enumerate(TRIPLES) if i in b and j in b))
              for i, j in PAIRS)


def _chord(a, b):
    """Return both extremes of the line through two probability rows."""
    require(len(a) == len(b) == 7 and min(*a, *b) >= 0 and sum(a) == sum(b) == 1
            and a != b, 'expected distinct probability vectors')
    step = [y-x for x, y in zip(a, b)]
    lo = max(-x/d for x, d in zip(a, step) if d > 0)
    hi = min(-x/d for x, d in zip(a, step) if d < 0)
    return tuple(tuple(x+t*d for x, d in zip(a, step)) for t in (lo, hi))


def _proposal(ends):
    """At each corner minimize energy subject to one common normalization."""
    basis = design.kernel()
    ops = []
    for shot in ends:
        row = np.array(shot, dtype=float)
        row /= row.sum(axis=1)[:, None]
        row = np.vstack((row, row.mean(axis=0)))
        op = ((row[:, design._I]*row[:, design._J])[:, :, None] *
              (design._PAIR/(row @ design._NODE)[:, None, :])) @ basis
        ops.append(op)
    a, b = ops
    frame = np.linalg.svd(np.vstack((a[2], b[2])), full_matrices=False)[2][-1]
    gram = a[:2].transpose(0, 2, 1) @ a[:2]
    gram = gram[:, None] + (b[:2].transpose(0, 2, 1) @ b[:2])[None, :]
    try:
        # The regularizer affects only the proposed directions on a singular diagonal.
        rows = np.linalg.solve(gram + np.eye(len(frame))*1e-16, frame)
        rows /= (rows @ frame)[..., None]
        if not np.all(np.isfinite(rows)):
            raise ValueError('nonfinite direction')
    except (np.linalg.LinAlgError, ValueError):
        rows = np.broadcast_to(frame, (2, 2, len(frame)))

    def project(row):
        z = [int(x) for x in np.rint((basis @ row)*2**48)]
        return tuple(design._C @ np.array(z, dtype=object))

    return project(frame), tuple(tuple(project(w) for w in line) for line in rows)


def _row_bounds(shot, vectors):
    """Bound |A(x) z(x)| row by row by the chord of the two returned arrays.

    For one triple put r=z/m and F=ab r. Subtract the endpoint chord of F.
    The remainder is t(1-t) times a mass-weighted mean of E0 and E1, where
    E0=-(a1-a0)(b1-b0) r0+(a0 b0 m1/m0-a1 b1)(r1-r0),
    and E1 swaps indices. Each floored endpoint term loses less than one unit.
    All rows use the same total for the two endpoints of the shot.
    """
    p, q = shot
    z, w = vectors
    m = [p[i]+p[j]+p[k] for i, j, k in TRIPLES]
    n = [q[i]+q[j]+q[k] for i, j, k in TRIPLES]
    require(min(*m, *n) > 0, 'nonpositive triple mass')
    left, right = [], []
    for i, j, blocks in _ROWS:
        a, b = p[i]*p[j], q[i]*q[j]
        d = (q[i]-p[i])*(q[j]-p[j])
        x = y = error = 0
        for k in blocks:
            u, v, s, t = m[k], n[k], z[k], w[k]
            x += a*s//u
            y += b*t//v
            cross = (a*v-b*u)*(t*u-s*v)
            h = max(abs(cross-d*s*u*v)*v, abs(cross-d*t*u*v)*u)
            error -= (-h)//((u*v)**2)
        pad = (error+3)//4
        left.append(max(-x, x+len(blocks))+pad)
        right.append(max(-y, y+len(blocks))+pad)
    return sum(a*a for a in left), sum(b*b for b in right)


def _energy(shot, z):
    return [list(row) for row in zip(*(_row_bounds(shot, pair) for pair in zip(*z)))]


def _exclude(ends, ref, z, target):
    """No floating-point sign is trusted, including membership in ker N."""
    for p, q in ends:
        require(len(p) == len(q) == 7 and all(type(x) is int for x in p+q)
                and min(*p, *q) >= 0 and sum(p) == sum(q) > 0, 'invalid chord')
    require(len(ends) == len(z) == 2 and all(len(row) == 2 for row in z)
            and all(len(v) == 35 and all(type(x) is int for x in v)
                    for v in [ref, *z[0], *z[1]]), 'invalid trial field')
    require(all(x == 0 for x in (np.array(z, dtype=object) @ design._N.T).flat),
            'unbalanced trial field')
    require(type(target) is Q and target > 0, 'invalid threshold')
    x = _energy(ends[0], z)
    y = _energy(ends[1], tuple(zip(*z)))
    a, b = (sum(shot[0])**2 for shot in ends)
    for i in range(2):
        for j in range(2):
            # ||z||² >= 2<ref,z> - ||ref||² everywhere by a square.
            lower = sum(u*(2*v-u) for u, v in zip(ref, z[i][j]))
            if (b*x[i][j]+a*y[j][i])*target.denominator**2 >= (
                    2*target.numerator**2*a*b*lower):
                return False
    return True


def _counts(shot):
    den = lcm(*(x.denominator for row in shot for x in row))
    return tuple(tuple(int(x*den) for x in row) for row in shot)


def _bisect(shot):
    a, b = shot
    if any((x+y)%2 for x, y in zip(a, b)):
        a, b = (tuple(2*x for x in row) for row in shot)
    mid = tuple((x+y)//2 for x, y in zip(a, b))
    return (a, mid), (mid, b)


def _near(shot, anchor, radius):
    require(len(anchor) == 7 and all(len(row) == 7 for row in shot),
            'expected all seven coordinates')
    n = sum(shot[0])
    return all(max(abs(Q(x, n)-lo), abs(Q(x, n)-hi)) <= radius
               for endpoint in shot for x, (lo, hi) in zip(endpoint[:6], anchor[:6], strict=True))


def _length(shot):
    return Q(max(abs(x-y) for x, y in zip(*shot)), sum(shot[0]))


def cover(segments, proof, padding=Q(0), *, limit=100000, stream=None):
    """Close a product of two segments, including a uniform max-norm tube.

    The local certificate applies directly inside either ordered local box.
    Else the RMS gain changes by <= sqrt(15) padding <= 4 padding. Both
    estimates include endpoint and interpolation error of the nominal chord.
    """
    require(type(padding) is Q and padding >= 0, 'invalid tube')
    radius = proof['region']-padding
    level = proof['gain'][0]-4*padding
    require(radius > 0 and level > 0, 'tube exceeds local certificate')
    a, b = proof['probabilities']
    require(type(radius) is Q and type(level) is Q and len(a) == len(b) == 7 and
            all(type(l) is type(h) is Q and 0 < l <= h <= 1
                for l, h in [*a, *b]), 'invalid local enclosure')
    def inside(p, q):
        return ((_near(p, a, radius) and _near(q, b, radius)) or
                (_near(p, b, radius) and _near(q, a, radius)))
    return _cover(segments, level, padding, limit, stream, inside)


def strict_cover(segments, target, padding=Q(0), *, limit=100000, stream=None):
    """Prove a strict bound everywhere, with no use of local optimality."""
    require(type(target) is Q and type(padding) is Q and 0 <= 4*padding < target,
            'invalid strict target or padding')
    return _cover(segments, target-4*padding, padding, limit, stream, None)


def _cover(segments, level, padding, limit, stream, inside):
    require(len(segments) == 2 and all(len(s) == 2 for s in segments)
            and all(len(row) == 7 and min(row) >= 0 and sum(row) == 1 and
                    all(type(x) is Q for x in row) for s in segments for row in s),
            'invalid rational segment')
    require(all(sum(row[k] for k in t) > 0 for s in segments for row in s for t in TRIPLES),
            'nonpositive triple mass')
    pending = [tuple(_counts(s) for s in segments)]
    boxes = local = steps = 0
    while pending:
        require(steps < index(limit), ('unresolved rectangles', len(pending), boxes, local))
        steps += 1
        p, q = ends = pending.pop()
        if inside is not None and inside(p, q):
            local += 1
            if stream is not None:
                print('L', file=stream)
            continue
        ref, z = _proposal(ends)
        if _exclude(ends, ref, z, level):
            boxes += 1
            if stream is not None:
                print('B', *ref, *z[0][0], *z[0][1], *z[1][0], *z[1][1], file=stream)
        elif _length(p) >= _length(q):
            require(_length(p) > 0, 'unresolved point')
            pending.extend((s, q) for s in _bisect(p))
            if stream is not None:
                print('X', file=stream)
        else:
            pending.extend((p, s) for s in _bisect(q))
            if stream is not None:
                print('Y', file=stream)
    require(steps == 2*(boxes+local)-1, 'incomplete binary cover')
    return dict(excluded=boxes, local=local, visited=steps, padding=padding)


def _anchor(a, b):
    """Certified endpoint at a+t(a-b), t=min_{b_i>a_i} a_i/(b_i-a_i).

    Bound the minimum even if some denominator can vanish. Such a site
    contributes +infinity at zero; it cannot invalidate a lower bound.
    """
    require(len(a) == len(b) == 7, 'expected seven coordinates')
    pairs = list(zip(a, b, strict=True))
    require(all(0 < l <= h for l, h in [*a, *b]), 'invalid probability enclosure')
    require(any(u > h for (_, h), (u, _) in pairs), 'uncertain chord')
    lo = min(l/(v-l) for (l, _), (_, v) in pairs if v > l)
    hi = min(h/(u-h) for (_, h), (u, _) in pairs if u > h)
    require(lo <= hi, 'inconsistent endpoint')
    return tuple((l+min(lo*(l-v), hi*(l-v)), h+max(lo*(h-u), hi*(h-u)))
                 for (l, h), (u, v) in pairs)


def _round(row, scale):
    masses = [Q(round(x*scale), scale) for x in row]
    masses[masses.index(max(masses))] += 1-sum(masses)
    require(min(masses) >= 0, 'negative chord population')
    return tuple(masses)


def enclose(proof, scale=10**23):
    """A rational segment and a Hausdorff bound for the exact root chord."""
    a, b = proof['probabilities']
    scale = index(scale)
    require(scale > 0, 'nonpositive endpoint scale')
    segment = tuple(_round(row, scale) for row in
                    _chord(*[tuple((lo+hi)/2 for lo, hi in shot) for shot in (a, b)]))
    error = max(abs(value-x) for point, bounds in zip(segment, (_anchor(a, b), _anchor(b, a)))
                for value, limits in zip(point, bounds) for x in limits)
    return segment, error


def certify(*, stream=None):
    """Both shots may range over the complete chord, independently."""
    import triple_pair_local
    tube = Q(1, 10**16)
    proof = triple_pair_local.certify()
    segment, error = enclose(proof)
    reserve = Q(1, 10**22)
    require(error <= reserve, 'insufficient endpoint margin')
    if stream is not None:
        print(*(int(x*10**23) for row in segment for x in row), file=stream)
    result = cover((segment, segment), proof, reserve+tube, stream=stream)
    return dict(result, tube=tube, endpoint_error=error, gain=proof['gain'])


if __name__ == '__main__':
    from argparse import ArgumentParser
    import sys

    cli = ArgumentParser(description=__doc__)
    cli.add_argument('--stream', action='store_true', help='emit the Lean witness stream on stdout')
    args = cli.parse_args()
    result = certify(stream=sys.stdout if args.stream else None)
    print(result, file=sys.stderr if args.stream else sys.stdout)
