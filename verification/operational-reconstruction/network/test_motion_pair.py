"""Compare physical one-unit moves with path costs and partial final demands."""

from collections import deque
from itertools import combinations, permutations, product
from math import inf
import subprocess
import sys
import unittest


def legal_costs(edges, start):
    """BFS over *fillings*. Intermediate occupied sites cannot be overwritten."""
    moves = [(1 << a, 1 << b) for a, b in edges]
    costs = {start: 0}
    queue = deque([start])
    while queue:
        x = queue.popleft()
        for a, b in moves:
            if x & a and not x & b:
                y = (x ^ a) | b
                if y not in costs:
                    costs[y] = costs[x] + 1
                    queue.append(y)
    return costs


def target_cost(costs, on, off):
    return min((c for y, c in costs.items() if y & on == on and not y & off), default=inf)


def distances(sites, edges):
    """Shortest paths on *positions*, computed without seeing a filling."""
    dist = [[0 if i == j else inf for j in sites] for i in sites]
    for i, j in edges:
        dist[i][j] = 1
    for k, i, j in product(sites, repeat=3):
        dist[i][j] = min(dist[i][j], dist[i][k] + dist[k][j])
    return dist


def free_trials(sites):
    """Include inconsistent masks and already satisfied requirements."""
    states = range(1 << len(sites))
    for x in states:
        costs = legal_costs(permutations(sites, 2), x)
        for on, off in product(states, repeat=2):
            yield x, on, off, target_cost(costs, on, off)


def commands(layer):
    """Partition a fixed occupancy layer into fixed points and admissible pairs."""
    if not layer:
        yield ()
        return
    x, *rest = layer
    for tail in commands(rest):
        yield ((x, x), *tail)
    for y in rest:
        # Return forces a two-cycle. At most one occupied position may
        # be vacated, so exactly one other position must become occupied.
        if (x ^ y).bit_count() == 2:
            for tail in commands([z for z in rest if z != y]):
                yield ((x, y), (y, x), *tail)


def rectangles_hold(f, trials):
    # Sum of bit vectors as integers, not addition of packed bit masks.
    return all((f[x] | f[w]) == (f[u] | f[v]) and (f[x] & f[w]) == (f[u] & f[v])
               for x, u, v, w in trials)


