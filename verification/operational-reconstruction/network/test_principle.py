"""Test revision against complete continuation sets reconstructed from contacts."""

from itertools import combinations, product
import subprocess
import sys
import unittest

from test_criterion import available, extend, histories, record


ZERO = (0, 0)
UNITS = ((1, 0), (0, 1))


def add(u, v):
    return u[0]+v[0], u[1]+v[1]


def residuals(rows):
    """Translate all observed successes back to their possible extra demands."""
    points = available(rows)
    return {u: {(x-u[0], y-u[1]) for x, y in points if x >= u[0] and y >= u[1]}
            for u in points}


def comparisons(table, probes):
    # Every unavailable offer has the same empty continuation set.
    # Include a representative to test books missing even the zero probe.
    contexts = set(probes)
    passed = {u: zs & contexts for u, zs in table.items()}
    passed[len(table)+1, 0] = set()
    return {(u, v) for u, v in product(passed, repeat=2) if passed[v] <= passed[u]}


def inspect(table, probes):
    """Detect a failed translation of an approved comparison by a unit."""
    approved = comparisons(table, probes)
    for z in probes:
        for unit in UNITS:
            for u, v in approved:
                if (z in table.get(add(v, unit), ()) and
                        z not in table.get(add(u, unit), ())):
                    return add(z, unit)
    return None


def tick(rows, probes):
    z = inspect(residuals(rows), probes)
    return (extend(rows), probes) if z is None else (rows, (z,) + probes)


def subsets(points):
    for size in range(len(points)+1):
        yield from combinations(sorted(points), size)


def prepared():
    # The same three episodes, and two distinct ways of representing
    # their exact judgments at the same memory cost.
    rows = tuple(record(i, r) for i, r in ((2, 2), (1, 0), (0, 0)))
    return rows, ((0, 2), (0, 1), ZERO), ((1, 0), (0, 1), ZERO)


class PrincipleChecks(unittest.TestCase):
    def test_local_review_against_all_continuations(self):
        for size in range(6):
            for rows in histories(0, size):
                table = residuals(rows)
                full = comparisons(table, table)
                for rest in subsets(set(table) - {ZERO}):
                    probes = (ZERO,) + rest
                    before = comparisons(table, probes)
                    z = inspect(table, probes)
                    self.assertEqual(z is None, before == full, (rows, probes))
                    if z is None:
                        self.assertGreaterEqual(len(probes), size)
                    else:
                        self.assertNotIn(z, probes)
                        self.assertIn(z, table)
                        after = comparisons(table, (z,) + probes)
                        self.assertTrue(full <= after < before, (rows, probes, z))

    def test_unprotected_zero_invalidates_release(self):
        table = residuals((record(0, 0),))
        self.assertIsNone(inspect(table, ()))
        self.assertNotEqual(comparisons(table, ()), comparisons(table, table))

    def test_single_disagreement_after_any_small_prefix(self):
        for size in range(5):
            for old in histories(0, size):
                for p, q in product(range(3), repeat=2):
                    x, y = size+p, size+q
                    rows = old
                    while len(rows) <= x+y:
                        rows = (record(len(rows), len(rows)),) + rows
                    rows = (record(len(rows), y),) + rows
                    for j in range(1, x+1):
                        rows = (record(len(rows), y+1+2*j),) + rows
                    self.assertEqual(rows[len(rows)-size:], old)
                    table = residuals(rows)
                    self.assertEqual(table[size+1, size] - table.get((size, size+1), set()),
                                     {(p, q)}, (rows, p, q))

    def test_price_coverage(self):
        for level in range(6):
            # Construct the exposed edge using contact records of consecutive ranks.
            rows = tuple(record(i, max(0, 2*i-level)) for i in reversed(range(level+1)))
            table = residuals(rows)
            full = comparisons(table, table)
            for probes in subsets(table):
                prices = {2*x+y for x, y in probes}
                self.assertEqual(comparisons(table, probes) == full, prices == set(range(level+1)))

    def test_minimum_support(self):
        rows = tuple(record(i, r) for i, r in ((3, 2), (2, 0), (1, 1), (0, 0)))
        table = residuals(rows)
        necessary = {ZERO, (0, 1), (0, 2), (1, 0), (1, 1)}
        full = comparisons(table, table)
        for probes in subsets(table):
            self.assertEqual(comparisons(table, probes) == full, necessary <= set(probes))

    def test_equal_present_different_transfer(self):
        rows, left, right = prepared()
        table = residuals(rows)
        full = comparisons(table, table)
        self.assertEqual(len(left), len(right))
        for probes in (left, right):
            self.assertEqual(comparisons(table, probes), full)
            self.assertEqual(tick(rows, probes), (extend(rows), probes))
        following = residuals(extend(rows))
        first = comparisons(following, left)
        second = comparisons(following, right)
        self.assertIn(((2, 0), (1, 0)), first - second)
        self.assertIn(((1, 0), ZERO), second - first)

    def test_release_keeps_the_contact_path(self):
        rows, probes = (), (ZERO,)
        elapsed = 0
        for size in range(10):
            table = residuals(rows)
            full = comparisons(table, table)
            for _ in range(len(set(table) - set(probes))+1):
                self.assertEqual(len(rows) + len(probes), elapsed+1)
                self.assertEqual(len(probes), len(set(probes)))
                following, revised = tick(rows, probes)
                elapsed += 1
                if following != rows:
                    self.assertEqual(comparisons(table, probes), full)
                    self.assertEqual((following, revised), (extend(rows), probes))
                    self.assertLess(available(rows), available(following))
                    self.assertGreaterEqual(len(probes), size)
                    rows = following
                    break
                self.assertNotEqual(comparisons(table, probes), full)
                probes = revised
            else:
                self.fail(('no release', rows, probes))


def compare_lean():
    lines = ['import ActicaPrincipleLoop', 'open UHM.Principle']
    cases = []
    for size in range(4):
        for rows in histories(0, size):
            table = residuals(rows)
            for extra in subsets(set(table) - {ZERO}):
                cases.append((rows, (ZERO,) + extra))
    for rows, probes in cases:
        z = inspect(residuals(rows), probes)
        value = 'none' if z is None else f'some {z}'
        following, revised = tick(rows, probes)
        lines.append(f'example : inspect {list(probes)} {list(rows)} = {value} := by decide')
        lines.append(f'example : tick ({list(rows)}, {list(probes)}) = '
                     f'({list(following)}, {list(revised)}) := by decide')
    rows, left, right = prepared()
    table = residuals(extend(rows))
    for probes in (left, right):
        for u, v in (((2, 0), (1, 0)), ((1, 0), ZERO)):
            result = str((u, v) in comparisons(table, probes)).lower()
            lines.append(f'example : judge {list(probes)} {list(extend(rows))} {u} {v}'
                         f' = {result} := by decide')
    check = subprocess.run(['lean', '-DwarningAsError=true', '--stdin'],
                           input='\n'.join(lines)+'\n', text=True, capture_output=True)
    if check.returncode:
        raise RuntimeError((check.stdout+check.stderr)[:1600])
    print(f'Lean certified {len(cases)} reviews, {len(cases)} updates and 4 transferred judgments')


if __name__ == '__main__' and sys.argv[1:] == ['--check-lean']:
    compare_lean()
elif __name__ == '__main__':
    unittest.main()
