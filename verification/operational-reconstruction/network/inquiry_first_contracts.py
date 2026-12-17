"""Independent propositions and finite controls for the first change."""

from itertools import product


def install(app, arity, pi, arrow, quantify, telescope, substitution, universe):
    def op(name):
        return lambda *args: app(name, *args)

    def eq(carrier, lhs, rhs):
        return 'id', carrier, lhs, rhs

    def neg(prop):
        return pi('F', universe, arrow(prop, 'F'))

    def over(names, prop):
        return quantify([(name, 'X') for name in names], prop)

    d, read, h, prev, m, p = map(op, ('d', 'read', 'h', 'prev', 'm', 'p'))
    pred = arrow('X', universe)
    system = [('X', universe), ('d', arrow('X', 'X'))]
    subst = over('ij', pi('p', pred, arity(eq('X', 'i', 'j'), p('i'), p('j'))))
    dynamics = system + [('subst', subst)]
    observation = [('Y', universe), ('read', arrow('X', 'Y'))]

    def run(carrier, step, start, end):
        advance = pi('i', carrier, arrow(m('i'), m(step('i'))))
        return pi('m', arrow(carrier, universe), arity(m(start), advance, m(end)))

    def fixed(x):
        return eq('X', d(x), x)

    def silent(i, j):
        return eq('Y', read(i), read(j))

    orbit = [('x', 'X'), ('y', 'X'), ('run', run('X', d, 'x', 'y'))]

    def expected_fixed():
        return telescope(dynamics + orbit + [('fixed', fixed('x'))], eq('X', 'y', 'x'))

    def expected_departure():
        return telescope(dynamics + observation + orbit + [
            ('apart', neg(silent('y', 'x'))), ('R', universe), ('still', fixed('x'))
        ], 'R')

    def expected_predecessor():
        law = pi('i', 'T', substitution('X', d(h(prev('i'))), h('i')))
        return telescope(dynamics + [
            ('T', universe), ('prev', arrow('T', 'T')), ('h', arrow('T', 'X')),
            ('law', law), ('t', 'T'), ('y', 'T'), ('past', run('T', prev, 't', 'y')),
            ('changed', neg(fixed(h('t')))), ('R', universe), ('quiet', fixed(h('y')))
        ], 'R')

    # A continuation advances both states. The first-change fold has
    # only one state and insists on equality at every skipped edge.
    pair = arity('X', 'X', universe)
    hit = over('ij', arrow(neg(silent('i', 'j')), p('i', 'j')))
    back = over('ij', arrow(p(d('i'), d('j')), p('i', 'j')))
    now = over('i', arrow(neg(silent('i', d('i'))), m('i')))
    delay = over('i', arity(silent('i', d('i')), m(d('i')), m('i')))
    adjacent = p('x', d('x'))

    def expected_detect():
        same = eq('Y', 'a', 'b')
        decide = quantify([('a', 'Y'), ('b', 'Y'), ('R', universe)], arity(
            arrow(same, 'R'), arrow(neg(same), 'R'), 'R'))
        different = pi('p', pair, arity(hit, back, adjacent))
        return telescope(dynamics + observation + [
            ('decide', decide), ('x', 'X'), ('different', different),
            ('m', pred), ('now', now), ('delay', delay)
        ], m('x'))

    def expected_reveal():
        first = pi('m', pred, arity(now, delay, m('x')))
        return telescope(system + observation + [
            ('x', 'X'), ('first', first), ('p', pair), ('hit', hit), ('back', back)
        ], adjacent)

    rel, a, rho, same = map(op, ('rel', 'a', 'rho', 'same'))
    trans = over('ijk', arity(rel('i', 'j'), rel('j', 'k'), rel('i', 'k')))
    congr = over('ijuv', arity(rel('i', 'u'), rel('j', 'v'), rel(m('i', 'j'), m('u', 'v'))))
    algebra = [('X', universe), ('m', arity('X', 'X', 'X')), ('rel', pair),
               ('trans', trans), ('congr', congr)]
    seed = [('s', 'X'), ('base', rel('s', 's'))]
    idle = rel(m('s', 's'), 's')

    def generated(y):
        combine = over('ij', arity(p('i'), p('j'), p(m('i', 'j'))))
        return pi('p', pred, arity(p('s'), combine, p(y)))

    def expected_generated():
        return telescope(algebra + seed + [
            ('idle', idle), ('y', 'X'), ('term', generated('y'))
        ], rel('y', 's'))

    def expected_activation():
        sym = over('ij', arrow(rel('i', 'j'), rel('j', 'i')))
        respect = over('ij', arrow(rel('i', 'j'), same(rho('i'), rho('j'))))
        return telescope(algebra + [('sym', sym)] + seed + [
            ('a', arrow('X', 'X')), ('x', 'X'),
            ('before', generated('x')), ('after', generated(a('x'))),
            ('Y', universe), ('rho', arrow('X', 'Y')), ('same', arity('Y', 'Y', universe)),
            ('respect', respect), ('changed', neg(same(rho(a('x')), rho('x')))),
            ('R', universe), ('fixed', idle)
        ], 'R')

    def expected_square():
        twice = m('a', m('a', 'x'))
        return telescope([
            ('X', universe), ('m', arity('X', 'X', 'X')), ('subst', subst),
            ('a', 'X'), ('x', 'X'), ('square', eq('X', m(m('a', 'a'), 'x'), twice)),
            ('apart', neg(eq('X', m('a', 'x'), twice))),
            ('R', universe), ('fixed', eq('X', m('a', 'a'), 'a'))
        ], 'R')

    def expected_escape():
        mono = over('ij', arrow(rel('i', 'j'), rel(d('i'), d('j'))))
        return telescope(system + [
            ('rel', pair), ('trans', trans), ('mono', mono),
            ('a', 'X'), ('x', 'X'), ('y', 'X'), ('base', rel('a', 'x')),
            ('run', run('X', d, 'x', 'y')), ('outside', neg(rel('a', 'y'))),
            ('R', universe), ('back', rel('a', d('a')))
        ], 'R')

    types = {
        'first_escape': expected_escape,
        'first_square': expected_square,
        'first_fixed': expected_fixed,
        'first_departure': expected_departure,
        'first_predecessor': expected_predecessor,
        'first_detect': expected_detect,
        'first_reveal': expected_reveal,
        'first_generated': expected_generated,
        'first_activation': expected_activation,
    }
    logic, finite = 'InquiryFirst.vr', 'InquiryFirstControls.vr'
    specs = [
        (logic, 'pi-id', 'first_fixed', None,
         'fixed:Path<X>(d(x),x)', 'fixed:Path<X>(d(d(x)),x)'),
        (logic, 'pi-id', 'first_departure', None,
         'still:Path<X>(d(x),x)', 'still:Path<Y>(read(d(x)),read(x))'),
        (logic, 'pi-id', 'first_predecessor', None,
         'p(d(h(prev(i)))))->p(h(i))', 'p(d(h(i))))->p(h(prev(i)))'),
        (logic, 'pi-id', 'first_detect', None,
         'delay:fn<i:meta X>(Path<Y>(read(i),read(d(i)))', 'delay:fn<i:meta X>(Path<X>(i,d(i))'),
        (logic, 'pi-id', 'first_reveal', None, '->p(i,j)):p(x,d(x))', '->p(i,j)):p(x,x)'),
        (logic, 'pi-id', 'first_generated', None, 'idle:rel(m(s,s),s)', 'idle:rel(s,s)'),
        (logic, 'pi-id', 'first_activation', None, '->p(m(i,j)))->p(a(x))', '->p(m(i,j)))->p(x)'),
        (logic, 'pi-id', 'first_square', None,
         'square:Path<X>(m(m(a,a),x),m(a,m(a,x)))', 'square:Path<X>(m(a,x),m(a,x))'),
        (logic, 'pi-id', 'first_escape', None, 'back:rel(a,d(a))', 'back:rel(d(a),a)'),
        (finite, 'finite', 'first_delay', 4, 'one==b', 'one==a'),
        (finite, 'finite', 'first_unstable', 2, 'b!=x', 'b==x'),
        (finite, 'finite', 'first_outside', 2, 'act(true,x)', 'act(false,x)'),
        (finite, 'finite', 'first_threshold', 16, 'let high = u && v && right', 'let high = u && v && left'),
    ]
    return types, specs