class MotionChecks(unittest.TestCase):
    def test_activation_census(self):
        levels = [[x for x in range(16) if x.bit_count() == i] for i in range(5)]
        cubes = [(x, x | a, x | b, x | a | b) for x in range(16)
                 for a, b in combinations(levels[1], 2) if not x & (a | b)]
        # Disjoint moves at weight two give complementary pairs of opposite corners.
        double = [(x, u, v, x ^ 15) for x in levels[2] for u, v in combinations(levels[2], 2)
                  if u ^ v == 15 and x not in (u, v)]
        self.assertEqual((len(cubes), len(double)), (24, 12))
        ordered = [(x, y) for x, y in product(range(16), repeat=2) if x & y == x]
        elementary = {tuple(x ^ pair if (x & pair).bit_count() == 1 else x for x in range(16))
                      for pair in [0, *levels[2]]}
        seen, accepted = set(), set()
        limited = 0
        for parts in product(*(commands(layer) for layer in levels)):
            image = dict(pair for part in parts for pair in part)
            f = tuple(image[x] for x in range(16))
            self.assertNotIn(f, seen)
            seen.add(f)
            self.assertTrue(all(f[f[x]] == x and f[x].bit_count() == x.bit_count()
                                and (x & ~f[x]).bit_count() <= 1 for x in range(16)))
            ordered_outputs = all(f[x] & f[y] == f[x] for x, y in ordered)
            self.assertEqual(ordered_outputs, f[0] == 0 and rectangles_hold(f, cubes))
            limited += rectangles_hold(f, double)
            if ordered_outputs:
                accepted.add(f)
                self.assertTrue(rectangles_hold(f, double))
        self.assertEqual(accepted, elementary)
        self.assertEqual((len(seen), limited, len(accepted)), (5100, 700, 7))

    def test_directed(self):
        sites = range(4)
        arcs = tuple(permutations(sites, 2))
        masks = tuple((i, j, (1 << i) | (1 << j)) for i, j in combinations(sites, 2))
        filled = {x: tuple(i for i in sites if x & (1 << i)) for x in range(16)}
        assignments = {
            x: [(y, tuple(permutations(ys))) for y, ys in filled.items() if len(xs) == len(ys)]
            for x, xs in filled.items()
        }
        for bits in product((False, True), repeat=len(arcs)):
            edges = tuple(e for e, present in zip(arcs, bits) if present)
            d = distances(sites, edges)
            for x, origins in filled.items():
                costs = legal_costs(edges, x)
                # An assignment ignores exclusion during transport. Test its
                # minimum against actual legal moves for all full targets.
                for y, candidates in assignments[x]:
                    best = min(sum(d[u][v] for u, v in zip(origins, dest)) for dest in candidates)
                    self.assertEqual(costs.get(y, inf), best, (edges, x, y))

                holes = filled[x ^ 15]
                single = {}
                for i in sites:
                    single[i] = (min((d[i][v] for v in holes), default=inf) if i in origins
                                 else min((d[u][i] for u in origins), default=inf))
                    bit = 1 << i
                    self.assertEqual(target_cost(costs, ~x & bit, x & bit), single[i], (edges, x, i))
                for i, j, mask in masks:
                    if x & mask == 0:
                        best = min((d[u][i] + d[v][j] for u, v in permutations(origins, 2)),
                                   default=inf)
                    elif x & mask == mask:
                        best = min((d[i][u] + d[j][v] for u, v in permutations(holes, 2)),
                                   default=inf)
                    else:
                        direct = d[i][j] if i in origins else d[j][i]
                        best = min(direct, single[i] + single[j])
                    self.assertEqual(target_cost(costs, ~x & mask, x & mask), best, (edges, x, i, j))

    def test_direct_demands(self):
        for x, on, off, actual in free_trials(range(4)):
            fits = (not on & off and on.bit_count() <= x.bit_count()
                    and off.bit_count() <= 4 - x.bit_count())
            want = max((on & ~x).bit_count(), (off & x).bit_count()) if fits else inf
            self.assertEqual(actual, want, (x, on, off))

    def test_joint_savings(self):
        # Every position may be required occupied, required vacant, or unconstrained.
        masks = [(a, b) for a, b in product(range(16), repeat=2) if not a & b]
        self.assertEqual(len(masks), 3**4)
        for x in range(16):
            costs = legal_costs(permutations(range(4), 2), x)
            price = {(a, b): target_cost(costs, a, b) for a, b in product(range(16), repeat=2)}
            for (a, b), (c, d) in product(masks, repeat=2):
                joint = price[a | c, b | d]
                context = x, (a, b), (c, d)
                fits = (not (a | c) & (b | d) and (a | c).bit_count() <= x.bit_count()
                        and (b | d).bit_count() <= 4 - x.bit_count())
                self.assertEqual(joint != inf, fits, context)
                if not fits:
                    continue
                first, second = price[a, b], price[c, d]
                l1, l2 = (a & ~x).bit_count(), (c & ~x).bit_count()
                r1, r2 = (b & x).bit_count(), (d & x).bit_count()
                left = (first - l1) + (second - l2) + (a & c & ~x).bit_count()
                right = (first - r1) + (second - r2) + (b & d & x).bit_count()
                saving = first + second - joint
                self.assertEqual(saving, min(left, right), context)
                if not (a | b) & (c | d):
                    self.assertEqual(saving > 0, (l1 - r1) * (l2 - r2) < 0, context)

    def test_three_requests(self):
        costs = legal_costs(permutations(range(5), 2), 0b00011)
        for i, j in combinations((2, 3, 4), 2):
            self.assertEqual(target_cost(costs, (1 << i) | (1 << j), 0), 2)
        self.assertEqual(target_cost(costs, 0b11100, 0), inf)

    def test_regimes(self):
        # The same edge can satisfy two changes at once.
        costs = legal_costs([(0, 1)], 1)
        self.assertEqual([target_cost(costs, on, off) for on, off in [(2, 0), (0, 1), (2, 1)]],
                         [1, 1, 1])
        # Separated routes give no savings.
        costs = legal_costs([(0, 2), (1, 3)], 3)
        self.assertEqual([target_cost(costs, on, off) for on, off in [(8, 0), (0, 1), (8, 1)]],
                         [1, 1, 2])
        # Two destinations compete for the nearest origin. Without a
        # replacement route joint completion is impossible.
        for route, joint in [([(3, 0)], 3), ([], inf)]:
            costs = legal_costs([(0, 1), (0, 2)] + route, 9)
            self.assertEqual([target_cost(costs, on, 0) for on in (2, 4, 6)], [1, 1, joint])

    def test_union_of_contacts_can_lie(self):
        # The second edge exists only with a third occupied site as a
        # catalyst. The union of all visible edges overstates reachability.
        def enabled(x):
            return [(0, 1)] + ([(1, 2)] if x & 8 else [])

        self.assertIn((1, 2), enabled(10))
        union = {e for x in range(16) for e in enabled(x)}
        self.assertEqual(legal_costs(union, 1)[4], 2)
        self.assertEqual(legal_costs(enabled(1), 1), {1: 0, 2: 1})
        self.assertEqual(legal_costs(enabled(2), 2), {2: 0})

    def test_joint_activation(self):
        # Try every relabelling of the four endpoints. Every fixed word
        # of swaps induces a permutation. The control bit breaks this law.
        orders = tuple(permutations(range(4)))
        for a, b, c, d in orders:
            x, u, v, w = ({a, c}, {b, c}, {a, d}, {b, d})
            for perm in orders:
                def apply(z):
                    return {perm[i] for i in z}

                if all(apply(z) == z for z in (x, u, v)):
                    self.assertEqual(apply(w), w)

            def control(z):
                return z ^ {a, d} if b in z and len(z & {a, d}) == 1 else z

            self.assertEqual([control(z) for z in (x, u, v, w)], [x, u, v, {a, b}])
            for bits in product((False, True), repeat=4):
                z = {i for i, flag in enumerate(bits) if flag}
                self.assertEqual(control(control(z)), z)
                self.assertEqual(len(control(z)), len(z))
                self.assertLessEqual(len(z - control(z)), 1)


