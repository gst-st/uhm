"""Independent rank and interpolation controls for the parabolic path."""
from fractions import Fraction
from unittest import TestCase
from unittest.mock import patch

import triple_free_pair as free
import triple_pair_challenge as challenge
import triple_parabola as curve


class ParabolaTests(TestCase):
    def test_complete_certificate(self):
        first, second, last = curve.certify()
        self.assertEqual(first, (15206620920, 21285764124, 11508952395, 2773239840,
                                 2539418316, 1619930640, 298346880))
        self.assertEqual(second, (298346880, 1882890720, 4616431056, 5141580288,
                                  2673077904, 630497088, 169148928))
        self.assertEqual(last, (169148928, 21355360, 6351316, 450744, 13931, 254, 3))

    def test_original_integer_response(self):
        q = tuple(range(1, 8))
        for a in (0, *curve.ROOTS, 27, 29, 33, 35, 51, 53, 321, 323):
            pair = tuple(a+3*i*i for i in q), q
            self.assertEqual(free._above(free._scaled_system(pair), Fraction(0)),
                             a not in curve.ROOTS)
        w = challenge._frame()
        for a in (-147, -3):
            self.assertEqual(len(curve._matrix_at(w, a)[0]), 35)

    def test_false_claims_and_missing_interpolation_node(self):
        with self.assertRaisesRegex(ValueError, 'invalid factors'):
            curve.certify((28, 28, 52, 322))
        with self.assertRaisesRegex(ValueError, 'interpolation mismatch'):
            curve.certify((28, 34, 52, 321))
        # Alternating signs alone cannot cover the positive half-axis.
        with self.assertRaisesRegex(ValueError, 'positive interval'):
            curve.certify(sextic=(1, -100, 1, -1, 1, -1, 1))
        evaluate = curve._matrix_at

        def altered(w, a):
            pivots, value = evaluate(w, a)
            return pivots, value+int(a == 14)

        with patch.object(curve, '_matrix_at', side_effect=altered):
            with self.assertRaisesRegex(ValueError, 'interpolation mismatch'):
                curve.certify()
