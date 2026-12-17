"""Rebuild the integer left-inverse witness for TripleInvert.lean.

Run with --print to emit the two data definitions. With no flags, compare
the stored data to exact elimination. Lean checks the matrix product itself,
independent of this script and without a native-code decision procedure.
"""
import argparse
from fractions import Fraction
from itertools import combinations
from math import lcm
from pathlib import Path

from check_observed_noise import AXES, PAIRS, TRIPLES


def scaled_inverse():
    p = tuple(i + 1 for i in AXES)
    q = (1, 3, 2, 6, 4, 7, 5)
    q_rows = tuple(combinations(AXES[:-1], 2))[:-1]
    # Clearing a column leaves the mass of the opposite preparation.
    matrix = [[Fraction(sum(w[i] for i in b) if set(e) <= set(b) else 0)
               for b in TRIPLES]
              for w, rows in ((q, PAIRS), (p, q_rows)) for e in rows]
    n = len(TRIPLES)
    aug = [row + [Fraction(i == j) for j in range(n)] for i, row in enumerate(matrix)]
    for j in range(n):
        pivot = next(i for i in range(j, n) if aug[i][j])
        aug[j], aug[pivot] = aug[pivot], aug[j]
        aug[j] = [x / aug[j][j] for x in aug[j]]
        for i, row in enumerate(aug):
            if i != j and row[j]:
                aug[i] = [x - row[j] * y for x, y in zip(row, aug[j])]
    scale = lcm(*(x.denominator for row in aug for x in row[n:]))
    return scale, [[int(x * scale) for x in row[n:]] for row in aug]


def definitions():
    scale, left = scaled_inverse()
    bias = 1 << 63
    if any(not -bias <= x < bias for row in left for x in row):
        raise OverflowError("inverse entry does not fit in a signed 64-bit slot")
    packed = ["0x" + "".join(f"{x + bias:016x}" for x in reversed(row)) for row in left]
    return (f"private def scale : Nat := {scale}\n\n"
            "private def witness : List Nat := [\n  " + ",\n  ".join(packed) + "]")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--print", action="store_true", dest="emit")
    data = definitions()
    if parser.parse_args().emit:
        print(data)
    elif data not in Path(__file__).with_name("TripleInvert.lean").read_text():
        raise SystemExit("Stored inverse differs from the exact reconstruction")
    else:
        print("Exact integer inverse witness reproduced.")
