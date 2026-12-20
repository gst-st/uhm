"""A dual obstruction to uniform residual certificates, not to two shots.

All coordinates refer to V ⊕ V, V = ker(pair incidence). The control
measure charges three points of a segment. Its weights only separate
the simultaneous inequalities. No observation or exposure is changed.
"""
from fractions import Fraction as Q
from itertools import product
from math import lcm

import numpy as np

import triple_coupled as coupled
import triple_family as fam
import triple_free_pair as free
import triple_pair_design as design
import triple_persistent as persistent
import triple_transversal as trans
from check_observed_noise import AXES, TRIPLES, require


# Proposed by maximizing the smallest generalized eigenvalue over one
# interior position and three weights. Neither optimality nor uniqueness
# of the separating measure is used in either certificate.
AT = Q(382079, 10**6)
WEIGHTS = (20251, 10**6, 16534)
LOW = Q(6813223, 10**10)
HIGH = Q(68133, 10**8)


def basis():
    vs = []
    for a,b,c in TRIPLES:
        if a >= 1 and b >= 3 and c >= 5:
            other = [i for i in AXES if i not in (a,b,c)]
            vs.append(persistent._alternating(TRIPLES, tuple(zip((a,b,c),other[:3]))))
    require(persistent._rank(fam._PAIR.tolist()) == 21 and
            persistent._rank(vs) == len(vs) == 14, 'incomplete basis')
    v = np.array(vs, dtype=object).T
    require(not np.any(fam._PAIR @ v), 'unbalanced basis')
    return v


def sample(pair, at):
    p,q = fam.endpoints(*pair)
    require(min(*p,*q) > 0 and type(at) is Q and 0 < at < 1, 'invalid segment')
    m = tuple((at.denominator-at.numerator)*x+at.numerator*y for x,y in zip(p,q))
    return p,m,q


def pencil(pair, at, weights):
    """Integer congruence of the numerator and denominator forms."""
    weights = fam._integer(weights)
    require(len(weights) == 3 and min(weights) > 0, 'invalid measure')
    rows = sample(pair,at)
    v = basis()
    x,y = [np.array(trans._mass(r),dtype=object)[:,None]*v
           for r in (rows[0],rows[-1])]
    diff = np.hstack((x,-y))
    norm = np.hstack((x,y))
    den = [[sum(r)*s for s in trans._mass(r)] for r in rows]
    scales = [lcm(*(d[i] for d in den for i,k in enumerate(col) if k)) for col in diff.T]
    diff *= np.array(scales,dtype=object)
    norm *= np.array(scales,dtype=object)
    num = 0
    for w,r,d in zip(weights,rows,den,strict=True):
        div = np.array(d,dtype=object)[:,None]
        require(not np.any(diff % div), 'inexact division')
        a = np.array([r[i]*r[j] for i,j in design.PAIRS],dtype=object)[:,None]
        y = a*(fam._PAIR @ (diff//div))
        num = num + w*(y.T@y)
    return num, sum(weights)*(norm.T@norm)


def obstruction(forms, target):
    require(type(target) is Q and target > 0, 'invalid threshold')
    a,b = forms
    return design._positive_definite(target.denominator**2*a - target.numerator**2*b)


def propose(pair, at, weights):
    """Propose a matching primal direction. The verifier recomputes all bounds."""
    p,m,q = sample(pair,at)
    rows = [design._normalize(r) for r in (p,m,q)]
    x,y = [(r@design._NODE)[:,None]*fam._V for r in (rows[0],rows[2])]
    u,t = np.linalg.qr(np.hstack((x,y)))
    z = np.linalg.solve(t,np.eye(len(t)))
    a = np.array([design.operator(r) for r in rows]) @ np.hstack((x,-y)) @ z
    _,vectors = np.linalg.eigh(np.average(a.transpose(0,2,1)@a, axis=0, weights=weights))
    d = vectors[:,0]
    h = tuple(int(round(x*2**44))*360 for x in u@d)
    modes = tuple(fam._integer(fam._PROJECT @ np.array(
        [int(round(x*2**44)) for x in row],dtype=object))
        for row in (z@d).reshape(2,14) @ fam._V.T)
    return h,(modes,)


def certify(stream=None):
    pair = free.RECIPE
    forms = pencil(pair,AT,WEIGHTS)
    require(obstruction(forms,LOW) and not obstruction(forms,HIGH), 'dual test failed')
    ends = tuple(tuple(Q(x,sum(row)) for x in row) for row in pair)
    h,modes = propose(pair,AT,WEIGHTS)
    n = coupled.verify((ends,),h,modes,HIGH,depth=16)
    require(n, 'uniform residual failed')
    if stream is not None:
        coupled._emit(stream,h,modes)
    return n


def paired(stream=None):
    """Full-dimensional controls, with separately perturbed actual shots."""
    for pair,den,goal in ((free.RECIPE,2000000,500),(fam.SECONDARY,50000,499)):
        eps = Q(1,den)
        cell = tuple(tuple(tuple((1-eps)*Q(x,sum(row))+eps*(i==j)
                                for j,x in enumerate(row)) for i in AXES) for row in pair)
        vertices = tuple(product(*cell))
        h,modes = coupled.propose(vertices,endpoints_only=True)
        n = coupled.verify_endpoints(vertices,h,modes,Q(goal,10**6))
        require(n == 1225, 'incomplete paired control')
        if stream is not None:
            coupled._emit(stream,h,modes)
        yield cell,n


if __name__ == '__main__':
    import sys
    require(sys.argv[1:] in ([],['--stream'],['--paired']), 'unexpected arguments')
    if sys.argv[1:] == ['--paired']:
        list(paired(sys.stdout))
    elif sys.argv[1:]:
        certify(sys.stdout)
    else:
        print('Uniform residual threshold:',LOW,HIGH,'panels:',certify())
