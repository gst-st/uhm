"""Independent propositions and a finite Verum certificate for the 35-row minor."""

from fractions import Fraction
from itertools import combinations, permutations

FIELD = 7
LABELS = range(1, 8)
TRIPLES = tuple(combinations(LABELS, 3))
PAIRS = tuple(combinations(LABELS, 2))
ROWS = tuple(('P', ij) for ij in PAIRS) + tuple(('Q', ij) for ij in PAIRS
                                                if max(ij) < 7 and ij != (5, 6))
P = dict(zip(LABELS, (1, 2, 3, 4, 5, 6, 7)))
Q = dict(zip(LABELS, (1, 3, 2, 6, 4, 7, 5)))


def minor_entry(row, block):
    """Clear the two denominators in each column over Z before reducing."""
    probe, pair = row
    if not set(pair).issubset(block):
        return 0
    other = Q if probe == 'P' else P
    return sum(other[i] for i in block)


def candidate_inverse(matrix):
    """Untrusted certificate producer. Verum checks the product, not this algorithm."""
    n = len(matrix)
    work = [[x % FIELD for x in row] + [int(i == j) for j in range(n)]
            for i, row in enumerate(matrix)]
    for i in range(n):
        pivot = next(j for j in range(i, n) if work[j][i])
        work[pivot], work[i] = work[i], work[pivot]
        inv = pow(work[i][i], -1, FIELD)
        work[i] = [(v * inv) % FIELD for v in work[i]]
        for j in range(n):
            if i != j:
                work[j] = [(x - work[j][i] * y) % FIELD for x, y in zip(work[j], work[i])]
    return [row[n:] for row in work]


def label(index):
    return ''.join(map(str, index))


def entry_source(row):
    """One exhaustive proof obligation per row, with a nonzero-coefficient mutation."""
    probe, pair = row
    column = probe + label(pair)
    lines = [f'fn minor_{column}(c:Col)->Bool', '    ensures result', '{',
             f'    let diagonal = match c {{ Col.{column}=>true,_=>false }};']
    prev = 'R.N0'
    for block in TRIPLES:
        k = minor_entry(row, block) % FIELD
        if k:
            prior = prev
            step = f'add{k}({prior},w{label(block)}(c))'
            prev = 'v' + label(block)
            lines.append(f'    let {prev} = {step};')
    lines += [f'    accept(diagonal,{prev})', '}']
    # Distinct contexts keep the mutation local even where two rows share a term.
    tail = '\n'.join(lines[-3:])
    mutation = tail.replace(step, prior)
    return '\n'.join(lines), tail, mutation


def rank_source():
    """Bind each Verum statement to the two preparations and to modular arithmetic."""
    matrix = [[minor_entry(row, block) for block in TRIPLES] for row in ROWS]
    inverse = candidate_inverse(matrix)
    columns = [probe + label(pair) for probe, pair in ROWS]
    lines = [
        '// Produced by triple_contracts.rank_source. Each obligation proves a row of',
        '// C D = I modulo seven for the integer minor C after clearing columns.',
        '// Col names the 21 P pairs and the 14 Q pairs. wXYZ is row XYZ of D.',
        '// addK(a,b) = a + K b. No division in this finite calculation.',
        'type Col is ' + ' | '.join(columns) + ';',
        'type R is ' + ' | '.join(f'N{i}' for i in range(FIELD)) + ';',
        'fn accept(diagonal:Bool,x:R)->Bool {',
        '    match x { R.N0=>!diagonal,R.N1=>diagonal,_=>false }',
        '}',
    ]
    for k in range(1, FIELD):
        lines += ['', f'fn add{k}(a:R,b:R)->R {{', '    match b {']
        for b in range(FIELD):
            vals = ','.join(f'R.N{a}=>R.N{(a + k*b) % FIELD}' for a in range(FIELD))
            lines.append(f'        R.N{b}=>match a {{ {vals} }}' + (',' if b + 1 < FIELD else ''))
        lines += ['    }', '}']
    for block, values in zip(TRIPLES, inverse):
        vals = [f'Col.{col}=>R.N{v}' for col, v in zip(columns, values)]
        lines += ['', f'fn w{label(block)}(c:Col)->R {{', '    match c {',
                  ',\n'.join('        ' + ','.join(vals[i:i+7]) for i in range(0, len(vals), 7)),
                  '    }', '}']
    for row in ROWS:
        lines += ['', entry_source(row)[0]]
    return '\n'.join(lines) + '\n'


