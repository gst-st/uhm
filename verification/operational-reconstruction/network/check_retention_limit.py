"""Replay the discovery and exchange rules from contact and lamp operations."""
from itertools import combinations, product

from check_moving_record import Bench, Device, ring, spare
from check_orbit_support import catalogue


def relay(bench, donor, blank):
    """Each second component is used once, then both ends take the contact."""
    moving, records = [], []
    for sender, receiver in zip(donor, blank, strict=True):
        for _ in range(2):
            label = sender[1]
            sender = bench.contact(sender, label)
            receiver = bench.contact(receiver, label)
        moving.append(sender)
        records.append(receiver)
    return Device(*moving), Device(*records)


def prepare(bench, worker, supply, require_light):
    worker = bench.start(worker, bench.second)
    routes = []
    for blank, waits in supply:
        first, second = bench.tap(worker)
        if first and not require_light:
            break
        worker, copy = relay(bench, worker, blank)
        routes.append(bench.renew(copy, waits))
        if first or second:
            break
        worker = bench.step(bench.renew(worker, waits))
    return routes


def swap_via_contacts(b, pair, blank):
    # Hold the first emitted address until the second has arrived.
    first = pair[1]
    second = b.contact(pair, first)[1]
    return b.contact(b.contact(blank, second), first)


def probes(b, route, site):
    def back(pair, value):
        inverse = swap_via_contacts(b, pair, route.trace)
        return b.pass_through(inverse, value)

    return back(route.head, site), back(route.head, back(route.drive, site))


def protected(b, changed, new):
    return all(any(map(any, new(z))) for route in changed for z in probes(b, route, b.anchor))


def approval(bench, drive, old, new, supply):
    """old and new return the ordered lamp pairs. No stop means no approval."""
    z = bench.anchor
    seen = many = lost = False
    for _ in supply:
        if not any(map(any, new(z))):
            many |= seen
            seen = True
            lost |= any(map(any, old(z)))
        z = bench.pass_through(drive, z)
        if bench.lamp(z):
            return not (many and lost)
    return None


def retained(bench, panel):
    return lambda z: tuple(bench.read(s, z) for s in panel)


def raw(bench, panel, x):
    return tuple(bench.challenge(s, x) for s in panel)


def reference(old, new, xs):
    """Examiner compares all pairs, independently of the marker rule."""
    return all(new(x) != new(y) or old(x) == old(y) for x, y in combinations(xs, 2))


def stock(s, count):
    return [(s, (i % 2, i, 2*i+1)) for i in range(count)]


def odd_devices():
    for n in range(1, 24, 2):
        bench = ring(n)
        moving = spare(n) if n > 1 else Device(*([(0, 0)]*3))
        for want in (False, True):
            limit = (n + int(want))//2
            for slots in range(limit+3):
                routes = prepare(bench, moving, stock(moving, slots), want)
                assert len(routes) == min(limit, slots)
                signals = [raw(bench, routes, x) for x in range(n)]
                assert len(set(signals)) == min(2*slots+1, n)
                assert sum(any(map(any, u)) for u in signals) == min(2*len(routes), n)
    print("Contact construction and all smaller supplies, odd sizes 1 through 23")


def all_small():
    """Include repeated rows, fixed points and non-spanning references."""
    local = full = even = witnesses = 0
    for n in range(2, 5):
        xs = range(n)
        for table in catalogue(n):
            inv = [i for i in xs if all(table[i][table[i][z]] == z for z in xs)]
            for a, b in product(inv, repeat=2):
                bench = Bench(lambda i, z: table[i][z], lambda z: z == a, a, b)
                z, orbit = a, []
                while z not in orbit:
                    orbit.append(z)
                    z = table[b][table[a][z]]
                assert z == a
                m = len(orbit)
                local += 1
                even += m % 2 == 0
                for want in (False, True):
                    routes = prepare(bench, spare(n), stock(spare(n), n+1), want)
                    assert len(routes) == (m+int(want))//2
                    assert len({retained(bench, routes)(x) for x in orbit}) == m
                for s in routes:
                    for port, z in enumerate(probes(bench, s, bench.anchor)):
                        assert [x for x in xs if bench.read(s, x)[port]] == [z]
                        witnesses += 1
                if b in orbit:
                    assert m % 2
                    assert m == 1 or 2*orbit.index(b) == m+1
                if m == n:
                    full += 1
                    assert len({raw(bench, routes, x) for x in xs}) == n
    print(witnesses, "positive witnesses tested against the entire domain")
    print("Small transport laws", local, "reference pairs,", full, "spanning,", even, "even partial")


def exhaustive_gate():
    count = 0
    for n in (1, 3, 5, 7):
        bench = ring(n)
        xs = range(n)
        drive = bench.start(spare(n), 0).drive if n > 1 else (0, 0)
        # Realize arbitrary singleton lamps with one ordered output row per point.
        def profile(bits):
            table = [tuple((i == j and bits[j], False) for j in xs) for i in xs]
            return table.__getitem__
        views = [profile(mask) for mask in product((False, True), repeat=n)]
        for old, new in product(views, repeat=2):
            assert approval(bench, drive, old, new, range(n-1)) is None
            decided = approval(bench, drive, old, new, range(2*n))
            assert decided == reference(old, new, xs)
            count += 1
    print(count, "pairs of masks with independent decisions and budget checks")


