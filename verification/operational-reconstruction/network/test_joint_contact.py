"""Independent finite controls for the closed two-register source."""

import unittest
from itertools import combinations_with_replacement, product

from test_renewal_feedback import renewal


def together(m, i, j):
    return (m(i, j), m(j, i)) == (j + 1, i + 1)


def exclusive(m, ages):
    return all(sum(together(m, i, a) for i in ages) <= 1 for a in ages)


def switching(bits, prefix):
    """Two independent schedules for delays and overshoots of neighbors."""
    def mode(i):
        if i < prefix:
            return bits[i]
        return bits[prefix + (i - prefix) % (len(bits) - prefix)]

    def reply(i, j):
        if i < j:
            return j if mode(j - 1)[0] else j + 1
        return min(i + 1, j + 1 + mode(j)[1])
    return reply


class JointContact(unittest.TestCase):
    def test_stationary_signal(self):
        # All monotone rows. The upper endpoint has its successor included
        # in the codomain. Only internal adjacent pairs are queried.
        for size in range(1, 8):
            for row in combinations_with_replacement(range(size + 1), size):
                retained = all(y >= x for x, y in enumerate(row))
                step = all((a, b) != (i, i) for i, (a, b) in enumerate(zip(row, row[1:])))
                self.assertEqual(retained, step, row)
        # If the order of signals is removed, an inversion can skip the trap.
        row = [1, 0]
        self.assertNotEqual(row[0], 0)
        self.assertLess(row[1], 1)

    def test_all_routes(self):
        # Include every synchronous table, even where signal order fails.
        # Removing the clock return as one occurrence leaves the only
        # possible first output, also when both products coincide.
        ages = range(3)
        grid = list(product(ages, repeat=2))
        mixed = [(i, j) for i, j in grid if i != j]
        witnessed = set()
        for values in product(range(4), repeat=len(mixed)):
            table = dict(zip(mixed, values))
            table.update({(i, i): i + 1 for i in ages})
            retained = all(table[i, j] >= j for i, j in grid)
            for a, b in product(range(2), repeat=2):
                out = {}
                for i, j in grid:
                    targets = (i, j)
                    pair = [table[i, targets[a]], table[j, targets[b]]]
                    if j + 1 not in pair:
                        break
                    pair.remove(j + 1)
                    out[i, j] = pair[0]
                else:
                    witnessed.add((a, b))
                    influence = any(out[i, j] != out[i, i] for i, j in grid)
                    if influence:
                        self.assertEqual((a, b), (1, 1))
                        self.assertEqual(out, table)
                    if retained:
                        self.assertEqual(influence, (a, b) == (1, 1))
        self.assertEqual(witnessed, {(0, 0), (0, 1), (1, 0), (1, 1)})

    def test_transients_and_tails(self):
        seen = set()
        cases = 0
        for prefix, period in product(range(3), range(1, 4)):
            horizon = prefix + period
            ages = range(horizon + 2)
            for bits in product(tuple(product(range(2), repeat=2)), repeat=horizon):
                raw = switching(bits, prefix)
                cases += 1
                # After one step the offset is at most one. A loss anywhere
                # in the rest of the prefix and one cycle consumes it.
                result = {(i, j): renewal(raw, i, j, horizon + 2)
                          for i, j in product(ages, repeat=2)}
                for (i, j), value in result.items():
                    self.assertEqual(value, renewal(raw, i, j, horizon + 2 + period))

                def settled(i, j):
                    return result[i, j]

                tail = False
                for s in range(prefix + 1):
                    fresh = range(s, len(ages))
                    slow, fast = (all(row[k] for row in bits[s:]) for k in range(2))
                    seen.add((slow, fast))
                    self.assertEqual(exclusive(settled, fresh), slow or fast)
                    if slow or fast:
                        self.assertTrue(exclusive(raw, fresh))
                        tail = True
                    for steps in range(1, len(ages) - s):
                        survives = (renewal(raw, s, s + 1, steps) != s + 2 or
                                    renewal(raw, s + 1, s, steps) != s + 1)
                        if survives:
                            self.assertTrue(exclusive(raw, range(s, s + steps + 1)))
                self.assertEqual(tail, any(v != j + 1 for (_, j), v in result.items()))
        self.assertEqual(cases, sum(4 ** (p + q) for p in range(3) for q in range(1, 4)))
        self.assertEqual(len(seen), 4)

    def test_old_partner_and_progress(self):
        def m(i, j):
            return 1 if j == 0 else max(i, j) + 1

        self.assertTrue(exclusive(m, range(1, 11)))
        for i in range(1, 11):
            self.assertTrue(together(m, i, 0))
            for j in range(1, 11):
                self.assertGreater(m(i, j), j)
                self.assertEqual(together(m, i, j), i == j)

    def test_distinct_raw_and_settled(self):
        # The direction of failure alternates. Two incompatible raw
        # neighbors may still be interchangeable after waiting.
        raw = switching(((1, 0), (0, 1)), 0)
        for i in range(9):
            self.assertFalse(together(raw, i, i + 1))
            for j in range(9):
                self.assertEqual(renewal(raw, i, j, 5), j + 1)

    def test_complete_raw_conflict_can_disappear(self):
        def m(i, j):
            if i < j:
                return j + (i + 1 == j and i % 2 == 1)
            return j + 1 + (j < i and j % 2 == 1)

        ages = range(20)
        self.assertTrue(exclusive(m, ages))
        for i, j in product(ages, repeat=2):
            self.assertLessEqual(m(i, j), m(i + 1, j))
            self.assertLessEqual(m(i, j), m(i, j + 1))
            self.assertEqual(renewal(m, i, j, 3), j + 1)
        self.assertNotEqual(renewal(m, 0, 2, 2), 3)


if __name__ == '__main__':
    unittest.main()