def check_minor(source, expect):
    """Check the bridge from rational measurements to the modular certificate.

    Only the cleared integer matrix is reduced modulo seven. In particular we
    never invert a block mass (possibly zero mod seven) in that field.
    """
    from triple_inverse import scaled_inverse

    p = [Fraction(i, 28) for i in range(1, 8)]
    q = [Fraction(i, 28) for i in (1, 3, 2, 6, 4, 7, 5)]
    blocks = list(combinations(range(7), 3))
    s, t = ([sum(x[i] for i in b) for b in blocks] for x in (p, q))
    rows = [(mass, edge) for mass, edges in
            ((s, combinations(range(7), 2)), (t, list(combinations(range(6), 2))[:-1]))
            for edge in edges]
    cleared = [[28 * s[j] * t[j] / mass[j] if i in b and k in b else 0
                for j, b in enumerate(blocks)] for mass, (i, k) in rows]
    matrix = [[minor_entry(row, b) for b in TRIPLES] for row in ROWS]
    expect(len(blocks) == len(rows) == 35 and cleared == matrix,
           'column clearing does not match the two preparations')
    expect(source == rank_source(), 'wrong triple minor or certificate')
    # The independently generated integral left inverse for Lean and the
    # modular right inverse for Verum must agree on all 1,225 entries.
    scale, left = scaled_inverse()
    unit = pow(scale, -1, FIELD)
    expect(candidate_inverse(matrix) == [[(unit * x) % FIELD for x in row] for row in left],
           'integral and modular certificates disagree')


def install(app, arity, pi, arrow, telescope, universe):
    def eq(carrier, left, right):
        return 'id', carrier, left, right

    valid = lambda w: app('A', w)
    first = lambda w: app('f', w)

    def statement(adaptive):
        inputs = [(name, universe) for name in ('WXYP' if adaptive else 'WXY')]
        inputs += [('A', arrow('W', universe)), ('f', arrow('W', 'X'))]
        if adaptive:
            inputs += [('g', arity('P', 'W', 'Y')), ('choose', arrow('X', 'P'))]
            second = lambda w: app('g', app('choose', first(w)), w)
        else:
            inputs.append(('g', arrow('W', 'Y')))
            second = lambda w: app('g', w)
        law = pi('w', 'W', arrow(valid('w'), eq('W', 'w', app('recover', first('w'), second('w')))))
        inputs += [('recover', arity('X', 'Y', 'W')), ('law', law)]
        if adaptive:
            inputs.append(('c', 'X'))
        inputs += [('u', 'W'), ('v', 'W'), ('hu', valid('u')), ('hv', valid('v'))]
        if adaptive:
            at = lambda w: app('g', app('choose', 'c'), w)
            inputs += [('center', eq('X', first('u'), 'c')), ('rival', eq('X', first('v'), 'c')),
                       ('blind', eq('Y', at('u'), at('v')))]
        else:
            inputs += [('first', eq('X', first('u'), first('v'))),
                       ('second', eq('Y', second('u'), second('v')))]
        return telescope(inputs, eq('W', 'u', 'v'))

    types = {'triple_identifiable': lambda: statement(False),
             'triple_adaptive_obstruction': lambda: statement(True)}
    logical = 'TripleIdentifiability.vr'
    specs = [
        (logical, 'pi-id', 'triple_identifiable', None, 'rewrite(second); reflexivity', 'reflexivity'),
        (logical, 'pi-id', 'triple_adaptive_obstruction', None, 'rewrite(rival); rewrite(blind)',
         'rewrite(rival)'),
        ('TripleOrientation.vr', 'finite', 'triple_orientation', 105,
         '(triple!=unsorted)==(pair!=odd_rank(r))', 'triple==(pair!=odd_rank(r))'),
    ]
    for row in ROWS:
        _, old, new = entry_source(row)
        specs.append(('TripleMinor.vr', 'finite', 'minor_' + row[0] + label(row[1]), len(ROWS), old, new))
    for degree in range(4):
        left, right = moment_terms(degree)
        def parity(term):
            return 'let reverse = odd(' + ','.join(term) + ');'
        specs.append(('TripleMoments.vr', 'finite', f'moment_{degree}', 60, parity(right), parity(left)))
    return types, specs


