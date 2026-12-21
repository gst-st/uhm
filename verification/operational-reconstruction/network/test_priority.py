"""Check priority by firing individual feedback wires in every possible order."""

from itertools import combinations, permutations, product
import subprocess
import sys
import unittest

from test_internal_value import drive, hit


# All pairs are ordered main (true), peer (false), including wire destinations.
SIDES = (True, False)
WIRES = tuple(product(SIDES, repeat=2))


def probe(memory):
    """Return the side that refused and both loads after the reciprocal probe."""
    x, y = memory
    u, v = hit(y, x), hit(x, y)
    if u == x:
        return True, (u, v)
    if v == y:
        return False, (u, v)
    return None, (u, v)


def engage(m, remainder, chosen):
    if chosen is None:
        raise ValueError('tied probe has no unique choice')
    if chosen:
        return drive({m: remainder}, False, (m, m, True))[:2]
    return m, hit(m, m)


def terminals(wire, levels, memory):
    """Follow every enabled contact. Orders meeting at a state share its suffixes."""
    pending = [memory]
    seen = {memory}
    ends = set()
    while pending:
        x, y = pending.pop()
        moves = {(hit(s, x), y) if target else (x, hit(s, y))
                 for target, s in zip(wire, levels)}
        moves.discard((x, y))
        if not moves:
            ends.add((x, y))
        pending.extend(moves - seen)
        seen.update(moves)
    return ends


def recover(m, remainder, memory):
    """Use only primitive contacts, with outputs sampled before restoring."""
    chosen, (x, y) = probe(memory)
    if chosen is None:
        return (m, x, y)
    a, b = engage(m, remainder, chosen)
    while a != b:
        x, y = hit(b, x), hit(a, y)
        a, b = hit(b, a), hit(a, b)
    return (a, x, y)


