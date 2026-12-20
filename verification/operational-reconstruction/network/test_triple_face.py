"""Check ray extrapolation in the original response coordinates over Q."""
import unittest
from fractions import Fraction as Q

from itertools import combinations, product

import numpy as np

import triple_face as face
import triple_pair_design as design
from check_observed_noise import AXES, PAIRS, TRIPLES


def cleared(i, u, v, w, c, t):
    """Linear functional on all corner coefficients, before node balance."""
    counts = [int(k == i) + t * (0 if k == i else c if k == w else 1)
              for k in AXES]
    size = sum(counts)
    p = [Q(x, size) for x in counts]
    scale = Q(12 * (1 + 2*t) * size**2, t)
    return {(k, b): scale * p[u] * p[v] * p[k] / sum(p[a] for a in b)
            for b in TRIPLES if u in b and v in b for k in AXES}


class PureFaceTests(unittest.TestCase):
    def test_each_anchor_edge_and_third_site(self):
        # z(p) = sum_k p[k] Z[k]. Test the identity on every basis
        # coefficient of Z, including the nuisance triples on this row.
        for i in AXES:
            for u, v in PAIRS:
                for w in AXES:
                    if len({i, u, v, w}) != 4:
                        continue
                    samples = [cleared(i, u, v, w, c, t)
                               for c in (1, 2) for t in (1, 2, 3)]
                    weights = (3, -3, 1, -3, 3, -1)
                    coeff = {key: sum(a * s[key] for a, s in
                                      zip(weights, samples, strict=True))
                             for key in samples[0]}
                    self.assertEqual({key: x for key, x in coeff.items() if x},
                                     {(i, tuple(sorted((u, v, w)))): 1})

    def test_balance_and_opposite_edges(self):
        for b in TRIPLES:
            for k in b:
                other = [t for t in TRIPLES if k in t and t != b]
                self.assertEqual(len(other), 14)
                opposite = set(b) - {k}
                self.assertFalse(any(opposite <= set(t) for t in other))


class TraceBarrierTests(unittest.TestCase):
    def test_ordered_chamber(self):
        denominator, pivot = face.ordered()
        self.assertEqual(denominator % 21, 0)
        self.assertGreater(pivot, 0)

    def test_form_against_direct_responses_and_pivots(self):
        matrix = face.form()
        # Use the original row formula at all 441 points. Lifting a
        # non-balanced field also exercises the diagonal node penalty.
        z = np.array([(s*s % 101) - 50 for s in range(len(face.COORDS))],
                     dtype=object).reshape(7, 7, 35)
        indicator = [np.array([int(i in s) for i in AXES], dtype=object)
                     for s in combinations(AXES, 5)]
        edges = [[k for k, b in enumerate(TRIPLES) if i in b and j in b]
                 for i, j in PAIRS]

        def energy(p, y):
            masses = p @ design._NODE
            return sum(sum(Q(y[b], 5*masses[b]) for b in blocks)**2
                       for (i, j), blocks in zip(PAIRS, edges, strict=True)
                       if p[i] and p[j])

        for trial in (z, z @ design._C):
            cost = 10**10 * np.sum((trial @ design._NODE.T)**2)
            for s, t in product(indicator, repeat=2):
                y = (s @ trial.reshape(7, -1)).reshape(7, 35)
                y = t @ y
                cost += 1800 * (5000*(energy(s, y) + energy(t, y)) - y @ y)
            self.assertEqual(cost, trial.ravel() @ matrix @ trial.ravel())
        for split, count in ((2, 299), (4, 202)):
            groups = face.orbits(split)
            self.assertEqual(len(groups), count)
            self.assertGreater(face.positive(face.compress(matrix, groups)), 0)

    def test_nonpositive_and_asymmetric_complements_rejected(self):
        for a in ([[1, 1], [1, 1]], [[1, -2], [-2, 3]], [[1, 0], [2, 3]]):
            with self.assertRaises(ValueError):
                face.positive(np.array(a, dtype=object))
        self.assertGreater(face.positive(np.array([[3, -1], [-1, 2]], dtype=object)), 0)
