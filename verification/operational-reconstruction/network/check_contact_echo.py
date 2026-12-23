"""Replay acquired probes without state comparisons in the controller.

The examiner separately sees the full transition table. It checks the
settled partition, tests fresh recordings, and counts real splitting
events after the static input map has identified two different actions.
"""
import argparse
from itertools import chain, combinations, permutations, product
from pathlib import Path
import subprocess

from check_moving_record import Bench
from check_orbit_support import catalogue
from check_retention_limit import swap_via_contacts


class Archive:
    """The caller supplies a marker, available contacts and fresh carriers."""

    def __init__(self, b, signals, spare):
        self.b = b
        self.spare = spare
        self.events = [self.record(x) for x in signals]
        self.pool = self.events + [self.undo(p) for p in self.events]
        self.paths = [()]
        self.questions = []
        self.born = []

    def record(self, x):
        return self.b.imprint(self.spare, x)

    def undo(self, p):
        return swap_via_contacts(self.b, p, self.spare)

    def point(self, word):
        z = self.b.anchor
        for p in reversed(word):
            z = self.b.pass_through(p, z)
        return z

    def echo(self, ref, word):
        z = self.point(word)
        for p in ref:
            z = self.b.pass_through(self.undo(p), z)
        return self.b.lamp(z)

    def answer(self, item, p):
        word, ref = item
        return self.echo((ref,) + word, (p,) + word)

    def read(self, p):
        return (self.b.lamp(self.point((p,))), *(self.answer(t, p) for t in self.questions))

    def known(self, word):
        return any(self.echo(old, word) for old in self.paths)

    def contained(self, p):
        return all(self.known((r,) + w) for w in self.paths for r in (p, self.undo(p)))

    def tick(self):
        codes = [self.read(p) for p in self.events]
        for word in self.paths:
            for i, p in enumerate(self.events):
                item = word, p
                for j, q in enumerate(self.events):
                    if codes[i] == codes[j] and not self.answer(item, q):
                        self.questions.insert(0, item)
                        self.born.append((i, j, len(word)))
                        return True
        before = self.paths[:]
        for w in before:
            for p in self.pool:
                v = (p,) + w
                if not self.known(v):
                    self.paths.insert(0, v)
        return len(self.paths) > len(before)


def orbit(table, a, events):
    """Independent forward closure. Finite permutations have finite order."""
    visited = {a}
    todo = [a]
    while todo:
        z = todo.pop()
        for x in events:
            v = table[x][table[a][z]]
            if v not in visited:
                visited.add(v)
                todo.append(v)
    return visited


class Replay:
    """Feed the Lean controller the same cases, without expected answers."""

    def __init__(self):
        self.inputs = []
        self.expected = []

    def output(self, learner, n):
        def bits(x):
            signal = learner.read(learner.record(x))
            # The two coincident ports in the Lean base see one bit.
            return ''.join(str(int(u)) for u in (signal[0], *signal))
        return str(len(learner.paths)) + ':' + ','.join(map(bits, range(n)))

    def add(self, table, a, events, history, learner):
        n = len(table)
        fields = chain([n, a], *table, events)
        self.inputs.append(' '.join(map(str, fields)))
        gates = ''.join(str(int(learner.contained(learner.record(x)))) for x in range(n))
        self.expected.append(' '.join([*history, gates]))

    def verify(self):
        program = Path(__file__).resolve().parent / 'checks' / 'ContactEcho.lean'
        answers = subprocess.run(['lean', '-DwarningAsError=true', '--run', str(program)],
                                 check=True, input='\n'.join(self.inputs)+'\n',
                                 text=True, stdout=subprocess.PIPE).stdout.splitlines()
        for i, (expect, actual) in enumerate(zip(self.expected, answers, strict=True)):
            if expect != actual:
                raise AssertionError((self.inputs[i], expect, actual))
        print(len(answers), 'Lean replays matched at every round and every aperture test')


def trial(table, a, events, replay):
    b = Bench(lambda x, y: table[x][y], lambda z: z == a, a, a)
    learner = Archive(b, events, (len(table)-1, 0))
    seen = orbit(table, a, events)
    examiner = [tuple(table[x][table[a][z]] for z in seen) for x in events]
    probes = [table[x][table[a][a]] for x in events]
    prefix = [learner.read(p) for p in learner.events]
    history = []
    for _ in range(len(seen) + len(events)**2):
        if replay is not None:
            history.append(replay.output(learner, len(table)))
        previous = len(learner.questions)
        if not learner.tick():
            break
        after = [learner.read(p) for p in learner.events]
        if len(learner.questions) > previous:
            assert len(set(after)) > len(set(prefix))
            assert all(left == right[:1] + right[2:] for left, right in zip(prefix, after, strict=True))
        else:
            assert after == prefix
        prefix = after
    else:
        raise AssertionError('failed to settle')
    assert len(learner.paths) == len(seen)
    assert {learner.point(w) for w in learner.paths} == seen
    if replay is not None:
        replay.add(table, a, events, history, learner)
    strong = 0
    for i, j in combinations(range(len(events)), 2):
        assert (prefix[i] == prefix[j]) == (examiner[i] == examiner[j])
        strong += probes[i] == probes[j] and prefix[i] != prefix[j]
    if len(set(probes)) == 1:
        assert not strong
    for i, x in enumerate(events):
        fresh = b.imprint((a, a), x)
        for _ in range(i + 1):
            fresh = b.contact(fresh, fresh[1])
        assert learner.read(fresh) == prefix[i]
    return learner, strong


