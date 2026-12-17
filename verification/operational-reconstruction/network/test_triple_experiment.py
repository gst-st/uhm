"""Independent controls for the continuous and discretised design bounds."""
from fractions import Fraction as Q
from itertools import combinations, combinations_with_replacement
from math import comb, prod
from unittest import TestCase

import numpy as np

import triple_ceiling as cert
import triple_experiment as design
from triple_noise_contracts import cubic_terms, matchings
from triple_recovery import recover
from check_observed_noise import MIXED, PAIRS, TRIPLES, covariance


def evaluate(poly, x):
    return sum(c * prod(x[i] for i in key) for key, c in poly.items())


class DesignTests(TestCase):
    def test_export_preserves_fractions_and_site_order(self):
        from csv import reader
        from io import StringIO
        buf = StringIO()
        plan = design.orbit(design.balanced_recipe(Q(1, 1000)))
        design.write_plan(buf, plan)
        rows = reader(buf.getvalue().splitlines())
        self.assertEqual(next(rows)[2:], [f'site_{i+1}' for i in range(7)])
        for i, (row, p) in enumerate(zip(rows, plan, strict=True), 1):
            index, total, *counts = map(int, row)
            self.assertEqual((index, total), (i, sum(counts)))
            self.assertEqual(tuple(Q(x, total) for x in counts), p)
        with self.assertRaises(ValueError):
            design.write_plan(buf, [[1, 2, 3]])

    def test_certificate_and_rejection(self):
        cert.verify()
        # Delete the largest positive square in one of the local majorants.
        (a, b), *others = cert.MAJORANTS
        with self.assertRaisesRegex(ArithmeticError, 'local majorant'):
            cert.verify((((a[:7] + (0,) + a[8:]), b), *others))
        # Native Verum inputs must match an independent full expansion.
        cubic = cert.global_residual(cert.MAJORANTS)
        for key in combinations_with_replacement(range(7), 3):
            self.assertEqual(cubic.get(key, 0), sum(cubic_terms(key)))

    def test_quartet_expression(self):
        for m in (1, 2, 3):
            poly = cert.local_residual(m, cert.MAJORANTS)
            for values in [(1, 1, 1, 1, 1, 1), (7, 2, 11, 5, 3, 13),
                           (0, 3, 0, 1, 4, 2), (4, 0, 3, 2, 0, 0)]:
                *f, u, extra = values
                f[m] += u
                p = [sum(f[i:]) for i in range(4)]
                t = sum(p) + extra + (4-m)*u
                total = Q()
                for i, j in combinations(range(4), 2):
                    x, y = [Q(p[i]*p[j], p[i]+p[j]+p[k]) for k in range(4)
                            if k not in (i, j)]
                    total += (x-y)**2
                denominator = prod(sum(p) - v for v in p)**2
                h = cert.majorant(m, f, t-5*u, u, cert.MAJORANTS)
                self.assertEqual(evaluate(poly, values), denominator * (h - 360*t*total))

    def test_pruning_and_complete_small_grids(self):
        for units in (7, 9, 16, 25, 30):
            cases = list(design.partitions(units))
            lo, hi = design.enclosure(np.array(cases, dtype=np.int64), units)
            scores = {p: design.spread(p) for p in cases}
            for p, a, b in zip(cases, lo, hi, strict=True):
                self.assertLessEqual(int(a), scores[p]*design.SCALE**2)
                self.assertGreaterEqual(int(b), scores[p]*design.SCALE**2)
            top = max(scores.values())
            self.assertEqual(design.grid_optimum(units), (
                len(cases), comb(units-1, 6), tuple(p for p in cases if scores[p] == top), top/140))

    def test_percentage_grid_and_gram(self):
        count, mass, winners, score = design.grid_optimum()
        self.assertEqual((count, mass), (407254, comb(99, 6)))
        self.assertEqual(winners, ((1, 1, 19, 19, 20, 20, 20),))
        self.assertEqual(score, Q(4786923586729765343, 12075942974117880000000))
        design.verify_design(winners[0])

    def test_balanced_recovery_from_actual_outcome_formula(self):
        y = Q(1, 1000)
        design.verify_design(design.balanced_recipe(y))
        recipes = design.orbit(design.balanced_recipe(y))
        self.assertEqual(len(recipes), 21)
        raw = []
        for p in recipes:
            k = covariance(p, MIXED)
            raw.append([k[i][j] for i, j in PAIRS])
        fit = recover(recipes, raw)
        target = [sum(float(w) for line, w in MIXED if line == frozenset(b)) for b in TRIPLES]
        np.testing.assert_allclose(fit.weights, target, atol=1e-13, rtol=0)
        self.assertAlmostEqual(fit.gain**2, float(design.balanced_gain(y)), places=15)
        self.assertLess(fit.residual, 1e-14)

    def test_strict_ceiling_and_positive_floor(self):
        last = Q()
        for power in range(1, 9):
            y = Q(1, 10**power)
            g = design.balanced_gain(y)
            self.assertLess(last, g)
            self.assertLessEqual(140*g, Q(1, 15) - Q(179, 630)*y)
            last = g
        self.assertLess(1 - 2100*last, Q(1, 10**6))

    def test_limiting_exposure_all_relabellings(self):
        cuts = [m for sites in combinations(range(7), 6) for m in matchings(sites)]
        self.assertEqual(len(cuts), 105)
        # Each visible pair gets coefficient 30/(5·number of bright sites).
        vectors = np.array([[prod(int(a in t) - int(b in t) for a, b in m)
                             for t in TRIPLES] for m in cuts], dtype=np.int64)
        incidence = np.array([[int(i in t and j in t) for t in TRIPLES]
                              for i, j in PAIRS], dtype=np.int64)
        for low in PAIRS:
            bright = np.array([len(set(t).difference(low)) for t in TRIPLES])
            visible = np.array([int(set(e).isdisjoint(low)) for e in PAIRS])
            raw = incidence * visible[:, None] * (6 // bright)
            energy = ((vectors @ raw.T)**2).sum(axis=1)
            np.testing.assert_array_equal(energy, [0 if low in m else 4 for m in cuts])
