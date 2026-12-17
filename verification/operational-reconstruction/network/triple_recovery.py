"""Constrained least squares on raw off-diagonal observations of triple covers.

``recover(P, K, rate=r, epsilon=e)`` takes normalized inputs P (n by 7) and
K (n by 21, i < j in lexicographic order). Here K already includes the known
positive rate. The noise budget e and residual are Euclidean norms over the
21 entries, RMS over preparations. Returned weights follow TRIPLES order.
The singular value and error bound are numerical, not interval certificates.
"""
from dataclasses import dataclass

import numpy as np

from check_observed_noise import AXES, PAIRS, TRIPLES
from triple_pair_design import kernel, operator


@dataclass(frozen=True)
class Fit:
    weights: np.ndarray
    residual: float
    gain: float  # Unit-rate smallest singular value on the node kernel.
    error_bound: float | None
    stationarity: float
    complementarity: float


_NODE = np.array([[float(i in b) for b in TRIPLES] for i in AXES])
_CENTER = np.full(len(TRIPLES), 1 / _NODE[0].sum())
_TOL = 1e-12
_BIND = 16 * np.finfo(float).eps


def _solve(a, b, basis):
    """Active-set solution in kernel coordinates x, w = center + basis x.

    Start strictly feasible. QR eliminates the current binding constraints.
    Solve on that face by SVD, then move only as far as feasibility permits.
    At a face optimum a negative multiplier releases the corresponding row.
    No normal equations, penalty parameters or unconstrained fallback.
    """
    dim = basis.shape[1]
    dual_tol = _BIND * np.linalg.norm(a) * np.linalg.norm(b)
    x = np.zeros(dim)
    active = []
    for _ in range(10 * len(basis) ** 2):
        q, r = np.linalg.qr(basis[active].T, mode='complete')
        k = len(active)
        if np.any(np.abs(np.diag(r)) < _TOL):
            raise ArithmeticError('numerically dependent active constraints')
        # Q[:, :k] fixes the affine offset. Rebuild it to prevent drift.
        fixed = q[:, :k] @ np.linalg.solve(r[:k].T, -_CENTER[active])
        free = q[:, k:]
        step, _, rank, _ = np.linalg.lstsq(a @ free, b - a @ fixed, rcond=None)
        if rank != dim - k:
            raise ArithmeticError('unresolved least-squares direction')
        target = fixed + free @ step
        trial = _CENTER + basis @ target
        # Roundoff scales with this trial's coordinates, which may be large
        # before hitting the first boundary. The KKT tolerance is too coarse
        # for locating that boundary when the noise itself is tiny.
        blocked = np.flatnonzero(trial < -_BIND * max(1, np.linalg.norm(target)))
        if blocked.size:
            if set(active).intersection(blocked):
                raise ArithmeticError('lost feasibility on active face')
            w = np.maximum((_CENTER + basis @ x)[blocked], 0)
            fractions = w / (w - trial[blocked])
            hit = np.argmin(fractions)
            x += fractions[hit] * (target - x)
            active.append(int(blocked[hit]))
            continue
        x = target
        grad = a.T @ (a @ x - b)
        multipliers = np.linalg.solve(r[:k], q[:, :k].T @ grad)
        if np.any(multipliers < -dual_tol):
            active.pop(int(np.argmin(multipliers)))
            continue
        dual = np.zeros(len(basis))
        dual[active] = np.maximum(multipliers, 0)
        # Remove only roundoff at zero. Check the returned point below.
        return np.maximum(trial, 0), dual
    raise ArithmeticError('active set did not converge')


def recover(preparations, observations, *, rate=1.0, epsilon=None):
    """Fit nonnegative weights with all seven node sums one, or fail explicitly.

    If epsilon is supplied, report the deterministic Euclidean weight error
    bound (epsilon + residual)/(rate * gain) from the triangle inequality.
    This version does not require an exactly optimal fit. A budget below the
    best achievable residual (up to numerical tolerance) is rejected.
    """
    p = np.asarray(preparations, dtype=float)
    y = np.asarray(observations, dtype=float)
    if p.ndim != 2 or p.shape[1] != len(AXES) or not len(p):
        raise ValueError('expected a nonempty n by 7 preparation matrix')
    if y.shape != (len(p), len(PAIRS)) or not np.all(np.isfinite(y)):
        raise ValueError('expected n by 21 finite raw covariance entries')
    if not np.isfinite(rate) or rate <= 0:
        raise ValueError('expected a finite positive rate')
    if epsilon is not None and (not np.isfinite(epsilon) or epsilon < 0):
        raise ValueError('expected a finite nonnegative noise budget')
    with np.errstate(over='raise', divide='raise', invalid='raise'):
        scale = np.sqrt(len(p))
        design = np.vstack([operator(row) for row in p]) / scale
        i, j = np.array(PAIRS).T
        data = (y / rate + p[:, i] * p[:, j]).ravel() / scale
        basis = kernel()
        a = design @ basis
        s = np.linalg.svd(a, compute_uv=False)
        if len(s) < a.shape[1] or s[-1] <= max(a.shape) * np.finfo(float).eps * s[0]:
            raise ValueError('preparations do not numerically identify the weights')
        w, dual = _solve(a, data - design @ _CENTER, basis)
        residual = design @ w - data
        stationarity = np.linalg.norm(basis.T @ (design.T @ residual - dual))
        complementarity = w @ dual
        if not (np.all(w >= 0) and np.all(dual >= 0)
                and np.max(np.abs(_NODE @ w - 1)) <= _TOL
                and stationarity <= _TOL and complementarity <= _TOL):
            raise ArithmeticError('failed primal or dual KKT check')
        norm = np.linalg.norm(residual)
        if not np.isfinite(norm):
            raise ArithmeticError('nonfinite residual')
        bound = None
        if epsilon is not None:
            if norm > epsilon / rate + _BIND:
                raise ValueError('noise budget below fitted residual')
            bound = float((epsilon / rate + norm) / s[-1])
        return Fit(w, float(rate * norm), float(s[-1]), bound,
                   float(stationarity), float(complementarity))
