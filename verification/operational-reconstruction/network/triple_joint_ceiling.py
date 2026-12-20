"""Joint covariance upper bound from an antisymmetric pair of sites.

The certificate needs no observations, candidate point or interval floats.
For positive preparations, fix two sites u,v and work on the ten edges ij
among the five remaining sites. In each shot put a=p_u, b=p_v, t=(a+b)/2.
Solve the ten homogeneous equations sum_j x_ij/(t+p_i+p_j)=0, one per site
and shot. The sum weighted by t/2+p_i is sum x_ij=0 in BOTH shots, so the
rows are dependent. Choose a nonzero solution. The triple vector z with
z_uij=x_ij, z_vij=-x_ij and zeros elsewhere is then node-balanced.

For one edge, write i,j also for its masses, s=i+j, S=1-a-b, and
r(c,k)=(2c+S)/(2(c+S)(c+k)). The internal output is
(b-a)ij x_ij/((a+s)(b+s)). The cross output for u,i is
(t-a) a i sum_j x_ij [1/(a+s)-r(a,i)]/(t+s)
by the zero equations, and similarly for v. Cauchy over the FOUR possible
neighbours gives ||A(p) z||² <= sum x_ij² B(a,b,i,j) where

  B = (b-a)² [(ij/((a+s)(b+s)))²
      + sum_{c=a,b; k=i,j} (ck[1/(c+s)-r(c,k)]/(t+s))²].

If u,v are in the same bin in each shot and 16B <= L² in that bin,
then gamma² <= (L_p²+L_q²)/64, including equal exposure and ||z||²=2 sum x².
There are seven sites and only 3x2 bin pairs. The final uniform result
extends by continuity from the interior of both simplices.
"""
from fractions import Fraction as Q
from itertools import combinations, pairwise


SCALE = 1000
BINS = (((0, 93, 220, 1000), 85), ((0, 143, 1000), 123))


BOUND = Q(sum(limit**2 for _, limit in BINS), 64*SCALE**2)


def cells(lo, hi):
    """Cover lo <= a <= b <= hi, 0 <= i <= j, i+j <= 1-a-b.

    Return vertices with common integer scale 2*SCALE. For an ordinary
    bin the base triangle (a,b) has a spectator triangle (i,j) scaled
    by S=1-a-b over each vertex. To see why the six staircase simplices
    cover, take base barycentric weights alpha_r and spectator weights
    beta_c for (i,j)/S. Couple row totals alpha_r*S_r to column totals
    S*beta_c greedily in order. The support is a monotone path. Divide
    each row by S_r to get convex weights on the corresponding vertices.
    """
    if not 0 <= lo < hi <= SCALE or 2*lo >= SCALE:
        raise ValueError('invalid bin')
    if hi == SCALE:
        # The fibre over each endpoint of a+b=1 collapses to zero.
        # The resulting simplex is the join of one spectator triangle
        # and that edge. Bisect an edge to tighten the sign certificate.
        x, y = 2*lo, SCALE-2*lo
        vertices = [(x, x, 0, 0), (x, x, 0, 2*y), (x, x, y, y),
                    (x, x+2*y, 0, 0), (SCALE, SCALE, 0, 0)]
        midpoint = (x, x+y, 0, y)
        for slot in (1, 3):
            half = vertices.copy()
            half[slot] = midpoint
            yield half
        return
    if 2*hi >= SCALE:
        raise ValueError('ordinary bin must lie below one half')
    base = ((lo, lo), (lo, hi), (hi, hi))
    for steps in combinations(range(4), 2):
        r = c = 0
        vertices = []
        for k in range(5):
            a, b = base[r]
            S = SCALE-a-b
            i, j = ((0, 0), (0, 2*S), (S, S))[c]
            vertices.append((2*a, 2*b, i, j))
            if k in steps:
                r += 1
            else:
                c += 1
        yield vertices


def add(*forms):
    return tuple(map(sum, zip(*forms, strict=True)))


def neg(form):
    return tuple(-n for n in form)


def prod(*factors):
    """Multiply integral linear forms in five barycentric variables."""
    # Packed exponent vectors. Degree 20 is strictly below radix 32.
    if len(factors) > 20:
        raise ValueError('unexpected degree')
    p = {0: 1}
    for factor in factors:
        q = {}
        for k, n in enumerate(factor):
            if not n:
                continue
            shift = 1 << (5*k)
            for exponent, coeff in p.items():
                key = exponent + shift
                q[key] = q.get(key, 0) + n*coeff
        p = q
    return p


