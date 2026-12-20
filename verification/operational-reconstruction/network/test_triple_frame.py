"""Checks independent of the singular-vector ordering and trial proposal."""
import unittest
from fractions import Fraction as Q
from itertools import combinations_with_replacement
from unittest.mock import patch

import numpy as np
import triple_frame as frame
import triple_free_pair as free
import triple_hull as hull
import triple_pair_design as design
from test_triple_hull import energy, mix


class FrameTests(unittest.TestCase):
    def test_product_controls(self):
        values = list(frame.controls())
        self.assertEqual([d for d,_,_ in values],[1500,800])
        self.assertLess(values[0][1],Q(1,2000)**2)
        self.assertLess(values[0][2],Q(1,64))
        self.assertLess(values[1][1],Q(499,10**6)**2)
        self.assertLess(values[1][2],1)

    def test_affine_frame_on_redundant_vertices(self):
        p,q = hull.neighbourhood(free.RECIPE,2000)
        cell = ((p[0],p[1],mix(p[:2],[2,1])),q[:2])
        z = frame.propose(cell,2)
        np.testing.assert_array_equal(2*z[0]+z[1],3*z[2])
        np.testing.assert_array_equal(z[:,1]-z[:,0],np.stack([z[0,1]-z[0,0]]*3))
        self.assertFalse(np.any(design._N@z))
        cap,motion = frame.certificate(cell,z)
        self.assertLess(cap,Q(1,2000)**2)
        self.assertLess(motion,1)
        self.assertTrue(frame.exclude(cell,Q(1,2000)))
        # The cap is invariant under signed permutations of the whole frame.
        rotated = z[:,:,:,::-1]*[1,-1]
        self.assertEqual(frame.certificate(cell,rotated),(cap,motion))
        self.assertFalse(frame.exclude(cell,Q(1,10**9)))

    def test_motion_and_energy_of_interior_trial(self):
        cell = tuple(g[:2] for g in hull.neighbourhood(free.RECIPE,1800))
        z = frame.propose(cell,2)
        cap,motion = frame.certificate(cell,z)
        def point(weights):
            return sum(w*x for w,x in zip(weights,z.reshape(4,35,2),strict=True))
        a = [Q(2,9),Q(1,9),Q(4,9),Q(2,9)]
        b = [Q(0),Q(0),Q(1,3),Q(2,3)]
        x,y = point(a),point(b)
        tv = sum(abs(u-v) for u,v in zip(a,b,strict=True))/2
        for coeff in ([1,0],[0,1],[7,-13],[-13,-7]):
            h = (x-y)@coeff
            v = x@coeff
            self.assertLessEqual(h@h,motion*tv*tv*(v@v))
        p,q = (mix(side,w) for side,w in zip(cell,([1,2],[2,1]),strict=True))
        cost = sum(energy(p,col)+energy(q,col) for col in x.T)
        self.assertLessEqual(cost,2*cap*frame._inner(x,x))

    def test_zero_mass_and_boundary_transfer(self):
        # Vertex zero has no mass on 012, yet supplies the trial for that triple.
        rows = [(0,0,0,0,0,0,2),(1,1,0,0,0,0,0)]
        z = np.zeros((2,35,1),dtype=object)
        z[0,0,0] = -10**6
        edges = list(combinations_with_replacement(range(2),2))
        values = frame._energy(rows,z,edges)
        self.assertEqual(values,[0,500000**2,0])
        mid = energy(mix(rows,[1,1]),mix(z[:,:,0],[1,1]))
        self.assertGreater(mid,0)
        self.assertLessEqual(mid,values[1]/Q(8))

    def test_refuse_unsound_certificates(self):
        cell = tuple(g[:1] for g in hull.neighbourhood(free.RECIPE,3000))
        z = frame.propose(cell,2)
        with self.assertRaises(ValueError):
            frame.certificate(cell,z[:,:,:5])
        with self.assertRaises(ValueError):
            frame.certificate(cell,z+1)
        self.assertIsNone(frame.certificate(cell,z*0))
        self.assertIsNone(frame.certificate(cell,np.repeat(z[:,:,:,:1],2,axis=3)))
        with self.assertRaises(ValueError):
            frame.exclude(cell,0)
        with patch.object(frame,'propose',side_effect=np.linalg.LinAlgError):
            self.assertFalse(frame.exclude(cell,Q(1)))

    def test_tangent_does_not_require_simple_internal_modes(self):
        uniform = (Q(1,7),)*7
        cell = ((uniform,), (uniform,))
        # The 14 exact zero modes form one isolated cluster.
        z = frame.propose(cell,14)
        self.assertIsNotNone(z)
        cap,motion = frame.certificate(cell,z)
        self.assertLess(cap,Q(1,10**12)**2)
        self.assertEqual(motion,0)
