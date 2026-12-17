"""Orders of loss of observability along polynomial preparation families.

Use positive, pairwise distinct weights q and unnormalized p_i=1+t*q_i**d.
Rescaling either shot to unit mass only multiplies its response by a
nonvanishing continuous scalar near t=0. For d=2,...,6 the least gain
is Theta(|t|**k) as t -> 0, with k=4,3,2,2,2 respectively. The constants
depend on q. This is a degeneracy result, not a global maximum test.

1. Let U=ker N and V=ker P for node and pair incidence. For a positive row
r put D_r=diag(N^T r). As in triple_pair_explore, ker A(r)=D_r V inside U.
In fixed bases form F=det[D_p W,D_q W,N^T] with W spanning V. The appended
node columns are a fixed invertible complement. The coefficient of t^j
is alternating in q: a site transposition swaps ten pairs of triples,
induces two copies of a basis change on V, and swaps two node columns.
Its degree is 14+d*j. Divisibility by the degree-21 Vandermonde gives
j >= ceil(7/d) for any nonzero term. After division, the first possible
coefficient is symmetric of degree d*j-7. The exact evaluation matrices
below are nonsingular on the full monomial symmetric basis in that degree;
all nonzero coefficients have one sign. This proves nonvanishing for
every positive distinct q, not just the interpolation points.

2. At t=0 the common kernel has dimension one. A common vector is D_q z
for a symmetric hollow triple array z with contractions by 1 and q zero:
Pz=0 and P D_q z=0. Write alpha_i=(q_i-q_7)/(q_6-q_7), beta=1-alpha.
Scale z_ijk by c_i*c_j*c_k, c_i=alpha_i except c_7=1. The new contractions
are by alpha/c=(1,...,1,0) and beta/c=(v_1,...,v_5,0,1) with distinct
nonzero v_i. Continue writing z for the scaled tensor. On the first six
sites, set H_ij=z_ij6. This symmetric hollow 5x5 matrix has H1=0, and
z_ijk=-H_lm for complementary subsets of the first five sites. Indeed
these entries solve the internal pair equations and the five-site
pair-triple incidence is invertible (P P^T=I+E^T E, E node-edge incidence).
The second contraction fixes every z_ij7. Applying it also at i7 forces
sum_{j<k<=5} v_j v_k z_ijk=0. With u_i=1/v_i this gives
sum_{l<m, l,m!=i} u_l u_m H_lm=0 for every i<=5. Summing counts each
term three times, so the total sum is zero and Hu=0.

The map H -> (H1,Hu) has rank nine. Any dual relation satisfies
a_i+a_j+b_i u_j+b_j u_i=0 on each edge. Subtract the equations for
ik and jk. The three remaining b_k lie on a line in u_k with slope
-(b_i-b_j)/(u_i-u_j). Thus every triple is collinear, and the common
slope equals its negative. Only constant b and a=-b*u remain. This
bounds the common kernel by one dimension; F(0)=0 supplies the lower bound.

3. Let X,Y be orthonormal frames of D_p V,D_q V in U. Passage to these
frames is boundedly invertible locally (both D's are positive). At t=0
[X,Y] has rank 27, so its smallest singular value is comparable to |F|
by the product formula. The response of each shot is uniformly comparable
to distance from its kernel since its rank stays 14. The sum of squared
distances has matrix 2I-XX^T-YY^T. The spectrum of XX^T+YY^T equals that
of the block Gram matrix with diagonal I and off-diagonal X^T Y, namely
1 +/- singular values of X^T Y. Reflection about 1 preserves this spectrum.
Hence the least gain is comparable to the smallest singular value of [X,Y].

4. More generally the transverse perturbations of the uniform row modulo
span{1,q} have basis q^2,...,q^6 by the ordinary Vandermonde determinant.
For p=1+t sum x_i q^i normalize the t^2 coefficient by C times the
Vandermonde, where C is chosen so that H_44=6 sum q_i. Then
  [t^2] F/(C Vandermonde) = x^T H x,
  det H = -(9261/256) sum(q_i-mean)^2 sum(q_i-mean)^3.
The first four basis vectors have a nondegenerate restriction of signature
(2,2): the upper left 2x2 block is zero and the connecting block has
nonzero anti-diagonal and upper-left entry zero. The remaining sign changes
at zero third central moment, where the quadratic form has a one-dimensional
radical. This is about order of sensitivity near the singular preparation.
It does not add a second exact invisible direction at t=0.

At q=(1,...,7), the radical gives a symmetric perturbation of p modulo
the two affine directions. A separate interpolation in t checks that
the first nonzero term on this specific line has order three.
"""
from fractions import Fraction
from itertools import combinations, permutations
from math import comb, lcm, prod