def compare_lean():
    """Check both the closed form and the actual feedback trajectory against BFS."""
    source = """import ActicaMotionHorizon
open UHM.BondTree UHM.MotionHorizon
open UHM.DirectDemand
abbrev Sites := Fin 4
def field (n : Nat) (i : Sites) : Bool := n.testBit i.val
def assess (x on off : Sites → Bool) : String :=
  let vs := List.finRange 4
  letI : Decidable (Fits vs on off x) := by unfold Fits Disjoint; infer_instance
  if Fits vs on off x then toString (distance vs on off x) else "refused"
def checks : IO Unit := do
  for x in [0:16] do
    for on in [0:16] do
      for off in [0:16] do
        IO.println (assess (field x) (field on) (field off))
#eval checks
abbrev Small := Fin 3
def readBits (x : Field Small) : Nat :=
  ((List.finRange 3).map fun i => (x i).toNat * 2^i.val).sum
-- Materialize the controller once per graph and goal. Check that the
-- shared lookup is definitionally the actual source step.
def advance (vs : List Small) (rows : Layer Small) (x : Field Small) :=
  (readRow vs rows x).2
example (cs : List (Edge Small)) (q : Field Small → Bool) (vs : List Small) :
    advance vs (table exchange cs q vs (2^vs.length)) = feedback exchange cs q vs := rfl
def runs : IO Unit := do
  let pairs : List (Edge Small) := [(0,1),(0,2),(1,2)]
  for g in [0:8] do
    let cs := (pairs.zipIdx.filter fun p => g.testBit p.2).map Prod.fst
    for y in [0:8] do
      let q := fun z => readBits z == y
      let vs := List.finRange 3
      let rows := table exchange cs q vs (2^vs.length)
      for x in [0:8] do
        let mut z : Field Small := fun i => x.testBit i.val
        for _ in [0:4] do
          IO.println (readBits z)
          z := advance vs rows z
#eval runs
"""
    result = subprocess.run(["lean", "-DwarningAsError=true", "--stdin"],
                            text=True, input=source, stdout=subprocess.PIPE)
    if result.returncode:
        diagnostics = [s for s in result.stdout.splitlines() if s != "refused" and not s.isdigit()]
        raise RuntimeError((result.returncode, diagnostics[:30]))
    stream = iter(result.stdout.splitlines())
    feasible = 0
    for x, on, off, cost in free_trials(range(4)):
        expected = "refused" if cost == inf else str(cost)
        actual = next(stream, None)
        if actual != expected:
            raise AssertionError((x, on, off, expected, actual))
        feasible += cost != inf
    pairs = list(combinations(range(3), 2))
    for graph in range(8):
        edges = [(u, v) for i, pair in enumerate(pairs) if graph & (1 << i)
                 for u, v in (pair, pair[::-1])]
        one_step = {x: {y for y, d in legal_costs(edges, x).items() if d <= 1}
                    for x in range(8)}
        for y in range(8):
            for x in range(8):
                costs = legal_costs(edges, x)
                prev = x
                for n in range(4):
                    z = int(next(stream))
                    if z not in (one_step[prev] if n else {x}) or (
                            (z == y) != (costs.get(y, inf) <= n)):
                        raise AssertionError((edges, x, y, n, prev, z))
                    prev = z
    if next(stream, None) is not None:
        raise AssertionError("unexpected output")
    print(f"Lean agrees on {feasible} feasible demands, {16**3 - feasible} refusals "
          "and 2048 feedback states")


if __name__ == "__main__":
    if sys.argv[1:] == ["--check-lean"]:
        compare_lean()
    else:
        unittest.main()
