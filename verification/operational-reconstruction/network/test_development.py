"""Independent set-of-sites model and finite controls for self-development."""
from itertools import combinations, product
from unittest import TestCase

SITES = frozenset("abcdeq")
ROW = SITES - {"q"}
PORT = frozenset("aceq")
MOVE = dict(zip("acebdq", "abcdeq"))


def subsets(sites):
    return [frozenset(s) for k in range(len(sites)+1) for s in combinations(sites, k)]


def touch(x, group):
    return x ^ group if len(x & group) == 2 else x


def wheel(x):
    # Operate on the actual wires, with no layer decoder.
    for skip in "db":
        x = touch(x, ROW - {skip})
    return frozenset(MOVE[i] for i in x)


def visit(x, sink=False):
    y = touch(x, PORT)
    if sink:
        return wheel(touch(y - {"q"}, PORT)), int("q" in y)
    return wheel(touch(y, PORT)), int("q" in x ^ y)


class Development(TestCase):
    def test_full_period_and_cost(self):
        waits = []
        for start in subsets(SITES):
            z = start
            hits = []
            for _ in range(4):
                z, paid = visit(z)
                self.assertEqual(len(z), len(start))
                self.assertEqual("q" in z, "q" in start)
                hits.append(paid)
            self.assertEqual(z, start)
            occupancy = len(ROW - start if "q" in start else start)
            self.assertEqual(any(hits), 2 <= occupancy <= 4)
            if any(hits):
                waits.append(hits.index(1)+1)
            stock = len(z)
            for _ in range(16):
                z, sent = visit(z, sink=True)
                stock -= sent
                self.assertEqual(len(z), stock)
        self.assertEqual(len(waits), 50)
        self.assertEqual(max(waits), 4)

    def test_no_three_frame_cover(self):
        pairs = set(combinations(sorted(ROW), 2))
        for width in range(1, 4):
            for frames in combinations(combinations(sorted(ROW), 3), width):
                covered = {p for triple in frames for p in combinations(triple, 2)}
                self.assertNotEqual(pairs, covered)

    def test_recurrence(self):
        # All autonomous endomaps and all output sets on up to four states.
        for size in range(1, 5):
            states = range(size)
            emits = subsets(states)
            for f in product(states, repeat=size):
                for start in states:
                    path = []
                    x = start
                    while x not in path:
                        path.append(x)
                        x = f[x]
                    loop = path[path.index(x):]
                    window = (path + loop*size)[size:2*size]
                    for outlet in emits:
                        recurrent = not outlet.isdisjoint(loop)
                        self.assertEqual(recurrent, not outlet.isdisjoint(window))
                        if len(set(f)) == size:
                            self.assertEqual(recurrent, not outlet.isdisjoint(path))

    def test_missing_address_law(self):
        # Every stage is internally compiled, signal is monotone. Loss
        # of command monotonicity alone permits the diagonal to cycle.
        def act(i, j):
            return max(0, j-1) if i % 2 else j+1

        for i in range(80):
            x = 2*i
            self.assertEqual(act(x, act(x, x)), x+2)
            self.assertEqual(act(x+1, x+1), x)
            self.assertLess(act(x+1, x), act(x, x))

    def test_incomparable(self):
        # Only equal colors are comparable. Each input is monotone on
        # comparable pairs. A non-diagonal term advances the same color.
        def act(a, x):
            i, color = x
            return (i, not color) if a[1] == color else (i+1, a[1])

        for i, b in product(range(80), (False, True)):
            z = i, b
            u = act(z, z)
            self.assertEqual(act(u, u), z)
            self.assertEqual(act(z, u), (i+1, b))
