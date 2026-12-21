"""Derive joint requests and conditional exchanges from one cyclic readout."""

from itertools import product
import subprocess
import sys
import unittest


def first_phase(s, x):
    """Run one full turn. Bit i of x requests offset i from the current phase."""
    n = len(s)
    state = sum(bit << i for i, bit in enumerate(s))
    for t in range(n):
        if state & x == x:
            return t
        state = (state >> 1) | ((state & 1) << (n - 1))
    return None


def swap(x, edge):
    return x ^ edge if (x & edge).bit_count() == 1 else x


def attempt(legal, x, edge):
    y = swap(x, edge)
    return y if x in legal and y in legal else x


class TraceConstraintChecks(unittest.TestCase):
    def test_registry(self):
        from replay_verum import check_registry
        spec = ('One.vr', 'pi-id', 'example', None, 'left', 'right')
        finite = ('Two.vr', 'finite', 'example', 2, 'a', 'b')
        check_registry([spec], {'example': object()})
        with self.assertRaisesRegex(ValueError, 'duplicate declaration'):
            check_registry([spec, finite], {'example': object()})
        with self.assertRaisesRegex(ValueError, 'logical contract mismatch'):
            check_registry([spec], {})
        with self.assertRaisesRegex(ValueError, 'logical contract mismatch'):
            check_registry([finite], {'example': object()})

    def test_comparisons(self):
        # All records of three changes relative to the first observation.
        # The three one-step records are forced. Each of the five remaining
        # records may or may not be realizable.
        required = {(1, 1, 1), (0, 1, 1), (0, 0, 1)}
        optional = sorted(set(product(range(2), repeat=3)) - required)
        for selection in product(range(2), repeat=len(optional)):
            traces = required | {v for v, on in zip(optional, selection) if on}
            moved = [{(i, j) for i in range(4) for j in range(i+1, 4)
                      if row[i] != row[j]} for row in ((0, *t) for t in traces)]
            for mark in (False, True):
                extra = {(0, 1)} if mark else set()
                before = extra | {(0, 2), (0, 3)}
                after = extra | {(0, 2), (1, 2)}
                self.assertTrue(any(before <= row for row in moved))
                self.assertEqual(any(after <= row for row in moved), not mark)

    def test_all_readouts(self):
        words = requests = mixed_words = 0
        blocks = comparisons = switches = 0
        for n in range(1, 9):
            sites = [1 << i for i in range(n)]
            offsets = [tuple(i for i, bit in enumerate(sites) if bit & x)
                       for x in range(1 << n)]
            for s in product((0, 1), repeat=n):
                legal = set()
                for x, indices in enumerate(offsets):
                    # Independent definition with one shared t for every offset.
                    expected = next((t for t in range(n)
                                     if all(s[(i + t) % n] for i in indices)), None)
                    phase = first_phase(s, x)
                    self.assertEqual(phase, expected, (s, indices))
                    if phase is not None:
                        legal.add(x)
                    requests += 1

                allowed = {x.bit_count() for x in legal}
                forbidden = {x.bit_count() for x in range(1 << n) if x not in legal}
                mixed = allowed & forbidden
                self.assertEqual(bool(mixed), s.count(0) >= 2 and s.count(1) >= 2, s)
                words += 1
                mixed_words += bool(mixed)

                # Only the path edges are available for exchange, with no wrap.
                blocked_counts = set()
                for a, b in zip(sites, sites[1:]):
                    edge = a | b
                    blocked = {x for x in legal if swap(x, edge) not in legal}
                    blocks += len(blocked)
                    blocked_counts.update(x.bit_count() for x in blocked)
                    response = {x: attempt(legal, x, edge) for x in legal}
                    switched = False
                    for bit in sites:
                        if bit & edge:
                            continue
                        for x in legal:
                            if bit & x or (x | bit) not in legal:
                                continue
                            # Toggle one exterior bit between two legal starts.
                            comparisons += 1
                            y, z = response[x], response[x | bit]
                            if (y ^ z) & edge:
                                self.assertEqual((y, z), (x ^ edge, x | bit))
                                switches += 1
                                switched = True
                    self.assertEqual(switched, bool(blocked), (s, edge))
                self.assertEqual(blocked_counts, mixed, s)
        self.assertEqual((words, requests, mixed_words), (510, 87380, 426))
        self.assertEqual((blocks, comparisons, switches), (23444, 456688, 42672))

    def test_pairs_can_hide_a_triple_constraint(self):
        s = (1, 1, 0, 1, 0, 0, 0)
        legal = {x for x in range(128) if first_phase(s, x) is not None}
        self.assertEqual([sum(x.bit_count() == k for x in legal) for k in range(4)],
                         [1, 7, 21, 7])
        self.assertEqual(first_phase(s, 0b0010110), 6)
        # The move 3 -> 2 works with offset 0. Adding offset 1 blocks it.
        edge = (1 << 3) | (1 << 2)
        self.assertEqual(attempt(legal, 0b1001, edge), 0b0101)
        self.assertEqual(first_phase(s, 0b1011), 0)
        self.assertIsNone(first_phase(s, 0b0111))
        self.assertEqual(attempt(legal, 0b1011, edge), 0b1011)

    def test_one_mark_or_one_gap_only_tests_count(self):
        for s in [(1, 0, 0, 0, 0), (0, 1, 1, 1, 1)]:
            legal = {x for x in range(32) if first_phase(s, x) is not None}
            self.assertEqual(legal, {x for x in range(32) if x.bit_count() <= sum(s)})
            for x in legal:
                for i in range(4):
                    edge = 3 << i
                    self.assertEqual(attempt(legal, x, edge), swap(x, edge))


