"""Compare the running, relabelled Lean source with an independent examiner.

The analytical oracle uses ordinary integers solely on this side of the
interface. No hidden response function, score, context identity, divisibility
test or desired number of slots is sent to the learner.
"""
from itertools import chain
from math import gcd
from pathlib import Path
import subprocess

from check_learning import layout, second


def distances(m, moves):
    # Shortest paths computed independently, using only positive steps.
    dist = {0: 0}
    queue = [0]
    for x in queue:
        for move in moves:
            y = (x+move) % m
            if y not in dist:
                dist[y] = dist[x]+1
                queue.append(y)
    return dist


def stream(m, base, small_steps):
    names, op = layout(m)
    a, b, t = names[:3]
    c = second(op, t, a, b)
    step = lambda x: op[c][op[a][x]]
    d = names.index(step(a))
    assert gcd(d, m) == 1
    f = lambda x: names[(base*names.index(x)+1) % m]
    order = sorted(range(m), key=lambda k: gcd(k-base, m), reverse=small_steps)
    events = []
    data = [m, a, b, t, f(a), f(c), *chain.from_iterable(op)]
    # Reverse order, changed offset. The bank must survive every other
    # acquisition in between. All slopes occur once per pass.
    for j, k in enumerate(order + order[::-1]):
        h = [names[(k*names.index(x) + j//m) % m] for x in range(m)]
        data.extend([h[a], h[step(a)]])
        events.append((k, h))
    return ' '.join(map(str, data)), (names, base, f, events, a, c, t, d)


def check(lines, names, base, f, events, a, c, t, d):
    m = len(names)
    _, op = layout(m)
    stride = m
    records = []
    history = []
    current = a
    paused = composed = added = recalled = erased_hits = 0
    original_cost = compact_cost = 0
    targets = set()
    for j, (k, h) in enumerate(events):
        row = list(map(int, next(lines).split()))
        scan, fresh, early, intact, erased, size, cost, predicted, question = row[:9]
        assert scan == c and question == current
        assert fresh == names[2*d % m] and fresh not in (a, names[d])
        recoded, packed, length = row[9:12]
        # Direct fresh-data control. Accuracy alone cannot show memory.
        direct = op[h[names[d]]][h[a]]
        assert predicted == packed == h[fresh] == direct
        reach = [h[names[2*d*i % m]] for i in range(1, m+1)]
        assert row[12:12+2*m:2] == row[13:12+2*m:2] == reach
        row = row[12+2*m:]
        original_cost += cost
        compact_cost += length
        targets.add(question)
        # Independently compute the cosets of the previously generated
        # subgroup. The operational algorithm uses only the return lamp.
        delta = 2*d*(k-base) % m
        after = gcd(stride, delta)
        old = after == stride
        # m is an explicit abstention, outside the alphabet.
        assert intact == recoded == (h[fresh] if old else m)
        assert erased == (h[fresh] if delta == 0 else m)
        if j >= m:
            erased_hits += erased != m
        assert early == (not records or delta == 0)
        paused += not early
        if not old:
            assert j < m and stride >= 3*after
            records.insert(0, delta)
            added += 1
        elif j >= m:
            recalled += 1
        stride = after
        history.append(m//stride)
        assert size == len(records) and 3**size <= m
        assert row[:size] == [names[(names.index(t)+s) % m] for s in records]
        assert cost == distances(m, records)[delta]
        assert length == distances(m, [2*d*stride])[delta]
        composed += cost > 1
        # All candidates at the exact same question. Each return wire
        # must restore the reference reply before trying the next word.
        proposals = row[size::2]
        restored = row[size+1::2]
        assert len(proposals) == len(restored) == m//stride
        assert set(restored) == {f(current)}
        assert set(proposals) == {names[(names.index(f(current))+s) % m]
                                  for s in range(0, m, stride)}
        current = names[(names.index(current)+d) % m]
    assert len(targets) == m and recalled == m
    return added, recalled, composed, paused, erased_hits, original_cost, compact_cost, tuple(dict.fromkeys(history))


def main():
    if not __debug__:
        raise RuntimeError('assertions required')
    cases = [stream(m, b, small) for m in (*range(3, 16, 2), 27)
             for b in (1, 0) for small in (True, False)]
    runner = Path(__file__).resolve().parent / 'checks' / 'Accumulation.lean'
    run = subprocess.run(['lean', '-DwarningAsError=true', '--run', str(runner)],
                         input=''.join(s+'\n' for s, _ in cases),
                         stdout=subprocess.PIPE, text=True, check=True)
    lines = iter(run.stdout.splitlines())
    results = [check(lines, *params) for _, params in cases]
    assert next(lines, None) is None
    assert any(len(case[-1]) >= 4 for case in results)
    for fine, coarse in zip(results[::2], results[1::2], strict=True):
        assert fine[-1][-1] == coarse[-1][-1]
        assert fine[0] >= coarse[0] == 1
    totals = [sum(case[i] for case in results) for i in range(7)]
    print(sum(len(p[0])*len(p[3]) for _, p in cases), 'replay steps per line')
    print(len(cases), 'sessions,', sum(len(p[3]) for _, p in cases),
          'episode targets, correct on both lines and direct control')
    print('admissions, recalls after reversal, multi-step programs, inconclusive shallow tests, recalls after erasure:', *totals[:5])
    print('retained correction steps, original and recoded:', *totals[5:])
    for (_, params), result in zip(cases, results, strict=True):
        print('sites', len(params[0]), 'reference slope', params[1],
              'reachable counts', result[-1], 'steps', result[5:7])


if __name__ == '__main__':
    main()
