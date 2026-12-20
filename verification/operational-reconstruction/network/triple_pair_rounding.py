"""Lattice proposal for two preparations near the continuous doublet.

The shortest displacements in probability space need not preserve the
two weak modes. Instead reduce the integer graph of the two traceless
derivatives, then rank nearby shifts using the full second derivative
of the active Schur block. No measured responses enter the calculation.
The strip enumeration is exact. Derivatives and ranking propose shifts only.
Use the original integer inertia tests for any gain claim.
"""
from fractions import Fraction
from math import floor, isqrt, lcm
from numbers import Rational
from operator import index

import numpy as np

import triple_free_pair as free
import triple_pair_local as local
from check_observed_noise import require


def _dot(a, b):
    return sum(x*y for x, y in zip(a, b, strict=True))


def _bareiss(rows, radius_squared=0):
    """Fraction-free square completion of the Gram matrix.

    If radius_squared is given, the last row is a fixed displacement,
    with coefficient one. Leading pivots must be positive before it.
    """
    gram = [[_dot(a, b) for b in rows] for a in rows]
    gram[-1][-1] -= radius_squared
    previous = 1
    for k, row in enumerate(gram[:-1]):
        pivot = row[k]
        require(pivot > 0, 'nonpositive Gram pivot')
        for i in range(k+1, len(rows)):
            a = gram[i]
            for j in range(i, len(rows)):
                q, rem = divmod(pivot*a[j] - row[i]*row[j], previous)
                require(rem == 0, 'non-exact Gram division')
                a[j] = q
        previous = pivot
    return gram


def _reduce(rows):
    """Exact LLL. Integer row subtraction and swaps preserve the lattice.

    In fraction-free Gram elimination the squared orthogonal lengths are
    successive pivot ratios and mu[k,j] = gram[j][k]/gram[j][j].
    Size reduction leaves all pivots invariant. Recompute after a swap.
    """
    gram = _bareiss(rows)
    k = 1
    while k < len(rows):
        for j in range(k-1, -1, -1):
            quotient = round(Fraction(gram[j][k], gram[j][j]))
            if quotient:
                rows[k] = [a - quotient*b for a, b in zip(rows[k], rows[j])]
                for i in range(j+1):
                    gram[i][k] -= quotient*gram[i][j]
        previous = 1 if k == 1 else gram[k-2][k-2]
        if 100*(gram[k][k]*previous + gram[k-1][k]**2) < 99*gram[k-1][k-1]**2:
            rows[k-1], rows[k] = rows[k], rows[k-1]
            gram = _bareiss(rows)
            k = max(1, k-1)
        else:
            k += 1
    return rows


