"""Exact seed tests and a bounded, little-endian carrier for the return queue."""

from itertools import product
import subprocess
import sys
import unittest

from test_return_memory import eventual_cycle, literal


def stable_pairs(left, right):
    """At each step retain differences surviving one more common descent."""
    pairs = set(product(range(len(left)), repeat=2))
    different = {(x, y) for x, y in pairs if x != y}
    while True:
        surviving = {(x, y) for x, y in different
                     if (left[x], left[y]) in different or (right[x], right[y]) in different}
        if surviving == different:
            return pairs - different
        different = surviving


def reachable(left, right, seed):
    seen = {seed}
    pending = [seed]
    while pending:
        x = pending.pop()
        for y in (left[x], right[x]):
            if y not in seen:
                seen.add(y)
                pending.append(y)
    return seen


def squares(left, right, same):
    return {x for x in range(len(left)) if (right[left[x]], left[right[x]]) in same}


def advance(cells):
    """Carry through low ones. A blank absorbs the implicit leading one."""
    for i, bit in enumerate(cells):
        if bit != 1:
            next_bit = 0 if bit is None else 1
            return (0,) * i + (next_bit,) + cells[i+1:]
    return None  # No prepared cell can absorb the carry.


def read(cells, left, right, seed):
    x = seed
    for bit in reversed(cells):
        if bit is not None:
            x = (left, right)[bit][x]
    return x


class CarrierChoice(unittest.TestCase):
    def test_all_small_rules(self):
        for size in (1, 2, 3):
            symbols = range(size)
            maps = tuple(product(symbols, repeat=size))
            for left, right in product(maps, repeat=2):
                same = stable_pairs(left, right)
                commuting = squares(left, right, same)
                injective = len(set(zip(left, right))) == size
                periodic = {s for s in symbols if eventual_cycle(left, right, s) is not None}
                for s in symbols:
                    with self.subTest(left=left, right=right, seed=s):
                        reached = reachable(left, right, s)
                        equivalent = {x for x in reached if (s, x) in same}
                        if injective:
                            self.assertEqual(equivalent, {s})
                        if s in periodic:
                            self.assertEqual(reached & periodic, equivalent)
                        choices = {s, left[s], right[s]}
                        changes = bool(choices - equivalent)
                        self.assertEqual(bool(choices - periodic), changes)
                        if commuting & reached:
                            self.assertEqual(s not in periodic, changes)

    def test_scope_of_uniqueness(self):
        # An aperiodic root can reach two distinct constant seeds.
        left, right = (1, 1, 2), (2, 1, 2)
        self.assertIsNone(eventual_cycle(left, right, 0))
        for child in (left[0], right[0]):
            self.assertEqual(eventual_cycle(left, right, child), (0, 1))

        # Two descents erase the initial distinction despite different children.
        f = (1, 2, 2)
        self.assertNotEqual(f[0], f[1])
        self.assertIn((0, 1), stable_pairs(f, f))
        self.assertEqual(eventual_cycle(f, f, 0), (3, 1))
        self.assertEqual(eventual_cycle(f, f, 1), (1, 1))

    def test_accessible_square(self):
        # The only square is at the right child, and closes only modulo 1 ~ 2.
        left, right = (0, 0, 0, 1), (3, 2, 2, 3)
        same = stable_pairs(left, right)
        self.assertEqual(squares(left, right, same), {right[0]})
        self.assertNotEqual(right[left[3]], left[right[3]])
        self.assertNotIn((0, right[0]), same)
        self.assertIsNone(eventual_cycle(left, right, 0))

        # An isolated fixed point supplies a square outside the ternary cycle.
        left, right = (0, 2, 1, 3), (1, 0, 2, 3)
        same = stable_pairs(left, right)
        self.assertEqual(squares(left, right, same), {3})
        self.assertNotIn(3, reachable(left, right, 1))
        self.assertNotIn((1, right[1]), same)
        self.assertEqual(eventual_cycle(left, right, 1), (0, 3))

    def test_ternary_reseed_and_shift(self):
        # Both branches are permutations. From 1 the stream cycles through 120.
        left, right = (0, 2, 1), (1, 0, 2)
        self.assertEqual(eventual_cycle(left, right, 1), (0, 3))
        self.assertEqual(tuple(literal(left, right, 1, 3)), (1, 2, 0))
        for shift, child in enumerate((left[1], right[1]), start=1):
            # Keeping the pending queue shifts the cycle. Starting with its
            # head alone changes even the next answer.
            shifted = tuple(literal(left, right, 1, shift + 3))[shift:]
            self.assertEqual(shifted[0], child)
            self.assertNotEqual(shifted[1], left[child])
            self.assertIsNone(eventual_cycle(left, right, child))

            # Rotating both maps by the same relabelling as the seed restores
            # the shifted cycle. Its exact period makes one full turn sufficient.
            def rotate(f):
                return tuple((f[(x - shift) % 3] + shift) % 3 for x in range(3))

            args = rotate(left), rotate(right), child
            self.assertEqual(eventual_cycle(*args), (0, 3))
            self.assertEqual(tuple(literal(*args, 3)), shifted)

    def test_block_lower_bound(self):
        # A collision at i<j forces a suffix with lag j-i. Try *every*
        # collision through B, without assuming a bound on later states.
        for size in (2, 3):
            symbols = range(size)
            maps = tuple(product(symbols, repeat=size))
            for left, right in product(maps, repeat=2):
                same = stable_pairs(left, right)
                meetings = squares(left, right, same)
                for s in symbols:
                    if (s, left[s]) in same and (s, right[s]) in same:
                        continue
                    if not reachable(left, right, s) & meetings:
                        continue
                    hit = next(i for i, x in enumerate(literal(left, right, s, 2**size))
                               if x in meetings)
                    u = 4 * hit + 4
                    for power in range(5):
                        bound = 2**power
                        seq = list(literal(left, right, s, (u+3)*bound - 1))
                        for j in range(1, bound+1):
                            for i in range(j):
                                self.assertNotEqual(seq[i:len(seq)-(j-i)], seq[j:],
                                                    (left, right, s, power, i, j))

    def test_disjoint_contacts(self):
        # A common observation window distinguishes all positions
        # through B even when either component update is many-to-one.
        for na, nb in ((2, 2), (2, 3), (3, 3)):
            letters = tuple(product(range(na), range(nb)))
            for f, g in product(product(range(na), repeat=na), product(range(nb), repeat=nb)):
                left = tuple(f[a]*nb + b for a, b in letters)
                right = tuple(a*nb + g[b] for a, b in letters)
                for s, (a, b) in enumerate(letters):
                    bound = 2**6
                    replies = bytes(literal(left, right, s, 7*bound - 1))
                    width = len(replies) - bound
                    observed = {replies[i:i+width] for i in range(bound+1)}
                    expected = 1 if (f[a], g[b]) == (a, b) else bound+1
                    self.assertEqual(len(observed), expected, (f, g, s))

    def test_supply_is_a_prefix_constraint(self):
        # Each entry is the number of idle cells delivered before a reading.
        for deliveries in product(range(3), repeat=8):
            cells = ()
            stock = 0
            timely = True
            for i, extra in enumerate(deliveries):
                stock += extra
                if cells is not None:
                    cells += (None,) * extra
                    if i:
                        cells = advance(cells)
                timely &= i + 1 < 2**(stock+1)
                self.assertEqual(cells is not None, timely)
                if timely:
                    self.assertEqual(len(cells), stock)
                    self.assertEqual(cells.count(None), stock - ((i+1).bit_length() - 1))

    def test_chain_capacity(self):
        for k in range(11):
            cells = (None,) * k
            for n in range(2**(k+1) - 1):
                digits = tuple(map(int, bin(n+1)[3:][::-1]))
                self.assertEqual(cells, digits + (None,) * (k - len(digits)))
                cells = advance(cells)
            self.assertIsNone(cells)
            self.assertEqual(advance((1,) * k + (None,)), (0,) * (k+1))

    def test_carrier_against_queue(self):
        k = 6
        for size in (1, 2, 3):
            maps = tuple(product(range(size), repeat=size))
            for args in product(maps, maps, range(size)):
                with self.subTest(rule=args):
                    cells = (None,) * k
                    for answer in literal(*args, 2**(k+1) - 1):
                        self.assertEqual(read(cells, *args), answer)
                        cells = advance(cells)
                    self.assertIsNone(cells)


