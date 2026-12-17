"""A second two-shot certificate. No numerical oracle is used at replay.

The polynomial witness uses the same basis as triple_free_pair. The new
rank bound makes the higher floor admissible. U rounds interval endpoints,
never the probabilities themselves.
"""
from fractions import Fraction as Q
from itertools import combinations_with_replacement, product

FLOOR = 20
NUMERATOR = 516344
DENOMINATOR = 10**7
FORMS = (
    (
        (0, 10185, 270483, 306161, 0, 885748, 782073, 1117723, -632755, 307257),
        (-2036, 0, 359944, 349049, 0, 843788, 974518, 1084808, -1570042, -362528),
        (-39459, 11939, 238658, 424952, -240241, 1214860, 932363, 996884, -1095068, 677257),
    ),
    (
        (0, 15350, 502370, 317566, 0, 1154422, 765867, 856198, -431072, 175647),
        (-52875, 200632, 381783, 372086, 68495, 972723, 584638, 916775, -621578, 328568),
        (41145, 161228, 172516, 199049, 205178, 147139, 92438, 623020, -128263, 17838),
    ),
    (
        (2272, 0, 547920, 297081, 0, 1095839, 795630, 836198, -646075, 492511),
        (-115945, -40187, 554983, 149196, 63601, 1109966, -734199, 833334, -348659, 103089),
        (-87416, -260208, 555079, 476106, -316514, 1357628, 748097, 833334, -528206, 297495),
    ),
    (
        (138926, 363955, 488005, 118905, 598557, 974028, -67571, 859037, -144196, 24033),
        (248936, 335710, 164255, 44021, 470075, 445143, 38417, 515428, -14419, 0),
        (183941, 395975, 244887, 61355, 712565, 836249, -94153, 485774, -60408, 21536),
    ),
)
MULTIPLIER = (
    52993, 0, 0, 679669, 541883, 0, 279120,
    21792, 18114, 1298290, 1562364, 0, 0, 565896,
    2315978, 3128678, 0, 538932, 1968324, 5420153, 0,
    1216966, 4592592, 0, 0, 0, 0, 0,
)

# t = x+y is the sum of the two smallest masses. For t < 1/CUT
# the unrestricted analytic rank estimate is already sufficient.
CUT = 35
U = 1 << 14


def _row_cost(bands, i, d):
    """Bound 10 U² F(a) at the lower endpoint d of x/t or y/t.

    F=sum a²-(sum a)²/10 decreases with d, since a'= -a²/w_i
    and 4 sum a³ >= sum a sum a² by pairwise rearrangement.
    For z=sum U a, -z² <= s²-2sz for ANY s. The separable convex
    quadratics left over attain their maxima at interval endpoints.
    """
    lo, hi = bands[i]
    terms = [(U*lo//(lo+b+d), -((-U*hi)//(hi+a+d)))
             for j, (a, b) in enumerate(bands) if j != i]
    s = sum(x+y for x, y in terms)//2
    return s*s + sum(max(10*x*x-2*s*x, 10*y*y-2*s*y) for x, y in terms)


def _scale(h, x):
    """Round up U² K(h/U,x/U) at one vertex."""
    y = U-x
    num = (x*(h+2*y))**2 + (y*(h+2*x))**2
    return -((-num)//((h+U)**2))


def _rate(bands, alpha):
    """Bound gamma² on one closed box, using any k of the five bright rows.

    Within the >=4 dimensional subspace of the rank proof in triple_free_pair,
    set D_i=0 for the 5-k discarded i. On the remaining >=k-1 directions,
    the trace is at most t² times 81/1440 (xy) plus sum K_i (F_i+F'_i)/4.
    Divide by 2(k-1). K is separately convex in alpha(1-alpha) and w/(1+w),
    both monotone on the respective intervals. Thus four vertices suffice.
    """
    lower = U + sum(a for a, _ in bands)
    if lower > CUT*U:
        return Q(0)
    a, b = alpha
    costs = []
    for i, band in enumerate(bands):
        factor = max(_scale(h, x) for h, x in product(band, alpha))
        costs.append(factor*(_row_cost(bands, i, a)+_row_cost(bands, i, U-b)))
    costs.sort()
    # t = 1/(1+sum w_i) <= U/top, with w_i = p_i/t.
    top = max(FLOOR*U, lower)
    return min(Q(sum(costs[:k])*36 + 81*U**4, 2880*(k-1)*U**2*top**2)
               for k in range(2, 6))


def rank_cover():
    """Cover 1/CUT <= t <= 1/FLOOR without sampling any preparation."""
    maximum, leaves = Q(0), 0
    bound = Q(NUMERATOR, 140*DENOMINATOR)

    def walk(bands, alpha):
        nonlocal maximum, leaves
        value = _rate(bands, alpha)
        if value <= bound:
            maximum = max(value, maximum)
            leaves += int(value > 0)
            return
        cells = bands + (alpha,)
        k = max(range(6), key=lambda i: Q(cells[i][1], cells[i][0]))
        a, b = cells[k]
        m = (a+b)//2
        if not a < m < b:
            raise ArithmeticError(('unresolved rank box', bands, alpha, value))
        for lo, hi in ((a, m), (m, b)):
            if k == 5:
                walk(bands, (lo, hi))
            else:
                # A sorted w in the child necessarily satisfies these bounds.
                sub = tuple((max(x, lo) if j >= k else x, min(y, hi) if j <= k else y)
                            for j, (x, y) in enumerate(bands))
                if all(x <= y for x, y in sub):
                    walk(sub, alpha)

    knots = (8, 12, 14, 15, 16)
    for a, b in zip(knots, knots[1:]):
        alpha = (a*U//16, b*U//16)
        # alpha=x/t in [1/2,1], alpha <= w_i <= sum w_i <= CUT-1.
        mesh = [alpha[0]]
        while mesh[-1] < (CUT-1)*U:
            mesh.append(3*mesh[-1]//2)
        for bands in combinations_with_replacement(list(zip(mesh, mesh[1:])), 5):
            walk(bands, alpha)
    return maximum, leaves
