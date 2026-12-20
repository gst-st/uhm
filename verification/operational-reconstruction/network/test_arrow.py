"""Exhaustive finite checks, independent of the proof encodings."""
from collections import Counter
from itertools import combinations, permutations, product
import unittest


def reachable(start, edges):
    seen = {start}
    todo = [start]
    while todo:
        x = todo.pop()
        for y in edges[x]:
            if y not in seen:
                seen.add(y)
                todo.append(y)
    return seen


def orbit(f, x):
    path = []
    while x not in path:
        path.append(x)
        x = f[x]
    return path, path.index(x)


def classify(step, offer):
    # An adversary can wait out a finite prefix, then offer exactly
    # on recurrent gaps. Such a run exists iff a gap edge after a
    # pulse lies on a reachable cycle. No bound on the delay.
    before = reachable(0, {x: [step[2*x]] for x in range(2)})
    sound = not any(offer[2*x] for x in before)
    edges = {x: step[2*x:2*x+2] for x in range(2)}
    future = [reachable(x, edges) for x in range(2)]
    after = set().union(*(future[step[2*x+1]] for x in before))
    failure = any(not offer[2*x+b] and x in future[step[2*x+b]]
                  for x in after for b in range(2))
    return sound, not failure, before, after


def longest_reuse(p, m, slots):
    # Enumerate individual permutation cycles from each allowed
    # input, stopping at the first observed false value. The cycle of
    # every initially false point returns in at most len(p) steps.
    states = [b*m+j for b in range(2) for j in slots]
    for t in range(len(p)):
        states = [p[x] for x in states]
        if min(states) < m:
            return t
    raise AssertionError("a permutation failed to return")


class Arrow(unittest.TestCase):
    def test_all_binary_gates(self):
        valid = []
        for step, offer in product(product(range(2), repeat=4), repeat=2):
            sound, reliable, before, after = classify(step, offer)
            if not (sound and reliable):
                continue
            valid.append((step, offer))
            self.assertTrue(before.isdisjoint(after))
            off = step[::2]
            due = [any(offer[2*y] for y in orbit(off, x)[0]) for x in range(2)]
            for x in before | after:
                self.assertEqual(due[x], x in after)
                for b in range(2):
                    self.assertEqual(due[step[2*x+b]], due[x] or b)
            self.assertEqual(step[1], step[3])
        # A pulse may be offered immediately or starting one step later.
        self.assertEqual(set(valid), {((0, 1, 1, 1), (0, b, 1, 1)) for b in range(2)})

    def test_same_pending_update_is_insufficient(self):
        # It stores the bit but never offers on a repeated request.
        step = (0, 1, 1, 1)
        self.assertEqual(classify(step, (0, 1, 1, 0))[:2], (True, False))
        self.assertEqual(classify((0, 1, 1, 0), (0, 1, 1, 1))[:2], (True, False))

    def test_last_prestate(self):
        for f in product(range(4), repeat=4):
            states, cycle = orbit(f, 0)
            # Explore the whole future from the successor of each
            # tested state, including a complete lap of any loop.
            path = states + states[cycle:]
            for i, x in enumerate(path):
                before = set(path[:i+1])
                after = reachable(f[x], [(y,) for y in f])
                self.assertEqual(before.isdisjoint(after), i < cycle)
                self.assertEqual(i < cycle, x not in after)

    def test_observation_can_invent_returns(self):
        hidden = 0
        for mask in range(1 << 9):
            graph = {x: [y for y in range(3) if (mask >> (3*x+y)) & 1]
                     for x in range(3)}
            for obs in product(range(2), repeat=3):
                edges = {v: set() for v in range(2)}
                for x in graph:
                    edges[obs[x]].update(obs[y] for y in graph[x])
                reaches = [reachable(v, edges) for v in edges]
                rank = [sum(v in future for future in reaches) for v in edges]
                marks = [p for p in product(range(2), repeat=2)
                         if all(p[obs[x]] <= p[obs[y]] for x in graph for y in graph[x])]
                for x in graph:
                    for y in reachable(x, graph):
                        a, b = obs[x], obs[y]
                        visible = any(p[a] < p[b] for p in marks)
                        self.assertEqual(visible, a not in reaches[b])
                        self.assertEqual(visible, rank[a] < rank[b])
                        if not visible and a != b and x not in reachable(y, graph):
                            hidden += 1
        self.assertGreater(hidden, 0)

    def test_ring_boundary(self):
        for n in range(8):
            for word in product(range(2), repeat=n+2):
                reg = 0
                for k, bit in enumerate(word):
                    count = sum(word[:k])
                    if count <= n:
                        self.assertEqual(reg, count)
                        self.assertEqual(bool(reg or bit), any(word[:k+1]))
                    prev = reg
                    reg = (reg + bit) % (n+1)
                    self.assertEqual((reg-bit) % (n+1), prev)
                    if sum(word[:k+1]) == n+1:
                        self.assertEqual(reg, 0)

    def test_one_use(self):
        # Read the induced visible map from each permutation without
        # choosing an embedding or extending a partial injection.
        for n, m in [(2, 1), (2, 2), (2, 3), (3, 2)]:
            for r in range(1, m+1):
                actual = set()
                for p in permutations(range(n*m)):
                    images = [set(v//m for v in p[x*m:x*m+r]) for x in range(n)]
                    if all(len(row) == 1 for row in images):
                        actual.add(tuple(row.pop() for row in images))
                expected = {f for f in product(range(n), repeat=n)
                            if max(Counter(f).values())*r <= m}
                self.assertEqual(actual, expected)

    def test_reuse_without_reset(self):
        for m in range(1, 5):
            for r in range(1, m+1):
                # Any set of r labels is conjugate by renaming the
                # environment. Include nonconsecutive preparations too.
                for slots in combinations(range(m), r):
                    best = max(longest_reuse(p, m, slots)
                               for p in permutations(range(2*m)))
                    self.assertEqual(best, m//r-1)


if __name__ == "__main__":
    unittest.main()
