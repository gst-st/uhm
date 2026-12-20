"""Independent rational controls for the two-shot chord certificate."""
from fractions import Fraction as Q
from itertools import combinations, product
from math import ceil, floor, isqrt
from unittest import TestCase

import triple_chord as chord


TRIPLES = tuple(combinations(range(7), 3))
PAIRS = tuple(combinations(range(7), 2))
GRID = (Q(0), Q(1, 17), Q(1, 2), Q(13, 15), Q(1))


def blend(p, q, t):
    return tuple(x + t*(y-x) for x, y in zip(p, q, strict=True))


def normalize(row):
    return tuple(Q(x, sum(row)) for x in row)


def cycle():
    """Alternating hexagon with a shared seventh site, in the node kernel."""
    data = {tuple(sorted((i, (i+1) % 6, 6))): (-1)**i for i in range(6)}
    return tuple(data.get(t, 0) for t in TRIPLES)


def energy(row, z):
    # Direct off-diagonal entries, without the incidence arrays or a QR basis.
    return sum((row[i]*row[j]*sum(Q(x, sum(row[k] for k in block))
                for x, block in zip(z, TRIPLES) if i in block and j in block))**2
               for i, j in PAIRS)


def tangent_bounds(shot, vectors):
    """Reconstruct the chord errors from endpoint derivatives by quotient rule."""
    left = right = 0
    p, q = shot
    z, w = vectors
    for i, j in PAIRS:
        x = y = error = count = 0
        for k, block in enumerate(TRIPLES):
            if i not in block or j not in block:
                continue
            count += 1

            def jet(row, v):
                mass = sum(row[l] for l in block)
                slope = sum(q[l]-p[l] for l in block)
                value = Q(row[i]*row[j]*v[k], mass)
                derivative = (((q[i]-p[i])*row[j]+(q[j]-p[j])*row[i])*v[k]
                              + row[i]*row[j]*(w[k]-z[k]) - slope*value) / mass
                return value, derivative

            a, da = jet(p, z)
            b, db = jet(q, w)
            x += floor(a)
            y += floor(b)
            error += ceil(max(abs(da-(b-a)), abs(db-(b-a))))
        pad = ceil(Q(error, 4))
        left += (max(abs(x), abs(x+count))+pad)**2
        right += (max(abs(y), abs(y+count))+pad)**2
    return left, right


