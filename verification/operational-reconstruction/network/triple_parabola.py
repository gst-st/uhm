"""Exact blind parameters of q_i=i and p_i=a+3i^2 on seven sites.

Use the unnormalized columns of triple_pair_challenge. Normalizing a shot
multiplies its determinant block by a nonzero scalar, preserving singularity.
The determinant contains exactly 14 columns affine in a; degree at most 14
is enough for 15 exact evaluations to determine it on the whole real line.

For positive shots its zeros are exactly the zeros of the least gain.
The endpoint with one dark site d is also covered. All triple masses remain
nonzero. On the node kernel put R=P D_p^{-1} z. If the output vanishes,
all bright R_ij vanish. For each bright i the node identity
sum_{j != i} (p_j+p_i/2) R_ij = (Nz)_i = 0 then forces R_id=0.
Thus ker A(p) inside ker N is still D_p ker P. This covers a >= -3,
and a <= -147 if all negative numerators are sign-reversed before use.
No mixed-sign preparation is required. The limit at infinity is separate.

The four roots are simple. At each, the concatenated frame has rank 34.
As in triple_pair_challenge the remaining singular values stay bounded
away from zero locally, so the least gain is Theta(|a-root|).
"""
from math import comb, prod

import numpy as np

from check_observed_noise import require
import triple_pair_challenge as challenge
import triple_pair_design as design


ROOTS = (28, 34, 52, 322)
# Ascending coefficients, in the original (unscaled) parameter a.
SEXTIC = (9851950080, -1480240160, 92001364, -3007368, 56651, -610, 3)


def _matrix_at(w, a):
    q = np.arange(1, 8, dtype=object)
    n = design._N
    first = ((a+3*q*q)@n)[:, None]*w
    second = (q@n)[:, None]*w
    return challenge._echelon(np.column_stack((first, second, n.T)))


def _transform(coeff, left, right=None):
    """T(left+z), or (1+z)^6 T((left+right*z)/(1+z)), for z >= 0."""
    b = tuple(sum(comb(i, k)*coeff[i]*left**(i-k) for i in range(k, 7))
              for k in range(7))
    if right is None:
        return b
    return tuple(sum(b[i]*(right-left)**i*comb(6-i, k-i) for i in range(k+1))
                 for k in range(7))


def _positive(coeff):
    # The original alternating coefficients cover a<=0 directly.
    require(all((-1)**k*c > 0 for k, c in enumerate(coeff)), 'negative-axis test')
    pieces = (_transform(coeff, -3, 30), _transform(coeff, 30, 48), _transform(coeff, 48))
    require(all(min(row) > 0 for row in pieces), 'failed positive interval certificate')
    return pieces


def certify(roots=ROOTS, sextic=SEXTIC):
    """Return exact coefficients of three positive polynomials in z."""
    require(len(roots) == len(set(roots)) == 4 and len(sextic) == 7
            and all(type(c) is int for c in (*roots, *sextic)), 'invalid factors')
    pieces = _positive(sextic)
    w = challenge._frame()

    def polynomial(a):
        return prod(a-r for r in roots)*sum(c*a**i for i, c in enumerate(sextic))

    f0 = _matrix_at(w, 0)[1]
    p0 = polynomial(0)
    require(f0 != 0 and p0 != 0, 'invalid normalization')
    for a in range(1, 15):
        require(_matrix_at(w, a)[1]*p0 == f0*polynomial(a), 'interpolation mismatch')
    for a in roots:
        pivots, determinant = _matrix_at(w, a)
        require(len(pivots) == 34 and determinant == 0, 'incorrect nullity')
    return pieces


if __name__ == '__main__':
    print('Positive interval coefficients', certify())
    print('All finite blind parameters', ROOTS)
