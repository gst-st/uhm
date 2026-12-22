"""Compare three tests on each ordered seed with its unordered edge orbit.

Enumerate labelled active, noncommuting permutation transport laws up to
six states. Keep repeated rows. Independently test whether row coverage
and the local interchange already make every pair of two-step effects
commute, even when equal-length words cannot bring all states together.
For arbitrary lengths iterate exact sets of effects to their first repeat.
"""
from collections import Counter
from itertools import combinations, permutations, product
from math import lcm

from check_orbit_support import catalogue, is_active, orbit_degrees, order_effect, transports


def covers_rows(table, a, b):
    """Close expressions on states before comparing observable responses."""
    states = {a, b}
    while True:
        new = {table[x][y] for x in states for y in states} - states
        if not new:
            return {table[x] for x in states} == set(table)
        states.update(new)


def meet(table):
    """Backward reachability of the diagonal with independent actors.

    Each round prepends one letter on each side. The letters may differ,
    and different starting pairs can require different numbers of rounds.
    """
    xs = range(len(table))
    good = {(x, x) for x in xs}
    pending = set(product(xs, repeat=2)) - good
    while pending:
        new = {(x, y) for x, y in pending
               if any((p[x], q[y]) in good for p in table for q in table)}
        if not new:
            return False
        good.update(new)
        pending.difference_update(new)
    return True


def effect(first, second):
    return tuple(second[x] for x in first)


def commute(p, q):
    return effect(p, q) == effect(q, p)


def all_effects_commute(table):
    effects = {effect(p, q) for p in table for q in table}
    return all(commute(u, v) for u, v in combinations(effects, 2))


def spectrum(table, global_order):
    """Return minimum positive commuting length, cycle and exact set sizes."""
    effects = frozenset({tuple(range(len(table)))})
    seen = {}
    good = []
    while effects not in seen:
        seen[effects] = len(good)
        good.append(all(commute(u, v) for u, v in combinations(effects, 2)))
        effects = frozenset(effect(f, row) for f in effects for row in table)
    start = seen[effects]
    period = len(good) - start

    def at(k):
        return good[k if k < start else start + (k - start) % period]

    # Include the repeat itself in case it is the return to length zero.
    h = next((k for k in range(1, len(good) + 1) if at(k)), None)
    if at(2) != global_order:
        raise ValueError(('two-step spectrum mismatch', table))
    even = global_order and order_effect(table)
    # Check the transient and one joint period of the measured and
    # predicted sequences. This covers every positive length.
    stop = max(start, 1) + lcm(period, h or 1, 2 if even else 1)
    for k in range(1, stop):
        if at(k) != (h is not None and k % h == 0):
            raise ValueError(('spectrum mismatch', table, h, k, start, period))
        if even and at(k) != (k % 2 == 0):
            raise ValueError(('even spectrum mismatch', table, k))
    return h, start, period, tuple(map(len, seen))


def check_pair(table, a, b, meeting, global_order):
    p, q = table[a], table[b]
    coverage = covers_rows(table, a, b)
    local = commute(effect(p, p), effect(p, q))
    # Probe the second participant after one and two applications of
    # the first. The test compares entire responses, not addresses.
    if coverage and table[p[b]] == q:
        raise ValueError(('seed response did not change', table, a, b))
    if local != (table[p[p[b]]] == q):
        raise ValueError(('return of the response disagrees with swap', table, a, b))
    if coverage and local and not global_order:
        raise ValueError(('noncommuting two-step effects', table, a, b))
    flags = coverage, meeting, local
    degrees, sizes = orbit_degrees(table, a, b)
    if len(set(degrees)) != 1:
        raise ValueError(('nonuniform orbit on a transitive table', table, a, b, degrees))
    degree = degrees[0]
    if all(flags) != (len(sizes) == 1 and degree == 2):
        raise ValueError(('criterion mismatch', table, a, b, flags, degree, sizes))
    return flags, (degree, sizes)


def response_period(table, a, b):
    """Return time of the row of b under repeated stimulation by a."""
    state = b
    for steps in range(1, len(table) + 1):
        state = table[a][state]
        if table[state] == table[b]:
            return steps
    raise ValueError(('no return under a permutation', table, a, b))


