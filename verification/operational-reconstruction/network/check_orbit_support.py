"""Compare reachability by two named actions with the orbit of their edge.

Enumerate all labelled permutation transport laws on two through six points,
including repeated rows. With --lean, also compare every faithful case of
sizes two through four against the Lean decisions on stdin. A line contains
n, the row-major base-n table code (printed in decimal), the two endpoints
a < b and a decision bit.

The separate --motion stream checks all operations on one to three points.
Each line contains n, code, active, clash, closed, cyclic and law. The last
five entries are bits. With neither option, run both independent controls.
"""
import argparse
from collections import Counter
from functools import lru_cache
from itertools import combinations, permutations, product
import sys


def transports(table):
    """Read the complete operation in the original three-input equation."""
    return all(row[actor[x]] == table[row[b]][row[x]]
               for row in table for b, actor in enumerate(table)
               for x in range(len(table)))


def catalogue(n):
    xs = range(n)
    # Without faithfulness L_a need not fix a. Allow every permutation,
    # and share the same row objects across all conjugates p q p^-1.
    perms = tuple(permutations(xs))
    index = {p: p for p in perms}
    conjugate = {}
    centralizer = {}
    for p in perms:
        inverse = tuple(p.index(x) for x in xs)
        conjugate[p] = {q: index[tuple(p[q[x]] for x in inverse)] for q in perms}
        centralizer[p] = tuple(q for q in perms if conjugate[p][q] == q)

    def extend(known):
        if len(known) == n:
            yield tuple(known[a] for a in xs)
            return
        a = next(i for i in xs if i not in known)
        # If p fixes a, transport forces L_a to commute with p.
        # Start with the shortest such list and propagate all equations below.
        choices = min((centralizer[p] for p in known.values() if p[a] == a),
                      key=len, default=perms)
        for candidate in choices:
            if any(candidate[i] in known and known[candidate[i]] != conjugate[candidate][p]
                   for i, p in known.items()):
                continue
            rows = known.copy()
            pending = [(a, candidate)]
            while pending:
                i, p = pending.pop()
                if i in rows:
                    if rows[i] != p:
                        break
                    continue
                rows[i] = p
                # Each assigned ordered pair forces L_{p(j)} = p L_j p^-1.
                # The two orders are both required. Only conflicts prune a branch.
                for j, q in rows.items():
                    pending.append((p[j], conjugate[p][q]))
                    pending.append((q[i], conjugate[q][p]))
            else:
                yield from extend(rows)

    tables = list(extend({}))
    if len(tables) != len(set(tables)):
        raise ValueError(('duplicate table', n))
    for table in tables:
        if any(row not in index for row in table) or not transports(table):
            raise ValueError(('invalid transport law', table))
    if n <= 4:
        direct = {t for t in product(perms, repeat=n) if transports(t)}
        if direct != set(tables):
            raise ValueError(('generation mismatch', n, direct.symmetric_difference(tables)))
    return tables


def reached(start, rows):
    seen = {start}
    todo = [start]
    while todo:
        x = todo.pop()
        for row in rows:
            y = row[x]
            if y not in seen:
                seen.add(y)
                todo.append(y)
    return seen


def is_active(table):
    return all(len(reached(x, table)) == len(table) for x in range(len(table)))


def order_effect(table):
    return any(p[q[x]] != q[p[x]] for p, q in combinations(table, 2) for x in range(len(table)))


def twice(p):
    return all(p[y] == x for x, y in enumerate(p))


def generates(table, a, b):
    p, q = table[a], table[b]
    return twice(p) and twice(q) and len(reached(a, (p, q))) == len(table)


