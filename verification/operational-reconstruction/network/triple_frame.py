"""Transfer a whole response subspace on a product of preparation hulls.

Only the proposal uses singular vectors. The certificate consumes integer
balanced frames and rational vertices, even on faces where a mass is zero.
It proves a bound for the original gain, not a claim about a numerical SVD.
"""
from fractions import Fraction as Q
from itertools import combinations_with_replacement, product
from operator import index

import numpy as np

from check_observed_noise import require
import triple_chord as chord
import triple_pair_design as design
import triple_transversal as trans


def _jets(rows):
    """Centre response and derivatives in each population coordinate."""
    p = rows.mean(axis=0)
    d = np.eye(7)
    i,j = design._I,design._J
    m = p @ design._NODE
    # If a centre mass vanishes, it vanishes over the whole hull.
    mask = design._PAIR / np.where(m>0,m,1) * (m>0)
    base = (p[i]*p[j])[:,None]*mask
    delta = ((d[:,i]*p[j]+p[i]*d[:,j])[:,:,None] * mask
             - base*(d@design._NODE)[:,None,:]/np.where(m>0,m,1))
    return base,delta


def _metric(grad):
    """Minimize the first variation of normalized trace on symmetric weights.

    Orthogonal projection onto trace one, then least squares in its tangent
    space. When the unconstrained minimizer lies outside the positive
    cone, stop halfway to its boundary along the descent segment.
    """
    d = grad.shape[-1]
    ident = np.eye(d).ravel()
    zero = np.eye(d*d)-np.outer(ident,ident)/d
    g = grad.reshape((-1,d*d))
    a = np.linalg.lstsq(g@zero,-g@ident/d,rcond=None)[0]
    w = (ident/d + zero@a).reshape((d,d))
    w = (w+w.T)/2
    smallest = np.linalg.eigvalsh(w)[0]
    if smallest <= 0:
        uniform = np.eye(d)/d
        w = uniform+(w-uniform)/(2*(1-d*smallest))
    # Make the support Gram diagonal at the anchor. Its diagonal
    # dominance must not depend on an arbitrary triangular gauge.
    values,vectors = np.linalg.eigh(w)
    return vectors*np.sqrt(values)


def propose(cell, rank=None, *, screen=None):
    """Affine chart of the weak cluster, using only the external gap.

    At a split doublet the threshold may pass between two weak modes.
    Enlarge the cluster while its normalized trace at the centre passes.
    Exhausting this proposal sequence never certifies a region.
    """
    scale,groups = trans._counts(cell)
    (a,da),(b,db) = (_jets(np.asarray(g,float)/scale) for g in groups)
    m = np.vstack((a,b))
    basis = design.kernel()
    _,s,v = np.linalg.svd(m@basis,full_matrices=False)
    if screen is not None and s[-1]**2 >= 2*float(screen)**2:
        return None
    if rank is not None:
        require(1 <= index(rank) <= 28,'invalid cluster dimension')
        try:
            return _chart(groups,scale,a,b,da,db,basis,s,v,index(rank),screen)
        except _AboveLevel:
            return None
    require(screen is not None,'need an energy level or a cluster dimension')
    count = int(np.sum(s**2 < 2*float(screen)**2))
    for d in range(count,29):
        if d<28 and s[-d-1]<=s[-d]:
            continue
        try:
            chart = _chart(groups,scale,a,b,da,db,basis,s,v,d,screen)
        except _AboveLevel:
            break
        if chart is not None:
            return chart
    return None


class _AboveLevel(Exception):
    """Stop growing the proposal once its centre cost is too high."""


def _chart(groups,scale,a,b,da,db,basis,s,v,rank,screen):
    gap = s[:-rank,None]**2-s[None,-rank:]**2
    if np.any(gap<=0):
        return None
    x,y = (basis@v[-rank:].T, basis@v[:-rank].T)
    def slope(op,delta):
        cross = op.T@delta
        dg = cross+cross.transpose(0,2,1)
        return -y@((y.T@dg@x)/gap), x.T@dg@x

    u,g = slope(a,da)
    v,h = slope(b,db)
    # Centre responses and derivative tensors transform together.
    def centre(t):
        return t-t.mean(axis=0)
    w = _metric(np.concatenate((centre(g),centre(h))))
    def increments(group,derivative):
        return np.einsum('ij,jkl->ikl',centre(np.asarray(group,float)/scale),derivative)
    if screen is not None:
        if np.sum((s[-rank:,None]*w)**2) >= 2*float(screen)**2*np.sum(w*w):
            raise _AboveLevel
        z = (x+increments(groups[0],u)[:,None]+increments(groups[1],v)[None,:])@w
        def measured(group):
            p = np.asarray(group,float)/scale
            den = p@design._NODE
            return (p[:,design._I]*p[:,design._J])[:,:,None]*(
                design._PAIR/np.where(den[:,None,:]>0,den[:,None,:],1))
        def sq(t):
            return np.sum(t*t,axis=(-2,-1))
        l,r = map(measured,groups)
        if np.any(sq(l[:,None]@z)+sq(r[None,:]@z)>=2*float(screen)**2*sq(z)):
            return None

    # Round the affine coefficients once, never the individual corners.
    def project(t):
        return design._C @ np.frompyfunc(lambda a: round(float(a)*2**52),1,1)(t@w)
    # A single affine map even when vertices have several representations.
    # Both axis means are exact and cancelling, including on redundant hulls.
    n,m = map(len,groups)
    def axis(group,derivative):
        p = np.asarray(group,dtype=object)
        return ((len(p)*p-p.sum(axis=0))@project(derivative).reshape(7,-1)).reshape(
            len(p),35,rank)
    return n*m*scale*project(x)+m*axis(groups[0],u)[:,None]+n*axis(groups[1],v)[None,:]