def census():
    minima = Counter()
    for n in range(1, 7):
        laws = passing = 0
        counts = Counter()
        profiles = Counter()
        aligned = Counter()
        for table in catalogue(n):
            if not (is_active(table) and order_effect(table)):
                continue
            laws += 1
            meeting = meet(table)
            global_order = all_effects_commute(table)
            profile = spectrum(table, global_order)
            profiles[profile] += 1
            minima[profile[0]] += 1
            # The square test singles out the first endpoint. Check both orders.
            any_passed = False
            for a, b in permutations(range(n), 2):
                flags, graph = check_pair(table, a, b, meeting, global_order)
                counts[flags] += 1
                any_passed |= all(flags)
                if flags[0] and meeting:
                    period = response_period(table, a, b)
                    if (period == 2) != (graph == (2, (n,))):
                        raise ValueError(('earliest response mismatch', table, a, b, graph))
                    aligned[period, graph[0]] += 1
            passing += any_passed
        accepted = counts[True, True, True]
        extra = counts[True, False, True]
        print(f'n={n} active laws with clash {laws}, with a passing seed {passing}, '
              f'passing ordered seeds {accepted}/{sum(counts.values())}, '
              f'coverage and local interchange {accepted + extra} '
              f'(including {extra} without meeting)')
        if aligned:
            print(f'n={n} coverage and meeting, by (response return, degree) {dict(aligned)}')
        for (h, start, period, sizes), count in profiles.items():
            print(f'n={n} h={h or "none"}, laws {count}, set sizes from length 0 '
                  f'{sizes}, cycle starts at {start}, period {period}')
    print(f'minimum positive commuting length for {sum(minima.values())} laws',
          {h or 'none': count for h, count in minima.items()})


def affine_controls():
    """Vary the dynamics while keeping the same carriers and reset.

    In prime size, L_x(v) = x + r(v-x) takes edge differences to r
    times themselves. L_x after the inverse of L_y translates by
    (1-r)(x-y), so all translates occur. Reversing the edge supplies
    the negatives. A response returns when the directed difference
    returns. Its period can be strictly smaller than the degree.
    """
    for n in (3, 5, 7, 11, 13):
        for r in range(2, n):
            table = tuple(tuple((x + r * (v - x)) % n for v in range(n))
                          for x in range(n))
            if not (transports(table) and is_active(table) and order_effect(table)
                    and len(set(table)) == n and meet(table)):
                raise ValueError(('invalid affine control', n, r))
            cycle = set()
            d = 1
            while d not in cycle:
                cycle.add(d)
                d = r * d % n
            degree = len(cycle | {-i % n for i in cycle})
            order_free = all_effects_commute(table)
            for a, b in permutations(range(n), 2):
                flags, graph = check_pair(table, a, b, True, order_free)
                if (not flags[0] or graph != (degree, (n,))
                        or response_period(table, a, b) != len(cycle)):
                    raise ValueError(('affine orbit mismatch', n, r, a, b, flags, graph))
            print(f'affine n={n} r={r} response return {len(cycle)}, degree {degree}')


def controls():
    # A common three-cycle has a singleton at each length. At length
    # three the initial identity set itself recurs.
    same = ((1, 2, 0),) * 3
    if spectrum(same, all_effects_commute(same)) != (1, 0, 3, (1, 1, 1)):
        raise ValueError('missed return to the initial set')
    # The seeds span only the subgroup of multiples of three.
    ring = tuple(tuple((2*x - y) % 9 for y in range(9)) for x in range(9))
    # Encode (x,s) as 3*x+s. Every step increments the second coordinate
    # of the input independently of which row acted.
    points = tuple(product(range(3), repeat=2))
    clock = tuple(tuple(3 * ((2*x - y) % 3) + (t + 1) % 3 for y, t in points)
                  for x, _ in points)
    # Each row fixes one vertex and cycles the remaining three.
    tetra = ((0, 2, 3, 1), (3, 1, 0, 2), (1, 3, 2, 0), (2, 0, 1, 3))
    cases = (
        ('row coverage', ring, 3, (False, True, True), (2, (3, 3, 3))),
        ('meeting', clock, points.index((1, 1)), (True, False, True), (4, (9,))),
        ('local interchange', tetra, 1, (True, True, False), (3, (4,))),
    )
    for name, table, b, flags, graph in cases:
        if (any(sorted(p) != list(range(len(table))) for p in table)
                or not transports(table) or not is_active(table) or not order_effect(table)):
            raise ValueError(('invalid control', name))
        global_order = all_effects_commute(table)
        result = check_pair(table, 0, b, meet(table), global_order)
        if result != (flags, graph):
            raise ValueError(('failed to isolate', name, result))
        h, start, period, sizes = spectrum(table, global_order)
        print(f'without {name}, degree {graph[0]}, component sizes {graph[1]}, '
              f'h={h}, set sizes {sizes}, cycle starts at {start}, period {period}')


if __name__ == '__main__':
    controls()
    affine_controls()
    census()
