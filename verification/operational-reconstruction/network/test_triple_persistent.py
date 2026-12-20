"""Exact controls for loss of information on a whole preparation line."""
from fractions import Fraction
from unittest import TestCase
from unittest.mock import patch

import triple_persistent as line
from check_observed_noise import AXES, PAIRS, TRIPLES


Q = (3, 7, 19, 37, 53, 89, 111)


def shifted(delta):
    return tuple(x+y for x, y in zip(Q, delta, strict=True))


class PersistentTests(TestCase):
    def test_local_spans(self):
        line.check_local_kernels()
        with patch.object(line, '_alternating', side_effect=lambda blocks, _: (1,)*len(blocks)):
            with self.assertRaisesRegex(ValueError, 'local cancellation'):
                line.check_local_kernels()

    def test_four_parabola_losses(self):
        q = tuple(range(1, 8))
        for a, matching in ((28, ((0, 5), (1, 4), (2, 3))),
                            (34, ((0, 6), (1, 5), (2, 4))),
                            (52, ((1, 6), (2, 5), (3, 4)))):
            p = tuple(a+3*i*i for i in q)
            result = line.classify(p, q)
            self.assertEqual(result.nullities, (14, 1, 1, 1, 1))
            self.assertEqual(result.matchings, (matching,))
            # Verify an extrapolated shot directly, outside the sampled segment.
            x = tuple(p[i]-q[i] for i in AXES)
            z, = result.witnesses
            self.assertEqual(sum(bool(v) for v in z), 8)
            for i, j in PAIRS:
                self.assertEqual(sum(Fraction(x[i]*x[j]*v, sum(x[k] for k in block))
                                     for block, v in zip(TRIPLES, z, strict=True)
                                     if i in block and j in block), 0)
        # Every pair fails at a=322, while a third distinct shot suffices.
        result = line.classify(tuple(322+3*i*i for i in q), q)
        self.assertEqual(result.nullities, (14, 1, 0, 0, 0))
        self.assertEqual(result.witnesses, ())

    def test_overlapping_witnesses_and_multiplicities(self):
        for delta, count, dimension in (
                ((1, 1, 2, 2, -3, -3, 0), 1, 1),
                ((1, 1, 1, 1, -2, -2, 0), 3, 2),
                ((1, 1, 1, 1, -2, -2, -2), 9, 4),
                ((1, 1, 1, 1, 1, -2, -2), 15, 5),
                ((0, 0, 0, 0, 0, 0, 1), 15, 5),
                ((0,)*7, 105, 14)):
            result = line.classify(shifted(delta), Q)
            self.assertEqual(len(result.matchings), count)
            self.assertEqual(result.nullities, (14,)+(dimension,)*4)

    def test_invertible_mixing_and_rational_rescaling(self):
        p = shifted((1, 1, 2, 2, -3, -3, 0))
        original = line.classify(p, Q)
        first = tuple(Fraction(2*p[i]+Q[i], 10**30) for i in AXES)
        second = tuple(Fraction(p[i]+3*Q[i], 71) for i in AXES)
        mixed = line.classify(first, second)
        self.assertEqual(mixed.matchings, original.matchings)
        self.assertEqual(mixed.nullities, original.nullities)
        self.assertEqual(line.classify(first, first).nullities, (14,)*5)

    def test_parallel_segments_alone_do_not_suffice(self):
        for delta in ((1, 1, 2, 2, -2, -2, 0), (1, 1, 2, 2, -3, -2, -1)):
            result = line.classify(shifted(delta), Q)
            self.assertEqual(result.matchings, ())
            self.assertEqual(result.nullities, (14, 0, 0, 0, 0))
        # A uniform shot obstructs a pair without a persistent witness.
        self.assertEqual(line.classify((1,)*7, Q).nullities, (14, 1, 0, 0, 0))

    def test_reject_invalid_inputs_and_corrupt_certificates(self):
        for invalid in (Q[:-1], (1.0,)*7, (0,)+Q[1:], (-1,)+Q[1:]):
            with self.assertRaisesRegex(ValueError, 'positive rational'):
                line.classify(invalid, Q)
        p = shifted((1, 1, 2, 2, -3, -3, 0))
        with patch.object(line, '_witnesses', return_value=()):
            with self.assertRaisesRegex(ValueError, 'dimension mismatch'):
                line.classify(p, Q)
        with patch.object(line, '_witnesses', return_value=(((), (1,)*35),)):
            with self.assertRaisesRegex(ValueError, 'invalid persistent witness'):
                line.classify(p, Q)
