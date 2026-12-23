"""Blind replay of the actual Lean ports and an independent wiring census."""
from itertools import permutations, product
from pathlib import Path
import subprocess


def dot(x, y):
    return sum(a*b for a, b in zip(x, y, strict=True))


def plus(x, y):
    return tuple(a+b for a, b in zip(x, y, strict=True))


def apply(w, x):
    return tuple(x[abs(i)-1] * (1 if i > 0 else -1) for i in w)


def census():
    # These are finite controls only. The no-third theorem for the plane
    # quantifies over all substitutions, including long programs.
    for n in (2, 4):
        axes = [tuple(int(i == j) for i in range(n)) for j in range(n)]
        tests = axes + [plus(x, y) for x, y in product(axes, repeat=2)]
        s, t = (1, -2, 3, -4)[:n], (2, 1, 4, 3)[:n]
        count = singles = both = 0
        for p in permutations(range(1, n+1)):
            for signs in product((-1, 1), repeat=n):
                u = tuple(i*j for i, j in zip(p, signs, strict=True))
                if not all(apply(u, apply(u, x)) == x for x in axes):
                    continue
                count += 1
                def clear(words):
                    return all(dot(apply(u, x), apply(v, x)) == 0
                               for x, v in product(words, (s, t)))
                singles += clear(axes)
                both += clear(tests)
                for v in (s, t):
                    short = all(dot(apply(u, x), apply(v, x)) == 0 for x in tests)
                    reverse = all(plus(apply(u, apply(v, x)), apply(v, apply(u, x)))
                                  == (0,)*n for x in axes)
                    assert short == reverse
        assert both == (0 if n == 2 else 2)
        print(n, 'axes: reciprocal signed permutations, singleton survivors, full survivors:',
              count, singles, both)
    # Identity versus exchange passes all singleton checks on basis commands.
    e, f = (1, 0), (0, 1)
    assert dot(e, f) == dot(f, e) == 0
    assert dot(plus(e, f), plus(f, e)) != 0


def check():
    grid = list(product(range(-2, 3), repeat=4))
    data = ''.join(' '.join(map(str, x))+'\n' for x in grid)
    runner = Path(__file__).resolve().parent / 'checks' / 'Switch.lean'
    run = subprocess.run(['lean', '-DwarningAsError=true', '--run', str(runner)],
                         input=data, text=True, stdout=subprocess.PIPE, check=True)
    ports = {}
    for x, line in zip(grid, run.stdout.splitlines(), strict=True):
        a, b, c, d = x
        n = 8*dot(x, x)
        # Standalone arithmetic. No calls to the Lean dictionaries.
        h = 8*(a*a-b*b+c*c-d*d)
        k = 16*(a*b+c*d)
        j = 16*(a*d-b*c)
        assert h*h+k*k+j*j == n*n
        row = tuple(map(int, line.split()))
        assert row == (*x, n, h, k, j, 4*n, 4*n, 0, 4*n, 0, 0,
                       8*a*a, 8*b*b, 8*(a*a-b*b), 0, 0, 0, 0, int(n > 0), 0), (x, row)
        ports[x] = row[4:8]
    assert ports[(1, 0, 0, 1)] == (16, 0, 0, 16)
    assert ports[(1, 0, 0, -1)] == (16, 0, 0, -16)
    print(len(grid), 'four-command preparations; two orders per preparation; one null control')


if __name__ == '__main__':
    if not __debug__:
        raise RuntimeError('assertions required')
    census()
    check()
