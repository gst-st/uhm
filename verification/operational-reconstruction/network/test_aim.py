"""Compare continuation and transfer with contact trajectories and Lean."""

from functools import lru_cache
from itertools import combinations, product
import subprocess
import sys
import unittest

from test_internal_value import drive, hit, resets


START = ((0, 0, True), 0)


def coupled(g, pair):
    """The recovery switch reads the two reciprocal contacts after a push."""
    main, peer, _ = pair
    shifted = hit(main, peer)
    mutual = hit(main, shifted) != shifted and hit(shifted, main) != main
    return drive(g, mutual, pair)


def micro(g, ports, state):
    (main, peer, awake), stored = state
    if awake:
        conducts = hit(main, stored) != stored
        return drive(g, False, (main, peer, conducts)), stored
    after = coupled(g, state[0])
    if after != state[0]:
        a, b, _ = after
        load = hit(b, b)
        if load in ports and hit(a, load) != load and hit(b, load) == load:
            stored = hit(stored, stored)
    return after, stored


def path(g, ports):
    """Stop at the first stationary state or the first unprovided reset."""
    state = START
    yield state
    # With full erasure, round m takes the engagement and m+1 pushes.
    for _ in range(1 + sum(m+2 for m in range(len(g)))):
        (main, _, awake), _ = state
        if awake and main == len(g):
            return
        after = micro(g, ports, state)
        yield after
        if after == state:
            return
        state = after
    raise AssertionError(('recovery overrun', g, ports))


def masks(levels):
    for size in range(len(levels)+1):
        for ports in combinations(levels, size):
            yield frozenset(ports)


def receiver(pair, threshold):
    """One outward reading sets the mode of a fresh equal pair."""
    return threshold, threshold, hit(pair[1], threshold) != threshold


def two_changes(g, pair):
    after = coupled(g, pair)
    return after != pair and coupled(g, after) != after


def reply_search(g):
    """Maximise the worst leaf reserve. A missing binary tree scores -1."""
    @lru_cache(maxsize=None)
    def endpoints(pair, ticks):
        layer = {pair}
        for _ in range(ticks):
            layer = {drive(g, bit, z) for z in layer for bit in (False, True)}
        return layer

    @lru_cache(maxsize=None)
    def best(bank, depth):
        if not depth:
            return sum(two_changes(g, pair) for pair in bank)
        result = -1
        for ticks in range(1, 4):
            # Independent words of equal length. Keep the best adaptive
            # continuation per observed vector, then take two distinct vectors.
            scores = {}
            for child in product(*(endpoints(z, ticks) for z in bank)):
                view = tuple(z[1] for z in child)
                scores[view] = max(scores.get(view, -1), best(child, depth-1))
            if len(scores) >= 2:
                result = max(result, sorted(scores.values())[-2])
        return result

    return best


