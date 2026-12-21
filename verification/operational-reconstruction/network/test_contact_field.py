"""Independent finite checks of contact costs, separation and feasible orders."""

from itertools import product
import subprocess
import sys
import unittest


# State x has its two requests at bits 1 and 2. A toggle is xor by that bit.
PORTS = (1, 2)
STATES = range(4)
EDGES = tuple(product(STATES, PORTS))
HOSTS = [tuple(i for i in range(3) if mask & (1 << i)) for mask in range(1, 8)]


def loans(hosts):
    """Minimize external assignments over all injective partial matchings."""
    values = []
    for x in STATES:
        active = [places for bit, places in zip(PORTS, hosts) if x & bit]
        choices = [places + (None,) for places in active]
        values.append(min(assignment.count(None) for assignment in product(*choices)
                          if len({p for p in assignment if p is not None})
                          == len(active) - assignment.count(None)))
    return values


def integrate(g):
    """Assign a potential along a spanning tree, checking every non-tree edge."""
    energy = {0: 0}
    work = [0]
    while work:
        x = work.pop()
        for i in PORTS:
            y = x ^ i
            candidate = energy[x] + g[x, i]
            if y not in energy:
                energy[y] = candidate
                work.append(y)
            elif energy[y] != candidate:
                return None
    return energy


def rows(energy, reserves):
    """Issue the prescribed endpoint difference plus a temporary deposit."""
    table = {}
    for x, i in EDGES:
        d = energy[x ^ i] - energy[x]
        table[x, i] = (reserves[x, i] + max(0, d), reserves[x, i] + max(0, -d))
    return table


def execute(table, x, credit, word):
    for i in word:
        take, give = table[x, i]
        if credit < take:
            return None
        x ^= i
        credit += give - take
    return x, credit


def visit(table, x, credit):
    """Run actual replies to exhaustion, retaining the register at every visit."""
    reached = {x: credit}
    stack = [x]
    while stack:
        u = stack.pop()
        for i in PORTS:
            out = execute(table, u, reached[u], [i])
            if out is None:
                continue
            v, remaining = out
            if v not in reached:
                reached[v] = remaining
                stack.append(v)
            elif reached[v] != remaining:
                raise AssertionError("two balances at the same vertex")
    return reached


def unblocked(energy, reserves, budget):
    """Enumerate all closed vertex sets, independently of the route search."""
    enabled = [(u, u ^ i) for u, i in EDGES
               if max(energy[u], energy[u ^ i]) + reserves[u, i] <= budget]
    pool = {x: set(STATES) for x in STATES}
    for mask in range(1, 16):
        subset = {u for u in STATES if mask & (1 << u)}
        if all(u not in subset or v in subset for u, v in enabled):
            for u in subset:
                pool[u].intersection_update(subset)
    return pool


class ContactChecks(unittest.TestCase):
    def test_integrability(self):
        for values in product((-1, 0, 1), repeat=len(EDGES)):
            g = dict(zip(EDGES, values))
            inverse = all(g[x, i] == -g[x ^ i, i] for x, i in EDGES)
            square = all(g[x, 1] + g[x ^ 1, 2] == g[x, 2] + g[x ^ 2, 1] for x in STATES)
            self.assertEqual(integrate(g) is not None, inverse and square, values)

    def test_incomplete_cube(self):
        # Remove opposite vertices. A nonzero circulation can now survive
        # all local square tests and all edge reversals.
        ring = (1, 3, 2, 6, 4, 5)
        edges = {(x, x ^ bit) for x in ring for bit in (1, 2, 4) if x ^ bit in ring}
        positive = set(zip(ring, ring[1:] + ring[:1]))
        self.assertEqual(edges, positive | {(y, x) for x, y in positive})
        self.assertFalse(any(all(v in ring for v in (x ^ i, x ^ j, x ^ i ^ j))
                             for x in ring for i, j in ((1, 2), (1, 4), (2, 4))))
        g = {(x, y): int((x, y) in positive) - int((y, x) in positive) for x, y in edges}
        self.assertTrue(all(g[x, y] == -g[y, x] for x, y in edges))
        self.assertEqual(sum(g[edge] for edge in positive), 6)

    def test_minimal_symmetric_controllers(self):
        # The first coordinate is occupancy. Complementing the second
        # exchanges the owners and the two empty representatives.
        states = tuple(product((0, 1), repeat=2))
        mirror = {x: (x[0], 1 - x[1]) for x in states}
        signatures = []
        for marks in product((0, 1), repeat=4):
            step = {x: (1 - x[0], m) for x, m in zip(states, marks)}
            if all(step[mirror[x]] == mirror[step[x]] for x in states):
                signatures.append(tuple(step[step[x]] for x in states))
        self.assertCountEqual(signatures, [states, tuple(mirror.values())] * 2)

    def test_energy_cuts(self):
        # Three unoriented, nontrivial cuts. The third bit can enable a
        # coupling that is invisible when only the empty background is probed.
        for e in product((0, 1), repeat=8):
            for i in (1, 2, 4):
                independent = all(e[x ^ i] - e[x] == e[x ^ i ^ j] - e[x ^ j]
                                  for x in range(8) for j in (1, 2, 4) if j != i)
                separated = all(e[x] + e[y] == e[(x & i) | (y & ~i)] + e[(x & ~i) | (y & i)]
                                for x, y in product(range(8), repeat=2))
                self.assertEqual(independent, separated, (e, i))

    def test_path_cuts(self):
        # All combinations of binary state energies and binary directed deposits.
        for energy in product((0, 1), repeat=4):
            for values in product((0, 1), repeat=len(EDGES)):
                reserves = dict(zip(EDGES, values))
                table = rows(energy, reserves)
                reversible = all(table[x, i] == table[x ^ i, i][::-1] for x, i in EDGES)
                for budget in range(3):
                    allowed = unblocked(energy, reserves, budget)
                    for x in STATES:
                        if energy[x] > budget:
                            continue
                        credit = budget - energy[x]
                        found = visit(table, x, credit)
                        self.assertEqual(found, {y: budget - energy[y] for y in allowed[x]})
                        if reversible:
                            for i in PORTS:
                                out = execute(table, x, credit, [i])
                                if out is not None:
                                    self.assertEqual(visit(table, *out), found)

    def test_host_eligibility(self):
        zero = dict.fromkeys(EDGES, 0)
        for a, b in product(HOSTS, repeat=2):
            energy = loans((a, b))
            curvature = energy[3] - energy[1] - energy[2] + energy[0]
            self.assertEqual(curvature, int(a == b and len(a) == 1))
            table = rows(energy, zero)
            for n in range(3):
                self.assertEqual(execute(table, 1, n, [1, 2]), (2, n))
                self.assertEqual(execute(table, 1, n, [2, 1]),
                                 None if curvature > n else (2, n))

    def test_order_from_deposit_only(self):
        reserve = {edge: int(edge in ((1, 2), (3, 2))) for edge in EDGES}
        table = rows((0, 0, 0, 0), reserve)
        self.assertEqual(execute(table, 0, 0, [2, 1]), (3, 0))
        self.assertIsNone(execute(table, 0, 0, [1, 2]))
        self.assertEqual(execute(table, 0, 1, [1, 2]), (3, 1))
        # A reversible detour can still start a longer successful word.
        self.assertEqual(execute(table, 0, 0, [1, 1, 2, 1]), (3, 0))


