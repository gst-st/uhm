"""Source contracts and independent orbit counts for raw triple responses."""

from itertools import combinations, combinations_with_replacement, product
from math import comb

LABELS = 'ABCDEFG'
PAIRS = tuple(map(''.join, combinations(LABELS, 2)))
BLOCKS = tuple(map(''.join, combinations(LABELS, 3)))


def logical(app, arity, pi, arrow, quantify, telescope, universe):
    def call(name):
        return lambda *args: app(name, *args)

    def scalars(names):
        return [(n, 'R') for n in names]

    def eq(x, y):
        return ('id', 'R', x, y)

    add, mul, le, A, E, N, P = map(call, ['add', 'mul', 'le', 'A', 'E', 'N', 'P'])
    operation = arity('R', 'R', 'R')
    relation = arity('R', 'R', universe)
    model = [('X', universe), ('R', universe), ('A', arrow('X', universe)),
             ('E', arrow('X', 'R')), ('N', arrow('X', 'R'))]
    witness = [('z', 'X'), ('hz', A('z'))]

    def attained():
        floor = mul('g', N('z'))
        split = eq(E('x'), add(mul('g', N('x')), mul('c', P('x'))))
        inputs = model + [('P', arrow('X', 'R')), ('add', operation), ('mul', operation)]
        inputs += scalars(['g', 'c', 'zero']) + [('gram', pi('x', 'X', arrow(A('x'), split)))]
        inputs += witness + [('kernel', eq(P('z'), 'zero')), ('erase', eq(mul('c', 'zero'), 'zero')),
                             ('unit', eq(add(floor, 'zero'), floor))]
        return telescope(inputs, eq(E('z'), floor))

    def optimal():
        floor = le(mul('h', N('x')), E('x'))
        inputs = model + [('mul', operation), ('le', relation)] + scalars('gh') + witness
        inputs += [('bound', pi('x', 'X', arrow(A('x'), floor))),
                   ('attained', eq(E('z'), mul('g', N('z')))),
                   ('reflect', quantify(scalars('ab'), arrow(
                       le(mul('a', N('z')), mul('b', N('z'))), le('a', 'b')))),
                   ('subst', quantify(scalars('ij') + [('p', arrow('R', universe))],
                                      arity(eq('i', 'j'), app('p', 'i'), app('p', 'j'))))]
        return telescope(inputs, le('h', 'g'))

    def stability():
        trans = quantify(scalars('abc'), arity(le('a', 'b'), le('b', 'c'), le('a', 'c')))
        inputs = [('R', universe), ('le', relation), ('add', operation), ('mul', operation),
                  ('trans', trans)] + scalars('gnesq')
        inputs += [('gain', le(mul('g', 'n'), 'e')), ('positive', le('e', add('e', 's'))),
                   ('fit', le(add('e', 's'), 'q'))]
        return telescope(inputs, le(mul('g', 'n'), 'q'))

    return {'orbit_witness': attained, 'orbit_optimal': optimal, 'variational_stability': stability}


def enum(name, labels):
    return f"type {name} is {' | '.join(labels)};"


def predicate(domain, variable, yes, fallback='false'):
    arms = ','.join(f'{domain}.{item}=>true' for item in yes)
    return f'match {variable} {{ {arms},_=>{fallback} }}'


def contract(head, body):
    return f'fn {head}->Bool\n    ensures result\n{{\n    {body}\n}}'


