"""Compare the contact-only Lean experiment with external interventions.

The exhaustive census accepts all permutation transport laws, with
repeated rows, twists and disconnected components. The cyclic controls
are a separate family. No classification bit is passed to the source.
"""
from itertools import chain, permutations, product
from pathlib import Path
import subprocess

from check_orbit_support import catalogue, edge_graph, is_active, order_effect, transports


def response(table, triple, t):
    for a in triple:
        t = table[a][t]
    return t


def quiet(table, x, r):
    # Test commutation by exposing the two contact orders directly.
    a, b = table[x], table[r]
    return all(a[b[t]] == b[a[t]] for t in range(len(a)))


def census(table, actual):
    n = len(table)
    gains = feedback = 0
    for (r, x, z), row in zip(product(range(n), repeat=3), actual.split(), strict=True):
        s, y, w, hit, frozen, again = map(int, row.split(','))
        sent = table[z][table[x][r]]
        assert (s, y, w) == (sent, table[sent][x], table[sent][z])
        assert hit == table[y][s] and frozen == table[x][s]
        assert all(response(table, (r, x, z), t) == response(table, (s, y, w), t)
                   for t in range(n))
        assert again == table[table[w][hit]][y]
        opened = quiet(table, x, r) and not quiet(table, x, table[z][r])
        assert opened == (table[table[x][r]] == table[r] and table[hit] != table[s])
        assert (table[hit] != table[frozen]) == (not quiet(table, s, table[x][s]))
        if opened:
            assert table[y] != table[x] and not quiet(table, z, r) and not quiet(table, z, x)
            gains += 1
            feedback += table[hit] != table[frozen]
    return gains, feedback


def reflections(n):
    return tuple(tuple((2*x-y) % n for y in range(n)) for x in range(n))


def scan(table, a, b):
    # Simulate adjacent exchanges only. At each double return check a
    # fresh pulse on every witness and retain only motion versus rest.
    n = len(table)
    for r in range(n):
        p = [r, a, b]
        settings = set()
        codes = [0] * n
        for k in range(n):
            assert p[0] == r and p[1] not in settings
            settings.add(p[1])
            for u, t in product(range(n), repeat=2):
                fixed = table[u][table[p[1]][t]] == t
                assert fixed == (u == p[1])
                if t == 0:
                    codes[u] = 2*codes[u] + int(fixed)
            assert len(set(codes)) == min(n, k+2)
            for i in (0, 1, 1, 0)*2:
                receiver, actor = p[i:i+2]
                p[i:i+2] = actor, table[actor][receiver]
        assert p == [r, a, b] and len(settings) == n


def bonds(table):
    # Check the operational hypotheses before running any scan. The
    # catalogue already verifies the transport law on all arguments.
    if not is_active(table) or not order_effect(table):
        return
    n = len(table)
    for a, b in permutations(range(n), 2):
        degree, components = edge_graph(table, a, b)
        if degree <= 2 and components == (n,):
            yield a, b


def main():
    if not __debug__:
        raise RuntimeError("assertions must be enabled")
    cases = [table for n in range(1, 6) for table in catalogue(n)]
    extension = [reflections(n) for n in range(6, 18)]
    data = [' '.join(map(str, chain([len(t)], *t))) for t in cases + extension]
    runner = Path(__file__).parent / 'checks' / 'Experimenter.lean'
    process = subprocess.run(['lean', '-DwarningAsError=true', '--run', str(runner)],
                             check=True, text=True, input='\n'.join(data)+'\n', stdout=subprocess.PIPE)
    lines = process.stdout.splitlines()
    triples = active = gains = feedback = 0
    for table, row in zip(cases, lines[:len(cases)], strict=True):
        a, b = census(table, row)
        triples += len(table)**3
        active += a > 0
        gains += a
        feedback += b
    print(len(cases), 'laws,', triples, 'triples,', active, 'laws with gains,',
          gains, 'activations,', feedback, 'causal changes')
    for table, row in zip(extension, lines[len(cases):], strict=True):
        n = len(table)
        assert transports(table) and order_effect(table)
        a, b = census(table, row)
        assert bool(a) == (8 % n != 0)
        assert bool(b) == (16 % n != 0)
        print('cyclic', n, 'activations', a, 'causal changes', b)
    tested = 0
    for table in cases:
        for a, b in bonds(table):
            scan(table, a, b)
            tested += 1
    print(tested, 'ordered bonds selected by the operational hypotheses')
    for n in range(3, 24, 2):
        scan(reflections(n), 0, (n+1)//2)
    print('verified every initial probe and witness on odd cycles 3 through 23')


if __name__ == '__main__':
    main()
