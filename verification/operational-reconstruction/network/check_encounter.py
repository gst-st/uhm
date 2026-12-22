"""Finite controls for decoding, switched motion, contact and phased visits.

All searches use the actual finite maps. Neither the proposed tests
nor any predicted period limits the search.
"""
from itertools import combinations, permutations, product
from math import gcd, lcm
import sys


def decoders():
    for n in range(1, 4):
        xs = range(n)
        for k in (n, n + 1):
            maps = list(product(range(k), repeat=n))
            candidates = list(product(xs, repeat=k))
            solved = unequal = 0
            for g, h in product(maps, repeat=2):
                d = next((d for d in candidates if all(d[g[x]] == x == d[h[x]] for x in xs)), None)
                separate = all({g[x], h[x]}.isdisjoint((g[y], h[y]))
                               for x, y in combinations(xs, 2))
                if (d is not None) != separate:
                    raise ValueError(('separation', n, k, g, h, d, separate))
                if d is not None:
                    if k == n and g != h:
                        raise ValueError(('equal sizes', g, h, d))
                    solved += 1
                    unequal += g != h
            if k > n and not unequal:
                raise ValueError(('missing strict relaxation', n, k))
            print(f'{n} -> {k} outputs, shared decoder {solved}/{len(maps)**2}, '
                  f'of which G != H {unequal}')


def returns(motion, x):
    """Run one positive step before looking for a return to x."""
    seen = {x}
    y = motion[x]
    while y not in seen:
        seen.add(y)
        y = motion[y]
    return y == x


def recurrence():
    pairs = robust = cases = recurrent = 0
    for n in range(1, 6):
        xs = range(n)
        masks = list(product((False, True), repeat=n))
        for g, h in product(permutations(xs), repeat=2):
            pairs += 1
            drift = tuple(g.index(y) for y in h)
            # Try every output reader. It gets only the exit, regardless of route.
            recovered = set()
            for reader in masks:
                first = tuple(reader[y] for y in g)
                second = tuple(reader[y] for y in h)
                if first == second:
                    recovered.add(first)
            successes = 0
            for mask in masks:
                motion = tuple(h[x] if mask[x] else g[x] for x in xs)
                cyclic = all(returns(motion, x) for x in xs)
                fixed = all(mask[x] == mask[drift[x]] for x in xs)
                if not (cyclic == fixed == (mask in recovered)):
                    raise ValueError(('recurrence', g, h, mask, motion, cyclic, fixed, mask in recovered))
                successes += cyclic
                cases += 1
            recurrent += successes
            if (successes == len(masks)) != (g == h):
                raise ValueError(('all masks', g, h, successes))
            robust += successes == len(masks)
    print(f'{pairs} permutation pairs on 1..5 labels, {robust} recurrent for every mask, '
          f'{recurrent}/{cases} recurrent switches with recoverable masks')


def components(a, b):
    unseen = set(range(len(a)))
    while unseen:
        todo = [unseen.pop()]
        block = set(todo)
        while todo:
            x = todo.pop()
            for y in (a[x], b[x]):
                if y in unseen:
                    unseen.remove(y)
                    block.add(y)
                    todo.append(y)
        yield block


def scan_returns(a, b, x, g, h, z, frozen=False):
    """Test a positive return of the full (turn, marker site, probe) state."""
    start = False, x, z
    state = start
    seen = set()
    while state not in seen:
        seen.add(state)
        turn, site, probe = state
        probe = h[probe] if probe == site else g[probe]
        if not frozen:
            site = b[site] if turn else a[site]
            turn = not turn
        state = turn, site, probe
    return state == start


def involutive(row):
    return all(row[y] == x for x, y in enumerate(row))