def incidence_source():
    """Compute common edges by the three edge columns of each row.
    The expected adjacency is independently obtained by one-site replacement.
    """
    rows = [
        '// A triple has three incident pairs. Distinct triples sharing one of\n'
        '// those pairs must differ in exactly one site. The diagonal has three\n'
        '// overlaps. Every other off-diagonal entry in the Gram matrix is zero.',
        enum('Block', BLOCKS),
        'fn common(same:Bool,neighbor:Bool,a:Bool,b:Bool,c:Bool)->Bool {\n'
        '    if same { !neighbor && a && b && c }\n'
        '    else if neighbor { if a { !b && !c } else { b!=c } }\n'
        '    else { !a && !b && !c }\n}',
    ]
    for e in PAIRS:
        yes = [b for b in BLOCKS if all(i in b for i in e)]
        rows.append(f'fn has_{e}(y:Block)->Bool {{ '+predicate('Block', 'y', yes)+' }')
    for x in BLOCKS:
        adj = sorted(''.join(sorted(x.replace(i, j))) for i in x for j in LABELS if j not in x)
        a, b, c = x
        rows.append(contract(f'overlap_{x}(y:Block)',
            'let same = '+predicate('Block', 'y', [x])+';\n    '
            'let neighbor = '+predicate('Block', 'y', adj)+';\n    '
            f'common(same,neighbor,has_{a}{b}(y),has_{a}{c}(y),has_{b}{c}(y))'))
    return '\n\n'.join(rows) + '\n'


def specs():
    file = 'TripleNoise.vr'
    checks = [
        (file, 'pi-id', 'orbit_witness', None, 'rewrite(kernel); ', ''),
        (file, 'pi-id', 'orbit_optimal', None, 'attained,bound(z,hz)', 'attained,attained'),
        (file, 'pi-id', 'variational_stability', None, 'positive,fit', 'gain,fit'),
    ]
    for x in BLOCKS:
        a, b, c = x
        row = f'common(same,neighbor,has_{a}{b}(y),has_{a}{c}(y),has_{b}{c}(y))'
        checks.append(('TripleOverlap.vr','finite','overlap_'+x,35,row,
                       row.replace(f'has_{a}{b}', f'has_{a}{c}')))
    for m in range(1, 7):
        source = f'let c = match s {{ High{m}.'
        checks.append(('TripleOrbit.vr', 'finite', f'cells_{m}', comb(7,m),
                       source, source.replace(' = match', ' = !match')))
    checks += [
        ('TripleOctad.vr', 'finite', 'octad_kernel', 21, 'once(vACE,vADF', 'once(vACE,vACE'),
        ('TripleOctad.vr', 'finite', 'octad_signs', 105, 'usign!=vsign', 'usign==vsign'),
    ]
    checks += [
        ('TripleCubic.vr', 'finite', 'step_correct', 48,
         'let keep = pos(s) || (odd!=lsb(s));', 'let keep = odd!=lsb(s);'),
        ('TripleCubic.vr', 'finite', 'sign_correct', 24,
         'let exact = same && !pos(s);', 'let exact = same;'),
    ]
    for label, rows in cubic_groups():
        term = f'cubic_{label}'
        checks.append(('TripleCubic.vr', 'finite', term, len(rows),
                       cubic_top(label, rows), cubic_top(label, rows, True)))
    return checks


def orbit_source():
    """Group high sets with opposite C,D by how many of A,B are high.
    Native induction checks the canonical enumeration against membership counts.
    """
    rows = [
        '// A,B form the edge. C,D are the two alternative third sites.\n'
        '// For each m the constructors designate all high sets of size m.\n'
        '// A contrast is zero unless exactly one of C and D is high. The three\n'
        '// remaining coefficients have h=0,1,2 high endpoints on the edge.',
    ]
    for m in range(1, 7):
        domain = f'High{m}'
        masks = list(map(''.join, combinations(LABELS, m)))
        rows.append(enum(domain, masks))
        body = []
        for i in 'ABCD':
            yes = [mask for mask in masks if i in mask]
            body.append(f'let {i.lower()} = '+predicate(domain,'s',yes)+';')
        for h in range(3):
            # The three remaining sites E,F,G supply m-1-h high labels.
            # Order is independent of the membership table above.
            if 0 <= m - 1 - h <= 3:
                cell = [''.join(e) + k + ''.join(t) for e in combinations('AB', h)
                        for k in 'CD' for t in combinations('EFG', m - 1 - h)]
                rhs = predicate(domain,'s',cell)
            else:
                rhs = 'false'
            body.append(f'let h{h} = '+rhs+';')
        body.append('if c==d { !h0 && !h1 && !h2 }\n'
                    '    else { (h0==(!a && !b)) && (h1==(a!=b)) && (h2==(a && b)) }')
        rows.append(contract(f'cells_{m}(s:{domain})','\n    '.join(body)))
    return '\n\n'.join(rows)+'\n'


