"""Independent enumeration of reversible agreement and finite stock renewal."""
from itertools import combinations, product
from math import prod
from unittest import TestCase, main

from test_local_arrows import replay


BITS = range(2)
PAIRS = list(product(BITS, repeat=2))
STATES = list(product(BITS, repeat=3))


def weight(ns):
    return prod(n ** n for n in ns)


def measures(row):
    # Integer form of exp(M I), numerator and denominator.
    rows = [sum(row[:4]), sum(row[4:])]
    cols = [a + b for a, b in zip(row[:4], row[4:])]
    return weight([sum(row)]) * weight(row), weight(rows) * weight(cols)


def collision(site):
    d, x, y = site
    # Elementary swap, deliberately independent of the majority formula.
    if site in ((1, 0, 0), (0, 1, 1)):
        return 1-d, 1-x, 1-y
    return site


def tick(d, tape):
    y, a, b = collision((d, *tape[0]))
    return y, tape[1:] + ((a, b),)


class Environment(TestCase):
    def test_all_small_entropy_tables(self):
        for counts in product(range(3), repeat=8):
            num, den = measures(counts)
            # A 2 x 4 matrix factors iff all its 2 x 2 minors vanish.
            factors = all(counts[i] * counts[j+4] == counts[j] * counts[i+4]
                          for i, j in combinations(range(4), 2))
            self.assertGreaterEqual(num, den)
            self.assertEqual(num == den, factors)
            perm = tuple(counts[STATES.index(collision(z))] for z in STATES)
            after, reduced = measures(perm)
            self.assertEqual(num, after)
            if factors:
                self.assertLessEqual(reduced, den)

    def test_every_flat_triple(self):
        for table in product(range(3), repeat=8):
            w = dict(zip(STATES, table))
            if any(len({sum(w[z] for z in STATES if (z[i], z[j]) == pair)
                        for pair in PAIRS}) != 1 for i, j in combinations(range(3), 2)):
                continue
            a, b = table[:2]
            self.assertTrue(all(v == (a, b)[sum(z) % 2] for z, v in w.items()))
            for hits, ready in ((2*(a+b), 2*(a+b)), (4*a, 2*(a+b)), (2*(a+b), 4*a)):
                self.assertEqual(sum(v for (x, y, e), v in w.items() if x == y), hits)
                self.assertEqual(sum(v for (x, y, e), v in w.items() if not e), ready)
                w = {(x, y ^ e, x ^ y): v for (x, y, e), v in w.items()}
            self.assertEqual([w[z] for z in STATES], list(table))

    def test_reading_and_reversibility(self):
        for z in STATES:
            self.assertEqual(collision(collision(z)), z)
            self.assertEqual(collision(z)[0], sum(z) >= 2)
        for x, y, a, b, flip in product(BITS, repeat=5):
            d = collision((x ^ y, a, b))[0]
            left = replay('ab', 'a', 'b', (False, x))[1]
            right = replay('ba' if flip else 'ab', 'a', 'b', (False, x ^ d))[1]
            self.assertEqual(left ^ right ^ flip, d)

    def test_global_optimum(self):
        # Each possible preimage of the four ready states extends to
        # a permutation. Check all 70 rather than optimizing by the gate.
        subsets = list(combinations(range(8), 4))
        for a, c, b in product(range(5), repeat=3):
            for g, d in product(range(5), repeat=2):
                row = [m*h for m in (g, d) for h in (a, c, c, b)]
                best = max(sum(row[i] for i in s) for s in subsets)
                before = sum(row[:4])
                actual = sum(m for m, z in zip(row, STATES) if not collision(z)[0])
                self.assertEqual(best > before, max(row[4:]) > min(row[:4]))
                self.assertEqual(actual - before, d*a - g*b)
                if g >= d and a >= c >= b:
                    self.assertEqual(best, max(actual, before))

    def test_complete_cycles(self):
        for n in range(1, 7):
            for tape in product(PAIRS, repeat=n):
                for start in BITS:
                    active = sum(x == y for x, y in tape)
                    expected = n * ((1-start) + tape.count((0, 0)))
                    count = 0
                    d, t = start, tape
                    for _ in range(n * (active+1)):
                        count += 1-d
                        d, t = tick(d, t)
                    self.assertEqual((d, t), (start, tape))
                    self.assertEqual(count, expected)

    def test_preloaded_first_pass(self):
        for a, c, b in ((9, 3, 1), (1, 1, 1), (0, 2, 0), (2, 0, 3), (3, 1, 0)):
            pool = dict(zip(PAIRS, (a, c, c, b)))
            for g, d in ((1, 1), (1, 0), (0, 1), (5, 2)):
                for n in range(6):
                    counts = [0, 0]
                    for tape in product(PAIRS, repeat=n):
                        m = prod(pool[h] for h in tape)
                        for s in BITS:
                            y, t = s, tape
                            for _ in range(n):
                                y, t = tick(y, t)
                            counts[y] += (g, d)[s] * m
                    u, v = counts
                    self.assertEqual(u + v, (g+d)*(a+2*c+b)**n)
                    self.assertEqual(v*a - u*b, (2*c)**n * (d*a - g*b))
                    if not a+b:
                        self.assertEqual(u, g*(2*c)**n)

    def test_equal_one_pair_marginals_do_not_reset(self):
        # A fair first pair, then an exact copy, vs two independent draws.
        def hits(tapes):
            score = 0
            for tape in tapes:
                d, t = tick(1, tape)
                score += 1-tick(d, t)[0]
            return score
        self.assertEqual(hits(product(PAIRS, repeat=2)), 6)
        self.assertEqual(hits([(h, h) for h in PAIRS] * 4), 4)
        self.assertTrue(all(tick(*tick(1, (h,)))[0] == 1 for h in PAIRS))


if __name__ == '__main__':
    main()
