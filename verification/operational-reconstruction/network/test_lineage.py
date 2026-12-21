"""Independent forward checks for signed inheritance, with integer counts only."""
from collections import Counter
from itertools import combinations, permutations, product
from unittest import TestCase, main

from local_arrows import readings
from test_local_arrows import replay


SITES = range(3)
STATES = list(product(range(2), repeat=3))
GOOD = {r.reverse for r in readings(('Oab', 'cbO', 'Oac'))}


def contact(x, ticket):
    sender, recipient, sign = ticket
    y = list(x)
    y[recipient] = x[sender] ^ sign
    return tuple(y)


def recurrent(states, edges):
    """All vertices in terminal components, using forward reachability."""
    paths = {x: edges[x] | {x} for x in states}
    for pivot in states:
        for x in states:
            if pivot in paths[x]:
                paths[x].update(paths[pivot])
    return {x for x in states if all(x in paths[y] for y in paths[x])}


def ancestors_meet(menu):
    """Close the diagonal backwards, independently of the field values."""
    merged = {(i, i) for i in SITES}
    while True:
        add = set()
        for u, v, _ in menu:
            parent = [u if i == v else i for i in SITES]
            add.update((i, j) for i, j in product(SITES, repeat=2)
                       if (parent[i], parent[j]) in merged)
        if add <= merged:
            return len(merged) == len(SITES) ** 2
        merged.update(add)


class Lineage(TestCase):
    def test_gate_birth_and_transfer(self):
        # All eight local conventions and all 64 preparations. Each site
        # has its own extra, irrelevant encounter in a different position.
        cells = list(product(range(2), repeat=2))
        for mask in STATES:
            logs = [w[::-1] if rev else w for w, rev in zip(('xab', 'ayb', 'abz'), mask)]
            legal = {r.reverse for r in readings(logs)}
            for initial in product(cells, repeat=3):
                y = tuple(replay(w, 'a', 'b', c)[1]
                          for w, c in zip(logs, initial, strict=True))
                self.assertEqual(y in legal, len({x ^ z for x, z in initial}) == 1)
            for p in legal:
                for i, j in permutations(SITES, 2):
                    first = replay(logs[i], 'a', 'b', (False, p[i]))[1]
                    self.assertEqual(replay(logs[j], 'a', 'b', (False, first))[1], p[j])

    def test_arity(self):
        pairs = list(product(range(2), repeat=2))
        gates = [g for g in product(range(2), repeat=4)
                 if all(g[3-i] == 1-val for i, val in enumerate(g))]
        self.assertEqual(set(gates), {tuple(x[j] ^ flip for x in pairs)
                                      for j, flip in pairs})
        for gate in gates:
            for (u, v), y in zip(pairs, gate, strict=True):
                self.assertEqual(y == gate[2*v+u], u == v)
        for i in SITES:
            self.assertTrue(any((sum(x) >= 2) != x[i] for x in STATES))

    def test_all_signed_maps(self):
        p = (0, 1, 0)
        self.assertEqual(GOOD, {p, (1, 0, 1)})
        self.assertFalse(list(readings(('Oab', 'Obc', 'Oca'))))
        for parents in product(SITES, repeat=3):
            lost = set(SITES) - set(parents)
            for mask in STATES:
                observed = Counter()
                device = set()
                for x in STATES:
                    y = tuple(x[parents[i]] ^ mask[i] for i in SITES)
                    observed[y] += 1
                    device.add((y, tuple(x[i] for i in sorted(lost))))
                self.assertEqual(len(device), len(STATES))
                self.assertEqual(set(observed.values()), {2**len(lost)})
                possible = all(p[i] ^ mask[i] == p[j] ^ mask[j]
                               for i, j in combinations(SITES, 2) if parents[i] == parents[j])
                self.assertEqual(sum(observed[g] for g in GOOD),
                                 2 * 2**len(lost) if possible else 0)

    def test_every_nonempty_directed_signed_menu(self):
        tickets = [(i, j, s) for i, j in permutations(SITES, 2) for s in range(2)]
        images = {a: {x: contact(x, a) for x in STATES} for a in tickets}
        for size in range(1, len(tickets) + 1):
            for menu in combinations(tickets, size):
                edges = {x: {images[a][x] for a in menu} for x in STATES}
                eventual = recurrent(STATES, edges) <= GOOD
                stable = all(edges[x] == {x} for x in GOOD)
                self.assertEqual(eventual, stable and ancestors_meet(menu), menu)

    def test_balanced_ring_and_fair_failure(self):
        # In transported coordinates both compatible fields are constant.
        ring = [(i, (i+1) % 3, 0) for i in SITES]
        start = (1, 0, 0)
        x = start
        for i in [0, 2, 1] * 2:
            x = contact(x, ring[i])
            self.assertEqual(len(set(x)), 2)
        self.assertEqual(x, start)
        paths = Counter({start: 1})
        for n in range(13):
            mixed = sum(v for y, v in paths.items() if len(set(y)) == 2)
            wins = paths[(1, 1, 1)]
            self.assertEqual(mixed, 2**n)
            self.assertEqual(sum(sum(y)*v for y, v in paths.items()), 3**n)
            self.assertLessEqual(3 * wins, 3**n)
            self.assertLessEqual(3**n, 3 * (wins + mixed))
            nxt = Counter()
            for y, weight in paths.items():
                for ticket in ring:
                    nxt[contact(y, ticket)] += weight
            paths = nxt


if __name__ == '__main__':
    main()
