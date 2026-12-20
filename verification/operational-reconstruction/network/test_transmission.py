"""Check the transmission law using independent, ordered address lists."""
from fractions import Fraction
from itertools import product
from unittest import TestCase

from test_joint_contact import switching, together


def spawn(batch, age, parents):
    """Run both actual addresses. No flags marking good children."""
    children = []
    for pair in parents:
        for operator, links in batch:
            for offset, (receiver, high) in enumerate(links):
                if together(operator, pair[offset], age + offset):
                    children.append(tuple(receiver(x, age + high) for x in pair))
    return children


def coefficients(batch, t):
    # Sample the off-diagonal calls without inspecting any descendant.
    b = d = a = 0
    for operator, links in batch:
        reject = not together(operator, t, t + 1)
        b += 2 - reject
        d += reject
        for f, high in links:
            a += f(t + 1 - high, t + high) == t + 2 - high
    return b, d, a


def step(pop, ctrl, batch, age):
    b, d, a = coefficients(batch, age)
    n, c = len(pop), len(ctrl)
    g = sum(x != y for x, y in pop)
    return b*n + d*g, b*c, a*g


def measured(pop, ctrl):
    return len(pop), len(ctrl), sum(x != y for x, y in pop)


class Transmission(TestCase):
    def test_two_generations_all_local_laws_and_wires(self):
        tables = [switching((pair,), 0) for pair in product(range(2), repeat=2)]
        links = list(product(tables, range(2)))
        visits = [(op, (a, b)) for op, a, b in product(tables, links, links)]
        trials = 0
        pop, ctrl = [(0, 1)], [(0, 0)]
        for v in visits:
            mid = spawn([v], 0, pop)
            base = spawn([v], 0, ctrl)
            self.assertEqual(measured(mid, base), step(pop, ctrl, [v], 0))
            for w in visits:
                end = spawn([w], 1, mid)
                final = spawn([w], 1, base)
                self.assertEqual(measured(end, final), step(mid, base, [w], 1))
                self.assertTrue(all(x == y for x, y in final))
                trials += 1
        self.assertEqual(trials, 65536)

    def test_weighted_identity_and_cut(self):
        rules = [switching((p,), 0) for p in product(range(2), repeat=2)]
        self_visits = [(f, ((f, 0), (f, 1))) for f in rules]
        crowd = (rules[1], self_visits[0][1])
        schedules = [[self_visits[1]], [self_visits[1], crowd], [self_visits[3]], [crowd]]
        for indices in product(range(4), repeat=4):
            pop, ctrl = [(0, 1)], [(1, 1)]
            ratio = Fraction(1)
            for t, idx in enumerate(indices):
                batch = schedules[idx]
                n, c, g = measured(pop, ctrl)
                b, d, _ = coefficients(batch, t)
                ratio *= 1 + Fraction(d*g, b*n)
                pop, ctrl = spawn(batch, t, pop), spawn(batch, t, ctrl)
                self.assertEqual(Fraction(len(pop), len(ctrl)), ratio)
            lost = spawn([], 4, pop)
            self.assertEqual(spawn(schedules[0], 5, lost), [])

    def test_switching_carrier_and_congestion(self):
        r = switching(((1, 0), (0, 1)), 0)
        idle = switching(((0, 0),), 0)
        plain = (r, ((r, 0), (r, 1)))
        more = (r, ((idle, 0), (idle, 1)))
        for batch in ([plain], [plain, more]):
            pop, ctrl = [(0, 1)], [(0, 0)]
            for t in range(11):
                target = (t + 1, 1, 1) if len(batch) == 1 else (3 * 2**t - 2, 2**t, 1)
                self.assertEqual(measured(pop, ctrl), target)
                self.assertIn((t, t+1), pop)
                pop, ctrl = spawn(batch, t, pop), spawn(batch, t, ctrl)
