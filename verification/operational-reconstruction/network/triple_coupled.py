"""Joint weak modes over a convex hull of preparation lines.

The envelope is allowed to rotate with both endpoints. Mixed coefficients
of the *same* quadratic field are checked, including off the diagonal.
Floating point only proposes modes. No access to measured data is needed.
"""
from fractions import Fraction as Q
from itertools import combinations_with_replacement, pairwise, product
from math import isqrt, lcm
from operator import index

import numpy as np

from check_observed_noise import AXES, require
import triple_chord as chord
import triple_family as fam
import triple_pair_design as design
import triple_transversal as trans


def _geometry(vertices):
    require(len(vertices) and all(len(pair) == 2 for pair in vertices),
            'nonempty list of lines required')
    for pair in vertices:
        for p in pair:
            require(len(p) == 7 and all(type(x) in (Q,int) and x >= 0 for x in p)
                    and sum(p) == 1 and min(trans._mass(p)) > 0, 'invalid endpoint')
    scale = lcm(*(x.denominator for pair in vertices for p in pair for x in p))
    data = tuple(tuple(tuple(int(x*scale) for x in p) for p in pair) for pair in vertices)
    mid = tuple(tuple(sum(c) for c in zip(*side)) for side in zip(*data))
    radius = Q(max(abs(x*len(data)-y) for pair in data for p,m in zip(pair,mid)
                   for x,y in zip(p,m)), scale*len(data))
    return scale,data,mid,radius


def propose(vertices, *, endpoints_only=False):
    """Solve in all 28 coordinates with one common tangent normalization.

    Freeze only the response metric at the barycentre. Transport the
    near-null combination through all the other modes at each vertex.
    Singular values, conditioning and numerical rank are never proof data.
    """
    _,_,_,radius = _geometry(vertices)
    rows = np.array(vertices,dtype=float)
    mid = rows.mean(axis=0)
    z = mid if endpoints_only else np.linspace(*mid,9)
    ops = ((z[:,design._I]*z[:,design._J])[:,:,None]
           * design._PAIR/(z @ design._NODE)[:,None,:])
    metric = np.vstack((ops.reshape(-1,35), np.eye(35)*np.sqrt(15*len(z))*float(radius)))

    def maps(ends):
        x,y = (ends @ design._NODE)[:,:,None]*fam._V
        return metric @ np.hstack((x,-y)), np.hstack((x,y))

    a,c = maps(mid)
    if endpoints_only:
        # Normalize by the actual trial norm ||D_p v + D_q w||.
        # The loss here is the sum of the two observed energies.
        basis,tri = np.linalg.qr(c)
        ref = basis @ np.linalg.svd(np.linalg.solve(tri.T,a.T).T,full_matrices=False)[2][-1]
    else:
        ref = c @ np.linalg.svd(a,full_matrices=False)[2][-1]
    ref /= np.linalg.norm(ref)
    units = 2**40
    h = tuple(int(round(x*units))*360 for x in ref)

    def solve(pair):
        a,c = maps(pair)
        b = ref @ c
        system = np.vstack((a,b))
        rhs = np.zeros(len(system))
        rhs[-1] = 1
        d = np.linalg.lstsq(system,rhs,rcond=None)[0]
        d = d/(b @ d)
        return tuple(fam._integer(fam._PROJECT @ np.array(
            [int(round(x*units)) for x in v], dtype=object))
            for v in d.reshape(2,14) @ fam._V.T)
    return h, tuple(map(solve,rows))


def _cross(a,b,x,y):
    return tuple(i*v+j*u for i,j,u,v in zip(a,b,x,y,strict=True))


def verify(vertices, h, modes, target, *, depth=6):
    """Recheck a rational certificate on all chords of the joint hull.

    At i,j use twice the polarized coefficient, also doubling the
    tangent reference. The observed shots may be on ANY line in the
    hull. The uniform transfer charge uses the maximum endpoint radius.
    Return zero for an inconclusive cover.
    """
    return _verify(vertices,h,modes,target,depth,False)


def verify_endpoints(vertices,h,modes,target):
    """Certify the joint hull of actual shot pairs, never the swept chords."""
    return _verify(vertices,h,modes,target,0,True)


def _verify(vertices,h,modes,target,depth,endpoints_only):
    scale,data,mid,radius = _geometry(vertices)
    require(type(target) is Q and target > 0 and index(depth) >= 0, 'bad threshold or depth')
    require(len(modes) == len(data) and len(h) == 35 and all(len(vw)==2 for vw in modes),
            'incorrect mode count')
    h = tuple(2*scale*index(x) for x in h)
    modes = tuple(tuple(map(fam._integer,pair)) for pair in modes)
    require(all(len(v)==35 for pair in modes for v in pair)
            and not np.any(np.array(modes,dtype=object) @ fam._PAIR.T), 'invalid pair kernel')
    frames = [(trans._mass(p),trans._mass(q),v,w) for (p,q),(v,w) in zip(data,modes)]
    count = 0
    for (p,q,v,w),(a,b,u,t) in combinations_with_replacement(frames,2):
        if fam._dot(h,_cross(p,a,w,t)) < 0 or fam._dot(h,_cross(q,b,v,u)) < 0:
            return 0
        x,y = _cross(p,a,v,u),_cross(q,b,w,t)
        tangent = sum(k*(2*(i+j)-k) for k,i,j in zip(h,x,y))
        if tangent <= 0:
            return 0
        r = tuple(i-j for i,j in zip(x,y))
        err = isqrt(15*radius.numerator**2*fam._dot(r,r))+1
        if endpoints_only:
            # The two settings move independently around different
            # centres. Pay the transfer of the SAME mixed residual in
            # each shot. Squared costs add before the threshold test.
            energy = 0
            for centre in mid:
                sq = max(chord._row_bounds((centre,centre),(r,r)))
                energy += (Q(isqrt(sq)+1,sum(centre)) + Q(err,radius.denominator))**2
            panels = int(energy < 2*target**2*tangent)
        else:
            panels = fam._small(mid,r,Q(err,radius.denominator),target**2*tangent,depth)
        if not panels:
            return 0
        count += panels
    return count