def matchings(axes):
    """All unlabelled perfect matchings, with the lower endpoint first."""
    if not axes:
        yield ()
        return
    a, *others = axes
    for b in others:
        for rest in matchings([x for x in others if x != b]):
            yield ((a,b),)+rest


def octad_source():
    rows = [
        '// Choose one site from each of AB, CD, EF. Its sign is the parity\n'
        '// of the upper choices. No repeated edge within either colour class\n'
        '// is allowed. The same incidence occurs in both classes.',
        enum('Edge', PAIRS),
        'fn once(a:Bool,b:Bool,c:Bool,d:Bool)->Bool {\n'
        '    if a { !b && !c && !d } else if b { !c && !d } else { c!=d }\n}',
    ]
    vertices = [''.join(t) for t in product('AB','CD','EF')]
    body = []
    for b in vertices:
        body.append(f'let v{b} = '+predicate('Edge', 'e', map(''.join,combinations(b,2)))+';')
    cross = [p for p in PAIRS if 'G' not in p and p not in ('AB','CD','EF')]
    body.append('let cross = '+predicate('Edge', 'e', cross)+';')
    even, odd = [[f'v{b}' for b in vertices if sum(i in 'BDF' for i in b)%2==h] for h in (0,1)]
    body.append('if cross { once('+','.join(even)+') && once('+','.join(odd)+') }\n'
                '    else { !('+' || '.join('v'+b for b in vertices)+') }')
    rows.append(contract('octad_kernel(e:Edge)', '\n    '.join(body)))
    rows.append('// Remove one of seven sites. A matching uses the six survivor\n'
                '// positions, in increasing order. For a specified triple, a\n'
                '// nonzero entry requires exactly one endpoint in every pair.\n'
                '// With ABC and ABD both present, the signs must be opposite.')
    rows.append(enum('Omit', LABELS))
    mats = list(matchings('ABCDEF'))
    names = ['_'.join(map(''.join,m)) for m in mats]
    rows.append(enum('Matching', names))
    # A matching chooses one label from each ordered pair. The names in
    # 'Matching' refer to *positions*, independent of the omitted label.
    body = [
        'let first = '+predicate('Omit','o','DEFG')+';',
        'let both = '+predicate('Omit','o','EFG')+';',
    ]
    for label, selected in [('u','ABC'),('v','ABD')]:
        for edge in range(3):
            for endpoint in range(2):
                yes = [name for name,m in zip(names,mats) if m[edge][endpoint] in selected]
                rhs = predicate('Matching','t',yes) if len(yes) not in (0,15) else str(bool(yes)).lower()
                body.append(f'let {label}{edge}{endpoint} = {rhs};')
        body.append(f'let {label} = '+ ' && '.join(
            f'({label}{j}0!={label}{j}1)' for j in range(3))+';')
        body.append(f'let {label}sign = ({label}01!={label}11)!={label}21;')
    # Independently index matchings with the first three labels all in
    # different pairs. The first three partners then permute D,E,F.
    perms = [name for name,m in zip(names,mats) if [a for a,_ in m]==list('ABC')]
    flip = [name for name in perms if 'CD' in name]
    body += [
        'let perm = '+predicate('Matching','t',perms)+';',
        'let flip = '+predicate('Matching','t',flip)+';',
        '((first && u)==(first && perm)) &&\n'
        '    ((both && u && v)==(both && flip)) &&\n'
        '    (!(both && u && v) || usign!=vsign)',
    ]
    rows.append(contract('octad_signs(o:Omit,t:Matching)','\n    '.join(body)))
    return '\n\n'.join(rows)+'\n'


