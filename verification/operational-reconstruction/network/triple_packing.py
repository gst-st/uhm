"""A continuous packing obstruction for two probability vectors on seven sites.

Coordinates are 4N p(1-p), in [0,N]. All boxes are closed, including the
common face of the two children. A budget is in units of 4N p. No point
is rounded onto a grid. Only consequences of strict separation are rounded
outwards. An inconclusive terminal box invalidates the certificate.
"""
from fractions import Fraction as Q
from itertools import combinations, product
from math import isqrt

import triple_warp

PAIRS = tuple(combinations(range(7), 2))


def _mass(x, n):
    """Floor of the smaller inverse of x=4N p(1-p), in units of 4N p."""
    v = 4*n*(n-x)
    root = isqrt(v)
    return 2*n-root-int(root*root < v)


def _budget(lo, hi, n, row):
    costs = [_mass(lo[i], n) for i in row]
    free = 4*n-sum(costs)
    if free < 0:
        return False
    for i, paid in zip(row, costs, strict=True):
        limit = free+paid
        if limit < 2*n:
            # The map increases below p=1/2. Round the maximum up.
            hi[i] = min(hi[i], n-(2*n-limit)**2//(4*n))
            if hi[i] < lo[i]:
                return False
    return True


def _tighten(lo, hi, n, distance2, floor):
    """Return a coordinate to bisect, or None for a proved contradiction."""
    while True:
        old = lo[:], hi[:]
        if not all(_budget(lo, hi, n, row) for row in (range(7), range(7, 14))):
            return None
        width, pick = -1, None
        for i, j in PAIRS:
            u, v = i+7, j+7
            # Optional independent lower bound on the sum of any two
            # coordinates on one axis. Use both rows, without sorting.
            for a,b in ((i,j),(u,v)):
                lo[a] = max(lo[a], floor-hi[b])
                lo[b] = max(lo[b], floor-hi[a])
                if lo[a] > hi[a] or lo[b] > hi[b]:
                    return None
            x = max(hi[i]-lo[j], hi[j]-lo[i])
            y = max(hi[u]-lo[v], hi[v]-lo[u])
            if x*x+y*y <= distance2:
                return None
            if max(lo[i]-hi[j], lo[j]-hi[i], 0)**2 + max(lo[u]-hi[v], lo[v]-hi[u], 0)**2 > distance2:
                continue
            for a, b, perpendicular in ((i, j, y), (u, v, x)):
                # If one orientation cannot clear the required distance,
                # the opposite orientation is forced. A floor is sufficient.
                need = distance2-perpendicular**2
                if need >= 0:
                    gap = isqrt(need)
                    if hi[a]-lo[b] <= gap:
                        lo[b] = max(lo[b], lo[a]+gap)
                        hi[a] = min(hi[a], hi[b]-gap)
                    elif hi[b]-lo[a] <= gap:
                        lo[a] = max(lo[a], lo[b]+gap)
                        hi[b] = min(hi[b], hi[a]-gap)
                for k in (a, b):
                    if hi[k] < lo[k]:
                        return None
                    if hi[k]-lo[k] > width:
                        width, pick = hi[k]-lo[k], k
        if old == (lo, hi):
            if width <= 1:
                raise ArithmeticError(('unresolved packing box', lo, hi))
            return pick


def cover(n=1200, distance2=None, *, floor=0):
    """Number of initial boxes and total visited nodes for a closed cover."""
    if type(n) is not int or n <= 0 or n % 6:
        raise ValueError('positive integer scale divisible by six required')
    if distance2 is None:
        distance2 = (n//2)**2
    if type(floor) is not int or not 0 <= floor <= n:
        raise ValueError('bad coordinate floor')
    step = n//3
    if type(distance2) is not int or distance2 < 2*step**2:
        raise ValueError('unverified single occupancy')
    # Two sites in the same square already pass the distance test.
    # Remaining cases have seven occupied squares, up to a joint relabelling.
    roots = nodes = 0
    for cells in combinations(product(range(3), repeat=2), 7):
        roots += 1
        lower = [x*step for axis in zip(*cells) for x in axis]
        stack = [(lower, [x+step for x in lower])]
        while stack:
            lo, hi = stack.pop()
            nodes += 1
            k = _tighten(lo, hi, n, distance2, floor)
            if k is not None:
                mid = (lo[k]+hi[k])//2
                left, right = hi[:], lo[:]
                left[k] = right[k] = mid
                stack.extend(((lo, left), (right, hi)))
    if roots != 36:
        raise ArithmeticError('missing occupancy pattern')
    return roots, nodes


def with_floor(rank):
    """Under the two-smallest-masses bound gamma² <= rank*(a+b)².

    A gain above 3/200 forces all pair masses s above 11/500.
    At least one other disjoint pair ensures s <= 1-11/500. Then
    4(phi(a)+phi(b)) >= 4*s*(1-s) > 1/12 in each preparation.
    """
    threshold = Q(3, 200)
    minimum = Q(11, 500)
    if (type(rank) is not Q or rank <= 0 or rank*minimum**2 > threshold**2 or
            4*minimum*(1-minimum) < Q(1, 12)):
        raise ArithmeticError('unjustified coordinate floor')
    n = 1200
    radius = 32*n*threshold
    if radius.denominator != 1 or n % 12:
        raise ArithmeticError('inexact packing parameters')
    return cover(n, radius.numerator**2, floor=n//12)


def verify(rank=None):
    """Certified upper bound on squared RMS gain, including both factors."""
    triple_warp.verify()
    cover()
    if rank is not None:
        with_floor(rank)
        return Q(3,200)**2
    # 64 gamma² <= (distance/(4N))² <= 1/64.
    return Q(1, 4096)


if __name__ == '__main__':
    print('Occupancies and boxes:', cover())
    print('Upper bound on squared gain:', verify())
