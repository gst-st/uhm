"""Outcome-free optimization of two raw covariance preparations.

The two probability simplices are compactified using the continuous extension
f(a,b,c)=ab/(a+b+c), f(0,0,0)=0. Every rational centre used for a lower
bound is strictly positive. A certified search returns a bracket, never a
global optimality claim from a stationary point or a finite node budget.
"""
from fractions import Fraction as Q
from heapq import heappop, heappush
from itertools import combinations, combinations_with_replacement, count
from math import isqrt, lcm, prod
from operator import index

import numpy as np

import triple_ceiling as ceiling
import triple_pair_ceiling as refined
import triple_packing as packing
import triple_transversal as transversal
import triple_coupled as coupled
import triple_hull as hull
import triple_frame as frame
import triple_pair_design as design
from check_observed_noise import AXES, TRIPLES, require


# A witness obtained by polishing the two-dimensional minimum eigenspace.
# The integer lower bound and global search do not trust the optimizer.
CANDIDATE = (
    (1026555973, 2479789907, 6038791952, 10822018514, 11364992597, 14556049688, 53711801369),
    (10736302645, 8314154594, 6355127996, 31336563911, 20090024835, 9138977750, 14028848269),
)

# Best in the inner count cube, retained as an independent comparison.
INNER_RECIPE = (
    (1026555962, 2479789912, 6038791956, 10822018525, 11364992588, 14556049695, 53711801362),
    (10736302638, 8314154596, 6355127997, 31336563909, 20090024825, 9138977755, 14028848280),
)


# Proposed from the curvature on the traceless kernel. The exact finite
# comparison in triple_pair_grid checks the larger cube independently.
RECIPE = (
    (1026555970, 2479789908, 6038791953, 10822018521, 11364992600, 14556049703, 53711801345),
    (10736302640, 8314154595, 6355127990, 31336563897, 20090024829, 9138977754, 14028848295),
)


def propose(start=design.PROPOSAL, total=10**11):
    """Polish a double singular value using a 2-by-2 Schur complement.

    At a double minimum the derivative of a single ordered singular value
    need not exist. Use a trace-one PSD multiplier on the entire active plane.
    The Schur complement S of the other 26 modes vanishes at the candidate.
    Solve S=0 and tr(Y dS)=0 for 12 population coordinates, the level and
    two independent entries of Y. These conditions do not assert optimality.
    """
    from scipy.optimize import root

    basis = design.kernel()

    def gram(x):
        rows = x.reshape(2, 6)
        rows = np.column_stack((rows, 1-rows.sum(axis=1)))
        a = np.stack([design.operator(p) for p in rows])
        v = a @ basis
        spread = v.reshape(-1, v.shape[-1])
        # d/dx_j changes the last probability by -1.
        u = design._ENDS / rows[:, None, :]
        w = design._NODE.T / (rows @ design._NODE)[:, :, None]
        log = u[:, :, None] - w[:, None, :]
        da = a[..., None] * (log[..., :-1] - log[..., -1:])
        d = (da.transpose(0, 3, 2, 1) @ v[:, None]).reshape(12, 35, 28)
        m = basis.T @ d
        # Express gains in thousandths for numerical scaling.
        return 500000 * (spread.T @ spread), 500000 * (m + m.transpose(0, 2, 1))

    x0 = np.array([design._normalize(p)[:6] for p in start]).ravel()
    eigen, frame = np.linalg.eigh(gram(x0)[0])
    a, b = frame[:, :2], frame[:, 2:]

    def equations(y):
        g, dg = gram(y[:12])
        g -= y[12]*np.eye(len(g))
        c = a - b @ np.linalg.solve(b.T @ g @ b, b.T @ g @ a)
        s = c.T @ g @ c
        dual = np.array([[y[13], y[14]], [y[14], 1-y[13]]])
        return np.r_[s[0, 0], s[0, 1], s[1, 1],
                     np.einsum('kij,ij->k', c.T @ dg @ c, dual)]

    y = root(equations, np.r_[x0, eigen[0], 0.5, 0.], tol=1e-11).x
    require(np.linalg.norm(equations(y)) < 1e-7 and y[13]*(1-y[13]) > y[14]**2,
            'failed doublet proposal')
    rows = np.rint(y[:12].reshape(2, 6)*total).astype(int)
    rows = np.column_stack((rows, total - rows.sum(axis=1)))
    require(np.all(rows > 0), 'invalid rounded candidate')
    return tuple(tuple(map(int, row)) for row in rows)


