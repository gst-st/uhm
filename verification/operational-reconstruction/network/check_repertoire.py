"""Exhaust the smallest binary width with distinct generators and a joint displacement.

Simulate the two experiments on labelled preparations. No rectangle rule,
linearity of the update, or preselected diagonal is used for admission.
The quantified results are in ActicaRepertoire*.lean.
"""
from collections import Counter
from itertools import combinations, product


def census():
    width = 2
    addresses = range(1 << width)
    generators = [1 << t for t in range(width)]
    pairs = list(product(addresses, repeat=2))
    entries = [(i, x) for i, x in pairs if i and x]
    inputs = list(product(addresses, (0, 1)))
    total = complete = transported = missed = 0
    images = Counter()
    for bits in product((0, 1), repeat=len(entries)):
        signs = dict.fromkeys(pairs, 0)
        signs.update(zip(entries, bits, strict=True))

        def apply(i, state):
            x, mode = state
            return i ^ x, mode ^ signs[i, x]

        def presentations(i):
            return [tuple(sorted((apply(i, a), apply(i, b)))) for a, b in product(inputs, repeat=2)]

        observed = [presentations(i) for i in addresses]
        conflicts = [(i, j) for i, j in combinations(addresses, 2)
                     if any(a == b for a, b in zip(observed[i], observed[j], strict=True))]
        for successor in product(addresses, repeat=len(addresses)):
            total += 1

            def reproduce(state):
                x, mode = state
                return successor[x], mode

            closed = all(successor[i] == successor[j] for i, j in conflicts)
            square = all(reproduce(apply(i, (x, 0))) ==
                         apply(successor[i], reproduce((x, 0))) for i, x in pairs)
            complete += closed
            transported += square
            if not (closed and square):
                continue
            size = len(set(successor))
            images[size] += 1
            for i, j in pairs:
                merged = successor[i] == successor[j]
                predicted = signs[i ^ j, i ^ j] == 0
                later = successor[successor[i]] == successor[successor[j]]
                if not (merged == predicted == later):
                    raise AssertionError((bits, successor, i, j))
            if size < len(addresses) and all(signs[i, i] for i in generators):
                missed += 1
    if total != (1 << len(entries)) * len(addresses) ** len(addresses) or not missed:
        raise AssertionError("Incomplete enumeration or missing joint-loss control")
    return dict(total=total, complete=complete, transported=transported,
                both_by_image_size=dict(sorted(images.items())), missed_by_generators=missed)


if __name__ == "__main__":
    print(census())
