"""Generate dyadic proposals for the independent Lean checker.

Only the frame, centre, preconditioners and a congruence are serialized.
The enclosure, its Jacobian and every decision are recomputed in Lean.
Floating-point seed generation can depend on the BLAS implementation.
"""
from pathlib import Path
import numpy as np
import triple_pair_local as L


def propose():
    w, y0 = L._frame(L.CANDIDATE)
    y = L._polish(w, y0)
    _, jac = L._system(y, w)
    invert = L._inverse(jac.midpoint()).midpoint()
    g = -(w.t @ w) * y[12]
    for k in (0, 6):
        v, _, _ = L._shot(y[k:k+6], w)
        g = g + (v.t @ v)*500000
    complement = L._inverse(g[2:, 2:].midpoint()).midpoint()
    hess = L._system(y, w, penalty=4)
    transform = L._propose(np.linalg.inv(np.linalg.cholesky(-hess.floating())))
    return (w, y, complement, invert, transform)


def source():
    out = ['import Std', '', '/-! Dyadic input to the interval checker; unit 2^208.',
           'No interval bounds, fitted values or verdicts are supplied. -/',
           'namespace UHM.Triples.Witness', '']
    for name, data in zip(('frame', 'centre', 'blockInverse', 'preconditioner', 'transform'),
                          propose(), strict=True):
        # Store one fixed-width packed natural per row. No decimal or
        # floating-point parsing on the verification path.
        bits = 256
        bias = 1 << (bits-1)
        if any(abs(x) >= bias for x in data.m.flat):
            raise ValueError('witness out of range')
        rows = np.atleast_2d(data.m)
        out.append(f'def {name} : Array Nat := #[')
        numbers = [sum((x+bias) << (bits*j) for j, x in enumerate(row))
                   for row in rows]
        out.append(',\n'.join(f'  0x{x:x}' for x in numbers))
        out.append(']\n')
    out.extend(['def fits (a : Array Nat) (m n : Nat) :=',
                '  a.size == m && a.all (fun row => row < 2^(256*n))', '',
                'def lengths := fits frame 35 28 && fits centre 1 15 && fits blockInverse 26 26 &&',
                '  fits preconditioner 15 15 && fits transform 12 12', '',
                'theorem dimensions : lengths = true := by decide +kernel',
                '', 'end UHM.Triples.Witness', ''])
    return '\n'.join(out)


if __name__ == '__main__':
    Path(__file__).with_name('TripleWitness.lean').write_text(source())