def small(replay, sizes):
    count = gains = hidden = pairs = tested = opened = laws = 0
    for n in sizes:
        for table in catalogue(n):
            if not all(r[r[z]] == z for r in table for z in range(n)):
                continue
            laws += 1
            for a in range(n):
                for k in range(1, n+1):
                    for events in combinations(range(n), k):
                        learner, strong = trial(table, a, events, replay)
                        count += 1
                        gains += bool(learner.questions)
                        hidden += bool(strong)
                        pairs += strong
                        before = orbit(table, a, events)
                        for x in set(range(n)).difference(events):
                            changed = orbit(table, a, (*events, x)) != before
                            assert learner.contained(learner.record(x)) != changed
                            tested += 1
                            opened += changed
    print(laws, 'laws,', count, 'archives,', gains, 'acquired new questions,',
          hidden, 'split identical probes,', pairs, 'such pairs')
    print(tested, 'held-out events,', opened, 'expanded the accessible orbit')


def contrast(replay):
    # Site 3 is the inert site. The same table and the same events
    # are used at both anchors. No success label enters the archive.
    table = [[(2*i-j) % 3 if i < 3 and j < 3 else j for j in range(4)] for i in range(4)]
    assert len(set(map(tuple, table))) == 4
    blocked, _ = trial(table, 0, [0, 3], replay)
    assert not blocked.questions and len(blocked.paths) == 1
    assert not blocked.contained(blocked.record(1))
    active, pairs = trial(table, 0, [0, 3, 1], replay)
    assert active.born == [(0, 1, 1)] and pairs == 1
    blind, _ = trial(table, 3, [0, 3, 1], replay)
    assert not blind.questions and len(blind.paths) == 1
    print('Same contacts, preparations', [len(s.paths) for s in (blocked, active, blind)],
          'new questions', [len(s.questions) for s in (blocked, active, blind)])


def simultaneous(replay):
    """The action on four points and conjugation on all their involutions."""
    points = range(4)
    actions = [p for p in permutations(points) if all(p[p[i]] == i for i in points)]
    index = {p: len(points)+i for i, p in enumerate(actions)}
    table = [list(range(len(points)+len(actions))) for _ in points]
    for p in actions:
        table.append(list(p) + [index[tuple(p[q[p[i]]] for i in points)] for q in actions])
    # Identity, (23), (01), (01)(23), (02). The last trace prepares
    # point 2, where one comparison splits two previous classes at once.
    events = [0] + [index[p] for p in ((0, 1, 3, 2), (1, 0, 2, 3),
                                       (1, 0, 3, 2), (2, 1, 0, 3))]
    learned, _ = trial(table, 0, events, replay)
    codes = [learned.read(p) for p in learned.events]
    assert len(learned.questions) == 2
    assert len({c[:1]+c[2:] for c in codes}) == 3 and len(set(codes)) == 5


def corridor(n, replay):
    """A family with arbitrarily delayed splits. The fixed carrier consists
    of points and all transpositions. Each transposition acts on points
    and relabels other transpositions, each point acts by identity."""
    edges = list(combinations(range(n), 2))
    ids = {pair: n+i for i, pair in enumerate(edges)}
    sites = n+len(edges)
    table = [list(range(sites)) for _ in range(n)]
    for i, j in edges:
        r = list(range(n))
        r[i], r[j] = j, i
        table.append(r + [ids[tuple(sorted((r[x], r[y])))] for x, y in edges])
    for s, t, z in product(range(sites), repeat=3):
        assert table[s][table[t][z]] == table[table[s][t]][table[s][z]]
    events = [0] + [ids[(i, i+1)] for i in range(n-1)]
    learned, _ = trial(table, 0, events, replay)
    if n == 3:
        # Two disjoint splits, one at each preparation depth.
        joint = [0, ids[(1, 2)], ids[(0, 2)], ids[(0, 1)]]
        double, _ = trial(table, 0, joint, replay)
        assert [d for _, _, d in double.born] == [0, 1]
        assert len({double.read(p) for p in double.events}) == 4
    p, q = learned.events[0], learned.events[-1]
    different = [len(word) for word in learned.paths if not learned.answer((word, p), q)]
    assert min(different) == n-2
    assert max(d for _, _, d in learned.born) == n-2
    return min(different)


if __name__ == '__main__':
    if not __debug__:
        raise RuntimeError('checks require assertions')
    parser = argparse.ArgumentParser()
    parser.add_argument('--check-lean', action='store_true')
    parser.add_argument('--size', type=int, help='isolate one carrier size for exhaustive testing')
    args = parser.parse_args()
    replay = Replay() if args.check_lean else None
    if args.size is None:
        contrast(replay)
        simultaneous(replay)
        small(replay, range(1, 5))
        depths = [corridor(n, replay) for n in range(3, 13)]
        print('First separating depth for the terminal pair:', depths)
    elif args.size < 1:
        parser.error('a reference requires a nonempty carrier')
    else:
        small(replay, [args.size])
    if replay is not None:
        replay.verify()
