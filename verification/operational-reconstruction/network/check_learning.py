"""An external examiner for the actual two-contact learner.

No hidden response function is sent to Lean. Each pair of exposed
answers is shared by all compatible completions. A separate revision
channel gets two observations in a new run and a stale reply pair.
"""
from itertools import product
from pathlib import Path
import subprocess


def layout(m):
    # Scramble names by swapping disjoint adjacent labels. Even the
    # generating step is obtained from actual neighbouring contacts.
    names = list(range(m))
    for j in range(0, m-1, 2):
        names[j], names[j+1] = names[j+1], names[j]
    index = [names.index(k) for k in range(m)]
    op = [[names[(2*x-y) % m] for y in index] for x in index]
    return names, op


def second(op, r, a, b):
    state = [r, a, b]
    for i in (0, 1, 1, 0)*2:
        x, y = state[i:i+2]
        state[i:i+2] = y, op[y][x]
    assert state[0] == r
    return state[1]


def cases():
    for m in range(3, 16, 2):
        states, op = layout(m)
        a, b, r = states[:3]
        c = second(op, r, a, b)
        x = b
        for u, v in product(range(m), repeat=2):
            # As u,v vary, the starting reply and displacement of the
            # stale record span all pairs. The new slope and stale
            # displacement also vary independently. Replay each case
            # unchanged except for the two post-write delays.
            slope = states.index(u)
            h = [states[(slope*states.index(t)+v) % m] for t in range(m)]
            z = h[op[c][op[a][x]]]
            for phase in range(2):
                i, j = ((0, 0) if phase == 0 else (m+1, 2*m+2))
                yield (m, a, b, r, u, v, i, j, x, h[x], z), op, h


def check():
    if not __debug__:
        raise RuntimeError('the examiner requires enabled assertions')
    trials = list(cases())
    payload = ''.join(' '.join(map(str, [*args, *sum(op, [])])) + '\n'
                      for args, op, _ in trials)
    main = Path(__file__).resolve().parent / 'checks' / 'Learning.lean'
    runner = subprocess.run(['lean', '-DwarningAsError=true', '--run', str(main)],
                            text=True, check=True, input=payload, stdout=subprocess.PIPE)
    forecasts = {}
    changes = 0
    shifts = set()
    for ((m, a, b, r, u, v, i, j, x, y, z), op, h), line in zip(
            trials, runner.stdout.splitlines(), strict=True):
        c, prior, *body = map(int, line.split())
        assert c == second(op, r, a, b) and a != c
        cut = 4*(m+1)
        assert len(body) == cut + 4*m + 2
        tour = tuple(tuple(body[k:k+4]) for k in range(0, cut, 4))
        key = (m, u, v)
        assert forecasts.setdefault(key, (c, tour)) == (c, tour)
        d, old, error, revised = (body[cut+k:-2:4] for k in range(4))
        shifts.add((m, i == 0, old[a], op[z][op[y][a]]))
        points = range(m)
        assert prior == old[y]
        assert set(t[0] for t in tour[:-1]) == set(points)
        assert tour[1][0] not in (a, c)
        assert tour[0] == (a, u, a, u)
        for (w, o, l, k), row in zip(tour[:-1], tour[1:], strict=True):
            assert row == (d[w], old[o], old[l], d[k])
        for t in points:
            assert d[t] == op[c][op[a][t]] and old[t] == op[v][op[u][t]]
            assert error[t] == op[z][op[prior][t]]
            assert (error[t] == t) == (prior == z) == (old[h[t]] == h[d[t]])
            assert revised[t] == error[old[old[t]]] == op[z][op[y][t]]
            assert revised[h[t]] == h[d[d[t]]]
        fresh, prediction = body[-2:]
        assert fresh == d[d[x]] and fresh not in (x, d[x])
        assert prediction == h[fresh]
        assert (old[old[y]] != h[fresh]) == (prior != z)
        changes += prior != z
    assert len(shifts) == len(trials)  # every ordered pair of displacements in both delay regimes
    assert 0 < changes < len(trials)
    print(f'{len(trials)} revision trials, {changes} surprises, every fresh prediction correct')

    # Exhaust every completion in the two smallest nontrivial odd sizes.
    # We test only properties computed from the contact table.
    for m in (3, 5):
        names, op = layout(m)
        a = names[0]
        c = second(op, names[2], a, names[1])
        d = [op[c][op[a][t]] for t in range(m)]
        first = forecasts[m, a, c][1]
        other = forecasts[m, a, op[a][c]][1]
        assert first[0] == other[0]
        assert first[1][2] != other[1][2] and first[1][3] == other[1][3]
        assert op[a][first[1][0]] != first[1][1]
        assert op[a][other[1][0]] == other[1][1]
        good = exchanged = collapsed = first_error = 0
        for f in product(range(m), repeat=m):
            _, tour = forecasts[m, f[a], f[c]]
            ok = all(f[op[x][y]] == op[f[x]][f[y]] for x, y in product(range(m), repeat=2))
            assert all(f[x] == y for x, y, _, _ in tour) == ok
            first_error += f[tour[1][0]] != tour[1][1]
            if not ok:
                continue
            good += 1
            assert {y for _, y, _, _ in tour} == set(f)
            collapsed += len(set(f)) < m
            swap = all(f[t] == k for _, _, t, k in tour)
            assert swap == all(f[f[d[t]]] == d[f[f[t]]] for t in range(m))
            if swap:
                exchanged += 1
                assert len({t for _, _, t, _ in tour}) == m
        assert 0 < exchanged < good < m**m and collapsed and first_error
        print(f'{m} sites, {m**m} maps, {good} exact, {exchanged} crossed, '
              f'{collapsed} reduced images, {first_error} miss the first hidden reply')

    # The formal source derives odd order. Outside it the same wiring
    # can lose settings even before the environment responds.
    names, op = layout(8)
    assert second(op, *names[:3]) == names[5]
    a, c = names[1], names[5]
    assert all(op[c][op[a][x]] == x for x in names)


if __name__ == '__main__':
    check()