def orbit_degrees(table, a, b):
    """Grow the unordered edge orbit by simultaneous forward moves."""
    edges = {tuple(sorted((a, b)))}
    while True:
        moves = {tuple(sorted((row[x], row[y]))) for x, y in edges for row in table}
        if moves <= edges:
            break
        edges.update(moves)
    neighbors = [set() for _ in table]
    for x, y in edges:
        neighbors[x].add(y)
        neighbors[y].add(x)
    remaining = set(range(len(table)))
    sizes = []
    while remaining:
        component = {remaining.pop()}
        while True:
            new = set().union(*(neighbors[x] for x in component)) - component
            if not new:
                break
            component.update(new)
            remaining.difference_update(new)
        sizes.append(len(component))
    return tuple(map(len, neighbors)), tuple(sorted(sizes))


def edge_graph(table, a, b):
    degrees, sizes = orbit_degrees(table, a, b)
    return max(degrees), sizes


def code(table):
    result = 0
    for row in table:
        for x in row:
            result = result * len(table) + x
    return result


def load_lean(lines):
    entries = {}
    for line in lines:
        n, table, a, b, bit = map(int, line.split())
        key = n, table, a, b
        if key in entries or bit not in (0, 1):
            raise ValueError(('invalid Lean entry', key, bit))
        entries[key] = bit
    return entries


