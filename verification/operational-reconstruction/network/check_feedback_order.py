"""Independent finite test for checks/OrderCensus.lean, reading stdin.

Intersect all admissible partitions instead of generating a congruence.
Find the ultimate equality relation by following the entire transformation
to recurrence. Compare the actual outputs before counting a policy.
"""
from collections import Counter
from itertools import product
import sys


def tables(n, permutations_only):
    for code in range(n**n):
        row = tuple(code // n**i % n for i in range(n))
        if not permutations_only or len(set(row)) == n:
            yield code, row


def partitions(n):
    # Restricted growth strings enumerate unlabelled partitions exactly once.
    if n == 0:
        yield ()
        return
    for row in partitions(n - 1):
        for digit in range(max(row, default=-1) + 2):
            yield (*row, digit)


def kernel(row):
    return tuple(x == y for x in row for y in row)


def target(a, b, parts):
    admissible = []
    for r in parts:
        k = kernel(r)
        ar, br = tuple(r[i] for i in a), tuple(r[i] for i in b)
        # On finite blocks, injectivity of a product of endomorphisms
        # implies injectivity of both. Check both induced kernels directly.
        if kernel(ar) == k == kernel(br) and all(ar[i] == br[j] for i, j in zip(b, a)):
            admissible.append(k)
    if not admissible:
        raise ValueError("the one-block quotient must exist")
    best = tuple(map(all, zip(*admissible)))
    if best not in admissible:
        raise ValueError("no finest admissible partition")
    return best


def prescribed(branches, goal):
    """Can a common prewritten sequence ever work, even at varying orders?"""
    start = tuple(range(len(branches[0])))
    seen = {start}
    todo = [start]
    while todo:
        row = todo.pop()
        if kernel(row) == goal:
            return True
        for step in branches:
            out = tuple(step[x] for x in row)
            if out not in seen:
                seen.add(out)
                todo.append(out)
    return False


def first_block(branches, goal):
    """Any finite auxiliary state. Test every exact-length reachable set to recurrence."""
    n = len(branches[0])
    rows = tuple(frozenset([x]) for x in range(n))
    seen = set()
    while rows not in seen:
        if all(frozenset.intersection(*(rows[j] for j in range(n) if goal[n*i+j]))
               for i in range(n)):
            return len(seen)
        seen.add(rows)
        rows = tuple(frozenset(branch[x] for branch in branches for x in row) for row in rows)
    return None


def check_pair(n, i, a, j, b, parts, lines):
    goal = target(a, b, parts)
    start = tuple(range(n))
    steps = []
    successes = {}
    for mask in range(1 << n):
        step = tuple(a[b[x]] if mask >> x & 1 else b[a[x]] for x in start)
        steps.append(step)
        seen = {}
        row = start
        while row not in seen:
            seen[row] = len(seen)
            row = tuple(step[y] for y in row)
        if kernel(row) == goal:
            successes[mask] = seen[row]
        # Read out the first recurrent cycle modulo its actual period.
        index = n - 1
        if index >= len(seen):
            index = seen[row] + (index - seen[row]) % (len(seen) - seen[row])
        output = tuple(seen)[index]
        expected = (n, i, j, mask, sum(x * n**k for k, x in enumerate(reversed(output))))
        actual = tuple(map(int, next(lines).split()))
        if actual != expected or (kernel(output) == goal) != (mask in successes):
            raise ValueError((actual, expected, goal))
    sensors = range(1 << n)
    all_bits = (1 << n) - 1
    fixed = bool({0, all_bits}.intersection(successes))
    viable = sum(bool({0, all_bits, s, all_bits ^ s}.intersection(successes)) for s in sensors)
    if bool(successes) != bool(viable):
        raise ValueError("a binary sensor can encode any one binary choice function")
    # An unprepared phase bit. The two composites must BOTH work.
    def hits(left, right):
        return kernel(tuple(right[x] for x in left)) == goal

    alternating = any(hits(u, v) and hits(v, u) for u, v in product(steps, repeat=2))
    branches = steps[0], steps[-1]
    sequence = prescribed(branches, goal)
    depth = first_block(branches, goal)
    if depth is None and (sequence or alternating or successes):
        raise ValueError("a demonstrated merger cannot lack a common reachable endpoint")
    # Iterate the exact two-round map on each slice to test longer delays.
    def settles(u, v):
        row = start
        visited = set()
        while row not in visited:
            visited.add(row)
            row = tuple(v[u[x]] for x in row)
        return kernel(row) == goal

    phase = bool(successes) or alternating or any(
        settles(u, v) and settles(v, u) for u, v in product(steps, repeat=2))
    if phase and depth is None:
        raise ValueError("a periodic realization cannot violate reachability")
    return Counter(prescribed=sequence, stationary_beyond_word=bool(successes) and not sequence,
                   phase_beyond_word=phase and not successes and not sequence,
                   extra_bit=phase and not successes, alternating_only=alternating and not successes, impossible=depth is None,
                   longer=(depth is not None and not phase), pairs=1, policies=len(successes), fixed=fixed, possible=bool(successes),
                   sensors=viable, stationary_gain=bool(successes) and not fixed,
                   proper=kernel(start) != goal and not all(goal))


def census(n, permutations_only, lines):
    parts = list(partitions(n))
    rows = list(tables(n, permutations_only))
    groups = {"all": Counter(), "invertible": Counter(), "noncommuting permutations": Counter()}
    for (i, a), (j, b) in product(rows, repeat=2):
        count = check_pair(n, i, a, j, b, parts, lines)
        groups["all"].update(count)
        if len(set(a)) == n == len(set(b)):
            groups["invertible"].update(count)
            if any(a[b[x]] != b[a[x]] for x in range(n)):
                groups["noncommuting permutations"].update(count)
    for name, count in groups.items():
        print(n, name, dict(count))
    return len(rows)**2 * 2**n


if __name__ == "__main__":
    total = sum(census(n, perms, sys.stdin) for n, perms in ((2, False), (3, False), (4, True)))
    if next(sys.stdin, None) is not None:
        raise ValueError("unexpected additional Lean output")
    print(f"Verified {total} closed-loop transformations.")