def compare_lean():
    """Run the actual contact program without giving the reader a position."""
    src = """import ActicaCarrierSupply
open UHM.CarrierContact UHM.CarrierBank UHM.CarrierSupply
def sweep (n : Nat) : IO Unit := do
  if hn : n = 0 then return
  else
    let action (code : Nat) (x : Fin n) : Fin n :=
      ⟨code / (n^(n-1-x.val)) % n,Nat.mod_lt _ (Nat.pos_of_ne_zero hn)⟩
    let mut cells : List Cell := []
    let mut requests := ""
    for _ in [0:127] do
      let needed := demand cells
      requests := requests ++ toString needed
      let some updated := connect cells needed | throw (IO.userError "failed carry")
      cells := updated
    IO.println requests
    for l in [0:n^n] do
      for r in [0:n^n] do
        for s in List.finRange n do
          let mut line := ""
          let mut bank := some (List.replicate 6 idle)
          for _ in [0:127] do
            let some c := bank | throw (IO.userError "early refusal")
            line := line ++ toString (read (action l) (action r) s c).val
            bank := advance c
          if bank.isSome then throw (IO.userError "overflow accepted")
          IO.println line
#eval sweep 1
#eval sweep 2
#eval sweep 3
"""
    result = subprocess.run(["lean", "-DwarningAsError=true", "--stdin"],
                            text=True, input=src, stdout=subprocess.PIPE)
    if result.returncode:
        raise RuntimeError(result.stdout)
    lines = iter(result.stdout.splitlines())
    for size in (1, 2, 3):
        requests = ''.join(str((i+1).bit_length() - i.bit_length()) for i in range(1, 128))
        if next(lines) != requests:
            raise AssertionError("unexpected carrier demand")
        maps = tuple(product(range(size), repeat=size))
        for case in product(maps, maps, range(size)):
            line = next(lines)
            if line != ''.join(map(str, literal(*case, 127))):
                raise AssertionError((case, line))
        print(f"Lean chain agrees with {size * len(maps)**2} queues through overflow")
    if next(lines, None) is not None:
        raise AssertionError("unexpected extra output")


if __name__ == "__main__":
    if sys.argv[1:] == ["--check-lean"]:
        compare_lean()
    else:
        unittest.main()
