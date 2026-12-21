"""Exhaustive four-site checks of conditional exchange, period three and birth."""

from itertools import combinations, product
import subprocess
import sys
import unittest


# A state is a set of occupied sites, packed in square order, low bit first.
SITES = (1, 2, 4, 8)
EDGES = tuple(a | b for a, b in combinations(SITES, 2))
DONOR = 16
HOSTS = [pool for n in range(1, 4) for pool in product(range(3), repeat=n)]


def subsets(items):
    for n in range(len(items) + 1):
        yield from map(frozenset, combinations(items, n))


def families():
    mandatory = frozenset((0, *SITES))
    for extra in subsets(sorted(set(range(16)) - mandatory)):
        legal = mandatory | extra
        if all((x & ~bit) in legal for x in extra for bit in SITES):
            yield legal


def connected(edges):
    reached = SITES[0]
    while True:
        previous = reached
        for e in edges:
            if reached & e:
                reached |= e
        if reached == previous:
            return reached == 15


def swap(x, e):
    return x ^ e if (x & e).bit_count() == 1 else x


def attempt(legal, x, y):
    return y if x in legal and y in legal else x


def stock_table(legal, e, bit):
    """Apply both exchanges, checking the intermediate state independently."""
    extended = legal | {x | DONOR for x in legal}
    result = []
    for z in range(32):
        y = attempt(extended, z, swap(z, e))
        result.append(attempt(extended, y, swap(y, bit | DONOR)))
    return result


def assignments(a, b):
    """Enumerate actual injective placements for every pattern of requests."""
    legal = set()
    for x in range(16):
        pools = [pool for bit, pool in ((2, a), (4, b)) if x & bit]
        if any(len(set(p)) == len(pools) for p in product(*pools)):
            legal.add(x)
    return legal


def produce(legal, x, resource):
    # The receiver is empty. Try the preferred placement and then the
    # original landing site of the extra mark, preserving the whole parent.
    if not resource or x & 12 or x not in legal:
        return None
    return next(y for y in (x | 4, x | 8) if y in legal)


class FirstBitChecks(unittest.TestCase):
    def test_square(self):
        triples = 0
        for legal in subsets(range(4)):
            def run(x, first, second):
                y = attempt(legal, x, x ^ first)
                return attempt(legal, y, y ^ second)

            table = [run(x, 1, 2) for x in range(4)]
            for x, y in enumerate(table):
                self.assertEqual(run(y, 2, 1), x)
                third = x != y and table[table[y]] == x
                self.assertEqual(third, x in legal and len(legal) == 3)
                self.assertEqual(table[y] == x, not third)
                self.assertEqual(y != run(x, 2, 1), third)
                triples += third
        self.assertEqual(triples, 12)

    def test_network(self):
        graphs = [g for g in subsets(EDGES) if connected(g)]
        self.assertEqual(len(graphs), 38)
        tested = mixed = blocked = fork_count = triple_count = 0
        for legal in families():
            unequal = any(x.bit_count() == y.bit_count() and y not in legal
                          for x in legal for y in range(16))
            barriers, forks, copies, cycles = set(), set(), set(), set()
            for e in EDGES:
                if any(swap(x, e) not in legal for x in legal):
                    barriers.add(e)
                response = {x: attempt(legal, x, swap(x, e)) for x in legal}
                for bit in SITES:
                    if bit & e:
                        continue
                    table = stock_table(legal, e, bit)
                    for z, y in enumerate(table):
                        self.assertEqual(z.bit_count(), y.bit_count())
                        self.assertEqual(z % DONOR in legal, y % DONOR in legal)
                        if z % DONOR not in legal:
                            self.assertEqual(z, y)
                        if table[y] != z:
                            self.assertEqual(table[table[y]], z)
                            cycles.add(e)
                            triple_count += 1
                    for x in legal:
                        if x & bit or (x | bit) not in legal:
                            continue
                        # Compare the two outputs with identical initial exterior.
                        a, b = response[x], response[x | bit]
                        copied = not (a & bit) and bool(b & bit) and bool((a ^ b) & e)
                        fork = swap(x, e) in legal and swap(x | bit, e) not in legal
                        self.assertEqual(copied, fork, (legal, e, x, bit))
                        if copied:
                            copies.add(e)
                        if fork:
                            forks.add(e)
                            fork_count += 1
                            start, one, two = x | DONOR, swap(x, e) | DONOR, x | bit
                            self.assertEqual((table[start], table[one], table[two]),
                                             (one, two, start))
            blocked += len(barriers)
            self.assertEqual(barriers, cycles)
            self.assertEqual(barriers, forks)
            for graph in graphs:
                for witnesses in (barriers, forks, copies, cycles):
                    self.assertEqual(bool(witnesses & graph), unequal, (legal, graph, witnesses))
                tested += 1
                mixed += unequal
        self.assertEqual((tested, mixed), (4332, 4180))
        self.assertEqual((blocked, fork_count, triple_count), (492, 744, 2232))

    def test_robust_coverage(self):
        # Before the first refusal only the set visited by free prefixes matters.
        rules = list(families())
        tested = 0
        for start in range(16):
            layer = {y for y in range(16) if y.bit_count() == start.bit_count()}
            relevant = [rule for rule in rules if start in rule and layer - rule]
            for others in subsets(sorted(layer - {start})):
                seen = others | {start}
                guaranteed = all(seen - rule for rule in relevant)
                self.assertEqual(guaranteed, start.bit_count() < 2 or seen == layer)
                for missed in layer - seen:
                    if missed.bit_count() < 2:
                        continue
                    avoid = frozenset(y for y in range(16) if y & missed != missed)
                    self.assertIn(avoid, relevant)
                    self.assertEqual(layer - avoid, {missed})
                    self.assertTrue(seen <= avoid)
                tested += 1
        self.assertEqual(tested, 258)

        # Each edge of the path moves twice, but the forbidden pair never occurs.
        x = 1 | 4
        seen = [x]
        hidden = 2 | 8
        legal = {y for y in range(16) if y & hidden != hidden}
        for e in (3, 3, 6, 6, 12, 12):
            y = attempt(legal, x, swap(x, e))
            self.assertNotEqual(x, y)
            x = y
            seen.append(y)
        self.assertEqual(seen, [5, 6, 5, 3, 5, 9, 5])

    def test_optional_refusals(self):
        # All local safe policies on legal inputs. The two singleton moves
        # are mandatory. Even the two directions of a swap may differ.
        policies = 0
        for legal in families():
            for e in EDGES:
                required = {i for i in SITES if i & e}
                outside = set(SITES) - required
                optional = sorted(x for x in legal - required
                                  if swap(x, e) != x and swap(x, e) in legal)
                forced = True
                for chosen in subsets(optional):
                    policies += 1
                    moves = required | chosen
                    if not any(not x & k and (x | k) in legal and (x | k) not in moves
                               for x in moves for k in outside):
                        forced = False
                self.assertEqual(forced, any(swap(x, e) not in legal for x in legal), (legal, e))
        self.assertEqual(policies, 5616)

    def test_birth(self):
        successful = 0
        for a, b in product(HOSTS, repeat=2):
            legal = assignments(a, b)
            same_host = len(set(a + b)) == 1
            for x in range(16):
                self.assertEqual(x in legal, (x & 6).bit_count() <= (1 if same_host else 2))
                self.assertIsNone(produce(legal, x, False))
            for parent in (1, 2):
                y = produce(legal, parent, True)
                self.assertEqual(y & 3, parent)
                self.assertEqual(y.bit_count(), 2)
                self.assertEqual(y >> 2 == parent, parent == 1 or same_host)
            successful += produce(legal, 2, True) == 10
        self.assertEqual((len(HOSTS)**2, successful), (1521, 27))


