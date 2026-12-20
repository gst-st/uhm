"""Independent controls for the two-preparation certificates."""
from fractions import Fraction as Q
from itertools import product
from random import Random
from unittest import TestCase
from unittest.mock import patch

import numpy as np

import triple_free_pair as free
import triple_pair_design as design
import triple_pair_rounding as rounding


class FreePairTests(TestCase):
    def test_exact_strip_enumeration_against_cartesian_product(self):
        rng = Random(42)
        for d in range(1, 5):
            for _ in range(12):
                normals = [[Q(rng.randint(-18, 18), rng.randint(1, 7))
                            for _ in range(d)] for _ in range(2)]
                offsets = [rng.randint(-7, 7) for _ in range(2)]
                widths = [Q(rng.randint(0, 9), 3) for _ in range(2)]
                limit = rng.randint(0, 2)
                got = rounding.strip_shifts(normals, offsets, widths, limit)
                expected = [x for x in product(range(-limit, limit+1), repeat=d)
                            if all(abs(sum(a*b for a, b in zip(row, x))+c) <= width
                                   for row, c, width in zip(normals, offsets, widths))]
                self.assertEqual(sorted(got), expected)
        # Dependent strips, nonzero offset, both closed endpoints included.
        normals = [[1, 1, 1], [-2, -2, -2]]
        got = rounding.strip_shifts(normals, [-2, 4], [1, 2], 1)
        self.assertEqual(sorted(got), [x for x in product(range(-1, 2), repeat=3)
                                       if 1 <= sum(x) <= 3])

    def test_exact_strips_12_dimensions_large_coefficients(self):
        # Six balanced base-25 digits identify each half of the point.
        digits = (-12, 12, 0, -1, 7, -9, 12, 9, -11, 4, -6, -12)
        big = 2**420+1
        normals = [[big*25**i for i in range(6)] + [0]*6]
        normals.append(normals[0][::-1])
        offsets = [-sum(a*b for a, b in zip(row, digits)) for row in normals]
        self.assertEqual(list(rounding.strip_shifts(normals, offsets, [0, 0], 12)), [digits])
        offsets[0] += 1
        self.assertEqual(list(rounding.strip_shifts(normals, offsets, [0, 0], 12)), [])
        self.assertEqual(list(rounding.strip_shifts(normals, offsets, [1, 0], 12)), [digits])

    def test_strip_rejects_invalid_constraints_and_bad_reduction(self):
        for normal, offsets, widths, limit in (
                ([[1.], [1]], [1, 0], [1, 1], 1),
                ([[1], [1, 1]], [1, 0], [1, 1], 1),
                ([[1], [1]], [1, 0], [-1, 1], 1),
                ([[1], [1]], [1, 0], [1, 1], -1)):
            with self.assertRaises(ValueError):
                list(rounding.strip_shifts(normal, offsets, widths, limit))
        with patch.object(rounding, '_reduce', return_value=[[512, 0, 0]]):
            with self.assertRaisesRegex(ValueError, 'non-unimodular'):
                list(rounding.strip_shifts([[0], [0]], [0, 0], [0, 0], 1))
        with patch.object(rounding, '_reduce', return_value=[[256, 0, 1]]):
            with self.assertRaisesRegex(ValueError, 'graph mismatch'):
                list(rounding.strip_shifts([[0], [0]], [0, 0], [0, 0], 1))

    def test_lattice_proposal_and_integer_improvement(self):
        self.assertEqual(rounding.propose(), free.RECIPE)
        self.assertEqual(rounding.propose(11), free.INNER_RECIPE)
        for old, new in zip(free.CANDIDATE, free.INNER_RECIPE, strict=True):
            self.assertEqual(sum(new), 10**11)
            self.assertLessEqual(max(abs(x-y) for x, y in zip(old[:6], new[:6])), 11)
        previous = (
            (1026555974, 2479789906, 6038791951, 10822018513, 11364992598, 14556049689, 53711801369),
            (10736302646, 8314154594, 6355127996, 31336563909, 20090024835, 9138977751, 14028848269),
        )
        for pair, lower in ((previous, 4994368923149031734),
                            (free.INNER_RECIPE, 4994368923149319209),
                            (free.RECIPE, 4994368923149319267)):
            system = free._scaled_system(pair)
            self.assertTrue(free._above(system, Q(lower, 10**22)))
            self.assertFalse(free._above(system, Q(lower+1, 10**22)))

    def test_common_denominator_can_beat_the_fixed_grid_with_fewer_counts(self):
        # Compare on the full node kernel. The proposal ranking is not evidence.
        for maximum, count, lower in (
                (2*10**10, 17248348842, 499436892314931927696982),
                (10**11, 97476184945, 499436892314931930676186)):
            pair = rounding.flexible(maximum)
            self.assertEqual(tuple(map(sum, pair)), (count, count))
            self.assertLess(count, maximum)
            system = free._scaled_system(pair)
            low = Q(lower, 10**27)
            self.assertTrue(free._above(system, low))
            self.assertFalse(free._above(system, low+Q(1, 10**27)))
            self.assertFalse(free._above(free._scaled_system(free.RECIPE), low))
        with self.assertRaisesRegex(ValueError, 'invalid search'):
            rounding.flexible(0)

    def test_independent_preparation_totals(self):
        # The search ranks only proposals. The bordered test uses the
        # rational populations and both exposures have weight 1/2.
        pair = rounding.flexible(80*10**9, radius=4, offsets=range(-128,129))
        self.assertEqual(tuple(map(sum,pair)), (75058095472,75058095376))
        self.assertLess(max(map(sum,pair)), 97476184945)
        system = free._scaled_system(pair)
        low = Q(499436892314931930773449196,10**30)
        self.assertGreater(low, Q(499436892314931930676187,10**27))
        self.assertTrue(free._above(system,low))
        self.assertFalse(free._above(system,low+Q(1,10**30)))
        with self.assertRaisesRegex(ValueError, 'offset'):
            rounding.flexible(6,offsets=(-6,))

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

    def test_cell_ceiling_uses_the_same_two_labels(self):
        def point(row):
            return tuple(Q(x, sum(row)) for x in row)

        p = point((3, 3, 5, 7, 11, 13, 17))
        q = point((1, 1, 4, 6, 8, 15, 20))
        self.assertEqual(free._cell_ceiling(((p,), (q,))), 0)
        r = point((1, 4, 1, 6, 8, 15, 20))
        # Different colliding pairs in the two shots cannot force zero.
        self.assertEqual(free._cell_ceiling(((p,), (r,))), Q(2, 59)**2/64)
        # Adding q removes the equality in r at labels 1 and 3. The
        # tighter common constraint now comes from labels 1 and 2.
        self.assertEqual(free._cell_ceiling(((p,), (q, r))), Q(3, 55)**2/64)
        a, b = map(point, free.RECIPE)
        lo = Q(4994368923149319267, 10**22)
        self.assertGreater(free._cell_ceiling(((a, p), (b, q))), lo**2)
        # Independent enumeration of the Cartesian product of vertices.
        # Maximize each *fixed* two-site test before taking their minimum.
        for left, right in [((p, a), (q, r, b)), ((p,), (q, r)), ((a,), (b,))]:
            caps = []
            for i in range(7):
                for j in range(i):
                    caps.append(max(((x[i]-x[j])**2 + (y[i]-y[j])**2)/64
                                    for x, y in product(left, right)))
                    caps.extend(free.RANK_SQ*max((x[i]+x[j])**2 for x in group)
                                for group in (left, right))
            self.assertEqual(free._cell_ceiling((left, right)), min(caps))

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
