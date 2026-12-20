"""Fraction checks of the two-site contrast with the adjusted row centre."""
from fractions import Fraction as Q
from itertools import product
from math import prod
from unittest import TestCase
from unittest.mock import patch

import triple_warp as warp


def original(a, b, i, j, S, *, mixed=2, multiplier=16):
    """Compute the original row differences before clearing denominators."""
    a, b, i, j, S = map(Q, (a, b, i, j, S))
    s, t, T = i+j, (a+b)/2, a+b+S
    C = (i*j/((a+s)*(b+s)))**2
    den = 5*(a+s)*(b+s)*(2*t+2*s)
    for c, d in ((a, b), (b, a)):
        den *= c+S
        for k in (i, j):
            den *= c+k
            peak = max(S, 2*k)
            R = (2*c+peak+(2*S-peak)*d/(5*(d+S)))/(2*(c+S)*(c+k))
            C += (c*k*(1/(c+s)-R)/(t+s))**2
    return den**2*(S**2-multiplier*(T**2+mixed*a*b)*C)


class SharpWarpTest(TestCase):
    def test_expansion_against_positive_populations(self):
        for large, high in product((True, False), repeat=2):
            poly = warp.residual(large, high, sharp=True)
            powers = [(tuple((e >> (5*k)) % 32 for k in range(5)), n)
                      for e, n in poly.items()]
            self.assertTrue(all(sum(p) == 20 and n >= 0 for p, n in powers))
            # Use the inverse gap map independently of warp.cone. Include
            # both cone walls, a=b and a case with a dominant spectator.
            for delta, gap, i, step, base in ((5, 2, 3, 1, 7), (0, 0, 2, 0, 9),
                                               (0, 4, 1, 7, 3), (2, 5, 3, 0, 1)):
                a = base+delta if high else base
                m = base if high else base+delta
                j = i+m+step if large else i+m
                S = 2*i+2*m+step
                w = delta, gap, i, step, base
                actual = sum(n*prod(x**p for x, p in zip(w, powers_, strict=True))
                             for powers_, n in powers)
                self.assertEqual(actual, original(a, a+gap, i, j, S))

    def test_verification_and_negative_control(self):
        self.assertEqual(warp.verify(sharp=True), (9772, 9198, 7424, 7172))
        bad = warp.residual(False, False, multiplier=17, sharp=True)
        self.assertLess(min(bad.values()), 0)
        with patch.object(warp, 'residual', return_value=bad):
            with self.assertRaisesRegex(ArithmeticError, 'invalid population bound'):
                warp.verify(sharp=True)

    def test_mixed_coefficient_three_fails_on_positive_inputs(self):
        # Three additional positive spectators can share the remaining 1/1000.
        point = (1, 1, 10, 10, Q(20001, 1000))
        self.assertGreater(original(*point), 0)
        self.assertLess(original(*point, mixed=3), 0)
        self.assertLess(original(*point, multiplier=17), 0)