def compare_lean():
    """Run the actual Lean operations over all inputs, including illegal states."""
    masks = [sum(1 << x for x in legal) for legal in families()]
    source = """import ActicaControlBirth
open UHM UHM.ControlBirth
def slot (i : Nat) : Slot := (i.testBit 1, i.testBit 0)
def number (i : Slot) := 2*i.1.toNat + i.2.toNat
def field (x : Nat) : Bits := fun i => x.testBit (number i)
def code (s : Bits) := (ContactIndependence.square.map fun i =>
  (s i).toNat * 2^(number i)).sum
def masks : List Nat := MASKS
def pools : List (List Nat) := POOLS
def checks : IO Unit := do
  for a in pools do
    for b in pools do
      IO.println (ContactSupply.seats a b)
  for n in [0:4] do
    for x in [0:16] do
      IO.println (allowed n (field x)).toNat
      for r in [false,true] do
        match produce n (field x) r with
        | none => IO.println "refused"
        | some y => IO.println (code y)
  for mask in masks do
    let K := fun s => mask.testBit (code s)
    for i in [0:4] do
      for j in [i+1:4] do
        for k in [0:4] do
          if k != i && k != j then
            for x in [0:32] do
              let z := fun t : Option Slot => x.testBit ((t.map number).getD 4)
              let y := ControlStock.tick K (slot i, slot j) (slot k) z
              IO.println (code (ControlStock.visible y) + 16*(y none).toNat)
#eval checks
""".replace("MASKS", str(masks)).replace("POOLS", str(list(map(list, HOSTS))))
    result = subprocess.run(["lean", "-DwarningAsError=true", "--stdin"],
                            text=True, input=source, stdout=subprocess.PIPE)
    if result.returncode:
        raise RuntimeError(result.stdout[:2000])
    stream = iter(result.stdout.splitlines())

    def check(expected, context):
        actual = next(stream, None)
        if actual != str(expected):
            raise AssertionError((context, expected, actual))

    for a, b in product(HOSTS, repeat=2):
        check(max((x & 6).bit_count() for x in assignments(a, b)), (a, b))
    for n in range(4):
        legal = assignments(range(n), range(n))
        for x in range(16):
            check(int(x in legal), (n, x))
            for r in (False, True):
                y = produce(legal, x, r)
                check("refused" if y is None else y, (n, x, r))
    count = 0
    for legal, e, bit in product(families(), EDGES, SITES):
        if not e & bit:
            for x, y in enumerate(stock_table(legal, e, bit)):
                check(y, (legal, e, bit, x))
                count += 1
    if next(stream, None) is not None:
        raise AssertionError("unexpected output")
    print(f"Lean agrees on {len(HOSTS)**2} host pairs, 64 admission checks, "
          f"128 production trials and {count} donor transitions")


if __name__ == "__main__":
    if sys.argv[1:] == ["--check-lean"]:
        compare_lean()
    else:
        unittest.main()
