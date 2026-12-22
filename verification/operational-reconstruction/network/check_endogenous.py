"""Independent finite controls for the origin of feedback, clocks and records."""
from collections import Counter
from itertools import combinations, permutations, product
from math import gcd
import sys


def probe(f, h):
    """Find the recurrent part by exact vector repetition, without a horizon bound."""
    states = tuple(range(len(f)))
    seen = {}
    while states not in seen:
        seen[states] = len(seen)
        states = tuple(f[x] for x in states)
    loop = list(seen)[seen[states]:]
    rows = [tuple(h[x] for x in row) for row in loop]
    period = next(p for p in range(1, len(rows) + 1) if rows[p:] + rows[:p] == rows)
    words = [w + w for w in zip(*rows)]
    for d in range(1, period + 1):
        if all(a[:d] != b[:d] or a[d] == b[d] for a in words for b in words):
            break
    start = (len(f) - 1 - seen[states]) % len(rows)
    bits = 0
    for a, b in zip(rows[start], rows[(start + d) % len(rows)]):
        bits = bits * 2 + (a ^ b)
    return d, period, bits


def sensors(lines):
    counts = Counter()
    for n in range(1, 5):
        for code in range(n**n):
            f = tuple(code // (n**i) % n for i in range(n))
            for mask in range(2**n):
                h = tuple(mask >> i & 1 for i in range(n))
                d, p, bits = probe(f, h)
                expected = (n, code, mask, d, p, bits)
                got = tuple(map(int, next(lines, '').split()))
                if got != expected:
                    raise ValueError((f, h, got, expected))
                counts[d] += 1
    if next(lines, None) is not None:
        raise ValueError('extra Lean row')
    print(f'{counts.total()} sensor tables, width histogram {dict(sorted(counts.items()))}')


def orders():
    counts = Counter()
    for n in range(1, 4):
        xs = range(n)
        tables = list(product(xs, repeat=n))
        for a, b in product(tables, repeat=2):
            choices = [(b[a[i]], a[b[i]]) for i in xs]
            for h in product(range(2), repeat=n):
                possible = {tuple(choices[i][rule[h[i]]] for i in xs)
                            for rule in product(range(2), repeat=2)}
                for f in tables:
                    allowed = all(f[i] in choices[i] for i in xs)
                    forced = [{h[i] for i in xs if choices[i][j] != f[i]} for j in range(2)]
                    clear = forced[0].isdisjoint(forced[1])
                    if (allowed and clear) != (f in possible):
                        raise ValueError((f, a, b, h))
                    if f in possible:
                        actual = tuple(choices[i][int(h[i] in forced[0])] for i in xs)
                        if actual != f:
                            raise ValueError((actual, f))
                    counts['impossible' if f not in possible else
                           'adaptive' if all(forced) else 'constant suffices'] += 1
    print(f'{counts.total()} order tests {dict(counts)}')


def trees():
    counts = Counter()
    states = mixed = collisions = 0
    for n in range(1, 6):
        for edges in permutations(combinations(range(n), 2), n - 1):
            reach = {0}
            for _ in range(n - 1):
                for u, v in edges:
                    if u in reach or v in reach:
                        reach.update((u, v))
            if len(reach) != n:
                continue
            counts[n] += 1
            periods = [0] * (n + 1)
            image = {}
            records = [{} for _ in range(n + 1)]
            for x in product(range(2), repeat=n):
                states += 1
                z = x
                path = [x]
                for _ in range(n):
                    turn = list(z)
                    for u, v in edges if z[0] else reversed(edges):
                        turn[u], turn[v] = turn[v], turn[u]
                    z = tuple(turn)
                    path.append(z)
                forward = 0
                for t, endpoint in enumerate(path):
                    counter = records[t].setdefault(endpoint, set())
                    if forward in counter:
                        raise ValueError(('merged despite count', edges, t, x))
                    counter.add(forward)
                    forward += endpoint[0]
                pred = image.setdefault(path[1], {})
                if x[0] in pred:
                    raise ValueError(('direction bit insufficient', edges, x))
                pred[x[0]] = x
                if 0 < sum(x) < n:
                    mixed += 1
                    if path[-3] != path[-1] or path[-3][0] == path[-2][0]:
                        raise ValueError(('no lock', edges, x))
                elif x != z:
                    raise ValueError(('homogeneous motion', edges, x))
                y = list(x)
                word = []
                for p in range(1, n + 1):
                    word.append(y[0])
                    for u, v in edges:
                        y[u], y[v] = y[v], y[u]
                    if tuple(y) == x:
                        break
                else:
                    raise ValueError((edges, x))
                if any(word[j:] + word[:j] == word for j in range(1, p)):
                    raise ValueError(('unobserved phase', edges, x))
                periods[sum(x)] = gcd(periods[sum(x)], p)
            for t, groups in enumerate(records):
                need = max(map(len, groups.values()))
                if need > t + 1 or (2*t < n and need != t + 1):
                    raise ValueError(('record cardinality', edges, t, need))
            merges = sum(len(sources) == 2 for sources in image.values())
            if (merges > 0) != (n >= 3):
                raise ValueError(('collision', edges, merges))
            collisions += merges
            if periods != [n // gcd(n, k) for k in range(n + 1)]:
                raise ValueError((edges, periods))
    print(f'{mixed} mixed starts, {collisions} merged pairs')
    print(f'{counts.total()} ordered trees, {states} fillings {dict(counts)}')


if __name__ == '__main__':
    sensors(iter(sys.stdin))
    orders()
    trees()