def residual(cell, limit):
    """Homogenize (limit/SCALE)^2 - 16B, clearing squared denominators."""
    a, b, i, j = zip(*cell, strict=True)
    one = (2*SCALE,)*5
    S = add(one, neg(a), neg(b))
    return _clear(a, b, i, j, S, (one, one), (add(b, neg(a)),), limit, SCALE)


def contrast(multiplier=16):
    """Clear 1 - multiplier * B/(b-a)^2 as a homogeneous form of degree 18.

    The five variables are a, b-a, i, j-i and S-i-j. The polynomial
    coefficient test bounds the bracket in B even at a=b. No division
    by a possibly vanishing contrast is needed in the implication.
    """
    a, gap, i, step, rest = (tuple(int(x == y) for x in range(5)) for y in range(5))
    b, j = add(a, gap), add(i, step)
    return _clear(a, b, i, j, add(i, j, rest), (), (), 1, 1, multiplier)


def _clear(a, b, i, j, S, homogenize, delta, limit, scale, multiplier=16):
    s = add(i, j)
    T = add(a, b, s, s)
    den = (add(a, s), add(b, s), T, add(a, S), add(b, S),
           add(a, i), add(a, j), add(b, i), add(b, j))
    out = {e: limit**2*n for e, n in prod(*(den*2+homogenize)).items()}

    def take(factors, weight):
        for e, n in prod(*factors).items():
            out[e] = out.get(e, 0) - multiplier*scale**2*weight*n

    take((den[2:] + delta + (i, j))*2, 1)
    # 2(c+S)(c+k) - (2c+S)(c+s) = c(S-2h) + S(k-h), where h is
    # the other spectator. The 2 from t+s=T/2 cancels. Expand (x+y)^2.
    for m, c in enumerate((a, b)):
        for l, (k, h) in enumerate(((i, j), (j, i))):
            other = tuple(f for idx, f in enumerate(den)
                          if idx not in (m, 2, 3+m, 5+2*m+l))
            x = (c, add(S, neg(h), neg(h)))
            y = (S, add(k, neg(h)))
            common = (other + delta + (c, k))*2
            take(common+x+x, 1)
            take(common+x+y, 2)
            take(common+y+y, 1)
    return out


def covered_fraction(gap=Q(141, 50000), *, dimension=5):
    """Lower bound for two endpoint facets (5) or the full input product (6).

    For one specified site pair, the probability of a contrast <= gap on
    a uniform n-simplex is 1-(1-gap)^n. If both coordinates are bright,
    subtract gap from the larger one in either of the two disjoint tails.
    If one is fixed dark only one tail remains, with the same total volume.

    Two different tested pairs form a forest with two edges. Root at the
    dark coordinate if present. The two children are free coordinates.
    Omit a bright coordinate outside the forest and integrate first over
    the two children, leaves first. Each interval has length <= 2*gap.
    The other n-2 free coordinates have joint volume <= 1/(n-2)!, while
    the full simplex has volume 1/n!. Hence an overlap <= 4*n*(n-1)*gap².
    The two factors are independent. Apply two-term inclusion-exclusion
    over the 21 choices of the common site pair.
    """
    if type(gap) is not Q or not 0 < gap < 1:
        raise ValueError('expected a positive rational gap below one')
    if type(dimension) is not int or dimension not in (5, 6):
        raise ValueError('expected a facet or the full simplex')
    polynomial = contrast()
    if not polynomial or min(polynomial.values()) < 0:
        raise ArithmeticError('unverified contrast')
    n = dimension
    return gap**2/32, 21*(1-(1-gap)**n)**2 - 210*(4*n*(n-1)*gap**2)**2


def verify():
    """Check the two covers and all degree-20 coefficient signs over Z."""
    if (len(BINS) != 2 or (len(BINS[0][0])-1)*(len(BINS[1][0])-1) >= 7
            or SCALE % 2):
        raise ArithmeticError('invalid pigeonhole partition')
    for cuts, limit in BINS:
        if cuts[0] != 0 or cuts[-1] != SCALE or not 0 < limit <= SCALE:
            raise ArithmeticError('incomplete cover')
        for lo, hi in pairwise(cuts):
            for cell in cells(lo, hi):
                p = residual(cell, limit)
                if not p or min(p.values()) < 0:
                    raise ArithmeticError(('negative coefficient', cell, limit))
    return BOUND


if __name__ == '__main__':
    print('Squared gain bound:', verify())
    for n in (5, 6):
        print(n, 'Contrast squared cap and covered fraction lower bound:', covered_fraction(dimension=n))
