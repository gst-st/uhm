"""Observe the initial spectral charts along the actual certification queue.

The SVD selects a dimension. The centre and corner tests compare exact
integer energies on the original rows, separately from any interval bounds.
A failed frame is never evidence for a better preparation.
"""
from collections import Counter
from itertools import product
from math import lcm

import numpy as np

import triple_frame as frame
import triple_free_pair as free
import triple_pair_design as design
from check_observed_noise import require
from triple_chord import _ROWS
from triple_transversal import _counts, _mass


def below(rows,z,target):
    """Exact trace inequality, defining missing triples by continuity."""
    require(not np.any(design._N@z),'unbalanced columns')
    charges = 0
    masses = [_mass(r) for r in rows]
    common = lcm(*(sum(r)*m for r,ms in zip(rows,masses) for m in ms if m))
    for row,ms in zip(rows,masses):
        scale = [common//(sum(row)*m) if m else 0 for m in ms]
        for a,b,blocks in _ROWS:
            if row[a] and row[b]:
                for col in z.T:
                    v = sum(col[t]*scale[t] for t in blocks)
                    charges += (row[a]*row[b]*v)**2
    return target.denominator**2*charges < 2*(target.numerator*common)**2*frame._inner(z,z)


def observe(counts,cell,target,excluded):
    _,groups = _counts(cell)
    a = np.vstack([frame._jets(np.asarray(g,float)/sum(g[0]))[0] for g in groups])
    s = np.linalg.svd(a@design.kernel(),compute_uv=False)
    rank = int(np.sum(s**2<2*float(target)**2))
    counts['cells'] += 1
    counts['excluded'] += int(excluded)
    counts['rank',rank] += 1
    if not rank:
        return
    z = frame.propose(cell,rank)
    if z is None:
        counts['no_chart'] += 1
        return
    centre = tuple(map(free._centre,cell))
    counts['centre_passes'] += int(below(centre,z.sum(axis=(0,1)),target))
    corners = zip(product(*groups),z.reshape(-1,35,rank),strict=True)
    counts['corner_failure'] += int(any(not below(rows,basis,target) for rows,basis in corners))


def scan(steps):
    from functools import partial
    counts = Counter()
    result = free.audit_optimum(steps,observe=partial(observe,counts))
    return result,counts


if __name__ == '__main__':
    import sys
    print(scan(int(sys.argv[1])))
