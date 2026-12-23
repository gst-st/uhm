"""Examine a continuous contact learner from the outside.

Only pairs of replies, quiet ticks and the initial source cross the wire.
The oracle scores each completed round using distances on the cyclic carrier.
The old and new programs see the same cues. These are replay deadlines,
not promises that a new bank was available before its training round ended.
"""
from itertools import chain, combinations
from math import gcd
from pathlib import Path
import subprocess

from check_accumulation import distances
from check_learning import layout, second


def batches(m, width):
    # Leading silence leaves every active interval at exactly this width.
    for first in range(1, m, m // width):
        block = range(first, min(first + m // width, m))
        yield [None] * (m - len(block)*width) + [
            item for s in block for item in [s] + [None]*(width-1)]


def experiments():
    for m, base in ((3, 0), (5, -1), (7, 2), (9, 1)):
        quiet = [None]*m
        rush = list(range(m))
        # Same actions with changed offsets. Compress under silence, then
        # ask again with the original short windows, without resetting.
        rounds = [quiet, quiet[1:]+[0], rush, rush, quiet, rush]
        if m == 9:
            for width in (2, 3, 4):
                rounds.extend(batches(m, width))
        yield m, base, rounds
    yield 9, 0, [[None, 3, 6, None, 3, None, None, None, None],
                 [6, 3, 0, None, None, None, None, None, None],
                 [None]*9, [None, 6, 3, None, 6, None, None, None, None],
                 [1, None, 2, None, None, 6, 3, None, None], [None]*9]
    # Neither urgent move generates the group on its own.
    yield 15, 1, [[None]*13 + [3, 5], [None]*15]


def stream(m, base, rounds):
    names, op = layout(m)
    a, b, t = names[:3]
    c = second(op, t, a, b)
    d = names.index(op[c][op[a][a]])
    assert gcd(d, m) == 1 and names[2*d % m] not in (a, names[d])
    f = lambda x: names[(base*names.index(x)+1) % m]
    data = [m, a, b, t, f(a), f(c), *chain.from_iterable(op)]
    demands = []
    for epoch, ticks in enumerate(rounds):
        assert len(ticks) == m
        active = [j for j, s in enumerate(ticks) if s is not None]
        ends = dict(zip(active, active[1:]+[m]))  # ignore leading silence
        requests = []
        for j, delta in enumerate(ticks):
            if delta is None:
                data.extend((m, m))
                continue
            slope = (base + delta*pow(2*d, -1, m)) % m
            offset = (epoch+j) % m
            y, z, target = [names[(offset+slope*i*d) % m] for i in range(3)]
            assert op[z][y] == target  # fresh-data control with no memory
            data.extend((y, z))
            requests.append((delta, ends[j]-j, target))
        demands.append(requests)
    return ' '.join(map(str, data)), (names, a, c, t, d, f, demands)


def minimum(m, group, requests, require_pilot=True):
    # Enumerate every subset, independent of the order or labels in Lean.
    # Repeating an instruction needs no duplicate, and zero is free.
    for size in range(len(group)):
        for bank in combinations(sorted(group-{0}), size):
            if require_pilot and size and not any(m//gcd(m, s) == len(group) for s in bank):
                continue
            costs = distances(m, bank)
            if set(costs) == group and all(costs[s] <= h for s, h, _ in requests):
                return size
    raise AssertionError('even the full bank could not serve its own requests')


def check(lines, names, a, c, t, d, f, demands):
    m = len(names)
    old = {0: 0}
    sizes, timely = [], []
    totals = [0]*5  # cold, late, timely, corrected, joint positions
    for epoch, requests in enumerate(demands):
        row = list(map(int, next(lines).split()))
        scan, clock, period, size, pilot = row[:5]
        tag = (m, epoch, requests)
        assert (scan, clock) == (c, m), tag
        assert 0 <= size < m and 0 <= pilot < m, tag
        assert len(row) == 5 + size + 4*len(requests) + 2*(m*period+1), tag
        shift = lambda z: (names.index(z)-names.index(t)) % m
        q = shift(pilot)
        bank = list(map(shift, row[5:5+size]))
        group = set(distances(m, [*old, *(s for s, _, _ in requests)]))
        costs = distances(m, bank)
        assert set(costs) == group and period == len(group) == m//gcd(m, q), tag
        assert (q in bank if period > 1 else not bank and q == 0), tag
        assert size == minimum(m, group, requests), tag
        if m == 15 and epoch == 0:
            assert minimum(m, group, requests, require_pilot=False) == 2 < size == 3
        sizes.append(size)
        start = totals[2]
        cursor = 5 + size
        for s, width, target in requests:
            window, before, patient, after = row[cursor:cursor+4]
            cursor += 4
            status = 0 if s not in old else 1 if old[s] > width else 2
            totals[status] += 1
            assert before == (target if status == 2 else m), tag
            assert patient == (target if s in old else m), tag
            assert window == width and costs[s] <= width and after == target, tag
            totals[3] += 1
        timely.append(totals[2] - start)
        tour = list(zip(row[cursor::2], row[cursor+1::2], strict=True))
        assert tour[0] == tour[-1] == (a, f(a)), tag
        expected = {(x, names[(names.index(f(x))+s) % m]) for x in names for s in group}
        assert set(tour[:-1]) == expected and len(expected) == len(tour)-1, tag
        for i, (x, y) in enumerate(tour[:-1], 1):
            if i % period:
                step = (x, names[(names.index(y)+q) % m])
            else:
                x1 = names[(names.index(x)+d) % m]
                step = (x1, names[(names.index(y)+names.index(f(x1))-names.index(f(x))) % m])
            assert tour[i] == step, (tag, i)
        totals[4] += m*period
        old = costs
    if not demands[0]:
        assert sizes[:6] == [0, 0, m-1, m-1, 1, m-1]
        assert [timely[i] for i in (2, 3, 5)] == [1, m, 2]
        print('sites', m, 'on time before writing on first, repeated, post-quiet rush:',
              timely[2], timely[3], timely[5])
    return sizes, totals


def main():
    if not __debug__:
        raise RuntimeError('assertions required')
    # Independent finite check of the gap between counting and realizability.
    sizes = [sum(h <= 3 for h in distances(9, bank).values())
             for bank in combinations(range(1, 9), 2)]
    assert len(sizes) == 28 and max(sizes) == 8
    sessions = [stream(*case) for case in experiments()]
    runner = Path(__file__).resolve().parent / 'checks' / 'Organization.lean'
    proc = subprocess.run(['lean', '-DwarningAsError=true', '--run', str(runner)],
                          input=''.join(line+'\n' for line, _ in sessions),
                          text=True, stdout=subprocess.PIPE, check=True)
    lines = iter(proc.stdout.splitlines())
    results = [check(lines, *args) for _, args in sessions]
    assert next(lines, None) is None
    for (_, args), (sizes, _) in zip(sessions, results, strict=True):
        print('sites', len(args[0]), 'minimum resident pairs by round', *sizes)
    totals = [sum(xs) for xs in zip(*(r[1] for r in results), strict=True)]
    assert all(totals) and sum(totals[:3]) == totals[3]
    print(len(sessions), 'sessions,', sum(len(s) for s, _ in results), 'rounds')
    print('old bank missing, late, on time, new bank on time, joint positions:', *totals)


if __name__ == '__main__':
    main()
