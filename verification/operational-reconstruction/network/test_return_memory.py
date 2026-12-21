"""Exact finite-memory checks for a queue replacing x by left[x], right[x]."""

from collections import Counter, deque
from itertools import product
import subprocess
import sys
import unittest


def literal(left, right, seed, count):
    queue = deque([seed])
    for _ in range(count):
        x = queue.popleft()
        yield x
        queue.extend((left[x], right[x]))


def term(left, right, seed, i):
    if i == 0:
        return seed
    parent, side = divmod(i - 1, 2)
    return (left, right)[side][term(left, right, seed, parent)]


def criterion(left, right, seed):
    """Equal-depth signatures and all consecutive pairs in the emitted word."""
    size = len(left)
    color = tuple(range(size))
    for _ in range(size - 1):
        color = tuple((color[left[x]], color[right[x]]) for x in range(size))
    pending = [(seed, left[seed])]
    seen = set()
    successor = {}
    while pending:
        x, y = pending.pop()
        if (x, y) in seen:
            continue
        seen.add((x, y))
        if successor.setdefault(color[x], color[y]) != color[y]:
            return False
        pending.extend(((left[x], right[x]), (right[x], left[y])))
    return True


def eventual_cycle(left, right, seed):
    """Find the least positive eventual period, or prove none exists.

    Put f(m) = q(m-1) for m > 0. Reading a bit b sends f(m) to f(2m+b).
    Read m and a proposed shift p together, tracking the triple
    (f(m), f(m+p), f(m+p+1)). Its last entry handles the carry.
    """
    children = tuple(zip(left, right))

    def extend(states, bit):
        # Choose either next bit a of m while fixing the next bit of p.
        reached = set()
        for x, y, z in states:
            row = children[y] + children[z]
            for a in (0, 1):
                j = a + bit
                reached.add((children[x][a], row[j], row[j + 1]))
        return frozenset(reached)

    # Before p's leading one, m may have any positive prefix. First close
    # under all such prefixes. After k further zero bits of p this set is
    # exactly the triples for m >= 2**k and p = 0. At stabilization each
    # remaining triple occurs at arbitrarily large m.
    states = frozenset({(seed, seed, left[seed])})
    while (larger := states | extend(states, 0)) != states:
        states = larger
    k = 0
    while (smaller := extend(states, 0)) != states:
        states = smaller
        k += 1

    # Search all positive shifts in binary order. A mismatch at the end
    # occurs arbitrarily far out, so that shift cannot be eventual.
    pending = deque([(1, extend(states, 1))])
    seen = set()
    while pending:
        p, states = pending.popleft()
        if states in seen:
            continue
        seen.add(states)
        if all(x == y for x, y, _ in states):
            # Equality holds for m >= 2**(k + number of bits of p).
            # Include earlier positions one by one up to the last mismatch.
            start = (1 << (k + p.bit_length())) - 1
            while start and term(left, right, seed, start - 1) == term(
                    left, right, seed, start - 1 + p):
                start -= 1
            return start, p
        for bit in (0, 1):
            pending.append((2 * p + bit, extend(states, bit)))
    return None


