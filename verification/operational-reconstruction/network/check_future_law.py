"""Exhaustive finite check, independent of the synthesis proof."""
from itertools import product
from pathlib import Path
import subprocess

X = range(3)
PAIRS = tuple(product(X, repeat=2))
# Restricted growth strings name each equivalence relation once.
PARTITIONS = [r for r in product(X, repeat=3)
              if all(a <= 1 + max(r[:i], default=-1) for i, a in enumerate(r))]


def reach(table):
    result = []
    for x in X:
        seen, todo = {x}, [x]
        while todo:
            i = todo.pop()
            for a in X:
                y = table[3*a+i]
                if y not in seen:
                    seen.add(y)
                    todo.append(y)
        result.append(frozenset(seen))
    return tuple(result)


def stable(table, r):
    outputs, fixed = {}, {}
    for a, x in PAIRS:
        y = table[3*a+x]
        if outputs.setdefault((r[a], r[x]), r[y]) != r[y]:
            return False
        if a == x and fixed.setdefault(r[x], y == x) != (y == x):
            return False
    return True


def lifts(p, r):
    images = [set(r[y] for y in row) for row in p]
    return all(r[x] != r[y] or images[x] == images[y] for x, y in PAIRS)


def check():
    assert len(PARTITIONS) == 5
    observed = set()
    for table in product(X, repeat=9):
        p = reach(table)
        observed.update((p, r) for r in PARTITIONS if stable(table, r))

    requests = {}
    for mask in range(1 << 9):
        p = tuple(frozenset(y for y in X if mask & (1 << (3*x+y))) for x in X)
        if not all(x in p[x] and all(p[y] <= p[x] for y in p[x]) for x in X):
            continue
        for r in PARTITIONS:
            requests[p, r] = ' '.join(map(str, (mask, *r)))
    assert len(requests) == 29 * 5
    assert observed == {key for key in requests if lifts(*key)}

    data = ''.join(row + '\n' for row in requests.values())
    runner = Path(__file__).resolve().parent / 'checks' / 'FutureLaw.lean'
    run = subprocess.run(['lean', '-DwarningAsError=true', '--run', str(runner)],
                         input=data, text=True, stdout=subprocess.PIPE, check=True)
    different = 0
    for (p, r), line in zip(requests, run.stdout.splitlines(), strict=True):
        output = tuple(map(int, line.split()))
        assert len(output) == 18 and all(x in X for x in output)
        a, b = output[:9], output[9:]
        for table in (a, b):
            assert reach(table) == p
            assert stable(table, r) == ((p, r) in observed)
        if (p, r) in observed:
            assert tuple(map(r.__getitem__, a)) == tuple(map(r.__getitem__, b))
            different += a != b
    print(f'{3**9} binary operations, {len(requests)} order/partition pairs, '
          f'{len(observed)} realizable, {len(requests)-len(observed)} excluded, '
          f'{different} changed representatives with unchanged classes')


if __name__ == '__main__':
    if not __debug__:
        raise RuntimeError('assertions required')
    check()
