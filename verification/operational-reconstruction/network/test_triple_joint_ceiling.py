import unittest
from fractions import Fraction as Q
from math import prod

import triple_joint_ceiling as joint


class JointCeilingTest(unittest.TestCase):
    def test_exact_certificate(self):
        self.assertEqual(joint.verify(), Q(11177, 32000000))
        self.assertLess(joint.BOUND, Q(1869, 100000)**2)

    def test_contrast_certificate(self):
        from triple_family import TARGET
        coeff = joint.contrast()
        self.assertTrue(all(x >= 0 for x in coeff.values()))
        self.assertEqual(sum(x > 0 for x in coeff.values()), 4347)
        self.assertLess(min(joint.contrast(17).values()), 0)
        for dimension, threshold in ((5, Q(4, 1000)), (6, Q(57, 10000))):
            cap, fraction = joint.covered_fraction(dimension=dimension)
            self.assertLess(cap, TARGET**2)
            self.assertGreater(fraction, threshold)
        with self.assertRaisesRegex(ValueError, 'expected a facet'):
            joint.covered_fraction(dimension=4)

    def test_contrast_clearing(self):
        # Independent rational evaluation, including the wall a=b where
        # division of B by the squared contrast would be undefined.
        poly = joint.contrast()
        for weights in ((2, 7, 3, 5, 9), (5, 0, 3, 0, 0), (1, 20, 2, 8, 0)):
            a, d, i, delta, slack = map(Q, weights)
            b, j = a+d, i+delta
            s, t = i+j, (a+b)/2
            S = slack+s
            bracket = (i*j/(a+s)/(b+s))**2
            den = (a+s)*(b+s)*(2*t+2*s)
            for c in (a, b):
                den *= c+S
                for k in (i, j):
                    den *= c+k
                    center = (2*c+S)/(2*(c+S)*(c+k))
                    bracket += (c*k*(1/(c+s)-center)/(t+s))**2
            expected = den**2*(1-16*bracket)
            actual = sum(n*prod(w**((e >> (5*k)) % 32) for k, w in enumerate(weights))
                         for e, n in poly.items())
            self.assertEqual(actual, expected)

    def test_detect_too_small_limit(self):
        # Balanced spectators, one endpoint zero, at the first bin edge.
        vertex = (0, 186, 907, 907)
        cell = next(c for c in joint.cells(0, 93) if vertex in c)
        self.assertLess(joint.residual(cell, 84)[20 << (5*cell.index(vertex))], 0)

    def test_polynomial_against_rational_row_bound(self):
        # Evaluate the unreduced rational expression independently of
        # the denominator cancellation and polynomial implementation.
        weights = (2, 7, 1, 8, 3)
        for lo, hi, limit in ((93, 220, 85), (143, 1000, 123)):
            cell = next(joint.cells(lo, hi))
            scale = 2*joint.SCALE*sum(weights)
            a, b, i, j = (Q(sum(w*v for w, v in zip(weights, column)), scale)
                          for column in zip(*cell))
            s, S, t = i+j, 1-a-b, (a+b)/2
            bound = (i*j/(a+s)/(b+s))**2
            den = (a+s)*(b+s)*(2*t+2*s)
            for c in (a, b):
                den *= c+S
                for k in (i, j):
                    den *= c+k
                    r = (2*c+S)/(2*(c+S)*(c+k))
                    bound += (c*k*(1/(c+s)-r)/(t+s))**2
            expected = den**2*(limit**2 - 16*joint.SCALE**2*(b-a)**2*bound)
            p = joint.residual(cell, limit)
            value = sum(n*prod(w**((e >> (5*k)) % 32) for k, w in enumerate(weights))
                        for e, n in p.items())
            self.assertEqual(value, expected*scale**20)


if __name__ == '__main__':
    unittest.main()
