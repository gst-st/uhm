"""Independent propositions, physical transitions and controls for activation."""

from itertools import permutations, product


def install(app, arity, pi, arrow, quantify, telescope, substitution, universe):
    def op(name):
        return lambda *args: app(name, *args)

    def over(names, carrier, result):
        return quantify([(name, carrier) for name in names], result)

    tick, live, inv, trap, rank, lt, le, s, m = map(op, (
        'tick', 'live', 'inv', 'trap', 'rank', 'lt', 'le', 's', 'm'))
    large = {'Universe': {'Concrete': 1}}
    pred = arrow('X', universe)
    system = [('X', universe), ('tick', arrow('X', 'X')), ('live', pred)]
    here = pi('i', 'X', arrow(live('i'), m('i')))
    back = pi('i', 'X', arrow(m(tick('i')), m('i')))
    hit = pi('m', pred, arity(here, back, m('x')))
    closed = pi('i', 'X', arrow(trap('i'), trap(tick('i'))))

    def expected_trap():
        silent = quantify([('i', 'X'), ('F', universe)], arity(trap('i'), live('i'), 'F'))
        return telescope(system + [
            ('trap', pred), ('closed', closed), ('silent', silent), ('x', 'X'),
            ('start', trap('x')), ('hit', hit), ('R', universe)
        ], 'R')

    def expected_miss():
        silent = pi('i', 'X', arity(trap('i'), live('i'), 'R'))
        use = pi('trap', arrow('X', large), arity(trap('x'), closed, silent, 'R'))
        return telescope(system + [
            ('x', 'X'), ('R', universe), ('miss', arrow(hit, 'R')), ('use', use)
        ], 'R')

    p = op('p')
    induction = quantify([('p', arrow('N', universe)), ('n', 'N')], arity(
        p('z'), pi('t', 'N', arrow(p('t'), p(s('t')))), p('n')))
    time = [('N', universe), ('z', 'N'), ('s', arrow('N', 'N')), ('ind', induction)]
    invariant = [('inv', pred), ('keep', pi('i', 'X', arrow(inv('i'), inv(tick('i')))))]
    start = [('x', 'X'), ('start', inv('x')), ('n', 'N')]
    family = ('m', arity('X', 'N', universe))
    indices = [('i', 'X'), ('t', 'N')]
    after = m(tick('i'), 't')
    next_count = m('i', s('t'))

    def expected_rank():
        order = arity('N', 'N', universe)
        strict = over('abc', 'N', arity(lt('a', 'b'), le('b', 'c'), lt('a', 'c')))
        floor = quantify([('a', 'N'), ('F', universe)], arrow(lt('a', 'z'), 'F'))
        peel = over('ab', 'N', arrow(lt('a', s('b')), le('a', 'b')))
        drop = lt(rank(tick('i')), rank('i'))
        progress = quantify([('i', 'X'), ('F', universe)], arity(
            inv('i'), arrow(live('i'), 'F'), arrow(drop, 'F'), 'F'))
        return telescope(system + invariant + time + [
            ('le', order), ('lt', order), ('strict', strict), ('floor', floor), ('peel', peel),
            ('rank', arrow('X', 'N')), ('progress', progress)
        ] + start + [
            ('bound', le(rank('x'), 'n')), family,
            ('now', quantify(indices, arrow(live('i'), m('i', 't')))),
            ('back', quantify(indices, arrow(after, next_count)))
        ], m('x', 'n'))

    def expected_recur():
        every = quantify([('u', 'X'), ('m', pred)], arity(inv('u'), here, back, m('u')))
        return telescope(system + invariant + [('hit', every)] + time + start + [
            family, ('stop', pi('i', 'X', arrow(inv('i'), m('i', 'z')))),
            ('skip', quantify(indices, arrow(after, m('i', 't')))),
            ('count', quantify(indices, arity(live('i'), after, next_count)))
        ], m('x', 'n'))

    def expected_word():
        decode, act, route = map(op, ('decode', 'act', 'route'))
        indices = [('a', 'A'), ('j', 'Y')]
        routed = route('a', 'j')
        keep = quantify(indices, arrow(inv('j'), inv(routed)))
        letter = quantify(indices + [('p', pred)], arity(
            inv('j'), p(act('a', decode('j'))), p(decode(routed))))
        advance = quantify([('a', 'A'), ('i', 'X'), ('j', 'Y')], arrow(
            m('i', 'j'), m(act('a', 'i'), routed)))
        run = pi('m', arity('X', 'Y', large), arity(m(decode('seed'), 'seed'), advance, m('x', 'seed')))
        return telescope([
            ('X', universe), ('Y', universe), ('A', universe), ('decode', arrow('Y', 'X')),
            ('act', arity('A', 'X', 'X')), ('route', arity('A', 'Y', 'Y')),
            ('inv', arrow('Y', universe)), ('keep', keep), ('letter', letter),
            ('seed', 'Y'), ('start', inv('seed')), ('x', 'X'), ('run', run)
        ], ('id', 'X', 'x', decode('seed')))

    def expected_propagate():
        def eq(i, j):
            return 'id', 'X', i, j

        def injective(name):
            return over('ij', 'X', arrow(eq(app(name, 'i'), app(name, 'j')), eq('i', 'j')))

        f, d, swap = map(op, ('f', 'd', 'swap'))
        turned = swap('a', 'b', 'i')
        first = over('ab', 'X', substitution('X', 'b', swap('a', 'b', 'a')))
        cases = over('abi', 'X', pi('R', universe, arity(
            arrow(eq('a', 'i'), 'R'), arity(eq('i', 'b'), eq(turned, 'a'), 'R'),
            arrow(eq(turned, 'i'), 'R'), 'R')))
        rule = pi('i', 'X', substitution('X', swap(p('i'), f(p('i')), 'i'), d('i')))
        subst = over('ij', 'X', pi('q', pred, arity(eq('i', 'j'), app('q', 'i'), app('q', 'j'))))
        return telescope([
            ('X', universe), ('p', arrow('X', 'X')), ('f', arrow('X', 'X')), ('d', arrow('X', 'X')),
            ('swap', arity('X', 'X', 'X', 'X')), ('first', first), ('cases', cases), ('rule', rule),
            ('injP', injective('p')), ('injF', injective('f')), ('injD', injective('d')), ('subst', subst),
            ('x', 'X'), ('fixed', eq(p('x'), 'x')),
            ('apart', pi('R', universe, arrow(eq('x', f('x')), 'R')))
        ], eq(p(f('x')), f('x')))

    def expected_stillness():
        def eq(i, j):
            return 'id', 'X', i, j

        def diagonal(i):
            return m(i, i)

        def fixed(i):
            return eq(diagonal(i), i)

        output = m('a', 'i')
        subst = over('ij', 'X', pi('p', pred, arity(eq('i', 'j'), p('i'), p('j'))))
        alternatives = (fixed('a'), eq('i', output), eq('i', 'a'), eq('i', diagonal('a')))
        support = over('ai', 'X', pi('R', universe, arity(
            *(arrow(case, 'R') for case in alternatives), 'R')))
        lossless = over('ij', 'X', arrow(eq(diagonal('i'), diagonal('j')), eq('i', 'j')))
        stable = over('ai', 'X', arity(fixed('a'), fixed('i'), fixed(output)))
        step = over('ai', 'X', arrow(p('i'), p(output)))
        path = pi('p', pred, arity(p('z'), step, p('y')))
        return telescope([
            ('X', universe), ('m', arity('X', 'X', 'X')), ('subst', subst), ('support', support),
            ('lossless', lossless), ('stable', stable), ('z', 'X'), ('rest', fixed('z')),
            ('y', 'X'), ('path', path)
        ], fixed('y'))

    types = {
        'activation_trap': expected_trap,
        'activation_miss': expected_miss,
        'activation_rank': expected_rank,
        'activation_recur': expected_recur,
        'activation_word': expected_word,
        'activation_propagate': expected_propagate,
        'activation_stillness': expected_stillness,
    }
    logic, finite = 'InquiryActivation.vr', 'InquiryActivationControls.vr'
    specs = [
        (logic, 'pi-id', 'activation_trap', None,
         'closed:fn<i:meta X>(trap(i))->trap(tick(i))', 'closed:fn<i:meta X>(trap(tick(i)))->trap(i)'),
        (logic, 'pi-id', 'activation_miss', None, 'back(u,later(m,now,back))', 'later(m,now,back)'),
        (logic, 'pi-id', 'activation_rank', None, 'lt(a,s(b)))->le(a,b)', 'lt(a,s(b)))->le(a,s(b))'),
        (logic, 'pi-id', 'activation_recur', None,
         'live(i),m(tick(i),t))->m(i,s(t))', 'live(i),m(i,t))->m(i,s(t))'),
        (logic, 'pi-id', 'activation_word', None, '->m(act(a,i),route(a,j))', '->m(act(a,i),j)'),
        (logic, 'pi-id', 'activation_propagate', None,
         'q(swap(p(i),f(p(i)),i))', 'q(swap(p(i),f(i),i))'),
        (logic, 'pi-id', 'activation_stillness', None,
         'Path<X>(m(i,i),m(j,j)))->Path<X>(i,j)', 'Path<X>(m(i,i),m(j,j)))->Path<X>(m(i,i),m(j,j))'),
        (finite, 'finite', 'activation_decode', 4, 'bit!=!last', 'bit!=last'),
        (finite, 'finite', 'activation_lift', 32, '(c!=g)==read(c,a)', '(c!=g)==read(c,b)'),
        (finite, 'finite', 'activation_phase', 4, 'let w = !u', 'let w = u'),
        (finite, 'finite', 'activation_contact', 16, 'half(b!=q,e!=p,(f!=q)!=s,g!=q)',
         'half(b!=q,e!=p,f!=q,g!=q)'),
        (finite, 'finite', 'activation_order', 32, '(!two && !three && !four && !six)',
         '(!two && !three && !four && !five && !six)'),
    ]
    return types, specs