def _ellipsoid(rows, origin, radius_squared, scale, *, basis=None):
    """All shifts in the translated graph ellipsoid, with exact endpoints."""
    if basis is None:
        basis = _reduce(rows.copy())
    d = len(basis)
    # Projection divided by scale must be unimodular: squared determinant 1.
    change = [[x//scale for x in row[:d]] for row in basis]
    require(all(x % scale == 0 for row in basis for x in row[:d])
            and _bareiss(change)[-1][-1] == 1, 'non-unimodular projection')
    require([[_dot(c, col) for col in zip(*rows)] for c in change] == basis,
            'reduced graph mismatch')
    gram = _bareiss(basis+[origin], radius_squared)
    z = [0]*d+[1]

    def descend(i, budget):
        # Let p[-1]=1, p[i]=gram[i][i]. The completed square at i
        # is (p[i]*z_i + tail)^2/(p[i-1]*p[i]). The budget is the
        # remaining allowance times p[i], an integer by elimination.
        if budget < 0:
            return
        if i < 0:
            yield tuple(_dot(z[:d], col) for col in zip(*change))
            return
        row = gram[i]
        pivot = row[i]
        tail = _dot(row[i+1:], z[i+1:])
        cap = budget * (gram[i-1][i-1] if i else 1)
        reach = isqrt(cap)
        lo = -((reach+tail)//pivot)
        hi = (reach-tail)//pivot
        for k in range(lo, hi+1):
            z[i] = k
            left, rem = divmod(cap-(pivot*k+tail)**2, pivot)
            require(rem == 0, 'non-exact energy division')
            yield from descend(i-1, left)

    yield from descend(d-1, -gram[d][d])


def _integers(row):
    require(all(isinstance(x, Rational) for x in row), 'exact rationals required')
    denominator = lcm(*(int(x.denominator) for x in row))
    return [int(x.numerator)*(denominator//int(x.denominator)) for x in row]


def strip_shifts(normals, offsets, widths, limit):
    """All integer n in [-limit,limit]^d with |a_j n + c_j| <= w_j.

    The inputs specify two closed rational strips. Clear denominators
    separately. Multiply each strip by a positive rational t so its width
    is about one scaled box radius. Round the graph coefficients to integers
    and add the worst possible rounding error in each strip on the box.
    The resulting ellipsoid contains the entire feasible set. The final
    filter uses the original integer inequalities including their endpoints.
    """
    limit = index(limit)
    strips = [_integers([*a, c, w]) for a, c, w in zip(normals, offsets, widths, strict=True)]
    require(limit >= 0 and len(strips) == 2 and all(s[-1] >= 0 for s in strips),
            'expected two strips of nonnegative width and nonnegative limit')
    d = len(strips[0])-2
    require(d > 0 and len(strips[1]) == d+2, 'invalid strip dimensions')
    scale = 256
    rows = [[scale*int(i == k) for k in range(d)] for i in range(d)]
    origin = [0]*d
    radius = d*(limit*scale)**2
    for strip in strips:
        w = strip[-1]
        t = Fraction(scale*max(1, limit), max(1, w))
        scaled = [t*x for x in strip[:-1]]
        rounded = list(map(round, scaled))
        error = [abs(x-y) for x, y in zip(scaled, rounded)]
        radius += floor(t*w+limit*sum(error[:-1])+error[-1])**2
        for i, row in enumerate(rows):
            row.append(rounded[i])
        origin.append(rounded[-1])
    for n in _ellipsoid(rows, origin, radius, scale):
        if max(map(abs, n)) <= limit and all(
                abs(_dot(s[:-2], n)+s[-2]) <= s[-1] for s in strips):
            yield n


def _metric(b, hessian, transverse):
    """Search in the local metric of the two active modes.

    The traceless derivative prices the two transverse directions. On
    its kernel price the quadratic loss of the dual scalarization. The
    leading identity coordinates preserve the integer shifts exactly.
    Rounding this metric affects the proposals only, never certification.
    """
    normal = b.shape[0]
    tangent = np.linalg.svd(b, full_matrices=True)[2][normal:]
    loss = -tangent @ hessian @ tangent.T
    root = np.linalg.cholesky((loss+loss.T)/2).T @ tangent
    return np.vstack((root/10, transverse*b))


def _shifts(b, hessian, offset, limit, radius=40, scale=10**6):
    metric = _metric(b, hessian, 4*scale)
    rows = [[int(i == j) for j in range(len(offset))] +
            [round(float(x)*scale) for x in col] for i, col in enumerate(metric.T)]
    displacement = [0]*len(offset) + [round(float(x)*scale) for x in metric @ offset]
    for shift in _ellipsoid(rows, displacement, (radius*scale)**2, 1):
        if max(map(abs, shift)) <= limit:
            yield shift


def _geometry():
    w, y = local._frame(free.CANDIDATE)
    y = local._polish(w, y)
    _, jac = local._system(y, w)
    a = jac[:3, :12].floating()
    b = np.vstack((a[0]-a[2], 2*a[1]))

    def curvature(diagonal, twice_off_diagonal):
        # Differentiate tr(Y S) at fixed level with the specified Y.
        # The three weights extract entries, not candidate dual witnesses.
        point = y.midpoint()
        point.m = point.m.copy()
        point.m[13] = diagonal*local.UNIT
        point.m[14] = twice_off_diagonal*local.UNIT//2
        return local._system(point, w)[1][3:, :12].floating()

    h11 = curvature(0, 0)
    h = np.stack((curvature(1, 0), curvature(0, 1)-h11, h11))
    return tuple(y.m[:12]), a, b, h, jac[3:, :12].floating()


def _rank(a, h, z, totals):
    # Twice the smaller eigenvalue of the predicted 2x2 Schur displacement.
    second = np.einsum('ki,sij,kj->ks', z, h, z)
    d, e, f = ((z@a.T + second/(2*totals))/totals).T
    return d+f-np.hypot(d-f, 2*e)


def _rows(flat, total):
    result = []
    for j in (0, 6):
        row = tuple(map(int, flat[j:j+6]))
        result.append(row+(total-sum(row),))
    require(all(min(row) > 0 for row in result), 'proposal outside open simplex')
    return tuple(result)


def propose(limit=16):
    """Round in the certified frame, keeping the last coordinate dependent."""
    total = sum(free.CANDIDATE[0])
    centre = np.array(free.CANDIDATE)[:, :6].ravel()
    limit = index(limit)
    require(limit >= 0, 'negative proposal radius')
    point, a, b, h, hessian = _geometry()
    offset = np.array([float(int(n)-Fraction(x*total, local.UNIT))
                       for n, x in zip(centre, point, strict=True)])
    shifts = np.array(list(_shifts(b, hessian, offset, limit)))
    require(len(shifts) > 0, 'empty lattice search')
    winner = np.argmax(_rank(a, h, shifts+offset, total))
    return _rows(centre+shifts[winner], total)


def flexible(maximum=10**11, radius=6, transverse=10**7, *, offsets=(0,)):
    """Search both count vectors with totals N and N+k, k in offsets.

    A thirteenth row contributes -N times the continuous root. Each
    offset translates only the second block by -k times its root.
    Construct both in integer arithmetic so terms of order N cancel
    exactly. The ranking uses the two actual denominators. It only
    proposes a design for the original unweighted two-shot gain test.
    """
    maximum = index(maximum)
    require(maximum > 0 and index(radius) > 0 and transverse > 0, 'invalid search bounds')
    point, a, b, h, hessian = _geometry()
    scale = 100*maximum
    metric = _metric(b, hessian, transverse)
    cols = [[round(float(x)*scale) for x in row] for row in metric]
    graph = [[int(i == j) for j in range(13)] + [col[i] for col in cols] + [0]
             for i in range(12)]
    graph.append([0]*12 + [1] + [-round(Fraction(_dot(col, point), local.UNIT))
                                  for col in cols] + [scale*radius//(2*maximum)])
    basis = _reduce(graph.copy())
    top, result = -np.inf, None
    for offset in offsets:
        k = index(offset)
        require(abs(k) < maximum, 'no positive count totals for this offset')
        origin = [0]*13 + [-round(Fraction(k*_dot(col[6:],point[6:]), local.UNIT))
                           for col in cols] + [0]
        shifts = [v for v in _ellipsoid(graph, origin, (radius*scale)**2, 1, basis=basis)
                  if 0 < v[12] <= maximum and 0 < v[12]+k <= maximum]
        if not shifts:
            continue
        # Use probability displacements directly. Exposure remains 1/2
        # for each shot even if the two preparation counts differ.
        def displacement(v):
            totals = (v[12],)*6+(v[12]+k,)*6
            return [(x*local.UNIT-n*m)/(local.UNIT*n)
                    for x,n,m in zip(v[:12], totals, point, strict=True)]

        scores = _rank(a, h, np.array(list(map(displacement,shifts))), 1.0)
        j = np.argmax(scores)
        if scores[j] > top:
            v = shifts[j]
            first, second = v[:6], v[6:12]
            result = (first+(v[12]-sum(first),), second+(v[12]+k-sum(second),))
            top = scores[j]
    require(result is not None and all(min(row) > 0 for row in result), 'empty denominator search')
    return result


if __name__ == '__main__':
    recipe = propose()
    print(recipe)
    print('gain interval', free.pair_interval(recipe, 10**15))
