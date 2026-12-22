"""Compare the off-diagonal Lean census with complete permutation tables.

Pipe checks/ContactCensus.lean into this script. Each line varies the last
row of the table with all preceding rows fixed.
"""
from collections import Counter
from itertools import permutations, product
import sys


FAILED_TRANSPORT = {
    (False, False): 'neither',
    (True, False): 'same row only',
    (False, True): 'equivariance only',
    (True, True): 'both',
}


def braid(xs, t):
    """Run the two three-crossing experiments on ordered triples."""
    def first(p):
        a, b, c = p
        return t[a][b], a, c

    def last(p):
        a, b, c = p
        return a, t[b][c], b

    return all(first(last(first(p))) == last(first(last(p))) for p in product(xs, repeat=3))


def fresh_pairs(xs, t):
    count = 0
    for a, b in product(xs, repeat=2):
        left, right = t[a], t[b]
        row = t[left[b]]
        clash = any(left[right[x]] != right[left[x]] for x in xs)
        if (row != right) != clash or (row not in (left, right)) != clash:
            raise ValueError(('new action', t, a, b))
        count += clash
    return count


def check(n, lines):
    xs = tuple(range(n))
    rows = list(permutations(xs))
    # Match the order of the observed columns. All tests use the complete rows.
    menus = [sorted(rows, key=lambda r: r[:a] + r[a+1:]) for a in xs]
    passed, failed = Counter(), Counter()
    diagonals, transported, faithful = set(), set(), set()
    for head in product(*menus[:-1]):
        entries = map(int, next(lines, '').split())
        for last, entry in zip(menus[-1], entries, strict=True):
            t = head + (last,)
            d = tuple(t[a][a] for a in xs)
            transport = braid(xs, t)
            same = all(t[d[a]] == t[a] for a in xs)
            equivariant = all(d[y] == r[d[b]] for r in t for b, y in enumerate(r))
            distinct = len(set(t)) == n
            diagonal_twice = all(d[d[a]] == a for a in xs)
            rows_twice = all(r[r[x]] == x for r in t for x in xs)
            flags = transport, same, equivariant, distinct, diagonal_twice, rows_twice
            code = sum(y * n**i for i, y in enumerate(reversed(d)))
            got = entry >> 6, tuple(bool(entry & (1 << i)) for i in reversed(range(6)))
            if got != (code, flags):
                raise ValueError(('Lean mismatch', t, got, (code, flags)))

            diagonals.add(d)
            if not transport:
                failed[FAILED_TRANSPORT[same, equivariant]] += 1
                continue
            if (not (same and equivariant) or (distinct and d != xs)
                    or (rows_twice and not diagonal_twice)):
                raise ValueError(('transport consequence', t, d, flags))
            inverse = tuple(t[a].index(a) for a in xs)
            if any(inverse[d[a]] != a or d[inverse[a]] != a for a in xs):
                raise ValueError(('inverse diagonal', t, d, inverse))
            passed['tables'] += 1
            passed['identity D'] += d == xs
            passed['faithful'] += distinct
            passed['involutive rows'] += rows_twice
            passed['involutive D'] += diagonal_twice
            pairs = fresh_pairs(xs, t)
            passed['fresh ordered pairs'] += pairs
            passed['tables with fresh pairs'] += pairs > 0
            transported.add(d)
            if distinct:
                faithful.add(d)

    if passed['tables'] + failed.total() != len(rows)**n:
        raise ValueError(('table coverage', n, passed, failed))
    if diagonals != set(product(xs, repeat=n)) or transported != set(rows):
        raise ValueError(('diagonal coverage', n, diagonals, transported))
    print(f'n={n}, distinct D (all, transport, faithful transport) '
          f'{len(diagonals)}, {len(transported)}, {len(faithful)}')
    return passed, failed


def report(passed, failed):
    print(f"{passed['tables'] + failed.total()} tables, transport {dict(passed)}, "
          f"diagonal laws without transport {dict(failed)}")


def census(lines):
    total_passed, total_failed = Counter(), Counter()
    for n in range(1, 5):
        passed, failed = check(n, lines)
        report(passed, failed)
        total_passed.update(passed)
        total_failed.update(failed)
    if next(lines, None) is not None:
        raise ValueError('unexpected Lean data')
    report(total_passed, total_failed)


def choices(a, b):
    """Close both input orders under the same binary recipes."""
    def conjugate(u, w):
        return tuple(u[w[u[x]]] for x in range(len(u)))

    pairs = {(a, b), (b, a)}
    while True:
        products = {(conjugate(u, w), conjugate(v, z))
                    for (u, v), (w, z) in product(pairs, repeat=2)}
        if products <= pairs:
            return {u for u, v in pairs if u == v}
        pairs.update(products)


def order(xs, a, b):
    step = tuple(b[x] for x in a)
    power, k = step, 1
    while power != xs:
        power = tuple(step[x] for x in power)
        k += 1
    return k


def involutions():
    orders = Counter()
    unique = 0
    for n in range(1, 6):
        xs = tuple(range(n))
        rows = [r for r in permutations(xs) if all(r[r[x]] == x for x in xs)]
        for a, b in product(rows, repeat=2):
            found = choices(a, b)
            k = order(xs, a, b)
            if len(found) != k % 2:
                raise ValueError(('diagonal choices', a, b, found, k))
            if a != b and found.intersection((a, b)):
                raise ValueError(('choice repeats an input', a, b, found))
            orders[k] += 1
            unique += len(found)
    print(f'{orders.total()} ordered pairs of involutions, {unique} unique choices, '
          f'{orders.total() - unique} without a choice, by product order {dict(sorted(orders.items()))}')


if __name__ == '__main__':
    census(iter(sys.stdin))
    involutions()
