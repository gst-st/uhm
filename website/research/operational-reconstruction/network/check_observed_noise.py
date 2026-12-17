"""Exact finite witnesses for observed noise, independent of the general proof.

Enumerate all ordered positive compositions into seven parts of totals 7–10.
Compute unit-rate covariances directly from the changes at individual outcomes.
There is no trajectory approximation, sampling or tolerance.
"""
from collections import Counter
from fractions import Fraction as Q
from itertools import combinations, permutations
from math import comb, prod


N = 7
AXES = range(N)
PAIRS = tuple(combinations(AXES, 2))
TRIPLES = tuple(combinations(AXES, 3))


def require(condition, witness):
    if not condition:
        raise ValueError(witness)


def shifts(seed, weight):
    return [(frozenset((i + j) % N for j in seed), weight) for i in AXES]


ATOMS = shifts([0], Q(1))
FANO = shifts([1, 2, 4], Q(1, 3))
CYCLIC = shifts([0, 1, 2], Q(1, 3))
MIXED = [(block, weight * share) for cover, share in ((FANO, Q(1, 3)), (CYCLIC, Q(2, 3)))
         for block, weight in cover]


def covariance(p, cover):
    """Enumerate the reported block and the posterior given that report."""
    outcomes = []
    for block, weight in cover:
        mass = sum(p[i] for i in block)
        delta = [(p[i] / mass if i in block else 0) - p[i] for i in AXES]
        outcomes.append((weight * mass, delta))
    require(sum(prob for prob, _ in outcomes) == 1, ('mass', p, cover))
    for i in AXES:
        require(sum(prob * d[i] for prob, d in outcomes) == 0, ('drift', p, i))
    return [[sum(prob * d[i] * d[j] for prob, d in outcomes) for j in AXES]
            for i in AXES]


def check_state(p):
    atom = covariance(p, ATOMS)
    purity = sum(x**2 for x in p)
    require(sum(atom[i][i] for i in AXES) == 1 - purity, ('trace', p))
    require(sum(x*x for row in atom for x in row)
            == purity + purity**2 - 2 * sum(x**3 for x in p), ('trace square', p))
    for i in AXES:
        for j in AXES:
            require(atom[i][j] == p[i] * ((i == j) - p[j]), ('atomic', p, i, j))

    # Fisher metric in ambient coordinates. Its tangent restriction is inverted by K.
    trace = sum(atom[i][i] / p[i] for i in AXES)
    require(trace == N - 1, ('atomic contraction', p))
    for cover in (FANO, CYCLIC, MIXED):
        block = covariance(p, cover)
        extra = sum(block[i][i] / p[i] for i in AXES)
        require((trace + extra) / trace == Q(11, 9), ('ratio', p, cover))
        for i, j in PAIRS:
            joint = sum(w / sum(p[x] for x in line)
                        for line, w in cover if i in line and j in line)
            require(block[i][j] == p[i] * p[j] * (joint - 1), ('pair', p, i, j, cover))


def check_incidence():
    # At the centre all triples have the same mass. Recover multiplicities
    # from the measured off-diagonal entries without reading the block list.
    p = [Q(1, N)] * N
    for cover, counts in ((FANO, {1: 21}), (CYCLIC, {0: 7, 1: 7, 2: 7})):
        block = covariance(p, cover)
        recovered = Counter(Q(9, N) * (1 + N*N * block[i][j]) for i, j in PAIRS)
        require(recovered == counts, ('multiplicities', recovered, counts))


def observations(p, cover):
    """The decoder sees only p and M, never the latent triple assignments."""
    k = covariance(p, cover)
    return {(i, j): 1 + k[i][j] / (p[i] * p[j]) for i, j in PAIRS}


def invert(p, base, probes, t):
    """Recover z_B = w_B / sum_{i in B} p_i first, then recover w_B."""
    z = {}
    for axis, report in probes.items():
        for pair in PAIRS:
            if axis in pair:
                continue
            triple = tuple(sorted((*pair, axis)))
            mass = sum(p[i] for i in triple)
            value = (base[pair] - (1 - t)*report[pair]) * ((1 - t)*mass + t) / t
            require(z.setdefault(triple, value) == value, ('inconsistent probes', triple))

    # Five unprobed points remain. Label an unknown triple by its missing pair.
    rest = set(AXES) - probes.keys()
    h = {pair: base[pair] - sum(v for b, v in z.items() if set(pair) <= set(b))
         for pair in PAIRS if set(pair) <= rest}
    total = sum(h.values()) / 3
    degree = {i: total - sum(v for pair, v in h.items() if i in pair) / 2 for i in rest}
    for (i, j), value in h.items():
        z[tuple(sorted(rest - {i, j}))] = value - total + degree[i] + degree[j]
    return {b: z[b] * sum(p[i] for i in b) for b in TRIPLES}