def check_reflections(table, a, b):
    # Recover the labels using only the two generators, then test every cell.
    n = len(table)
    order = [a]
    for _ in range(n - 1):
        order.append(table[b][table[a][order[-1]]])
    if (n % 2 == 0 or len(set(order)) != n or table[b][table[a][order[-1]]] != a
            or order[(n + 1) // 2] != b):
        raise ValueError(('first return', table, a, b, order))
    for i, x in enumerate(order):
        for j, y in enumerate(order):
            if table[x][y] != order[(2 * i - j) % n]:
                raise ValueError(('reflection', table, a, b, x, y))


def check(table, lean=None):
    n = len(table)
    xs = range(n)
    if (len(set(table)) != n or any(sorted(r) != list(xs) for r in table)
            or not transports(table)):
        raise ValueError(('invalid input law', table))
    transitive = is_active(table)
    profiles = Counter()
    for a, b in combinations(xs, 2):
        yes = generates(table, a, b)
        degree, parts = edge_graph(table, a, b)
        graph = len(parts) == 1 and degree <= 2
        if yes != graph or yes != generates(table, b, a):
            raise ValueError(('fixed-pair mismatch', table, a, b, degree, parts))
        if yes and (not transitive or not all(map(twice, table))):
            raise ValueError(('failed propagation', table, a, b))
        if transitive and n >= 3 and len(parts) == 1 and degree < 2:
            raise ValueError(('degree bound', table, a, b))
        if yes:
            check_reflections(table, a, b)
        if lean is not None:
            key = n, code(table), a, b
            if lean.pop(key, None) != yes:
                raise ValueError(('Lean mismatch', key, yes))
        profiles[degree, parts] += 1
    return profiles


def check_active_pairs(table):
    """Test the implication without assuming distinct rows or involutions."""
    n = len(table)
    profiles = Counter()
    for a, b in combinations(range(n), 2):
        degree, parts = edge_graph(table, a, b)
        if len(parts) == 1 and degree <= 2:
            if len(set(table)) != n or not generates(table, a, b) or not generates(table, b, a):
                raise ValueError(('active pair mismatch', table, a, b, degree, parts))
        profiles[degree, parts] += 1
    return profiles


def six_point_aliases():
    # A reflection followed by a half turn. Opposite labels act alike.
    # Run over all assignments of cyclic coordinates to the six inputs.
    def labelled(p):
        return tuple(tuple(p.index((2*a - x + 3) % 6) for x in p) for a in p)

    return {labelled(p) for p in permutations(range(6))}


def census(lean):
    for n in range(2, 7):
        tables = catalogue(n)
        profiles = Counter()
        alias_profiles = Counter()
        aliases = set()
        faithful = passing = eligible = 0
        for table in tables:
            distinct = len(set(table)) == n
            if is_active(table) and order_effect(table):
                eligible += 1
                counts = check_active_pairs(table)
                if not distinct:
                    aliases.add(table)
                    alias_profiles.update(counts)
            if not distinct:
                continue
            faithful += 1
            counts = check(table, lean if n <= 4 else None)
            profiles.update(counts)
            passing += any(d <= 2 and len(parts) == 1 for d, parts in counts)
        if n == 6 and aliases != six_point_aliases():
            raise ValueError('unexpected active noncommuting laws with repeated rows')
        pairs = sum(k for (d, parts), k in profiles.items() if d <= 2 and len(parts) == 1)
        print(f'n={n} faithful laws {faithful}, with a pair {passing}, '
              f'generating pairs {pairs}/{sum(profiles.values())}')
        print(f'n={n} transport laws {len(tables)}, active with clash {eligible}, '
              f'of these with repeated rows {len(aliases)}, '
              f'their pairs by (degree, component sizes) {dict(alias_profiles)}')
    if lean:
        raise ValueError(('unexpected Lean decisions', len(lean)))


def controls():
    # A faithful law with all edges in a single connected degree-three orbit.
    tetra = ((0, 2, 3, 1), (3, 1, 0, 2), (1, 3, 2, 0), (2, 0, 1, 3))
    if set(check(tetra)) != {(3, (4,))} or any(map(twice, tetra)):
        raise ValueError('missing degree-three obstruction')

    # Two additive spaces of equal size. Reflect x through a in each coordinate.
    def reflections(radix, dimension):
        points = list(product(range(radix), repeat=dimension))
        return tuple(tuple(points.index(tuple((2*i-j) % radix for i, j in zip(a, x)))
                           for x in points) for a in points)

    ring, plane = reflections(9, 1), reflections(3, 2)
    for table in (ring, plane):
        if not all(map(twice, table)) or any(len(reached(x, table)) != 9 for x in range(9)):
            raise ValueError(('failed control assumptions', table))
    ring_counts, plane_counts = check(ring), check(plane)
    if (set(plane_counts) != {(2, (3, 3, 3))}
            or set(ring_counts) != {(2, (9,)), (2, (3, 3, 3))}
            or not generates(ring, 0, 1) or generates(ring, 0, 3)):
        raise ValueError('missing connectivity obstruction')
    print('nine points, generating pairs on the ring and the plane',
          ring_counts[2, (9,)], plane_counts[2, (9,)])

    # Both failures below can leave a connected triangle without a pair.
    same = ((1, 2, 0),) * 3
    broken = ((0, 1, 2), (2, 1, 0), (1, 0, 2))
    for table in (same, broken):
        if edge_graph(table, 0, 1) != (2, (3,)) or generates(table, 0, 1):
            raise ValueError(('lost negative control', table))
    if not transports(same) or transports(broken) or len(set(broken)) != len(broken):
        raise ValueError('invalid control laws')

    # Omit exactly one of the five observable conditions at a time. The
    # same fixed seed must fail to give distinct rows and a spanning pair
    # together, even though every other condition still holds.
    even = reflections(6, 1)
    names = ('reachability', 'order', 'closure', 'connectedness', 'degree')
    for missing, table in zip(names, (even, same, broken, plane, tetra), strict=True):
        active, clash, closed, _, law = joint_motion(len(table))(table)
        degree, parts = edge_graph(table, 0, 1)
        flags = (active, clash, closed, len(parts) == 1, degree <= 2)
        if flags != tuple(name != missing for name in names):
            raise ValueError(('premises not isolated', missing, flags))
        if law and len(set(table)) == len(table) and generates(table, 0, 1):
            raise ValueError(('lost counterexample', missing))
    print('each of the five observable conditions isolated')


def load_motion(lines):
    entries = {}
    for line in lines:
        n, table, *flags = map(int, line.split())
        key = n, table
        if key in entries or len(flags) != 5 or any(f not in (0, 1) for f in flags):
            raise ValueError(('invalid Lean motion entry', key, flags))
        entries[key] = tuple(flags)
    return entries


def joint_motion(n):
    """Share identical one-step maps across tables of the same size."""
    xs = range(n)
    pairs = tuple(product(xs, repeat=2))

    @lru_cache(maxsize=None)
    def transition(first, second, child):
        moves = tuple((second[d], child[second[x]] if x == d else second[first[x]])
                      for d, x in pairs)
        next_state = tuple(y*n + w for y, w in moves)
        image = frozenset(moves)
        # Follow the actual trajectories. A repeated state other than the
        # start witnesses a transient, even if both coordinates revisit a value.
        for start in range(len(pairs)):
            seen = {start}
            k = next_state[start]
            while k not in seen:
                seen.add(k)
                k = next_state[k]
            if k != start:
                return image, False
        return image, True

    @lru_cache(maxsize=None)
    def preserves(image, row):
        return all((row[y], row[w]) in image for y, w in image)

    def profile(table):
        active = is_active(table)
        clash = order_effect(table)
        closed = cyclic = True
        for z, s in pairs:
            image, returns = transition(table[z], table[s], table[table[s][z]])
            cyclic = cyclic and returns
            closed = closed and all(preserves(image, row) for row in table)
            if not cyclic and not closed:
                break
        law = all(len(set(row)) == n for row in table) and transports(table)
        return active, clash, closed, cyclic, law

    return profile


def motion(lean):
    for n in range(1, 5):
        xs = range(n)
        rows = permutations(xs) if n == 4 else product(xs, repeat=n)
        profile = joint_motion(n)
        total = eligible = good = no_clash = inactive = 0
        for table in product(rows, repeat=n):
            result = profile(table)
            active, clash, closed, cyclic, law = result
            quiet_rows = not clash and all(len(set(row)) == n for row in table)
            sufficient = cyclic or quiet_rows
            if (cyclic != law or (sufficient and not closed)
                    or (active and closed != sufficient)):
                raise ValueError(('joint return mismatch', table, result))
            if active and not clash and (not quiet_rows or cyclic != (len(set(table)) == 1)):
                raise ValueError(('commuting branch', table, result))
            if lean is not None and n <= 3:
                key = n, code(table)
                if lean.pop(key, None) != result:
                    raise ValueError(('Lean motion mismatch', key, result))
            total += 1
            eligible += active and clash
            good += active and clash and closed
            no_clash += active and not clash and closed and not cyclic
            inactive += not active and clash and closed and not cyclic
        scope = 'permutation tables' if n == 4 else 'all tables'
        print(f'n={n} {scope} {total}, active with clash {eligible}, closed among them {good}, '
              f'false positives without clash {no_clash}, without activity {inactive}')
    if lean:
        raise ValueError(('unexpected Lean motion entries', len(lean)))
    xor = ((0, 1), (1, 0))
    fixed = ((0, 0, 0), (0, 0, 1), (0, 1, 0))
    if joint_motion(2)(xor) != (True, False, True, False, False):
        raise ValueError('lost commuting obstruction')
    if joint_motion(3)(fixed) != (False, True, True, False, False):
        raise ValueError('lost activity obstruction')
    # Let the bit pair act only on itself. The disjoint triangle supplies
    # noncommuting actions, but none of them moves a bit into the triangle.
    split = (tuple(row + (2, 3, 4) for row in xor)
             + tuple((0, 1) + tuple(2 + (2*i-j) % 3 for j in range(3)) for i in range(3)))
    if (len(set(split)) != len(split) or not all(map(twice, split))
            or joint_motion(5)(split) != (False, True, True, False, False)):
        raise ValueError('lost activity obstruction with distinct involutions')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument('--lean', action='store_true', help='verify the Lean edge stream on stdin')
    mode.add_argument('--motion', action='store_true', help='verify the Lean motion stream on stdin')
    args = parser.parse_args()
    if not args.motion:
        census(load_lean(sys.stdin) if args.lean else None)
        controls()
    if not args.lean:
        motion(load_motion(sys.stdin) if args.motion else None)