def check_controls(source, compact, expect):
    """Bind every verifier input to the stated wiring, then replay raw rows."""
    contracts = []

    def declare(name, args, body, test=False):
        signature = ','.join(f'{arg}:Bool' for arg in args)
        contract = 'ensures result' if test else ''
        contracts.append(f'fn {name}({signature})->Bool {contract} {{ {body} }}')

    def test(name, args, body):
        declare('activation_' + name, args, body, True)

    declare('read', ('bit', 'last'), 'bit!=!last')
    test('decode', 'af', '(read(a,true)==a) && read(f,f) && (read(a,f)==read(!a,!f))')
    declare('half', 'bcde', '((b!=c) && (d!=e)) || ((b==c) && (d==e) && (b!=d))')
    declare('twice', 'abcde',
            '(a && b) || (c && d) || ((a || b) && (c || d)) || (e && (a || b || c || d))')
    swapped = ['(a==read(true,a))'] + [f'(({b}!=g)==read({b},a))' for b in 'bcde']
    test('lift', 'abcde', 'let two = twice(a,b,c,d,e) && twice(!a,!b,!c,!d,!e) && !(((a!=b)!=(c!=d))!=e); '
         'let g = half(b,c,d,e); !two || (' + ' && '.join(swapped) + ')')

    declare('rotate', 'uv', '!u && !v')
    phase = 'uvwxyz'
    update = [f'let {w}=!{u};' for u, w in zip(phase, phase[2:])]
    select = [f'let {k}=rotate({u},{v});' for k, u, v in zip('abcd', phase, phase[1:])]
    test('phase', 'uv', ''.join(update + select) +
         '(y==u) && (z==v) && (a || b || c || d) && !twice(a,b,c,d,false)')

    # All four inputs to a contact are sampled before any output is written.
    wires = {wire: wire for wire in 'abcdefg'}
    checks = []
    for pulse, quartet in zip('pqst', ('acde', 'bdfg', 'acdf', 'befg')):
        inputs = ','.join(wires[i] for i in quartet)
        checks.append(f'({pulse}==half({inputs}))')
        for i in quartet:
            before = wires[i]
            if before != i:
                before = f'({before})'
            wires[i] = f'{before}!={pulse}'
    outputs = [f'(({wires[i]})=={want})'
               for i, want in zip('cebdafg', ('u', '!u', 'v', '!v', 'r', 'g', 'f'))]
    test('contact', ('r', 'x', 'y', 'reverse'),
         'let a=x!=r; let b=!a; let c=y!=r; let d=!c; let e=r; let f=r!=reverse; let g=!f; '
         'let p=x; let q=y; let s=reverse && !(x && y); let t=y==s; '
         'let pulses=' + ' && '.join(checks) + '; let u=(x!=y)!=r; let v=x!=r; '
         'let good=' + ' && '.join(outputs) + '; pulses && (good==(!reverse || (x && y)))')

    # A cycle has a cut at each of its boundaries and none in its interior.
    names = {2: 'two', 3: 'three', 4: 'four', 5: 'five', 6: 'six'}
    lengths = []
    gaps = 'abcde'
    for length, name in names.items():
        blocks = []
        for i in range(7 - length):
            end = i + length - 1
            terms = list(gaps[i-1:i]) + ['!' + gap for gap in gaps[i:end]] + list(gaps[end:end+1])
            block = ' && '.join(terms)
            blocks.append(f'({block})' if length < 6 else block)
        lengths.append(f'let {name}=' + ' || '.join(blocks) + ';')
    divisible = ['(' + ' && '.join('!' + name for k, name in names.items() if n % k) + ')'
                 for n in (4, 5, 6)]
    test('order', gaps, ''.join(lengths) + ' || '.join(divisible))
    expect(compact(source) == compact(''.join(contracts)), 'wrong activation controls')
    check_permutations(expect)
    check_devices(expect)


