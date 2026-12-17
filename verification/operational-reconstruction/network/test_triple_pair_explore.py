"""Exact and adversarial checks for geometric exclusions and search scoring."""
from fractions import Fraction as Q
from math import factorial
from unittest import TestCase
from unittest.mock import patch

import numpy as np

import triple_free_pair as free
import triple_pair_design as design
import triple_pair_explore as explore


def probabilities(row):
    return tuple(Q(n, sum(row)) for n in row)


class PairExplorationTests(TestCase):
    def test_dimensions_and_orientation(self):
        n, p, e = design._NODE, design._PAIR, design._ENDS
        np.testing.assert_array_equal(n @ n.T, 10*np.eye(7) + 5)
        np.testing.assert_array_equal(p @ p.T, 3*np.eye(21) + e @ e.T)
        swap = (1, 0, 2, 3, 4, 5, 6)
        self.assertEqual(np.any(n != n[list(swap)], axis=0).sum(), 20)

    def test_six_collinear_but_five_can_work(self):
        p = (1, 2, 3, 4, 5, 6, 7)
        q = (13, 11, 9, 7, 5, 3, 2)
        pair = ((probabilities(p),), (probabilities(q),))
        self.assertEqual(explore.strip_ceiling(pair, (2*sum(p), sum(q)), 6), 0)
        self.assertFalse(free._above(free._scaled_system((p, q)), Q(0)))
        five = (1, 1, 1, 1, 1, 3, 3)
        self.assertTrue(free._above(free._scaled_system((five, p)), Q(98, 10**6)))
        self.assertEqual(design.bounds(five, p), (Q(98431331, 10**12), Q(98431332, 10**12)))

    def test_five_on_ray_and_exact_kernel_witness(self):
        p = (1, 2, 3, 4, 5, 1, 3)
        q = (1, 2, 3, 4, 5, 6, 7)
        pair = ((probabilities(p),), (probabilities(q),))
        ratio = Q(sum(q), sum(p))
        self.assertEqual(explore.ray_ceiling(pair, ratio, (5, 6)), 0)
        self.assertFalse(free._above(free._scaled_system((p, q)), Q(0)))

        # Independently construct x for the unnormalized rows (lambda=1).
        # Lagrange weights w annihilate the first four powers of 1,...,5.
        w = np.array([1, -4, 6, -4, 1])
        h = np.outer(w, w)*np.subtract.outer(q[:5], q[:5])**2
        self.assertFalse(np.any(h.sum(axis=1)))
        self.assertFalse(np.any(h @ q[:5]))
        c = (p[6]-q[6], q[5]-p[5])
        mp, mq = np.array([p, q]) @ design._NODE
        x = np.zeros(35, dtype=int)
        for k, (i, j, s) in enumerate(design.TRIPLES):
            if j < 5 <= s:
                x[k] = 36*mp[k]*mq[k]*c[s-5]*h[i, j]
        internal = design._NODE[5:].sum(axis=0) == 0
        edges = design._ENDS[:, 5:].sum(axis=1) == 0
        incidence = design._PAIR[edges][:, internal]
        e = design._ENDS[edges, :5]
        ident = np.eye(10, dtype=int)
        np.testing.assert_array_equal(incidence @ incidence.T, ident + e @ e.T)
        inverse36 = incidence.T @ (36*ident - 9*e @ e.T + 4)
        np.testing.assert_array_equal(incidence @ inverse36, 36*ident)
        rhs = -(design._PAIR[edges] @ (x//mq))
        x[internal] = mq[internal] * (inverse36 @ rhs) // 36
        self.assertTrue(np.any(x))
        self.assertFalse(np.any(design._NODE @ x))
        self.assertFalse(np.any(design._scaled(p, q)[1] @ x))

        four = (1, 2, 3, 4, 6, 8, 9)
        self.assertTrue(free._above(free._scaled_system((four, q)), Q(83, 10**8)))
        self.assertEqual(design.bounds(four, q), (Q(833710, 10**12), Q(833711, 10**12)))
        with self.assertRaises(ValueError):
            explore.ray_ceiling(pair, ratio, (4, 5, 6))
        with self.assertRaises(ValueError):
            explore.ray_ceiling(pair, 0, (5, 6))

    def test_strip_excludes_entire_product(self):
        # The second preparation may be arbitrary, including simplex faces.
        p = (9998, 9999, 10000, 10001, 10002, 10001, 39999)
        cell = ((probabilities(p), probabilities((1,)*7)), free._simplex(False))
        bound = explore.strip_ceiling(cell, (1, 0), 6)
        self.assertEqual(bound, Q(5, 4)*Q(4, 100000)**2)
        self.assertEqual(bound, explore.strip_ceiling(cell, (-9, 0), 6))
        normal = np.array([10**17, 0], dtype=np.int64)
        self.assertEqual(bound, explore.strip_ceiling(cell, normal, 6))
        with self.assertRaisesRegex(ValueError, 'exact rational'):
            explore.strip_ceiling(cell, (1., 0), 6)
        self.assertLess(bound, Q(499, 10**6)**2)
        self.assertLess(free.pair_interval((p, design.SPECTRUM))[1]**2, bound)

    def test_reject_bad_projection_and_input(self):
        row = probabilities((1, 1, 1, 1, 1, 1, 1))
        bad = probabilities((1, 90, 1, 1, 1, 1, 1))
        with self.assertRaisesRegex(ValueError, 'negative projection'):
            explore.strip_ceiling(((row,), (bad,)), (1, 1), 6)
        for normal, omitted in (((0, 0), 6), ((1, 1), 8)):
            with self.assertRaises(ValueError):
                explore.strip_ceiling(((row,), (bad,)), normal, omitted)
        with self.assertRaises(ValueError):
            explore.strip_ceiling(((row,), ()), (1, 0), 6)

    def test_exchange_and_fixed_triples(self):
        p = design.SPECTRUM
        for k, fixed, defect in [(0, 35, 14), (1, 15, 5), (2, 7, 2), (3, 3, 1)]:
            s = tuple(i ^ 1 if i < 2*k else i for i in range(7))
            triples = sum(set(t) == {s[i] for i in t} for t in design.TRIPLES)
            self.assertEqual(triples, fixed)
            self.assertEqual(explore.exchange_defect(s), defect)
            self.assertEqual(28 + triples - (7-2*k), 2*(14+defect))
            q = tuple(p[i] for i in s)
            cell = ((probabilities(p),), (probabilities(q),))
            self.assertEqual(explore.exchange_ceiling(cell, s), 0)
            self.assertFalse(free._above(free._scaled_system((p, q)), Q(0)))
            nearby = list(probabilities(q))
            nearby[0] += Q(1, 10**5)
            nearby[1] -= Q(1, 10**5)
            bound = explore.exchange_ceiling((cell[0], (cell[1][0], nearby)), s)
            self.assertEqual(bound, Q(5, 2*10**10))
        with self.assertRaises(ValueError):
            explore.exchange_defect((1, 2, 0, 3, 4, 5, 6))

    def test_ordering_quotient(self):
        ranks = list(explore.chambers())
        self.assertEqual(len(ranks), 2636)
        self.assertEqual(len({r for t in ranks for r in (t, tuple(np.argsort(t)))}),
                         factorial(7))

    def test_original_gain_and_derivatives(self):
        block = [(2, 0, 4, 1, 5, 6, 3)]
        pair = explore.starts(block)[0]
        raw = pair.ravel()
        gains, grad = explore._spectrum(raw)
        self.assertAlmostEqual(gains[0], design.gain(*pair), places=14)
        np.testing.assert_allclose(explore._modes(pair)[0, :4], gains, atol=1e-15)
        h = 1e-7
        for delta, expected in zip(h*np.eye(14), grad.T, strict=True):
            central = (explore._spectrum(raw+delta)[0]-explore._spectrum(raw-delta)[0])/(2*h)
            np.testing.assert_allclose(central, expected, atol=5e-9)

    def test_roundoff_cannot_establish_improvement(self):
        self.assertIsNone(explore._certify(free.RECIPE))
        with patch.object(free, '_above', return_value=True):
            with self.assertRaisesRegex(ValueError, 'cross-check'):
                explore._certify(design.PROPOSAL)
