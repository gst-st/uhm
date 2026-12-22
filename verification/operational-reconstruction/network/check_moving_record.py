"""Independent contact simulation. Only the examiner knows the orbit formula."""
from itertools import permutations, product
from typing import NamedTuple

from check_arrival import LINKS, SITES, arrivals
from check_orbit_support import catalogue


class Device(NamedTuple):
    drive: tuple
    head: tuple
    trace: tuple


class Bench:
    def __init__(self, row, lamp, anchor, second):
        self.row = row
        self.lamp = lamp
        self.anchor = anchor
        self.second = second

    def contact(self, pair, incoming):
        return incoming, self.row(incoming, pair[0])

    def pass_through(self, pair, z):
        for address in pair:
            z = self.row(address, z)
        return z

    def imprint(self, pair, x):
        return self.contact(self.contact(pair, self.anchor), x)

    def start(self, spare, x):
        return Device(self.imprint(spare.drive, self.second),
                      self.imprint(spare.head, self.anchor),
                      self.imprint(spare.trace, x))

    def renew(self, state, delays):
        def pause(pair, n):
            for _ in range(n):
                pair = self.contact(pair, pair[1])
            return pair
        return Device(*(pause(pair, n) for pair, n in zip(state, delays, strict=True)))

    def read(self, state, z):
        value = self.pass_through(state.head, z)
        return self.lamp(value), self.lamp(self.pass_through(state.drive, value))

    def tap(self, state):
        return self.read(state, self.pass_through(state.trace, self.anchor))

    def step(self, state):
        if any(self.tap(state)):
            return state
        command = self.pass_through(state.drive, state.head[1])
        return state._replace(head=self.contact(state.head, command))

    def challenge(self, state, y):
        return self.tap(state._replace(trace=self.imprint(state.trace, y)))

    def offer(self, panel, spare, x, pauses):
        state = self.start(spare, x)
        z = self.pass_through(state.trace, self.anchor)
        if any(any(self.read(route, z)) for route in panel):
            return panel
        for d in pauses:
            state = self.step(self.renew(state, d))
        return [state, *panel] if any(self.tap(state)) else panel


def ring(n, second=1):
    return Bench(lambda a, z: (2*a-z) % n, lambda y: y == 0, 0, second)


