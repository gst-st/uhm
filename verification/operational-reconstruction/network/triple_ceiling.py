"""Integer coefficient certificate for the sharp design ceiling.

For seven nonnegative populations in decreasing order, write t=sum p,
u=p[4]-p[5], r=t-5u. For each four-subset Q let a>=b>=c>=d be its
populations and f=(a-b,b-c,c-d,d). With m=|Q intersect top five|-1,
f[m]>=u. The certificate is a homogeneous cubic majorant

    H_Q = r A_m(f) + 5u B_m(f) >= 360 t S_Q,

where S_Q sums the six squared differences of pair coefficients for Q.
The quadratic coefficients were sought by linear inequalities on
polynomial coefficients, without measurements. No numerical solver or
rounded arithmetic is used to check them. The global certificate is
24 t^3 >= sum_Q H_Q, with a strict remainder off the five-site ray.
"""
from collections import Counter
from itertools import combinations, combinations_with_replacement
from math import prod

# Upper triangular order 00 01 02 03 11 12 13 22 23 33.
MAJORANTS = (
    ((0, 1, 11, 11, 0, 28, 27, 44, -31, 14),
     (0, 0, 10, 14, 0, 28, 33, 44, -43, -16)),
    ((0, 0, 20, 13, 0, 40, 28, 30, -19, 11),
     (-4, -1, 20, 0, 1, 40, -23, 30, -25, 20)),
    ((0, 3, 12, 12, 6, 34, 14, 35, 0, 0),
     (11, 13, 2, 0, 14, 10, 0, 14, 0, 0)),
)


class Polynomial(dict):
    """Sparse commutative polynomials over Z, keyed by sorted variable indices."""

    def __add__(self, other):
        if isinstance(other, int):
            other = Polynomial({(): other})
        result = Polynomial(self)
        for key, value in other.items():
            result[key] = result.get(key, 0) + value
        return result

    __radd__ = __add__

    def __sub__(self, other):
        return self + (-1) * other

    def __mul__(self, other):
        if isinstance(other, int):
            return Polynomial({k: other * v for k, v in self.items() if other * v})
        acc = Counter()
        for a, x in self.items():
            for b, y in other.items():
                acc[tuple(sorted(a + b))] += x * y
        return Polynomial({k: v for k, v in acc.items() if v})

    __rmul__ = __mul__


def variables(n):
    return [Polynomial({(i,): 1}) for i in range(n)]


def majorant(m, f, r, u, witness):
    def quadratic(coeff):
        pairs = combinations_with_replacement(range(4), 2)
        return sum(c * f[i] * f[j] for c, (i, j) in zip(coeff, pairs, strict=True))

    a, b = witness[m - 1]
    return r * quadratic(a) + 5 * u * quadratic(b)


def local_residual(m, witness):
    # x are the Q gaps after removing u from every top-five coordinate.
    # extra is the sum of the remaining three populations after that removal.
    *x, u, extra = variables(6)
    r = sum((i + 1) * xi for i, xi in enumerate(x)) + extra
    f = x.copy()
    f[m] += u
    p = [sum(f[i:]) for i in range(4)]
    masses = [sum(p) - a for a in p]
    denominator = prod(masses)
    numerator = Polynomial()
    for i, j in combinations(range(4), 2):
        k, l = sorted(set(range(4)) - {i, j})
        # Clearing the two masses omitting k and l leaves factors i and j.
        term = p[i] * p[j] * (p[k] - p[l]) * masses[i] * masses[j]
        numerator += term * term
    return majorant(m, f, r, u, witness) * denominator * denominator - 360 * (r + 5*u) * numerator


def global_residual(witness):
    gaps = variables(7)
    p = [sum(gaps[i:]) for i in range(7)]
    u = gaps[4]
    t = sum(p)
    bound = 24 * t * t * t
    for q in combinations(range(7), 4):
        m = sum(i < 5 for i in q) - 1
        a, b, c, d = (p[i] for i in q)
        bound -= majorant(m, [a-b, b-c, c-d, d], t-5*u, u, witness)
    return bound


def verify(witness=MAJORANTS):
    counts = []
    for m in (1, 2, 3):
        p = local_residual(m, witness)
        if not p or any(len(k) != 11 or v < 0 for k, v in p.items()):
            raise ArithmeticError(('local majorant', m, min(p.items(), key=lambda it: it[1])))
        counts.append(sum(v > 0 for v in p.values()))
    q = global_residual(witness)
    if any(len(k) != 3 or v < 0 for k, v in q.items()):
        raise ArithmeticError(('global upper bound', min(q.items(), key=lambda it: it[1])))
    if q.get((4,)*3, 0) or any(q.get((i,)*3, 0) <= 0 for i in range(7) if i != 4):
        raise ArithmeticError('missing strictness or wrong equality ray')
    gaps = variables(7)
    t = sum((i + 1)*g for i, g in enumerate(gaps))
    margin = 7*q - 716*t*t*gaps[-1]
    if any(v < 0 for v in margin.values()):
        raise ArithmeticError('invalid positive floor correction')
    return {'positive_local_coefficients': counts,
            'positive_global_coefficients': sum(v > 0 for v in q.values())}


if __name__ == '__main__':
    print(verify())
