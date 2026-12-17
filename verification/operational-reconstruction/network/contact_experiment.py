"""Independent finite check of ActicaWireCube using permutations of four vertices."""
from collections import Counter, deque
from itertools import product

VERTICES = tuple(range(4))
SQUARE = tuple(tuple((shift + sign * v) % 4 for v in VERTICES)
               for sign, shift in product((1, -1), VERTICES))
SIGNATURES = tuple(range(1, 8))


def distances():
    """Breadth-first closure under pulses, retaining the shortest length per support."""
    start = (VERTICES,) * len(SIGNATURES)
    seen = {start}
    queue = deque([(start, 0)])
    first = {}
    while queue:
        field, depth = queue.popleft()
        support = sum(1 << i for i, perm in enumerate(field) if perm != VERTICES)
        first.setdefault(support, depth)
        for contact, pulse in product((1, 2, 4), SQUARE):
            after = tuple(tuple(perm[j] for j in pulse) if contact & label else perm
                          for perm, label in zip(field, SIGNATURES, strict=True))
            if after not in seen:
                seen.add(after)
                queue.append((after, depth + 1))
    return len(seen), first


def main():
    size, first = distances()
    full = (1 << len(SIGNATURES)) - 1
    # A pulse acts pointwise. Removing sites commutes with every word,
    # so projecting the full closure is exact for each subnetwork.
    costs = Counter()
    for network in range(1, full + 1):
        for i in range(len(SIGNATURES)):
            target = 1 << i
            if not network & target:
                continue
            shortest = min((d for support, d in first.items() if support & network == target),
                           default=None)
            if (shortest is None) != (network == full):
                raise AssertionError((network, target, shortest))
            costs[shortest] += 1
    for i, j in product(range(len(SIGNATURES)), repeat=2):
        pair = (1 << i) ^ (1 << j)
        if pair not in first:
            raise AssertionError(('missing pair', i, j))
    print(f'{size} fields, {len(first)} supports, {costs.total()} network/target tests')
    print(f'{costs[None]} impossible, shortest lengths for the others: '
          f'{sorted((k, n) for k, n in costs.items() if k is not None)}')


if __name__ == '__main__':
    main()
