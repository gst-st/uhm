"""Finite controls for source renewal, using the two different physical runs."""

import unittest
from functools import lru_cache
from itertools import product


def profiles(period):
    """All phase-labelled tables of the given period, including shorter cycles.

    For d >= 0 record m(a+d,a) - a - 1, constant from d=3 onward.
    The diagonal and both orders bound this entry between 0 and d.
    Command order makes each row nondecreasing. Signal order compares
    gap d to gap d-1 in the next phase, including the cyclic seam.
    At d>3 the same inequality follows by monotonicity of the next row.
    Below the diagonal, retention and adjacent refusal force m(i,j)=j.
    """
    rows = [row for row in product(*(range(d + 1) for d in range(4)))
            if list(row) == sorted(row)]
    for phases in product(rows, repeat=period):
        if all(x <= y + 1 for a, row in enumerate(phases)
               for x, y in zip(row[1:], phases[(a + 1) % period])):
            yield phases


def source(phases):
    def act(i, j):
        if i < j:
            return j
        row = phases[j % len(phases)]
        return j + 1 + row[min(i - j, len(row) - 1)]
    return act


def renewal(act, i, j, steps):
    """Return the response to the command slot and renew the other input."""
    for _ in range(steps):
        i, j = act(i, j), act(j, j)
    return i + 1 - steps


def effective(act, period):
    @lru_cache(None)
    def reply(i, j):
        return renewal(act, i, j, 1 + period * max(i - j, 0))
    return reply


def run(act, i, j, width):
    """The scale experiment returns the response to the signal slot."""
    for _ in range(width):
        i, j = act(i, i), act(i, j)
    return j


class RenewalFeedback(unittest.TestCase):
    def test_periodic_tables(self):
        counts = []
        for period in range(1, 4):
            count = 0
            for phases in profiles(period):
                count += 1
                raw = source(phases)
                reply = effective(raw, period)
                # First loss predicts the answer independently of the run.
                limit = next(d for d in range(1, 5)
                             if any(raw(a + d, a) < a + d + 1 for a in range(period)))
                for i, j in product(range(8), repeat=2):
                    result = reply(i, j)
                    self.assertEqual(result, max(j, min(i + 1, j + limit)), (phases, i, j))
                    bound = 1 + period * max(i - j, 0)
                    # Equal relative state after a whole period repeats forever.
                    for t in range(bound + 1, bound + period + 1):
                        self.assertEqual(renewal(raw, i, j, t), result, (phases, i, j, t))
                    for b in range(2, 7):
                        out = run(reply, i, j, b)
                        for s in range(2 * b + 1):
                            self.assertEqual((out + s) // b, reply((i + s) // b, (j + s) // b),
                                             (phases, i, j, b, s))
            counts.append(count)
        self.assertEqual(counts, [8, 48, 320])

    def test_raw_scale_failure(self):
        # The raw response plateaus at gap one and rises again at gap two.
        raw = source(((0, 0, 1, 1),))
        reply = effective(raw, 1)
        # Width two, origin one, initial stages (2,0).
        self.assertEqual(((run(raw, 2, 0, 2) + 1) // 2, raw(1, 0)), (2, 1))
        self.assertEqual(((run(reply, 2, 0, 2) + 1) // 2, reply(1, 0)), (1, 1))

    def test_wait_for_last_phase(self):
        # Gap one loses a step exactly once per period.
        for period in range(2, 10):
            raw = source(((0, 1),) * (period - 1) + ((0, 0),))
            self.assertEqual(renewal(raw, 1, 0, period - 1), 2)
            self.assertEqual(renewal(raw, 1, 0, period), 1)
            self.assertEqual(renewal(raw, 1, 0, 2 * period), 1)

    def test_isolated_loss(self):
        # No recurrence. A single reduction of the allowance from two to
        # one preserves both orders but separates two neighboring starts.
        for horizon in (1, 9, 100):
            def raw(i, j):
                return max(j, min(i + 1, j + (1 if j == horizon else 2)))

            self.assertEqual(renewal(raw, 1, 0, horizon), 2)
            self.assertEqual(renewal(raw, 1, 0, horizon + 1), 1)
            j = horizon
            for t in (1, horizon + 2):
                self.assertEqual(renewal(raw, j + 1, j, t), j + 1)
                self.assertEqual(renewal(raw, j + 2, j + 1, t), j + 3)


if __name__ == '__main__':
    unittest.main()