class PriorityChecks(unittest.TestCase):
    def test_every_order(self):
        # Include ties, stale loads above both signals and unconnected targets.
        for wire, main, peer, x, y in product(WIRES, range(6), range(6), range(8), range(8)):
            levels, memory = (main, peer), (x, y)
            expected = tuple(max([old] + [s+1 for t, s in zip(wire, levels) if t == side])
                             for side, old in zip(SIDES, memory))
            self.assertEqual(terminals(wire, levels, memory), {expected},
                             (wire, levels, memory))

    def test_probe_receipt(self):
        for x, y in product(range(10), repeat=2):
            choice, after = probe((x, y))
            self.assertIs(choice, None if x == y else x > y)
            self.assertEqual(after, (x + int(x <= y), y + int(y <= x)))
        # Without the receipt even opposite choices and a tie look identical.
        for i in range(10):
            before = ((i+1, i), (i, i+1), (i, i))
            self.assertEqual({probe(pair)[1] for pair in before}, {(i+1, i+1)})
            with self.assertRaises(ValueError):
                engage(i, 0, probe((i, i))[0])

    def test_history_after_merging_wires(self):
        # Both probes leave (1, 1). Only the two distinct signals can
        # distinguish these choices once the initial receipt is gone.
        for wire in WIRES:
            outcomes = set()
            for start in ((1, 0), (0, 1)):
                chosen, after = probe(start)
                levels = engage(0, 0, chosen)
                outcomes.update(terminals(wire, levels, after))
            self.assertEqual(len(outcomes), len(set(wire)), wire)

    def test_next_conflict(self):
        for m in range(8):
            for wire, a, start in product(WIRES, range(m+1), permutations(range(m+2), 2)):
                chosen, after = probe(start)
                levels = engage(m, a, chosen)
                case = (wire, m, a, start)
                self.assertEqual(levels, (m+1, a) if chosen else (m, m+1), case)
                ends = terminals(wire, levels, after)
                self.assertEqual(len(ends), 1, case)
                final = ends.pop()
                target = wire[0] if chosen else wire[1]
                self.assertEqual(max(final), m+2, case)
                self.assertEqual(final.count(m+2), 1, case)

                # Keep memory fixed while the lagging site catches up.
                main, peer = levels
                for _ in range(m+1-a if chosen else 1):
                    self.assertNotEqual(main, peer, case)
                    main, peer = hit(peer, main), hit(main, peer)
                self.assertEqual((main, peer), (m+1, m+1), case)
                self.assertIs(probe(final)[0], target, case)

    def test_crossed_feedback_during_recovery(self):
        # Each held pair of levels gets just one pass before the peer advances.
        for m in range(12):
            for a, (y, x) in product(range(m+1), combinations(range(m+5), 2)):
                for destructive in (False, True):
                    u, v = probe((x, y))[1] if destructive else (x, y)
                    main, peer = engage(m, a, True)
                    while peer < main:
                        u, v = hit(peer, u), hit(main, v)
                        peer = hit(main, peer)
                    enough = a <= y if destructive else a < y
                    self.assertEqual(v > u, enough and x <= m+1, (m, a, x, y, destructive))

    def test_matched_interventions(self):
        for m in range(2, 15):
            for a in range(2, m+1):
                for x in range(a+1, m+2):
                    results = []
                    for y in (a-2, a-1, a):
                        self.assertIs(probe((x, y))[0], True)
                        level, u, v = recover(m, a, (x, y))
                        self.assertEqual(level, m+1)
                        results.append(probe((u, v))[0])
                    self.assertEqual(results, [True, None, False])

    def test_contraction(self):
        for m in range(9):
            for a, old in product(range(m+1), permutations(range(m+2), 2)):
                level, x, y = recover(m, a, old)
                self.assertEqual(level, m+1)
                if x == y:
                    self.assertEqual(recover(level, 0, (x, y)), (level, x+1, y+1))
                elif probe((x, y))[0] == probe(old)[0]:
                    self.assertLess(abs(x-y), abs(old[0]-old[1]))
                else:
                    self.assertEqual(sorted((x, y)), [level, level+1])
                    for r in range(level+1):
                        self.assertEqual(recover(level, r, (x, y)), (level+1, y+1, x+1))

    def test_gap_attained(self):
        for m in range(1, 13):
            for y, x in combinations(range(m+1), 2):
                z = (m, x, y)
                for j in range(x-y):
                    self.assertIs(probe(z[1:])[0], True)
                    z = recover(z[0], z[0], z[1:])
                    self.assertEqual(z, (m+j+1, x+j+1, y+2*(j+1)))
                self.assertIsNone(probe(z[1:])[0])

    def test_limits_of_reversal(self):
        cross = (False, True)
        levels = engage(2, 2, True)
        _, after = probe((3, 0))
        self.assertEqual(terminals(cross, levels, after), {(3, 4)})
        # A single pass leaves the old choice ahead. Dropping its outgoing
        # contact entirely leaves the other memory at its post-probe load.
        once = hit(levels[1], after[0]), hit(levels[0], after[1])
        self.assertIs(probe(once)[0], True)
        self.assertEqual(terminals(cross[1:], levels[1:], after), {(3, 1)})
        # Re-arming before feedback loses the difference between the signals.
        self.assertEqual(terminals(cross, (3, 3), after), {(4, 4)})
        # A reset above the spent level can erase the same distinction.
        self.assertEqual(terminals(cross, engage(2, 3, True), after), {(4, 4)})
        # One level beyond the old bound permits a tie, two preserve the winner.
        for x, expected in ((4, None), (5, True)):
            _, stale = probe((x, 0))
            final, = terminals(cross, levels, stale)
            self.assertIs(probe(final)[0], expected)


def compare_lean():
    code = """
import ActicaPriorityLimit
open UHM.Priority
"""
    checks = 0
    for wire, main, peer, x, y in product(WIRES, range(3), range(3), range(3), range(3)):
        a, b = wire
        route = f'(fun s => if s then {a} else {b})'.lower()
        expected, = terminals(wire, (main, peer), (x, y))
        args = f'{route} {main} {peer} {x} {y}'
        code += f'example : settle {args} = {expected} := by decide\n'
        checks += 1
    coupled = 0
    for m in range(4):
        for a, x, y in product(range(m+1), range(m+3), range(m+3)):
            level, u, v = recover(m, a, (x, y))
            code += (f'example : coupledTurn (fun _ => {a}) ⟨{m},{x},{y}⟩ = '
                     f'⟨{level},{u},{v}⟩ := by decide\n')
            coupled += 1
    result = subprocess.run(['lean', '-DwarningAsError=true', '--stdin'],
                            input=code, text=True, capture_output=True, check=False)
    if result.returncode:
        raise RuntimeError((result.stdout + result.stderr)[:1600])
    print(f'Lean certified {checks} feedback closures and {coupled} coupled returns')


if __name__ == '__main__' and sys.argv[1:] == ['--check-lean']:
    compare_lean()
elif __name__ == '__main__':
    unittest.main()