def scans():
    cases = probes = passed = local = noninjective = missed = 0
    witness = None
    for n in range(1, 4):
        xs = range(n)
        rows = [r for r in permutations(xs) if involutive(r)]
        for a, b in product(rows, repeat=2):
            reachable = {x: block for block in components(a, b) for x in block}
            for x, g, h in product(xs, permutations(xs), product(xs, repeat=n)):
                moving = [scan_returns(a, b, x, g, h, z) for z in xs]
                frozen = [scan_returns(a, b, x, g, h, z, frozen=True) for z in xs]
                same = all(g[y] == h[y] for y in reachable[x])
                if all(moving) != same or all(frozen) != (g[x] == h[x]):
                    raise ValueError(('marker scan', a, b, x, g, h, reachable[x], moving, frozen))
                cases += 1
                probes += n
                noninjective += len(set(h)) < n
                passed += all(moving)
                local += all(moving) and g != h
                if all(frozen) and not all(moving):
                    missed += 1
                    if witness is None:
                        witness = (a, b, x, g, h, moving.index(False))
    if witness is None:
        raise ValueError('missing frozen marker counterexample')
    print(f'{cases} scans on 1..3 labels, {noninjective} with noninjective H, {probes} probes, '
          f'{passed} scans return every probe, of which {local} have G != H')
    print(f'{missed} false passes with frozen marker, first (A, B, x, G, H, failed probe) {witness}')


def transport(compare):
    lean = {}
    if compare:
        for line in sys.stdin:
            n, code, a, b, bits = map(int, line.split())
            if (n, code, a, b) in lean:
                raise ValueError(('duplicate Lean case', n, code, a, b))
            lean[n, code, a, b] = bits
    tables = cases = trials = probes = passed = failed_involutive = 0
    witness = None
    for n in range(1, 4):
        xs = range(n)
        for code, table in enumerate(product(product(xs, repeat=n), repeat=n)):
            tables += 1
            seeds = [x for x in xs if involutive(table[x])]
            for a, b in product(seeds, repeat=2):
                left, right = table[a], table[b]
                span = next(c for c in components(left, right) if a in c)
                if len(span) != n:
                    continue
                cases += 1
                # The 2n trials retain both seed slots even if a == b.
                failure = None
                bits = 0
                for z, s in product(xs, (a, b)):
                    g = tuple(table[s][y] for y in table[z])
                    h = tuple(table[table[s][z]][y] for y in table[s])
                    trials += 1
                    for probe in xs:
                        probes += 1
                        hit = scan_returns(left, right, a, g, h, probe)
                        bits = 2 * bits + hit
                        if not hit and failure is None:
                            failure = (z, s, probe)

                if compare and lean.pop((n, code, a, b), None) != bits:
                    raise ValueError(('Lean scan disagreement', n, code, a, b, bits))
                # Independently check bijectivity and preservation of every product.
                automorphisms = all(
                    len(set(row)) == n and
                    all(row[table[i][j]] == table[row[i]][row[j]] for i, j in product(xs, repeat=2))
                    for row in table)
                twice = all(involutive(row) for row in table)
                if (failure is None) != (automorphisms and twice):
                    raise ValueError(('transport', table, a, b, failure, automorphisms, twice))
                passed += failure is None
                if twice and failure is not None:
                    failed_involutive += 1
                    if witness is None:
                        witness = (table, a, b, failure)
    if lean:
        raise ValueError(('unexpected Lean scans', len(lean)))
    if witness is None:
        raise ValueError('missing involutive rows without transport')
    print(f'{tables} binary tables on 1..3 labels, {cases} spanning seed cases, '
          f'{trials} trials, {probes} probes, {passed} cases pass')
    print(f'{failed_involutive} fail despite involutive rows, '
          f'first (L, a, b, failed (z, s, probe)) {witness}')