def check_counts(root, expect):
    """Validate finite source and transfer counts to arbitrary high labels.

    The following integer matrix calculations are host checks, separate from
    the Verum obligations. They use vertex sets rather than generated functions.
    """
    for path, source in [('TripleOverlap.vr',incidence_source),
                         ('TripleOrbit.vr',orbit_source), ('TripleOctad.vr',octad_source)]:
        expect((root/path).read_text() == source(), f'unexpected {path} certificate')

    sites = set(range(7))
    pairs = [set(e) for e in combinations(range(7), 2)]
    blocks = [set(b) for b in combinations(range(7), 3)]
    D = [[int(e <= b) for b in blocks] for e in pairs]
    for i, b in enumerate(blocks):
        for j, d in enumerate(blocks):
            inner = sum(row[i] * row[j] for row in D)
            expect(inner == comb(len(b & d), 2), 'incorrect incidence overlap')
    # D Dᵀ = 3I + Cᵀ C (C vertex-pair incidence), hence full row rank.
    for i, e in enumerate(pairs):
        for j, f in enumerate(pairs):
            expect(sum(a*b for a,b in zip(D[i],D[j])) == 3*(i == j)+len(e & f),
                   'incorrect pair Gram identity')

    # Reconstruct the alternating cube by selecting one element of each
    # pair. Check signs and pair-kernel membership on all labelled cuts.
    vectors = []
    for missing in range(7):
        for matching in matchings(sorted(sites-{missing})):
            def sign(block):
                if any(len(block.intersection(pair)) != 1 for pair in matching):
                    return 0
                return (-1)**sum(b in block for _,b in matching)
            z = [sign(block) for block in blocks]
            expect(sum(x*x for x in z) == 8, 'wrong octad norm')
            for row in D:
                expect(sum(a*b for a,b in zip(row,z)) == 0, 'wrong octad cancellation')
            vectors.append(z)
    expect(len(vectors) == 105, 'incomplete octad orbit')
    S = [[sum(z[i]*z[j] for z in vectors) for j in range(35)] for i in range(35)]
    # S/60 is a symmetric projector of rank 14 with image in ker D.
    expect(sum(S[i][i] for i in range(35)) == 60*14, 'wrong projector trace')
    for i, b in enumerate(blocks):
        for j, d in enumerate(blocks):
            expect(sum(a*c for a,c in zip(S[i],S[j])) == 60*S[i][j], 'projector not idempotent')
            if b == d:
                expect(S[i][j] == 24, 'wrong diagonal')
            elif len(b & d) == 2:
                expect(S[i][j] == -6, 'wrong sign or multiplicity')

    # Count both orientations of the unequal alternatives. When they
    # agree, the corresponding response difference is zero identically.
    counts = []
    for m in range(1,7):
        masks = [set(p) for p in combinations(sites,m)]
        expected = [2*comb(2,h)*comb(3,m-1-h) if 0 <= m-1-h <= 3 else 0 for h in range(3)]
        for e in pairs:
            for k, ell in combinations(sites-e, 2):
                observed = [0]*3
                for p in masks:
                    if (k in p) != (ell in p):
                        observed[len(e&p)] += 1
                expect(observed == expected, 'incorrect two-level contrast count')
        counts.append(expected)
    cubic = check_cubic(root, expect)
    return {'cubic': cubic, 'high_set_sizes': list(range(1,7)), 'mixed_counts_by_edge_high_count': counts,
            'octads': len(vectors), 'squared_norm': 8, 'projector_scale': 60,
            'diagonal': 24, 'overlap_two': -6, 'rank': 14}


def cubic_terms(abc):
    """At most three contributions to coefficient [gₐ g_b g_c].

    Write u=g₄, t=Σ(i+1)gᵢ, r=t−5u, U=24t²−ΣA, V=24t²−ΣB.
    The global cubic is rU+5uV. Compute each quadratic coefficient by
    counting sites up to its gap, independent of sparse polynomial algebra.
    """
    from triple_ceiling import MAJORANTS
    pairs = list(combinations_with_replacement(range(4), 2))
    terms = []
    for i in sorted(set(abc)):
        remainder = list(abc)
        remainder.remove(i)
        j, k = remainder
        residual = 24*(j+1)*(k+1)*(1+(j != k))
        for q in combinations(range(7), 4):
            s = sum(x <= j for x in q)
            t = sum(x <= k for x in q)
            if not s:
                continue
            m = sum(x < 5 for x in q)-1
            coeff = MAJORANTS[m-1][int(i == 4)][pairs.index((s-1, t-1))]
            # Two different gaps in the same local coordinate meet twice
            # in its square. Different local coordinates occur only once.
            residual -= coeff*(1+(j != k and s == t))
        terms.append((i+1)*residual)
    return terms + [0]*(3-len(terms))


