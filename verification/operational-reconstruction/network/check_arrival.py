"""Compare closed-trip predictions with independent event and memory simulations."""
from functools import lru_cache
from itertools import combinations, permutations, product

SITES = range(3)
LINKS = tuple(permutations(SITES, 2))


def arrivals(links, start):
    """Unit tick propagation through positive integer delay lines."""
    first = {}
    pending = {0: {start}}
    tick = 0
    while len(first) < len(SITES):
        if not pending:
            raise ValueError("unreachable station")
        for here in pending.pop(tick, ()):
            if here not in first:
                first[here] = tick
                for dest in SITES:
                    if here != dest:
                        pending.setdefault(tick + links[here, dest], set()).add(dest)
        tick += 1
    return tuple(first[i] for i in SITES)


@lru_cache(maxsize=None)
def packets(row, error):
    """Observed stamps modulo unknown launch. Enumerate every raw error tuple."""
    result = set()
    for noise in product(range(-error, error+1), repeat=len(row)):
        raw = tuple(a + b for a, b in zip(row, noise))
        result.add(tuple(t - raw[0] for t in raw))
    return result


def waiting(relation, start):
    seen, todo = set(), [start]
    while todo:
        state = todo.pop()
        if state not in seen:
            seen.add(state)
            todo.extend(j for j in range(2) if relation[2*state+j])
    return seen


def can_remember(relation):
    """Exhaust both encoders and all two-input readers, including constant ones."""
    for write in product(range(2), repeat=2):
        for read in product(range(2), repeat=4):
            if all(read[2*state+flip] == (origin ^ flip) for origin in range(2)
                   for state in waiting(relation, write[origin]) for flip in range(2)):
                return True
    return False


def audit():
    masks = [b for k in (1, 2, 3) for b in combinations(SITES, k)]
    trials = circuits = boundary = 0
    for weights in product(range(1, 5), repeat=len(LINKS)):
        links = dict(zip(LINKS, weights))
        d = [arrivals(links, site) for site in SITES]
        # Unrelated launch and receiver origins. The same column offsets
        # must apply to both candidate sources.
        t = [[d[x][b] + 11*x - 7*b for b in SITES] for x in SITES]
        for x, y, z in permutations(SITES):
            turn = d[x][y] + d[y][z] + d[z][x]
            back = d[x][z] + d[z][x]
            assert turn >= back
            assert turn-back == t[x][y] + t[y][z] - t[x][z] - t[y][y]
            for e in range(3):
                a, b = (packets((t[i][y], t[i][z]), e) for i in (x, y))
                assert a.isdisjoint(b) == (turn > back + 4*e)
                circuits += 1
                boundary += turn == back + 4*e
        for x, y in combinations(SITES, 2):
            for receivers in masks:
                diff = [t[x][i]-t[y][i] for i in receivers]
                width = max(diff)-min(diff)
                trip = d[x][y]+d[y][x]
                cover = sum(min(d[v][i]+d[i][v] for i in receivers) for v in (x, y))
                assert trip-cover <= width <= trip
                for e in range(3):
                    a, b = (packets(tuple(t[v][i] for i in receivers), e) for v in (x, y))
                    assert a.isdisjoint(b) == (e < (width+3)//4)
                    trials += 1
    for edges in product(range(2), repeat=4):
        assert can_remember(edges) == waiting(edges, 0).isdisjoint(waiting(edges, 1))
    print(f"{trials} sensor cases, {circuits} circuit forecasts including {boundary} "
          "touching bounds, 16 hidden transition relations")


def blind_trial(clockwise, reverse, receivers, erase):
    """Predict A without an A packet. Calibrate on B and two closed trips."""
    links = {(i, j): clockwise if (i+1) % 3 == j else reverse for i, j in LINKS}
    d = [arrivals(links, site) for site in SITES]
    b, c = receivers
    # Watch B and either C or A. With c=A the direct A-to-A return is idle.
    loop = d[0][c] + d[c][0]
    circuit = d[0][1] + d[1][c] + d[c][0]
    shift = (9, -5)
    baseline = d[1][b] + shift[0] - d[1][c] - shift[1]
    reference = (baseline + circuit - loop, baseline)

    def write(raw):
        signal = raw[0]-raw[1]
        return min(range(2), key=lambda x: abs(signal-reference[x]))

    hits = total = 0
    for x, i, j, flip in product(range(2), range(-1, 2), range(-1, 2), range(2)):
        start = 100 + 3*i + j
        state = write((start+d[x][b]+shift[0]+i, start+d[x][c]+shift[1]+j))
        after = 0 if erase else state
        answer = after ^ flip
        hits += answer == (x ^ flip)
        total += 1
    return hits, total


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("checks require assertions")
    audit()
    for legs in ((6, 6), (4, 8)):
        for ports in ((1, 2), (1, 0)):
            for wipe in (False, True):
                hits, total = blind_trial(*legs, ports, wipe)
                allowed = not wipe and (legs[0] == legs[1] or ports == (1, 0))
                assert hits == (total if allowed else total//2)
                print(legs, ports, "erase" if wipe else "hold", hits, "/", total)
