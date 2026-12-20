"""Line-adapted, six-site perturbations for two arbitrary settings.

Take three disjoint pairs. The eight ways of choosing one site from each
form a cube. Its twelve edges are the only responding rows, one per fixed
choice from two of the pairs. Use alternating signs times the sum of the
endpoint triple masses. The direction varies with the underlying chord.
Only the matching, not a particular 35-vector, is fixed across a cell.
"""
from fractions import Fraction as Q
from itertools import combinations, product
from math import lcm

from check_observed_noise import AXES, TRIPLES, require
from triple_noise_contracts import matchings


def _edges(matching):
    ids = tuple(TRIPLES.index(tuple(sorted(t))) for t in product(*matching))
    return tuple((ids[i], ids[i+bit]) for bit in (1, 2, 4)
                 for i in range(8) if not i & bit)


CUBES = tuple((o, m, _edges(m)) for o in AXES
              for m in matchings([i for i in AXES if i != o]))


def _counts(cell):
    require(len(cell) == 2 and all(cell), 'two nonempty sets of vertices required')
    require(all(len(row) == 7 and all(type(v) in (int, Q) and v >= 0 for v in row)
                and sum(row) == 1 for side in cell for row in side), 'expected exact probabilities')
    scale = lcm(*(v.denominator for side in cell for row in side for v in row))
    return scale, tuple(tuple(tuple(v.numerator*(scale//v.denominator) for v in row)
                              for row in side) for side in cell)


def warped_cap(cell, *, local_budget=False):
    """Squared gain cap for two convex hulls, including their interiors.

    Bound each product Δ*S by its symmetrized quadratic Bernstein hull.
    Looking only at the diagonal (the original vertices) is not sound.
    """
    scale, groups = _counts(cell)

    def extent(group, u, v, height):
        data = [(p[u]-p[v], height-p[u]-p[v]) for p in group]
        return max(abs(x*t+y*s) for i, (x,s) in enumerate(data) for y,t in data[i:])

    def bound(u, v):
        # The centred proof uses only these four sites at a time.
        # Choose ONE budget for both shots and all vertices. A smaller
        # local height must be paid for in the denominator as well.
        height = scale
        if local_budget:
            spectators = [i for i in AXES if i not in (u,v)]
            height = max(p[u]+p[v]+sum(sorted(p[i] for i in spectators)[-2:])
                         for group in groups for p in group)
        return Q(sum(extent(group,u,v,height)**2 for group in groups),height**2)
    return min(bound(u,v) for u,v in combinations(AXES,2))/(256*scale**2)


def _mass(row):
    return tuple(row[i]+row[j]+row[k] for i,j,k in TRIPLES)


def _corners(cell):
    scale, (a, b) = _counts(cell)
    def compile_row(row):
        return _mass(row), tuple(scale-v for v in row)
    return [(p, q, tuple(32*((x+y)*scale)**2 for x,y in zip(r,s,strict=True)))
            for (p,r),(q,s) in product(map(compile_row,a), map(compile_row,b))]


def _minor_sum(p, q, edges):
    return sum((p[i]*q[j]-p[j]*q[i])**2 for i,j in edges)


def certify(cell, threshold):
    """Find a single matching covering the entire family below threshold.

    For fixed opposite endpoint, the vector of minors and the supported
    mass h are affine. The norm is convex. Iterate over the two factors,
    so a strict vertex certificate extends to the whole product. This
    includes any two positions on every resulting chord. A zero lower
    bound on h is inconclusive, never a certificate.
    """
    require(type(threshold) is Q and threshold > 0, 'expected a positive rational threshold')
    corners = _corners(cell)
    n, d = threshold.numerator**2, threshold.denominator**2
    for o, matching, edges in CUBES:
        if all(d*_minor_sum(p, q, edges) < n*den[o] for p,q,den in corners):
            return matching
    return None


def bound(cell, matching):
    """Worst corner quotient for a declared matching, or None if h can vanish."""
    o, edges = next(((i,e) for i,m,e in CUBES if m == matching), (None,None))
    require(o is not None, 'expected three disjoint pairs in canonical order')
    corners = _corners(cell)
    if any(not den[o] for _,_,den in corners):
        return None
    return max(Q(_minor_sum(p,q,edges),den[o]) for p,q,den in corners)


def tube(radius):
    """Uniform squared cap around *any* zero-minor chord by convex mixing.

    The two arbitrary added rows need not share the original supports.
    At pure sites the minor vector vanishes when one site is omitted
    and otherwise has norm at most two. Check these premises over Z.
    """
    require(type(radius) is Q and 0 <= radius <= 1, 'invalid mixture')
    pure = [_mass(tuple(int(i == j) for j in AXES)) for i in AXES]
    require(len(CUBES) == len({m for _,m,_ in CUBES}) == 105, 'incomplete census')
    for o,_,edges in CUBES:
        for i,j in product(AXES, repeat=2):
            value = _minor_sum(pure[i],pure[j],edges)
            require(value == (0 if o in (i,j) or i == j else 4),
                    'incorrect pure-site minor norm')
    return radius**2/8


def parabola(a, radius):
    """Full chords clipped at their two simplex facets, then moved in them."""
    from triple_chord import _chord
    require(type(radius) is Q and 0 <= radius <= 1, 'invalid simplex radius')
    p = tuple(Q(a+3*i*i,7*a+420) for i in range(1,8))
    q = tuple(Q(i,28) for i in range(1,8))
    return tuple(tuple(tuple((1-radius)*x+radius*(i == j) for i,x in enumerate(row))
                       for j in AXES if row[j]) for row in _chord(p,q))


if __name__ == '__main__':
    print('Universal squared tube bound:', tube(Q(141, 100000)))
    for a in (28,34,52,322):
        cell = parabola(a, Q(1,400))
        m = certify(cell,Q(499,10**6))
        print(a, m, bound(cell,m) if m else 'open')
