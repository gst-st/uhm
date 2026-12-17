"""End-to-end tests from independent enumeration of reported outcomes."""
from fractions import Fraction as Q
from unittest import TestCase
from unittest.mock import patch

import numpy as np

from check_observed_noise import AXES, CYCLIC, FANO, MIXED, PAIRS, TRIPLES, covariance
from triple_pair_design import PROPOSAL, SPECTRUM, gain, kernel, operator
from triple_recovery import recover


_RECIPES = [[Q(t, sum(counts)) for t in counts] for counts in PROPOSAL]
_CENTER = [(frozenset(b), Q(1, 15)) for b in TRIPLES]


def _records(cover, recipes=_RECIPES):
    raw = [covariance(p, cover) for p in recipes]
    return np.array([[k[i][j] for i, j in PAIRS] for k in raw], dtype=float)


def _weights(cover):
    return np.array([sum(w for line, w in cover if line == frozenset(b))
                     for b in TRIPLES], dtype=float)


class RecoveryTests(TestCase):
    def assert_feasible(self, fit):
        self.assertTrue(np.all(fit.weights >= 0))
        for i in AXES:
            self.assertAlmostEqual(sum(w for w, b in zip(fit.weights, TRIPLES) if i in b),
                                   1, places=12)
        self.assertLess(fit.stationarity, 1e-13)
        self.assertLess(fit.complementarity, 1e-13)

    def test_raw_covariances_interior_and_boundary(self):
        dense = [(b, w / 2) for b, w in _CENTER + MIXED]
        for cover in [dense, MIXED, FANO, CYCLIC]:
            rate = 2.75
            fit = recover(_RECIPES, rate * _records(cover), rate=rate)
            self.assert_feasible(fit)
            np.testing.assert_allclose(fit.weights, _weights(cover), rtol=0, atol=1e-12)
            self.assertLess(fit.residual, 1e-14)
            self.assertIsNone(fit.error_bound)
            self.assertAlmostEqual(fit.gain, gain(*_RECIPES), places=14)

    def test_outside_cover_requires_active_constraints(self):
        recipes = _RECIPES + [[Q(1, 7)] * 7]
        raw = _records(FANO, recipes)
        noise = (raw - _records(CYCLIC, recipes)) / 20
        # These data correspond to a normalized but signed cover. Its exact
        # unconstrained fit is inadmissible. A true constrained optimum has
        # strictly positive residual and a separating hyperplane.
        observed = raw + noise
        epsilon = np.linalg.norm(noise) / np.sqrt(len(recipes))
        fit = recover(recipes, observed, epsilon=epsilon)
        self.assert_feasible(fit)
        self.assertGreater(fit.residual, 0)
        self.assertLess(fit.residual, epsilon)
        self.assertLessEqual(np.linalg.norm(fit.weights - _weights(FANO)), fit.error_bound)
        self.assertAlmostEqual(fit.error_bound, (fit.residual + epsilon) / fit.gain)
        with self.assertRaisesRegex(ValueError, 'below'):
            recover(recipes, observed, epsilon=fit.residual / 2)

    def test_tiny_noise_on_a_sparse_cover(self):
        raw = _records(FANO)
        noise = np.sin(np.arange(raw.size)).reshape(raw.shape)
        epsilon = 1e-13
        noise *= epsilon * np.sqrt(len(raw)) / np.linalg.norm(noise)
        fit = recover(_RECIPES, raw + noise, epsilon=epsilon)
        self.assert_feasible(fit)
        self.assertLessEqual(fit.residual, epsilon)
        self.assertLess(np.linalg.norm(fit.weights - _weights(FANO)), fit.error_bound)

    def test_sharp_interior_direction(self):
        # Find a weakest direction from the design only. At small enough
        # amplitude both signs stay feasible, so the Lipschitz bound is tight.
        basis = kernel()
        a = np.vstack([operator(p) for p in _RECIPES]) @ basis
        u, s, vt = np.linalg.svd(a, full_matrices=False)
        raw = _records(_CENTER)
        step, rate = 0.05, 3.2
        for delta in (-step, step):
            y = rate * (raw + delta * s[-1] * u[:, -1].reshape(raw.shape))
            epsilon = rate * step * s[-1] / np.sqrt(len(raw))
            fit = recover(_RECIPES, y, rate=rate, epsilon=epsilon)
            self.assert_feasible(fit)
            error = fit.weights - _weights(_CENTER)
            np.testing.assert_allclose(error, delta * (basis @ vt[-1]), atol=2e-13)
            self.assertAlmostEqual(np.linalg.norm(error), fit.error_bound, places=12)

    def test_blind_designs_and_invalid_data(self):
        uniform, p = [Q(1, 7)] * 7, [Q(i, sum(SPECTRUM)) for i in SPECTRUM]
        for recipes in [[p], [p, p], [uniform, p], [p, uniform, p]]:
            with self.assertRaisesRegex(ValueError, 'identify'):
                recover(recipes, _records(FANO, recipes))
        y = _records(MIXED)
        for args in [dict(rate=0), dict(rate=np.inf), dict(epsilon=-1), dict(epsilon=np.nan)]:
            with self.assertRaises(ValueError):
                recover(_RECIPES, y, **args)
        for invalid in [y.ravel(), y[:, :-1], y * np.nan]:
            with self.assertRaises(ValueError):
                recover(_RECIPES, invalid)

    def test_kkt_postcondition_rejects_feasible_nonoptimum(self):
        with patch('triple_recovery._solve', return_value=(_weights(FANO), np.zeros(35))):
            with self.assertRaisesRegex(ArithmeticError, 'KKT'):
                recover(_RECIPES, _records(MIXED))
