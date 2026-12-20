"""Independent checks of history, irreversibility and control boundaries."""
from collections import deque
from itertools import product
from unittest import TestCase

from test_development import ROW, subsets, touch, visit


def trajectory(f, x):
    order = []
    while x not in order:
        order.append(x)
        x = f[x]
    cut = order.index(x)
    return order[:cut], order[cut:]


class FirstBoundary(TestCase):
    def test_autonomous_tables(self):
        # Exhaust all functions and binary meters on a labelled four-point set.
        states = range(4)
        for f in product(states, repeat=4):
            image = set(states)
            for _ in states:
                image = {f[x] for x in image}
            roots = set(states) - set(f)
            self.assertEqual(bool(roots), len(set(f)) < len(f))
            runs = [trajectory(f, x) for x in states]
            self.assertEqual(image, {v for _, cycle in runs for v in cycle})
            height = [len(path) for path, _ in runs]
            market = [int(x not in image) for x in states]
            for x in states:
                self.assertEqual(height[x], market[x] + height[f[x]])
                if x not in image:
                    self.assertTrue(any(x in runs[y][0] for y in roots))
                    for prefix, _ in runs:
                        if x in prefix:
                            self.assertLess(prefix.index(x) + height[x], len(f))
            admissible = set()
            for p in product(range(2), repeat=4):
                # Test passivity on actual orbits, not on reachability cuts.
                if any(sum(p[y] for y in cycle) for _, cycle in runs):
                    continue
                admissible.add(p)
                self.assertTrue(all(w <= m for w, m in zip(p, market)))
                value = [sum(p[z] for z in path) for path, _ in runs]
                for x in states:
                    self.assertEqual(value[x], p[x] + value[f[x]])
                    self.assertLessEqual(value[x], height[x])
            self.assertIn(tuple(market), admissible)
            self.assertEqual(len(admissible), 2 ** sum(market))

    def test_past_ambiguity(self):
        f = (2, 2, 3, 3)
        for k in (0, 1, 7, 10**40):
            p = (0, k, 1, 0)
            v = [sum(p[z] for z in trajectory(f, x)[0]) for x in range(4)]
            self.assertEqual(f[0], f[1])
            self.assertEqual(v, [1, 1 + k, 1, 0])

    def test_delayed_release(self):
        # Two states, one extra control. A chain of any number of waits
        # can be prepended to the paid transition without changing stock.
        menu = {1: [(1, 0), (0, 1)], 0: [(0, 0)]}
        states = {(1, 0)}
        for _ in range(100):
            states = {(t, bank + out) for s, bank in states for t, out in menu[s]}
            self.assertEqual(states, {(1, 0), (0, 1)})


CELLS = ROW | {x.upper() for x in ROW}
LINKS = tuple(map(frozenset, ("aceA", "aceC", "abBD", "ABbd")))


def actions(s):
    for active in (ROW, CELLS - ROW):
        part = frozenset(v.lower() for v in s & active)
        for keep in (False, True):
            target, signal = visit(part, keep)
            unit = signal if keep else 0  # A returned pulse pays nothing.
            if "q" in target:
                raise AssertionError("nonempty outlet")
            yield (s - active) | {v if active == ROW else v.upper() for v in target}, unit
    for link in LINKS:
        yield touch(s, link), 0


class JointStock(TestCase):
    def test_all_histories(self):
        # Compute incremental accessibility of successively smaller
        # mark counts, by reverse graph traversal from *all* endpoints.
        configs = subsets(CELLS)
        pred = {s: [] for s in configs}
        for s in configs:
            edges = list(actions(s))
            self.assertEqual(len(edges), 8)
            for t, unit in edges:
                self.assertEqual(len(s), len(t) + unit)
                pred[t].append(s)
            for link in LINKS:
                self.assertEqual(touch(touch(s, link), link), s)
        record = {}
        for m in range(11):
            queue = deque((s, 0) for s in configs if len(s) == m)
            while queue:
                t, n = queue.popleft()
                if t in record:
                    continue
                record[t] = (len(t) - m, n)
                queue.extend((s, n + 1) for s in pred[t])
        self.assertEqual(len(record), 1024)
        self.assertEqual(record[frozenset("aA")], (1, 2))
        gains = set()
        for s, (units, length) in record.items():
            self.assertEqual(units, 0 if len(s) == 10 else max(0, len(s)-1))
            self.assertLessEqual(length, 8 * units)
            local = [len(s & row) for row in (ROW, CELLS - ROW)]
            separate = sum(m-1 for m in local if 1 < m < 5)
            gains.add(units - separate)
            self.assertEqual(units > separate, len(s) < 10 and (min(local) > 0 or 5 in local))
        self.assertEqual((min(gains), max(gains)), (0, 5))
        self.assertEqual(record[ROW | {"A"}][0], 5)
