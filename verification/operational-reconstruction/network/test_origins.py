"""Exact independent controls for the contact, memory and readout laws."""

from collections import Counter
from itertools import combinations, permutations, product
from math import prod
import unittest


def aligned(a, b):
    return a[0] == b[0] or a[1] == b[1]


def independent(table, x, y):
    rows, cols = Counter(), Counter()
    for (i, j), n in table.items():
        rows[i] += n
        cols[j] += n
    m = sum(table.values())
    return all(table[i, j] * m == rows[i] * cols[j] for i, j in product(x, y))


def weight(xs):
    return prod(m**m for m in Counter(xs).values())


def step(s):
    x, y, e = (v % 2 for v in s[:3])
    return tuple(v // 2 for v in s[:3]) + tuple(
        2 * v + b for v, b in zip(s[3:], (x, y ^ e, x ^ y), strict=True))


def back(s):
    x, t, d = (v % 2 for v in s[3:])
    y = x ^ d
    return tuple(2 * v + b for v, b in zip(s[:3], (x, y, y ^ t), strict=True)) + tuple(
        v // 2 for v in s[3:])


def scan(word, q):
    source = tuple(sum(z[i] << j for j, z in enumerate(word)) for i in range(3))
    s = source + q
    for _ in word:
        s = step(s)
    return s[-1]


class Origins(unittest.TestCase):
    def test_contact_classification(self):
        for m in (2, 3):
            x, y = range(2), range(m)
            cells = list(product(x, y))
            local = {tuple(product(f, g)) for f in permutations(x) for g in permutations(y)}
            if m == 2:
                local |= {tuple((j, i) for i, j in p) for p in local}
            lines = [(a, b) for a, b in combinations(cells, 2) if aligned(a, b)]
            for p in permutations(cells):
                f = dict(zip(cells, p, strict=True))
                witnesses = [(a, b) for a, b in lines if not aligned(f[a], f[b])]
                self.assertEqual(not witnesses, p in local)
                self.assertTrue(independent(Counter(p), x, y))
                for a, b in witnesses:
                    self.assertTrue(independent(Counter([a, b]), x, y))
                    self.assertFalse(independent(Counter([f[a], f[b]]), x, y))
                    for n in (1, 2, 8):
                        table = {(i, j): (n + (i in (a[0], b[0]))) * (n + (j in (a[1], b[1])))
                                 for i, j in cells}
                        self.assertTrue(independent(table, x, y))
                        self.assertFalse(independent({f[z]: t for z, t in table.items()}, x, y))

    def test_inverse_and_isolated_cell(self):
        x, y = range(2), range(3)
        cells = list(product(x, y))
        for counts in product((1, 3), repeat=len(cells)):
            table = dict(zip(cells, counts, strict=True))
            for p in permutations(cells):
                pre = dict(zip(cells, (table[z] for z in p), strict=True))
                rows = all(pre[i, 0] == pre[i, j] for i, j in cells)
                cols = all(pre[0, j] == pre[i, j] for i, j in cells)
                self.assertEqual(independent(pre, x, y), rows or cols)
                if counts.count(3) in (1, 5):
                    self.assertFalse(rows or cols)
        # Without positivity, a single occupied cell is a product.
        self.assertTrue(independent(Counter([(1, 1)]), x, y))

    def test_occupied_and_unoccupied_splits(self):
        states = range(4)
        for o in product(range(3), repeat=4):
            for f in product(states, repeat=4):
                after = tuple(o[i] for i in f)
                if any(o[i] != o[j] and after[i] == after[j] for i, j in combinations(states, 2)):
                    continue
                self.assertEqual(len(set(o)), len(set(after)))
                for xs in ((0, 0, 1), (1, 2, 2, 3), (0, 1, 2, 3)):
                    before = [o[i] for i in xs]
                    later = [after[i] for i in xs]
                    self.assertEqual(weight(before), weight(later))
        # On an occupied subset, persistence may hold just for one step.
        for first in product(range(2), repeat=4):
            for last in product(range(3), repeat=4):
                if any(first[i] != first[j] and last[i] == last[j]
                       for i, j in combinations(states, 2)):
                    continue
                for xs in ((0, 0, 1), (1, 2, 2, 3), (0, 1, 2, 3)):
                    split = any(first[i] == first[j] and last[i] != last[j]
                                for i, j in combinations(xs, 2))
                    a = weight(first[i] for i in xs)
                    b = weight(last[i] for i in xs)
                    self.assertLessEqual(b, a)
                    self.assertEqual(b < a, split)

    def test_reversal(self):
        for s in product(range(5), repeat=6):
            self.assertEqual(back(step(s)), s)
            self.assertEqual(step(back(s)), s)
            self.assertEqual(step(s)[-1] // 2, s[-1])
        for v in (0, 1, 2**127 + 1):
            for x in (0, 1):
                for y in (0, 1):
                    self.assertEqual(step((x, y, 1, 1, 1, v))[-1], 2*v + (x ^ y))

    def test_three_way_and_conditional(self):
        for a, b in product(range(4), repeat=2):
            if a + b == 0:
                continue
            joint = Counter()
            pairs = [Counter() for _ in range(3)]
            slices = [Counter(), Counter()]
            for x, y, e in product(range(2), repeat=3):
                z = step((x, y, e, 0, 0, 0))[3:]
                w = (a, b)[e]
                joint[z] += w
                for tab, key in zip(pairs, combinations(z, 2), strict=True):
                    tab[key] += w
                slices[z[-1]][x, y] += w
            self.assertEqual(len(set(joint.values())) == 1, a == b)
            for tab in pairs:
                self.assertEqual(tab, Counter(dict.fromkeys(product(range(2), repeat=2), a+b)))
            for d, tab in enumerate(slices):
                self.assertEqual(tab, Counter({(0, d): a+b, (1, 1-d): a+b}))

    def test_fixed_population_and_repetition(self):
        cells = tuple(product(range(2), repeat=3))
        q = (1, 7, 5)
        for n in range(1, 5):
            for w in ((1, 1), (3, 1), (0, 1)):
                hist = Counter()
                for word in product(cells, repeat=n):
                    hist[scan(word, q)] += prod(w[z[2]] for z in word)
                start = q[-1] << n
                self.assertEqual(hist, Counter(dict.fromkeys(
                    range(start, start + 2**n), (2*sum(w))**n)))
                copies = Counter()
                for z in cells:
                    copies[scan([z]*n, q)] += w[z[2]]
                self.assertEqual(copies, Counter({start: 2*sum(w), start+2**n-1: 2*sum(w)}))

    def test_prefix_and_diagonal(self):
        q = (3, 2, 1)
        catalogue = [(i, i*i, i+2, *q) for i in range(36)]
        word = []
        for n, s in enumerate(catalogue):
            for _ in range(n+1):
                s = step(s)
            word.append((0, 1 - s[-1] % 2, 0))
            self.assertNotEqual(scan(word, q), s[-1])
        full = scan(word, q)
        for i in range(len(word)+1):
            self.assertEqual(full >> (len(word)-i), scan(word[:i], q))


if __name__ == '__main__':
    unittest.main()