class AimChecks(unittest.TestCase):
    def test_adaptive_replies_with_reserve(self):
        pairs = tuple(product(range(3), range(3), (False, True)))
        banks = [bank for n in range(3) for bank in product(pairs, repeat=n)]
        banks.extend(product(((0, 0, True), (2, 0, False)), repeat=3))
        for prefix in resets(3):
            # Beyond level 2 use full erasure. Nine ticks and two leaf probes.
            best = reply_search(prefix + (0,)*11)
            for bank in banks:
                normal = sum(p <= m and awake == (p == m) for m, p, awake in bank)
                for depth in range(4):
                    score = best(bank, depth)
                    for reserve in range(4):
                        self.assertEqual(score >= reserve, normal >= depth+reserve,
                                         (prefix, bank, depth, reserve))
            best.cache_clear()

    def test_first_refusal_on_the_actual_path(self):
        # Seven available decisions see thresholds 2 through 6 before
        # the last choice. The terminal return can also log threshold 7.
        for g in resets(7):
            for ports in masks(range(2, len(g))):
                history = list(path(g, ports))
                time, count = 0, 0
                for m, remainder in enumerate(g):
                    self.assertEqual(history[time], ((m, m, True), count))
                    if count > m:
                        halted = ((m, m+1, False), count)
                        self.assertEqual(history[time+1:], [halted, halted])
                        self.assertGreaterEqual(len(ports), 2)
                        break
                    time += m+2-remainder
                    count += sum(remainder+2 <= t <= m+1 for t in ports)
                else:
                    self.assertEqual(len(history), time+1)
                    self.assertEqual(history[-1], ((len(g), len(g), True), count))

    def test_two_thresholds_at_erasure(self):
        for a, b in combinations(range(2, 13), 2):
            g = (0,)*(a+b+2)
            for ports in ({a, b}, {0, 1, a, b}):
                history = list(path(g, ports))
                (m, peer, awake), count = history[-1]
                self.assertEqual((m, peer, awake), (a+b-1, a+b, False))
                self.assertEqual(count, m+1)
                self.assertEqual(history[-1], history[-2])
            for ports in ({a}, {b}):
                self.assertEqual(list(path(g, ports))[-1][0], (len(g), len(g), True))

    def test_same_pair_and_elapsed_time(self):
        g = (0,)*7
        # The two sensor configurations have equal cardinality. Hold the
        # current wiring fixed after recording each prefix on a fresh copy.
        stop = sum(m+2 for m in range(4))
        left, right = (list(path(g, p))[:stop+1] for p in ({2, 3}, {3, 4}))
        self.assertEqual([s[0] for s in left], [s[0] for s in right])
        pair = (4, 4, True)
        self.assertEqual(left[-1], (pair, 5))
        self.assertEqual(right[-1], (pair, 3))
        for ports in masks(range(2, 6)):
            transfer = micro(g, ports, left[-1])[0]
            keep = micro(g, ports, right[-1])[0]
            self.assertEqual(coupled(g, transfer), transfer)
            self.assertTrue(two_changes(g, keep))
            self.assertTrue(two_changes(g, receiver(transfer, 5)))
            self.assertFalse(two_changes(g, receiver(keep, 5)))
            # Equality conducts, even though moving up once more reroutes.
            self.assertEqual(micro(g, ports, (pair, 4))[0], keep)

    def test_delay_from_indistinguishable_pair_histories(self):
        for m in range(4, 13):
            golden = None
            delays = set()
            g = (0,)*(2*m+4)
            for sensors in combinations(range(2, m+3), 2):
                state = START
                visible = [state[0]]
                # Detect readiness from the raw trajectory, without using
                # the formula for time, register contents or switch level.
                while state[0] != (m, m, True):
                    after = micro(g, sensors, state)
                    if after == state:
                        break
                    state = after
                    visible.append(state[0])
                else:
                    if golden is None:
                        golden = visible
                    self.assertEqual(visible, golden)
                    initial = state[1]
                    while True:
                        after = micro(g, {2, 3}, state)
                        if after == state:
                            break
                        state = after
                    (level, peer, awake), _ = state
                    self.assertEqual((peer, awake), (level+1, False))
                    self.assertEqual(level-m, max(0, m+1-initial))
                    delays.add(level-m)
            self.assertEqual(delays, set(range(m+2)))

    def test_conflict_until_first_return(self):
        for prefix in resets(5):
            # Extra entries cover two contacts on a receiver above the frontier.
            g = prefix + (0,)*4
            for m, remainder in enumerate(prefix):
                keep = drive(g, False, (m, m, True))
                give = drive(g, False, (m, m, False))
                self.assertTrue(two_changes(g, keep))
                self.assertEqual(coupled(g, give), give)
                for delay in range(m+2-remainder):
                    for threshold in range(m+3):
                        local = two_changes(g, receiver(keep, threshold))
                        outward = two_changes(g, receiver(give, threshold))
                        self.assertEqual(local, threshold <= remainder+delay)
                        self.assertEqual(outward, threshold <= m+1)
                        self.assertEqual(outward and not local,
                                         remainder+delay < threshold <= m+1)
                    self.assertEqual(keep[2], delay == m+1-remainder)
                    if delay < m+1-remainder:
                        keep = coupled(g, keep)
                        give = coupled(g, give)
                self.assertEqual(keep, receiver(give, m+1))

    def test_window_does_not_extrapolate(self):
        g = (0,)*6
        z = drive(g, False, (2, 2, True))
        signals = []
        for _ in range(5):
            signals.append(two_changes(g, receiver(z, 3)))
            z = coupled(g, z)
        self.assertEqual(signals, [False, False, False, True, False])


def compare_lean():
    lines = ['import ActicaAimMachine', 'import ActicaAimFork', 'open UHM.Aim',
             'def retention (g : List Nat) (i : Nat) := g[i]?.getD 0',
             'def exposed (ports : List Nat) (t : Nat) := decide (t ∈ ports)']

    def lean_pair(pair):
        return f'⟨{pair[0]}, {pair[1]}, {str(pair[2]).lower()}⟩'

    def lean_state(state):
        return f'({lean_pair(state[0])}, {state[1]})'

    steps = echoes = 0
    for g in ((0,)*5, tuple(range(5)), (0, 1, 0, 2, 1)):
        for ports in ((), (2, 3), (3, 4), (2, 3, 4, 5)):
            history = list(path(g, ports))
            args = f'(retention {list(g)}) (exposed {list(ports)})'
            for before, after in zip(history, history[1:]):
                lines.append(f'example : micro {args} {lean_state(before)} = '
                             f'{lean_state(after)} := by decide')
                steps += 1
    for m in range(3):
        for remainder in range(m+1):
            g = (0,)*m + (remainder,)
            for direction in (False, True):
                pair = drive(g, False, (m, m, direction))
                for delay in range(m+2-remainder):
                    for t in range(m+3):
                        args = f'(retention {list(g)}) {m} {delay} {t} {str(direction).lower()}'
                        lines.append(f'example : receiver {args} = '
                                     f'{lean_pair(receiver(pair, t))} := by decide')
                        echoes += 1
                    if delay < m+1-remainder:
                        pair = coupled(g, pair)
    check = subprocess.run(['lean', '-DwarningAsError=true', '--stdin'],
                           input='\n'.join(lines)+'\n', text=True, capture_output=True)
    if check.returncode:
        raise RuntimeError((check.stdout+check.stderr)[:1600])
    print(f'Lean certified {steps} physical steps and {echoes} receiver preparations')


if __name__ == '__main__' and sys.argv[1:] == ['--check-lean']:
    compare_lean()
elif __name__ == '__main__':
    unittest.main()