def moment_terms(degree):
    """A determinant monomial has site tuple (x,a,b,c,d) of powers (m,0,1,2,3).
    Pick the two sites of power m without ordering, then assign the other
    three bijectively. Exchanging the two sites pairs all 120 summands.
    """
    def assign(x, y):
        tail = list('rst')
        tail.insert(degree, y)
        return (x, *tail)

    return assign('x', 'y'), assign('y', 'x')


def moment_source():
    sites = 'ABCDE'
    pairs = list(combinations(sites, 2))
    tails = list(permutations('RST'))
    lines = [
        '// Columns of the five-row alternant have powers (m,0,1,2,3).',
        '// Pick the unordered pair of sites carrying the repeated power m,',
        '// then a bijection of the remaining three sites to the other powers.',
        '// Each case compares the two possible orders of the repeated sites.',
        'type Site is ' + ' | '.join(sites) + ';',
        'type Duo is ' + ' | '.join(map(label, pairs)) + ';',
        'type Tail is ' + ' | '.join(map(label, tails)) + ';',
        '',
        'fn greater(x:Site,y:Site)->Bool {',
        '    match x {',
    ]
    for i, x in enumerate(sites):
        prefix = ','.join(f'Site.{y}=>true' for y in sites[:i])
        gt = f'match y {{ {prefix},_=>false }}' if prefix else 'false'
        lines.append(f'        Site.{x}=>{gt}' + (',' if x != sites[-1] else ''))
    inv = [f'greater({i},{j})' for i, j in combinations('abcde', 2)]
    lines += ['    }', '}', '',
              'fn odd(a:Site,b:Site,c:Site,d:Site,e:Site)->Bool {',
              f'    let v0 = {inv[0]};']
    lines += [f'    let v{i} = v{i-1} != {inv[i]};' for i in range(1, len(inv))]
    lines += ['    v9', '}']
    for i, name in enumerate(('low', 'high', 'one', 'two', 'three')):
        vals = []
        for pair in pairs:
            suite = pair + tuple(s for s in sites if s not in pair)
            vals.append(f'Duo.{label(pair)}=>Site.{suite[i]}')
        lines += ['', f'fn {name}(p:Duo)->Site {{', '    match p {',
                  '        ' + ','.join(vals[:5]) + ',', '        ' + ','.join(vals[5:]),
                  '    }', '}']
    for j, name in enumerate(('first', 'second', 'third')):
        vals = [f'Tail.{label(t)}=>{t[j].lower()}' for t in tails]
        lines += ['', f'fn {name}(order:Tail,r:Site,s:Site,t:Site)->Site {{',
                  '    match order { ' + ','.join(vals) + ' }', '}']
    for degree in range(4):
        left, right = moment_terms(degree)
        lines += ['', f'fn moment_{degree}(p:Duo,order:Tail)->Bool', '    ensures result', '{',
                  '    let x = low(p);', '    let y = high(p);', '    let a = one(p);',
                  '    let b = two(p);', '    let c = three(p);',
                  '    let r = first(order,a,b,c);', '    let s = second(order,a,b,c);',
                  '    let t = third(order,a,b,c);',
                  '    let forward = odd(' + ','.join(left) + ');',
                  '    let reverse = odd(' + ','.join(right) + ');',
                  '    forward != reverse', '}']
    return '\n'.join(lines) + '\n'