def _scaled_system(pair):
    """Column-wise integer scaling keeps Bareiss operands small."""
    p, q = [np.array(list(map(index, row)), dtype=object) for row in pair]
    for x in (p, q):
        require(x.shape == (7,) and min(x) > 0, 'expected positive counts')
    s, t = p @ design._N, q @ design._N
    scale = p.sum()*q.sum()*s*t
    i, j = design._I, design._J
    data = np.vstack([design._PAIR*(p[i]*p[j])[:, None]*(q.sum()*t),
                      design._PAIR*(q[i]*q[j])[:, None]*(p.sum()*s)])
    return scale, data


def _above(system, lower):
    """Exact test for gain > lower, using a bordered matrix.

    Put w=diag(scale) v, H=N diag(scale), and let G be the scaled Gram
    difference. For the first seven (cyclic) columns F, H_F is invertible.
    The leading 14-by-14 block in rows (constraints,F), columns (F,dual)
    is triangular in blocks with determinant det(H_F)^2. Its Schur complement
    is G restricted to H v=0 by solving for v_F. The remaining Bareiss
    pivots thus test Sylvester's criterion on the actual 28D tangent space.
    """
    require(lower >= 0, 'negative gain')
    scale, data = system
    cyclic = [TRIPLES.index(tuple(sorted((i, (i+1) % 7, (i+2) % 7)))) for i in AXES]
    order = cyclic + [i for i in range(35) if i not in cyclic]
    h = (design._N*scale)[:, order]
    gram = lower.denominator**2*(data.T @ data) - np.diag(2*(lower.numerator*scale)**2)
    g = gram[np.ix_(order, order)]
    m = np.block([[h[:, :7], np.zeros((7, 7), dtype=object), h[:, 7:]],
                  [g[:, :7], h.T, g[:, 7:]]])
    previous = 1
    for i in range(len(m)):
        pivot = m[i, i]
        if i < 14:
            require(pivot > 0, 'singular node coordinates')
        elif pivot <= 0:
            return False
        for j in range(i+1, len(m)):
            for k in range(i+1, len(m) if i < 14 else j+1):
                value = pivot*m[j, k] - m[j, i]*m[i, k]
                m[j, k], rem = divmod(value, previous)
                require(rem == 0, 'non-exact Bareiss division')
        if 14 <= i < len(m)-1:
            # Lower triangle only beyond the symmetric Schur block.
            m[i+1, i+2:] = m[i+2:, i+1]
        previous = pivot
    return True


