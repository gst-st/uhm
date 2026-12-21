"""Enumerate switch interventions and autonomous generators of the shift bits."""

from itertools import product
import subprocess
import sys
import unittest


def resets(levels):
    return product(*(range(i+1) for i in range(levels)))


def hit(signal, receiver):
    return receiver + int(receiver <= signal)


def drive(g, bit, state):
    """Only a successful dormant shift takes a new switch setting."""
    main, peer, awake = state
    forward = hit(main, peer)
    if forward == peer:
        return state
    if not awake:
        return main, forward, bit
    back = hit(peer, main)
    if back == main:
        return state
    return back, g[peer], False


def counts(g, start, horizon):
    """Keep every attainable movement count at each elapsed time."""
    layer = {(start, 0)}
    yield {0}
    for _ in range(horizon):
        paths = set()
        for state, moves in layer:
            for bit in (False, True):
                after = drive(g, bit, state)
                paths.add((after, moves + (after != state)))
        layer = paths
        yield {moves for _, moves in layer}


def erased_blocks(n):
    """Run from ready zero, sampling only successful shifts after erasure."""
    g = (0,)*(n+1)
    state = (0, 0, True)
    for _ in range(n+1):
        state = drive(g, False, state)
        block = []
        while not state[2]:
            main, peer, _ = state
            shifted = hit(main, peer)
            bit = hit(main, shifted) != shifted and hit(shifted, main) != main
            after = drive(g, bit, state)
            if after == state:
                raise AssertionError(('stalled shift', state))
            state = after
            block.append(state[2])
        yield tuple(block)


def registered(g, codes, read, seed, steps):
    """Drive the return port, refreshing the reference on engagement."""
    state, saved = (0, 0, True), seed
    for _ in range(steps):
        main, peer, awake = state
        if awake:
            after = drive(g, False, state)
            if after != state:
                saved = codes[after[0], hit(peer, main) == main]
        else:
            moved = hit(main, peer)
            symbol = codes[main, hit(moved, main) == main]
            after = drive(g, read[saved, symbol], state)
        yield state, after, saved
        state = after


def channels():
    for changes in product((False, True), repeat=3):
        yield {(i, reply): reply != invert
               for i, invert in enumerate(changes, start=1)
               for reply in (False, True)}


def minimum_size(word):
    """Number reachable states by first visit. Only the last edge is free.

    Each state must emit the bit seen on its first visit. Try every return
    edge, then replay the suffix to check all later visits to the cycle.
    """
    for size in range(1, len(word)+1):
        for entry in range(size):
            state = entry
            for bit in word[size:]:
                if word[state] != bit:
                    break
                state = state+1 if state+1 < size else entry
            else:
                return size
    raise ValueError('expected a nonempty word')


class InternalValueChecks(unittest.TestCase):
    def test_register_from_contact(self):
        bits = (False, True)
        for table in product(bits, repeat=4):
            gate = dict(zip(product(bits, repeat=2), table))
            for g in resets(3):
                steps = sum(i-g[i]+2 for i in range(3)) + 2
                # All three decisions have now had two chances to fail.
                # A fourth engagement and one shift need a fourth channel.
                outcomes = []
                for coding in channels():
                    extra = {(4, b): b for b in bits}
                    for seed in bits:
                        run = registered(g+(0,), coding | extra, gate, seed, steps)
                        outcomes.append(all(p != q for p, q, _ in run))
                lossless = g == (0, 1, 2)
                self.assertEqual(all(outcomes),
                                 table[0] and table[3] and
                                 (lossless or not (table[1] or table[2])))

    def test_interventions(self):
        # Adjacent engagements require an intervening shift. In five
        # steps from main <= 3, the last possible reset index is 5.
        for g in resets(6):
            for main in range(4):
                for peer in range(main+1):
                    for awake in (False, True):
                        start = (main, peer, awake)
                        for h, moves in enumerate(counts(g, start, 5)):
                            if awake == (main == peer):
                                self.assertIn(h, moves, (g, start, h))
                            else:
                                self.assertEqual(moves, {min(h, int(main == peer))},
                                                 (g, start, h))

    def test_reset_above_spent_level(self):
        # Resetting even one level too high starts dormant at equality.
        self.assertEqual(list(counts((1,), (0, 0, True), 4)),
                         [{0}, {1}, {2}, {2}, {2}])

    def test_autonomous_generators(self):
        word = ()
        for n, block in enumerate(erased_blocks(6)):
            self.assertEqual(block, (False,)*n + (True,))
            word += block
            self.assertEqual(minimum_size(word), n*(n+1)//2 + 1, word)


def compare_lean():
    code = """
import ActicaValueBody
open UHM.InternalValue
def retention (g : List Nat) (i : Nat) := g[i]?.getD 0
"""

    def pair(state):
        main, peer, awake = state
        return f'⟨{main}, {peer}, {str(awake).lower()}⟩'

    checks = 0
    bits = (False, True)
    for g, main, peer, awake, bit in product(resets(3), range(3), range(3), bits, bits):
        start = (main, peer, awake)
        expected = drive(g, bit, start)
        args = f'(retention {list(g)}) {str(bit).lower()} {pair(start)}'
        code += f'example : drive {args} = {pair(expected)} := by decide\n'
        checks += 1
    code += """
def sampleBody (bits : List Bool) (seed : Bool) (n : Nat) :=
  Nat.repeat (body (fun _ => 0) (fun m b => b != (bits[m-1]?.getD false))
    id (fun u v => u == v)) n (UHM.Recontact.ready 0, seed)
"""
    bodies = 0
    for coding in channels():
        row = str([coding[m, False] for m in range(1, 4)]).lower()
        for seed in bits:
            gate = {(u, v): u == v for u, v in product(bits, repeat=2)}
            for n, (_, after, saved) in enumerate(registered((0,)*3, coding, gate, seed, 9), 1):
                args = f'{row} {str(seed).lower()} {n}'
                expect = f'({pair(after)}, {str(saved).lower()})'
                code += f'example : sampleBody {args} = {expect} := by decide\n'
                bodies += 1
    result = subprocess.run(['lean', '-DwarningAsError=true', '--stdin'],
                            input=code, text=True, capture_output=True, check=False)
    if result.returncode:
        raise RuntimeError((result.stdout + result.stderr)[:1600])
    print(f'Lean certified {checks} switch transitions and {bodies} body states')


if __name__ == '__main__' and sys.argv[1:] == ['--check-lean']:
    compare_lean()
elif __name__ == '__main__':
    unittest.main()