def compare_lean():
    """Compare the exact earliest common phase, including every refusal."""
    source = """import ActicaPhaseOrigin
open UHM.PhaseRequests
def evaluate : IO Unit := do
  for n in [1:9] do
    for w in [0:2^n] do
      let s := fun t : Nat => w.testBit (t % n)
      for x in [0:2^n] do
        let q : Samples n := fun i => x.testBit i.val
        IO.println ((first s q).getD n)
#eval evaluate
"""
    result = subprocess.run(["lean", "-DwarningAsError=true", "--stdin"],
                            text=True, input=source, capture_output=True)
    if result.returncode:
        raise RuntimeError((result.stdout + result.stderr)[:2000])
    rows = iter(result.stdout.splitlines())
    total = 0
    for n in range(1, 9):
        for w in range(1 << n):
            s = tuple((w >> i) & 1 for i in range(n))
            for x in range(1 << n):
                phase = first_phase(s, x)
                expected = n if phase is None else phase
                actual = next(rows, None)
                if actual != str(expected):
                    raise AssertionError((s, x, expected, actual))
                total += 1
    if next(rows, None) is not None:
        raise AssertionError('unexpected trailing output from Lean')
    print(f'Lean agrees on {total} earliest phases and refusals')


def compare_return_commands():
    """Execute the same finite reader for exact and even-position return."""
    source = """import ActicaReturnControl
open UHM.ReturnControl
def evaluate : IO Unit := do
  let mut out := ""
  for m in [:16] do
    for e in [:2] do
      for n in [:8] do
        let phases := List.finRange 4
        let f := fun (i : Fin 4) (t : Nat) => m.testBit ((i.val+t) % 4)
        for r in [:(2^n : Nat)] do
          let z := fun j => r.testBit j
          for target in [4, 2] do
            let need := fun i => (command n i).val % target
            let ans := readCommand f need e n z phases
            out := out.push (match ans with | none => '-' | some k => Char.ofNat (48+k))
  IO.println out
#eval evaluate
"""
    result = subprocess.run(["lean", "-DwarningAsError=true", "--stdin"],
                            input=source, text=True, capture_output=True, check=False)
    if result.returncode:
        raise RuntimeError((result.stdout + result.stderr)[:2000])
    rows = iter(result.stdout.strip())
    tested = recovered = 0
    for mask in range(16):
        for e in range(2):
            for n in range(8):
                for report in range(1 << n):
                    # Simulate the wheel one tick at a time, scoring commands
                    # against all possible terminal positions of this report.
                    ends = []
                    for start in range(4):
                        pos, wrong = start, 0
                        for tick in range(n):
                            wrong += ((mask >> pos) & 1) != ((report >> tick) & 1)
                            pos = (pos + 1) % 4
                        if wrong <= e:
                            ends.append(pos)
                    for target in (4, 2):
                        safe = [k for k in range(target) if ends and
                                all((pos + k) % target == 0 for pos in ends)]
                        expected = str(safe[0]) if safe else '-'
                        actual = next(rows, None)
                        if actual != expected:
                            raise AssertionError((mask, e, n, report, target, expected, actual))
                        recovered += int(target == 2 and len(ends) > 1 and bool(safe))
                        tested += 1
    if next(rows, None) is not None or not recovered:
        raise AssertionError('unexpected output or no goal-dependent recovery')
    print(f'Lean agrees on {tested} decisions, including {recovered} parity recoveries')


if __name__ == "__main__" and sys.argv[1:] == ["--check-lean"]:
    compare_lean()
    compare_return_commands()
elif __name__ == "__main__":
    unittest.main()
