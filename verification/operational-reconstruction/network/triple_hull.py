"""Joint secant enclosure on arbitrary products of two closed polytopes.

One balanced field moves with both preparations. The secant defect has
a signed expansion by vertex pairs, even when triple masses disappear.
Only proposed fields use floating point. No measured data enter.
"""
from fractions import Fraction as Q
from itertools import combinations, product
from operator import index

import numpy as np

from check_observed_noise import require
import triple_chord as chord
import triple_pair_design as design
import triple_transversal as trans


def propose(cell, *, screen=None):
    """Choose a common tangent and fit all corners in ker N."""
    scale,groups = trans._counts(cell)
    basis = design.kernel()
    def ops(group):
        xs = np.array(group,dtype=float) / scale
        mass = xs @ design._NODE
        # At zero mass both edge populations vanish.
        a = (xs[:,design._I]*xs[:,design._J])[:,:,None]
        return a * (design._PAIR/np.where(mass[:,None,:]>0,mass[:,None,:],1)) @ basis
    a,b = map(ops,groups)
    x,y = (ops([np.mean(rows,axis=0)])[0] for rows in groups)
    h = np.linalg.svd(np.vstack((x,y)),full_matrices=False)[2][-1]
    g = (a.transpose(0,2,1)@a)[:,None]+(b.transpose(0,2,1)@b)[None,:]
    z = np.linalg.solve(g + np.eye(len(h))*np.finfo(float).eps,h)
    z = z/(z@h)[...,None]
    if screen is not None:
        # Reject weak proposals cheaply. A failed floating point screen
        # leaves the entire region live, never an exclusion.
        centre = z.mean(axis=(0,1))
        a0,b0 = x@centre,y@centre
        if a0@a0+b0@b0 >= 2*float(screen)**2:
            return None

    def exact(v):
        vec = np.array([round(float(x)*2**49) for x in basis@v],dtype=object)
        return tuple(design._C @ vec)
    return exact(h),tuple(tuple(map(exact,row)) for row in z)


def _bounds(rows,field):
    """Energy caps in count units. Accumulate signed defects before squaring."""
    n = len(rows)
    pairs = list(combinations(range(n),2))
    masses = [trans._mass(r) for r in rows]
    bounds = [[0]*(1+len(pairs)) for _ in rows]
    den = 2*n
    for a,b,blocks in chord._ROWS:
        base = [0]*n
        lo = [0]*(1+len(pairs))
        hi = lo.copy()
        for t in blocks:
            m = [r[t] for r in masses]
            z = [r[t] for r in field]
            active = [j for j in range(n) if m[j]]
            if not active:
                continue
            u = [r[a]*r[b] for r in rows]
            for j in active:
                base[j] += u[j]*z[j]//m[j]
            low = high = active[0]
            for i in active[1:]:
                if z[i]*m[low] < z[low]*m[i]:
                    low = i
                if z[i]*m[high] > z[high]*m[i]:
                    high = i
            for k,(i,j) in enumerate(pairs,1):
                if m[i] and m[j]:
                    d = m[i]*m[j]
                    b0 = (u[i]*m[j]-u[j]*m[i])*(z[j]-z[i])
                    c = (rows[i][a]*rows[j][b]+rows[i][b]*rows[j][a])*d \
                        - m[i]**2*u[j]-m[j]**2*u[i]
                    l,r = (low,high) if c>=0 else (high,low)
                    lo[k] += (b0*m[l]+c*z[l])//(d*m[l])
                    hi[k] -= (-b0*m[r]-c*z[r])//(d*m[r])
                elif m[i] or m[j]:
                    s,t0 = (i,j) if m[i] else (j,i)
                    c = m[s]**2*z[t0]
                    value = -4*u[s]*z[s]
                    lo[k] += (value+min(0,c))//(4*m[s])
                    hi[k] -= (-value-max(0,c))//(4*m[s])
        for i,values in enumerate(bounds):
            x = den*base[i]
            y = den*(base[i]+len(blocks))
            for k in range(len(values)):
                values[k] += max(-x-(n-1)*lo[k],y+(n-1)*hi[k])**2
    return tuple(Q(max(row),den**2) for row in bounds)


def ceiling(cell,h,field):
    """Return a certified upper bound on squared two-shot gain, or None."""
    scale,(ps,qs) = trans._counts(cell)
    h = tuple(map(index,h))
    require(len(h)==35 and len(field)==len(ps) and all(len(line)==len(qs) for line in field),
            'wrong support or field shape')
    field = tuple(tuple(tuple(map(index,z)) for z in line) for line in field)
    require(all(len(z)==35 for line in field for z in line) and
            not np.any(np.array(field,dtype=object) @ design._N.T), 'unbalanced trial')
    tangent = [[sum(k*(2*i-k) for k,i in zip(h,z)) for z in zs] for zs in field]
    if min(map(min,tangent))<=0:
        return None
    left = [_bounds(ps,col) for col in zip(*field)]
    right = [_bounds(qs,row) for row in field]
    return max((left[j][i]+right[i][j])/(2*scale**2*tangent[i][j])
               for i,j in product(range(len(ps)),range(len(qs))))


def exclude(cell,target):
    """Discard a cell only after a strict exact comparison."""
    require(type(target) is Q and target>0,'expected positive rational threshold')
    try:
        with np.errstate(divide='raise',over='raise',invalid='raise'):
            trial = propose(cell,screen=target)
    except (np.linalg.LinAlgError,FloatingPointError,OverflowError):
        return False
    if trial is None:
        return False
    cap = ceiling(cell,*trial)
    return cap is not None and cap < target**2


def neighbourhood(pair,den):
    eps = Q(1,index(den))
    require(0 < eps <= 1,'invalid admixture')
    return tuple(tuple(tuple((1-eps)*Q(x,sum(row))+eps*(i==j)
                             for j,x in enumerate(row)) for i in range(7)) for row in pair)


def controls(stream=None):
    import triple_family as family
    import triple_free_pair as free
    boundary = ((0,0,0,1,2,3,4),(4,3,2,1,0,0,0))
    for pair,den,goal in ((free.RECIPE,7500,500),(family.SECONDARY,300,499),
                          (boundary,50,499)):
        cell = neighbourhood(pair,den)
        h,field = propose(cell)
        bound = ceiling(cell,h,field)
        require(bound is not None and bound < Q(goal,10**6)**2,'incomplete hull')
        if stream is not None:
            print(*h,file=stream)
            for row in field:
                for v in row:
                    print(*v,file=stream)
        yield den,bound


if __name__ == '__main__':
    import sys
    require(sys.argv[1:] in ([],['--stream']),'expected --stream or no arguments')
    for den,bound in controls(sys.stdout if sys.argv[1:] else None):
        if not sys.argv[1:]:
            print('Admixture denominator:',den,'upper bound squared:',bound)
