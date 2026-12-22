"""Controls independent of route gcds, the local gate proof and return sampling."""
from collections import Counter
from itertools import permutations, product
import sys


def digits(n, code):
    return tuple(code // n**i % n for i in range(n))


def connected(n, pair):
    for x in range(n):
        seen = {x}
        for _ in range(n - 1):
            seen |= {f[y] for f in pair for y in seen}
        if len(seen) != n:
            return False
    return True


def best(n, pair, s, i):
    # Direct labellings, without any paths, cycle counts or gcds.
    for m in range(n, 0, -1):
        for c in product(range(m), repeat=n):
            if c[s] == 0 and all(c[f[x]] == (c[x] + (i == j)) % m
                                 for j, f in enumerate(pair) for x in range(n)):
                return m, c
    raise AssertionError('missing constant')


def counters(lines):
    spectra = Counter()
    roots = 0
    for n in range(1, 4):
        for a, b in product(range(n**n), repeat=2):
            pair = (digits(n, a), digits(n, b))
            if not connected(n, pair):
                continue
            for s in range(n):
                m, u = best(n, pair, s, 0)
                k, v = best(n, pair, s, 1)
                if len(set(zip(u, v))) != m*k:
                    raise ValueError(('missing joint preparation', pair))
                code = 0
                for i, j in zip(u, v):
                    code = (code*m+i)*k+j
                expected = (n, a, b, s, m, k, code)
                got = tuple(map(int, next(lines, '').split()))
                if got != expected:
                    raise ValueError((expected, got))
                roots += 1
                if not s:
                    spectra[n, m, k] += 1
    if next(lines, None) is not None:
        raise ValueError('unexpected Lean data')
    print(f'{spectra.total()} strongly connected tables, {roots} roots, {dict(spectra)}')


def contacts():
    # Each of eight inputs has any of four outputs on the writable pair.
    states = range(8)
    counts = Counter()
    for row in product(range(4), repeat=8):
        f = [z | (x & 4) for x, z in enumerate(row)]
        counts['tables'] += 1
        radial = all(x.bit_count() == f[x].bit_count() for x in states)
        reversible = len(set(f)) == 8
        counts['radial'] += radial
        counts['reversible'] += reversible
        if not (radial and reversible):
            continue
        counts['both'] += 1
        commutator = any(f[x ^ 4] != (f[x] ^ 4) for x in states)
        gain = any((f[x] ^ f[x ^ (1 << i)]).bit_count() == 3 for x in states for i in range(3))
        isometry = all((f[x] ^ f[y]).bit_count() == (x ^ y).bit_count()
                       for x in states for y in states)
        permutation = any(all(f[x] == sum(((x >> i) & 1) << p[i] for i in range(3))
                              for x in states) for p in permutations(range(3)))
        if not (commutator == gain == (not isometry) == (not permutation)):
            raise ValueError(('control signature', f))
        counts['switches'] += gain
    print(dict(counts))


def sampling():
    # Four distinguishable sites. Exchanges on (0,1) and (2,3) are independent.
    for c, a, b in product(range(2), repeat=3):
        y = (c, 0, a, b)
        for n in (1, 2):
            y = (y[1], y[0], y[3], y[2])
            if y[1] == 0:
                break
        if y != ((c, 0, a, b) if c else (c, 0, b, a)) or n != c+1:
            raise ValueError(('first vacancy', c, a, b))
    print('8 first-return preparations checked')


if __name__ == '__main__':
    counters(iter(sys.stdin))
    contacts()
    sampling()
