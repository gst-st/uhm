"""Reconstruct all feasible readings of finite local records.

Input is one sequence of unique, already matched occurrence names per
recorder, in its own convention. Evidence, if present, is the pair of
exact masses at its two ports. A tied pair supplies no orientation.
No duration, simultaneous tick or reference orientation is supplied.
"""
from collections import defaultdict, deque
from collections.abc import Hashable, Iterable, Iterator, Sequence
from dataclasses import dataclass
from itertools import combinations, product


@dataclass(frozen=True)
class Reading:
    reverse: tuple[bool, ...]
    depth: dict[Hashable, int]


def _transport(records):
    """One witness per unordered pair suffices as a comparison hub."""
    hub = {}
    graph = [[] for _ in records]
    for i, row in enumerate(records):
        if len(set(row)) != len(row):
            raise ValueError('repeated label within one log: supply distinct occurrence names')
        for x, y in combinations(row, 2):
            pair = frozenset((x, y))
            if pair not in hub:
                hub[pair] = (i, x)
                continue
            j, first = hub[pair]
            graph[j].append((i, first != x))
            graph[i].append((j, first != x))

    labels = [None] * len(records)
    groups = []
    for i in range(len(records)):
        if labels[i] is not None:
            continue
        group = []
        queue = deque([i])
        labels[i] = False
        while queue:
            u = queue.popleft()
            group.append(u)
            for v, sign in graph[u]:
                want = labels[u] ^ sign
                if labels[v] is None:
                    labels[v] = want
                    queue.append(v)
                elif labels[v] != want:
                    return None
        groups.append(group)
    return labels, groups


def _depth(records, reverse):
    """Longest causal path, using only consecutive edges of each total log."""
    out = {x: set() for row in records for x in row}
    pending = dict.fromkeys(out, 0)
    for row, rev in zip(records, reverse, strict=True):
        for x, y in zip(row, row[1:]):
            if rev:
                x, y = y, x
            if y not in out[x]:
                out[x].add(y)
                pending[y] += 1
    ready = deque(x for x in out if not pending[x])
    depth = dict.fromkeys(out, 0)
    visited = 0
    while ready:
        x = ready.popleft()
        visited += 1
        for y in out[x]:
            depth[y] = max(depth[y], depth[x] + 1)
            pending[y] -= 1
            if not pending[y]:
                ready.append(y)
    return depth if visited == len(out) else None


def readings(logs: Iterable[Sequence[Hashable]],
             ports: Sequence[tuple[int, int]] | None = None) -> Iterator[Reading]:
    """Yield all compatible chart choices and least ranks. No majority rule."""
    records = tuple(tuple(row) for row in logs)
    if ports is None:
        ports = [(0, 0)] * len(records)
    if len(ports) != len(records) or any(
            len(pair) != 2 or any(type(x) is not int or x < 0 for x in pair) for pair in ports):
        raise ValueError('expected two nonnegative integer masses per source')
    transport = _transport(records)
    if transport is None:
        return
    base, groups = transport
    options = []
    for group in groups:
        required = {base[i] ^ (ports[i][1] > ports[i][0])
                    for i in group if ports[i][0] != ports[i][1]}
        if len(required) > 1:
            return
        options.append(tuple(required) or (False, True))

    # Different components may meet at a single event. Retest the
    # event order after every component choice, never assume independence.
    for shifts in product(*options):
        rev = base.copy()
        for group, shift in zip(groups, shifts, strict=True):
            for i in group:
                rev[i] ^= shift
        depths = _depth(records, rev)
        if depths is not None:
            yield Reading(tuple(rev), depths)