# Coefficients found by linear programming on polynomial coefficients.
# No measurement or candidate pair enters the certificate. For each of
# four quartet types there are three quadratics in upper-triangle order.
FORMS = (
    ((0, 601, 7915, 10067, 0, 22562, 28129, 55109, -26695, 25055),
     (-46, 0, 7697, 9076, 0, 21327, 20030, 57654, -7313, 57152),
     (-926, 451, 6615, 16816, -6547, 42081, 46524, 35370, 54379, -39520)),
    ((0, 0, 20247, 12593, 0, 40000, 26295, 30000, -22978, 17445),
     (245, 4466, 19764, 3207, 4078, 39527, -2147, 30089, -23404, 18196),
     (1851, 4988, 6095, 5606, 6566, 21292, 1778, 26520, -12459, 5766)),
    ((1266, -342, 20000, 15159, 86, 40000, 21240, 30000, -30000, 52500),
     (-6035, -1666, 20000, -4874, 1351, 40000, -18710, 30000, -6297, -13947),
     (-5141, -5501, 20000, -4169, -7001, 42214, 27137, 30000, 50169, -56116)),
    ((3043, 10311, 15280, 7017, 11666, 36649, 5131, 31803, 0, 0),
     (11985, 13831, 5023, -46, 17862, 14352, 71, 13808, -139, 24),
     (10051, 13387, 10728, 1057, 16577, 16855, 0, 13232, 18, 0)),
)
MULTIPLIER = (0, 0, 0, 16292, 40593, 94, 5131, 0, 0, 35476, 81677, 5, 15151, 19895,
              62541, 123245, 0, 15450, 51569, 166160, 1265, 95916, 107011, 0, 86661, 0, 28396, 2094)
FLOOR_DEN = 34
SPREAD_NUM = 19768
SPREAD_DEN = 360000


def _quadratic(coeff, x):
    pairs = combinations_with_replacement(range(len(x)), 2)
    return sum(c*x[i]*x[j] for c, (i, j) in zip(coeff, pairs, strict=True))


def _majorant(forms, f, r, u, v):
    a, b, c = forms
    return r*_quadratic(a, f) + 5*u*_quadratic(b, f) + 6*v*_quadratic(c, f)


def _local_residual(signature, forms, spread_den=SPREAD_DEN):
    # The signature counts members of the top five and top six. Removing u
    # from the top five and v from the top six preserves nonnegative order.
    # x are the four remaining quartet gaps, extra the remaining mass outside.
    *x, u, v, extra = ceiling.variables(7)
    r = sum((i+1)*xi for i, xi in enumerate(x)) + extra
    f = x.copy()
    five, six = signature
    f[five-1] += u
    f[six-1] += v
    p = [sum(f[i:]) for i in range(4)]
    masses = [sum(p)-a for a in p]
    den = prod(masses)
    num = ceiling.Polynomial()
    for i, j in combinations(range(4), 2):
        k, l = sorted(set(range(4)) - {i, j})
        term = p[i]*p[j]*(p[k]-p[l])*masses[i]*masses[j]
        num += term*term
    return _majorant(forms, f, r, u, v)*(den*den) - spread_den*(r+5*u+6*v)*num


def _global_residual(witness, multiplier, floor=FLOOR_DEN, numerator=SPREAD_NUM):
    gaps = ceiling.variables(7)
    p = [sum(gaps[i:]) for i in AXES]
    t, u, v = sum(p), gaps[4], gaps[5]
    r = t - 5*u - 6*v
    m = _quadratic(multiplier, gaps)
    residual = numerator*t*t*t - (floor*(p[5]+p[6])-t)*m
    for q in combinations(AXES, 4):
        signature = (sum(i < 5 for i in q), sum(i < 6 for i in q))
        a, b, c, d = (p[i] for i in q)
        residual -= _majorant(witness[signature], [a-b, b-c, c-d, d], r, u, v)
    return residual


def _rank_coefficient():
    """Exact constants in the rank argument below, before imposing a floor."""
    # Each row of four entries contributes sum a² - (sum a)²/10.
    # At a vertex, replacing one oriented pair (a,b) by (1,0)
    # has worst increment when the other row sums are 3 and 0.
    for a, b in [(Q(0), Q(0)), (Q(1, 2), Q(1, 2))]:
        growth = 1 - a*a - b*b - ((4**2 - (3+a)**2) - b*b)/10
        require(growth > 0, 'invalid orientation bound')
    triangle = sum(n - Q(n*n, 10) for n in range(5))
    # Max of (9s-s²)/10 at s=9/2 for the scaled xy row.
    xy = Q(9**2, 4*10*6**2)
    return (2*triangle/4 + xy)/(4*2)