def check_controls(source, compact, expect):
    """Pin all finite declarations, including the auxiliary operations."""
    contracts = []

    def declare(name, args, body):
        signature = ','.join(f'{arg}:Bool' for arg in args)
        check = 'ensures result' if name.startswith('first_') else ''
        contracts.append(f'fn {name}({signature})->Bool {check} {{ {body} }}')

    # Apply the shift to consecutive pairs and compare adjacent outputs.
    bits = 'abcde'
    advance = [f'let {c}=!{a};' for a, c in zip(bits, bits[2:])]
    readings = [f'({a} && {b})' for a, b in zip(bits, bits[1:])]
    edges = [f'let {name}={u}!={v};'
             for name, u, v in zip(('one', 'two', 'three'), readings, readings[1:])]
    declare('first_delay', 'ab', ''.join(advance + edges) +
            '((a!=b) || (b!=c)) && (one==b) && ((!one && two)==(!a && !b)) && '
            '((!one && !two && three)==(a && !b))')
    declare('front', 'bx', 'b!=x')
    declare('rear', 'y', '!y')
    declare('first_unstable', 's',
            'let u=front(false,s); let v=rear(false); let w=front(v,u); '
            '(u==s) && v && (front(v,s)!=front(false,s)) && (w!=u)')
    declare('act', 'ax', 'a!=x')
    declare('first_outside', 'x',
            'let z=act(false,false); let y=act(true,x); !z && (x!=y) && ((x==z)!=(y==z))')

    declare('less', 'abcd', '(!a && c) || ((a==c) && !b && d)')
    adders = []
    for bit, low, middle, high in [('left', 'lo', 'mid', 'hi'), ('right', 'low', 'middle', 'high')]:
        adders.append(f'let {low}=v!={bit}; let {middle}=u!=(v && {bit}); let {high}=u && v && {bit};')
    declare('first_threshold', 'pquv',
            'let left=less(u,v,p,q); let right=!less(p,q,u,v); ' + ''.join(adders) +
            'let diagonal=(p==u) && (q==v); let different=(lo!=low) || (mid!=middle) || (hi!=high); '
            '(different==diagonal) && (!diagonal || '
            '((lo==v) && (mid==u) && !hi && (low==!v) && (middle==(u!=v)) && (high==(u && v))))')
    expect(compact(source) == compact(''.join(contracts)), 'wrong first-change controls')
    check_tables(expect)


def check_tables(expect):
    """Independently close all Boolean tables and compare the integer thresholds."""
    for table in product(range(2), repeat=4):
        def act(a, x):
            return table[2*a + x]

        for s in range(2):
            fragment = {s}
            while True:
                larger = fragment | {act(a, x) for a, x in product(fragment, repeat=2)}
                if larger == fragment:
                    break
                fragment = larger
            moved = any(act(a, x) != x for a, x in product(fragment, repeat=2))
            expect(moved == (act(s, s) != s), 'wrong Boolean generation criterion')

    for p, q, u, v in product(range(2), repeat=4):
        a, x = 2*p + q, 2*u + v
        left = (not u and p) or (u == p and not v and q)
        right = not ((not p and u) or (p == u and not q and v))
        for offset, carry in enumerate((left, right)):
            result = (v ^ carry) + 2*(u ^ (v & carry)) + 4*(u & v & carry)
            expect(result == x + (x < a + offset), 'threshold successor mismatch')
