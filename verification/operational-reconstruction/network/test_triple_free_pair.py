"""Independent controls for the two-preparation certificates."""
from fractions import Fraction as Q
from unittest import TestCase
from unittest.mock import patch

import numpy as np

import triple_free_pair as free
import triple_pair_design as design


class FreePairTests(TestCase):
    def test_rounding_is_not_a_grid_optimum(self):
        p, q = free.RECIPE
        self.assertEqual((sum(p), sum(q)), (10**11, 10**11))
        low, high = free.pair_interval(free.RECIPE, 10**15)
        self.assertEqual((low, high), (Q(499436892314, 10**15), Q(499436892315, 10**15)))
        self.assertTrue(design._below(*design._scaled(p, q), design._weak(p, q)[1], high))
        self.assertTrue(design._below(*design._scaled(*free.CANDIDATE),
                                     design._weak(*free.CANDIDATE)[1], low - Q(7, 10**15)))

    def test_exact_candidate_and_improvement(self):
        p, q = free.CANDIDATE
        self.assertEqual((sum(p), sum(q)), (10**11, 10**11))
        low, high = free.pair_interval()
        self.assertEqual((low, high), (Q(499436892, 10**12), Q(499436893, 10**12)))
        # Independent strict upper witness, rounded and projected over Z.
        self.assertTrue(design._below(*design._scaled(p, q), design._weak(p, q)[1], high))
        self.assertTrue(design._below(*design._scaled(*design.PROPOSAL),
                                     design._weak(*design.PROPOSAL)[1], low))

    def test_column_scaling_and_bordered_inertia(self):
        pair = (design.SPECTRUM, design.PUBLISHED)
        scale, a = free._scaled_system(pair)
        other_scale, other_a = design._scaled(*pair)
        np.testing.assert_array_equal(other_scale*a, other_a*scale)
        # Independent projection/Sylvester test versus bordered elimination.
        for low in (Q(0), Q(72, 10**9), Q(73, 10**9), Q(1, 100)):
            self.assertEqual(free._above((scale, a), low),
                             design._above(other_scale, other_a, low))
        uniform = (1,)*7
        for blind in ((uniform, pair[0]), (pair[1], pair[1])):
            self.assertFalse(free._above(free._scaled_system(blind), Q(0)))
        with self.assertRaises(ValueError):
            free.pair_interval(((0,)*7, uniform))

    def test_bad_numerical_suggestion_cannot_discard_the_winner(self):
        pair = (design.SPECTRUM, design.PUBLISHED)
        with patch('triple_pair_design._weak', return_value=(1.2, None)):
            self.assertEqual(free.pair_interval(pair, 10**8), (Q(7, 10**8), Q(8, 10**8)))

    def test_global_certificate_and_mutations(self):
        bound = free.global_ceiling()
        self.assertEqual(bound, Q(353, 900000))
        self.assertLess(bound, Q(211, 504000))
        with self.assertRaisesRegex(ValueError, 'negative local'):
            free.global_ceiling((((0,)*10,)*3,)*4)
        with self.assertRaisesRegex(ValueError, 'negative global'):
            free.global_ceiling(multiplier=(0,)*28)
        with self.assertRaisesRegex(ValueError, 'negative multiplier'):
            free.global_ceiling(multiplier=(-1,)+free.MULTIPLIER[1:])
        with self.assertRaisesRegex(ValueError, 'non-integer'):
            free.global_ceiling(multiplier=(0.0,)+free.MULTIPLIER[1:])
        with self.assertRaises(ValueError):
            free.global_ceiling(forms=free.FORMS[:-1])

    def test_rank_bound_and_projection(self):
        self.assertEqual(free.RANK_SQ, Q(569, 1280))
        self.assertLess(free.RANK_SQ / 34**2, Q(353, 900000))
        bad = design._C.copy()
        bad[0, 1] += 1
        with self.assertRaisesRegex(ValueError, 'invalid node projection'):
            free._check_projection(design._N, bad)
        # The other setting is arbitrary, as is the order of the two sites.
        for p in ((1, 30, 2, 40, 50, 60, 70), (50, 30, 1, 40, 1, 60, 70)):
            pair = (p, design.PUBLISHED)
            floor = Q(sum(sorted(p)[:2]), sum(p))
            self.assertLess(floor, Q(1, 34))
            self.assertLessEqual(free.pair_interval(pair)[1]**2, free.RANK_SQ*floor**2)

    def test_subdivision(self):
        cell = (free._simplex(True), free._simplex(False))
        for k in range(64):
            diameter, left, right = free._split(cell)
            pair = tuple(map(free._centre, cell))
            radius = free._radius(cell, pair, diameter)
            self.assertLessEqual(radius, 4 * diameter)
            worst = [max(abs(x-Q(y, sum(row))) for v in vertices
                         for x, y in zip(v, row)) for vertices, row in zip(cell, pair)]
            self.assertGreaterEqual(2*radius**2, 15*sum(x*x for x in worst))
            if k == 0:
                self.assertEqual(diameter, 1)
            changed = [i for i in range(2) if left[i] != right[i]]
            self.assertEqual(len(changed), 1)
            i = changed[0]
            a, = set(cell[i]) - set(left[i])
            b, = set(cell[i]) - set(right[i])
            midpoint = tuple((x+y)/2 for x, y in zip(a, b))
            for child in (left, right):
                self.assertEqual(set(child[i]) - set(cell[i]), {midpoint})
                for vertices in child:
                    self.assertTrue(all(sum(v) == 1 and min(v) >= 0 for v in vertices))
                    self.assertGreater(min(free._centre(vertices)), 0)
                    self.assertLessEqual(max(max(axis)-min(axis) for axis in zip(*vertices)), diameter)
            self.assertNotEqual(left, right)
            cell = left if k % 2 else right
        self.assertLess(diameter, 1)

    def test_anytime_bracket(self):
        seed = (design.SPECTRUM, design.PUBLISHED)
        best, low, high = free.refine(3, seed)
        self.assertEqual(best, seed)
        self.assertLessEqual(low, Q(499436892, 10**12))
        self.assertGreaterEqual(high, Q(499436893, 10**12))
        self.assertLess(high**2, Q(1, 2100))
        with self.assertRaises(ValueError):
            free.refine(None)
        with self.assertRaises(ValueError):
            free.refine(1, tolerance=-1)
        self.assertEqual(free._sqrt_up(Q(4, 9), 3), Q(2, 3))
