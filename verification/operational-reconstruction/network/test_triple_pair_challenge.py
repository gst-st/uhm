"""Exact interpolation, independent determinant probes and singular controls."""
from fractions import Fraction as Q
from itertools import combinations
from math import comb, prod
from unittest import TestCase
from unittest.mock import patch

import numpy as np

import triple_pair_challenge as challenge
import triple_pair_design as design


class ChallengeTests(TestCase):
    @classmethod
    def setUpClass(cls):
        cls.laws = challenge.certify()
        cls.w = challenge._frame()

    def test_vanishing_orders_and_normalization(self):
        self.assertEqual([self.laws[i][0] for i in range(2, 7)], [4, 3, 2, 2, 2])
        unit = self.laws[4][1][(1,)]/6
        self.assertNotEqual(unit, 0)
        expected = {
            2: {(1,): 1},
            3: {(2,): Q(3, 2), (1, 1): 4},
            4: {(1,): 6},
            5: {(2, 1): 5, (1, 1, 1): 6},
            6: {(3, 2): 5, (3, 1, 1): 4, (2, 2, 1): 6,
                (2, 1, 1, 1): 6, (1, 1, 1, 1, 1): 5},
        }
        for d, wanted in expected.items():
            self.assertEqual({p: v/unit for p, v in self.laws[d][1].items() if v}, wanted)

    def test_arithmetic_spectrum(self):
        h = challenge._quad(self.w, range(1, 8))
        radical = [24937, -9888, 2058, -216, 9]
        self.assertTrue(np.all(h@radical == 0))
        self.assertEqual(h[0, 3]*h[1, 2], -Q(21, 4)**2)
        # The exact rank deficit of the joint measurement is still one.
        n = design._N
        u = np.arange(1, 8, dtype=object)
        mat = np.column_stack((self.w, (u@n)[:, None]*self.w, n.T))
        self.assertEqual(len(challenge._echelon(mat)[0]), 34)

    def test_mixed_term_directly_from_determinants(self):
        # Non-interpolation nodes in arbitrary order, testing mixed signs.
        q = np.array([8, 1, 12, 4, 3, 7, 15], dtype=object)
        x = [1, 2, -2, 3, -1]
        v = sum(a*q**i for i, a in enumerate(x, 2))
        n = design._N
        second = (q@n)[:, None]*self.w
        # Interpolation on negative t (the polynomial extends to signed rows).
        result = Q()
        for j in range(1, 14):
            first = ((1-j*v)@n)[:, None]*self.w
            det = challenge._echelon(np.column_stack((first, second, n.T)))[1]
            result += Q((-1)**(j-1)*comb(13, j)*det, j*j)
        unit = self.laws[4][1][(1,)]/6
        h = challenge._quad(self.w, q)
        self.assertEqual(result, unit*prod(b-a for a, b in combinations(q, 2))*(x@h@x))

    def test_skew_law_rejects_wrong_quadratic(self):
        with patch.object(challenge, '_quad', return_value=np.eye(5, dtype=object)):
            with self.assertRaisesRegex(ValueError, 'degenerate'):
                challenge._check_skew(self.w)
