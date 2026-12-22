"""Finite controls for return, blind restoration and pulse-by-pulse growth.

Compute feasible sets directly by inverse images of actual words. The
controller does not see the starting phase or the time of an interruption.
Only its encoder can send initial information. The length of each word
is unrestricted. A mismatch goes to the next test in the same plan.
"""
from collections import Counter
from itertools import permutations, product

from check_contact_scale import covers_rows, meet
from check_orbit_support import catalogue, is_active, order_effect, orbit_degrees


def orbit(table, a, b):
    """Actual self-contact and receiver motion up to a repeated pair."""
    initial = (a, b)
    seen = set()
    while (a, b) not in seen:
        seen.add((a, b))
        yield b
        a, b = table[a][a], table[a][b]
    if (a, b) != initial:
        raise ValueError(('transient pair', initial, a, b))


def elapsed(table, a, b):
    states = list(orbit(table, a, b))
    # A bijection of the pair returns to the initial pair. Include that
    # final state in the scan in case no earlier alias reproduces the row.
    for i, y in enumerate(states[1:] + [b], 1):
        if table[y] == table[b]:
            return i
    raise ValueError('missing response return')


def prepend_words(table, sets):
    """Least closure under prepending one arbitrary action."""
    pending = list(sets)
    while pending:
        goal = pending.pop()
        for row in table:
            pre = frozenset(i for i, z in enumerate(row) if z in goal)
            if pre not in sets:
                pending.append(pre)
                sets.add(pre)
    return sets


def policies(table, b, limit):
    home = frozenset(i for i, row in enumerate(table) if row == table[b])
    plans = {frozenset()}
    for _ in range(limit + 1):
        # Union of success sets represents a free choice of message for
        # each phase, followed by that message's fixed continuation.
        covered = {frozenset()}
        by_messages = []
        for _ in range(limit + 1):
            by_messages.append(covered)
            covered = {w | z for w in covered for z in plans}
        yield by_messages
        plans = prepend_words(table, {home | w for w in plans}) | {frozenset()}


def feasible(table, b, states, strategies, p):
    phases = set(states[1:p])
    changed = {x for x in states if table[x] != table[b]}
    tests = 0
    for q, by_messages in enumerate(strategies):
        for m, covers in enumerate(by_messages):
            yes = any(phases <= w for w in covers)
            if yes != (p - 1 <= m * q):
                raise ValueError(('capacity', table, b, states, p, m, q))
            tests += 1
    one = strategies[1][1]
    if any(set(states) <= w for w in one):
        raise ValueError(('restored without change signal', table, b, states))
    return tests, any(changed <= w for w in one)


def descendants(table, a, b, yield_count, rounds):
    """Count actual branches. No cycle length enters this update."""
    ref = table[b]
    count = 1
    for _ in range(rounds):
        a, b = table[a][a], table[a][b]
        if table[b] == ref:
            count *= yield_count
    return count


def check():
    periods = Counter()
    witnesses = {}
    tests = laws = renewals = 0
    for size in range(2, 7):
        for table in catalogue(size):
            if not (is_active(table) and order_effect(table)):
                continue
            laws += 1
            sync = meet(table)
            cache = {}
            common = None
            for a, b in permutations(range(size), 2):
                if not covers_rows(table, a, b):
                    continue
                p = elapsed(table, a, b)
                if common is None:
                    common = p
                if p < 2 or common != p:
                    raise ValueError(('different generating periods', table, a, b, p, common))
                periods[p] += 1
                witnesses.setdefault(p, (table, a, b))
                # A renewal changes both participants, unlike self-contact.
                x, y = a, b
                seen = set()
                while (x, y) not in seen:
                    if elapsed(table, x, y) != p:
                        raise ValueError(('period changed at renewal', table, x, y))
                    seen.add((x, y))
                    x, y = y, table[y][x]
                    renewals += 1
                if b not in cache:
                    cache[b] = list(policies(table, b, size))
                count, blind = feasible(table, b, list(orbit(table, a, b)), cache[b], p)
                tests += count
                degree, parts = orbit_degrees(table, a, b)
                ring = parts == (size,) and all(d == 2 for d in degree)
                if blind != (p == 2) or (sync and blind) != ring:
                    raise ValueError(('blind repair', table, a, b, p, blind, degree, parts))
    print(laws, 'laws, generating ordered pairs by period', dict(sorted(periods.items())))
    print(renewals, 'renewal positions,', tests, 'message/check budgets')

    for (p, left), (q, right) in product(witnesses.items(), repeat=2):
        for b, c in product(range(1, 5), repeat=2):
            x = descendants(*left, b, p * q)
            y = descendants(*right, c, p * q)
            if (x, y) != (b ** q, c ** p):
                raise ValueError(('offspring', p, q, b, c, x, y))
    for yield_count in (2, 3):
        print('after 6 pulses', descendants(*witnesses[2], 2, 6),
              descendants(*witnesses[3], yield_count, 6))


if __name__ == '__main__':
    check()
