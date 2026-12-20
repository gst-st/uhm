"""Finite controls for inherited interactions. No access to a future label."""

from fractions import Fraction
from itertools import product
from unittest import TestCase

from test_joint_contact import switching


def run(rule, x, signal, steps):
    for _ in range(steps):
        x, signal = rule(x, signal), rule(signal, signal)
    return x


def survives(rule, age, steps):
    return any(run(rule, age, j, steps) != run(rule, age + 1, j, steps)
               for j in (age, age + 1))


def reproduced(partner, offer, address):
    return (partner(offer, address) == partner(address, address)
            and partner(address, offer) == partner(offer, offer))


def count_contacts(rules, age, rounds):
    """Advance actual twin states, then let each parent visit every partner."""
    pair = (age, age + 1)
    lines = [(i, j) for i in range(len(rules)) for j in pair]
    counts = dict.fromkeys(lines, 1)
    offers = dict.fromkeys(lines, pair)
    for t in range(rounds):
        updated = {}
        for line in lines:
            children = sum(mult for (k, _), mult in counts.items()
                           for x, v in zip(offers[line], pair)
                           if reproduced(rules[k], x, v + t))
            updated[line] = children * counts[line]
        yield counts, offers, updated
        offers = {(i, j): tuple(rules[i](x, j + t) for x in offers[i, j])
                  for i, j in lines}
        counts = updated


def idle(_i, j):
    return j + 1


def lasting(i, j):
    return j + 1 + (i > j)


def cutoff(k):
    return lambda i, j: j + 1 + (j < min(i, k))


class CausalPool(TestCase):
    def test_two_rules_against_independent_generation(self):
        # Also evaluated through raw Autogeny calls by CausalPoolSweep.
        # From generation one, the three merged orientations have equal
        # weight. For ratio r of the remaining orientation to one of them,
        # there are r+1 restrictive and 2 permissive partner units.
        ratio = Fraction(1)
        for _, _, updated in count_contacts([lasting, idle], 0, 5):
            x, y = (updated[i, 0] + updated[i, 1] for i in range(2))
            self.assertEqual(Fraction(x, x + y), (ratio + 1) / (ratio + 3))
            ratio *= 2 * (ratio + 3) / (ratio + 5)

    def test_all_small_schedules(self):
        # Four local outcomes per age, with independent transient and loop.
        tested = 0
        for pre, period in product(range(3), range(1, 4)):
            n = pre + period
            for bits in product(tuple(product(range(2), repeat=2)), repeat=n):
                rule = switching(bits, pre)
                tested += 1
                for s in (0, 1, n):
                    locked = any(all(row[k] for row in bits[min(s, pre):]) for k in range(2))
                    self.assertEqual(survives(rule, s, n), locked)
                    self.assertEqual(survives(rule, s, 3*n + 1), locked)
                    for t in range(1, n+1):
                        matches = all(run(rule, i, j, v) != run(rule, j, j, v)
                                      or run(rule, i, i, v) != run(rule, j, i, v)
                                      for j in range(s+1, s+t+1)
                                      for i in range(s, j)
                                      for v in range(1, s+t+2-j))
                        self.assertEqual(survives(rule, s, t), matches)
        self.assertEqual(tested, 1764)

    def test_generated_pressure_and_factorization(self):
        # The four constant schedules include both locks, either one alone
        # and complete forgetting. Vary composition, repeats and start.
        rules = [switching((bits,), 0) for bits in product(range(2), repeat=2)]
        rules += [cutoff(2), switching(((1, 0), (0, 1)), 0)]
        for a, b, c in product(rules, repeat=3):
            for s in (0, 2):
                group = (a, b, c)
                for t, (counts, offers, children) in enumerate(count_contacts(group, s, 6)):
                    full = 2 * sum(counts.values())
                    denied = sum(num for (i, _), num in counts.items()
                                 if not reproduced(group[i], s+t, s+t+1))
                    if any(survives(rule, s, t+1) for rule in group):
                        self.assertLessEqual(full - denied, 4 * len(group) * denied)
                    for line, weight in counts.items():
                        x, y = offers[line]
                        rate = full if x != y else full - denied
                        self.assertEqual(children[line], weight * rate)

    def test_last_possible_loss(self):
        for k in range(32):
            rule = cutoff(k)
            self.assertTrue(all(rule(i, j) == lasting(i, j)
                                for j in range(k) for i in range(k+3)))
            self.assertTrue(survives(rule, 0, k))
            self.assertFalse(survives(rule, 0, k+1))
            self.assertTrue(survives(lasting, 0, k+1))

    def test_finite_attenuation_without_permanent_memory(self):
        # Both competitors eventually merge. Only use their observed
        # commands up to the snapshot at which the census is taken.
        for stop in range(1, 9):
            for start in range(stop):
                for extra in ([], [idle], [idle, cutoff(start)]):
                    group = [cutoff(stop), cutoff(start), *extra]
                    scale = 4 * len(group)
                    windows = 0
                    for age, (counts, offers, _) in enumerate(count_contacts(group, 0, stop+2)):
                        if (any(x != y for (i, _), (x, y) in offers.items() if i == 0)
                                and all(x == y for (i, _), (x, y) in offers.items() if i == 1)):
                            u = age - start - 1
                            r, q = (counts[i, 0] + counts[i, 1] for i in (0, 1))
                            self.assertLessEqual(scale**u * q, 2 * (scale-1)**u * r)
                            windows += 1
                    self.assertEqual(windows, stop - start)

    def test_relative_shares(self):
        # Two persistent orientations, one, and zero. All use the same
        # evolving partner pool. Normalize only for reporting the check.
        both = switching(((1, 1),), 0)
        rules = [both, lasting, idle]
        for t, (_, _, updated) in enumerate(count_contacts(rules, 0, 8), 1):
            cap = updated[0, 0]
            for i, permanent in enumerate((2, 1, 0)):
                stock = updated[i, 0] + updated[i, 1]
                self.assertEqual(stock - permanent * cap, (2 - permanent) * updated[2, 0])
            if t > 1:
                self.assertGreater(cap, updated[2, 0])

    def test_relative_weight_not_number_of_encounters(self):
        ratio = Fraction(1)
        for t in range(128):
            # The two restrictive partners never disappear.
            easy = (t+1)*(t+3) - 1
            ratio *= Fraction(2*(easy+2), 2*easy+2)
            self.assertEqual(ratio, Fraction(2*(t+2), t+3))
            self.assertLess(ratio, 2)
