"""Independent finite controls, including an oracle over all serializations."""
from itertools import permutations, product
from unittest import TestCase, main

from local_arrows import readings


def brute(logs, ports):
    # A complete word projects to either the raw record or its reverse.
    # No graph, inferred parity, or topological sort enters this oracle.
    events = set().union(*logs)
    allowed = set()
    for word in permutations(events):
        choices = []
        for log, pair in zip(logs, ports, strict=True):
            projection = tuple(x for x in word if x in log)
            choices.append([b for b in (False, True)
                            if projection == (log[::-1] if b else log)
                            and pair[b] >= pair[not b]])
        allowed.update(product(*choices))
    return allowed


def signals(logs, ports=None):
    return {r.reverse for r in readings(logs, ports)}


def replay(word, x, y, initial=(False, False)):
    a, b = initial
    for event in word:
        a, b = a ^ (event == x), b ^ (a and event == y)
    return a, b


class Assembly(TestCase):
    def test_against_every_serialization(self):
        pool = [w for size in range(4) for w in permutations('abc', size)]
        for logs in product(pool, repeat=3):
            for ports in ([(0, 0)] * 3, [(0, 1), (3, 3), (2, 0)]):
                rows = list(readings(logs, ports))
                self.assertEqual({r.reverse for r in rows}, brute(logs, ports), (logs, ports))
                for r in rows:
                    for log, rev in zip(logs, r.reverse, strict=True):
                        actual = log[::-1] if rev else log
                        levels = [r.depth[x] for x in actual]
                        self.assertTrue(all(a < b for a, b in zip(levels, levels[1:])))

    def test_gate_memory_and_idle_events(self):
        for word in permutations('abcdef'):
            for a in word:
                for b in word:
                    if a != b:
                        self.assertEqual(replay(word, a, b), (True, word.index(a) < word.index(b)))
        self.assertEqual(replay('ab', 'a', 'b'), replay('ba', 'a', 'b', (False, True)))

    def test_connected_obstruction(self):
        # Each pair agrees on the entire overlap, even with an external seed.
        logs = ('Oab', 'Obc', 'Oca')
        for i, j in permutations(range(3), 2):
            shared = set(logs[i]) & set(logs[j])
            self.assertEqual(len(shared), 2)
            self.assertEqual([x for x in logs[i] if x in shared],
                             [x for x in logs[j] if x in shared])
        self.assertFalse(signals(logs))
        self.assertFalse(signals(logs, [(1, 0)]*3))
        self.assertEqual(len(signals(('Oab', 'Obc', 'Oac'))), 2)

    def test_disconnected_transport_still_constrains_choices(self):
        # Three contacts on a ring leave six legal choices out of eight.
        results = signals(('ab', 'bc', 'ca'))
        self.assertEqual(len(results), 6)
        self.assertNotIn((False,)*3, results)
        self.assertNotIn((True,)*3, results)

    def test_odd_loop_and_parallel_conflict(self):
        self.assertFalse(signals(('abcd', 'cdef', 'efba')))
        self.assertFalse(signals(('abc', 'acb')))

    def test_boundary_independence_and_conflict(self):
        logs = ('Oab', 'cbO', 'Oac')
        self.assertEqual(signals(logs), {(False, True, False), (True, False, True)})
        self.assertEqual(signals(logs, [(7, 3), (0, 0), (3, 3)]), {(False, True, False)})
        self.assertFalse(signals(logs, [(7, 3), (3, 1), (0, 0)]))
        # Words from different ports can have different private lengths.
        rows = list(readings(('OxyT', 'TzO'), [(2, 0), (0, 0)]))
        self.assertEqual(rows[0].depth, dict(O=0, x=1, y=2, z=1, T=3))

    def test_echo_root_and_reversed_convention(self):
        # Construct the previous chapter's finite boundary by direct dynamics.
        for k in range(5):
            trials = 0
            returned = 0
            for tape in product((0, 0, 0, 1), repeat=4):
                spin = 0
                for t in range(2*k):
                    spin ^= tape[t % len(tape)]
                returned += int(spin == 0)
                trials += 1
            logs = ('Oab', 'cbO', 'Oac')
            count = 2 if k in (0, 4) else 1
            self.assertEqual(len(signals(logs, [(trials, returned), (0, 0), (0, 0)])), count)
            if count == 1:
                self.assertEqual(signals(logs, [(returned, trials), (0, 0), (0, 0)]),
                                 {(True, False, True)})

    def test_missing_identity_or_invalid_mass(self):
        with self.assertRaises(ValueError):
            list(readings(['ABA']))
        for ports in ([], [(1, -1)], [(1, 0.5)], [(1,)]):
            with self.assertRaises(ValueError):
                list(readings(['AB'], ports))
        self.assertEqual(list(readings([]))[0].depth, {})


if __name__ == '__main__':
    main()