def contact(row, indices):
    """Raw H with no encoded-state or pulse assumptions."""
    if sum(row[i] for i in indices) != 2:
        return row
    return tuple(bit ^ int(i in indices) for i, bit in enumerate(row))


def check_permutations(expect):
    """Check the six-wire representation on both members of every fibre."""
    def decode(row):
        return tuple(bit ^ (1 - row[-1]) for bit in row[:-1])

    cover = {y for y in product(range(2), repeat=6) if sum(y) == 3}
    rows = {decode(y) for y in cover}
    expect(len(cover) == 20 and len(rows) == 10, 'wrong six-wire cover')
    for y in cover:
        x = decode(y)
        expect(sum(x) == 2 and decode(tuple(1 - b for b in y)) == x, 'wrong decoded weight')
        for omit in range(5):
            swapped = list(y)
            swapped[omit], swapped[5] = swapped[5], swapped[omit]
            quartet = set(range(5)) - {omit}
            expect(contact(x, quartet) == decode(swapped), 'H lift failed')
        for p in permutations(range(5)):
            expect(tuple(x[i] for i in p) == decode(tuple(y[i] for i in p + (5,))), 'route lift failed')

    # Iterate the actual permutations independently of the cycle-length test.
    # Any target has at most six preimages across all times, out of ten rows.
    for p in permutations(range(6)):
        power = tuple(range(6))
        histories = {x: set() for x in rows}
        for _ in range(6):
            for x in rows:
                y = x + (1,)
                histories[decode(tuple(y[i] for i in power))].add(x)
            power = tuple(power[i] for i in p)
            if power == tuple(range(6)):
                break
        else:
            raise ValueError('permutation exceeded six steps')
        expect(all(len(pre) <= 6 < len(rows) for pre in histories.values()), 'static target coverage')


