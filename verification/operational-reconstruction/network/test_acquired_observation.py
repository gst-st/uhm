"""Independent controls for switching, information retention and paid contacts."""

from itertools import product
import subprocess
import sys
import unittest


def stroke(row, indices):
    if sum(row[i] for i in indices) == 2:
        for i in indices:
            row[i] ^= 1


def pulses(mask):
    """Apply the two four-site contacts directly in the original wire order."""
    row = [(mask >> i) & 1 for i in range(6)]
    original = row[:]
    for _ in range(4):
        stroke(row, [0, 2, 4, 5])
        yield row[5] != original[5]
        stroke(row, [0, 2, 4, 5])
        stroke(row, [0, 1, 2, 4])
        stroke(row, [0, 2, 3, 4])
        row = [row[i] for i in (0, 2, 4, 1, 3, 5)]
    if row != original:
        raise AssertionError((mask, row, original))


def move(b, s):
    # Solve the viability problem afresh instead of branching on a reading.
    options = [(b+1, s)]
    if s <= b:
        options.append((b, s+1))
    feasible = [(x, y) for x, y in options if x <= y]
    if len(feasible) != 1:
        raise AssertionError((b, s, feasible))
    return feasible[0]


def probe_path(w, commands):
    bits = []
    for b in commands:
        bits.append(w > b)
        w += int(w <= b)
    return tuple(bits)


class ObservationChecks(unittest.TestCase):
    def test_paid_window(self):
        for mask in range(64):
            opposite = sum(((mask >> i) ^ (mask >> 5)) & 1 for i in range(5))
            self.assertEqual(sum(pulses(mask)) > 0, 2 <= opposite <= 4)

    def test_no_skipping(self):
        # Enumerate all refusal paths with gaps allowed, then compare
        # their partitions. A gap can merge two distinct successes.
        gap = False
        for word in product(range(4), repeat=4):
            m = 0
            serial = True
            for b in word:
                serial &= b <= m
                m = max(m, b+1)
            for w, v in product(range(6), repeat=2):
                equal = probe_path(w, word) == probe_path(v, word)
                if serial:
                    self.assertEqual(equal, min(m, w) == min(m, v))
                elif equal and min(m, w) != min(m, v):
                    gap = True
        self.assertTrue(gap)

    def test_late_sensor(self):
        for b in range(30):
            outcomes = [s+int(s <= b) for s in (b, b+1)]
            self.assertEqual(outcomes[0], outcomes[1])
            self.assertNotEqual(move(b, b)[0], move(b, b+1)[0])


def compare_lean():
    code = """
import ActicaLearningTransfer
open UHM UHM.LearningLoop
def runExperiment : IO Unit := do
  for mask in [:64] do
    let bit := fun (i : Nat) => mask.testBit i
    let body : ReturnPort.Body := ((bit 0,bit 1,bit 2,bit 3,bit 4),bit 5)
    for w in [:12] do
      let mut pair := (Stage.ready (start w),body)
      for _ in [:97] do
        match pair.1 with
        | .ready x => IO.println s!"{x.handle} {x.load} {x.count} {x.prev.toNat}"
        | .sensed .. => IO.println "probe"
        | .routed .. => IO.println "route"
        pair := Powered.tick work pair
  for t in [:18] do
    for w in [:22] do
      let bits := replies (program 0 t) w
      let record := save true 0 bits
      for b in [:w+1] do
        IO.println (refused b record).toNat
#eval runExperiment
"""
    result = subprocess.run(['lean', '-DwarningAsError=true', '--stdin'],
                            input=code, text=True, capture_output=True, check=False)
    if result.returncode:
        raise RuntimeError((result.stdout + result.stderr)[:1600])
    rows = iter(result.stdout.splitlines())
    checked = 0
    for mask in range(64):
        period = list(pulses(mask))
        for w in range(12):
            b, s, stage = 0, w, 0
            trace = []
            for t in range(97):
                # Reconstruct the original load from the first success,
                # independently of the consecutive-refusal circuit.
                record = trace.index(False) if False in trace else len(trace)
                prev = int(not trace or trace[-1])
                expected = (f'{b} {s} {record} {prev}', 'probe', 'route')[stage]
                actual = next(rows, None)
                if actual != expected:
                    raise AssertionError((mask, w, t, expected, actual))
                checked += 1
                if period[t % 4]:
                    stage = (stage + 1) % 3
                    if stage == 0:
                        nb, ns = move(b, s)
                        trace.append(s == ns)
                        b, s = nb, ns
    decisions = 0
    for t in range(18):
        failures = set()
        for w in range(22):
            for b in range(w+1):
                choice = next(rows, None)
                if choice not in ('0', '1'):
                    raise AssertionError((t, w, b, choice))
                # No signal from the copy before the transferred decision.
                expected = move(b, w)[0] > b
                if int(choice) != expected:
                    failures.add(b)
                decisions += 1
        if failures != set(range(t, 21)):
            raise AssertionError((t, failures))
    if next(rows, None) is not None:
        raise AssertionError('extra Lean observations')
    print(f'Lean agrees at {checked} sampling points across 64 bodies and {decisions} delayed choices')


if __name__ == '__main__' and sys.argv[1:] == ['--check-lean']:
    compare_lean()
elif __name__ == '__main__':
    unittest.main()
