"""Exact counts from forward trajectories, independent of the proof encodings."""
from collections import Counter
from itertools import combinations, permutations, product
from math import prod
from unittest import TestCase, main


def powers(f):
    # One representative of every age, including zero.
    identity = tuple(range(len(f)))
    p = identity
    while True:
        yield p
        p = tuple(f[x] for x in p)
        if p == identity:
            return


def even(v, turn):
    return all(v[x] == v[y] for x, y in enumerate(turn))


def advance(w, p):
    result = [0] * len(w)
    for x, y in enumerate(p):
        result[y] += w[x]
    return result


def reflection_l1(v, turn):
    return sum(abs(v[x] - v[y]) for x, y in enumerate(turn))


def double_delay(w, p):
    return sum(max(0, w[x] - w[p[y]]) for x, y in enumerate(p))


def read_gap(v, past, future, keep):
    return sum(m * (keep[past[x]] - keep[future[x]]) for x, m in enumerate(v))


class Correlations(TestCase):
    def test_permutations(self):
        for n in range(1, 6):
            states = range(n)
            for turn in permutations(states):
                if any(turn[turn[x]] != x for x in states):
                    continue
                weights = [w for w in product(range(3), repeat=n) if even(w, turn)]
                gates = [k for k in product((False, True), repeat=n) if even(k, turn)]
                for f in permutations(states):
                    if any(turn[f[turn[x]]] != f.index(x) for x in states):
                        continue
                    stationary = [w for w in weights if even(w, f)]
                    for p in powers(f):
                        past = tuple(p.index(x) for x in states)
                        for w in weights:
                            aged = advance(w, p)
                            self.assertEqual(reflection_l1(aged, turn), 2 * double_delay(w, p),
                                             (f, turn, p, w))
                        for base, keep in product(stationary, gates):
                            w = [base[x] if keep[x] else 0 for x in states]
                            aged = advance(w, p)
                            self.assertEqual(reflection_l1(aged, turn),
                                             2 * read_gap(aged, past, p, keep),
                                             (f, turn, p, base, keep))

    def test_missing_hypotheses(self):
        f, back, turn = (1, 2, 0), (2, 0, 1), (0, 2, 1)
        # An involution that does not reverse this cycle.
        w = (1, 0, 0)
        self.assertNotEqual(reflection_l1(advance(w, f), (0, 1, 2)),
                            2 * double_delay(w, f))
        # A non-even gate on a stationary uniform background. At age
        # two its mass is at the fixed point of the reflection.
        gate = (0, 1, 0)
        aged = advance(gate, back)
        self.assertEqual(reflection_l1(aged, turn), 0)
        self.assertEqual(double_delay(gate, back), 1)
        self.assertEqual(read_gap(aged, f, back, gate), 1)
        # An even but nonstationary background. The gate sees no
        # difference, the full state still distinguishes the directions.
        aged = advance((2, 1, 1), f)
        self.assertEqual(reflection_l1(aged, turn), 2)
        self.assertEqual(read_gap(aged, back, f, (1, 1, 1)), 0)
        # Stationarity alone allows asymmetry between distinct cycles.
        identity = (0, 1, 2)
        self.assertEqual(reflection_l1(advance(gate, identity), turn), 2)
        self.assertEqual(read_gap(gate, identity, identity, (1, 1, 1)), 0)


def contact(state):
    spin, tape = state
    return spin ^ tape[0], tape[1:] + tape[:1]


def reverse(state):
    spin, tape = state
    return spin, tape[::-1]


def histories(n, components):
    # A component (m, a, b) assigns multiplicity m and site weights a,b.
    # Sample the *entire* tape once. No fresh draws at later contacts.
    frames = [Counter() for _ in range(2*n + 1)]
    for tape in product((False, True), repeat=n):
        weight = sum(m * prod(b if bit else a for bit in tape)
                     for m, a, b in components)
        state = False, tape
        for frame in frames:
            frame[state] += weight
            state = contact(state)
    return frames


def spin_mass(frame, spin):
    return sum(m for (s, _), m in frame.items() if s == spin)


def contacts(frame):
    counts = Counter()
    for (spin, tape), mass in frame.items():
        counts[spin, tape[0]] += mass
    return counts[0, 0], counts[0, 1], counts[1, 0], counts[1, 1]


