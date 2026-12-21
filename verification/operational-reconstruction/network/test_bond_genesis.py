"""Exact raw-site controls and an independent search over three-patch modes."""

from collections import Counter
from itertools import combinations, product
import subprocess
import sys
import unittest


PATCHES = tuple(product(range(2), repeat=4))
SHELL = tuple(p for p in PATCHES if sum(p) == 2)
MODES = tuple(product(range(3), repeat=3))

# Control patch, target patch, control mode, two target sockets.
# Socket i refers to physical site i+1, leaving the polarity at site 0.
WORD = (
    (0, 1, 2, 0, 2),
    (1, 2, 0, 0, 1),
    (2, 1, 0, 0, 1),
    (1, 0, 0, 1, 2),
    (1, 2, 0, 0, 2),
    (2, 1, 0, 0, 2),
    (1, 0, 2, 0, 1),
    (1, 0, 1, 0, 2),
    (0, 1, 1, 0, 1),
    (1, 0, 0, 0, 1),
)


def paired(p):
    return p[0] + p[1] == p[2] + p[3] == 1


def mode(p):
    return p[1:].index(p[0]) if sum(p) == 2 else None


def run(chain, word=WORD):
    patches = list(chain)
    for c, t, signal, a, b in word:
        if mode(patches[c]) == signal:
            p = list(patches[t])
            p[a+1], p[b+1] = p[b+1], p[a+1]
            patches[t] = tuple(p)
    return tuple(patches)


def gate_masks():
    """Bit i of a subset denotes the ith mode triple in base-three order."""
    for c, t, signal in MODES:
        if abs(c - t) != 1:
            continue
        for a, b in combinations(range(3), 2):
            low = sum(1 << i for i, w in enumerate(MODES) if w[c] == signal and w[t] == a)
            # Increasing the target digit from a to b moves each bit this far.
            yield (c, t, signal, a, b), (low, (b-a) * 3**(2-t))


def apply_mask(mask, low, shift):
    # Toggle both ends of precisely the pairs that differ.
    diff = low & (mask ^ (mask >> shift))
    return mask ^ diff ^ (diff << shift)


def distances(seeds, swaps, depth):
    frontier = set(seeds)
    seen = dict.fromkeys(frontier, 0)
    for d in range(1, depth+1):
        following = set()
        for mask in frontier:
            for low, shift in swaps:
                following.add(apply_mask(mask, low, shift))
        frontier = following.difference(seen)
        seen.update(dict.fromkeys(frontier, d))
    return seen


