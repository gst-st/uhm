"""Check the Lean verdict against forward composition to exact recurrence.

Pipe the output of checks/ScaleCensus.lean into this script. The oracle
tracks all transformations of exactly the current length. No step bound
or stability criterion from ScaleDepth or ScaleLimit is used.
"""
from collections import Counter
from itertools import product
import sys


def orbit(actions):
    n = len(actions[0])
    rows = frozenset([tuple(range(n))])
    seen = {}
    signatures = []
    while rows not in seen:
        seen[rows] = len(signatures)
        # Compare equalities of the actual output names for every pair.
        kernels = {tuple(x == y for x in row for y in row) for row in rows}
        sizes = {len(set(row)) for row in rows}
        signatures.append((kernels, sizes))
        rows = frozenset(tuple(a[i] for i in row) for a in actions for row in rows)
    cycle = signatures[seen[rows]:]
    one_partition = len(set.union(*(v[0] for v in cycle))) == 1
    one_size = len(set.union(*(v[1] for v in cycle))) == 1
    if one_partition and not one_size:
        raise AssertionError("an equal partition must have equal size")
    return one_partition, one_size


def tables(n):
    # Independent enumeration in increasing little-endian table order.
    return [t[::-1] for t in product(range(n), repeat=n)]


def check(source):
    for n in (2, 3):
        maps = tables(n)
        counts = Counter()
        for i, j in product(range(len(maps)), repeat=2):
            expected, size = orbit((maps[i], maps[j]))
            line = next(source, "").split()
            if line != [str(n), str(i), str(j), str(expected).lower()]:
                raise AssertionError((n, i, j, expected, line))
            counts["common" if expected else "rank only" if size else "neither"] += 1
        print(n, sum(counts.values()), dict(counts))
    if next(source, None) is not None:
        raise AssertionError("surplus Lean verdicts")


if __name__ == "__main__":
    check(iter(sys.stdin))
