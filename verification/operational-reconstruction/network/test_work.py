"""Independent finite checks. Configurations are sets of marked sites."""
from itertools import product
from unittest import TestCase

from test_development import PORT, ROW, SITES, subsets, touch, wheel

LOAD = "r"
STATES = subsets(SITES)


def rotate(x):
    return wheel(x & SITES) | (x - SITES)


def shuttle(x):
    y = touch(x, PORT)
    if ("q" in y) != (LOAD in y):
        y ^= {"q", LOAD}
    return touch(y, PORT)


def transfer(x):
    return rotate(shuttle(x))


def reverse(x):
    for _ in range(3):
        x = rotate(x)
    return shuttle(x)


def exchange(s, keep):
    y = transfer(s) if keep else rotate(s)
    return int(LOAD in y), y & SITES


def yield_from(x, actions):
    out = 0
    for keep in actions:
        w, x = exchange(x, keep)
        out += w
    return out


def optima(n):
    # Independent of the value recurrence. Enumerate whole control words.
    words = list(product((False, True), repeat=n))
    return {x: max(yield_from(x, w) for w in words) for x in STATES}


def bits(s):
    return "".join(str(int(c in s)) for c in "abcdeq")


class Work(TestCase):
    @classmethod
    def setUpClass(cls):
        cls.cap = optima(6)

    def test_joint_motion(self):
        for x in subsets(SITES | {LOAD}):
            self.assertEqual(reverse(transfer(x)), x)
            self.assertEqual(transfer(reverse(x)), x)
            self.assertEqual(len(transfer(x)), len(x))
            if LOAD not in x:
                self.assertNotEqual(reverse(transfer(x) ^ {LOAD}), x)

    def test_certified_horizon(self):
        for x in STATES:
            for keep in [False, True]:
                w, y = exchange(x, keep)
                self.assertGreaterEqual(self.cap[x], w + self.cap[y])
            if "q" not in x:
                expected = 0 if x == ROW else max(len(x) - 1, 0)
                self.assertEqual(self.cap[x], expected)
        earlier = optima(5)
        self.assertEqual({bits(x) for x in STATES if earlier[x] < self.cap[x]},
                         {"101110", "101111", "111001"})

    def test_observation(self):
        lost = set()
        for x in STATES:
            wait = 1 if "d" in x else 3
            self.assertEqual(yield_from(x, [False]*wait + [True]*6), self.cap[x])
            w, y = exchange(x, True)
            if w + self.cap[y] < self.cap[x]:
                lost.add(bits(x))
        self.assertEqual(lost, {"001111", "111001", "111101"})
        phase = frozenset("abcdq")
        orbit = set()
        for _ in range(4):
            self.assertIn("q", phase)
            self.assertIn("q", touch(phase, PORT))
            self.assertEqual(self.cap[phase], 4)
            orbit.add(phase)
            phase = rotate(phase)
        self.assertEqual(len(orbit), 4)
        self.assertEqual(phase, frozenset("abcdq"))

    def test_net_vs_gross(self):
        source = frozenset("aq")
        self.assertNotEqual("q" in source, "q" in touch(source, PORT))
        self.assertEqual(rotate(source), source)
        self.assertEqual(self.cap[source], 0)

    def test_finite_reconstruction(self):
        # Every signed menu with at most one edge per ordered pair on two states.
        for edges in product((None, -1, 0, 1), repeat=4):
            def step(v):
                return [max([0] + [w + v[j] for j in range(2)
                                   if (w := edges[2*i+j]) is not None]) for i in range(2)]
            passive = all(w is None or w <= 0 for w in (edges[0], edges[3]))
            if None not in edges[1:3]:
                passive &= edges[1] + edges[2] <= 0
            v = step([0, 0])
            self.assertEqual(v == step(v), passive)

    def test_fixed_floor(self):
        for b in range(2, 13):
            used, denominator = 0, 1
            for n in range(80):
                self.assertEqual(used+1, denominator)
                self.assertEqual(denominator, b**n)
                grant = b*(denominator-used)-1
                self.assertGreater(grant, 0)
                used, denominator = b*used + grant, b*denominator