import numpy as np

import triple_pair_design as design
from check_observed_noise import require


def _echelon(rows):
    """Integer Bareiss pivots and determinant (zero for deficient rank)."""
    a = np.asarray(rows, dtype=object).copy()
    previous = sign = 1
    pivots = []
    for j in range(a.shape[1]):
        i = len(pivots)
        found = next((k for k in range(i, len(a)) if a[k, j]), None)
        if found is None:
            continue
        if found != i:
            a[[found, i]] = a[[i, found]]
            sign = -sign
        p = a[i, j]
        delta = p*a[i+1:, j+1:] - a[i+1:, j, None]*a[i, None, j+1:]
        quotient = delta//previous
        require(np.all(quotient*previous == delta), 'inexact determinant division')
        a[i+1:, j+1:] = quotient
        pivots.append(j)
        previous = p
    return pivots, sign*previous if len(pivots) == len(a) else 0


def _frame():
    # 720 times the orthogonal projector onto ker P.
    p, e = design._PAIR.astype(object), design._ENDS.astype(object)
    m = 240*np.eye(21, dtype=object) - 30*e@e.T + 8
    require(np.array_equal(p@p.T@m, 720*np.eye(21, dtype=object)), 'pair rank')
    k = 720*np.eye(35, dtype=object) - p.T@m@p
    w = k[:, _echelon(k)[0]]
    require(w.shape == (35, 14) and not np.any(p@w), 'pair kernel')
    return w


def _partitions(n, high=6):
    if n == 0:
        yield ()
    for i in range(min(n, high), 0, -1):
        for rest in _partitions(n-i, i):
            yield (i,)+rest


def _monomial(q, partition):
    indices = set(permutations(partition+(0,)*(7-len(partition))))
    return sum(prod(x**i for x, i in zip(q, powers)) for powers in indices)


def _lead(w, q, d, k):
    # F has degree <=14 in t, F/t^k degree <=14-k. Recover its constant
    # term by the vanishing (15-k)-th forward difference from t=0.
    n = design._N
    u = np.array(q, dtype=object)
    second = (u@n)[:, None]*w
    result = Fraction()
    for t in range(1, 16-k):
        first = ((1+t*u**d)@n)[:, None]*w
        det = _echelon(np.column_stack((first, second, n.T)))[1]
        result += Fraction((-1)**(t-1)*comb(15-k, t)*det, t**k)
    return result / prod(b-a for a, b in combinations(q, 2))


def _scaled_inverse(a):
    """Fraction-free Gauss-Jordan. Check the final inverse independently."""
    eye = np.eye(len(a), dtype=object)
    m = np.column_stack((a, eye))
    scale = 1
    for i in range(len(a)):
        j = next(j for j in range(i, len(a)) if m[j, i])
        m[[i, j]] = m[[j, i]]
        pivot = m[i, i]
        row = m[i].copy()
        m = (pivot*m - m[:, i, None]*row)//scale
        m[i] = row
        scale = pivot
    inv = m[:, len(a):]
    require(scale != 0 and np.array_equal(inv@a, scale*eye), 'inverse check failed')
    return inv, scale


def _quad(w, q):
    """Normalized second-order coefficient for p=1+t sum x_i q^i, i=2..6.

    Permute to an invertible leading block A and eliminate it. The scalar
    Schur complement has zero constant and linear terms. If L,R are the
    left and right null vectors, variations E_i therefore have quadratic
    coefficient proportional to the symmetrization of
    -L E_i[:, :-1] inv(A) E_j[:-1, :] R. The common factor including
    determinant signs is fixed by the already proved fourth-power law.
    """
    n = design._N
    u = np.asarray(q, dtype=object)
    base = np.column_stack((3*w, (u@n)[:, None]*w, n.T))

    def order(a):
        pivots = _echelon(a)[0]
        require(len(pivots) == 34, 'expected a single null direction')
        return pivots + list(set(range(35))-set(pivots))

    ix = np.ix_(order(base.T), order(base))
    m = base[ix]
    inv, scale = _scaled_inverse(m[:-1, :-1])
    left = np.r_[-m[-1, :-1]@inv, scale].astype(object)
    right = np.r_[-inv@m[:-1, -1], scale].astype(object)
    require(not np.any(left@m) and not np.any(m@right), 'null vector check failed')
    ls, rs = [], []
    for degree in range(2, 7):
        e = np.zeros_like(base)
        e[:, :14] = (u**degree@n)[:, None]*w
        a = e[ix]
        require(left@a@right == 0, 'nonzero linear variation')
        ls.append((left@a)[:-1])
        rs.append((a@right)[:-1])
    form = np.array(ls)@inv@np.array(rs).T
    form = form+form.T
    return form*Fraction(6*sum(q), form[2, 2])