class ReturnMemory(unittest.TestCase):
    def check_realization(self, left, right, seed, emitted, start, period):
        def output(i):
            state = i if i < start else start + (i - start) % period
            return emitted[state]

        # From start onward both sides of each recurrence have period
        # 'period' in i. This checks the entire infinite run.
        self.assertEqual(output(0), seed)
        for i in range(start + period):
            self.assertEqual(output(2 * i + 1), left[output(i)])
            self.assertEqual(output(2 * i + 2), right[output(i)])
        self.assertEqual(tuple(map(output, range(len(emitted)))), emitted)

    def check_size(self, size, finite_per_seed, infinite_per_seed):
        maps = tuple(product(range(size), repeat=size))
        block = 1 << (size - 1)
        onset_bound = block - 1
        # Enough queue removals for both children of every state in
        # the proposed finite realization, including transients.
        count = 2 * (onset_bound + size * block) + 1
        totals = Counter()
        for left, right, seed in product(maps, maps, range(size)):
            with self.subTest(left=left, right=right, seed=seed):
                args = left, right, seed
                cycle = eventual_cycle(*args)
                self.assertEqual(criterion(*args), cycle is not None)
                totals[seed, cycle is not None] += 1
                emitted = tuple(literal(*args, count))
                self.assertEqual(emitted, tuple(term(*args, i) for i in range(count)))
                if size == 2:
                    self.assertEqual(cycle is None, len(set(zip(left, right))) == 2 and
                                     (left[seed] != seed or right[seed] != seed))
                    self.assertEqual(cycle is None, emitted[1:3] != emitted[3:5] or
                                     emitted[1:3] != emitted[5:7])
                if cycle is None:
                    continue
                start, period = cycle
                self.assertLessEqual(start, onset_bound)
                self.assertTrue(any((p * block) % period == 0 for p in range(1, size + 1)))

                self.check_realization(*args, emitted, start, period)
        for seed in range(size):
            self.assertEqual(totals[seed, True], finite_per_seed)
            self.assertEqual(totals[seed, False], infinite_per_seed)

    def test_binary(self):
        self.check_size(2, 7, 9)

    def test_ternary(self):
        self.check_size(3, 163, 566)

    def test_finite_evidence(self):
        signatures = {6: {}, 7: {}}
        for a, b, c, d, seed in product(range(2), repeat=5):
            args = ((a, b), (c, d), seed)
            growing = eventual_cycle(*args) is None
            stream = tuple(literal(*args, 7 * 64 - 1))
            for k, cases in signatures.items():
                cases.setdefault(stream[:k], set()).add(growing)
            if not growing:
                continue
            # If two positions share a state, every available common
            # continuation within the observed prefix must agree.
            for width in (1, 2, 4, 8, 16, 32, 64):
                limit = 7 * width - 1
                for i in range(width):
                    for j in range(i + 1, width):
                        self.assertNotEqual(stream[i:i+limit-j], stream[j:limit])
        self.assertTrue(any(len(v) > 1 for v in signatures[6].values()))
        self.assertTrue(all(len(v) == 1 for v in signatures[7].values()))

    def test_cycles(self):
        # 1 exactly at 2**j - 2 for j >= 1, then (120)* and 001(0102)*.
        self.assertIsNone(eventual_cycle((0, 0), (0, 1), 1))
        self.assertEqual(eventual_cycle((0, 2, 1), (1, 0, 2), 1), (0, 3))
        self.assertEqual(eventual_cycle((0, 0, 0), (1, 2, 2), 0), (3, 4))


def compare_lean():
    """Exercise the compiled Lean decision in the same order as itertools."""
    src = """import ActicaReturnTest
open UHM.ReturnTest
def result (n : Nat) : String := Id.run do
  let mut res := ""
  if hn : n = 0 then return ""
  else
    let xs := List.finRange n
    let mapping (code : Nat) (x : Fin n) : Fin n :=
      ⟨code / (n^(n-1-x.val)) % n,Nat.mod_lt _ (Nat.pos_of_ne_zero hn)⟩
    for l in [0:n^n] do
      for r in [0:n^n] do
        for s in xs do
          let v := closes (mapping l) (mapping r) s xs
          res := res.push (if v then '1' else '0')
    return res
#eval IO.println (result 2)
#eval IO.println (result 3)
"""
    result = subprocess.run(["lean", "-DwarningAsError=true", "--stdin"],
                            text=True, input=src, stdout=subprocess.PIPE, check=True)
    for size, stream in zip((2, 3), result.stdout.splitlines(), strict=True):
        maps = tuple(product(range(size), repeat=size))
        cases = product(maps, maps, range(size))
        for case, bit in zip(cases, stream, strict=True):
            expected = eventual_cycle(*case) is not None
            if bit != str(int(expected)):
                raise AssertionError((case, bit, expected))
        print(f"Lean agrees with the independent period automaton on all {len(stream)} cases")


if __name__ == "__main__":
    if sys.argv[1:] == ["--check-lean"]:
        compare_lean()
    else:
        unittest.main()
