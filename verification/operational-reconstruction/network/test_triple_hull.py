"""Independent checks of the signed hull, including singular faces."""
import unittest
from fractions import Fraction as Q
from unittest.mock import patch

import numpy as np
from check_observed_noise import PAIRS, TRIPLES
import triple_coupled as coupled
import triple_family as family
import triple_free_pair as free
import triple_hull as hull


def energy(p, z):
    out = []
    for a, b in PAIRS:
        value = Q(0)
        for t, digit in zip(TRIPLES, z, strict=True):
            mass = sum(p[j] for j in t)
            if a in t and b in t and mass:
                value += p[a]*p[b]*digit/mass
        out.append(value*value)
    return sum(out)


def mix(rows, weights):
    return tuple(sum(i*j for i,j in zip(col,weights,strict=True))/Q(sum(weights))
                 for col in zip(*rows,strict=True))


class JointSecants(unittest.TestCase):
    def test_mixtures(self):
        rows = [(42,0,0,0,0,0,0), (0,0,0,0,21,21,0),
                (1,2,3,4,5,6,21), (0,10,0,11,0,12,9), (6,)*7,
                (0,0,42,0,0,0,0), (14,0,14,0,14,0,0)]
        z = [tuple(10**7*((17*i+19*j)%29-14) for j in range(35)) for i in range(7)]
        for n in range(1,8):
            caps = hull._bounds(rows[:n],z[:n])
            for w in ([1]*n, list(range(n)), [3,0,5,11,0,9,31][:n]):
                if sum(w):
                    bound, = mix([(c,) for c in caps],w)
                    self.assertLessEqual(energy(mix(rows[:n],w),mix(z[:n],w)),bound)

    def test_vanishing_mass_still_carries_a_trial(self):
        rows = [(0,0,0,0,0,0,2),(1,1,0,0,0,0,0)]
        z = [(10**6,)+(0,)*34,(0,)*35]
        self.assertEqual([energy(tuple(map(Q,p)),v) for p,v in zip(rows,z)],[0,0])
        mid = energy(mix(rows,[1,1]),mix(z,[1,1]))
        self.assertGreater(mid,0)
        self.assertLessEqual(mid,sum(hull._bounds(rows,z))/2)

    def test_full_products(self):
        self.assertEqual([d for d,_ in hull.controls()],[7500,300,50])
        tau = Q(499,10**6)
        leader = hull.neighbourhood(free.RECIPE,7500)
        self.assertFalse(hull.exclude(leader,tau))
        self.assertTrue(hull.exclude(leader,Q(1,2000)))
        self.assertTrue(hull.exclude(hull.neighbourhood(family.SECONDARY,300),tau))
        boundary = hull.neighbourhood(((0,0,0,1,2,3,4),(4,3,2,1,0,0,0)),50)
        self.assertFalse(coupled.exclude(boundary,tau))
        self.assertTrue(hull.exclude(boundary,tau))

    def test_reject_invalid_and_indeterminate(self):
        cell = tuple(side[:1] for side in hull.neighbourhood(free.RECIPE,7500))
        zero = (0,)*35
        with self.assertRaises(ValueError):
            hull.ceiling(cell,zero,())
        with self.assertRaises(ValueError):
            hull.ceiling(cell,zero,(((1,)*35,),))
        self.assertIsNone(hull.ceiling(cell,zero,((zero,),)))
        with self.assertRaises(ValueError):
            hull.exclude(cell,Q(-1))
        with patch.object(hull,'propose',side_effect=np.linalg.LinAlgError):
            self.assertFalse(hull.exclude(cell,Q(1)))