class Ring(TestCase):
    def test_motion(self):
        for n in range(1, 8):
            for spin, *bits in product((False, True), repeat=n+1):
                state = spin, tuple(bits)
                self.assertEqual(reverse(reverse(state)), state)
                self.assertEqual(reverse(contact(reverse(contact(state)))), state)
                current = state
                for _ in range(2*n):
                    current = contact(current)
                self.assertEqual(current, state)

    def check_local(self, counts, before, after):
        c00, c01, c10, c11 = counts
        x, y = c00 - c10, c01 - c11
        self.assertEqual(after <= before, x*y >= 0)
        self.assertEqual(after < before, x*y > 0)
        self.assertEqual(after == before, x*y == 0)

    def test_all_small_joint_tables(self):
        for counts in product(range(5), repeat=4):
            before = after = 0
            for (spin, bit), mass in zip(product((False, True), repeat=2), counts):
                result, _ = contact((spin, (bit,)))
                before += -mass if spin else mass
                after += -mass if result else mass
            self.check_local(counts, abs(before), abs(after))

    def test_product_and_mixed_preparations(self):
        laws = [((1, a, b),) for a, b in product(range(4), repeat=2) if a+b]
        # Equal normalisers within each mixture, including both signs of
        # the single-site bias, a fair tape and deterministic endpoints.
        laws += [((m, a, 4-a), (1, b, 4-b))
                 for a, b in combinations(range(5), 2) for m in (1, 2)]
        for n, components in product(range(1, 8), laws):
            with self.subTest(n=n, components=components):
                frames = histories(n, components)
                self.assertEqual(frames[0], frames[2*n])
                total = sum(m*(a+b)**n for m, a, b in components)
                signed = [spin_mass(row, False) - spin_mass(row, True) for row in frames]
                for k, frame in enumerate(frames):
                    self.assertEqual(sum(frame.values()), total)
                    # Only sites read an odd number of times matter.
                    r = min(k, 2*n-k)
                    expected = sum(m*(a-b)**r * (a+b)**(n-r) for m, a, b in components)
                    self.assertEqual(signed[k], expected)
                    # Enumeration includes the absent, reflected partners.
                    l1 = sum(abs(frame[s, tape] - frame[s, tape[::-1]])
                             for s in (False, True) for tape in product((False, True), repeat=n))
                    self.assertEqual(l1, 2 * spin_mass(frames[2*k % (2*n)], True))
                    if k < 2*n:
                        joint = contacts(frame)
                        self.check_local(joint, abs(signed[k]), abs(signed[k+1]))
                        if len(components) == 1 and k < n:
                            a, b, c, d = joint
                            self.assertEqual(a*d, b*c)
                            self.assertLessEqual(abs(signed[k+1]), abs(signed[k]))

    def test_no_fixed_order_of_simultaneous_marginals(self):
        for n in range(1, 9):
            frames = histories(n, [(2, 1, 1)])
            full = Counter({(s, tape): 1 for s in (False, True)
                            for tape in product((False, True), repeat=n)})
            self.assertNotEqual(frames[n], full)
            for omit in range(n+1):
                def marginal(frame):
                    result = Counter()
                    for (spin, tape), mass in frame.items():
                        word = (spin, *tape)
                        result[word[:omit] + word[omit+1:]] += mass
                    return result

                self.assertEqual(marginal(frames[n]), marginal(full))
            self.assertEqual(spin_mass(frames[2*n], True), 0)
            for _ in range(n):
                full = Counter({contact(state): mass for state, mass in full.items()})
            self.assertEqual(spin_mass(full, True), 2**n)

    def test_dependence_and_reuse(self):
        # A mixture with fair single sites has a nonzero two-site
        # correlation. The spin regains bias before any site is reused.
        mixed = histories(3, ((1, 3, 1), (1, 1, 3)))
        self.assertEqual(spin_mass(mixed[1], False), spin_mass(mixed[1], True))
        self.assertGreater(spin_mass(mixed[2], False), spin_mass(mixed[2], True))
        a, b, c, d = contacts(mixed[1])
        self.assertNotEqual(a*d, b*c)
        # Independence is sufficient but unnecessary. These correlated
        # components preserve the sign of the local imbalance.
        aligned = histories(3, ((1, 3, 1), (1, 2, 2)))
        a, b, c, d = contacts(aligned[1])
        self.assertNotEqual(a*d, b*c)
        self.assertGreater((a-c)*(b-d), 0)
        self.assertGreater(spin_mass(aligned[1], False), spin_mass(aligned[2], False))
        # Even a product preparation can lose independence on reuse.
        fair = histories(3, ((1, 1, 1),))
        self.assertEqual([spin_mass(row, True) for row in fair], [0, 4, 4, 4, 4, 4, 0])
        self.assertEqual(contacts(fair[5]), (4, 0, 0, 4))


if __name__ == "__main__":
    main()
