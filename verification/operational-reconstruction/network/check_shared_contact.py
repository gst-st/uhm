"""Independent finite controls for lost phase, a shared place and clock exchange."""
from itertools import combinations, combinations_with_replacement, permutations, product
from math import lcm

from check_contact_scale import covers_rows
from check_orbit_support import catalogue, is_active, order_effect
from check_response_return import elapsed, orbit


def stream(table, a, b, ticks):
    home = table[b]
    trace = []
    for _ in range(ticks):
        a, b = table[a][a], table[a][b]
        trace.append(table[b] == home)
    return tuple(trace)


def recover(table, a, b, changed, tests):
    """Executable words, including full skipped turns, on the actual carriers."""
    p = len(changed) + 1
    hits = set()
    for phase, x in enumerate(changed, 1):
        debt = 0
        for guess in tests:
            for _ in range(debt + p - guess):
                x = table[a][x]
            if table[x] == table[b]:
                hits.add(phase)
                break
            debt = guess
    return hits


def panels(ticks):
    traces = {}
    pairs = schedules = 0
    for size in range(2, 7):
        for table in catalogue(size):
            if not is_active(table) or not order_effect(table):
                continue
            for a, b in permutations(range(size), 2):
                if not covers_rows(table, a, b):
                    continue
                p = elapsed(table, a, b)
                trace = stream(table, a, b, ticks)
                if p > ticks or traces.setdefault(p, trace) != trace:
                    raise ValueError(('unequal traces', table, a, b))
                phases = list(orbit(table, a, b))[1:p]
                for k in range(p):
                    for order in permutations(range(1, p), k):
                        if recover(table, a, b, phases, order) != set(order):
                            raise ValueError(('schedule', table, a, b, order))
                        schedules += 1
                pairs += 1
    if not traces:
        raise ValueError('no observable periods')
    print('Generating pairs', pairs, 'ordered schedules', schedules)
    return traces


def grants(free, x, y):
    delta = 0
    for open_site, u, v in zip(free, x, y, strict=True):
        # No discriminator between simultaneous requests.
        if open_site and u != v:
            delta += 1 if u else -1
        yield delta


def shared(ticks):
    traces = panels(ticks)
    masks = periodic = 0
    for p, x in traces.items():
        for q, y in traces.items():
            robust = True
            for free in product((False, True), repeat=ticks):
                actual = list(grants(free, x, y))
                if min(actual) < 0:
                    robust = False
                masks += 1
            if robust != (q % p == 0):
                raise ValueError(('dominance', x, y))
            for d, z in traces.items():
                for n, delta in enumerate(grants(z, x, y), 1):
                    if delta != n // lcm(d, p) - n // lcm(d, q):
                        raise ValueError(('periodic', d, p, q, n))
                    periodic += 1
    print('Supply masks', masks, 'endogenous prefixes', periodic)


def weights():
    # Independently optimize a binary display over actual time-ordered checks.
    table = tuple(tuple((2*x-a) % 31 for x in range(31)) for a in range(31))
    phases = list(orbit(table, 0, 1))[1:]
    if len(phases) != 4:
        raise ValueError('wrong dial')
    scores = []
    for column in product(range(3), repeat=4):
        other = tuple(2-v for v in column)
        profile = []
        for q in range(5):
            # Checkpoints within the first cycle suffice for the optimum.
            def best(w):
                return max(sum(w[i] for i, x in enumerate(phases)
                               if any(pow(2, t, 31)*x % 31 == 1 for t in visits))
                           for visits in combinations(range(1, 5), q))
            score = best(column) + best(other)
            if score != sum(sum(sorted(w, reverse=True)[:q]) for w in (column, other)):
                raise ValueError(('mass', column, q))
            profile.append(score)
        scores.append((column, profile))
    for (u, a), (v, b) in product(scores, repeat=2):
        tv = sum(abs(x-y) for x, y in zip(u, v))
        delta = [x-y for x, y in zip(a, b)]
        if any(abs(d) > tv for d in delta) or any(abs(x-y) > tv for x, y in zip(delta, delta[1:])):
            raise ValueError(('variation', u, v))
    print('Binary channels', len(scores), 'pairs', len(scores)**2)


def clocks(max_tick):
    # Enumerate positive one-way delays, independently of the rectangle criterion.
    boxes = list(combinations_with_replacement(range(2, max_tick+1), 2))
    possible = {(a+c, a+d, b+c, b+d) for a, b, c, d in product(range(1, max_tick), repeat=4)
                if max(a, b) + max(c, d) <= max_tick}
    feasible = set()
    common = set()
    for times in possible:
        for box in product(*[[w for w in boxes if w[0] <= t <= w[1]] for t in times]):
            feasible.add(box)
            if len(set(times)) == 1:
                common.add(box)
    for box in product(boxes, repeat=4):
        (a, A), (b, B), (c, C), (d, D) = box
        if ((box in feasible) != (a+d <= B+C and b+c <= A+D) or
                (box in common) != (max(a, b, c, d) <= min(A, B, C, D))):
            raise ValueError(('clock', box))
    print('Clock boxes', len(boxes)**4, 'additive', len(feasible), 'common', len(common))


if __name__ == '__main__':
    shared(12)
    weights()
    clocks(6)
