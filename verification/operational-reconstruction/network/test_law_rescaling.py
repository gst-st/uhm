"""Exhaust the integer block law for periodic tables d(i) = p(i) - i."""

import unittest
from functools import lru_cache
from itertools import product


def block(d, b, moving, i, j):
    for _ in range(b):
        threshold = i + d[i % len(d)]
        j += j < threshold
        if moving:
            i += i < threshold
    return j


def infer(d, b, moving, phase=None):
    """Fit an arbitrary function by collecting outputs for identical inputs.

    Replacing r by r - b*x subtracts x from both macro inputs and the
    answer. Thus it suffices to test collisions at (0, y - x). Translating
    i and j by a multiple of the period and compensating in r preserves
    both inputs and the answer, so only one period of r is needed.
    For the single-phase control the period equals b, so normalizing x
    preserves the phase and leaves just one representative of r.

    With D = max |d| the initial difference j-i lies within b-1 of
    b*(y-x). At each of the first b steps the difference has changed by
    at most b-1. For y-x >= D+2 no increment of j can occur. For
    y-x <= -D-2 every step increments j. These tails also agree with
    the original one-step law, so the same window tests fixed points.
    """
    if phase is not None and len(d) != b:
        raise ValueError("the single-phase control requires period b")
    origins = range(len(d)) if phase is None else (phase,)
    radius = max(map(abs, d)) + 2
    outputs = {}
    for delta in sorted(range(-radius, radius + 1), key=abs):
        for r in origins:
            for i in range(-r, b - r):
                for j in range(b * delta - r, b * (delta + 1) - r):
                    key = (i + r) // b, (j + r) // b
                    answer = (block(d, b, moving, i, j) + r) // b
                    if outputs.setdefault(key, answer) != answer:
                        return None
    return outputs


class LawRescalingTests(unittest.TestCase):
    def test_all_phase_classification_and_fixed_points(self):
        for period in range(1, 5):
            for d in product(range(-6, 7), repeat=period):
                for b, moving in product(range(1, 6), (False, True)):
                    table = infer(d, b, moving)
                    if moving and d[0] > 0:
                        k = 1 + (d[0] - 1) // b
                        shift = 1 + b * (k - 1)
                    else:
                        k = d[0] // b
                        shift = b * k
                    case = d, b, moving
                    self.assertEqual(table is not None, d == (shift,) * period, case)
                    if table is None:
                        continue
                    radius = abs(shift) + 2
                    expected = {(0, y): y + (y < k) for y in range(-radius, radius + 1)}
                    self.assertEqual(table, expected, case)
                    # Compare the recovered map with p at every address residue.
                    fixed = all(out == delta + (delta < offset)
                                for (_, delta), out in table.items() for offset in d)
                    self.assertEqual(fixed, b == 1 or shift == 0 or
                                     (moving and shift == 1), case)

    def test_aligned_blocks_hide_a_collision(self):
        d = (0, -1)  # p(i) = 2 * floor(i/2)
        for moving in (False, True):
            aligned = infer(d, 2, moving, phase=0)
            self.assertIsNotNone(aligned)
            for (x, y), answer in aligned.items():
                self.assertEqual(answer, y + (y < x))
            # With r=1 both (1,0) and (2,0) project to (1,0).
            self.assertEqual([(block(d, 2, moving, i, 0) + 1) // 2
                              for i in (1, 2)], [0, 1])
            self.assertIsNone(infer(d, 2, moving, phase=1))
            self.assertIsNone(infer(d, 2, moving))


class LawEmergenceTests(unittest.TestCase):
    def test_rounding_and_travel(self):
        for d, moving, k, travel in [
            ((2, 1, 4), True, 1, 0), ((1, -1, 1), True, 0, 2),
            ((3, -1), False, 0, 0),
        ]:
            for b, i, j, a in product(range(1, 8), range(-5, 6), range(-6, 7), (-9, 0, 3)):
                actual = block(d, b, moving, i, j)
                total = 0
                for s in range(a, a + b):
                    u, v = (i + s) // b, (j + s) // b
                    total += abs((actual + s) // b - (v + (v < u + k)))
                self.assertEqual(total, abs(actual - max(j, min(j + b, i + k * b))))
                self.assertLessEqual(total, max(map(abs, d)) + travel)

    def test_coexisting_histories(self):
        # A stop at zero with a semi-infinite moving region. Each sweep
        # feeds the same two input bins to any candidate table.
        for b in range(1, 65):
            replies = set()
            for i in (0, 1):
                x = i
                for _ in range(b):
                    x += x < x + (x > 0)
                for s in range(-i, b - i):
                    self.assertEqual((i + s) // b, 0)
                    replies.add((x + s) // b)
            self.assertEqual(replies, {0, 1})

    def test_growth_with_depth(self):
        for b in range(1, 13):
            def run(step, leaves):
                while len(leaves) > 1:
                    leaves = [step(i, j) for i, j in zip(leaves, leaves[1:])]
                return leaves[0]

            for depth in range(2 * b + 1):
                v = list(range(-b, -b + depth + 1))
                fine = run(lambda i, j: block((2,), b, True, i, j), v)
                total = sum(abs((fine + s) // b -
                                run(lambda i, j: j + (j <= i), [(i + s) // b for i in v]))
                            for s in range(b))
                self.assertEqual(total, depth)

    def test_alternating_scale_resonance(self):
        # One operation tree for each width and height. Reuse the
        # previous command and feed its output back as the signal.
        for b in range(1, 13):
            count = 2 * b
            x = 0
            coarse = [0] * b
            for level in range(1, count + 1):
                y = level * b
                signals = [(y + s) // b for s in range(b)]
                for _ in range(level):
                    y = block((2, 1), b, True, x, y)
                    signals = [v + (v <= u) for u, v in zip(coarse, signals)]
                x, coarse = y, signals
                residual = [(x + s) // b - v for s, v in enumerate(coarse)]
                self.assertEqual(sum(map(abs, residual)), level if b % 2 else 0)

    def test_disjoint_gains_against_tree_closure(self):
        # Below and above the finite support every threshold is i+1.
        # Enumerate all ordered disjoint packings independently of the
        # tree semantics. Realize their optimum already at unit scale.
        for extra in product(range(4), repeat=4):
            def p(i):
                return i + 1 + (extra[i] if 0 <= i < len(extra) else 0)

            def gains(start):
                yield 0
                for i in range(start, len(extra)):
                    for z in range(i + 2, p(i) + 1):
                        for tail in gains(z):
                            yield z - i - 1 + tail

            cap = max(gains(0))
            top = max(map(p, range(len(extra))))
            for b in (1, 2, 3):
                @lru_cache(None)
                def execute(i, j, perturbed):
                    for _ in range(b):
                        threshold = p(i) if perturbed else i + 1
                        j += j < threshold
                        i += i < threshold
                    return j

                states = {(i, i) for i in range(-2, top + 1)}
                while True:
                    layer = {(execute(x, y, True), execute(u, v, False))
                             for (x, u), (y, v) in product(states, repeat=2)}
                    new = {(x, u) for x, u in layer if max(x, u) <= top} - states
                    if not new:
                        break
                    states.update(new)
                self.assertTrue(all(0 <= x - u <= cap for x, u in states))
                if b == 1:
                    self.assertEqual(max(x - u for x, u in states), cap, extra)


if __name__ == "__main__":
    unittest.main()
