"""Independent checks for interactions between weak trial modes."""
from fractions import Fraction as Q
from itertools import combinations, product
from unittest import TestCase
from unittest.mock import patch

import numpy as np

import triple_chord as chord
import triple_coupled as coupled
import triple_free_pair as free
import triple_pair_design as design
import triple_pair_explore as explore
import triple_persistent as persistent
import triple_residual as residual
import triple_transversal as cube


def row(xs):
    return tuple(Q(x,sum(xs)) for x in xs)


class CoupledTests(TestCase):
    def test_actual_pairs_break_uniform_barrier(self):
        cells = list(residual.paired())
        self.assertEqual([n for _,n in cells],[1225,1225])
        for (cell,_),goal in zip(cells,(500,499),strict=True):
            target = Q(goal,10**6)
            self.assertLess(target,residual.LOW)
            with patch.object(coupled,'verify',side_effect=AssertionError('wrong scope')):
                self.assertTrue(coupled.exclude(cell,target))
            vertices = tuple(product(*cell))
            h,modes = coupled.propose(vertices,endpoints_only=True)
            self.assertFalse(coupled.verify(vertices,h,modes,target))

    def test_uniform_residual_obstruction(self):
        self.assertGreater(residual.certify(),0)
        # No strictly positive separator at this level without an
        # interior setting. Move that setting close to an endpoint.
        near = residual.pencil(free.RECIPE,Q(1,10**6),residual.WEIGHTS)
        self.assertFalse(residual.obstruction(near,residual.LOW))
        with self.assertRaisesRegex(ValueError,'invalid measure'):
            residual.pencil(free.RECIPE,residual.AT,(1,-1,1))

    def test_residual_forms_on_exact_combination(self):
        # Reconstruct with fractions, without using column denominators.
        weights = (2,3,5)
        pair = ((1,2,3,4,5,6,7),(2,1,3,1,4,1,2))
        rows = residual.sample(pair,Q(1,2))
        a,b = residual.pencil(pair,Q(1,2),weights)
        v = residual.basis()
        x,y = [np.array(cube._mass(r),dtype=object)[:,None]*v for r in rows[::2]]
        d = np.arange(1,29,dtype=object)
        from math import isqrt
        for i in range(28):
            # infer the column scale only from its measured norm
            col = (x if i < 14 else y)[:,i%14]
            d[i] *= isqrt(b[i,i]//(sum(weights)*(col@col)))
        u,w = x@d[:14],y@d[14:]
        num = 0
        for r,weight in zip(rows,weights,strict=True):
            counts = np.array(row(r),dtype=object)
            masses = counts @ design._NODE
            image = counts[design._I]*counts[design._J]*(design._PAIR@((u-w)/masses))
            num += weight*(image@image)
        unit = np.arange(1,29,dtype=object)
        self.assertEqual(unit@a@unit,num)
        self.assertEqual(unit@b@unit,sum(weights)*((u+w)@(u+w)))

    def test_midpoint_of_two_exactly_singular_interiors(self):
        def split(p):
            a,b,c,d = next((i,j,k,l) for i,j in combinations(range(7),2)
                            for k,l in combinations(range(7),2) if len({i,j,k,l})==4
                            and all(2*max(q[i]+q[j],q[k]+q[l]) < 1 for q in centre))
            t = min(p)
            A,B = p[a]+p[b],p[c]+p[d]
            r = [z*(1-2*B)/(1-A-B) for z in p]
            r[a]=r[b]=t
            r[c],r[d]=2*p[c]-t,2*p[d]-t
            s = tuple(2*y-z for y,z in zip(p,r))
            self.assertEqual(r[a],r[b])
            self.assertEqual(s[c],s[d])
            self.assertTrue(min(*r,*s)>0 and sum(r)==sum(s)==1)
            return tuple(r),s
        centre = tuple(map(row,free.RECIPE))
        for pair in zip(*map(split,centre)):
            self.assertFalse(free._above(free._scaled_system(chord._counts(pair)),Q(0)))
        self.assertTrue(free._above(free._scaled_system(free.RECIPE),Q(499,10**6)))
        self.assertFalse(coupled.exclude(tuple((p,) for p in centre),Q(499,10**6)))

    def test_diagonals_cannot_replace_mixed_pairs(self):
        # Two different collision patterns. The same reference h and
        # the same transfer radius work for both diagonal residuals.
        def lift(p):
            a,b=(p[0]-p[1])/2,(p[3]-p[4])/2
            delta=(a,-a,0,-b,b,0,0)
            return tuple(tuple(x+s*y for x,y in zip(p,delta)) for s in (-1,1))
        points=tuple(zip(*map(lift,map(row,free.RECIPE))))
        h,modes = coupled.propose(points)
        threshold=Q(499,10**6)
        for p,m in zip(points,modes):
            self.assertFalse(free._above(free._scaled_system(chord._counts(p)),Q(0)))
            self.assertTrue(coupled.verify((p,),h,(m,),threshold))
            # Bound this diagonal simultaneously for ALL probability
            # settings by ||A||_F² <= 105/16 < 9. Each of its 105
            # possible coefficients is at most 1/4 by AM-GM.
            a,b=map(cube._mass,p)
            x=[2*i*j for i,j in zip(a,m[0])]
            y=[2*i*j for i,j in zip(b,m[1])]
            tangent=sum(2*k*(2*(i+j)-2*k) for k,i,j in zip(h,x,y))
            self.assertLess(9*sum((i-j)**2 for i,j in zip(x,y)),threshold**2*tangent)
        self.assertFalse(coupled.verify(points,h,modes,threshold))

    def test_complete_mode_field_and_controls(self):
        for a in (28,34,52,322):
            endpoints=cube.parabola(a,Q(1,125))
            pts=tuple(product(*endpoints))
            h,m=coupled.propose(pts)
            self.assertEqual(persistent._rank([u+v for u,v in m]),28)
            self.assertEqual(coupled.verify(pts,h,m,Q(499,10**6),depth=0),666)
            self.assertFalse(coupled.verify(pts,h,(m[0],)*len(pts),Q(499,10**6)))
        self.assertTrue(coupled.exclude(endpoints,Q(499,10**6)))
        with self.assertRaisesRegex(ValueError,'mode count'):
            coupled.verify(pts,h,m[:-1],Q(1))
        v,w=m[0]
        with self.assertRaisesRegex(ValueError,'pair kernel'):
            coupled.verify(pts,h,(((v[0]+1,)+v[1:],w),)+m[1:],Q(1))
        with patch.object(coupled,'propose',side_effect=np.linalg.LinAlgError):
            self.assertFalse(coupled.exclude(endpoints,Q(1)))
        self.assertFalse(coupled.exclude((free._simplex(True),free._simplex(False)),Q(1)))

    def test_quadratic_plane_fan(self):
        # Derive the vertices independently by all possible root pairs.
        roots=set()
        for i,j in combinations(range(7),2):
            p=tuple((k-i)*(k-j) for k in range(7))
            if min(p)>=0 or max(p)<=0:
                roots.add(row(p))
        self.assertEqual(set(coupled.polygon()),roots)
        self.assertEqual(len(roots),7)
        self.assertEqual(len(list(coupled.sectors())),7)
        with self.assertRaisesRegex(ValueError,'unresolved'):
            coupled.fan(limit=1)
        result=coupled.fan()
        self.assertEqual(result['target'],Q(45,100000))
        self.assertEqual(result['visited']+7,2*result['closed'])
        self.assertGreaterEqual(result['panels'],10*result['closed'])

    def test_four_site_scale_on_interior_and_vertices(self):
        p,q=map(row,free.RECIPE)
        cell=((p,q),(coupled.ANCHOR,q))
        cap=cube.warped_cap(cell,local_budget=True)
        for t in (Q(0),Q(1,7),Q(1,2),Q(1)):
            a,b=(tuple(x*t+y*(1-t) for x,y in zip(*part)) for part in cell)
            tests=[]
            for i,j in combinations(range(7),2):
                height=max(sum(x[k] for k in (i,j,u,v)) for u,v in combinations(
                    set(range(7))-{i,j},2) for part in cell for x in part)
                tests.append(sum(((x[i]-x[j])*(1-(x[i]+x[j])/height))**2
                                 for x in (a,b))/64)
            self.assertLessEqual(min(tests),cap)
            self.assertLessEqual(free.pair_interval(chord._counts((a,b)),10**8)[1]**2,cap)
        point=((p,),(q,))
        self.assertLess(cube.warped_cap(point,local_budget=True),cube.warped_cap(point))

    def test_spectral_moment_gradient_and_order(self):
        order=np.array((np.arange(7),[1,3,0,6,4,2,5]))
        x=np.random.default_rng(7).normal(size=14)
        gaps=explore._ordered_gaps(x)
        self.assertTrue(np.all(gaps>0))
        p=np.take_along_axis(np.cumsum(gaps,axis=1),order,axis=1)
        p/=p.sum(axis=1,keepdims=True)
        true=design.gain(*p)
        for power in (1,16,512):
            obj=lambda v: explore.moment_objective(v,order,power)
            value,grad=obj(x)
            self.assertLessEqual(np.exp(-value),true+1e-13)
            self.assertLessEqual(true,28**(1/(2*power))*np.exp(-value)+1e-13)
            eps=1e-5
            numeric=[(obj(x+u)[0]-obj(x-u)[0])/(2*eps) for u in eps*np.eye(14)]
            np.testing.assert_allclose(grad,numeric,atol=2e-6,rtol=2e-6)
        self.assertEqual(explore.moment_search(1)['attempts'],1)
