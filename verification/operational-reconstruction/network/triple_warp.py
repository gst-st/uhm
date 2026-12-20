"""A population-dependent bound for the antisymmetric two-site direction.

Use the witness of triple_joint_ceiling. Its five zero equations in each
shot allow an arbitrary centre R(c,k) for each cross row. Put

    S = total mass outside the two selected sites a,b
    R(c,k) = (2c + max(S,2k)) / (2(c+S)(c+k)).

In particular R=1/(c+S) when the row's spectator k holds at least half
the remaining mass. Importantly R is independent of the other spectator.

For i,j spectator masses, s=i+j, t=(a+b)/2, T=a+b+S, let

    C = (ij/((a+s)(b+s)))²
        + sum_{c=a,b; k=i,j} (ck(1/(c+s)-R(c,k))/(t+s))².

The four polynomial checks below prove 16 T² C <= S². For T=1 the
squared contrast (b-a)² times S² is (phi(b)-phi(a))², phi(x)=x(1-x).
Consequently the same two-site direction gives

    64 gamma² <= (phi(p_u)-phi(p_v))² + (phi(q_u)-phi(q_v))².

With sharp=True, put m=max(S,2k) and let d be the other selected
mass opposite c. Use the row centre

    R(c,k) = [2c + m + (2S-m)d/(5(d+S))] / [2(c+S)(c+k)].

This still depends only on the selected pair, the spectator k and S.
The same four cones prove 16 (T²+2ab) C <= S² with this centre.
Thus the contribution of this shot to the upper bound on 64 gamma²
is (b-a)² S²/(T²+2ab). More generally S can be any common upper
bound on i+j over the spectator pairs, since the proof only uses
S >= i+j and the same row centre for every neighbour of k.

The coefficient 2 of ab is sharp for this scalar inequality. Taking
i=j=S/2 by continuity, the first square alone requires, for coefficient h,
T²+h ab <= (a+S)²(b+S)²/S² = T²+2ab T/S+(ab/S)².
With S fixed and a=b tending to zero, h <= 2 follows. This limit
concerns the scalar bound and does not assert attainability of the gain.

All divisions are on positive preparations. The gain bound on the closed
simplex follows by continuity, including cases where a denominator vanishes.
"""
from itertools import product

from triple_joint_ceiling import add, prod


def cone(large, high):
    """Return a,b,i,j,S as integral linear forms in five nonnegative gaps.

    Order a<=b and i<=j. Write d=j-i, r=S-i-j, m=min(d,r).
    The first split orders d and r, since d>=r iff 2j>=S. The second
    orders a and m. Thus the inverse coordinates of every point are
    |a-m|, b-a, i, |d-r|, min(a,m). Both walls are included.
    """
    delta, gap, i, step, base = (tuple(int(x == y) for x in range(5)) for y in range(5))
    a, m = (add(base, delta), base) if high else (base, add(base, delta))
    d, r = (add(m, step), m) if large else (m, add(m, step))
    j = add(i, d)
    return a, add(a, gap), i, j, add(i, j, r)


def residual(large, high, multiplier=16, *, sharp=False):
    """Clear S² - multiplier (T² + h ab) C with h=0 or h=2.

    The sharper centre needs an additional factor 25 in the common
    squared denominator. Both expansions have degree 20.
    """
    a, b, i, j, S = cone(large, high)
    s, T = add(i, j), add(a, b, S)
    den = (add(a, s), add(b, s), add(a, b, s, s), add(a, S), add(b, S),
           add(a, i), add(a, j), add(b, i), add(b, j))
    scale = 25 if sharp else 1
    out = {e: scale*n for e, n in prod(*((den + (S,))*2)).items()}
    metric = (((T, T), 1), ((a, b), 2)) if sharp else (((T, T), 1),)

    def subtract(factors, weight):
        for pair, coefficient in metric:
            for e, n in prod(*(factors + pair)).items():
                out[e] = out.get(e, 0) - multiplier*weight*coefficient*n

    subtract((den[2:] + (i, j))*2, scale)
    for row, c in enumerate((a, b)):
        for col, k in enumerate((i, j)):
            # 2i<=S in both regions. Only j can switch branches.
            peak = add(j, j) if large and col == 1 else S
            # The 2 in the centre cancels against 1/(t+s). With
            # the sharper centre, (d+S) is also in this denominator.
            excluded = (row, 2, 3+row, 5+2*row+col)
            if sharp:
                excluded += (4-row,)
            other = tuple(f for index, f in enumerate(den) if index not in excluded)
            common = (other + (c, k))*2
            x, y = (add(c, S), add(c, k)), (add(c, c, peak), add(c, s))
            # Expand (2x-y)² or (10x-5y-z)² after extending x and y.
            if sharp:
                d = (b, a)[row]
                x += (add(d, S),)
                y += (add(d, S),)
                z = (add(S, S, tuple(-n for n in peak)), d, add(c, s))
                subtract(common+x+z, -20)
                subtract(common+y+z, 10)
                subtract(common+z+z, 1)
            subtract(common+x+x, 4*scale)
            subtract(common+x+y, -4*scale)
            subtract(common+y+y, scale)
    return out


def verify(*, sharp=False):
    """Return the positive coefficient count on each of the four cones."""
    counts = []
    for large, high in product((True, False), repeat=2):
        coefficients = residual(large, high, sharp=sharp)
        if not coefficients or min(coefficients.values()) < 0:
            raise ArithmeticError(('invalid population bound', large, high))
        counts.append(sum(n > 0 for n in coefficients.values()))
    return tuple(counts)


if __name__ == '__main__':
    print('Positive coefficients per cone:', verify())