RANK_SQ = _rank_coefficient()


def _check_projection(n, c):
    """Check ten times the orthogonal projector, including its row formula."""
    require(np.array_equal(n @ n.T, 10*np.eye(7, dtype=object) + 5)
            and np.array_equal(c, 10*np.eye(35, dtype=object) - n.T @ n + 1)
            and not np.any(n @ c) and np.array_equal(c @ c, 10*c)
            and np.trace(c) == 280, 'invalid node projection')


def global_ceiling(forms=FORMS, multiplier=MULTIPLIER):
    """Bound the squared minimum gain of any two probability preparations.

    Sort a preparation p, and write x >= y for the last two entries. Put
    t=sum p, u=p[4]-x, v=x-y, r=t-5u-6v. For each quartet Q let f be
    its descending gaps, including the smallest entry. Its counts among
    the top five and top six determine which two gaps receive u and v.
    The local polynomial check, after clearing the four triple masses,
    proves H_Q = r A(f)+5u B(f)+6v C(f) >= 360000 t S_Q. Globally
    19768 t³ >= sum H_Q + (34(x+y)-t) M for a nonnegative quadratic M.
    Thus x+y >= t/34 implies 360000 S(p) <= 19768 t². If BOTH settings
    meet this floor, apply 140 gain² <= mean S at t=1.

    For the complementary case, work on ker N, N the node incidence.
    Given any other setting q, multiply vectors of the pair-incidence
    kernel by their triple masses at q. This gives >=35-21=14 independent
    directions annihilated by A(q). They remain node-balanced because
    each pair sum vanishes and each node sum is half a sum of pair sums.
    Imposing zero response on the ten bright A(p) rows leaves a subspace
    U of dimension >=4. Here bright means among the first five entries.

    For z in U write R_ij=(A(p)z)_ij/(p_i p_j). In the sum
    sum_j (p_j+p_i/2) R_ij each triple through i contributes z_ijk once,
    hence the sum is zero. At bright i of mass h put D_i=h(R_ix-R_iy).
    The two remaining outputs there are D_i times x(h+2y)/(2(h+x+y))
    and -y(h+2x)/(2(h+x+y)), with absolute sum <= (x+y)/2 by 4xy <=
    (x+y)². D_i has coefficients a_ik=h/(h+x+p_k) and -b_ik=-h/(h+y+p_k)
    on triples ixk and iyk for each other bright k. The ixy term cancels.

    NNᵀ = 10 I + 5 J with inverse I/10 - J/90. Since sum Nc=3 sum c,
    projection of row c onto ker N has squared norm
      ||c||² - (||Nc||² - (sum c)²)/10.
    For D_i, the i term cancels (sum c)². Keeping only x and y terms in
    the subtraction bounds the sum of projected squared norms by F(a)+F(b)
    where F(a)=sum_i [sum_k a_ik² - (sum_k a_ik)²/10]. F is convex by
    Cauchy on four entries. For i<k, a_ik>=a_ki>=0 and a_ik+a_ki<=1.
    Therefore F is bounded by its maximum at product vertices with pairs
    (0,0), (1/2,1/2) or (1,0). Changing either of the first two to (1,0)
    increases F by at least 3/10 or 3/20 respectively: the worst other
    row sums are 3 at i and 0 at k. Thus F(a),F(b) <= 10-30/10 = 7.

    The xy row has five entries xy/(h+x+y) <= (x+y)/6 since h>=x>=y.
    Divide them by this bound. If their sum is s, the projection formula
    yields 9/10 times their sum of squares minus s²/10, bounded by
    (9s-s²)/10 <= 81/40 since each scaled entry lies in [0,1].
    The sum on four orthonormal directions of U is bounded by the trace
    on ker N for each projected row. Divide by four and by two settings:
      gain² <= (14/4 + 81/1440)(x+y)²/8 = 569(x+y)²/1280.
    Strict positivity suffices for the derivation. Boundary cases follow
    by continuity. The polynomial signs and scalar constants are checked
    exactly here. The subspace and convexity arguments above are analytic.
    """
    _check_projection(design._N, design._C)
    return max(RANK_SQ/FLOOR_DEN**2,
               _spread(forms, multiplier, FLOOR_DEN, SPREAD_NUM, SPREAD_DEN))


