"""A continuous packing obstruction for two probability vectors on seven sites.

Coordinates are 4N p(1-p), in [0,N]. The rescaled bound uses p/H in
place of p, where H bounds every four-site sum. All boxes are closed,
including the common face of the children. A budget is in units of 4N p. No point
is rounded onto a grid. Only consequences of strict separation are rounded
outwards. An inconclusive terminal box invalidates the certificate.
"""
from fractions import Fraction as Q
from functools import lru_cache
from itertools import combinations, product
from math import isqrt

import triple_warp

PAIRS = tuple(combinations(range(7), 2))
OTHERS = {(i, j): tuple(k for k in range(start, start+7) if k not in (i,j))
          for start in (0,7) for i,j in combinations(range(start,start+7),2)}
TARGET = Q(7,500)
TRANSFER = Q(11,800)


def _mass(x, n):
    """Floor of the smaller inverse of x=4N p(1-p), in units of 4N p."""
    v = 4*n*(n-x)
    root = isqrt(v)
    return 2*n-root-int(root*root < v)


def _budget(lo, hi, n, row, cap=None):
    costs = [_mass(lo[i], n) for i in row]
    free = (4*n if cap is None else cap)-sum(costs)
    if free < 0:
        return False
    for i, paid in zip(row, costs, strict=True):
        limit = free+paid
        if limit < 2*n:
            # The map increases below p=1/2. Round the maximum up.
            hi[i] = min(hi[i], n-(2*n-limit)**2//(4*n))
            if hi[i] < lo[i]:
                return False
    return True


def _local_gap(i, j, cost, hi, n, cap, gap):
    """Bound the contrast using only this pair and its two largest spectators.

    In units 4N p/H the quartet mass is at most C, which is at most M=4N.
    Relative to the original gap the local contrast has the extra factor
    (1-s/C)/(1-s/M), decreasing in the sum s of the two masses. Replacing
    both masses by the smaller inverse branches preserves the original gap
    and decreases s. The case C=M needs no division by 1-s/M.
    """
    c = min(4*n, cap-sum(sorted(cost[k] for k in OTHERS[i,j])[:3]))
    if c == 4*n:
        return gap
    l = min(cost[i], cost[j])
    if 2*l >= c:
        return 0  # Impossible with two positive spectators, zero gap at equality.
    u = _mass(max(hi[i],hi[j]), n)+1
    # The difference of t(1-t/C) between smaller inverses is bounded by
    # its maximum on [l,u] minus its value at l. Round the result upward.
    if 2*u >= c:
        return min(gap, (c-2*l)**2//(4*c)+1)
    return min(gap, (u-l)*(c-l-u)//c+1)


def _tighten(lo, hi, n, distance2, floor, cap, local):
    """Return a coordinate to bisect, or None for a proved contradiction."""
    while True:
        old = lo[:], hi[:]
        if not all(_budget(lo, hi, n, row, cap) for row in (range(7), range(7, 14))):
            return None
        if local:
            cost = [_mass(x,n) for x in lo]
        width, pick = -1, None
        for i, j in PAIRS:
            u, v = i+7, j+7
            # Optional independent lower bound on the sum of any two
            # coordinates on one axis. Use both rows, without sorting.
            for a,b in ((i,j),(u,v)):
                if local:
                    # max(2X+Y,X+2Y) >= floor. Either ordering is allowed.
                    lo[a] = max(lo[a], min(floor-2*hi[b], (floor-hi[b])//2))
                    lo[b] = max(lo[b], min(floor-2*hi[a], (floor-hi[a])//2))
                else:
                    lo[a] = max(lo[a], floor-hi[b])
                    lo[b] = max(lo[b], floor-hi[a])
                if lo[a] > hi[a] or lo[b] > hi[b]:
                    return None
            x = max(hi[i]-lo[j], hi[j]-lo[i])
            y = max(hi[u]-lo[v], hi[v]-lo[u])
            if local and x*x+y*y < 2*distance2:
                x = _local_gap(i,j,cost,hi,n,cap,x)
                y = _local_gap(u,v,cost,hi,n,cap,y)
            if x*x+y*y <= distance2:
                return None
            if max(lo[i]-hi[j], lo[j]-hi[i], 0)**2 + max(lo[u]-hi[v], lo[v]-hi[u], 0)**2 > distance2:
                continue
            for a, b, perpendicular in ((i, j, y), (u, v, x)):
                # If one orientation cannot clear the required distance,
                # the opposite orientation is forced. A floor is sufficient.
                need = distance2-perpendicular**2
                if need >= 0:
                    gap = isqrt(need)
                    if hi[a]-lo[b] <= gap:
                        lo[b] = max(lo[b], lo[a]+gap)
                        hi[a] = min(hi[a], hi[b]-gap)
                    elif hi[b]-lo[a] <= gap:
                        lo[a] = max(lo[a], lo[b]+gap)
                        hi[b] = min(hi[b], hi[a]-gap)
                for k in (a, b):
                    if hi[k] < lo[k]:
                        return None
                    if hi[k]-lo[k] > width:
                        width, pick = hi[k]-lo[k], k
        if old == (lo, hi):
            if width <= 1:
                raise ArithmeticError(('unresolved packing box', lo, hi))
            return pick


def cover(n=1200, distance2=None, *, floor=0, cap=None, local=False):
    """Number of initial boxes and total visited nodes for a closed cover."""
    if type(n) is not int or n <= 0 or n % 6:
        raise ValueError('positive integer scale divisible by six required')
    if distance2 is None:
        distance2 = (n//2)**2
    if type(floor) is not int or not 0 <= floor <= n:
        raise ValueError('bad coordinate floor')
    if cap is not None and (type(cap) is not int or cap < 4*n):
        raise ValueError('invalid rescaled mass budget')
    if local and cap is None:
        raise ValueError('local packing requires a mass budget')
    step = n//3
    if type(distance2) is not int or distance2 < 2*step**2:
        raise ValueError('unverified single occupancy')
    # Two sites in the same square already pass the distance test.
    # Remaining cases have seven occupied squares, up to a joint relabelling.
    roots = nodes = 0
    for cells in combinations(product(range(3), repeat=2), 7):
        # For the local bound, exchange shots and relabel the sites.
        if local and cells > tuple(sorted((y,x) for x,y in cells)):
            continue
        roots += 1
        lower = [x*step for axis in zip(*cells) for x in axis]
        stack = [(lower, [x+step for x in lower])]
        while stack:
            lo, hi = stack.pop()
            nodes += 1
            k = _tighten(lo, hi, n, distance2, floor, cap, local)
            if k is not None:
                mid = (lo[k]+hi[k])//2
                left, right = hi[:], lo[:]
                left[k] = right[k] = mid
                stack.extend(((lo, left), (right, hi)))
    if roots != (21 if local else 36):
        raise ArithmeticError('missing occupancy pattern')
    return roots, nodes


def with_floor(rank):
    """Under the two-smallest-masses bound gamma² <= rank*(a+b)².

    A gain above 3/200 forces all pair masses s above 11/500.
    At least one other disjoint pair ensures s <= 1-11/500. Then
    4(phi(a)+phi(b)) >= 4*s*(1-s) > 1/12 in each preparation.
    """
    threshold = Q(3, 200)
    minimum = Q(11, 500)
    if (type(rank) is not Q or rank <= 0 or rank*minimum**2 > threshold**2 or
            4*minimum*(1-minimum) < Q(1, 12)):
        raise ArithmeticError('unjustified coordinate floor')
    n = 1200
    radius = 32*n*threshold
    if radius.denominator != 1 or n % 12:
        raise ArithmeticError('inexact packing parameters')
    return cover(n, radius.numerator**2, floor=n//12)


def nested_rank():
    """Certify the joint cost of two nested response restrictions.

    Sort the five bright masses h_i increasingly. For i<j put
    u_ij=2h_i/(h_i+h_j) in [0,1], u_ji=2-u_ij. The upper triangle
    increases under interval inclusion reversed. Cutting all ten
    entries at the same height gives a convex decomposition into
    order-preserving 0/1 arrays. The row cost
      A_i = 10 sum u_ij² - (sum u_ij)² = 40 F_i(0)
    is convex by Cauchy on the four neighbours. The two nested trace
    bounds (k=2 and k=3) with weights 2/5 and 3/5 cost
      (7 A_1 + 7 A_2 + 3 A_3) / 1600
    before the shared factors from the two dark sites.
    """
    pairs = tuple(combinations(range(5), 2))
    count = peak = 0
    for bits in product(range(2), repeat=len(pairs)):
        u = dict(zip(pairs, bits, strict=True))
        # It suffices to test the covering relations of the interval order.
        if any(j-i >= 2 and v > min(u[i+1,j], u[i,j-1]) for (i,j), v in u.items()):
            continue
        count += 1
        u.update({(j,i): 2-u[i,j] for i,j in pairs})
        def row(i):
            vals = [u[i,j] for j in range(5) if i != j]
            return 10*sum(x*x for x in vals)-sum(vals)**2
        peak = max(peak, 7*(row(0)+row(1))+3*row(2))
    if count != 42:
        raise ArithmeticError('incomplete order cover')
    bound = Q(peak,1600)
    # sigma = xy/(x+y)^2 <= 1/4. The xy row costs <= 5 sigma^2,
    # carrying weight 7/20, while the other rows cost <= (1-2 sigma) B.
    if Q(7,16) > 2*bound:
        raise ArithmeticError('unabsorbed dark row')
    return bound


def rescaled(rank):
    """Use a four-site budget instead of the total in the scalar bound.

    A gain above 9/625 forces every pair sum above m=2/75. Each
    triple then exceeds 3m/2, so every quartet has mass at most
    H=1-3m/2. The centred contrast lemma requires only that the
    chosen pair and any two spectators have combined mass <= H.
    Scaling each axis by 1/H raises the packing budget by the same
    factor. The gain scales linearly.
    """
    threshold, m = Q(9,625), Q(2,75)
    if type(rank) is not Q or rank <= 0 or rank*m**2 > threshold**2:
        raise ArithmeticError('unjustified rescaled floor')
    h = 1-3*m/2
    n = 1200
    cap, radius = 4*n/h, 32*n*threshold/h
    floor = 4*n*(m/h)*(1-m/h)
    if cap.denominator != 1 or radius.denominator != 1:
        raise ArithmeticError('inexact rescaled parameters')
    return cover(n, radius.numerator**2, floor=floor.numerator//floor.denominator,
                 cap=cap.numerator)


def weighted_mass(rank):
    """Prove the bound on x+2y for the two smallest masses x<=y.

    For the last row f_k=xy/(x+y+h_k), projection to the node kernel
    gives (9 sum f_k² - (sum f_k)²)/10. Its maximum over the box is
    at a corner by separate convexity. Each h_k >= (x+y)/2.
    """
    if type(rank) is not Q or rank <= 0:
        raise ArithmeticError('invalid nested rank')
    corner = max(Q(9*k-k*k,10) for k in range(6))
    # Dark row contribution before σ². Use σ² <= σ/4 to get
    # gamma² <= rank (x²+y²) + mixed xy.
    mixed = Q(7,20)*corner*Q(2,3)**2/4
    # Compare with (7/25)² (x+2y)² after writing y=x+t.
    lhs = (2*rank+mixed, 2*rank+mixed, rank)
    rhs = (9,12,4)
    if any(a > Q(7,25)**2*b for a,b in zip(lhs,rhs,strict=True)):
        raise ArithmeticError('unverified weighted mass bound')
    return TARGET*Q(25,7)


@lru_cache(maxsize=1, typed=True)
def local_cover(rank):
    """Pack with a separate four-site allowance for each pair and axis.

    Above TARGET every sorted pair a<=b has a+2b>m. Thus every triple
    exceeds m, and H=1-m bounds every quartet. In units of H let r=m/H.
    If b<r/2 both warp factors exceed 1-r/2. Otherwise b<=1-r by a
    disjoint triple, so 2 phi(b) >= r(1-r/2) by concavity. These two
    cases give the same floor for max(2X+Y,X+2Y).
    """
    m = weighted_mass(rank)
    h = 1-m
    n = 5700
    r = m/h
    cap, radius = 4*n/h, 32*n*TARGET/h
    floor = 4*n*r*(1-r/2)
    if (not 0 < r < Q(2,3) or 2*r*(1-r) < r*(1-r/2) or
            cap.denominator != 1 or radius.denominator != 1):
        raise ArithmeticError('invalid local packing parameters')
    return cover(n, radius.numerator**2, floor=floor.numerator//floor.denominator,
                 cap=cap.numerator, local=True)


def _axis(i,j,lo,hi,cost,n,cap):
    """Enclose alpha D and signed X, in units of 4n p/H_global.

    Write B for the exact total in these units, cap-1 <= B <= cap.
    Pair mass t lies in [low,high]. If high<=2n both sites are on the
    low inverse branch. Otherwise the upper branch for either site
    needs at least 4n-(mass(max hi)+1). S is the largest spectator
    pair mass. We have S >= 2(B-t)/5 and S+t <= H <= 4n, where H
    deducts the three smallest spectator costs from cap. For any
    edge mass s>=u,
      alpha D >= (t/2+u)(cap-1-t)/(cap-1+3t/2).
    A lower bound at both endpoints holds throughout, since the
    numerator is concave, the denominator positive affine. Also
      alpha D <= (S+t-t)(1-t/(2(S+t))) <= (H-low)(1-low/(2H)).
    Signed X shares the sign of the original warped gap as t<=4n.
    """
    others=sorted(cost[k] for k in OTHERS[i,j])
    low=cost[i]+cost[j]
    high=cap-sum(others)
    if high<=2*n or 4*n-_mass(max(hi[i],hi[j]),n)-1>high:
        high=min(high,_mass(hi[i],n)+_mass(hi[j],n)+2)
    u=others[0]+others[1]
    def lower(t):
        return (2*u+t)*(cap-1-t)//(2*(cap-1)+3*t)
    m=min(lower(low),lower(high))
    H=min(4*n,cap-sum(others[:3]))
    if m<=0 or H<=low:
        return None
    M=H-low-(H-low)*low//(2*H)
    x=max(0,hi[i]-lo[j])
    y=max(0,hi[j]-lo[i])
    g=_local_gap(i,j,cost,hi,n,cap,max(x,y))
    return m,M,(-min(y,g),min(x,g))

def _witness(x,y,a,A,b,B,d2):
    """C>=0, F=0. L=a/B, M=b/A. Test both endpoints in 1/R.

    For C>=0 and y>=0 the two quadratics meet at
    C0=2 L y/(1+L M), apart from zero. Their unconstrained minima are
    C1=(x+M y)/(1+M²), C2=(L x+y)L/(1+L²). Testing C0,C1,C2 is enough.
    For y<0 the larger quadratic is always the one at 1/L. Only a
    witness suffices, so no minimizer assumption is needed.
    """
    if x<=0:
        return False
    def passes(c,d):
        if c<=0:
            return False
        left=d*d*d2-(x*d-c)**2
        if left<0:
            return False
        return (y*d*a-c*B)**2<=left*a*a and (y*d*A-c*b)**2<=left*A*A
    if passes(a*(a*x+B*y),a*a+B*B):
        return True
    return y>0 and (passes(2*a*A*y,B*A+a*b) or passes(A*(A*x+b*y),A*A+b*b))

def _transfer_test(i,j,lo,hi,cost,n,cap,d2):
    p=_axis(i,j,lo,hi,cost,n,cap)
    q=_axis(i+7,j+7,lo,hi,cost,n,cap)
    if p is None or q is None:
        return False
    a,A,xs=p
    b,B,ys=q
    if not (0<a<=A and 0<b<=B):
        return False
    for x in xs:
        for y in ys:
            if x*x+y*y<=d2:
                continue
            if _witness(abs(x),y if x>=0 else -y,a,A,b,B,d2):
                continue
            if _witness(abs(y),x if y>=0 else -x,b,B,a,A,d2):
                continue
            return False
    return True

@lru_cache(maxsize=1, typed=True)
def transfer_cover(target=TRANSFER,n=1200):
    """Occupancy in 3 by 4 rectangles. Both orientations are retained."""
    if type(target) is not Q or not 0<target<Q(7,500) or type(n) is not int or n<=0 or n%12:
        raise ValueError('bad parameters')
    # weighted_mass is homogeneous in the gain. Reuse its exact check
    # of the factor 25/7 for the new target.
    m=weighted_mass(nested_rank())*target/TARGET
    H=1-m
    r=m/H
    if not 0<r<Q(2,3) or 2*r*(1-r)<r*(1-r/2):
        raise ArithmeticError('invalid floor')
    cap=-((-4*n)//H)
    floor=int(4*n*r*(1-r/2))
    d2=int((32*n*target/H)**2)
    if d2<(n//3)**2+(n//4)**2:
        raise ArithmeticError('occupancy')
    roots=nodes=hits=0
    for cells in combinations(product(range(3),range(4)),7):
        roots+=1
        lo=[x*(n//cnt) for axis,cnt in zip(zip(*cells),(3,4)) for x in axis]
        stack=[(lo,[x+n//(3 if k<7 else 4) for k,x in enumerate(lo)])]
        while stack:
            lo,hi=stack.pop()
            nodes+=1
            k=_tighten(lo,hi,n,d2,floor,cap,True)
            if k is None:
                continue
            cost=[_mass(x,n) for x in lo]
            if any(_transfer_test(i,j,lo,hi,cost,n,cap,d2) for i,j in PAIRS
                   if max(hi[i]-lo[j],hi[j]-lo[i])**2+
                      max(hi[i+7]-lo[j+7],hi[j+7]-lo[i+7])**2<2*d2):
                hits+=1
                continue
            mid=(lo[k]+hi[k])//2
            left,right=hi[:],lo[:]
            left[k]=right[k]=mid
            stack.extend(((lo,left),(right,hi)))
    if roots!=792:
        raise ArithmeticError('missing occupancy patterns')
    return roots,nodes,hits

def verify(rank=None):
    """Certified upper bound on squared RMS gain, including both factors."""
    triple_warp.verify()
    cover()
    if rank is not None:
        with_floor(rank)
        local_cover(nested_rank())
        transfer_cover()
        return TRANSFER**2
    # 64 gamma² <= (distance/(4N))² <= 1/64.
    return Q(1, 4096)


if __name__ == '__main__':
    print('Occupancies and boxes:', cover())
    print('Basic upper bound on squared gain:', verify())
    print('Nested rank coefficient:', nested_rank())
    print('Rescaled occupancies and boxes:', rescaled(nested_rank()))
    print('Local occupancies up to exchange and boxes:', local_cover(nested_rank()))
    print('Transferred occupancies, boxes and exclusions:', transfer_cover())
