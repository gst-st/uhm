"""Finite coverage of the two-preparation comparison."""
from fractions import Fraction as Q
from unittest import TestCase
from unittest.mock import patch

import triple_free_pair as free
import triple_pair_grid as grid


class GridTests(TestCase):
    def test_outward_integer_bands_and_cross_language_check(self):
        import json

        u = grid.local.UNIT**2
        # Floor negative entries as well as positive ones. Include the
        # endpoints even if every coordinate moves against rounding.
        original = ((-u-1, u-1), -1, 2*u+1)
        bands = grid._integer_bands([original], 1)
        a, b, w = bands[0]
        self.assertLessEqual(abs(-a[0]+a[1]+b), w)
        line = 'strips ' + json.dumps([[*a, b, w]])
        grid.check_replay([line], bands)
        for bad in ([], [line, line], ['strips ' + json.dumps([[*a, b, w-1]])]):
            with self.assertRaises(ValueError):
                grid.check_replay(bad, bands)

    def test_full_cube(self):
        # No instruction to preserve a specific entry is passed to the search.
        result = grid.certify(12, Q(4994368923149319209, 10**22))
        self.assertEqual(result['covered'], 25**12)
        self.assertEqual(result['compared'], 56)
        self.assertEqual(result['winner'], free.INNER_RECIPE)
        low = Q(4994368923149319209764539, 10**28)
        high = low + Q(1, 10**28)
        system = free._scaled_system(result['winner'])
        self.assertTrue(free._above(system, low))
        self.assertFalse(free._above(system, high))
        loc = grid.local.certify()['gain']
        self.assertGreater((loc[0]-high)*10**21, Q(98655, 10000))
        self.assertLess((loc[1]-low)*10**21, Q(98656, 10000))

    def test_complete_inertia_cross_check(self):
        # Force an independent test on all 56 pairs, even when a rational
        # two-plane suffices to rule out a competitor.
        with patch.object(grid, '_plane_reject', return_value=False):
            result = grid.certify(12, Q(4994368923149319209, 10**22))
        self.assertEqual(result['winner'], free.INNER_RECIPE)
        self.assertEqual(result['compared'], 56)
        self.assertEqual(result['plane_exclusions'], 0)

    def test_extended_cube(self):
        result = grid.certify()
        self.assertEqual(result['covered'], 33**12)
        self.assertEqual(result['compared'], 143)
        self.assertEqual(result['winner'], free.RECIPE)
        low = Q(4994368923149319267710207, 10**28)
        high = low + Q(1, 10**28)
        system = free._scaled_system(result['winner'])
        self.assertTrue(free._above(system, low))
        self.assertFalse(free._above(system, high))
        self.assertFalse(free._above(free._scaled_system(free.INNER_RECIPE), low))
        loc = grid.local.certify()['gain']
        self.assertGreater((loc[0]-high)*10**21, Q(40709, 10000))
        self.assertLess((loc[1]-low)*10**21, Q(40710, 10000))
        with patch.object(grid, '_plane_reject', return_value=False):
            direct = grid.certify()
        self.assertEqual(direct['compared'], result['compared'])
        self.assertEqual(direct['plane_exclusions'], 0)
        self.assertEqual(direct['winner'], result['winner'])

    def test_truncated_region_rejected(self):
        with self.assertRaisesRegex(ValueError, 'not all local lattice sites'):
            grid.strips(Q(1, 2003), 11)
        with self.assertRaisesRegex(ValueError, 'positive rational'):
            grid.strips(1/2003, 12)
        with self.assertRaisesRegex(ValueError, 'simplex face'):
            grid.strips(Q(1, 2003), 10**11)
