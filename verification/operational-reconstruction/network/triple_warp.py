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


def residual(large, high, multiplier=16):
    """Expand S² - multiplier T² C after clearing squared denominators."""
    a, b, i, j, S = cone(large, high)
    s, T = add(i, j), add(a, b, S)
    den = (add(a, s), add(b, s), add(a, b, s, s), add(a, S), add(b, S),
           add(a, i), add(a, j), add(b, i), add(b, j))
    out = prod(*((den + (S,))*2))

    def subtract(factors, weight):
        for e, n in prod(*factors).items():
            out[e] = out.get(e, 0) - multiplier*weight*n

    subtract((den[2:] + (T, i, j))*2, 1)
    for row, c in enumerate((a, b)):
        for col, k in enumerate((i, j)):
            # 2i<=S in both regions. Only j can switch branches.
            peak = add(j, j) if large and col == 1 else S
            # The numerator in the centred difference is
            # 2(c+S)(c+k) - (2c+peak)(c+s). The factor 2 cancels
            # against 1/(t+s). Expand the square over the integers.
            excluded = (row, 2, 3+row, 5+2*row+col)
            other = tuple(f for index, f in enumerate(den) if index not in excluded)
            common = (other + (T, c, k))*2
            x, y = (add(c, S), add(c, k)), (add(c, c, peak), add(c, s))
            subtract(common+x+x, 4)
            subtract(common+x+y, -4)
            subtract(common+y+y, 1)
    return out


def verify():
    """Return the positive coefficient count on each of the four cones."""
    counts = []
    for large, high in product((True, False), repeat=2):
        coefficients = residual(large, high)
        if not coefficients or min(coefficients.values()) < 0:
            raise ArithmeticError(('invalid population bound', large, high))
        counts.append(sum(n > 0 for n in coefficients.values()))
    return tuple(counts)


if __name__ == '__main__':
    print('Positive coefficients per cone:', verify())
