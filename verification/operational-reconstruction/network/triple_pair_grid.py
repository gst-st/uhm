"""Certify a finite neighbourhood of the two-preparation design.

At an exact trial level below the incumbent, PSD of the Schur block is
necessary for every competitor. Four strictly concave scalarizations
confine all such points to the intersection of two very thin strips.
This is a proof on the specified count cube, not the whole simplex.
"""
from fractions import Fraction as Q

import numpy as np

import triple_free_pair as free
import triple_pair_design as design
import triple_pair_local as local
import triple_pair_rounding as rounding
from check_observed_noise import require


def _tangent(point, frame, anchor, denominator, limit):
    """Enclose affine tangents in count coordinates, scaled by D*UNIT²."""
    unit = local.UNIT
    primal, jac = local._system(point, frame)
    a, b, c = (primal[i] for i in range(3))
    da, db, dc = (jac[i, :12] for i in range(3))
    tr = point[13]*a + point[14]*b*2 + (local._Box(unit)-point[13])*c
    phi = tr - (a*a + b*b*2 + c*c)*2
    gradient = primal[3:] - (a*da + b*db*2 + c*dc)*4
    # x - centre = (offset + UNIT*n)/(D*UNIT) for count shift n.
    offset = [unit*v-denominator*m for v, m in zip(anchor, point.m[:12], strict=True)]

    def affine(value, change):
        intercept = denominator*unit*value.m.item()
        err = denominator*unit*value.r.item()
        for i, dx in enumerate(offset):
            intercept += dx*change.m[i]
            err += (abs(dx)+limit*unit)*change.r[i]
        return tuple(unit*m for m in change.m), intercept, err

    slopes, start, error = affine(phi, gradient)
    upper = start + error + limit*sum(map(abs, slopes))
    require(upper > 0, 'empty level set')
    # The dual perturbations change Phi by ±(a-c)/8 or ±2b/8.
    # Each tangent must be nonnegative for any point reaching the level.
    return tuple((normal, off, 8*upper+err) for normal, off, err in (
        affine(a-c, da-dc), affine(b*2, db*2)))


def strips(threshold, limit, seed=free.CANDIDATE):
    """Every count pair reaching threshold in this cube satisfies both strips."""
    require(type(limit) is int and limit >= 0, 'invalid count radius')
    require(isinstance(threshold, Q) and threshold > 0, 'positive rational required')
    denominator = sum(seed[0])
    require(sum(seed[1]) == denominator and all(min(row) > 6*limit for row in seed),
            'cube crosses a simplex face or uses different denominators')
    anchor = tuple(x for row in seed for x in row[:6])
    w, y = local._frame(seed)
    y = local._polish(w, y)
    unit = local.UNIT
    # Recheck the actual span, independently of floating-point seed proposals.
    rho, _ = local._check(w, y, 1 << 100)
    local._region(w, y, 1 << 100, rho, unit >> 33)
    # Integer sites in the entire local cube lie in the count box.
    # Both the root enclosure and its neighbourhood must fit before
    # rounding inward to the next integer coordinate.
    for v, m in zip(anchor, y.m[:12], strict=True):
        reach = abs(v*unit-m*denominator) + denominator*((1 << 100)+(unit >> 33))
        require(reach < (limit+1)*unit, 'not all local lattice sites covered')
    # Round DOWN the comparison level. Only necessary conditions are used.
    point = y.midpoint()
    point.m = point.m.copy()
    point.m[12] = (threshold.numerator**2 * unit * 10**6) // threshold.denominator**2
    radii = [(abs(unit*v-m*denominator) + limit*unit + denominator-1)//denominator
             for v, m in zip(anchor, point.m[:12], strict=True)]
    # Each interval includes every segment from the expansion centre.
    for i in (13, 14):
        for sign in (-1, 1):
            mid = point.m.copy()
            mid[i] += sign*(unit//8)
            region = local._Box(mid, np.array(radii+[0]*3, dtype=object))
            h = local._system(region, w, certify=True, penalty=4)
            require(local._positive(-h), 'tilted potential lost concavity')
    return _tangent(point, w, anchor, denominator, limit)


def _pair(shift, seed):
    for i, row in enumerate(seed):
        delta = shift[6*i:6*i+6]
        yield tuple(a+b for a, b in zip(row[:6], delta, strict=True))+(row[6]-sum(delta),)


def _plane_reject(pair, threshold):
    """A negative direction in a rational plane certifies gain < threshold.

    Near a doublet the order of two floating singular vectors is unreliable.
    Use them only to propose a plane. Projection, substitution and the sign
    of the two by two determinant are computed over the integers.
    """
    op = np.vstack([design.operator(design._normalize(row)) for row in pair])
    _, _, vt = np.linalg.svd(op @ design._BASIS, full_matrices=False)
    plane = design._BASIS @ vt[-2:].T
    z = design._C @ np.array([[round(float(x)*2**60) for x in row] for row in plane],
                             dtype=object)
    require(not np.any(design._N @ z), 'invalid projection')
    scale, matrix = design._scaled(*pair)
    u = matrix @ z
    h = threshold.denominator**2*(u.T @ u) - 2*(threshold.numerator*scale)**2*(z.T @ z)
    return h[0, 0] < 0 or h[1, 1] < 0 or h[0, 0]*h[1, 1] < h[0, 1]**2


def _integer_bands(bands, limit):
    """Common outward discretization for the Python and Lean replays.

    Scale the affine forms by 10^14/UNIT². Each rounded normal entry
    changes the form by at most limit. The intercept costs one more.
    """
    scale, divisor = 10**14, local.UNIT**2
    return tuple((tuple(x*scale//divisor for x in a), b*scale//divisor,
                  -((-width*scale)//divisor) + len(a)*limit + 1)
                 for a, b, width in bands)


def check_replay(stream, bands):
    """Require a unique, integral Lean transcript equal to both bands."""
    import json

    lines = [line[7:] for line in stream if line.startswith('strips ')]
    require(len(lines) == 1, 'expected one Lean strip record')
    got = json.loads(lines[0])
    expected = [[*row, intercept, width] for row, intercept, width in bands]
    require(got == expected and all(type(x) is int for row in got for x in row),
            'Lean/Python strip mismatch')


def certify(limit=12, threshold=Q(4994368923149319209, 10**22), *, replay=None):
    """Return the unique maximizer if the exact comparison separates it."""
    seed = free.CANDIDATE
    bands = _integer_bands(strips(threshold, limit, seed), limit)
    if replay is not None:
        check_replay(replay, bands)
    normals, offsets, widths = zip(*bands, strict=True)
    survivors = []
    plane_exclusions = 0
    count = 0
    for shift in rounding.strip_shifts(normals, offsets, widths, limit):
        pair = tuple(_pair(shift, seed))
        count += 1
        if _plane_reject(pair, threshold):
            plane_exclusions += 1
            continue
        if free._above(free._scaled_system(pair), threshold):
            survivors.append(pair)
    require(len(survivors) == 1, 'no unique design separated by this threshold')
    return dict(winner=survivors[0], compared=count, covered=(2*limit+1)**12,
                plane_exclusions=plane_exclusions)


if __name__ == '__main__':
    import argparse
    import sys

    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--compare-lean', action='store_true',
                        help='read the output of the Lean replay on stdin')
    args = parser.parse_args()
    print(certify(replay=sys.stdin if args.compare_lean else None))
