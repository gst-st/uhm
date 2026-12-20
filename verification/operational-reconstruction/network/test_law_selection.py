"""Finite checks of law selection, independent of Lean and external packages."""

import unittest
from collections import deque
from itertools import combinations, product


X = range(3)
MAPS = tuple(product(X, repeat=3))


def kernel(labels):
    return frozenset((x, y) for x, a in enumerate(labels)
                     for y, b in enumerate(labels) if a == b)


def refine(steps, report):
    """Start at report equality and retain each strict refinement."""
    levels = [kernel(report)]
    while True:
        new = frozenset((x, y) for x, y in levels[0]
                        if all((t[x], t[y]) in levels[-1] for t in steps))
        if new == levels[-1]:
            return levels
        levels.append(new)


def witness(steps, report, x, y):
    """Shortest distinguishing word. Exhaust the pair graph if none exists."""
    queue = deque([(x, y, ())])
    visited = set()
    while queue:
        a, b, word = queue.popleft()
        if report[a] != report[b]:
            return word
        if (a, b) not in visited:
            visited.add((a, b))
            for i, t in enumerate(steps):
                queue.append((t[a], t[b], word + (i,)))
    return None


def generated(steps, required):
    """Merge each new edge and propagate its images to the work list."""
    labels = list(range(len(steps[0])))
    pending = list(required)
    while pending:
        x, y = pending.pop()
        a, b = labels[x], labels[y]
        if a != b:
            labels = [a if c == b else c for c in labels]
            pending.extend((t[x], t[y]) for t in steps)
    return kernel(labels)


def quotients(steps):
    for report in product(range(2), repeat=len(steps[0])):
        rel = refine(steps, report)[-1]
        classes = tuple(min(y for i, y in rel if i == x) for x in range(len(report)))
        yield rel, classes


class LawSelectionTests(unittest.TestCase):
    def test_all_three_state_systems(self):
        partitions = {kernel(labels) for labels in MAPS}
        self.assertEqual(len(partitions), 5)
        # Diagonals and reverse copies are redundant in every equivalence.
        edges = tuple(combinations(X, 2))
        seeds = [set(s) for k in range(4) for s in combinations(edges, k)]
        for steps in product(MAPS, repeat=2):
            stable = {p for p in partitions
                      if all((t[x], t[y]) in p for x, y in p for t in steps)}
            bounds = []
            for seed in seeds:
                lower = generated(steps, seed)
                extensions = {p for p in stable if seed <= p}
                self.assertIn(lower, extensions)
                self.assertTrue(all(lower <= p for p in extensions))
                bounds.append((lower, extensions))

            for report in product(range(2), repeat=3):
                levels = refine(steps, report)
                words = {(x, y): witness(steps, report, x, y)
                         for x, y in product(X, repeat=2)}
                for depth, level in enumerate(levels):
                    self.assertEqual(level, {p for p, w in words.items()
                                             if w is None or len(w) > depth})
                upper = levels[-1]
                self.assertEqual(upper, {p for p, w in words.items() if w is None})
                faithful = {p for p in stable if all(report[x] == report[y] for x, y in p)}
                self.assertIn(upper, faithful)
                self.assertTrue(all(p <= upper for p in faithful))
                for lower, extensions in bounds:
                    solutions = extensions & faithful
                    self.assertEqual(bool(solutions), lower <= upper)
                    self.assertEqual(solutions, {p for p in stable if lower <= p <= upper})

    def test_surjective_changes_of_scale(self):
        # Enumerate every commuting pair of steps and choose reports independently.
        counts = []
        for n in (1, 2, 3):
            count = 0
            for h in product(range(n), repeat=3):
                if len(set(h)) != n:
                    continue
                lifts = [(t, u) for t in MAPS for u in product(range(n), repeat=n)
                         if all(h[t[x]] == u[h[x]] for x in X)]
                for (s, u), (t, v) in product(lifts, repeat=2):
                    scales = product(quotients((s, t)), quotients((u, v)))
                    for (fine, a), (coarse, b) in scales:
                        graph = {(a[x], b[h[x]]) for x in X}
                        pulled = {(x, y) for x, y in product(X, repeat=2)
                                  if (h[x], h[y]) in coarse}
                        # Surjectivity of h covers every coarse class.
                        descends = len(graph) == len(set(a))
                        separates = len(graph) == len(set(b))
                        self.assertEqual(descends, fine <= pulled)
                        self.assertEqual(separates, pulled <= fine)
                        self.assertEqual(descends and separates, fine == pulled)
                        count += 1
            counts.append(count)
        self.assertEqual(counts, [11664, 43200, 279936])

    def test_self_modification_requires_mixed_words(self):
        states = tuple(product(range(2), repeat=3))
        # Code 0 copies the datum, code 1 negates it. Execution writes its
        # result back into the instruction slot. Reading exposes that slot.
        run = tuple(states.index((d if c == 0 else 1 - d, d, o)) for c, d, o in states)
        read = tuple(states.index((c, d, c)) for c, d, o in states)
        report = tuple(o for c, d, o in states)
        pair = states.index((0, 0, 0)), states.index((0, 1, 0))
        y = pair[1]
        self.assertEqual((states[run[y]], run[run[y]]), ((1, 1, 0), y))
        for steps in ((run,), (read,)):
            self.assertIsNone(witness(steps, report, *pair))
            self.assertLessEqual(generated(steps, [pair]), refine(steps, report)[-1])
        both = run, read
        self.assertEqual(witness(both, report, *pair), (0, 1))
        levels = refine(both, report)
        self.assertIn(pair, levels[1])
        self.assertNotIn(pair, levels[2])
        self.assertFalse(generated(both, [pair]) <= kernel(report))

    def test_stable_partition_can_exchange_predicate_values(self):
        flip = (2, 2, 0)
        report = (0, 0, 1)
        self.assertEqual(refine((flip,), report), [kernel(report)])
        self.assertTrue(all(report[flip[x]] != report[x] for x in X))


if __name__ == "__main__":
    unittest.main()