class ChordTests(TestCase):
    def test_row_bounds_from_tangents(self):
        scale = 10**35 + 7
        shot = ((0, 1, 7, 5, 2, 4, 1), (2, 1, 3, 8, 4, 0, 2))
        vectors = tuple(tuple(((-1)**(i+j))*(scale*(i+1)+j) for i in range(35))
                        for j in (0, 1))
        bounds = chord._row_bounds(shot, vectors)
        self.assertEqual(bounds, tangent_bounds(shot, vectors))
        self.assertEqual(bounds[::-1], chord._row_bounds(shot[::-1], vectors[::-1]))
        for t in GRID:
            value = energy(blend(*shot, t), blend(*vectors, t))
            self.assertLessEqual(value, (1-t)*bounds[0] + t*bounds[1])

        # This triple is invisible at both ends but visible in the middle.
        shot = ((0, 6, 0, 1, 1, 1, 1), (6, 0, 0, 1, 1, 1, 1))
        z = (scale,) + (0,)*34
        self.assertEqual([energy(p, z) for p in shot], [0, 0])
        mid = energy(blend(*shot, Q(1, 2)), z)
        self.assertGreater(mid, 0)
        self.assertLessEqual(mid, Q(sum(chord._row_bounds(shot, (z, z))), 2))

    def test_strict_threshold_beyond_float_resolution(self):
        uniform = ((3,)*7,)*2
        ref = cycle()
        z = tuple(156*x for x in ref)
        field = ((z, z), (z, z))
        # Three +156, three -156 and fifteen null rows. The affine lower
        # bound of the squared norm is 6*(2*156-1) at every corner.
        upper = 3*161**2 + 3*156**2 + 15*5**2
        target = Q(3, 7)
        self.assertEqual(Q(upper, 21**2 * 6*(2*156-1)), target**2)
        for step in (-1, 0, 1):
            level = target + Q(step, 10**80)
            self.assertEqual(chord._exclude((uniform, uniform), ref, field, level), step > 0)

    def test_bilinear_witness_two_distinct_shot_scales(self):
        p = ((1, 3, 2, 4, 7, 8, 3), (5, 4, 1, 3, 6, 0, 9))
        q = ((6, 11, 3, 1, 2, 7, 3), (3, 1, 7, 2, 2, 8, 10))
        ref = tuple(10**19*x for x in cycle())
        # Independent balanced perturbation obtained by exchanging sites 0, 6.
        swap = (6, 1, 2, 3, 4, 5, 0)
        lookup = dict(zip(TRIPLES, cycle()))
        delta = tuple(lookup[tuple(sorted(swap[i] for i in b))] for b in TRIPLES)

        def field(k):
            return tuple(x + k*10**17*y for x, y in zip(ref, delta))

        z = ((field(-9), field(3)), (field(5), field(-1)))
        upper = []
        for i, j in product(range(2), repeat=2):
            x = tangent_bounds(p, (z[0][j], z[1][j]))[i]
            y = tangent_bounds(q, z[i])[j]
            lower = sum(v*v - (v-u)**2 for u, v in zip(ref, z[i][j]))
            upper.append((Q(x, sum(p[0])**2) + Q(y, sum(q[0])**2))/(2*lower))
        bound = max(upper)
        den = 10**45
        root = isqrt(floor(bound*den**2))
        self.assertFalse(chord._exclude((p, q), ref, z, Q(root, den)))
        self.assertTrue(chord._exclude((p, q), ref, z, Q(root+1, den)))
        for s, t in product(GRID, repeat=2):
            witness = blend(blend(*z[0], t), blend(*z[1], t), s)
            value = sum(energy(normalize(blend(*shot, u)), witness)
                        for shot, u in ((p, s), (q, t)))
            self.assertLessEqual(value, 2*bound*sum(v*v for v in witness))

    def test_reject_bad_witnesses(self):
        shot = ((1,)*7,)*2
        v = cycle()
        field = ((v, v), (v, v))
        # Keep total weight zero but change individual node sums at just one corner.
        bad = (v[0]+1, v[1]-1, *v[2:])
        with self.assertRaisesRegex(ValueError, 'unbalanced'):
            chord._exclude((shot, shot), v, ((v, v), (v, bad)), Q(100))
        self.assertFalse(chord._exclude((shot, shot), (0,)*35, field, Q(100)))
        for target in (1., Q(0), Q(-1)):
            with self.assertRaisesRegex(ValueError, 'threshold'):
                chord._exclude((shot, shot), v, field, target)
        with self.assertRaisesRegex(ValueError, 'invalid chord'):
            chord._exclude((shot, (shot[0], (2,)*7)), v, field, Q(100))
        with self.assertRaisesRegex(ValueError, 'mass'):
            chord._exclude((shot, (shot[0], (0, 0, 0, 1, 2, 2, 2))), v, field, Q(100))
        with self.assertRaisesRegex(ValueError, 'invalid trial'):
            chord._exclude((shot, shot), tuple(map(float, v)), field, Q(100))

    def test_count_and_bisection_cover(self):
        segment = (normalize((1, 2, 3, 4, 5, 6, 7)),
                   normalize((10**27+1, 2, 1, 0, 3, 4, 5)))
        counts = chord._counts(segment)
        self.assertEqual(sum(counts[0]), sum(counts[1]))
        self.assertEqual(tuple(map(normalize, counts)), segment)
        self.assertTrue(all(type(n) is int for row in counts for n in row))
        for shot in (counts, ((1,)*7, (2, 0, 1, 1, 1, 1, 1)),
                     ((2,)*7, (4, 0, 2, 2, 2, 2, 2))):
            p, q = map(normalize, shot)
            left, right = chord._bisect(shot)
            self.assertEqual(left[1], right[0])
            self.assertEqual(tuple(map(normalize, (left[0], right[1]))), (p, q))
            self.assertEqual(normalize(left[1]), blend(p, q, Q(1, 2)))
            for child in (left, right):
                self.assertEqual(sum(child[0]), sum(child[1]))
                self.assertEqual(2*chord._length(child), chord._length(shot))

    def test_near_all_free_coordinates_and_endpoints(self):
        shot = ((9,)*6+(46,), (11,)*6+(34,))
        # The last coordinate is dependent and can move by six radii.
        box = ((Q(99, 1000), Q(101, 1000)),)*6 + ((Q(394, 1000), Q(406, 1000)),)
        radius = Q(11, 1000)
        self.assertTrue(chord._near(shot, box, radius))
        self.assertFalse(chord._near(shot, box, radius-Q(1, 10**60)))
        changed = (*box[:5], (Q(98, 1000), box[5][1]), box[6])
        self.assertFalse(chord._near(shot, changed, radius))
        self.assertTrue(chord._near((shot[0], shot[0]), changed, radius))

    def test_endpoint_with_uncertain_denominator(self):
        # The third and fourth coordinates can exchange order or coincide.
        a = [normalize((1, 6, 2+k, 3-k, 3, 3, 3)) for k in (-1, 0, 1)]
        b = [normalize((4, 3, 2+k, 3-k, 3, 3, 3)) for k in (-1, 0, 1)]

        def box(rows):
            return tuple((min(axis), max(axis)) for axis in zip(*rows))

        for l, r in ((a, b), (b, a)):
            enclosure = chord._anchor(box(l), box(r))
            segment, padding = chord.enclose({'probabilities': (box(l), box(r))}, scale=101)
            for p, q in product(l, r):
                lo, hi = chord._chord(p, q)
                self.assertEqual((min(lo), min(hi)), (0, 0))
                self.assertEqual((sum(lo), sum(hi)), (1, 1))
                self.assertTrue(all(x <= v <= y for v, (x, y) in zip(lo, enclosure, strict=True)))
                self.assertEqual(chord._anchor(box([p]), box([q])), box([lo]))
                for t in GRID:
                    exact = blend(lo, hi, t)
                    approx = blend(*segment, t)
                    self.assertLessEqual(max(abs(x-y) for x, y in zip(exact, approx)), padding)
        with self.assertRaisesRegex(ValueError, 'uncertain chord'):
            chord._anchor(box(a), box(a))
        with self.assertRaisesRegex(ValueError, 'invalid probability'):
            chord._anchor(((Q(0), Q(1)), *box(a)[1:]), box(b))
        with self.assertRaisesRegex(ValueError, 'distinct'):
            chord._chord(a[0], a[0])

    def test_incomplete_or_malformed_cover_fails_closed(self):
        from io import StringIO
        from unittest.mock import patch

        p = normalize((1, 2, 3, 4, 5, 6, 7))
        q = normalize((2, 4, 3, 7, 6, 5, 1))
        cert = dict(probabilities=tuple(tuple((x, x) for x in shot) for shot in (p, q)),
                    gain=(Q(1, 1000), Q(1, 1000)), region=Q(1, 100000))
        output = StringIO()
        result = chord.cover(((q, q), (p, p)), cert, stream=output)
        self.assertEqual((result['local'], output.getvalue()), (1, 'L\n'))
        with self.assertRaisesRegex(ValueError, 'seven coordinates'):
            chord._near(chord._counts((p, q)), (), Q(1))
        with self.assertRaisesRegex(ValueError, 'enclosure'):
            chord.cover(((p, p), (q, q)), dict(cert, probabilities=((), ())))
        with self.assertRaisesRegex(ValueError, 'tube exceeds'):
            chord.cover(((p, p), (q, q)), cert, padding=cert['region'])
        with patch.object(chord, '_exclude', return_value=False):
            with self.assertRaisesRegex(ValueError, 'unresolved rectangles'):
                chord.cover(((p, q), (p, q)), cert, limit=1)
            with self.assertRaisesRegex(ValueError, 'unresolved point'):
                chord.cover(((q, q), (q, q)), cert)
