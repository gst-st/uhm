"""Structured, outcome-free searches for a counterexample to the local two-shot optimum.

All exploratory objectives are discarded at comparison. Only integer tests
on the original equal-exposure covariance map count as a counterexample.
An empty list of counterexamples is not a certificate of global optimality.
"""
from fractions import Fraction as Q
from functools import lru_cache
from itertools import permutations, product
from math import comb
from numbers import Rational

import numpy as np

import triple_free_pair as free
import triple_pair_design as design
from check_observed_noise import require


LOCAL_UPPER = Q(499436892314931930841971806, 10**30)


def _rational(x):
    # Fraction(np.int64(...)) can retain fixed-width integers.
    require(isinstance(x, Rational), 'expected an exact rational')
    return Q(int(x.numerator), int(x.denominator))


def _vertices(cell):
    left, right = cell
    require(len(left) > 0 and len(right) > 0, 'empty cell')
    for rows in product(left, right):
        p, q = [tuple(map(_rational, row)) for row in rows]
        require(all(len(row) == 7 and min(row) >= 0 and sum(row) == 1
                    for row in (p, q)), 'expected probability vertices')
        yield p, q


def strip_ceiling(cell, normal, omitted):
    """Bound gain squared on a product of two rational convex hulls.

    Write N, P for node and pair incidence, E for node-edge incidence,
    U=ker N, V=ker P and D(p)=diag(N^T p). From NN^T=10I+5J and
    PP^T=3I+E^T E, dim U=28, dim V=14. For z in V the sum on
    triples containing i vanishes (half a sum of pair sums). Hence
    (N D(p) z)_i=p_i (Nz)_i+sum_{j != i} p_j (Pz)_ij=0.
    For positive p, ker A(p)=D(p)V by invertibility of both diagonal
    factors. Thus the gain vanishes iff the determinant in U of
    [D(p)V,D(q)V] in fixed bases vanishes.

    This polynomial of bidegree (14,14) scales by det(M)^14 on mixing
    the two rows by M. A site transposition permutes ten pairs of triples,
    while its determinant on the node space is -1. It acts on U with
    determinant -1 and the two changes of basis on V cancel by squaring.
    Hence the polynomial is alternating. On six collinear (p_i,q_i), choose
    invertible M with the line normal as first row. The first row of the
    new pair is constant on the six sites, so alternation in the six
    second-row coordinates forces a Vandermonde factor of degree 15 > 14.
    No positivity is needed in this polynomial step. Nonnegative collinear
    pairs follow by adding positive constants to both rows and taking limits.

    For f_ab=ab/s, s=a+b+c, the gradient 1-norm is (a+b)/s-ab/s^2.
    Across a column the three bounds sum to at most two. Each row has
    five entries. If a row of site masses changes by at most r in sup
    norm, the change of A has matrix 1-norm <=2r and infinity-norm <=5r,
    so squared operator norm <=10r^2, also by continuity at zero.

    For each pair of vertices project six sites onto their midline with
    fixed normal. A point of the product is a convex combination of these
    vertex pairs. The same combination of projections still lies on a line
    with this normal, with one displacement radius per shot, regardless of
    the vertex-dependent intercept. The projections may be unnormalized,
    since the determinant argument and norm estimate require no unit sum.
    For maximum strip width w, gain^2 <= 5w^2/4. Reject negative projections.
    """
    return _tube(cell, normal, {omitted}, through_origin=False)


def ray_ceiling(cell, ratio, omitted):
    """Five sites suffice if the line is p=lambda q, with lambda>0.

    For positive p,q and five such sites choose a nonzero symmetric 5x5
    hollow H with H1=Hq=0. The first constraint leaves dimension >=5 on
    the ten edge variables; then Hq is orthogonal to 1, costing at most
    four more dimensions. On the other two sites choose nonzero c with
    sum_s c_s (p_s-lambda*q_s)=0. Write m_p(B)=sum_{i in B} p_i.
    Define x_ijs=m_p(ijs)*m_q(ijs)*c_s*H_ij and put zero on triples with
    both outside sites. On the five sites solve
      sum_k x_ijk/m_q(ijk) = -sum_s m_p(ijs)*c_s*H_ij
    for every internal pair ij. This is possible because the five-site
    pair-triple incidence is square with PP^T=I+E^T E. Thus x/m_q has
    zero internal pair sums. So does x/m_p by the equation for c, since
    m_p=lambda*m_q internally. Cross pair sums vanish by H1=Hq=0.
    Hence x is nonzero in both kernels and is node-balanced. The same
    obstruction holds at zero masses by adding (lambda*t,t) and taking
    t down to zero. The strip estimate now gives gain^2 <= 5d^2 for
    maximum perpendicular distance d of the five points to the ray.
    """
    ratio = _rational(ratio)
    require(ratio > 0, 'invalid ray')
    return _tube(cell, (1, -ratio), set(omitted), through_origin=True)


