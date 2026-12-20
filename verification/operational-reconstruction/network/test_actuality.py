"""Independent small-model searches. No Lean or Verum exports as inputs."""
from functools import reduce
from itertools import combinations, combinations_with_replacement, permutations, product
from operator import and_
import unittest


def subsets(items):
    seq = list(items)
    for n in range(len(seq) + 1):
        yield from combinations(seq, n)


def natural_orders(n):
    # Label along a linear extension. Do not count different labellings
    # as non-isomorphic orders.
    for edges in subsets(combinations(range(n), 2)):
        past = [1 << i for i in range(n)]
        for i, j in edges:
            past[j] |= 1 << i
        if all(past[i] & past[j] == past[i] for i, j in edges):
            yield past


class Actuality(unittest.TestCase):
    def test_partial_orders(self):
        n = 4
        bits = [1 << i for i in range(n)]
        masks = range(1 << n)
        selected = [[i for i, b in enumerate(bits) if b & mask] for mask in masks]
        cases = 0
        for past in natural_orders(n):
            roots = sum(b for b, prev in zip(bits, past) if b == prev)
            down = [h for h in masks if all(past[i] & h == past[i] for i in selected[h])]
            for edges in subsets(combinations_with_replacement(bits, 2)):
                cases += 1
                free = [not any(a & h and b & h for a, b in edges) for h in masks]
                good = [h for h in down if free[h]]
                maximal = {h for h in good if not any(k != h and h & k == h for k in good)}

                # Pointwise compatibility of pasts, independent of the
                # enumeration of downward closed histories above.
                possible = sum(bits[i] for i in range(n) if free[past[i]])
                rival = [sum(bits[j] for j in range(n)
                             if possible & bits[j] and not free[past[i] | past[j]])
                         for i in range(n)]
                t = [sum(bits[i] for i in selected[possible] if not rival[i] & h) for h in masks]
                self.assertEqual({h for h in masks if t[h] == h}, maximal)
                self.assertEqual(t[t[0]], reduce(and_, maximal))
                self.assertEqual(bool(possible), all(roots & h for h in maximal))
                self.assertTrue(all(t[t[t[h]]] == t[h] for h in masks))
                # All detectors and all prefixes at once. Any detector
                # hitting every completion also hits the polar of A.
                # The converse uses that each completion is its own polar.
                for h in good:
                    extensions = [k for k in maximal if k & h == h]
                    self.assertTrue(any(k & t[h] == k for k in extensions))
                    self.assertEqual(t[t[h]], reduce(and_, extensions))
        self.assertEqual(cases, 40 * 1024)

    def test_calibration(self):
        # Blank, mixed, singleton a, singleton b, aa, bb.
        flip = (0, 1, 3, 2, 5, 4)
        target = (1, 0, 2, 3, 4, 5)
        tables = [p for p in permutations(range(6))
                  if all(p[flip[x]] == flip[p[x]] for x in range(6))]
        self.assertEqual(len(tables), 16)
        self.assertEqual(sum(p[0] != 0 for p in tables), 8)
        for p in tables:
            self.assertEqual(p[0] == 1, p[1] == 0)
            if p[1] == 0:
                for i, j in product(range(-3, 4), repeat=2):
                    q = (0, i+j, i, j, 2*i, 2*j)
                    self.assertEqual(tuple(q[x] for x in p) == q,
                                     i == j == 0 or (p == target and i == -j))
        blocks = ({0, 1}, {2, 3}, {4, 5})
        for probes in subsets(range(6)):
            matching = [p for p in tables if all(p[x] == target[x] for x in probes)]
            self.assertEqual(matching == [target],
                             all(group.intersection(probes) for group in blocks))

    def test_transitive_labels(self):
        # Invariance under just a cyclic relabelling suffices.
        for k in range(1, 7):
            for counts in product(range(4), repeat=k):
                if counts[1:] + counts[:1] == counts:
                    self.assertEqual(sum(counts), counts[0] * k)
                    if 0 < sum(counts) <= 2 and k >= 2:
                        self.assertEqual(counts, (1, 1))

    def test_words(self):
        for n in range(8):
            unseen = set(product('vab', repeat=n))
            balances = set()
            while unseen:
                root = unseen.pop()
                todo = [root]
                level = root.count('a') - root.count('b')
                self.assertNotIn(level, balances)
                balances.add(level)
                while todo:
                    w = todo.pop()
                    self.assertEqual(w.count('a') - w.count('b'), level)
                    for i in range(n-1):
                        old = ''.join(w[i:i+2])
                        outcomes = {old[::-1]}
                        if old == 'vv':
                            outcomes.update(('ab', 'ba'))
                        if old in ('ab', 'ba'):
                            outcomes.add('vv')
                        for pair in outcomes:
                            nxt = w[:i] + tuple(pair) + w[i+2:]
                            if nxt in unseen:
                                unseen.remove(nxt)
                                todo.append(nxt)
            self.assertEqual(balances, set(range(-n, n+1)))


if __name__ == '__main__':
    unittest.main()
