"""Independent finite checks. These use no Lean or Verum output."""
from itertools import product
from math import gcd, lcm
import unittest


def orbit(f, x):
    history = []
    while x not in history:
        history.append(x)
        x = f[x]
    s = history.index(x)
    return s, len(history) - s


def at(f, x, n):
    for _ in range(n):
        x = f[x]
    return x


def classify(f, g, table, x, y):
    s, p = orbit(f, x)
    t, q = orbit(g, y)
    cut = max(s, t)

    def changes(i, j):
        u, v = at(f, x, i), at(g, y, j)
        return table[2*u+v] != 2*f[u]+g[v]

    early = any(changes(i, i) for i in range(cut))
    late = any((i-j) % gcd(p, q) == 0 and changes(cut+i, cut+j)
               for i in range(p) for j in range(q))
    return early or late, cut + lcm(p, q)


def compare(f, g, table, x, y):
    """Stop on repetition of the *actual pair of full states*."""
    state = 2*x + y
    seen = set()
    while (state, x, y) not in seen:
        seen.add((state, x, y))
        state, x, y = table[state], f[x], g[y]
        if state != 2*x + y:
            return len(seen)
    return None


def block_search(edges, required, start):
    """Each edge is a completed action. No implicit self-loops."""
    frontier = {start}
    for _ in range(2):
        paths = {(x, 0) for x in frontier}
        frontier = set()
        for _ in range((required.bit_count()+1)*2):
            paths = {(y, used | port) for x, used in paths
                     for src, port, y in edges if src == x}
            frontier.update(y for y, used in paths if used & required == required)
    return bool(frontier)


def recurring_component(edges, required, start):
    """Enumerate possible supports of the recurrent part directly."""
    for mask in (1, 2, 3):
        states = {i for i in (0, 1) if mask & (1 << i)}
        if start not in states and not any(x == start and y in states for x, _, y in edges):
            continue
        inside = [(x, p, y) for x, p, y in edges if x in states and y in states]
        if not inside:
            continue
        if any(x != y and not any(i == x and j == y for i, _, j in inside)
               for x in states for y in states):
            continue
        if all(not required & p or any(a == p for _, a, _ in inside) for p in (1, 2)):
            return True
    return False


class FirstContact(unittest.TestCase):
    def test_open_vs_coupled(self):
        for f, g in product(product(range(2), repeat=2), repeat=2):
            for table in product(range(4), repeat=4):
                for x, y in product(range(2), repeat=2):
                    predicted, limit = classify(f, g, table, x, y)
                    observed = compare(f, g, table, x, y)
                    self.assertEqual(predicted, observed is not None)
                    if predicted:
                        self.assertLessEqual(observed, limit)

    def test_all_relative_phases(self):
        for p, q in product(range(1, 17), repeat=2):
            for offset in range(q):
                seen = {(n % p, (n+offset) % q) for n in range(p*q)}
                self.assertEqual(len(seen), lcm(p, q))
                self.assertEqual(seen, {(i,j) for i in range(p) for j in range(q)
                                        if (j-i-offset) % gcd(p, q) == 0})

    def test_reversible_and_granted(self):
        def step(x, y, a, b):
            return 1-x, 1-y, a ^ (x*y), b ^ (x*y)

        states = list(product(range(2), repeat=4))
        self.assertEqual({step(*s) for s in states}, set(states))
        for state in states:
            x, y, a, b = state
            for supply in product(range(2), repeat=6):
                now = state
                changed = False
                for issued in supply:
                    if issued:
                        now = step(*now)
                        self.assertEqual(now[2] ^ now[3], a ^ b)
                        changed |= now[2:] != state[2:]
                self.assertEqual(changed, x == y and sum(supply) >= 2-x)

    def test_full_crossed_preparation(self):
        # Local alphabet of size three, binary lamp and binary partner.
        # Compare the first two readings with the full orbit of every pair.
        for table in product(range(6), repeat=6):
            delay = []
            for x in range(3):
                u, v = 2*x, 2*x+1
                seen = set()
                while (u,v) not in seen:
                    seen.add((u,v))
                    u, v = table[u], table[v]
                    if (u < 2) != (v < 2):
                        delay.append(len(seen))
                        break
            if delay:
                self.assertLessEqual(min(delay), 2)

    def test_async_ports(self):
        edges = list(product(range(2), (1,2), range(2)))
        # Classify each edge once as absent, quiet or effective.
        truth = {}
        for code in product(range(3), repeat=len(edges)):
            rows = tuple(e for e, c in zip(edges, code) if c)
            quiet = tuple(e for e, c in zip(edges, code) if c == 1)
            for graph in (rows, quiet):
                if graph in truth:
                    continue
                truth[graph] = set()
                for req, x in product(range(4), range(2)):
                    actual = block_search(graph, req, x)
                    self.assertEqual(actual, recurring_component(graph, req, x))
                    if actual:
                        truth[graph].add((req,x))
            self.assertTrue(truth[quiet] <= truth[rows])
        self.assertEqual(len(truth), 256)

    def test_irregular_windows(self):
        for n in range(1, 5):
            starts = range(n)
            masks = range(1 << n)
            families = [[w for w in masks if w & (1 << j)] for j in starts]
            for windows in product(*families):
                allowed = [b for b in masks if all(w & b for w in windows)]
                for a in masks:
                    self.assertEqual(all(a & b for b in allowed),
                                     any(a & w == w for w in windows))

    def test_memory(self):
        # A one-state device sees only the current bit. No false alarms
        # on the empty input rules out a later response to a lone pulse.
        for output in product(range(2), repeat=2):
            if output[0] == 0:
                self.assertFalse(any(output[u] and b for u, b in ((1,0),(0,1))))
        for bits in product(range(2), repeat=9):
            m = False
            for t, b in enumerate(bits):
                m |= bool(b)
                self.assertEqual(m, any(bits[:t+1]))


if __name__ == '__main__':
    unittest.main()