def decoder(bench, cover, old, new):
    """Synthesize from reverse contacts only. Reserve the silent report."""
    before, after = retained(bench, old), retained(bench, new)
    off = ((False, False),)
    table = {off * len(new): off * len(old)}
    for route in old + new:
        for site in cover:
            for z in probes(bench, route, site):
                previous = before(z)
                if table.setdefault(after(z), previous) != previous:
                    return None
    return table


def overlapping():
    count = rejected = coverage_only = 0
    for n in (1, 3, 5, 7):
        bench = ring(n)
        seed = spare(n) if n > 1 else Device(*([(0, 0)] * 3))
        fixed = prepare(bench, seed, stock(seed, n), True)
        panels = [[s for s, keep in zip(fixed, mask) if keep]
                  for mask in product((False, True), repeat=len(fixed))]
        for mask in product((False, True), repeat=n):
            bench.lamp = mask.__getitem__
            cover = [i for i in range(n) if mask[i]]
            values = [[retained(bench, p)(x) for x in range(n)]
                      + [((False, False),) * len(p)] for p in panels]
            for (p, u), (q, v) in product(zip(panels, values), repeat=2):
                count += 1
                d = decoder(bench, cover, p, q)
                expected = reference(u.__getitem__, v.__getitem__, range(n+1))
                assert (d is not None) == expected
                if d is not None:
                    assert [d[key] for key in v] == u
                else:
                    rejected += 1
                    coverage_only += all(not any(map(any, a)) or any(map(any, b))
                                         for a, b in zip(u, v, strict=True))
        if n == 5:
            bench.lamp = (0, 1).__contains__
            short = fixed[::2]
            for p in (fixed, short):
                assert all(any(map(any, retained(bench, p)(x))) for x in range(n))
            assert retained(bench, fixed)(0) != retained(bench, fixed)(1)
            assert retained(bench, short)(0) == retained(bench, short)(1)
            assert decoder(bench, [0, 1], fixed, short) is None
            assert decoder(bench, range(n), fixed, short) is None
            back = decoder(bench, [0, 1], short, fixed)
            assert raw(bench, short, 0) == raw(bench, short, 3)
            assert raw(bench, fixed, 0) != raw(bench, fixed, 3)
            assert all(back[raw(bench, fixed, x)] == raw(bench, short, x) for x in range(n))
    print(count, "decoder comparisons,", rejected, "rejected,",
          coverage_only, "would be missed by coverage alone")


def two_worlds():
    n = 7
    small = ring(n)
    big = Bench(lambda i, z: ((2*i[0]-z[0]) % n, (2*i[1]-z[1]) % 3),
                lambda z: z == (0, 0), (0, 0), (1, 0))

    def lift(s):
        return Device(*(tuple((x, 0) for x in pair) for pair in s))

    start = spare(n)
    fixed = prepare(small, start, stock(start, n), True)
    expanded = prepare(big, lift(start), stock(lift(start), n), True)
    assert expanded == list(map(lift, fixed))
    # All ordered changes between subsets, including simultaneous edits.
    panels = [[s for s, keep in zip(fixed, mask) if keep]
              for mask in product((False, True), repeat=len(fixed))]
    safe = stable = 0
    for p, q in product(panels, repeat=2):
        sub = [s for s in p if s not in q]
        robust = protected(small, sub, retained(small, q))
        local = reference(retained(small, p), retained(small, q), range(n))
        global_test = reference(retained(big, list(map(lift, p))),
                                retained(big, list(map(lift, q))), product(range(n), range(3)))
        assert robust == global_test
        assert not robust or local
        safe += local
        stable += robust
    print(len(panels)**2, "ordered edits,", safe, "safe locally,", stable, "safe under extension")
    assert protected(small, fixed, retained(small, fixed))
    permitted = []
    for k in range(len(fixed)):
        new = fixed[:k] + fixed[k+1:]
        new_big = expanded[:k] + expanded[k+1:]
        old, fresh = retained(small, fixed), retained(small, new)
        before, after = retained(big, expanded), retained(big, new_big)
        for x in range(n):
            assert old(x) == before((x, 0)) and fresh(x) == after((x, 0))
        for fuel in (0, n-1, n, 2*n+1):
            answer = approval(small, fixed[0].drive, old, fresh, range(fuel))
            assert answer == approval(big, expanded[0].drive, before, after, range(fuel))
        assert answer == reference(old, fresh, range(n))
        assert not protected(small, [fixed[k]], fresh)
        assert not reference(before, after, product(range(n), range(3)))
        if answer:
            permitted.append(k)
    assert permitted == [0, 3]
    # A real pair of stimuli, not a value injected behind a sensor.
    assert raw(big, expanded, (1, 0)) != raw(big, expanded, (1, 1))
    assert raw(big, expanded[:-1], (1, 0)) == raw(big, expanded[:-1], (1, 1))
    print("Indistinguishable comparisons on 7 and 21 sites, safe deletions", permitted, "and []")


def short_cycle():
    b = ring(9, 3)
    d = Device((0, 3), (0, 0), (0, 3))
    other = d._replace(head=(0, 1))
    old, new = retained(b, [d, other]), retained(b, [d])
    assert approval(b, d.drive, old, new, range(3))
    assert new(1) == new(7) and old(1) != old(7)
    assert not reference(old, new, range(9))


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("checks require assertions")
    odd_devices()
    all_small()
    exhaustive_gate()
    short_cycle()
    two_worlds()
    overlapping()
