"""Controls for the exact two-input comparison and untrusted optimizer."""
from fractions import Fraction
from unittest import TestCase

import numpy as np

from check_observed_noise import AXES, CYCLIC, FANO, PAIRS, TRIPLES, covariance
import triple_pair_design as design


class PairDesignTests(TestCase):
    def test_raw_energy_agrees_with_direct_outcomes(self):
        # No use of the operator to calculate the measured changes.
        observed = []
        for cover in [CYCLIC, FANO]:
            rows = []
            for counts in design.PROPOSAL:
                p = [Fraction(t, sum(counts)) for t in counts]
                k = covariance(p, cover)
                rows.extend(k[i][j] for i, j in PAIRS)
            observed.append(rows)
        delta = [dict(CYCLIC).get(frozenset(b), 0) - dict(FANO).get(frozenset(b), 0)
                 for b in TRIPLES]
        scale, matrix = design._scaled(*design.PROPOSAL)
        self.assertTrue(all(actual == scale * (x - y) for actual, x, y in zip(
            matrix @ np.array(delta, dtype=object), *observed, strict=True)))
        for k, counts in enumerate(design.PROPOSAL):
            target = matrix[k*len(PAIRS):(k+1)*len(PAIRS)] / scale
            np.testing.assert_allclose(design.operator(design._normalize(counts)),
                                       target.astype(float), rtol=1e-13)

    def test_exact_checks_reject_invalid_claims(self):
        scale, matrix = design._scaled(design.SPECTRUM, design.PUBLISHED)
        self.assertFalse(design._above(scale, matrix, Fraction(1)))
        _, direction = design._weak(design.SPECTRUM, design.PUBLISHED)
        self.assertFalse(design._below(scale, matrix, direction, Fraction(0)))
        with self.assertRaises(ValueError):
            design._below(scale, matrix, np.ones(len(TRIPLES)), Fraction(1))
        # The known blind input forces singularity on the normalization kernel.
        scale, matrix = design._scaled([1 for _ in AXES], design.SPECTRUM)
        self.assertFalse(design._above(scale, matrix, Fraction(0)))

    def test_numerical_search_differential(self):
        # A generic point with simple singular values.
        theta = np.log(np.array([design.SPECTRUM, design.PUBLISHED], float).ravel())
        fun = design._gains_and_gradients
        values, grad = fun(theta)
        self.assertAlmostEqual(values[-1], design.gain(*design._inputs(theta)), places=14)
        step = 1e-6
        diff = np.stack([(fun(theta+d)[0] - fun(theta-d)[0]) / (2*step)
                         for d in step * np.eye(len(theta))], axis=1)
        np.testing.assert_allclose(diff, grad, rtol=1e-5, atol=2e-9)

    def test_resolution_neighborhood(self):
        neighbors = design.verify_neighbors(design.PROPOSAL)
        self.assertEqual(neighbors['neighbors'], (1 + len(PAIRS)*2)**2 - 1)
        with self.assertRaises(ValueError):
            design.verify_neighbors((design.SPECTRUM, design.PUBLISHED))

    def test_winner_beats_all_other_orbits(self):
        cert = design.verify_permutations()
        low, high = design.bounds(design.SPECTRUM, cert['optimal'])
        self.assertGreater(low, Fraction(cert['other_upper']))
        self.assertEqual((low, high), design.bounds(design.SPECTRUM, cert['inverse']))
        self.assertGreater(low, design.bounds(design.SPECTRUM, design.PUBLISHED)[1])
        self.assertGreater(design.bounds(*design.PROPOSAL)[0], high)
