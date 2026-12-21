"""Independent contact graphs, recovery covers and Lean execution controls."""

from graphlib import CycleError, TopologicalSorter
from itertools import combinations, permutations, product
import subprocess
import sys
import unittest


def has_cycle(count, levels, fires, faulty=False):
    """Enumerate labelled states, omitting edges that leave the finite window."""
    graph = TopologicalSorter()
    for state in product([None, *range(levels)], repeat=count):
        for a, b in permutations(range(count), 2):
            x, y = state[a], state[b]
            if x is None:
                continue
            if y is None:
                outputs = [(x, z) for z in (range(levels) if faulty else [x])]
            elif y+1 < levels and fires(x, y) and fires(y, x):
                outputs = [(y+1, None)]
            else:
                continue
            for u, v in outputs:
                nxt = list(state)
                nxt[a], nxt[b] = u, v
                graph.add(tuple(nxt), state)
    try:
        graph.prepare()
    except CycleError:
        return True
    return False


def two_sites(main, peer, awake, trace, retry):
    if awake:
        if main != peer:
            return main, peer, 1
        return main+1, trace(peer), 0
    if peer > main:
        return main, peer, 0
    return main, peer+1, int(not retry or main == peer+1)


def attempts(i, r, h):
    state = (i+1, r, 0)
    for _ in range(h):
        state = two_sites(*state, None, True)
        if state[2]:
            return True
    return False


class CarrierControls(unittest.TestCase):
    def test_two_sites(self):
        for mask in range(1 << 9):
            def response(x, y):
                return (mask >> (3*x+y)) & 1
            self.assertFalse(has_cycle(2, 3, response), mask)

    def test_all_lower_rows(self):
        for limits in product(*(range(i, 4) for i in range(4))):
            def response(x, y):
                return y <= limits[x]
            shuttle = any(response(i, i+1) for i in range(3))
            for faulty in (False, True):
                self.assertEqual(has_cycle(3, 4, response, faulty), shuttle, limits)

    def test_missing_lower_closure(self):
        # A distant response without the adjacent one does not suffice for
        # the local reduction. Under exact writing this table even permits
        # a longer cycle. Look for it in the full graph, not in a trace.
        def skipped(x, y):
            return y <= x or (x, y) == (0, 2)
        self.assertFalse(any(skipped(i, i+1) for i in range(2)))
        self.assertTrue(has_cycle(3, 3, skipped))

    def test_recovery_cover(self):
        for n, h in product(range(11), range(6)):
            coverage = [{i for i in range(n) if attempts(i, r, h)} for r in range(n)]
            for m in range(n+1):
                possible = any(len(set().union(*sets)) == n
                               for sets in combinations(coverage, m))
                self.assertEqual(possible, n <= m*h, (n, h, m))

    def test_clipped(self):
        for b in range(16):
            exact = clipped = (0, 0, 1)
            for t in range(2*b+11):
                if t <= 2*(b+1):
                    self.assertEqual(exact, clipped)
                if t >= 2*(b+1)+2:
                    self.assertEqual(clipped, (b+2, b+1, 1))
                exact = two_sites(*exact, lambda i: i, False)
                clipped = two_sites(*clipped, lambda i: min(i, b), False)


def compare_lean():
    code = """
import ActicaRecontactBridge
open UHM.Recontact
def emitPair (x : Pair) : IO Unit := IO.println s!"{x.main} {x.peer} {x.awake.toNat}"
def runTrial : IO Unit := do
  for a in [:9] do
    for b in [:9] do
      for awake in [false,true] do
        let x : Pair := ⟨a,b,awake⟩
        for r in [:10] do
          emitPair (tick (fun _ => r) x)
          emitPair (coupled (fun _ => r) x)
  for b in [:12] do
    for n in [:34] do
      emitPair (orbit (clip b) n)
  for i in [:18] do
    for r in [:20] do
      for h in [:21] do
        emitPair (Nat.repeat rearm h (spent i r))
#eval runTrial
"""
    result = subprocess.run(['lean', '-DwarningAsError=true', '--stdin'],
                            input=code, text=True, capture_output=True, check=False)
    if result.returncode:
        raise RuntimeError((result.stdout + result.stderr)[:1600])
    rows = iter(result.stdout.splitlines())
    checks = 0

    def check(case, expected):
        nonlocal checks
        actual = next(rows, None)
        if actual != ' '.join(map(str, expected)):
            raise AssertionError((case, expected, actual))
        checks += 1

    for a, b, awake, r, retry in product(range(9), range(9), range(2), range(10), range(2)):
        check((a, b, awake, r, retry), two_sites(a, b, awake, lambda _: r, retry))
    for b in range(12):
        state = (0, 0, 1)
        for t in range(34):
            check((b, t), state)
            state = two_sites(*state, lambda x: min(x, b), False)
    for i, r in product(range(18), range(20)):
        state = (i+1, r, 0)
        for h in range(21):
            check((i, r, h), state)
            if not state[2]:
                state = two_sites(*state, None, True)
    if next(rows, None) is not None:
        raise AssertionError('extra Lean output')
    print(f'Lean agrees on {checks} transitions, trajectory states and recovery trials')


if __name__ == '__main__' and sys.argv[1:] == ['--check-lean']:
    compare_lean()
elif __name__ == '__main__':
    unittest.main()
