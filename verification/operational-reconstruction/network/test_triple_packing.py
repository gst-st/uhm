from fractions import Fraction as Q
from itertools import combinations, product
from unittest import TestCase

import triple_free_pair as free
import triple_packing as pack
import triple_transversal as cube
from check_observed_noise import AXES, PAIRS, TRIPLES


def blend(p,q,t):
    return tuple((1-t)*x+t*y for x,y in zip(p,q,strict=True))


def probability(row):
    return tuple(Q(x,sum(row)) for x in row)


class JointPackingTests(TestCase):
    def test_packing_obstruction(self):
        self.assertEqual(pack.cover(), (36,492))
        self.assertEqual(pack.with_floor(free.RANK_SQ), (36,4180))
        self.assertEqual(pack.verify(free.RANK_SQ), Q(9,40000))
        # Coarse intervals cannot certify this radius. Unresolved ≠ excluded.
        with self.assertRaisesRegex(ArithmeticError, 'unresolved'):
            pack.cover(48)
        with self.assertRaisesRegex(ValueError,'occupancy'):
            pack.cover(1200,1)
        with self.assertRaisesRegex(ArithmeticError,'floor'):
            pack.with_floor(Q(1))
        self.assertEqual(free.refine(0)[2], Q(3,200))

    def test_inverse_and_both_branches(self):
        n = 1200
        for x in range(n+1):
            r = pack._mass(x,n)
            self.assertTrue(0 <= r <= 2*n)
            self.assertLessEqual(r*(4*n-r),4*n*x)
            if r < 2*n:
                self.assertGreater((r+1)*(4*n-r-1),4*n*x)
        for row in ((81,2,3,4,5,2,3), (1,1,1,1,1,1,1), (0,0,0,1,2,4,0)):
            coords = [4*n*p*(1-p) for p in probability(row)]
            lo,hi = list(map(int,coords)),[n]*7
            self.assertTrue(pack._budget(lo,hi,n,range(7)))
            self.assertTrue(all(l <= x <= h for x,l,h in zip(coords,lo,hi)))

    def test_warp_uses_mixed_terms(self):
        # Both vertices give equal transformed coordinates at sites 0,1.
        # Their midpoint does not. The other five labels are distinct
        # in the second shot, which has a tie at just those two sites.
        p = probability((1,0,0,0,0,0,0))
        r = probability((1,1,2,3,4,5,6))
        cell = ((p,r),(r,))
        self.assertGreater(cube.warped_cap(cell),0)
        for t in (Q(0),Q(1,3),Q(1,2),Q(1)):
            a,b = blend(p,r,t),r
            actual = min(sum(((x[i]-x[j])*(1-x[i]-x[j]))**2 for x in (a,b))
                         for i,j in PAIRS)/64
            self.assertLessEqual(actual,cube.warped_cap(cell))


class AdaptiveTests(TestCase):
    def test_all_incidences_and_unscaled_responses(self):
        p,q = map(probability,free.RECIPE)
        t = Q(2,7)
        row = blend(p,q,t)
        P,Qm,R = map(cube._mass,(p,q,row))
        for omitted,matching,edges in cube.CUBES:
            signs = {tuple(sorted(b)): (-1)**sum(x == pair[1] for x,pair in zip(b,matching))
                     for b in product(*matching)}
            v = [signs.get(b,0) for b in TRIPLES]
            z = [s*(x+y) for s,x,y in zip(v,P,Qm)]
            self.assertEqual(sum(s*s for s in v),8)
            self.assertEqual(sum(s*x for s,x in zip(v,z)),4*(2-p[omitted]-q[omitted]))
            for k in AXES:
                self.assertEqual(sum(x for x,b in zip(z,TRIPLES) if k in b),0)
            active = set()
            energy = Q(0)
            for i,j in PAIRS:
                ids = [k for k,b in enumerate(TRIPLES) if i in b and j in b and v[k]]
                if not ids:
                    continue
                a,b = ids
                self.assertEqual(v[a],-v[b])
                active.add(tuple(sorted(ids)))
                raw = row[i]*row[j]*sum(z[k]/R[k] for k in ids)
                det = P[a]*Qm[b]-P[b]*Qm[a]
                self.assertEqual(raw*R[a]*R[b],v[a]*row[i]*row[j]*(2*t-1)*det)
                energy += raw**2
            self.assertEqual(active,{tuple(sorted(e)) for e in edges})
            self.assertLessEqual(16*energy,cube._minor_sum(P,Qm,edges))
            self.assertLessEqual(energy,cube.bound(((p,),(q,)),matching)*sum(x*x for x in z))

    def test_chords_and_positive_control(self):
        threshold = Q(499,10**6)
        self.assertTrue(free._above(free._scaled_system(free.RECIPE),threshold))
        self.assertLess(cube.tube(Q(141,100000)),threshold**2)
        for a in (28,34,52):
            cell = cube.parabola(a,Q(1,400))
            self.assertEqual(tuple(map(len,cell)),(6,6))
            matching = cube.certify(cell,threshold)
            self.assertLess(cube.bound(cell,matching),threshold**2)
            self.assertEqual(cube.bound(cube.parabola(a,Q(0)),matching),0)
            self.assertGreater(cube.warped_cap(cell),threshold**2)
            self.assertGreater(free._cell_ceiling(cell),threshold**2)
        for cell in (cube.parabola(322,Q(0)), tuple((probability(r),) for r in free.RECIPE),
                     (free._simplex(True), free._simplex(False))):
            self.assertIsNone(cube.certify(cell,threshold))
        with self.assertRaises(ValueError):
            cube.certify(((),()),threshold)
        atom = (probability((1,0,0,0,0,0,0)),)
        self.assertIsNone(cube.bound((atom,atom),cube.CUBES[0][1]))