def exclude(cell,target):
    """Optional strict pruning for the full product search.

    If a triple mass can vanish the rational panel proof is inapplicable.
    Inconclusive proposals leave the cell for ordinary subdivision.
    """
    if any(min(trans._mass(p)) == 0 for group in cell for p in group):
        return False
    vertices = tuple(product(*cell))
    # This caller needs only actual pairs. Even an optimal uniform
    # residual can be too weak. A singular normalization does not
    # certify a cell, so retain the chord test for such cells as well.
    for check in (verify_endpoints,verify):
        try:
            with np.errstate(over='raise',divide='raise',invalid='raise'):
                h,modes = propose(vertices,endpoints_only=check is verify_endpoints)
        except (np.linalg.LinAlgError, FloatingPointError, OverflowError):
            continue
        if check(vertices,h,modes,target):
            return True
    return False


def polygon():
    """Vertices of nonnegative quadratic samples on seven consecutive nodes."""
    for a,b in [(i,i+1) for i in range(6)]+[(0,6)]:
        row = [(i-a)*(i-b) for i in AXES]
        yield tuple(Q(x,sum(row)) for x in row)


ANCHOR = tuple(Q(i+1,28) for i in AXES)


def _opposite(p):
    return chord._chord(p,ANCHOR)[1]


def sectors():
    """Split both ends at *all* changes of facet in the quadratic plane.

    On an edge z_i=0 the opposite endpoint leaves its edge precisely
    when it meets a vertex. These extra cuts are opposite to the seven
    vertices. On each remaining interval central projection onto the
    other edge is continuous and one-to-one. Verify the reversed
    intervals too before discarding their duplicate orientations.
    """
    corners = tuple(polygon())
    cuts = tuple(map(_opposite,corners))
    require(len(set(corners+cuts)) == 14, 'coincident rays require a different split')
    oriented = set()
    for a,b in pairwise(corners+corners[:1]):
        i, = (i for i in AXES if a[i]==b[i]==0)
        j = next(j for j in AXES if a[j]!=b[j])
        nodes = sorted([a,b]+[p for p in cuts if p[i]==0],key=lambda v:v[j])
        require({nodes[0],nodes[-1]} == {a,b}, 'edge not covered')
        for x,y in pairwise(nodes):
            l,r = _opposite(x),_opposite(y)
            require(any(l[t]==r[t]==0 for t in AXES), 'split crosses a facet')
            oriented.add(tuple(sorted(((x,l),(y,r)))))
    require(len(oriented)==14, 'incomplete ray partition')
    for arc in sorted(oriented):
        rev = tuple(sorted((q,p) for p,q in arc))
        require(rev in oriented and arc!=rev, 'missing reverse arc')
        if arc<rev:
            yield arc


def fan(target=Q(45,100000), *, limit=10000, stream=None):
    """Bound both shots on every quadratic chord through ANCHOR.

    At a split only the first midpoint is affine. Recompute the
    opposite endpoint and check containment by the common facet.
    A failed or unfinished leaf is never counted as excluded.
    """
    stack = list(sectors())
    roots = len(stack)
    require(roots==7, 'missing unoriented sector')
    visited = closed = panels = 0
    while stack:
        require(visited < index(limit), ('unresolved quadratic fan',len(stack)))
        visited += 1
        (a,r),(b,s) = stack.pop()
        points = tuple(product((a,b),(r,s)))
        h,modes = propose(points)
        n = verify(points,h,modes,target,depth=4)
        if stream is not None:
            print(int(n>0),file=stream)
            if n:
                _emit(stream,h,modes)
        if n:
            closed += 1
            panels += n
        else:
            mid = tuple((x+y)/2 for x,y in zip(a,b))
            other = _opposite(mid)
            require(any(r[j]==s[j]==other[j]==0 for j in AXES)
                    and all(min(x,y)<=t<=max(x,y) for x,y,t in zip(r,s,other)),
                    'opposite point outside sector')
            stack.extend([((a,r),(mid,other)),((mid,other),(b,s))])
    require(visited == 2*closed-roots, 'incomplete cover')
    return dict(roots=roots,visited=visited,closed=closed,panels=panels,target=target)


def _emit(stream,h,modes):
    print(*h,file=stream)
    for v,w in modes:
        print(*v,*w,file=stream)


def neighbourhoods(stream=None):
    """The four exact blind parabolas, enlarged in BOTH endpoint facets."""
    for a in (28,34,52,322):
        vertices = tuple(product(*trans.parabola(a,Q(1,125))))
        require(len(set(vertices))==36, 'incomplete facet product')
        h,modes = propose(vertices)
        panels = verify(vertices,h,modes,Q(499,10**6),depth=0)
        require(panels==666, ('incomplete mixed proof',a,panels))
        if stream is not None:
            print(a,file=stream)
            _emit(stream,h,modes)
        yield a,panels


if __name__ == '__main__':
    import sys
    require(sys.argv[1:] in ([],['--stream'],['--fan']), 'expected --stream, --fan or no arguments')
    if sys.argv[1:]==['--fan']:
        fan(stream=sys.stdout)
    elif sys.argv[1:]:
        list(neighbourhoods(stream=sys.stdout))
    else:
        print('Mixed panels:',dict(neighbourhoods()))
        print('Quadratic fan:',fan())
