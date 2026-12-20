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
        self.assertEqual(pack.nested_rank(), Q(9,32))
        self.assertEqual(pack.rescaled(pack.nested_rank()), (36,8934))
        self.assertEqual(pack.weighted_mass(pack.nested_rank()), Q(1,20))
        self.assertEqual(pack.local_cover(pack.nested_rank()), (21,18439))
        self.assertEqual(pack.transfer_cover(), (792,34210,8113))
        self.assertEqual(pack.verify(free.RANK_SQ), Q(11,800)**2)
        self.assertLess(Q(11,800)**2, Q(7,500)**2)
        self.assertLess(Q(7,500)**2, Q(9,625)**2)
        self.assertLess(Q(9,625)**2, Q(9,40000))
        # Coarse intervals cannot certify this radius. Unresolved ≠ excluded.
        with self.assertRaisesRegex(ArithmeticError, 'unresolved'):
            pack.cover(48)
        with self.assertRaisesRegex(ValueError,'occupancy'):
            pack.cover(1200,1)
        with self.assertRaisesRegex(ArithmeticError,'floor'):
            pack.with_floor(Q(1))
        with self.assertRaisesRegex(ArithmeticError,'floor'):
            pack.rescaled(free.RANK_SQ)
        with self.assertRaisesRegex(ValueError,'budget'):
            pack.cover(cap=4799)
        with self.assertRaisesRegex(ArithmeticError, 'weighted'):
            pack.local_cover(free.RANK_SQ)
        with self.assertRaisesRegex(ValueError,'budget'):
            pack.cover(local=True)
        self.assertEqual(free.refine(0)[2], Q(11,800))

    def test_projected_dark_row_and_weighted_rank(self):
        for counts in ((1,1,1,1,1,1,1), (0,1,2,3,4,5,6), (1,2,3,4,5,6,80)):
            x,y,*h = probability(counts)
            s = x+y
            f = [x*y/(s+r) for r in h]
            row = [f[b[2]-2] if b[:2] == (0,1) else Q(0) for b in TRIPLES]
            loads = [sum(v for b,v in zip(TRIPLES,row) if k in b) for k in AXES]
            coeff = [v/10-sum(loads)/90 for v in loads]
            residual = [v-sum(coeff[k] for k in b) for b,v in zip(TRIPLES,row)]
            for k in AXES:
                self.assertEqual(sum(v for b,v in zip(TRIPLES,residual) if k in b),0)
            norm = sum(v*v for v in residual)
            self.assertEqual(norm,(9*sum(v*v for v in f)-sum(f)**2)/10)
            self.assertLessEqual(norm,2*(2*x*y/(3*s))**2)
            trace = Q(9,32)*(x*x+y*y) + Q(7,20)*norm
            self.assertLessEqual(trace,Q(7,25)**2*(x+2*y)**2)

    def test_local_gap_both_inverse_branches(self):
        n = 5700
        strict = False
        for counts in ((1,1,1,1,1,1,1), (0,2,3,4,5,6,7), (1,1,1,1,1,1,40),
                       (1,2,3,4,5,6,19), (1,2,3,4,5,6,20), (1,2,3,4,5,6,21)):
            p = probability(counts)
            self.assertGreater(p[0]+2*p[1],Q(1,20))
            masses = [24000*v for v in p]
            coords = [a*(1-a/(4*n)) for a in masses]
            hi = [-(-x//1) for x in coords]
            cost = [pack._mass(int(x),n) for x in coords]
            for i,j in PAIRS:
                a,b = masses[i],masses[j]
                others = sorted(masses[k] for k in AXES if k not in (i,j))
                c = a+b+sum(others[-2:])
                self.assertLess(c,4*n)
                self.assertGreaterEqual(coords[i]+2*coords[j],1168)
                gap = max(hi[i]-int(coords[j]),hi[j]-int(coords[i]))
                bound = pack._local_gap(i,j,cost,hi,n,24000,gap)
                self.assertLessEqual(abs(a-b)*(1-(a+b)/c),bound)
                self.assertLessEqual(bound,gap)
                strict |= bound < gap
        self.assertTrue(strict)

    def test_nested_row_coefficients_and_four_site_budget(self):
        # Evaluate the uncollapsed two-row coefficients, including ties,
        # directly on the original masses, independently of the order cuts.
        for counts in ((1,1,1,1,1,1,1), (0,2,3,3,4,5,6), (2,3,3,4,5,8,11),
                       (1,6,7,8,8,13,24), (0,1,1,1,1,1,70)):
            x,y,*h = probability(counts)
            t = x+y
            sigma = x*y/t**2
            def cost(i,d):
                a = [h[i]/(h[i]+v+d) for j,v in enumerate(h) if i != j]
                return sum(v*v for v in a)-sum(a)**2/10
            costs = []
            for i,r in enumerate(h):
                k = ((x*(r+2*y))**2+(y*(r+2*x))**2)/(t*(r+t))**2
                self.assertLessEqual(k,1-2*sigma)
                self.assertGreaterEqual(cost(i,0),cost(i,x))
                self.assertGreaterEqual(cost(i,x),cost(i,y))
                costs.append(k*(cost(i,x)+cost(i,y))/4)
            residual = sum((x*y/(r+t)/t)**2 for r in h)
            two = (sum(costs[:2])+residual)/2
            three = (sum(costs[:3])+residual)/4
            self.assertLessEqual((2*two+3*three)/5, Q(9,32))
            if t > Q(2,75):
                z = [v*Q(25,24) for v in probability(counts)]
                self.assertTrue(all(sum(a)<1 for a in combinations(z,4)))
                coords = [4800*v*(1-v) for v in z]
                self.assertTrue(all(a+b >= 129 for a,b in combinations(coords,2)))
                lo,hi = list(map(int,coords)),[1200]*7
                self.assertTrue(pack._budget(lo,hi,1200,range(7),5000))
                self.assertTrue(all(l <= v <= h for l,v,h in zip(lo,coords,hi)))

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


class TransferTests(TestCase):
    def test_axis_encloses_all_spectator_edges(self):
        n = 1200
        B = Q(358400,71)
        cap = -(-B//1)
        for row in [(1,1,1,1,1,1,1),(1,2,3,4,5,6,30),(0,1,1,1,2,3,28),
                    (1,2,2,3,8,13,18)]:
            p = probability(row)
            self.assertGreater(p[0]+2*p[1],Q(11,224))
            a = [v*B for v in p]
            warp = [v*(1-v/(4*n)) for v in a]
            lo,hi = [v//1 for v in warp],[-(-v//1) for v in warp]
            cost = [pack._mass(v,n) for v in lo]
            for i,j in PAIRS:
                m,M,(x,y) = pack._axis(i,j,lo,hi,cost,n,cap)
                spectators = [k for k in AXES if k not in (i,j)]
                s = [a[k]+a[l] for k,l in combinations(spectators,2)]
                t = a[i]+a[j]
                alpha = max(s)/(t+max(s))
                self.assertLessEqual(x,alpha*(a[i]-a[j]))
                self.assertLessEqual(alpha*(a[i]-a[j]),y)
                for v in s:
                    self.assertLessEqual(m,alpha*(t/2+v))
                    self.assertLessEqual(alpha*(t/2+v),M)

    def test_signed_transfer(self):
        # Same-sign contrasts can cancel. The reversed sign cannot
        # cancel here, even though both unsigned distances are identical.
        self.assertTrue(pack._witness(3,3,1,1,1,1,0))
        self.assertFalse(pack._witness(3,-3,1,1,1,1,0))
        self.assertFalse(pack._witness(3,3,1,2,1,2,0))
        with self.assertRaises(ValueError):
            pack.transfer_cover(n=10)
