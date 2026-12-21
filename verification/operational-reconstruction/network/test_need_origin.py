"""Enumerate labelled successful contacts and check the meeting barrier."""

from itertools import product
import subprocess
import sys
import unittest


def endpoints(fires, a, b, steps):
    """Expand both permitted moves, keeping one witness per final pair."""
    paths = [(a, b, '')]
    for _ in range(steps):
        layer = []
        for x, y, word in paths:
            if fires(y, x):
                layer.append((x+1, y, word+'L'))
            if fires(x, y):
                layer.append((x, y+1, word+'R'))
        paths = layer
    return {(x, y): word for x, y, word in paths}


def trials(limit):
    for k in range(limit+1):
        for p in product(*(range(i+1, k+2) for i in range(k+1))):
            # Continue with diagonal rows after the finite table. A path
            # that passes k still has to perform every remaining contact.
            def fires(i, j):
                return j < (p[i] if i < len(p) else i+1)
            for a in range(k+1):
                for b in range(a, k+1):
                    yield p, a, b, k, endpoints(fires, a, b, 2*k-a-b)


def trace(level, peer, rounds):
    """Hold on the first mutual response, including the initial reading."""
    def response(signal, receiver):
        return receiver + int(receiver <= signal)

    for _ in range(rounds+1):
        ready = response(peer, level) != level and response(level, peer) != peer
        yield ready
        if not ready:
            peer = response(level, peer)


class NeedOriginChecks(unittest.TestCase):
    def test_all_lower_rows(self):
        for p, a, b, k, paths in trials(5):
            closed = all(p[i] <= k for i in range(a, k))
            self.assertEqual(set(paths) == {(k, k)}, closed, (p, a, b, paths))
            # Under this threshold bound a side can overshoot by one.
            # Its partner must still be at a row that admits the crossing.
            expected = {(k, k)}
            if not closed:
                expected.add((k-1, k+1))
            if any(p[i] > k for i in range(b, k)):
                expected.add((k+1, k-1))
            self.assertEqual(set(paths), expected, (p, a, b, paths))

    def test_unbounded_target(self):
        def fires(i, j):
            return j <= i or i == 0
        self.assertEqual(set(endpoints(fires, 0, 0, 6)), {(x, 6-x) for x in range(7)})

    def test_missing_lower_closure(self):
        # Row zero can cross 2, but cannot get there from the diagonal.
        def gap(i, j):
            return j <= i or (i, j) == (0, 2)
        self.assertTrue(gap(0, 2))
        self.assertEqual(set(endpoints(gap, 0, 0, 4)), {(2, 2)})
        self.assertEqual(set(endpoints(gap, 0, 2, 2)), {(2, 2), (1, 3)})

    def test_missing_liveness(self):
        # The escape exists, but its last step requires row 3 to fire.
        def stalled(i, j):
            return i != 3 and (j <= i or (i == 0 and j <= 2))
        self.assertIn((0, 3), endpoints(stalled, 0, 1, 2))
        self.assertEqual(set(endpoints(stalled, 0, 1, 3)), {(2, 2)})

    def test_first_signal_and_silence(self):
        for horizon in range(7):
            for bound in range(9):
                observed = set()
                for main in range(bound+1):
                    for peer in range(main+1):
                        word = tuple(trace(main, peer, horizon))
                        observed.add(word)
                        self.assertEqual(next((t for t, b in enumerate(word) if b),
                                              horizon+1), min(main-peer, horizon+1))
                self.assertEqual(len(observed) == bound+1, bound <= horizon+1)

    def test_comparison_orders(self):
        # Enumerate arbitrary relations, including non-reflexive ones.
        levels = range(4)
        pairs = list(product(levels, repeat=2))
        passed = set()
        for values in product((False, True), repeat=len(pairs)):
            rel = dict(zip(pairs, values))
            if not rel[0, 0] or not (rel[0, 1] or rel[1, 0]):
                continue
            if any(rel[a, b] != rel[a-1, b-1] for a, b in pairs if a and b):
                continue
            if any(rel[a, b] and rel[b, c] and not rel[a, c]
                   for a, b, c in product(levels, repeat=3)):
                continue
            passed.add(values)
        self.assertEqual(passed, {tuple(a <= b for a, b in pairs),
                                  tuple(b <= a for a, b in pairs),
                                  (True,)*len(pairs)})


def compare_lean():
    code = """
import ActicaContactCuts
import ActicaNeedRace
open UHM.ContactCuts
abbrev sample (p : List Nat) (i j : Nat) := j < max (i+1) (p[i]?.getD 0)
def forced (p : List Nat) (a b K : Nat) :=
  ∀ x y, Path (sample p) a b (2*K-a-b) x y → x = K ∧ y = K
theorem trial (p : List Nat) (a b K : Nat) (ab : a ≤ b) (bk : b ≤ K) :
    forced p a b K ↔ ∀ i : Fin K, a ≤ i.val → ¬ sample p i.val K := by
  have live : ∀ i j, j ≤ i → sample p i j :=
    fun _ _ h => Nat.lt_of_lt_of_le (Nat.lt_succ_of_le h) (Nat.le_max_left ..)
  have lower : ∀ i j z, sample p i j → z ≤ j → sample p i z :=
    fun _ _ _ h le => Nat.lt_of_le_of_lt le h
  exact (barrier live lower ab bk).trans
    ⟨fun h i ai => h i.val ai i.isLt, fun h i ai ik => h ⟨i,ik⟩ ai⟩
"""
    checks = witnesses = 0
    for p, a, b, k, paths in trials(2):
        args = f'{list(p)} {a} {b} {k}'
        lemma = f'(trial {args} (by decide) (by decide))'
        if set(paths) == {(k, k)}:
            code += f'example : forced {args} := {lemma}.mpr (by decide)\n'
        else:
            code += f'example : ¬ forced {args} := mt {lemma}.mp (by decide)\n'
        checks += 1
        for (x, y), word in paths.items():
            proof = 'Path.start'
            for move in word:
                side = 'left' if move == 'L' else 'right'
                proof = f'Path.{side} ({proof}) (by decide)'
            goal = f'Path (sample {list(p)}) {a} {b} {2*k-a-b} {x} {y}'
            code += f'example : {goal} := {proof}\n'
            witnesses += 1
    code += """
open UHM.NeedOrder
def compareBits (a b c d t : Nat) : Bool × Bool :=
  let p := Nat.repeat race t (view a b, view c d)
  (p.1.awake, p.2.awake)
"""
    signals = 0
    for a, b, c, d in product(range(3), repeat=4):
        left = trace(max(a, b), min(a, b), 3)
        right = trace(max(c, d), min(c, d), 3)
        frozen = (False, False)
        for t, bits in enumerate(zip(left, right)):
            if not any(frozen):
                frozen = bits
            expected = str(frozen).lower()
            code += f'example : compareBits {a} {b} {c} {d} {t} = {expected} := by decide\n'
            signals += 1
    result = subprocess.run(['lean', '-DwarningAsError=true', '--stdin'],
                            input=code, text=True, capture_output=True, check=False)
    if result.returncode:
        raise RuntimeError((result.stdout + result.stderr)[:1600])
    print(f'Lean certified {checks} barriers, {witnesses} endpoints and {signals} signal pairs')


if __name__ == '__main__' and sys.argv[1:] == ['--check-lean']:
    compare_lean()
elif __name__ == '__main__':
    unittest.main()