def _spread(forms, multiplier, floor, numerator, denominator):
    signatures = ((2, 3), (3, 4), (3, 3), (4, 4))
    witness = dict(zip(signatures, forms, strict=True))
    require(all(type(c) is int for block in witness.values() for row in block for c in row)
            and all(type(c) is int for c in multiplier), 'non-integer certificate')
    require(min(multiplier) >= 0, 'negative multiplier')
    for signature, block in witness.items():
        local = _local_residual(signature, block, denominator)
        require(local and all(len(k) == 11 and v >= 0 for k, v in local.items()),
                'negative local coefficient')
    residual = _global_residual(witness, multiplier, floor, numerator)
    require(all(len(k) == 3 and v >= 0 for k, v in residual.items()),
            'negative global coefficient')
    return Q(numerator, denominator*140)


def refined_ceiling(forms=refined.FORMS, multiplier=refined.MULTIPLIER):
    """Check the three closed regimes on the full product of simplices."""
    _check_projection(design._N, design._C)
    spread = _spread(forms, multiplier, refined.FLOOR, refined.NUMERATOR, refined.DENOMINATOR)
    rank, leaves = refined.rank_cover()
    require(0 < refined.FLOOR < refined.CUT and leaves > 0, 'incomplete cover')
    return max(RANK_SQ/refined.CUT**2, rank, spread)


def pair_interval(pair=CANDIDATE, denominator=10**12):
    """Enclose a gain on the 1/denominator grid. Every decision is exact."""
    scale = index(denominator)
    require(scale > 0, 'nonpositive resolution')
    system = _scaled_system(pair)
    # SVD can propose a bin but cannot exclude even one of them. If a
    # singular value rounds to the wrong side, exact bisection still works.
    low, high = 0, 4*scale
    try:
        proposal = int(scale*design._weak(*pair)[0])
    except (OverflowError, ValueError, FloatingPointError, np.linalg.LinAlgError):
        proposal = 0
    for k in (proposal, proposal+1):
        if low < k < high:
            if _above(system, Q(k, scale)):
                low = k
            else:
                high = k
    while high-low > 1:
        k = (low+high)//2
        if _above(system, Q(k, scale)):
            low = k
        else:
            high = k
    return Q(low, scale), Q(high, scale)


def _simplex(sorted_sites):
    # Vertices of the sorted probability simplex are uniform prefixes.
    return tuple(tuple(Q(int(j <= i), i+1) if sorted_sites else Q(int(j == i))
                       for j in AXES) for i in AXES)


def _centre(vertices):
    p = [sum(axis)/len(vertices) for axis in zip(*vertices)]
    d = lcm(*(x.denominator for x in p))
    return tuple(int(d*x) for x in p)


def _split(cell):
    """Bisect a longest Euclidean edge and enclose both max-norm radii."""
    _, k, i, j = max(
        (sum(x*x for x in delta), k, i, j)
        for k, vertices in enumerate(cell) for i, j in combinations(AXES, 2)
        for delta in [tuple(a-b for a, b in zip(vertices[i], vertices[j]))])
    diameter = max(max(axis)-min(axis) for vertices in cell for axis in zip(*vertices))
    vertices = cell[k]
    mid = tuple((a+b)/2 for a, b in zip(vertices[i], vertices[j]))

    def child(v):
        result = list(cell)
        result[k] = vertices[:v] + (mid,) + vertices[v+1:]
        return tuple(result)

    return diameter, child(i), child(j)