def _inner(a,b):
    return sum(x*y for x,y in zip(a.flat,b.flat,strict=True))


def _norm(a):
    return max(sum(abs(x) for x in row) for row in a)


def variation(z):
    """Squared gap between transported subspaces per squared TV distance.

    H is the sum of the corner frames. Bound the symmetric part of H^T Z
    from below by diagonal dominance. Bound the largest pair difference
    by its Gram infinity norm. None means the rank test was inconclusive.
    """
    h = z.sum(axis=0)
    l = _norm(h.T@h)
    c = None
    for x in z:
        s = h.T@x
        for i,row in enumerate(s+s.T):
            lo = 2*row[i]-sum(abs(t) for t in row)
            if lo <= 0:
                return None
            c = lo if c is None else min(c,lo)
    diam = max(_norm((x-y).T@(x-y)) for x,y in combinations_with_replacement(z,2))
    return Q(4*l*diam,c*c)


def _energy(rows,z,edges):
    """Outward bounds on twice the polarized response, in count units.

    For positive masses m,n the doubled coefficient is
      f_i z_j + f_j z_i + (a_i b_j + b_i a_j - m f_j - n f_i) r,
    where r is one actual mixture ratio. With n=0 it is m z_j t,
    0<=t<=1/4. Both cases also include the diagonal.
    """
    masses = [trans._mass(p) for p in rows]
    cost = [0]*len(edges)
    for col in range(z.shape[-1]):
        field = z[:,:,col].tolist()
        for a,b,blocks in chord._ROWS:
            if not any(p[a] for p in rows) or not any(p[b] for p in rows):
                continue
            lo,hi = [0]*len(edges),[0]*len(edges)
            u = [p[a]*p[b] for p in rows]
            for t in blocks:
                m = [mass[t] for mass in masses]
                v = [vec[t] for vec in field]
                active = [i for i,x in enumerate(m) if x]
                if not active:
                    continue
                low = high = active[0]
                for i in active[1:]:
                    if v[i]*m[low] < v[low]*m[i]:
                        low = i
                    if v[i]*m[high] > v[high]*m[i]:
                        high = i
                for k,(i,j) in enumerate(edges):
                    x,y = m[i],m[j]
                    if x and y:
                        base = u[i]*y*v[j]+u[j]*x*v[i]
                        d = (rows[i][a]*y-rows[j][a]*x)*(rows[j][b]*x-rows[i][b]*y)
                        l,r = (low,high) if d>=0 else (high,low)
                        lo[k] += (base*m[l]+d*v[l])//(x*y*m[l])
                        hi[k] -= (-base*m[r]-d*v[r])//(x*y*m[r])
                    else:
                        q = x*v[j]+y*v[i]
                        lo[k] += min(q,0)//4
                        hi[k] -= min(-q,0)//4
            for k in range(len(edges)):
                cost[k] += max(-lo[k],hi[k])**2
    return cost


def certificate(cell,field):
    """Exact upper bound on squared gain and squared variation constant."""
    scale,(p,q) = trans._counts(cell)
    f = np.asarray(field,dtype=object)
    require(f.ndim==4 and f.shape[:3]==(len(p),len(q),35) and 1<=f.shape[3]<=28,
            'wrong frame shape')
    z = np.frompyfunc(index,1,1)(f.reshape(-1,35,f.shape[3]))
    require(not np.any(design._N@z),'unbalanced frame')
    delta = variation(z)
    if delta is None:
        return None
    pairs = list(product(p,q))
    edges = list(combinations_with_replacement(range(len(z)),2))
    norm = [_inner(z[i],z[j]) for i,j in edges]
    if min(norm)<=0:
        return None
    left,right = (_energy(side,z,edges) for side in zip(*pairs))
    cap = max(Q(x+y,8*scale**2*t) for x,y,t in zip(left,right,norm,strict=True))
    return cap,delta


def exclude(cell,target,rank=None):
    """A failed proposal cannot discard a cell."""
    require(type(target) is Q and target>0,'expected positive rational threshold')
    try:
        with np.errstate(divide='raise',over='raise',invalid='raise'):
            field = propose(cell,rank,screen=target)
    except (np.linalg.LinAlgError,FloatingPointError,OverflowError):
        return False
    if field is None:
        return False
    result = certificate(cell,field)
    return result is not None and result[0]<target**2


def controls(stream=None):
    """Replayable certificates for the two independently established doublets."""
    import triple_family as family
    import triple_free_pair as free
    import triple_hull as hull
    for pair,den,goal,motion in ((free.RECIPE,1500,500,Q(1,64)),(family.SECONDARY,800,499,Q(1))):
        cell = hull.neighbourhood(pair,den)
        frame = propose(cell,2)
        require(frame is not None,'no separated doublet')
        result = certificate(cell,frame)
        require(result is not None,'no chart')
        cap,delta = result
        require(cap < Q(goal,10**6)**2 and delta < motion,'insufficient margin')
        if stream is not None:
            for row in frame:
                for corner in row:
                    for column in corner.T:
                        print(*column,file=stream)
        yield den,cap,delta


if __name__ == '__main__':
    import sys
    require(sys.argv[1:] in ([],['--stream']),'expected --stream or no arguments')
    for den,cap,delta in controls(sys.stdout if sys.argv[1:] else None):
        if not sys.argv[1:]:
            print('Denominator:',den,'squared gain cap:',cap,'squared motion cap:',delta)