def compare_lean():
    """Compare compiled Lean replies, including refusals, with direct matching."""
    source = """import ActicaContactSupply
open UHM.ContactSupply UHM.ContactRow UHM.ContactField UHM.ContactOrder
def hosts (n : Nat) := (List.range 3).filter fun i => n.testBit i
def code (x : State Bool) : Nat := (x false).toNat + 2*(x true).toNat
def checks : IO Unit := do
  for a in [1:8] do
    for b in [1:8] do
      IO.println (seats (hosts a) (hosts b))
  for k in [0:4] do
    for deposit in [false,true] do
      let T : Table Bool := fun x i =>
        let p := device k x i
        let d := (deposit && i && x false).toNat
        (p.1+d, p.2+d)
      let E := potential (fee T) [true,false,true]
      for z in [0:4] do
        let x : State Bool := fun i => z.testBit i.toNat
        IO.println (E x)
        for i in [false,true] do
          IO.println (rim T E x i)
          let p := extract (reply (T x i)) 4
          IO.println s!"{p.1} {p.2}"
          let q := pair T x i (!i)
          IO.println s!"{q.1} {q.2}"
          for n in [0:4] do
            match run T x n [i,!i] with
            | none => IO.println "refused"
            | some (y,m) => IO.println s!"{code y} {m}"
#eval checks
"""
    result = subprocess.run(["lean", "-DwarningAsError=true", "--stdin"],
                            text=True, input=source, stdout=subprocess.PIPE)
    if result.returncode:
        raise RuntimeError(result.stdout)
    stream = iter(result.stdout.splitlines())

    def check(expected, context):
        actual = next(stream, None)
        if actual != str(expected):
            raise AssertionError((context, expected, actual))

    for a, b in product(HOSTS, repeat=2):
        check(2 - loans((a, b))[3], (a, b))
    for k, deposit in product(range(4), (0, 1)):
        energy = loans((tuple(range(k)),) * 2)
        reserves = {(x, i): deposit * int(i == 2 and x & 1) for x, i in EDGES}
        table = rows(energy, reserves)
        for x in STATES:
            check(energy[x], (k, deposit, x))
            for i in PORTS:
                case = (k, deposit, x, i)
                check(max(energy[x], energy[x ^ i]) + reserves[x, i], case)
                take, give = table[x, i]
                check(f"{take} {give}", case)
                replies = [execute(table, x, n, [i, 3 ^ i]) for n in range(4)]
                first = next(n for n, out in enumerate(replies) if out is not None)
                check(f"{first} {replies[first][1]}", case)
                for n, out in enumerate(replies):
                    check("refused" if out is None else f"{out[0]} {out[1]}", (*case, n))
    if next(stream, None) is not None:
        raise AssertionError("unexpected output")
    print("Lean agrees on 49 eligibility pairs and 256 ordered trials including refusals")


if __name__ == "__main__":
    if sys.argv[1:] == ["--check-lean"]:
        compare_lean()
    else:
        unittest.main()
