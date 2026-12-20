"""Cross-check the line tests against the original measurement and the atlas."""
from fractions import Fraction as Q
from io import StringIO
from itertools import product
from unittest import TestCase
from unittest.mock import patch

from check_observed_noise import PAIRS, TRIPLES
import triple_chord as chord
import triple_family as fam
import triple_free_pair as free


def blend(p, q, t):
    return tuple((1-t)*x+t*y for x, y in zip(p, q, strict=True))


def raw(p, z):
    return tuple(p[i]*p[j]*sum(z[k]/sum(p[l] for l in block)
                               for k, block in enumerate(TRIPLES) if i in block and j in block)
                 for i, j in PAIRS)


class FamilyTests(TestCase):
    def setUp(self):
        self.p = (0, 1, 2, 3, 1, 1, 2)
        self.q = (2, 1, 1, 2, 4, 1, 0)
        self.eps = Q(1, 1000)

    def test_independent_probes_and_endpoints(self):
        stream = StringIO()
        self.assertGreaterEqual(fam.certify(self.p, self.q, self.eps, stream=stream), 36)
        row = tuple(map(int, stream.getvalue().split()))
        v, w = row[14:49], row[49:]
        self.assertGreaterEqual(fam.verify(self.p, self.q, v, w, self.eps), 36)
        # These are interior convex combinations of perturbed endpoints.
        p, q = [blend(tuple(Q(x, sum(c)) for x in c),
                      tuple(Q(x*x, sum(y*y for y in c)) for x in c), self.eps)
                for c in (self.p, self.q)]
        r = tuple(x-y for x, y in zip(fam._mul(p, v), fam._mul(q, w)))
        for b, d in product([Q(0), Q(1, 5), Q(1)], [Q(0), Q(1, 3), Q(1)]):
            s, t = blend(p, q, b), blend(p, q, d)
            x = fam._mul(s, blend(w, v, d))
            y = fam._mul(t, blend(w, v, b))
            z = tuple(i+j for i, j in zip(x, y))
            self.assertTrue(any(z))
            for i in range(7):
                self.assertEqual(sum(z[j] for j, block in enumerate(TRIPLES) if i in block), 0)
            for shot, coef in ((s, b-d), (t, d-b)):
                self.assertEqual(raw(shot, z), tuple(coef*x for x in raw(shot, r)))
            self.assertLess(sum(x*x for x in raw(s, z)+raw(t, z)),
                            2*fam.TARGET**2*sum(x*x for x in z))

    def test_bad_witness_and_domain(self):
        zero = (0,)*35
        self.assertEqual(fam.verify(self.p, self.q, zero, zero, self.eps), 0)
        with self.assertRaisesRegex(ValueError, 'invalid pair kernel'):
            fam.verify(self.p, self.q, zero, (1,)+zero[1:], self.eps)
        for eps in [Q(-1), Q(1), 0.001]:
            with self.assertRaisesRegex(ValueError, 'radius'):
                fam.certify(self.p, self.q, eps)
        with self.assertRaisesRegex(ValueError, 'triple masses'):
            fam.certify((0, 0, 0, 1, 2, 3, 4), self.q, self.eps)

    def test_winning_pair_cannot_be_excluded(self):
        self.assertTrue(free._above(free._scaled_system(free.RECIPE), fam.TARGET))
        self.assertEqual(fam.certify(*free.RECIPE, self.eps), 0)
        seg = chord._chord(*(tuple(Q(x, sum(c)) for x in c) for c in free.RECIPE))
        a, b = chord._counts(seg)
        self.assertEqual(fam.certify(a, b, self.eps), 0)

    def test_no_local_acceptance_in_strict_mode(self):
        pair = tuple(tuple(Q(x, sum(c)) for x in c) for c in free.RECIPE)
        singleton = tuple((p, p) for p in pair)
        with self.assertRaisesRegex(ValueError, 'unresolved point'):
            chord.strict_cover(singleton, fam.TARGET)
        with self.assertRaisesRegex(ValueError, 'invalid strict'):
            chord.strict_cover(singleton, fam.TARGET, fam.TARGET/4)
        proof = fam.secondary()
        self.assertEqual(proof['cover']['local'], 0)
        self.assertGreater(proof['cover']['excluded'], 0)
        self.assertLess(proof['gain'][1], fam.TARGET)
        self.assertGreater(proof['gain'][0], Q(47, 100000))

    def test_orbit_coverage(self):
        atlas = list(fam.atlas(12))
        self.assertEqual(len(atlas), 8778)
        self.assertEqual(sum(fam.multiplicity(*r) for r in atlas), 42*923**2)
        self.assertEqual(fam.count(12), 42*923**2)
        # For a smaller case, actually check the entire orbit stream.
        result = fam.audit(7)
        self.assertEqual(result['labelled'], 42*7**2)
        self.assertEqual(result['unresolved'], 0)
        with patch.object(fam, 'atlas', return_value=[]):
            with self.assertRaisesRegex(ValueError, 'orbit accounting'):
                fam.audit(7)
        with patch.object(fam, 'certify', return_value=0):
            self.assertGreater(fam.audit(7)['unresolved'], 0)
