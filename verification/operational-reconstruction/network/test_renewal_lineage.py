"""Direct finite controls for transient modes, calibration and inherited contacts."""
import unittest
from itertools import product


def table(profile):
    # The signal consumes at most the available number of increments.
    def act(i, j):
        for _ in range(1 + profile(j)):
            if j > i:
                break
            j += 1
        return j
    return act


def bench(act, i, j, elapsed):
    for _ in range(elapsed + 1):
        i, j = act(i, j), act(j, j)
    return i


def read(pulses, clocks, cut):
    label = 0
    for _ in range(pulses):
        if clocks:
            clocks -= 1
        elif label < cut:
            label += 1
    return None if clocks else label


def count(n, signals, targets, demands, supplies):
    # Enumerate every child separately. All children inherit the same mapping.
    labels = range(n + 1)
    founders = [tuple(True for _ in labels), tuple(False for _ in labels)]
    founders.extend(tuple(i == x for i in labels) for x in labels)
    census = [len(founders)]
    for want, supply in zip(demands, supplies, strict=True):
        founders = [p for p in founders if want == supply
                    for v, target in zip(signals, targets, strict=True) if p[v] == target]
        census.append(len(founders))
    return census


class Lineage(unittest.TestCase):
    def test_all_binary_transients(self):
        cases = violations = 0
        for stem in range(5):
            for period in range(1, 5):
                for phases in product((0, 1), repeat=stem + period):
                    def mode(j):
                        return phases[j if j < stem else stem + (j - stem) % period]
                    act = table(mode)
                    # The only gap on which this class can lose tracking intermittently is one.
                    last_loss = 0 in phases[:stem] and 0 not in phases[stem:]
                    cases += 1
                    violations += int(last_loss)
                    t = stem + period
                    outcomes = [bench(act, j+1, j, t) - t - j for j in range(t + 2)]
                    self.assertEqual(len(set(outcomes)) > 1, last_loss)
                    for j, y in enumerate(outcomes):
                        self.assertEqual(bench(act, j+1, j, 2*t) - 2*t - j, y)
        self.assertEqual((cases, violations), (930, 104))

    def test_opposed_and_parallel(self):
        experiments = 0
        for period in range(1, 4):
            for phases in product((0, 1), repeat=period):
                act = table(lambda j: phases[j % period])
                for n in range(6):
                    for a in range(n, n+4):
                        elapsed = period * (a+1)
                        samples = [bench(act, a+i, i, elapsed) for i in (0, 1)]
                        for k in range(n+1):
                            experiments += 1
                            pair = [read(x, elapsed, k) for x in samples]
                            raw = [read(x, 0, k) for x in samples]
                            self.assertEqual(raw, [k, k])
                            # Determine uniqueness against an independent finite menu
                            # of laws, including two larger limits above the cutoff.
                            laws = [table(lambda j, r=r: r) for r in range(n + 4)]
                            grid = list(product(range(n+5), repeat=2))
                            grids = [tuple(min(f(i, j), k) for i, j in grid) for f in laws]
                            unique = grids.count(grids[min(phases)]) == 1
                            self.assertEqual(pair[0] != pair[1], unique)
                            supply = [0]*7
                            opposed = count(n, pair, (False, True), supply, supply)
                            parallel = count(n, pair, (True, True), supply, supply)
                            for t in range(1, len(opposed)):
                                self.assertEqual(opposed[t], n+1+2**t if unique else n+3)
                                self.assertGreaterEqual(parallel[t], 2**t)
                                self.assertLessEqual(parallel[t], (n+3)*2**t)
        self.assertEqual(experiments, 1176)
        self.assertIsNone(read(6, 7, 4))

    def test_resource_failures_eliminate_all_descendants(self):
        for demands in product((0, 1), repeat=6):
            for k in range(5):
                for supply in product((0, 1), repeat=k+1):
                    sent = [supply[min(i, k)] for i in range(len(demands))]
                    census = count(k, (min(1, k), min(2, k)), (False, True), demands, sent)
                    for t, size in enumerate(census):
                        self.assertEqual(size > 0, sent[:t] == list(demands[:t]))


if __name__ == '__main__':
    unittest.main()