def _tube(cell, normal, omitted, *, through_origin):
    a, b = map(_rational, normal)
    n2 = a*a + b*b
    require(n2 > 0 and len(omitted) == (2 if through_origin else 1)
            and omitted <= set(range(7)), 'invalid strip')
    sites = [i for i in range(7) if i not in omitted]
    bound = Q(0)
    for p, q in _vertices(cell):
        values = [a*p[i] + b*q[i] for i in sites]
        lo, hi = min(values), max(values)
        intercept = Q(0) if through_origin else (lo+hi)/2
        for i, value in zip(sites, values, strict=True):
            shift = (intercept-value) / n2
            require(p[i]+a*shift >= 0 and q[i]+b*shift >= 0, 'negative projection')
        candidate = 5*max(hi-intercept, intercept-lo)**2 / n2
        bound = max(bound, candidate)
    return bound


def exchange_defect(permutation):
    """Lower bound on the number of zero gains when q=sigma(p), sigma^2=I.

    The sum map V+V -> U, (z,w) |-> D(p)z + D(q)w, intertwines
    (z,w) |-> (sigma(w),sigma(z)) with sigma on U. Each domain eigenspace
    has dimension 14. The trace on U is fixed triples minus fixed sites,
    since N surjects equivariantly. With f fixed sites and k swaps this
    is binom(f,3)+kf-f. The excess dimension of the positive eigenspace
    is a rank deficit of the sum map, hence a lower bound on the common
    kernel by the dimension formula. Boundary cases follow by continuity.
    """
    s = tuple(permutation)
    require(sorted(s) == list(range(7)) and all(s[j] == i for i, j in enumerate(s)),
            'expected a site involution')
    f = sum(i == j for i, j in enumerate(s))
    k = (7-f)//2
    return (comb(f, 3)+k*f-f)//2


def exchange_ceiling(cell, permutation):
    """Bound squared gains of the exchange_defect weakest modes.

    For epsilon = max ||q-sigma(p)||_inf use the symmetric pair with
    first row (p+sigma(q))/2. Both rows move by at most epsilon/2,
    so the gain bound follows on the entire shared nullspace.
    """
    s = tuple(permutation)
    exchange_defect(s)
    return Q(5, 2)*max(abs(p[i]-q[j]) for p, q in _vertices(cell)
                       for i, j in enumerate(s))**2


def chambers():
    """A job covers (sorted first shot, second rank permutation).

    Swapping the two shots and relabelling in increasing order of the new
    first shot inverts the relative permutation. Permutations include their
    walls in the closed ordering constraints, so ties need no new chambers.
    This removes duplicate domains, not distinct points within a domain.
    """
    for rank in permutations(range(7)):
        if rank <= tuple(np.argsort(rank)):
            yield rank


def _matrix(rows):
    weights = rows[..., design._I] * rows[..., design._J]
    mass = rows @ design._NODE
    return (weights[..., None] / mass[..., None, :]) * design._PAIR


def _modes(rows):
    a = _matrix(rows).reshape(-1, 42, 35) @ design._BASIS
    return np.linalg.svd(a, compute_uv=False)[:, ::-1] / np.sqrt(2)


def _spectrum(raw, n=4):
    """n lowest singular gains and gradients with respect to raw masses."""
    gains, log_grad = design._gains_and_gradients(np.log(raw))
    return gains[::-1][:n], log_grad[::-1][:n] / raw