def spare(n):
    return Device((n-1, 0), (0, n-1), (n//2, n-2))


def small_sources():
    """All permutation transport laws through size four, including repeated rows."""
    totals = [0, 0]
    for n in range(2, 5):
        xs = range(n)
        tables = catalogue(n)  # independently checks completeness by brute force
        for table in tables:
            b = Bench(lambda a, x: table[a][x], lambda x: x == 0, 0, 1)
            pairs = tuple(product(xs, repeat=2))
            for drive, head in product(pairs, repeat=2):
                p = tuple(b.pass_through(drive, x) for x in xs)
                v = head[1]
                new = b.contact(head, p[v])
                double = all(b.pass_through(new, x) == p[p[b.pass_through(head, x)]] for x in xs)
                reverses = all(p[table[v][p[x]]] == table[v][x] for x in xs)
                assert double == reverses
                totals[double] += 1
            refs = [i for i in xs if all(table[i][table[i][x]] == x for x in xs)]
            for a, c, light, x in product(refs, refs, xs, xs):
                b = Bench(lambda i, z: table[i][z], lambda z: z == light, a, c)
                state = b.start(spare(n), x)
                z = table[x][table[a][a]]
                covered = False
                for r in range(n):
                    next_z = table[c][table[a][z]]
                    covered |= light in (z, next_z)
                    assert any(b.tap(state)) == covered
                    if covered:
                        for y in xs:
                            same = b.challenge(state, x) == b.challenge(state, y)
                            assert same == (table[x][table[a][a]] == table[y][table[a][a]])
                    state = b.step(b.renew(state, (1, r, 2)))
                    z = table[c][table[a][next_z]]
        print("Verified", len(tables), "transport laws on", n, "states")
    assert all(totals)
    print("Double step absent / present", *totals)


def examine():
    for n in range(3, 20, 2):
        b = ring(n)
        for i, j, x in product(range(n), repeat=3):
            assert b.imprint((i, j), x) == (x, 2*x % n)
        costs = []
        for x in range(n):
            state = b.start(spare(n), x)
            # Detect a loop without supplying a stop count to the device.
            visited = set()
            while not any(b.tap(state)):
                assert state not in visited
                visited.add(state)
                state = b.step(state)
            costs.append(len(visited))
            assert len(visited) == ((-x) % n)//2
            for d in [(0, 0, 0), (1, 2, 3), (n+2, n-1, 2*n)]:
                live = b.start(spare(n), x)
                for _ in range(n+1):
                    live = b.step(b.renew(live, d))
                assert b.tap(live) == b.tap(state)
                for y in range(n):
                    fresh = b.challenge(live, y)
                    assert fresh == b.challenge(state, y)
                    assert (fresh == b.challenge(live, x)) == (x == y)
        assert max(costs) == n//2
    print("Odd rings 3..19, overwrite, sharp delays, fresh probes verified")


def interventions():
    n = 7
    b = ring(n)
    old = b.start(spare(n), 0)
    pairs = list(permutations(range(n), 2))

    def answers(route):
        return {x: b.challenge(route, x) for x in range(n)}

    def separated(table):
        return {(x, y) for x, y in pairs if table[x] != table[y]}

    fixed = separated(answers(old))
    restored = set()
    replay = 0
    for x in range(n):
        state = b.start(spare(n), x)
        for _ in range(n//2):
            state = b.step(state)
        active = answers(state)
        assert any(active[x])
        # Use this route on all ordered pairs independently of training.
        # This replay has the same distribution of search histories.
        replay += len(separated(active))
        assert len(separated(active)) == len(fixed)
        reset = state._replace(head=old.head)
        assert answers(reset) == answers(old)
        restored.update((x, y) for y in range(n) if active[x] != active[y])
        assert answers(b.renew(old, (x, n+x, 2*x))) == answers(old)
        if x == 2:
            assert (0, 1) in fixed - separated(active)
            assert (2, 3) in separated(active) - fixed
    assert len(fixed) == n*(n-1) - (n-2)*(n-3)
    assert replay == n*len(fixed)
    assert restored == set(pairs)
    print("Fixed versus target-specific separation", len(fixed), len(restored), "of", len(pairs))

    # A renewal between the two writes may change the first address.
    interrupted = b.contact((1, 3), b.anchor)
    interrupted = b.contact(interrupted, interrupted[1])
    assert b.pass_through(b.contact(interrupted, 2), 0) != b.pass_through(b.imprint((1, 3), 2), 0)

    paths = 0
    for order in permutations(range(n)):
        panel = []
        signatures = [() for _ in range(n)]
        for x in order:
            panel = [b.renew(s, (2, 3, 1)) for s in panel]
            panel = b.offer(panel, spare(n), x, [(3, 1, 2)]*(n//2))
            new = [tuple(b.challenge(s, y) for s in panel) for y in range(n)]
            assert any(map(any, new[x]))
            assert all(s == t[-len(s):] for s, t in zip(signatures, new) if s)
            signatures = new
        assert len(set(signatures)) == n
        paths += 1
    print("Fully separated with retention in", paths, "orders")

    # An inadequate shift never illuminates this trace. A second input
    # witnesses a different limitation, aliasing at the transducer.
    blind = ring(9, 3)
    s = blind.start(spare(9), 1)
    seen = set()
    while s not in seen:
        seen.add(s)
        assert not any(blind.tap(s))
        s = blind.step(s)
    assert not blind.offer([], spare(9), 1, [(0, 0, 0)]*len(seen))
    for n in (4, 6, 8):
        b = ring(n)
        for x in range(n//2):
            s = b.start(spare(n), x)
            for _ in range(n):
                assert b.challenge(s, x) == b.challenge(s, x+n//2)
                s = b.step(s)
    flat = Bench(lambda a, z: z, lambda z: z == 0, 0, 1)
    assert len({flat.challenge(old, y) for y in range(7)}) == 1


def predict():
    # Links feed an event simulator. Only the packet reaches the bench.
    for cw, rev in [(6, 6), (4, 8)]:
        links = {(i, j): cw if (i+1) % 3 == j else rev for i, j in LINKS}
        t = [arrivals(links, i) for i in SITES]
        circuit = t[0][1] + t[1][2] + t[2][0]
        loop = t[0][2] + t[2][0]
        for n in (3, 5, 7, 9):
            b = ring(n)
            invisible = split = merged = 0
            for phase in range(n):
                x, y = ((phase + t[i][1] - t[i][2]) % n for i in (0, 1))
                s = b.start(spare(n), x)
                invisible += b.challenge(s, x) == b.challenge(s, y)
                for _ in range(n//2):
                    s = b.step(b.renew(s, (3, 1, 2)))
                left, right = b.challenge(s, x), b.challenge(s, y)
                assert (left == right) == ((circuit-loop) % n == 0)
                split += left != right
                merged += left != right and any(left) == any(right)
                if (cw, rev, n, phase) == (6, 6, 7, 2):
                    assert (left, right) == ((False, True), (True, False))
            print("links", cw, rev, "ring", n, "equal before", invisible,
                  "different after", split, "lost by OR", merged)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("checks require assertions")
    small_sources()
    examine()
    interventions()
    predict()
