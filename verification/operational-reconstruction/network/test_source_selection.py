"""Independent finite controls for the two stages of source selection."""
import unittest
from itertools import product


def partitions(size):
    """All equal-report relations, each given canonical names in order of discovery."""
    if size == 1:
        yield (0,)
        return
    for prior in partitions(size - 1):
        for last in range(max(prior) + 2):
            yield prior + (last,)


def factors(port, code):
    values = {}
    return all(values.setdefault(x, y) == y for x, y in zip(port, code))


def well_defined(code, operation):
    # The capped chain includes its stationary terminal state.
    size = len(code)
    transition, table = {}, {}
    for i, a in enumerate(code):
        step = code[min(i + 1, size - 1)]
        if transition.setdefault(a, step) != step:
            return False
        for j, b in enumerate(code):
            result = code[min(operation(i, j), size - 1)]
            if table.setdefault((a, b), result) != result:
                return False
    return True


def movement(limit):
    # Advance the stalled signal by zero, or take the available steps
    # one by one until the command or the allowance runs out.
    def act(command, signal):
        for _ in range(limit):
            if signal > command:
                break
            signal += 1
        return signal
    return act


def max_move(i, j):
    return max(j, i + 1)


def run(act, i, j, width):
    for _ in range(width):
        i, j = act(i, i), act(i, j)
    return j


def common_options(code, masks):
    # Work directly with feasible sets for each report, ignoring the stage index.
    groups = {}
    for value, allowed in zip(code, masks):
        remaining = groups.get(value, allowed) & allowed
        if not remaining:
            return False
        groups[value] = remaining
    return True


class Selection(unittest.TestCase):
    def test_all_partitions(self):
        count = 0
        for size in range(1, 7):
            cuts = {tuple(min(i, k) for i in range(size)) for k in range(size)}
            reports = list(partitions(size))
            count += len(reports)
            for act in [max_move, *map(movement, range(1, size + 2))]:
                actual = {c for c in reports if well_defined(c, act)}
                self.assertEqual(actual, cuts)
        self.assertEqual(count, 278)

    def test_joint_resource_and_port(self):
        count = 0
        for size in range(1, 7):
            # Keep all valid congruences found by direct substitution.
            reports = [c for c in partitions(size) if well_defined(c, movement(1))]
            for masks in product(range(1, 8), repeat=size):
                count += 1
                actual = {max(c) for c in reports if common_options(c, masks)}
                expected = set()
                for token in (1, 2, 4):
                    first = 1 + max((i for i, mask in enumerate(masks)
                                     if not mask & token), default=-1)
                    expected.update(range(first, size))
                self.assertEqual(actual, expected)
            # Intersect with sensor access independently for every possible port.
            for raw in partitions(size):
                visible = {max(c) for c in reports if factors(raw, c)}
                earliest = next((i for i, x in enumerate(raw) if x in raw[i+1:]), size - 1)
                self.assertEqual(visible, set(range(earliest + 1)))
        self.assertEqual(count, 137256)

    def test_single_trial_and_ambiguity(self):
        for k in range(10):
            # Always include distinct alternatives above the last readable level.
            models = list(map(movement, range(1, k + 4))) + [max_move]
            states = range(k + 5)
            tables = [tuple(min(f(i, j), k) for i, j in product(states, repeat=2))
                      for f in models]
            trials = [min(f(k, 0), k) for f in models]
            for a, b in product(range(len(models)), repeat=2):
                self.assertEqual(tables[a] == tables[b], trials[a] == trials[b])
            for idx, f in enumerate(models):
                self.assertEqual(tables.count(tables[idx]) == 1, f(k, 0) < k)

    def test_live_exclusion(self):
        # Check the selector against the actual tables of all competitors
        # and the verbatim resource demands, with no a priori cutoff choice.
        for n in range(6):
            models = list(map(movement, range(1, n + 3))) + [max_move]
            states = range(n + 4)
            rows = [[tuple(min(f(i, j), k) for i, j in product(states, repeat=2))
                     for f in models] for k in range(n + 1)]
            for a in product(range(2), repeat=n + 2):
                for idx, f in enumerate(models):
                    bound = min(f(n, 0), n) + 1
                    for t, demand in enumerate(a):
                        if t and demand != a[t - 1]:
                            bound = max(bound, t)
                        for k, tables in enumerate(rows):
                            identifiable = tables.count(tables[idx]) == 1
                            code = [min(i, k) for i in range(t + 1)]
                            feasible = factors(code, a[:t + 1])
                            self.assertEqual(bound <= k, feasible and identifiable)

    def test_moving_origins(self):
        def copy(i, j):
            return i + 1

        for b in range(2, 9):
            for phase in range(b):
                def read(i):
                    return (i + phase) // b
                base = sum(map(read, range(b)))
                for i in range(3*b):
                    self.assertEqual(sum(read(i+s) for s in range(b)) - base, i)
            for act in [max_move, copy, *map(movement, range(1, 6))]:
                for i, j in product(range(2*b + 1), repeat=2):
                    out = run(act, i, j, b)
                    for s in range(2*b + 1):
                        self.assertEqual((out+s)//b, act((i+s)//b, (j+s)//b))
        self.assertLess(copy(0, 2), 2)
        # Check parity on the infinite operation via representatives, without capping.
        for i, j in product(range(8), repeat=2):
            self.assertEqual(copy(i, j) % 2, copy(i % 2, j % 2) % 2)

    def test_non_threshold_controls(self):
        def gap(i, j):
            return j + int(j <= i or j == i + 2)

        def ordered(i, j):
            slot = j if j < 2 else 0 if j == 2 else j - 1
            return j + int(slot <= i)

        for act in gap, ordered:
            self.assertEqual((act(0, 1), act(0, 2)), (1, 3))
            for b in range(2, 12):
                self.assertTrue(any((run(act, i, j, b) + s)//b != act((i+s)//b, (j+s)//b)
                                    for i, j, s in product(range(2*b+1), repeat=3)))


if __name__ == '__main__':
    unittest.main()