def _sqrt_up(value, scale):
    """Upper round onto the requested grid, preserving exact squares."""
    scaled = value * scale**2
    k = isqrt(scaled.numerator // scaled.denominator)
    return Q(k + int(k*k < scaled), scale)


def _radius(cell, pair, diameter):
    """Each shot has its own maximum distance from the certified centre."""
    r2 = sum(max(abs(a-Q(b, sum(row))) for v in vertices
                 for a, b in zip(v, row, strict=True))**2
             for vertices, row in zip(cell, pair, strict=True))
    return min(4*diameter, _sqrt_up(Q(15, 2)*r2, 1+int(16/diameter)))


def _regions(proof):
    """Transport the two local boxes into the first-shot sorted chamber.

    The last site of each ORIGINAL shot is dependent. It cannot be
    dropped after sorting without applying the same permutation to that
    dependence. Intersect the boxes over all possible root positions.
    """
    radius = proof['region']
    locations = proof['probabilities']
    for shots in (locations, locations[::-1]):
        order = sorted(AXES, key=lambda i: sum(shots[0][i]), reverse=True)
        yield tuple(tuple((Q(0), Q(1)) if i == 6 else
                          (row[i][1]-radius, row[i][0]+radius) for i in order)
                    for row in shots)


def _covered(cell, regions):
    # The whole cell must belong to ONE certified convex region.
    return any(all(lo <= v[i] <= hi
                   for vertices, box in zip(cell, region, strict=True)
                   for i, (lo, hi) in enumerate(box) for v in vertices)
               for region in regions)


def _cell_ceiling(cell, rank=RANK_SQ):
    """Bound squared gain before any spectral evaluation or subdivision.

    For each fixed label pair the mass and the absolute contrast are
    convex, so their maxima are attained at vertices. The small-mass
    argument needs one shot only. Contrast needs the SAME labels in
    both shots, with independent maximizing vertices. Use one integer
    scale so these cheap tests do not consume the subdivision budget.
    """
    scale = lcm(*(x.denominator for vertices in cell for v in vertices for x in v))
    a, b = (tuple(tuple(x.numerator*(scale//x.denominator) for x in v) for v in vertices)
            for vertices in cell)
    mass = min(max(v[i]+v[j] for v in vertices)
               for vertices in (a, b) for i, j in combinations(AXES, 2))
    contrast = min(max(abs(v[i]-v[j]) for v in a)**2 + max(abs(v[i]-v[j]) for v in b)**2
                   for i, j in combinations(AXES, 2))
    return min(rank*mass**2, Q(contrast, 64))/scale**2


def _scan(iterations, lower, best, tolerance, regions=(), refute=None, observe=None):
    """Keep an upper bound on every cell not discharged by a local proof."""
    unit = 10**15
    _check_projection(design._N, design._C)
    upper = _sqrt_up(packing.verify(RANK_SQ), unit)
    rank = packing.nested_rank()
    todo = [(-upper, 0, (_simplex(True), _simplex(False)))]
    for iteration in iterations:
        if not todo or -todo[0][0] <= lower + tolerance:
            break
        cap, _, cell = heappop(todo)
        if _covered(cell, regions):
            continue
        ceiling = min(_cell_ceiling(cell, rank), transversal.warped_cap(cell, local_budget=True))
        cap = max(cap, -_sqrt_up(ceiling, unit))
        if -cap <= lower:
            continue
        # One fixed matching must work for all corners before any cell
        # can be dropped. The direction changes with its two endpoints.
        if lower > 0 and transversal.certify(cell, lower) is not None:
            continue
        # Diagnostics have no vote on pruning. Only a strict exact
        # certificate on the whole product permits an exclusion.
        if lower > 0:
            excluded = frame.exclude(cell, lower)
            if observe is not None:
                observe(cell, lower, excluded)
            if excluded or hull.exclude(cell, lower) or coupled.exclude(cell, lower):
                continue
        diameter, left, right = _split(cell)
        scale = 1 + int(1/diameter)
        # If the certified cell fits into the very first grid interval,
        # exact bisection at this resolution cannot improve either end.
        if -cap*scale > 1:
            pair = tuple(map(_centre, cell))
            lo, hi = pair_interval(pair, scale)
            if lo > lower:
                lower, best = lo, pair
            cap = max(cap, -(hi+_radius(cell, pair, diameter)))
        if -cap > lower:
            heappush(todo, (cap, 2*iteration+1, left))
            heappush(todo, (cap, 2*iteration+2, right))
        if refute is not None and lower > refute:
            break
    return best, lower, max(lower, -todo[0][0]) if todo else lower


def audit_optimum(steps, *, observe=None):
    """Look for a strictly superior design or prove globality by exhaustion.

    The lower endpoint of the root enclosure *alone* is used to prune.
    Its upper endpoint is used to certify a counterexample. A small gap,
    a stationary point and an expired budget can never certify equality.
    """
    from triple_pair_local import certify

    require(index(steps) >= 0, 'negative refinement budget')
    proof = certify()
    lo, hi = proof['gain']
    challenger, low, cap = _scan(range(index(steps)), lo, None, 0,
                                 tuple(_regions(proof)), hi, observe)
    status = 'open'
    if low > hi:
        status = 'refuted'
    elif cap <= lo:
        status = 'certified'
    return dict(status=status, challenger=challenger, lower=low, upper=max(hi, cap))


def refine(steps, seed=RECIPE, *, tolerance=0):
    """Certified global bracket at every interruption, convergent as steps grow.

    Sort only p by a simultaneous relabelling. On the closed domain every
    coefficient f is 1-Lipschitz in the max norm: the sum of absolute
    derivatives is (a+b)/(a+b+c)-ab/(a+b+c)^2 <= 1. At a zero denominator
    continuity follows from f<=min(a,b). Each row has five possible
    nonzeros, each column three. The operator norm of a perturbation for
    either shot is therefore <=sqrt(15) times its radius by Cauchy.
    This remains true for the RMS pair and its smallest constrained gain.

    At each full-dimensional cell the barycentres are strictly positive.
    Round the gain interval outwards to width <= diameter. Thus a cell's
    upper bound exceeds its attainable lower bound by at most 5 diameters.
    Along every infinite descent the diameter tends to zero. We choose
    edges by Euclidean length, so every new edge has length at most
    sqrt(3)/2 times the previous maximum by the median identity. Within 42 splits
    all old edges of both simplices are gone or below that threshold.
    Consequently only finitely many nodes can retain a given positive gap.
    No practical polynomial-time complexity claim follows.
    """
    tolerance = Q(tolerance)
    require(tolerance >= 0, 'negative tolerance')
    if steps is None:
        require(tolerance > 0, 'unbounded refinement needs a positive tolerance')
        iterations = count()
    else:
        require(index(steps) >= 0, 'negative refinement budget')
        iterations = range(index(steps))
    lower, _ = pair_interval(seed, 10**15)
    return _scan(iterations, lower, seed, tolerance)


if __name__ == '__main__':
    from argparse import ArgumentParser

    parser = ArgumentParser(description=__doc__)
    parser.add_argument('--search', action='store_true', help='regenerate the candidate')
    parser.add_argument('--steps', type=int, default=0, help='additional global subdivisions')
    parser.add_argument('--audit', action='store_true', help='certify the local root and exclude its orbit')
    args = parser.parse_args()
    if args.search:
        print('rounded stationary point', propose())
    print('rounded gain interval', pair_interval(CANDIDATE, 10**15))
    print('integer recipe', RECIPE)
    print('recipe gain interval', pair_interval(RECIPE, 10**15))
    print('joint squared gain ceiling', packing.verify(RANK_SQ))
    if args.audit:
        print('global audit', audit_optimum(args.steps))
    else:
        print('incumbent and global gain interval', refine(args.steps))
