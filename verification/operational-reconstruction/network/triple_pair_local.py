"""Dyadic interval certificate for a strict local maximum of two-shot gain.

Write G = 500000 Wᵀ Aᵀ A W − level Wᵀ W for the two stacked observations
in a fixed basis of ker N, and S for its 2-by-2 Schur complement. At a zero
of (S, tr(Y dS/dx)), Y>0 with trace one, the optimum is strict if the
x-Hessian of tr(Y S) − rho tr(S²)/2 is negative definite (level fixed).
Indeed S PSD would force this scalar to be nonnegative near S=0. The
strict local maximum of the scalar at zero therefore rules out every
other nearby design with gain at least sqrt(level)/1000.

The explicit region uses the full Hessian there, including -rho S in
the multiplier. Y-rho S positive guarantees tr((Y-rho S/2) S) >= 0 for
S PSD. Bounds on H and its inverse hold over the entire probability box.

Only proposals use floats. All inclusions, signs and norm tests use Python
integers in units 2^-BITS. No claim of global maximality.
"""
from fractions import Fraction
from math import isqrt
from operator import index

import numpy as np

import triple_pair_design as design
from check_observed_noise import require
from triple_free_pair import CANDIDATE


BITS = 208
UNIT = 1 << BITS


class _Box:
    """Elementwise midpoint/radius arrays on a common dyadic lattice."""

    def __init__(self, mid, rad=None):
        self.m = np.asarray(mid, dtype=object)
        self.r = (np.zeros_like(self.m) if rad is None else
                  np.broadcast_to(np.asarray(rad, dtype=object), self.m.shape))
        require(all(type(x) is int for x in self.m.flat) and
                all(type(x) is int and x >= 0 for x in self.r.flat),
                'expected integer midpoint and nonnegative integer radius')

    def midpoint(self):
        """Discard enclosures for proposals only."""
        return _Box(self.m)

    def floating(self):
        return np.asarray(self.m, dtype=float)/float(UNIT)

    def __getitem__(self, index):
        return _Box(self.m[index], self.r[index])

    def __add__(self, b):
        return _Box(self.m+b.m, self.r+b.r)

    def __neg__(self):
        return _Box(-self.m, self.r)

    def __sub__(self, b):
        return self + (-b)

    def __mul__(self, b):
        if isinstance(b, int):
            return _Box(self.m*b, self.r*abs(b))
        # Floor the midpoint. One lattice unit covers this rounding,
        # one more covers flooring the radius (also for matrix products).
        val = self.m*b.m
        err = abs(self.m)*b.r + self.r*(abs(b.m)+b.r)
        return _Box(val//UNIT, err//UNIT + 2)

    def __matmul__(self, b):
        val = self.m @ b.m
        err = abs(self.m) @ b.r + self.r @ (abs(b.m)+b.r)
        return _Box(val//UNIT, err//UNIT + 2)

    def reciprocal(self):
        lo, hi = self.m-self.r, self.m+self.r
        require(np.all(lo > 0), 'nonpositive denominator')
        a, b = UNIT**2 // hi, -((-UNIT**2)//lo)
        m = (a+b)//2
        return _Box(m, b-m)

    def sum(self, axis):
        return _Box(self.m.sum(axis), self.r.sum(axis))

    def norm(self):
        return int(max((abs(self.m)+self.r).sum(axis=1)))

    @property
    def t(self):
        return _Box(self.m.swapaxes(-1, -2), self.r.swapaxes(-1, -2))


def _cat(*items, axis=0):
    return _Box(np.concatenate([i.m for i in items], axis=axis),
                np.concatenate([i.r for i in items], axis=axis))


def _propose(v):
    return _Box(np.frompyfunc(lambda x: round(float(x)*UNIT), 1, 1)(np.asarray(v)))


def _eye(n):
    return _Box(np.eye(n, dtype=int).astype(object)*UNIT)


def _positive(a):
    # Positive definite congruence implies positive definiteness even
    # without a separate nonsingularity check on the proposed transform.
    try:
        u = _propose(np.linalg.inv(np.linalg.cholesky(a.floating())))
    except np.linalg.LinAlgError:
        return False
    h = u @ a @ u.t
    return bool(np.all(2*h.m.diagonal() > (abs(h.m)+h.r).sum(axis=1)))


def _inverse(a):
    n = len(a.m)
    r = _propose(np.linalg.inv(a.floating()))
    eye = _eye(n)
    for _ in range(3):
        r = (r + (eye-r @ a.midpoint()) @ r).midpoint()
    # A^-1 = R + E R + E² (I-E)^-1 R, E = I-RA. With e the
    # infinity norm of E, the tail is bounded by e²/(1-e) ||R||.
    residual = eye-r @ a
    e = residual.norm()
    require(e < UNIT, 'inverse residual too large')
    # Keep the first-order term componentwise to avoid propagating the
    # worst inverse error into every mode of the second variation.
    return r + residual @ r + _Box(0, e**2*r.norm()//(UNIT*(UNIT-e)) + 1)


# A row has precisely five possibly nonzero entries, indexed by triple.
_BLOCK = np.array([np.flatnonzero(row) for row in design._PAIR])
_SITES = np.array(design.TRIPLES)[_BLOCK]
_DELTA = _Box(np.vstack([np.eye(6, dtype=int), -np.ones(6, dtype=int)]).T.astype(object)*UNIT)


def _shot(x, w):
    """Sparse values and derivatives in the six free probability coordinates."""
    p = _cat(x, _Box([UNIT])-x.sum(0))
    require(np.all(p.m > p.r), 'outside open simplex')
    a, b = p[design._I][:, None], p[design._J][:, None]
    da, db = _DELTA[:, design._I, None], _DELTA[:, design._J, None]
    ds = _DELTA[:, _SITES].sum(-1)
    r = p[_SITES].sum(-1).reciprocal()
    f = a*b*r
    df = (da*b+db*a-f*ds)*r
    part = da[:, None]*db[None, :] - df[:, None]*ds[None, :]
    ddf = (part + _Box(part.m.swapaxes(0, 1), part.r.swapaxes(0, 1)))*r
    return ((f[..., None]*w[_BLOCK]).sum(-2),
            (df[..., None]*w[_BLOCK]).sum(-2), ddf)


def _trace_metric(d):
    """Matrix of tr(S_i S_j), with d storing one copy of each off-diagonal."""
    weights = _Box(np.array([[1], [2], [1]], dtype=object)*UNIT)
    return d.t @ (d*weights)


def _system(y, w, certify=False, penalty=0):
    """F and full Jacobian for penalty zero. With a penalty, return
    the x-Hessian of tr(Y S)-penalty tr(S²)/2 at fixed Y and level."""
    a, b = y[13:14], y[14:15]
    dual = _cat(_cat(a, b)[None, :], _cat(b, _Box([UNIT])-a)[None, :])
    shots = [_shot(y[k:k+6], w) for k in (0, 6)]
    metric = w.t @ w
    g = -metric*y[12]
    for v, _, _ in shots:
        g = g + (v.t @ v)*500000
    h = g[2:, 2:]
    if certify:
        require(_positive(h), 'inactive block not strictly positive')
        require(_positive(dual), 'dual not strictly positive')
    inv = _inverse(h)
    t = _cat(_eye(2), -(inv @ g[2:, :2]))
    s = t.t @ g @ t
    if penalty:
        dual = dual - s*penalty
        require(_positive(dual), 'effective multiplier not positive')
    z = w @ t
    derivatives, direct = [], []
    for v, dv, ddf in shots:
        vt = v @ t
        dvt = dv @ t
        derivatives.append((dv.t @ vt + v.t @ dvt)*500000)
        ddvt = (ddf[..., None]*z[_BLOCK]).sum(-2)
        term = (ddvt * (vt @ dual)).sum((-2, -1))
        term = term + ((dvt @ dual)[:, None]*dvt[None, :]).sum((-2, -1))
        direct.append(term*1000000)
    # T is the graph of the Schur minimizer. dS=Tᵀ dG T. Its second
    # derivative contains both derivatives of T, with dT_lower=-H^-1 U.
    gt = _cat(*derivatives, (-(metric @ t))[None, :])
    ds = t.t @ gt
    u = gt[:12, 2:, :]
    correction = ((u @ dual)[:, None]*(inv @ gt[:, 2:, :])[None, :]).sum((-2, -1))*2
    zz = _Box(np.zeros((6, 6), dtype=int))
    hess = _cat(_cat(direct[0], zz, axis=1), _cat(zz, direct[1], axis=1))
    hess = _cat(hess, _Box(np.zeros((12, 1), dtype=int)), axis=1) - correction
    jac = _cat(ds[:, 0, 0][None, :], ds[:, 0, 1][None, :], ds[:, 1, 1][None, :])
    if penalty:
        return hess[:, :12] - _trace_metric(jac[:, :12])*penalty
    ddual = _cat((ds[:12, 0, 0]-ds[:12, 1, 1])[:, None], ds[:12, 0, 1][:, None]*2, axis=1)
    top = _cat(jac, _Box(np.zeros((3, 2), dtype=int)), axis=1)
    bot = _cat(hess, ddual, axis=1)
    residual = _cat(s[0], s[1, 1:2], (ds[:12]*dual).sum((-2, -1)))
    return residual, _cat(top, bot)


def _frame(pair):
    p = np.array(pair, dtype=float)
    p /= p.sum(axis=1, keepdims=True)
    matrix = np.vstack([design.operator(row) for row in p]) @ design.kernel()
    val, vectors = np.linalg.eigh(500000*(matrix.T @ matrix))
    # Project the rounded frame onto the exact node kernel.
    # Whiten inactive modes before rounding. The proof rechecks the frame.
    vectors[:, 2:] /= np.sqrt(val[2:]-val[0])
    m = design._C @ _propose((design.kernel() @ vectors)/10).m
    w = _Box(m)
    return w, _propose(np.r_[p[:, :6].ravel(), val[0], 0.5, 0.])


def _polish(w, y):
    for _ in range(5):
        val, jac = _system(y, w)
        step = _inverse(jac.midpoint()).midpoint() @ val
        y = (y - step).midpoint()
    return y


def _check(w, y, radius):
    """Brouwer inclusion and contraction on the full 15-dimensional cube."""
    require(type(radius) is int and radius > 0, 'invalid radius')
    require(w.m.shape == (35, 28) and y.m.shape == (15,), 'wrong dimensions')
    for pt in (w, y):
        require(not np.any(pt.r) and all(type(x) is int for x in pt.m.flat),
                'expected exact dyadic point')
    require(y.m[12] > radius, 'nonpositive level')
    require(np.all(design._N @ design._N.T == 10*np.eye(7, dtype=object)+5),
            'incorrect node rank identity')
    require(not np.any(design._N @ w.m), 'incorrect kernel projection')
    require(_positive(w.t @ w), 'frame rank loss')
    val, dj = _system(y, w)
    box = _Box(y.m, radius)
    _, jac = _system(box, w, certify=True)
    r = _inverse(dj.midpoint()).midpoint()
    # ||I-RJ|| < 1 also guarantees R is invertible. The fixed point
    # of y -> y-RF(y) exists, is unique in this box and has F=0.
    err = r @ val
    lipschitz = (_eye(15)-r @ jac).norm()
    delta = int(max(abs(err.m)+err.r))
    require(delta*UNIT + lipschitz*radius < radius*UNIT, 'Krawczyk inclusion failed')
    # The gradient vanishes at the certified root. Certify the Hessian
    # for all points of the box, including that root with fixed level.
    curvature = jac[3:, :12]
    penalty = _trace_metric(jac[:3, :12])
    for power in range(0, 64):
        rho = 1 << power
        if _positive(penalty*rho - curvature):
            return rho, Fraction(lipschitz, UNIT)
    raise ArithmeticError('second order condition not certified')


def _region(w, y, radius, rho, size):
    """Exclude every other maximizer throughout this cube in 12 free coordinates."""
    require(type(size) is int and size > radius, 'region too small')
    require(type(rho) is int and rho > 0, 'invalid penalty')
    box = _Box(y.m, [size + radius]*12 + [radius]*3)
    hessian = _system(box, w, certify=True, penalty=rho)
    require(_positive(-hessian), 'regional curvature not certified')


def certify(pair=CANDIDATE, size=UNIT >> 33):
    """Return rational bounds for the nearby maximizer, including both last sites."""
    counts = [tuple(map(index, row)) for row in pair]
    require(len(counts) == 2 and all(len(x) == 7 and min(x) > 0 for x in counts),
            'expected two positive count vectors')
    w, seed = _frame(counts)
    y = _polish(w, seed)
    radius = 1 << 100
    rho, contraction = _check(w, y, radius)
    _region(w, y, radius, rho, size)
    scale = 10**30
    level = y.m[12]
    gain = (
        Fraction(isqrt((level-radius)*scale**2//(UNIT*10**6)), scale),
        Fraction(isqrt((level+radius)*scale**2//(UNIT*10**6))+1, scale),
    )
    enclosure = []
    distance = Fraction(0)
    for k, row in enumerate(counts):
        x = _Box(y.m[6*k:6*k+6], radius)
        p = _cat(x, _Box([UNIT])-x.sum(0))
        interval = [(Fraction(m-r, UNIT), Fraction(m+r, UNIT)) for m, r in zip(p.m, p.r)]
        enclosure.append(interval)
        distance = max(distance, max(abs(b-Fraction(n, sum(row))) for n, endpoints
                                     in zip(row, interval) for b in endpoints))
    return dict(gain=gain, probabilities=enclosure, distance=distance, region=Fraction(size, UNIT),
                contraction=contraction, radius=Fraction(radius, UNIT), rho=rho)


if __name__ == '__main__':
    proof = certify()
    print('strict local maximum, gain interval', *proof['gain'])
    print('distance from seed at most', proof['distance'])
    print('cube radius', proof['radius'], 'contraction at most', proof['contraction'])
    print('curvature penalty', proof['rho'], 'strict radius', proof['region'])
