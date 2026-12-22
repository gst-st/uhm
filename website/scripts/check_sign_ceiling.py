#!/usr/bin/env python3
"""Exact T-315 check for symmetric seven-site real sign matrices.

Conjugation by diag(1, S_01, ..., S_06) makes every edge at 0 positive
and preserves the spectrum. Each labelled switching class has exactly one
such representative. Only the all-positive representative is balanced.

For t = (sqrt(65) - 3)/2 classify S + t I by Sylvester's criterion.
All arithmetic uses integer pairs (a, b) representing a + b t.
Run with python3 website/scripts/check_sign_ceiling.py
"""

from itertools import combinations, product


SIZE = 7
EDGES = tuple(combinations(range(1, SIZE), 2))
ZERO = (0, 0)
T = (0, 1)


def multiply(x, y):
    """Reduce a product using t² = 14 - 3t."""
    a, b = x
    c, d = y
    return a * c + 14 * b * d, a * d + b * c - 3 * b * d


def sign(x):
    """Twice x is u + b sqrt(65). Square only when the signs oppose."""
    a, b = x
    u = 2 * a - 3 * b
    if u * b >= 0:
        return (u + b > 0) - (u + b < 0)
    if u * u > 65 * b * b:
        return 1 if u > 0 else -1
    # Equality is impossible for nonzero b since 65 is not a square.
    return 1 if b > 0 else -1


def classify(negative):
    """Return 1 for positive definite, 0 for singular PSD, -1 otherwise.

    At a positive pivot p, replace the trailing block D by p D - v vᵀ.
    This is the Schur complement scaled by a positive number. Thus each
    successive pivot has the sign of the next leading principal minor as
    long as the earlier ones were positive. No division is needed.

    A zero pivot fails strict positivity. Any nonzero entry in its row
    then gives a negative principal minor of order two. A zero row can
    be discarded while retaining the singularity flag.
    """
    matrix = [[T if i == j else (1, 0) for j in range(SIZE)] for i in range(SIZE)]
    for i, j in negative:
        matrix[i][j] = matrix[j][i] = (-1, 0)

    result = 1
    for k in range(SIZE):
        pivot = matrix[k][k]
        if sign(pivot) < 0:
            return -1
        if pivot == ZERO:
            if any(x != ZERO for x in matrix[k][k + 1:]):
                return -1
            result = 0
            continue
        # Symmetry lets us update only the upper triangle.
        for i in range(k + 1, SIZE):
            for j in range(i, SIZE):
                a, b = multiply(pivot, matrix[i][j])
                c, d = multiply(matrix[k][i], matrix[k][j])
                matrix[i][j] = a - c, b - d
    return result


def main():
    if sign((14 - 6, -3)) <= 0:  # t² - 6
        raise AssertionError("Expected t² > 6")

    counts = {-1: 0, 0: 0, 1: 0}
    equality = set()
    for bits in product((False, True), repeat=len(EDGES)):
        negative = frozenset(edge for edge, bit in zip(EDGES, bits) if bit)
        status = classify(negative)
        if (status == 1) != (not negative):
            raise AssertionError(f"Unexpected definiteness for negative edges {negative}")
        counts[status] += 1
        if status == 0:
            equality.add(negative)

    # An exceptional edge (0, j) becomes the five-edge star at j after
    # switching. Each of the other fifteen exceptional edges stays put.
    single_flips = {frozenset([edge]) for edge in EDGES}
    single_flips.update(
        frozenset(edge for edge in EDGES if j in edge) for j in range(1, SIZE)
    )
    if sum(counts.values()) != 2**15 or counts[1] != 1:
        raise AssertionError(f"Incomplete enumeration: {counts}")
    if equality != single_flips:
        raise AssertionError(f"Unexpected equality classes: {equality ^ single_flips}")
    print(
        f"T-315 passed for {sum(counts.values())} labelled switching classes. "
        f"S + t I is positive definite in {counts[1]}, singular PSD in {counts[0]} "
        f"and has a negative eigenvalue in {counts[-1]}."
    )


if __name__ == "__main__":
    main()