def check_moments(source, expect):
    """Ensure exact slot coverage and equal monomials independently of parity."""
    expect(source == moment_source(), 'wrong alternant terms or parity test')
    sites = tuple(range(5))
    all_assignments = set(permutations(sites))
    for degree in range(4):
        exponents = (degree, 0, 1, 2, 3)
        seen = set()
        for pair in combinations(sites, 2):
            for tail in permutations(set(sites) - set(pair)):
                row = dict(zip('xyrst', (*pair, *tail)))
                a, b = (tuple(row[k] for k in term) for term in moment_terms(degree))
                expect(sorted(zip(a, exponents)) == sorted(zip(b, exponents)),
                       'different monomials paired')
                seen.update((a, b))
        expect(seen == all_assignments, 'incomplete alternant expansion')


def orientation_source():
    """Cofactor signs before and after moving a pair to the front."""
    axes = 'ABCDEFG'
    positions = 'ABCDE'
    pairs = list(combinations(axes, 2))

    def table(name, rows):
        return [f'fn {name}(e:Edge)->Axis {{', '    match e {',
                ',\n'.join('        ' + ','.join(rows[i:i+7]) for i in range(0, len(rows), 7)),
                '    }', '}', '']

    lines = [
        '// Moving the three increasing axes of B to the front costs',
        '// sum(B)-3 transpositions in zero-based labelling. For a pair',
        '// E this costs sum(E)-1. Factor out the pair sign to obtain',
        '// the alternating five-term cofactor signs for every edge.',
        'type Edge is ' + ' | '.join(map(label, pairs)) + ';',
        'type Axis is ' + ' | '.join(axes) + ';',
        'type Rank is ' + ' | '.join(positions) + ';',
        '',
        'fn below(x:Axis,y:Axis)->Bool {',
        '    match y {',
    ]
    for i, y in enumerate(axes):
        prefix = ','.join(f'Axis.{x}=>true' for x in axes[:i])
        lt = f'match x {{ {prefix},_=>false }}' if prefix else 'false'
        lines.append(f'        Axis.{y}=>{lt}' + (',' if y != axes[-1] else ''))
    lines += ['    }', '}', '',
              'fn odd_axis(x:Axis)->Bool {',
              '    match x { Axis.B=>true,Axis.D=>true,Axis.F=>true,_=>false }', '}',
              'fn odd_rank(r:Rank)->Bool {',
              '    match r { Rank.B=>true,Rank.D=>true,_=>false }', '}', '']
    for n, name in enumerate(('first', 'second', 'out_A', 'out_B', 'out_C', 'out_D', 'out_E')):
        entries = []
        for edge in pairs:
            by_role = edge + tuple(i for i in axes if i not in edge)
            entries.append(f'Edge.{label(edge)}=>Axis.{by_role[n]}')
        lines += table(name, entries)
    lines += [
        'fn triple_orientation(e:Edge,r:Rank)->Bool',
        '    ensures result',
        '{',
        '    let i = first(e);',
        '    let j = second(e);',
        '    let k = match r { ' + ','.join(f'Rank.{r}=>out_{r}(e)' for r in positions) + ' };',
        '    let pair = !(odd_axis(i)!=odd_axis(j));',
        '    let triple = pair!=odd_axis(k);',
        '    let unsorted = below(k,i)!=below(k,j);',
        '    (triple!=unsorted)==(pair!=odd_rank(r))',
        '}',
    ]
    return '\n'.join(lines) + '\n'