def _check_skew(w):
    """H_ij is symmetric homogeneous of degree i+j-7 by alternation.
    Thus H_22=H_23=H_24=H_33=0 and H_25,H_34 are constants. The
    determinant is symmetric homogeneous of degree 2*(2+...+6)-5*7=5.
    Interpolate its exact identity on a full basis in this degree.
    """
    basis = tuple(_partitions(5))
    matrix = []
    for part in basis:
        shift = (part+(0,)*(7-len(part)))[::-1]
        q = tuple(i+h for i, h in enumerate(shift, 1))
        matrix.append([_monomial(q, p) for p in basis])
        h = _quad(w, q)
        require(h[0, 3] == -Fraction(21, 4) and h[1, 2] == Fraction(21, 4),
                'degenerate four-dimensional restriction')
        centred = [7*x-sum(q) for x in q]
        expected = -Fraction(9261, 256*7**5)*sum(x*x for x in centred)*sum(x**3 for x in centred)
        scale = lcm(*(x.denominator for x in h.flat))
        numer = np.array([[int(x*scale) for x in row] for row in h], dtype=object)
        require(_echelon(numer)[1] == expected*scale**5, 'incorrect central-moment law')
    require(_echelon(matrix)[1] != 0, 'singular skew interpolation')


def _check_arithmetic(w):
    q = np.arange(1, 8, dtype=object)
    x = [24937, -9888, 2058, -216, 9]
    require(not np.any(_quad(w, q)@x), 'incorrect radical')
    v = np.array([-45, -95, 19, 0, 19, -95, -45], dtype=object)
    polynomial = sum(a*q**i for i, a in enumerate(x, 2))
    require(not np.any(np.diff(polynomial-4*v, n=2)), 'not the same transverse direction')
    n = design._N
    second = (q@n)[:, None]*w
    values = []
    for t in range(15):
        first = ((1+t*v)@n)[:, None]*w
        values.append(_echelon(np.column_stack((first, second, n.T)))[1])
    # Check each coefficient independently using the preceding zeros.
    require(values[0] == 0, 'unexpected constant term')
    for k in range(1, 4):
        value = sum(Fraction((-1)**(j-1)*comb(15-k, j)*values[j], j**k)
                    for j in range(1, 16-k))
        require((value != 0) == (k == 3), 'incorrect arithmetic order')
    return value


def certify():
    """Interpolate on positive integer rows; prove a sign on the full cone."""
    w = _frame()
    orders = {}
    for d in range(2, 7):
        k = (6+d)//d
        basis = tuple(_partitions(d*k-7))
        matrix, values = [], []
        for part in basis:
            shift = (part+(0,)*(7-len(part)))[::-1]
            q = tuple(i+h for i, h in enumerate(shift, 1))
            matrix.append([_monomial(q, p) for p in basis])
            values.append(_lead(w, q, d, k))
        det = _echelon(matrix)[1]
        require(det != 0, 'singular interpolation')
        # Cramer's rule, with a common denominator cleared before elimination.
        coeff = {}
        for j, p in enumerate(basis):
            a = [row.copy() for row in matrix]
            for i, v in enumerate(values):
                require(v.denominator == 1, 'non-integral Vandermonde quotient')
                a[i][j] = v.numerator
            coeff[p] = Fraction(_echelon(a)[1], det)
        signs = {c > 0 for c in coeff.values() if c}
        require(len(signs) == 1, 'no strict sign on the positive cone')
        orders[d] = k, coeff
    _check_skew(w)
    _check_arithmetic(w)
    return orders


if __name__ == '__main__':
    laws = certify()
    unit = laws[4][1][(1,)]/6
    for degree, (order, coeffs) in laws.items():
        print(degree, order, {p: str(c/unit) for p, c in coeffs.items() if c})