def optimize(initial, *, ordered, maxiter=90, cluster=1, pressure=0.0):
    """Search inside a chamber or release the order constraints.

    Larger cluster pressure temporarily replaces min(s) by
    min(s) - pressure*(s[cluster-1] - min(s)). This favours higher
    multiplicity. A second pass can then release the artificial pressure.
    At ties the chosen SVD frame is only a numerical heuristic.
    """
    from scipy.optimize import minimize

    require(1 <= cluster <= 14 and pressure >= 0, 'invalid cluster parameters')
    n = max(4, cluster)
    start = initial.ravel()
    scale = 1000.

    @lru_cache(maxsize=1)
    def functions(raw):
        gains, grad = _spectrum(np.array(raw), n)
        factor = 1+pressure
        g = factor*gains - pressure*gains[cluster-1]
        m = factor*grad - pressure*grad[cluster-1]
        return g*scale, m*scale

    def constraints(y):
        return functions(tuple(y[:-1]))[0]-y[-1]

    def jac(y):
        return np.column_stack((functions(tuple(y[:-1]))[1], -np.ones(n)))

    sums = np.kron(np.eye(2), np.ones(7))
    eq = np.column_stack((sums, np.zeros(2)))
    rules = [dict(type='ineq', fun=constraints, jac=jac),
             dict(type='eq', fun=lambda y: eq@y-1, jac=lambda y: eq)]
    if ordered:
        positions = np.argsort(initial, axis=1) + np.array([[0], [7]])
        order = np.diff(np.eye(15)[positions], axis=1).reshape(12, 15)
        rules.append(dict(type='ineq', fun=lambda y: order@y, jac=lambda y: order))
    objective = np.r_[np.zeros(14), -1.]
    y0 = np.r_[start, functions(tuple(start))[0][0]]
    result = minimize(lambda y: -y[-1], y0, jac=lambda y: objective, method='SLSQP',
                      bounds=[(1e-10, 1.)]*14 + [(None, None)],
                      constraints=rules, options=dict(maxiter=maxiter, ftol=1e-9))
    p = result.x[:-1].reshape(2, 7)
    p = p / p.sum(axis=1, keepdims=True)
    return p, _modes(p)[0]


def starts(block, powers=(0.5, 1., 1.75, 2.5, 4.)):
    """For each ordering, choose among unequal power-law spectra.

    Ranking is on each chamber separately and uses no measurement data.
    """
    a = np.arange(1, 8)[None, :] ** np.array(powers)[:, None]
    a /= a.sum(axis=1, keepdims=True)
    winner = np.zeros((len(block), 2, 7))
    best = np.full(len(block), -1.)
    for i in range(len(a)):
        for j in range(len(a)):
            rows = np.stack((np.broadcast_to(a[i], (len(block), 7)),
                             a[j][np.array(block)]), axis=1)
            g = _modes(rows)[:, 0]
            mask = g > best
            winner[mask] = rows[mask]
            best[mask] = g[mask]
    return winner


def _shot_counts(pair):
    """Round for integer verification, without erasing small positive sites."""
    x = np.asarray(pair, dtype=float)
    require(x.shape == (2, 7) and np.isfinite(x).all() and x.min() > 0, 'invalid proposal')
    counts = np.maximum(1, np.rint((x / x.sum(axis=1, keepdims=True))*10**15))
    return tuple(tuple(map(int, row)) for row in counts)


def _certify(pair):
    """Return integer counts only on strict improvement, independently checked."""
    counts = _shot_counts(pair)
    if not free._above(free._scaled_system(counts), LOCAL_UPPER):
        return None
    require(design._above(*design._scaled(*counts), LOCAL_UPPER),
            'cross-check of improvement failed')
    return counts


def _ordered_gaps(raw):
    # exp(asinh x) covers the positive half-line with polynomial tails.
    # Large line-search steps therefore preserve nonzero populations.
    return np.exp(np.arcsinh(raw.reshape(2,7)))