def check_reconstruction():
    planes = {frozenset(frozenset(perm[i] for i in line) for line, _ in FANO)
              for perm in permutations(AXES)}
    require(len(planes) == 30, 'labelled planes')
    covers = [[(b, Q(1, 3)) for b in plane] for plane in planes]
    # Include a weighted cover, a non-plane and a strictly positive dense cover.
    covers.extend([MIXED, CYCLIC, [(frozenset(b), Q(1, 15)) for b in TRIPLES]])
    signatures = [Counter() for _ in AXES]
    uniform = [Q(1, N)] * N
    count = 0
    for p, t in [(uniform, Q(1, 3)), ([Q(i+1, 28) for i in AXES], Q(2, 5))]:
        for index, cover in enumerate(covers):
            truth = {b: sum(w for line, w in cover if line == frozenset(b)) for b in TRIPLES}
            base = observations(p, cover)
            if len(set(p)) == N and index < len(planes):
                # Only under the extra promise of a Fano plane with equal weights.
                for (i, j), value in base.items():
                    third = p.index(1 / (3 * value) - p[i] - p[j])
                    require(truth[tuple(sorted((i, j, third)))] == Q(1, 3),
                            ('third point', i, j, third, cover))
            reports = {}
            for axis in AXES:
                shifted = [(1 - t)*p[i] + t*(i == axis) for i in AXES]
                reports[axis] = observations(shifted, cover)
                if p == uniform and index < len(planes):
                    signatures[axis][tuple(base.values()) + tuple(reports[axis].values())] += 1
            for axes in PAIRS:
                decoded = invert(p, base, {i: reports[i] for i in axes}, t)
                require(decoded == truth, ('recovery', p, cover, axes))
                count += 1
    for axis, tally in enumerate(signatures):
        require(Counter(tally.values()) == {2: 15}, ('single-axis ambiguity', axis, tally))
    print(f'{count} exact two-axis recoveries. Each single axis from the centre leaves '
          '15 pairs of planes. One distinct-coordinate input recovers every promised plane.')


def determinant(matrix):
    """Exact Gaussian elimination over the rationals on a fresh square matrix."""
    value = 1
    for col, row in enumerate(matrix):
        if not row[col]:
            pivot = next((r for r in range(col + 1, len(matrix)) if matrix[r][col]), None)
            if pivot is None:
                return 0
            matrix[col], matrix[pivot] = matrix[pivot], row
            row = matrix[col]
            value = -value
        value *= row[col]
        for lower in matrix[col + 1:]:
            if lower[col]:
                scale = lower[col] / row[col]
                lower[:] = [x - scale*y for x, y in zip(lower, row)]
    return value


def check_two_inputs():
    """One full minor and an explicit ambiguity when the second input is uniform."""
    p = [Q(i+1, 28) for i in AXES]
    q = [Q(i, 28) for i in (1, 3, 2, 6, 4, 7, 5)]
    sp = {b: sum(p[i] for i in b) for b in TRIPLES}
    sq = {b: sum(q[i] for i in b) for b in TRIPLES}
    # Scale column b of the stacked observation matrix by 28 sp[b] sq[b].
    minor = [[28 * sp[b] * sq[b] / masses[b] if set(pair) <= set(b) else Q(0)
              for b in TRIPLES]
             for masses, rows in ((sp, PAIRS), (sq, tuple(combinations(range(6), 2))[:-1]))
             for pair in rows]
    det = determinant(minor)
    require(det == -280882082409623964352512000, ('scaled minor', det))

    # Barycentric weights generate a null direction for the centre and p.
    lam = [1 / prod(x - y for y in p if y != x) for x in p]
    delta = {b: sp[b] * prod(lam[i] for i in b) *
             prod((p[i] - p[j])**2 for i, j in combinations(b, 2)) for b in TRIPLES}
    radius = Q(1, 30) / max(map(abs, delta.values()))
    covers = [[(frozenset(b), Q(1, 15) + sign * radius * delta[b]) for b in TRIPLES]
              for sign in (-1, 1)]
    for cover in covers:
        require(all(w > 0 for b, w in cover), 'positive weights')
        require(all(sum(w for b, w in cover if i in b) == 1 for i in AXES), 'normalization')
    for point, indistinguishable in (([Q(1, N)] * N, True), (p, True), (q, False)):
        left, right = (covariance(point, cover) for cover in covers)
        require((left == right) == indistinguishable, ('two inputs', point))
    print(f'Scaled minor determinant {det}. Two positive covers give the same covariance '
          'at the centre and p, and distinct covariances at q.')


def check_spectra():
    for nums, rank in [([3, 5, 6, 0, 0, 0, 0], 3), ([1]*6 + [8], 7)]:
        require(sum(nums) == 14 and sum(n > 0 for n in nums) == rank, ('rank', nums))
        require(sum(Q(n, 14)**2 for n in nums) == Q(5, 14), ('purity', nums))

    # For x_i = n_i/12, exp(12 S(x)) is rational, including zero entries by continuity.
    x, y = [3]*4 + [0]*3, [6] + [1]*6
    powers = [prod(Q(12, n)**n for n in nums if n) for nums in (x, y)]
    require(powers[0] == 4**12 < 24**6 == powers[1], ('entropy', powers))
    require(sum(Q(n, 12)**2 for n in x) < Q(2, 7) < sum(Q(n, 12)**2 for n in y),
            ('purity crossing', x, y))


if __name__ == '__main__':
    count = 0
    for total in range(N, 11):
        for cuts in combinations(range(1, total), N - 1):
            ends = (0, *cuts, total)
            check_state([Q(b - a, total) for a, b in zip(ends, ends[1:])])
            count += 1
    require(count == comb(10, N), ('sample size', count))
    check_incidence()
    check_reconstruction()
    check_two_inputs()
    check_spectra()
    print(f'{count} compositions × 4 covers verified. Pair multiplicities, rank and entropy verified.')
