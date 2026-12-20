"""Independent checks of the population-dependent contrast bound."""
from fractions import Fraction as Q
from itertools import product
from math import prod
from unittest import TestCase
from unittest.mock import patch

import triple_warp as warp


def evaluate(forms, weights):
    return tuple(sum(c*w for c, w in zip(f, weights, strict=True)) for f in forms)


def original(a, b, i, j, S):
    """Rational expression with no cancellation or polynomial arithmetic."""
    a, b, i, j, S = map(Q, (a, b, i, j, S))
    s, t = i+j, (a+b)/2
    C = (i*j/((a+s)*(b+s)))**2
    den = (a+s)*(b+s)*(2*t+2*s)
    for c in (a, b):
        den *= c+S
        for k in (i, j):
            den *= c+k
            R = 1/(c+S) if 2*k >= S else (2*c+S)/(2*(c+S)*(c+k))
            C += (c*k*(1/(c+s)-R)/(t+s))**2
    return den**2*(S**2-16*(a+b+S)**2*C)


class WarpTest(TestCase):
    def test_cones_include_both_walls(self):
        for a, g, i, d, r in product(range(4), repeat=5):
            m = min(d, r)
            weights = abs(a-m), g, i, abs(d-r), min(a, m)
            expected = a, a+g, i, i+d, 2*i+d+r
            for large, high in product((True, False), repeat=2):
                if (d-r)*(1 if large else -1) >= 0 and (a-m)*(1 if high else -1) >= 0:
                    self.assertEqual(evaluate(warp.cone(large, high), weights), expected)

    def test_coefficients_against_original_fractions(self):
        counts = []
        for large, high in product((True, False), repeat=2):
            polynomial = warp.residual(large, high)
            self.assertGreaterEqual(min(polynomial.values()), 0)
            counts.append(sum(n > 0 for n in polynomial.values()))
            powers = [(tuple((e >> (5*k)) % 32 for k in range(5)), n)
                      for e, n in polynomial.items()]
            self.assertTrue(all(sum(p) == 20 for p, _ in powers))
            # Interior, two cone walls and the tie a=b, then a=0 or m=0.
            for w in ((5, 2, 3, 1, 7), (0, 0, 2, 0, 9), (3, 4, 1, 8, 0)):
                expected = original(*evaluate(warp.cone(large, high), w))
                actual = sum(n*prod(x**p for x, p in zip(w, powers_, strict=True))
                             for powers_, n in powers)
                self.assertEqual(actual, expected)
        self.assertEqual(counts, [9776, 9198, 7426, 7172])

    def test_detect_too_strong_bound(self):
        # At a=0, i=j=S/2 the first summand alone forces the constant 16.
        bad = warp.residual(False, False, multiplier=17)
        self.assertLess(min(bad.values()), 0)
        with patch.object(warp, 'residual', return_value=bad):
            with self.assertRaisesRegex(ArithmeticError, 'invalid population bound'):
                warp.verify()