def moment_objective(raw, order, power):
    """Log inverse power mean of all 28 gains, up to a constant.

    Positive gaps give a point in the requested ordering chamber.
    A common weight on each tied singular subspace makes the gradient
    invariant under rotations of its frame. This is a proposal only.
    """
    from scipy.special import logsumexp

    require(type(power) is int and power > 0, 'expected positive integral power')
    gaps = _ordered_gaps(raw)
    increasing = np.cumsum(gaps,axis=1)
    value = np.take_along_axis(increasing,order,axis=1)
    gain,log_grad = design._gains_and_gradients(np.log(value))
    # The design may be exactly singular even for distinct coordinates.
    # A numerical floor only smooths exploration near that zero set.
    squared = gain**2 + np.finfo(float).eps**2
    z = -power*np.log(squared)
    norm = logsumexp(z)
    weights = np.exp(z-norm)*gain/squared
    by_value = -(weights @ log_grad).reshape(2,7)/value
    sorted_grad = np.take_along_axis(by_value, np.argsort(order,axis=1),axis=1)
    gradient = gaps*np.cumsum(sorted_grad[:,::-1],axis=1)[:,::-1]
    return norm/(2*power), gradient.ravel()/np.hypot(1.,raw)


def moment_search(limit):
    """One interior path per chamber modulo row exchange. No cell is pruned."""
    from scipy.optimize import minimize

    jobs = list(chambers())
    require(1 <= limit <= len(jobs), 'invalid number of chambers')
    best = None
    for offset in range(0,limit,32):
        block = jobs[offset:min(limit,offset+32)]
        initial = starts(block)
        for number,(rank,seed) in enumerate(zip(block,initial,strict=True),offset+1):
            order = np.array((tuple(range(7)),rank))
            gaps = np.diff(np.sort(seed,axis=1),prepend=0.)
            x = np.sinh(np.log(gaps/gaps.mean(axis=1,keepdims=True))).ravel()
            for power in (1,16,512,16384):
                result = minimize(moment_objective,x,args=(order,power),method='BFGS',
                                  jac=True,options=dict(maxiter=36,gtol=1e-8))
                x = result.x
                raw = np.take_along_axis(np.cumsum(_ordered_gaps(x),axis=1),order,axis=1)
                pair = raw/raw.sum(axis=1,keepdims=True)
                score = design.gain(*pair)
                if best is None or score > best[0]:
                    best = score,pair
                if score > float(LOCAL_UPPER):
                    challenger = _certify(pair)
                    if challenger is not None:
                        return dict(attempts=number,certified_improvement=challenger)
    score,pair = best
    return dict(attempts=limit,best_float=score,pair=pair.tolist(),
                certified_improvement=_certify(pair))


def explore(limit, *, pressure=False):
    """One constrained or cluster-seeking start per visited rank chamber."""
    jobs = list(chambers())
    require(1 <= limit <= len(jobs), 'invalid number of chambers')
    rng = np.random.default_rng(8071 if pressure else 12345)
    rng.shuffle(jobs)
    best = None
    multiple = 0
    triple = 0.
    width = 32 if pressure else 64
    for offset in range(0, limit, width):
        block = jobs[offset:min(limit, offset+width)]
        initial = starts(block, (1., 2.5, 4.)) if pressure else starts(block)
        for i, p in enumerate(initial, offset):
            if pressure:
                strength = (0.1, 0.5, 1.)[(i//4) % 3]
                p, s = optimize(p, ordered=bool((i//2) % 2), maxiter=95,
                                cluster=3+i % 2, pressure=strength)
                if s[2] <= s[0]*1.0001:
                    triple = max(triple, s[0])
                tests = [(p, s), optimize(p, ordered=False, maxiter=105)]
            else:
                tests = [optimize(p, ordered=True, maxiter=75)]
            for pair, _ in tests:
                gain = design.gain(*pair)
                if best is None or gain > best[0]:
                    best = gain, pair
                if gain > float(LOCAL_UPPER):
                    counter = _certify(pair)
                    if counter is not None:
                        return {'attempts': i+1, 'certified_improvement': counter}
            s = tests[-1][1]
            multiple += int(s[0] > 1e-10 and s[1] <= s[0]*1.0001)
    gain, pair = best
    return {'attempts': limit, 'best_float': gain, 'pair': pair.tolist(),
            'near_multiple_after_search': multiple,
            'best_near_triple_under_pressure': float(triple) if pressure else None,
            'certified_improvement': _certify(pair)}


if __name__ == '__main__':
    import argparse
    import json

    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--limit', type=int, default=32)
    method = parser.add_mutually_exclusive_group()
    method.add_argument('--pressure',action='store_true')
    method.add_argument('--moments',action='store_true')
    args = parser.parse_args()
    print(json.dumps(moment_search(args.limit) if args.moments else explore(args.limit, pressure=args.pressure)))