class BondGenesis(unittest.TestCase):
    def test_patch_code(self):
        for p in PATCHES:
            matches = [i for i, bit in enumerate(p[1:]) if bit == p[0]]
            self.assertEqual(mode(p), matches[0] if len(matches) == 1 else None)
            self.assertEqual(paired(p), mode(p) in (1, 2))
            if paired(p):
                flipped = p[:2] + p[2:][::-1]
                self.assertTrue(paired(flipped))
                self.assertNotEqual(mode(p), mode(flipped))
        self.assertEqual(Counter((p[0], mode(p)) for p in SHELL),
                         Counter(product(range(2), range(3))))
        self.assertEqual(Counter((p[0], p[2]) for p in PATCHES if paired(p)),
                         Counter(product(range(2), repeat=2)))

    def test_capacity_at_fixed_polarity(self):
        # Count actual site patterns. For j > 0 the two sets are disjoint,
        # so each matching extends by transpositions to a shell permutation.
        for k in range(7):
            for poles in product(range(2), repeat=k):
                choices = [tuple(p for p in SHELL if p[0] == bit) for bit in poles]
                space = set(product(*choices))
                source = [w for w in space if all(map(paired, w))]
                self.assertEqual(len(source), 2**k)
                for j in range(k+1):
                    target = {w for w in space if all(mode(p) == 0 for p in w[:j])}
                    self.assertEqual(len(target), 3**(k-j))
                    matching = dict(zip(source, target))
                    self.assertEqual(len(matching) == len(source), 2**k <= 3**(k-j))
                    if j and len(matching) == len(source):
                        perm = {**matching, **{y: x for x, y in matching.items()}}
                        self.assertEqual({perm.get(x, x) for x in space}, space)
                        self.assertTrue(all(perm[x] in target for x in source))

    def test_full_microscopic_permutation(self):
        images = set()
        for chain in product(PATCHES, repeat=3):
            out = run(chain)
            self.assertEqual(run(out, reversed(WORD)), chain)
            self.assertEqual([(sum(p), p[0]) for p in out], [(sum(p), p[0]) for p in chain])
            images.add(out)
        self.assertEqual(len(images), len(PATCHES)**3)

    def test_extraction_for_every_polarity(self):
        action = {}
        for chain in product(SHELL, repeat=3):
            before = tuple(map(mode, chain))
            after = tuple(map(mode, run(chain)))
            self.assertEqual(action.setdefault(before, after), after)
            if all(map(paired, chain)):
                self.assertEqual(after[0], 0)
        self.assertEqual(set(action.values()), set(MODES))
        residues = [after[1:] for before, after in action.items() if all(before)]
        self.assertEqual(len(set(residues)), 2**3)

    def test_direction_and_energy(self):
        for p in SHELL:
            def turn(x):
                a, b, c, d = x
                return a, c, d, b

            cycle = p, turn(p), turn(turn(p))
            self.assertEqual(turn(cycle[2]), p)
            self.assertEqual({mode(x) for x in cycle}, {0, 1, 2})
            delay = next(i for i, x in enumerate(cycle) if mode(x) == 0)
            self.assertEqual(cycle[delay], (p[0], p[0], 1-p[0], 1-p[0]))
            restored = cycle[delay]
            for _ in range(delay):
                a, b, c, d = restored
                restored = a, d, b, c
            self.assertEqual(restored, p)
            for e in product(range(-2, 3), repeat=3):
                gap = e[0] + e[2] - 2*e[1]
                values = [e[sum(x[:2])] + e[sum(x[2:])] for x in cycle]
                self.assertEqual(values[0] == min(values),
                                 gap == 0 or paired(p) == (gap > 0))
        for bit in range(2):
            self.assertEqual({mode(x) for x in SHELL if x[0] == bit}, {0, 1, 2})

    def test_ordered_wires(self):
        # All simple ordered edge lists on four sites. Compare direct
        # fixed patterns with the disjoint cycles of the composition.
        from itertools import permutations
        edges = list(combinations(range(4), 2))
        for length in range(len(edges)+1):
            for order in permutations(edges, length):
                def sweep(bits):
                    v = list(bits)
                    for i, j in order:
                        v[i], v[j] = v[j], v[i]
                    return tuple(v)

                wire = sweep(range(4))
                unseen = set(range(4))
                count = 0
                while unseen:
                    i = min(unseen)
                    count += 1
                    while i in unseen:
                        unseen.remove(i)
                        i = wire[i]
                self.assertEqual(sum(sweep(p) == p for p in PATCHES), 2**count)
                if length == 3:
                    component = {0}
                    for _ in range(3):
                        for edge in order:
                            if component.intersection(edge):
                                component.update(edge)
                    if len(component) == 4:
                        self.assertEqual(count, 1)

    def test_search_gates_against_site_exchanges(self):
        # Each mode permutation acts on sets by its action on singletons.
        gates = dict(gate_masks())
        edges = ((0, 1), (1, 0), (1, 2), (2, 1))
        self.assertEqual(set(gates), {(c, t, s, a, b) for c, t in edges
                                      for s in range(3) for a, b in combinations(range(3), 2)})
        bits = {w: 1 << i for i, w in enumerate(MODES)}
        for chain in product(SHELL, repeat=3):
            before = bits[tuple(map(mode, chain))]
            for gate, swap in gates.items():
                after = bits[tuple(map(mode, run(chain, [gate])))]
                self.assertEqual(apply_mask(before, *swap), after, (chain, gate))

    def test_shortest_neighbour_word(self):
        gates = dict(gate_masks())
        self.assertLessEqual(set(WORD), gates.keys())
        active = [1 << i for i, w in enumerate(MODES) if all(w)]
        idle = [1 << i for i, w in enumerate(MODES) if w[0] == 0]
        goals = {sum(bits) for bits in combinations(idle, len(active))}
        # Every gate is its own inverse. Any shorter route must also meet
        # within these two balls, including routes to different goal subsets.
        depth = (len(WORD)+1) // 2
        forward = distances({sum(active)}, gates.values(), depth)
        backward = distances(goals, gates.values(), depth)
        meetings = forward.keys() & backward.keys()
        self.assertEqual(min(forward[m] + backward[m] for m in meetings), len(WORD))


def compare_lean():
    """Check every site permutation result, arrival and actual carry chain."""
    src = """import ActicaBondMachine
open UHM.BondPress UHM.BondCell UHM.BondCapture UHM.BondMachine
def sites : List Patch := Id.run do
  let mut ps := []
  for a in [false,true] do
    for b in [false,true] do
      for c in [false,true] do
        for d in [false,true] do
          ps := (a,b,c,d) :: ps
  return ps.reverse
def code (p : Patch) := 8*p.1.toNat + 4*p.2.1.toNat + 2*p.2.2.1.toNat + p.2.2.2.toNat
def checks : IO Unit := do
  for p in sites do
    for q in sites do
      for r in sites do
        let t := execute press (p,q,r)
        IO.println (code t.1 * 256 + code t.2.1 * 16 + code t.2.2)
  let shell := sites.filter fun p => charge p == 2
  for p in shell do
    IO.println (delay p)
    IO.println (code (arrival p))
    for n in [0:128] do
      match output p (shell.map arrival) n with
      | none => IO.println 3
      | some (a,b,_) => IO.println (if a then 0 else if b then 1 else 2)
#eval checks
"""
    result = subprocess.run(["lean", "-DwarningAsError=true", "--stdin"],
                            text=True, input=src, stdout=subprocess.PIPE)
    if result.returncode:
        raise RuntimeError(result.stdout)
    stream = iter(map(int, result.stdout.splitlines()))
    for triple in product(PATCHES, repeat=3):
        a, b, c = run(triple)
        expected = PATCHES.index(a)*256 + PATCHES.index(b)*16 + PATCHES.index(c)
        if next(stream) != expected:
            raise AssertionError(triple)
    from test_return_memory import literal
    for p in SHELL:
        # One forward turn moves the unique agreement to its predecessor.
        target = (p[0], p[0], 1-p[0], 1-p[0])
        if next(stream) != mode(p) or next(stream) != PATCHES.index(target):
            raise AssertionError(p)
        word = list(literal((2, 0, 1), (1, 2, 0), mode(p), 127))
        if [next(stream) for _ in range(128)] != word + [3]:
            raise AssertionError(p)
    if next(stream, None) is not None:
        raise AssertionError("unexpected output")
    print("Lean agrees on 4096 site transformations and six queues through refusal")


if __name__ == "__main__":
    if sys.argv[1:] == ["--check-lean"]:
        compare_lean()
    else:
        unittest.main()