def check_devices(expect):
    """Run both autonomous systems on all 128 starts, without fitted pulses."""
    def encode(r, x, y):
        return x ^ r, 1 ^ x ^ r, y ^ r, 1 ^ y ^ r, r

    def controlled(z):
        a, b, c, d, e, u, v = z
        if u or v:
            a, b, c, d, e = contact(z[:5], (0, 2, 3, 4))
            row = c, d, e, b, a
        else:
            row = c, b, d, e, a
        return row + (v, 1 - u)

    def fixed(z):
        for quartet in ((0, 2, 3, 4), (1, 3, 5, 6), (0, 2, 3, 5), (1, 4, 5, 6)):
            z = contact(z, quartet)
        return tuple(z[i] for i in (2, 4, 1, 3, 0, 5, 6))

    for r, x, y, f in product(range(2), repeat=4):
        z = encode(r, x, y) + (f, 1 - f)
        result = encode(r, x ^ y, x) + (1 - f, f)
        expect((fixed(z) == result) == (f == r or bool(x and y)), 'seven-wire contact failed')

    cube = set(product(range(2), repeat=7))
    goals = {encode(r, x, y) for r, x, y in product(range(2), repeat=3) if x or y}
    expect({fixed(z) for z in cube} == cube, 'seven-wire map loses states')
    expect({controlled(z) for z in cube} == cube, 'phase map loses states')
    for start in cube:
        z = start
        seen = set()
        for _ in range(16):
            seen.add(z[:5])
            z = controlled(z)
        middle = sum(start[:5]) in (2, 3)
        expect(len(seen & goals) == (3 if middle else 0), 'wrong phase coverage')
        expect(not middle or z == start, 'wrong phase return')

        weight = sum(start)
        expect(sum(fixed(start)) == weight, 'seven-wire weight changed')
        if weight in (3, 4):
            z = start
            orbit = set()
            for _ in range(35):
                orbit.add(z)
                z = fixed(z)
            expect(z == start and orbit == {w for w in cube if sum(w) == weight}, 'wrong 35-cycle')
