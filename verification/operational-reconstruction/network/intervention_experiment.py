"""Independent finite check of the two-intervention protocol.

Enumerate all seven-profile panels in four bits. Find actual permutation
tables by testing equality partitions alone. Only then use the predicted
transition formula for the settings withheld from each calibration pair.
No random sample, choice of preferred origin or input-order fit.
"""
from collections import Counter
from functools import cache
from itertools import combinations, permutations, product


def require(condition, evidence):
    if not condition:
        raise AssertionError(evidence)


@cache
def tables(domain):
    """On distinct profiles the local test forces injectivity, hence a
    permutation on a finite domain. Search without a translation ansatz.
    """
    columns = tuple(1 << i for i in range(max(domain).bit_length()))

    def extend(outputs):
        i = len(outputs)
        if i == len(domain):
            if outputs != domain:
                yield outputs
            return
        for y in domain:
            if y in outputs:
                continue
            if all(((domain[i] & bit) == (domain[j] & bit)) ==
                   ((y & bit) == (w & bit))
                   for j, w in enumerate(outputs) for bit in columns):
                yield from extend((*outputs, y))

    return tuple(extend(()))


def calibrate(first, second):
    """Input is exactly two measured tables, including their omissions."""
    missing = []
    for excluded, table in (first, second):
        words = {excluded ^ x ^ y for x, y in table}
        require(len(words) == 1, (excluded, table))
        missing.append(words.pop())
    require(first[0] != second[0] and missing[0] == missing[1], (first, second))
    return missing[0]


def inspect(panel):
    reports = {x ^ y for x in panel for y in panel}
    rows = {}
    for excluded in panel:
        domain = tuple(x for x in panel if x != excluded)
        for replies in tables(domain):
            require(excluded not in rows, (panel, excluded))
            rows[excluded] = tuple(zip(domain, replies))
    require(len(reports) == 8 or len(reports) >= 14, (panel, reports))
    require(len(rows) in (0, 1, 7), (panel, rows))
    require((len(reports) == 8) == (len(rows) == 7), (panel, rows))
    trials = 0
    for a, b in combinations(rows, 2):
        m = calibrate((a, rows[a]), (b, rows[b]))
        require(m not in panel, (panel, m))
        for c in panel:
            if c in (a, b):
                continue
            for x, y in rows[c]:
                require(x ^ c ^ m == y, (panel, a, b, c, x, y))
                trials += 1
    return (len(reports), len(rows)), trials


def all_widths():
    """Close the partition of 21 pairs and one null report under all cuts.

    Complementing a question has no effect, so its answer on site 0 can
    be fixed to zero. Bit 0 of a block denotes the null report. A column
    splits a block according to whether it separates each pair.
    """
    pairs = list(combinations(range(7), 2))
    cuts = []
    for column in range(1, 1 << 6):
        answers = (False, *(bool(column & (1 << i)) for i in range(6)))
        cuts.append(sum(1 << i for i, (x, y) in enumerate(pairs, 1)
                        if answers[x] != answers[y]))
    start = ((1 << (1 + len(pairs))) - 1,)
    seen = {start}
    pending = [start]
    terminals = {}
    while pending:
        partition = pending.pop()
        if 1 in partition:
            # A block of three equal nonzero changes covers six distinct
            # endpoints. Their translation is a setting with one exclusion.
            active = sum(block.bit_count() == 3 for block in partition)
            terminals[partition] = len(partition), active
        for cut in cuts:
            refined = tuple(sorted(piece for block in partition
                                   for piece in (block & cut, block & ~cut) if piece))
            if refined not in seen:
                seen.add(refined)
                pending.append(refined)
    return terminals


def labelled_orbits():
    """Build the same collection independently by relabelling witnesses.

    A repeated change involves four different endpoints forming an affine
    plane. Beyond the plane, occupancy is 3, 2+1, or 1+1+1. In the last
    case the three cosets may sum to zero or be independent. With no
    repetition, every pair is alone regardless of affine dimension.
    """
    witnesses = (
        (0, 1, 2, 3, 4, 5, 6),
        (0, 1, 2, 3, 4, 5, 8),
        (0, 1, 2, 3, 4, 8, 12),
        (0, 1, 2, 3, 4, 8, 16),
        (0, 1, 2, 4, 8, 16, 32),
    )
    found = {}
    for witness in witnesses:
        key, _ = inspect(witness)
        require(key not in found.values(), witness)
        for panel in permutations(witness):
            blocks = {0: 1}
            for i, (x, y) in enumerate(combinations(panel, 2), 1):
                d = x ^ y
                blocks[d] = blocks.get(d, 0) | (1 << i)
            part = tuple(sorted(blocks.values()))
            require(found.setdefault(part, key) == key, part)
    return found


def appended_readings():
    """Test actual total completions, including every reply assignment
    for up to three different exclusions. Larger selections refine a
    noncollinear triple, whose pairs already have distinct changes.
    """
    panel = tuple(range(1, 8))
    pairs = list(combinations(panel, 2))
    rows = {}
    for omitted in panel:
        domain = tuple(x for x in panel if x != omitted)
        answers, = tables(domain)
        rows[omitted] = dict(zip(domain, answers))
    collisions = [(e, h) for e, h in combinations(pairs, 2)
                  if e[0] ^ e[1] == h[0] ^ h[1]]
    counts = Counter()
    for length in range(4):
        for marks in combinations(panel, length):
            predicted = {(e, h) for e, h in collisions if set(marks).isdisjoint(e + h)}
            for replies in product(panel, repeat=length):
                records = {x: (x, *(rows[a].get(x, r) for a, r in zip(marks, replies)))
                           for x in panel}
                changes = {edge: tuple(u ^ v for u, v in zip(records[edge[0]], records[edge[1]]))
                           for edge in pairs}
                actual = {(e, h) for e, h in combinations(pairs, 2) if changes[e] == changes[h]}
                require(actual == predicted, (marks, replies, predicted ^ actual))
                counts[length, len(set(changes.values())) + 1] += 1
    require(sum(counts.values()) == 1 + 7*7 + 21*7**2 + 35*7**3, counts)
    require(set(counts) == {(0, 8), (1, 14), (2, 19), (3, 19), (3, 22)}, counts)
    return counts


def main():
    counts = Counter()
    predictions = 0
    for panel in combinations(range(16), 7):
        key, trials = inspect(panel)
        counts[key] += 1
        predictions += trials
    for (changes, rows), count in sorted(counts.items()):
        print(f'{changes} changes, {rows} active settings: {count} panels')
    print(f'{sum(counts.values())} panels, {predictions} held-out transition comparisons')
    terminals = all_widths()
    orbits = labelled_orbits()
    require(orbits == terminals, orbits.items() ^ terminals.items())
    partitions = Counter(terminals.values())
    require(set(counts) <= set(partitions), (counts, partitions))
    for (changes, rows), count in sorted(partitions.items()):
        print(f'{changes} changes, {rows} active settings: {count} labelled partitions')
    print(f'{sum(partitions.values())} distinct separating partitions across all widths')
    for (tested, changes), count in sorted(appended_readings().items()):
        print(f'{tested} exclusions, {changes} changes: {count} total completions')


if __name__ == '__main__':
    main()