def cubic_name(abc):
    return ''.join(LABELS[i] for i in abc)


def cubic_groups():
    # Bound the size of each closed native judgment by grouping the 84
    # monomials in lexicographic order. Each case checks an entire cubic.
    rows = list(combinations_with_replacement(range(7),3))
    for i in range(0, len(rows), 14):
        yield cubic_name(rows[i]), rows[i:i+14]


def bit_column(label, rows, values, bit, operand):
    yes = [cubic_name(row) for row, terms in zip(rows, values) if terms[operand] & (1 << bit)]
    if len(yes) in (0, len(rows)):
        return str(bool(yes)).lower()
    return predicate('G'+label,'m',yes)


def cubic_top(label, rows, mutate=False):
    values = [cubic_terms(row) for row in rows]
    if mutate:
        # A changed sign bit subtracts 32768, with the other 47 input
        # bits left untouched. This must invalidate the positive floor.
        next(v for v in values if v[2] >= 0)[2] ^= 1 << 15
    bits = [bit_column(label,rows,values,15,i) for i in range(3)]
    return f'let top_{label} = ones('+','.join(bits)+');'


def cubic_inputs():
    lines = ['// Canonical signed summands, indexed by multisets of gaps A through G.']
    for label, rows in cubic_groups():
        values = [cubic_terms(row) for row in rows]
        if any(not -(1<<15) <= v < (1<<15) for row in values for v in row):
            raise ValueError('signed contribution needs more than 16 bits')
        lines += ['', enum('G'+label, map(cubic_name, rows)), '']
        for row, terms in zip(rows,values):
            lines.append(f'// {cubic_name(row)}: '+', '.join(map(str,terms)))
        body = ['let x0 = State.Z0;']
        for bit in range(15):
            inputs = [bit_column(label,rows,values,bit,i) for i in range(3)]
            body += [f'let x{bit+1} = bit_step(x{bit},ones('+','.join(inputs)+'));']
        body += [cubic_top(label,rows), f'let x16 = bit_step(x15,top_{label});']
        # The only allowed zeros are E²g_i where g_i ≤ E in index order.
        # This strengthens the sign test and includes strict pure cubes.
        zeros = [cubic_name(row) for row in rows if row[1:] == (4,4)]
        mode = 'Check.Positive'
        if zeros:
            mode = 'if '+predicate('G'+label,'m',zeros)+' { Check.Zero } else { Check.Positive }'
        body += [f'accept(x16,top_{label},{mode})']
        lines.append(contract(f'cubic_{label}(m:G{label})','\n    '.join(body)))
    return '\n'.join(lines)+'\n'


def check_cubic(root, expect):
    from triple_ceiling import global_residual, MAJORANTS
    residual = global_residual(MAJORANTS)
    source = (root/'TripleCubic.vr').read_text()
    expect(source.endswith(cubic_inputs()), 'signed input wires differ from the gap expansions')
    # Each input word is range-checked by cubic_inputs. The native source
    # sums its bits and checks the sign without a supplied residual. Compare
    # the input expansion here to the separate sparse polynomial calculation.
    actual = {abc: sum(cubic_terms(abc)) for _,rows in cubic_groups() for abc in rows}
    expect(len(actual) == 84 and set(residual) <= set(actual), 'missing cubic coefficient')
    expect(all(v == residual.get(k,0) for k,v in actual.items()), 'wrong signed input terms')
    expect(all(v == 0 if k[1:] == (4,4) else v > 0 for k,v in actual.items()),
           'wrong cubic strictness pattern')
    return dict(monomials=len(actual), positive=sum(v > 0 for v in actual.values()),
                minimum_positive=min(v for v in actual.values() if v > 0))
