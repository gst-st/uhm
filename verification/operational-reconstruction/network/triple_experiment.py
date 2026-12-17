"""Sharp squared gains under equal total exposure, in raw covariance units.

No observed weights or noise samples enter the search. In particular the
percentage grid certificate covers mixtures of inputs, not only a choice
among a few symmetry classes.
"""
from fractions import Fraction as Q
from itertools import combinations, islice, permutations
from math import factorial, lcm, prod, sqrt

import numpy as np

from check_observed_noise import AXES, PAIRS, require
from triple_ceiling import verify
from triple_pair_design import operator, kernel


def partitions(n, count=7, low=1):
    if count == 1:
        if n >= low:
            yield (n,)
        return
    for i in range(low, n // count + 1):
        for tail in partitions(n - i, count - 1, i):
            yield (i,) + tail


def spread(p):
    """Sum of the 21 within-row sums of ten squared differences."""
    total = sum(p)
    result = Q(0)
    for i, j in PAIRS:
        coeff = [Q(p[i] * p[j], total * (p[i] + p[j] + p[k]))
                 for k in AXES if k != i and k != j]
        result += sum((a - b)**2 for a, b in combinations(coeff, 2))
    return result


def orbit(p):
    return tuple(sorted(set(permutations(p))))


def exact_orbit(p):
    """Check both orbit constants directly, using integer units or Fractions."""
    def coefficients(z):
        a, b, c, d = z[:4]
        return Q(a*b, (a+b+c)*sum(z)), Q(a*b, (a+b+d)*sum(z))

    rows = [coefficients(z) for z in orbit(p)]
    diag = sum(a*a for a, _ in rows) / len(rows)
    off = sum(a*b for a, b in rows) / len(rows)
    score = 3 * (diag - off)
    require(off >= 0 and score == spread(p) / 140, 'incorrect Gram constants')
    return score


def balanced_recipe(y):
    """All choices of the two low labels are equally exposed."""
    if not isinstance(y, Q) or not 0 < y < Q(1, 7):
        raise ValueError('low level must be a positive rational below 1/7')
    x = (1 - 2*y)/5
    return (y, y) + (x,)*5


def balanced_gain(y):
    p = balanced_recipe(y)
    x = p[-1]
    h = x*(x-y)/(3*(2*x+y))
    m = x*y*(x-y)/((2*x+y)*(x+2*y))
    score = (9*h*h+6*m*m)/21
    require(exact_orbit(p) == score, 'tilt formula and orbit disagree')
    return score


# Scale is only for rigorous pruning. Both ends enclose every exact
# score, so a coarse scale just causes more rational comparisons.
SCALE = 1 << 25
I, J = np.asarray(PAIRS).T
THIRD = np.asarray([[k for k in AXES if k not in pair] for pair in PAIRS])


def enclosure(parts, units):
    """Outward integer bounds on SCALE² * spread, shape (batch,)."""
    require(7 <= units <= 10000 and parts.dtype == np.int64 and parts.shape[1:] == (7,)
            and np.all(parts > 0) and np.all(parts <= units)
            and np.all(parts.sum(axis=1) == units), 'wrong grid')
    require(max(SCALE * units**2, 21 * 25 * (SCALE + 1)**2) < 2**63, 'int64 overflow')
    a, b = parts[:, I, None], parts[:, J, None]
    v = (SCALE * a * b) // (units * (a + b + parts[:, THIRD]))
    # 5 sum f² - (sum f)², evaluated separately at outward endpoints.
    u = v.sum(axis=2)
    s = 5 * (v * v).sum(axis=2)
    return ((s - (u+5)**2).sum(axis=1), (s + 5*(2*u + 5) - u**2).sum(axis=1))


def grid_optimum(units=100):
    """All positive integer compositions modulo simultaneous relabelling."""
    from math import comb
    if not isinstance(units, int) or not 7 <= units <= 100:
        raise ValueError('enumerator supports totals 7 through 100')
    items = partitions(units)
    count = 0
    mass = 0
    best_lower = -1
    finalists = []
    mult = tuple(factorial(i) for i in range(8))
    while batch := list(islice(items, 4096)):
        count += len(batch)
        mass += sum(mult[7] // prod(mult[p.count(a)] for a in set(p)) for p in batch)
        lo, hi = enclosure(np.asarray(batch, dtype=np.int64), units)
        best_lower = max(best_lower, int(lo.max()))
        finalists.extend((int(hi[i]), batch[i]) for i in np.flatnonzero(hi >= best_lower))
        finalists = [item for item in finalists if item[0] >= best_lower]
    require(mass == comb(units-1, 6), 'grid coverage mismatch')
    exact = [(spread(p), p) for _, p in finalists]
    highest = max(s for s, _ in exact)
    winners = tuple(p for s, p in exact if s == highest)
    require(highest * SCALE**2 >= best_lower, 'incorrect lower bound')
    for p in winners:
        require(exact_orbit(p) == highest/140, 'wrong attained gain')
    return count, mass, winners, highest/140


def verify_design(p):
    """Numerical check using the full 35-column covariance map and node constraints."""
    design = np.asarray(orbit(p), dtype=float)/float(sum(p))
    a = np.vstack([operator(row) for row in design])
    gain = np.linalg.svd(a @ kernel(), compute_uv=False)[-1] / sqrt(len(design))
    require(abs(gain - sqrt(exact_orbit(p))) < 2e-14, 'measured singular gain mismatch')


def write_plan(stream, settings):
    """Exact integer recipes. Normalize a row by its total, expose rows equally."""
    from csv import writer
    rows = []
    for row in settings:
        values = tuple(map(Q, row))
        scale = lcm(*(v.denominator for v in values))
        rows.append(tuple(v.numerator * (scale // v.denominator) for v in values))
    if not rows or any(len(row) != len(AXES) or min(row) <= 0 for row in rows):
        raise ValueError('expected seven positive integer counts per preparation')
    out = writer(stream, lineterminator='\n')
    out.writerow(['setting', 'total', *(f'site_{i+1}' for i in AXES)])
    for i, row in enumerate(rows, 1):
        out.writerow([i, sum(row), *row])


if __name__ == '__main__':
    from argparse import ArgumentParser
    from pathlib import Path
    from triple_pair_design import PROPOSAL

    parser = ArgumentParser(description=__doc__)
    parser.add_argument('--export', type=Path, help='new directory for equal-exposure CSV plans')
    args = parser.parse_args()
    print('Continuous certificate', verify())
    for low in (Q(1, 100), Q(1, 1000), Q(1, 10000)):
        gain = sqrt(balanced_gain(low))
        verify_design(balanced_recipe(low))
        print('low', low, 'gain', gain, 'error multiplier', 1/gain)
    count, mass, winners, score = grid_optimum()
    print('percentage grid', count, 'spectra,', mass, 'labelled inputs')
    for p in winners:
        verify_design(p)
        print(p, 'settings', len(orbit(p)), 'gain squared', score,
              'gain', sqrt(score), 'error multiplier', 1/sqrt(score))
    if args.export:
        args.export.mkdir()
        recipe = balanced_recipe(Q(1, 1000))
        plans = {'balanced': orbit(recipe),
                 'percent': orbit(winners[0]), 'two': PROPOSAL}
        for name, rows in plans.items():
            with (args.export / f'{name}.csv').open('x', newline='') as out:
                write_plan(out, rows)
