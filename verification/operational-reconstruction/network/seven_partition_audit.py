"""Independent finite premise check for SevenRefinement and SevenIncidence.

This Python check is separate from Verum. It computes the least fixed
point on equality partitions of the zero label and 21 undirected edges.
Every step appends one binary question. Prefixes need not separate the
vertices. No bound on the number of questions or dimension is an input.
"""
from collections import Counter
from hashlib import sha256
from itertools import combinations


VERTICES = frozenset(range(7))
EDGES = ((0, 0), *combinations(range(7), 2))
START = ((1 << len(EDGES)) - 1,)


def require(condition, witness):
    if not condition:
        raise ValueError(f'seven-profile audit failed: {witness}')


def column_bits(column):
    return tuple((column >> i) & 1 for i in range(7))


def edge_colours(panel):
    """One bit mask for every equality class, indexed by the actual XOR."""
    blocks = {}
    for k, (i, j) in enumerate(EDGES):
        d = panel[i] ^ panel[j]
        blocks[d] = blocks.get(d, 0) | (1 << k)
    return blocks


def cuts():
    # Derive the two parts by scanning every question and its complement.
    masks = {c: edge_colours(column_bits(c)).get(1, 0) for c in range(128)}
    require(all(masks[c] == masks[c ^ 127] for c in masks), 'complement')
    require(len(set(masks.values())) == 64, 'cut count')
    return {mask: column_bits(c) for c, mask in masks.items() if c % 2 == 0}


def split(state, mask):
    return tuple(sorted(piece for block in state
                        for piece in (block & mask, block & ~mask) if piece))


def incidence(panel, blocks):
    """Check each premise of the incidence reduction on the realised panel."""
    quadruples = [frozenset((a, b, c, d)) for a, b, c, d in combinations(range(7), 4)
                  if panel[a] ^ panel[b] ^ panel[c] ^ panel[d] == 0]
    lines = {VERTICES - q for q in quadruples}
    for line, other in combinations(lines, 2):
        centre = line & other
        require(len(centre) <= 1, (panel, line, other))
        if centre:
            require(VERTICES - (line ^ other) in lines, ('missing third', panel, centre))
    degree = {i: sum(i in line for line in lines) for i in VERTICES}
    require(set(degree.values()) <= {0, 1, 3}, degree)
    centres = {i for i in degree if degree[i] == 3}
    singles = {i for i in degree if degree[i] == 1}
    u, t = len(singles), len(centres)
    require(u + 3*t == 3*len(lines), (panel, degree))
    require(not t or u+t == 7, (panel, degree))
    require(not u or t <= 2, (panel, degree))

    # Independently construct both directions of the centre-colour bijection.
    pencils = {}
    for i in centres:
        pairs = [line - {i} for line in lines if i in line]
        colours = {panel[x] ^ panel[y] for x, y in pairs}
        require(len(colours) == 1, (panel, pairs))
        pencils[i] = next(iter(colours))
    omissions = {}
    collisions = 0
    for colour, mask in blocks.items():
        edges = [e for k, e in enumerate(EDGES) if mask >> k & 1]
        k = len(edges)
        collisions += k * (k - 1) // 2
        require(1 <= k <= 3, (panel, edges))
        for e, f in combinations(edges, 2):
            require(frozenset(e + f) in quadruples, (panel, e, f))
        if k == 3:
            omitted = VERTICES.difference(*edges)
            require(len(omitted) == 1, (panel, edges))
            omissions[colour] = next(iter(omitted))
    require(len(omissions) == t and {i: c for c, i in omissions.items()} == pencils,
            (panel, pencils, omissions))

    # Check actual single-exclusion translations, not only multiplicities.
    settings = {}
    for d in blocks:
        if d:
            excluded = [i for i, x in enumerate(panel) if x ^ d not in panel]
            if len(excluded) == 1:
                settings[d] = excluded[0]
    require(settings == omissions, (panel, settings, omissions))
    require(collisions == 3*len(lines), (panel, collisions))
    require(len(EDGES)+t == len(blocks)+collisions, (panel, blocks))
    require(len(blocks)+u+2*t == len(EDGES), (panel, u, t))
    return len(blocks), len(settings)


def check_seven_partitions():
    columns = cuts()
    require(len(columns) == 64, 'normalised cuts')
    queue = [START]
    witnesses = {START: (0,) * 7}
    census = Counter()
    graph = sha256()
    transitions = 0
    # Each queued state has a concrete generating panel. Split on its
    # masks, then independently append the bit to the actual seven words
    # and reconstruct all 22 colours. The next split depends only on
    # equality and the cut, even if the full linear kernels differ.
    for state in queue:
        panel = witnesses[state]
        blocks = edge_colours(panel)
        require(state == tuple(sorted(blocks.values())), ('witness', state))
        require((1 in state) == (len(set(panel)) == 7), ('separation', panel))
        if 1 in state:
            census[incidence(panel, blocks)] += 1
        for mask, bits in columns.items():
            target = split(state, mask)
            child = tuple(2*x + b for x, b in zip(panel, bits))
            actual = tuple(sorted(edge_colours(child).values()))
            require(actual == target, (state, mask, actual, target))
            graph.update(f'{state}/{mask}/{target}\n'.encode('ascii'))
            transitions += 1
            if target not in witnesses:
                witnesses[target] = child
                queue.append(target)
    require(transitions == len(queue)*len(columns), 'non-total refinement')
    require(set(census) == {(8, 7), (14, 1), (16, 0), (19, 0), (22, 0)}, census)
    return dict(cuts=len(columns), states=len(queue), transitions=transitions,
                separated=sum(census.values()), graph_sha256=graph.hexdigest(),
                partitions=[dict(changes=d, settings=t, count=n)
                            for (d, t), n in sorted(census.items())])


if __name__ == '__main__':
    print(check_seven_partitions())
