"""Recover records from contacts and compare the opportunities they actually afford."""

from functools import cache
from itertools import product
import subprocess
import sys
import unittest

from test_internal_value import drive, hit


def record(i, remainder):
    """Engage from ready i. Count only shifts that leave the peer dormant."""
    main, peer, awake = drive({i: remainder}, False, (i, i, True))
    saved = peer
    count = 0
    while not awake:
        moved = hit(main, peer)
        if moved == peer:
            raise ValueError(('refused recovery', main, peer))
        peer = moved
        awake = hit(main, peer) != peer and hit(peer, main) != main
        if not awake:
            count += 1
    if (main, peer) != (i+1, i+1):
        raise AssertionError(('bad return', i, remainder, main, peer))
    return count, saved


def histories(first, stop):
    """One record per level in [first, stop), newest first."""
    return product(*(tuple(record(i, r) for r in range(i+1))
                     for i in reversed(range(first, stop))))


@cache
def offers(row):
    """Both contacts must move under this single record."""
    x, y = row
    return frozenset((u, v) for u, v in product(range(x+2), range(y+2))
                     if hit(x, u) != u and hit(y, v) != v)


def available(rows):
    return frozenset().union(*map(offers, rows))


@cache
def compare(points):
    # Remove one unit to enumerate every additional demand that can accompany
    # A or B. A missing demand on both sides imposes no condition.
    a = {(u-1, v) for u, v in points if u}
    b = {(u, v-1) for u, v in points if v}
    return b <= a, a <= b


def preferences(rows):
    return compare(available(rows))


def extend(rows):
    """Find a repair by actual contact, without the closed form for the next load."""
    if not rows or rows[0] == (0, 0):
        return (record(len(rows), 0),) + rows
    x, y = rows[0]
    forward = x > 0 and (y == 0 or y > rows[1][1])
    missing = (x-1, y+1) if forward else (x+1, y-1)
    if missing in available(rows):
        raise AssertionError('replacement already available')
    candidates = (record(len(rows), a) for a in range(len(rows)+1))
    new, = (e for e in candidates if missing in offers(e) and rows[0] not in offers(e))
    return (new,) + rows


class CriterionChecks(unittest.TestCase):
    def test_recovery(self):
        for i in range(32):
            for r in range(i+1):
                self.assertEqual(record(i, r), (i-r, r))
            for r in (i+1, i+2):
                with self.assertRaises(ValueError):
                    record(i, r)

    def test_positive_level_preference(self):
        self.assertEqual(preferences(()), (True, True))
        self.assertEqual(preferences((record(0, 0),)), (True, True))
        for m in range(1, 7):
            for rows in histories(0, m+1):
                a, b = preferences(rows)
                if a:
                    self.assertEqual((rows[0], b), ((m, 0), False), rows)
                if b:
                    self.assertEqual((rows[0], a), ((0, m), False), rows)

    def test_top_alone_is_insufficient(self):
        # (0, 2) is available, but no one record supplies (1, 1).
        rows = ((3, 0), (0, 2), (0, 1), (0, 0))
        self.assertEqual(preferences(rows), (False, False))
        self.assertEqual(preferences(tuple((y, x) for x, y in rows)), (False, False))

    def test_first_possible_reversal(self):
        # Include every older history, even when the top alone fails to
        # induce a preference. Check all lengths up to and including m.
        for m in range(1, 5):
            for side in (0, 1):
                top = record(m, m if side else 0)
                path = tuple((2*j, m-j) if side else (m-j, 2*j)
                             for j in range(m, 0, -1))
                starts = [(old, available((top,) + old)) for old in histories(0, m)]
                for k in range(m+1):
                    for extra in histories(m+1, m+k+1):
                        added = available(extra)
                        for old, prior in starts:
                            opposite = compare(prior | added)[1-side]
                            self.assertEqual(opposite, extra == path, (top, old, extra))

    def test_slope_and_clock(self):
        for m in range(1, 7):
            for rows in histories(0, m+1):
                a, b = preferences(rows)
                time = sum(x for x, _ in rows)
                if b:
                    self.assertLessEqual(time, m*m//4)
                if a:
                    self.assertGreaterEqual(time, m*(m+1)//2 - m*m//4)
        rows = ()
        next_turn = 1
        costs = (1, 2)
        for m in range(33):
            rows = extend(rows)
            if m == 0:
                self.assertEqual(available(rows), {(0, 0)})
                self.assertEqual(preferences(rows), (True, True))
                continue
            if m != next_turn:
                self.assertEqual(preferences(rows), (False, False))
                continue
            points = available(rows)
            self.assertEqual(points, {(u, v) for u, v in product(range(m+1), repeat=2)
                                                if costs[0]*u + costs[1]*v <= m})
            tests = [u+v for u, v in points
                     if ((u+1, v) in points) != ((u, v+1) in points)]
            self.assertEqual(min(tests), m//2)
            next_turn *= 2
            costs = costs[::-1]

    def test_equal_present_different_revisions(self):
        r = ((2, 1), (2, 0), (0, 1), (0, 0))
        s = ((2, 1), (1, 1), (1, 0), (0, 0))
        self.assertEqual(available(r), available(s))
        self.assertEqual(sum(x for x, _ in r), sum(x for x, _ in s))
        self.assertIn((1, 3), available(extend(r)))
        self.assertNotIn((1, 3), available(extend(s)))
        for m in range(1, 7):
            groups = {}
            for rows in histories(0, m+1):
                x, y = rows[0]
                bit = x > 0 and (y == 0 or y > rows[1][1])
                group = groups.setdefault(available(rows), {})
                future = available(extend(rows))
                self.assertEqual(group.setdefault(bit, future), future)
                self.assertNotEqual(group.get(not bit), future)

    def test_repeated_reversals(self):
        for side in (0, 1):
            rows = (record(1, side), record(0, 0))
            self.assertEqual(preferences(rows), (side == 0, side == 1))
            m = 1
            for _ in range(6):
                for j in range(1, m+1):
                    r = m-j if side else 2*j
                    rows = (record(m+j, r),) + rows
                    if j < m:
                        self.assertEqual(preferences(rows), (False, False), (side, m, j))
                side = 1-side
                m *= 2
                self.assertEqual(preferences(rows), (side == 0, side == 1), m)


def compare_lean():
    code = """
import ActicaCriterionSource
open UHM.Criterion
"""
    checks = 0
    for m in range(5):
        for rows in histories(0, m+1):
            expected = str(preferences(rows)[1]).lower()
            code += f'example : leans {list(rows)} = {expected} := by decide\n'
            code += f'example : step {list(rows)} = {list(extend(rows))} := by decide\n'
            checks += 1
    result = subprocess.run(['lean', '-DwarningAsError=true', '--stdin'],
                            input=code, text=True, capture_output=True, check=False)
    if result.returncode:
        raise RuntimeError((result.stdout + result.stderr)[:1600])
    print(f'Lean certified {checks} comparisons and as many full updates')


if __name__ == '__main__' and sys.argv[1:] == ['--check-lean']:
    compare_lean()
elif __name__ == '__main__':
    unittest.main()