def changes():
    """Change a nonseed action by conjugation, preserving involutivity.
    The doubled carrier stores a colour which flips on every action.
    Check every ordered pair outside the trials on the unmodified table.
    """
    held_out = mutations = 0
    for m, sheets in product((3, 5, 7), (1, 2)):
        xs = range(m * sheets)
        table = [tuple((2*i-j) % m + m*((j//m + 1) % sheets) for j in xs) for i in xs]
        a, b = table[:2]
        if len(list(components(a, b))) != 1:
            raise ValueError(('coverage', m, sheets))

        def accepts():
            for z, s in product(xs, (a, b)):
                g = tuple(s[y] for y in table[z])
                h = tuple(table[s[z]][y] for y in s)
                for x in xs:
                    if not scan_returns(a, b, 0, g, h, x):
                        return False
            return True

        if not accepts():
            raise ValueError(('baseline', m, sheets))
        for z, s in product(xs, xs[2:]):
            if any(table[s][table[z][x]] != table[table[s][z]][table[s][x]] for x in xs):
                raise ValueError(('held-out pair', m, sheets, z, s))
            held_out += 1
        for z in xs[2:]:
            row = table[z]
            for i, j in combinations(xs, 2):
                swap = list(xs)
                swap[i], swap[j] = j, i
                mutated = tuple(swap[row[swap[x]]] for x in xs)
                if mutated == row:
                    continue
                table[z] = mutated
                if not involutive(mutated) or accepts():
                    raise ValueError(('nonseed change', m, sheets, z, i, j))
                mutations += 1
            table[z] = row
    print(f'{held_out} held-out pairs verified on six carriers, '
          f'{mutations} changes by transposition detected with both seed rows fixed')


def advance(a, b):
    return b, tuple(b[a[y]] for y in b)


def encounters():
    pairs = blocks = steps = trials = meetings = 0
    global_pairs = partial_pairs = false_pairs = 0
    witness = None
    for n in range(1, 7):
        xs = tuple(range(n))
        rows = [r for r in permutations(xs) if involutive(r)]
        for a, b in product(rows, repeat=2):
            parts = list(components(a, b))
            pairs += 1
            blocks += len(parts)
            step, back = tuple(b[x] for x in a), tuple(a[x] for x in b)
            forward, reverse = step, xs
            left, right = (a, b), (b, a)
            seen = set()
            partial = False
            agreed = False
            while (left, right, forward, reverse) not in seen:
                t = len(seen)
                seen.add((left, right, forward, reverse))
                steps += 1
                u, v = left[1], right[1]
                agreed |= u == v
                for x in xs:
                    # The two second rows at A(x) start at BA(x) and AA(x).
                    if (forward[x], reverse[x]) != (u[a[x]], v[a[x]]):
                        raise ValueError(('packet positions', a, b, t, x, forward, reverse, u, v))
                hits = {x for x in xs if forward[x] == reverse[x]}
                trials += n
                meetings += len(hits)
                for block in parts:
                    same = all(u[y] == v[y] for y in block)
                    if any((x in hits) != same for x in block):
                        raise ValueError(('component agreement', a, b, t, block, hits, u, v))
                if hits and u != v:
                    partial = True
                    if witness is None:
                        witness = (n, a, b, t, min(hits), next(y for y in xs if u[y] != v[y]))
                left, right = advance(*left), advance(*right)
                forward = tuple(step[y] for y in forward)
                reverse = tuple(back[y] for y in reverse)
            global_pairs += agreed
            partial_pairs += partial
            false_pairs += partial and not agreed
    if witness is None:
        raise ValueError('missing disconnected counterexample')
    print(f'{pairs} ordered pairs on 1..6 labels, {blocks} components, {steps} joint states, '
          f'{meetings}/{trials} packet meetings')
    print(f'{global_pairs} pairs ever agree globally, {partial_pairs} ever agree on some but '
          f'not all components, of which {false_pairs} never agree globally')
    print(f'least counterexample (n, A, B, time, meeting seed, disagreeing input) {witness}')


def counters():
    cases = compatible = distinct = 0
    for p, q in product(range(1, 11), repeat=2):
        traces = set()
        hits = 0
        for a, b in product(range(p), range(q)):
            # Advance both phases, counting a joint visit at time zero as well.
            x, y = a, b
            seen = set()
            visits = []
            while (x, y) not in seen:
                if x == y == 0:
                    visits.append(len(seen))
                seen.add((x, y))
                x, y = (x + 1) % p, (y + 1) % q
            if (x, y) != (a, b) or len(seen) != lcm(p, q):
                raise ValueError(('joint period', p, q, a, b, x, y, len(seen)))
            if len(visits) != int((a - b) % gcd(p, q) == 0):
                raise ValueError(('simultaneous visits', p, q, a, b, visits))
            if any((a + t) % p or (b + t) % q for t in visits):
                raise ValueError(('visit phase', p, q, a, b, visits))
            # For fixed p, q the times in one full period determine the entire trace.
            traces.add(tuple(visits))
            hits += bool(visits)
            cases += 1
        if len(traces) != hits + (hits < p * q):
            raise ValueError(('distinct traces', p, q, hits, len(traces)))
        compatible += hits
        distinct += len(traces)
    print(f'periods 1..10, {compatible}/{cases} phase pairs visit together, '
          f'{cases - compatible} never do, {distinct} traces summed over period pairs')


if __name__ == '__main__':
    decoders()
    recurrence()
    scans()
    transport('--lean' in sys.argv)
    changes()
    encounters()
    counters()
