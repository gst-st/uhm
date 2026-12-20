"""Independent checks on all small laws, including failures of monotonicity."""
from collections import Counter
from fractions import Fraction
from itertools import combinations, permutations, product
from unittest import TestCase, main


def trail(f, x, n):
    yield x
    for _ in range(n):
        x = f[x]
        yield x


def windows(f, a):
    # Initial entries end at their first return, not their last exit.
    for x in a:
        y = f[x]
        t = 0
        while y not in a:
            t += 1
            y = f[y]
        yield t


def reach(edges, x):
    found = {x}
    todo = [x]
    while todo:
        for y in edges[todo.pop()]:
            if y not in found:
                found.add(y)
                todo.append(y)
    return found


def table(n, bits):
    return [{y for y in range(n) if bits & (1 << (n*x+y))} for x in range(n)]


def viable(edges):
    # Greatest fixed point by deleting dead ends, with no stuttering.
    live = set(range(len(edges)))
    while True:
        smaller = {x for x in live if live & edges[x]}
        if smaller == live:
            return live
        live = smaller


def cell_averages(rows):
    return [Fraction(sum(row), len(row)) for row in rows for _ in row]


def product_order(rows):
    # exp[-N S_obs] up to the common N**N normalization.
    value = Fraction(1)
    for row in rows:
        value *= Fraction(sum(row), len(row)) ** sum(row)
    return value


def majorizes(left, right):
    def partials(seq):
        a = sorted(cell_averages(seq), reverse=True)
        return [sum(a[:k]) for k in range(1, len(a)+1)]
    return all(x >= y for x, y in zip(partials(left), partials(right), strict=True))


def deficit(rows, t):
    return sum(min(sum(max(x-t, 0) for x in row), sum(max(t-x, 0) for x in row))
               for row in rows)


class Thermal(TestCase):
    def test_admissibility_and_late_service(self):
        for bits in range(512):
            edges = table(3, bits)
            future = [reach(edges, x) for x in range(3)]
            live = viable(edges)
            via_cycles = {x for x in range(3)
                          if any(a in future[b] for a in future[x] for b in edges[a])}
            self.assertEqual(live, via_cycles)
            bounded = set(range(3))
            for _ in range(3):
                bounded = {x for x in range(3) if edges[x] & bounded}
            self.assertEqual(live, bounded)
            for x in range(3):
                for mask in range(8):
                    targets = {i for i in range(3) if mask & (1 << i)}
                    success = bool((edges[x] | targets) & live)
                    self.assertEqual(success, x in live or bool(targets & live))
                    if future[x] & targets:
                        late = all(future[y] & targets for y in future[x])
                        sinks = [y for y in future[x] if all(y in future[z] for z in future[y])]
                        self.assertTrue(sinks)
                        self.assertEqual(late, all(future[y] & targets for y in sinks))

    def test_budget_all_permutations(self):
        # Any choice of r initial states is conjugate by relabelling.
        for m in range(1, 8):
            for r in range(1, m+1):
                a = set(range(r))
                best = 0
                for f in permutations(range(m)):
                    inverse = tuple(f.index(i) for i in range(m))
                    delays = list(windows(f, a))
                    n = min(delays)
                    best = max(best, n)
                    self.assertEqual(n, min(windows(inverse, a)))
                    self.assertLessEqual(sum(delays), m-r)
                    self.assertLessEqual(n*r, m-r)
                    if n*r == m-r:
                        self.assertEqual(delays, [n]*r)
                    ends = [y for x in a for y in list(trail(f, x, n))[1:]]
                    self.assertTrue(a.isdisjoint(ends))
                    self.assertEqual(len(set(ends)), n*r)
                    for k in range(1, n+1):
                        back = sum(list(trail(f, x, k))[-1] in a for x in range(r, m))
                        self.assertEqual(back, r)
                self.assertEqual(best, (m-r)//r)

    def test_complete_words(self):
        for f in permutations(range(4)):
            g = tuple(f.index(i) for i in range(4))
            for o in product(range(3), repeat=4):
                def counts(law):
                    return Counter(tuple(o[y] for y in trail(law, x, 5)) for x in range(4))
                forward, reverse = counts(f), counts(g)
                self.assertEqual(forward, Counter({w[::-1]: v for w, v in reverse.items()}))
                volumes = Counter(o)
                for word, count in forward.items():
                    a, b = volumes[word[0]], volumes[word[-1]]
                    self.assertEqual(Fraction(count, a)/Fraction(reverse[word[::-1]], b),
                                     Fraction(b, a))

    def test_threshold_order(self):
        # Unequal cells, zeros, and all 3**4 mass assignments. Distinct
        # permutations of each multiset suffice. Check every breakpoint.
        for w in product(range(3), repeat=4):
            if sum(w) == 0:
                continue
            left = (w[:1], w[1:])
            for z in set(permutations(w)):
                right = (z[:1], z[1:])
                thresholds = set(cell_averages(left) + cell_averages(right) + list(w))
                spreads = majorizes(left, right)
                self.assertEqual(spreads, all(deficit(left, t) <= deficit(right, t)
                                              for t in thresholds))
                if spreads:
                    self.assertGreaterEqual(product_order(left), product_order(right))
                if len(set(w[1:])) == 1:
                    self.assertTrue(spreads)
                    self.assertEqual(majorizes(right, left), len(set(z[1:])) == 1)

    def test_same_sensor_opposite_sign(self):
        def step(w):
            a, b, c, d, e, f = w
            return a, b, d, c, e, f

        def read(w):
            return w[:3], w[3:]

        x, y = (4, 0, 1, 0, 2, 1), (4, 1, 0, 2, 0, 1)
        self.assertEqual(sorted(x), sorted(y))
        self.assertEqual(cell_averages(read(x)), cell_averages(read(y)))
        for w in (x, y):
            self.assertEqual(step(step(w)), w)
        self.assertLess(product_order(read(step(x))), product_order(read(x)))
        self.assertGreater(product_order(read(step(y))), product_order(read(y)))

    def test_smaller_actual_preparation(self):
        # Uniform-on-cell is essential for the reverse frequency.
        f = (1, 2, 3, 0)
        self.assertEqual(list(windows(f, {0})), [3])
        reverse = tuple(f.index(i) for i in range(4))
        self.assertEqual(sum(reverse[y] == 0 for y in [1, 2, 3]), 1)
        self.assertEqual(reverse[f[0]], 0)
        # Guarantee for one cherry-picked microstate is not a
        # guarantee on a larger initial class of the same instrument.
        self.assertEqual(min(windows(f, {0, 3})), 0)
        self.assertEqual(sorted(windows(f, {0, 3})), [0, 2])


if __name__ == '__main__':
    main()
