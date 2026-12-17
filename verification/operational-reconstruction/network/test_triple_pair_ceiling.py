import unittest
from fractions import Fraction as Q

import triple_free_pair as free
import triple_pair_ceiling as box


class TestCover(unittest.TestCase):
    def test_full_domain(self):
        spread = free.refined_ceiling()
        self.assertEqual(spread, Q(64543, 175000000))
        self.assertLess(spread, free.global_ceiling())
        self.assertLess(free.RANK_SQ / box.CUT**2, spread)
        self.assertLess(spread, Q(19205, 10**6)**2)
        top, leaves = box.rank_cover()
        self.assertGreater(leaves, 0)
        self.assertTrue(0 < top < spread)

    def test_invalid_witnesses(self):
        with self.assertRaises(ValueError):
            free.refined_ceiling(multiplier=(0,)*28)
        with self.assertRaises(ValueError):
            free.refined_ceiling(forms=(((0,)*10,)*3,)*4)

    def test_trace_is_outward_on_closed_cells(self):
        u = box.U
        alpha = (u//2, u)
        bands = tuple((i*u, (i+1)*u) for i in range(2, 7))
        for x in (Q(1, 2), Q(2, 3), Q(1)):
            y = 1-x
            for d in (Q(0), Q(1, 3), Q(1)):
                h = [Q(lo, u)+d for lo, _ in bands]
                def cost(i, z):
                    row = [h[i]/(h[i]+a+z) for j, a in enumerate(h) if j != i]
                    return sum(a*a for a in row)-sum(row)**2/10
                rows = [((x*(w+2*y))**2+(y*(w+2*x))**2)/(w+1)**2
                        * (cost(i, x)+cost(i, y)) for i, w in enumerate(h)]
                bound = min((sum(sorted(rows)[:k])/4+Q(81, 1440))
                            / (2*(k-1)*(1+sum(h))**2) for k in range(2, 6))
                self.assertLessEqual(bound, box._rate(bands, alpha))
