"""Exact and adversarial controls for the continuous local certificate."""
from fractions import Fraction as Q
from unittest import TestCase

import numpy as np

import triple_free_pair as free
import triple_pair_local as local
from check_observed_noise import PAIRS, TRIPLES


class LocalPairTests(TestCase):
    def test_local_certificate(self):
        result = local.certify()
        lo, hi = result['gain']
        self.assertEqual((lo, hi), (Q(499436892314931930841971805, 10**30),
                                    Q(499436892314931930841971806, 10**30)))
        self.assertLess(result['contraction'], 1)
        self.assertLess(result['distance'], Q(8, 10**12))
        self.assertLess(result['distance'], result['region'])
        self.assertEqual(result['rho'], 4)
        self.assertGreaterEqual(result['region'], Q(1, 2**33))
        different = False
        for row, box in zip(local.CANDIDATE, result['probabilities']):
            for n, (a, b) in zip(row[:6], box[:6], strict=True):
                self.assertEqual(round(a*sum(row)), n)
                self.assertEqual(round(b*sum(row)), n)
            for n, (a, b) in zip(row, box):
                self.assertLess(0, a)
                self.assertLess(a, b)
                different |= not a <= Q(n, sum(row)) <= b
        self.assertTrue(different, 'rounded pair is not the maximizer')

        regions = tuple(free._regions(result))
        cells = []
        for pair in (free.INNER_RECIPE, free.INNER_RECIPE[::-1]):
            order = sorted(range(7), key=pair[0].__getitem__, reverse=True)
            cell = tuple((tuple(Q(row[i], sum(row)) for i in order),) for row in pair)
            self.assertTrue(free._covered(cell, regions))
            cells.append(cell)
        # The larger box contains a better recipe outside the local cube.
        for pair in (free.RECIPE, free.RECIPE[::-1]):
            order = sorted(range(7), key=pair[0].__getitem__, reverse=True)
            cell = tuple((tuple(Q(row[i], sum(row)) for i in order),) for row in pair)
            self.assertFalse(free._covered(cell, regions))
        # Vertices covered by different regions cannot discharge a simplex.
        mixed = tuple(x + y for x, y in zip(*cells))
        self.assertFalse(free._covered(mixed, regions))

    def test_bad_frame_bad_multiplier_and_nonstationary_seed(self):
        w, y = local._frame(local.CANDIDATE)
        corrupt = w.midpoint()
        corrupt.m = corrupt.m.copy()
        corrupt.m[0, 0] += 1
        with self.assertRaisesRegex(ValueError, 'kernel projection'):
            local._check(corrupt, y, 1)
        with self.assertRaisesRegex(ValueError, 'Krawczyk inclusion'):
            local._check(w, y, 1 << 100)
        y.m[13] = 2*local.UNIT
        with self.assertRaisesRegex(ValueError, 'dual not strictly positive'):
            local._system(y, w, certify=True)
        with self.assertRaisesRegex(ValueError, 'integer midpoint'):
            local._Box([0.5])
        self.assertFalse(local._positive(local._Box([[1, 2], [2, 1]])))
        with self.assertRaisesRegex(ValueError, 'outside open simplex'):
            local._region(w, y, 1, 4, local.UNIT)

    def test_sparse_second_derivatives_against_fraction_expansion(self):
        # The identity frame exposes every operator entry. Differentiate
        # numerator and reciprocal independently over the rationals.
        unit = local.UNIT
        x = local._Box([n*(unit//64) for n in (1, 2, 3, 5, 8, 13)])
        value, slope, second = local._shot(x, local._eye(len(TRIPLES)))
        p = [Q(n, unit) for n in x.m]
        p.append(1-sum(p))

        def check(enclosure, position, exact):
            self.assertLessEqual(abs(exact*unit-enclosure.m[position]), enclosure.r[position])

        def d(i, k):
            return int(i == k)-int(i == 6)

        for row, (i, j) in enumerate(PAIRS):
            offset = 0
            for col, block in enumerate(TRIPLES):
                if i not in block or j not in block:
                    check(value, (row, col), 0)
                    continue
                s = sum(p[b] for b in block)
                u = p[i]*p[j]
                ds = [sum(d(b, k) for b in block) for k in range(6)]
                du = [p[j]*d(i, k)+p[i]*d(j, k) for k in range(6)]
                check(value, (row, col), u/s)
                for k in range(6):
                    check(slope, (k, row, col), du[k]/s-u*ds[k]/s**2)
                    for h in range(6):
                        cross = d(i, k)*d(j, h)+d(j, k)*d(i, h)
                        v = (cross/s-(du[k]*ds[h]+du[h]*ds[k])/s**2
                             + 2*u*ds[k]*ds[h]/s**3)
                        check(second, (k, h, row, offset), v)
                offset += 1

    def test_mixed_jacobian_by_directional_secant(self):
        w, y = local._frame(local.CANDIDATE)
        step = local._Box([(-1)**i*(i+1)*(local.UNIT >> 78) for i in range(15)])
        lower, _ = local._system(y-step, w)
        upper, _ = local._system(y+step, w)
        _, jac = local._system(local._Box(y.m, abs(step.m)), w)
        mismatch = upper-lower-jac @ (step*2)
        self.assertTrue(np.all(abs(mismatch.m) <= mismatch.r))

    def test_regional_hessian_away_from_stationarity(self):
        # Check the full Hessian against a secant of the penalized gradient
        # at fixed level and multiplier, away from S=0.
        w, y = local._frame(local.CANDIDATE)
        y.m[12] -= local.UNIT >> 14
        step = local._Box([(i-5)*(local.UNIT >> 78) for i in range(12)] + [0]*3)
        rho = 4

        def gradient(point):
            f, jac = local._system(point, w)
            scalar = (jac[0, :12]*f[0] + jac[1, :12]*f[1]*2 + jac[2, :12]*f[2])
            return f[3:]-scalar*rho

        h = local._system(local._Box(y.m, abs(step.m)), w, certify=True, penalty=rho)
        mismatch = gradient(y+step)-gradient(y-step)-h @ (step[:12]*2)
        self.assertTrue(np.all(abs(mismatch.m) <= mismatch.r))
