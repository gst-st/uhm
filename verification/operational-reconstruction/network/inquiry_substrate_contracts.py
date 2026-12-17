"""Independent types, wiring and negative controls for paths, cuts and turnover."""

from itertools import product


def install(app, arity, pi, arrow, quantify, telescope, substitution, universe):
    def op(name):
        return lambda *args: app(name, *args)

    def kinds(names):
        return [(name, universe) for name in names]

    def over(names, carrier, result):
        return quantify([(name, carrier) for name in names], result)

    def path(carrier, source, target):
        return ('id', carrier, source, target)

    large = {'Universe': {'Concrete': 1}}
    pred = arrow('X', universe)
    relation = arity('X', 'X', universe)
    edge, apart, swap, word, m = map(op, ('edge', 'apart', 'swap', 'word', 'm'))

    def expected_path():
        perm = arrow('X', 'X')
        link = edge('i', 'j')

        def transport(sites, at, value, *conditions):
            return over(sites, 'X', pi('p', pred, arity(
                link, *conditions, app('p', value), app('p', swap('i', 'j', at)))))

        def outside(u, v):
            return apart('k', u), apart('k', v)

        cases = over('kj', 'X', pi('p', pred, arity(
            app('p', 'j'), arrow(apart('k', 'j'), app('p', 'k')), app('p', 'k'))))
        prepend = over('ij', 'X', arity(link, apart('i', 'z'), apart('j', 'z'), m('j'), m('i')))
        chain = pi('m', arrow('X', large), arity(m('y'), prepend, m('x')))
        single = over('ij', 'X', arrow(link, word(swap('i', 'j'))))
        swapped = swap('i', 'j', app('f', swap('i', 'j', 'k')))
        formula = pi('k', 'X', substitution('X', swapped, app('g', 'k')))
        wrap = over('ij', 'X', over('fg', perm, arity(link, word('f'), formula, word('g'))))
        fixed = quantify([('k', 'X'), ('p', pred)], arity(
            *outside('x', 'z'), app('p', 'k'), app('p', app('g', 'k'))))
        use = pi('g', perm, arity(word('g'), substitution('X', 'z', app('g', 'x')),
                                 substitution('X', 'x', app('g', 'z')), fixed, 'R'))
        return telescope([
            ('X', universe), ('edge', relation), ('apart', relation),
            ('sym', over('ij', 'X', arrow(apart('i', 'j'), apart('j', 'i')))),
            ('distinct', over('ij', 'X', arrow(link, apart('i', 'j')))), ('cases', cases),
            ('swap', arity('X', 'X', 'X', 'X')), ('left', transport('ij', 'i', 'j')),
            ('right', transport('ij', 'j', 'i')), ('fixed', transport('ijk', 'k', 'k', *outside('i', 'j'))),
            ('x', 'X'), ('y', 'X'), ('z', 'X'), ('last', edge('y', 'z')), ('path', chain),
            ('word', arrow(perm, universe)), ('single', single), ('wrap', wrap),
            ('R', universe), ('use', use)
        ], 'R')

    s, lt, le, d = map(op, ('s', 'lt', 'le', 'd'))
    times = kinds('XN') + [('z', 'N'), ('s', arrow('N', 'N'))]

    def expected_cut():
        def impossible(condition):
            return pi('F', universe, arrow(condition, 'F'))

        def closer(target):
            return lt(d('b', target), d('x', target))

        order = arity('N', 'N', universe)
        subst = over('ij', 'X', pi('p', pred, arity(
            path('X', 'i', 'j'), app('p', 'i'), app('p', 'j'))))
        positive = over('ij', 'X', arrow(impossible(path('X', 'i', 'j')), lt('z', d('i', 'j'))))
        bound = over('ijw', 'X', pi('t', 'N', arity(
            edge('i', 'j'), le(d('j', 'w'), 't'), le(d('i', 'w'), s('t')))))
        prepend = over('ij', 'X', pi('t', 'N', arity(
            edge('i', 'j'), m('j', 't'), m('i', s('t')))))
        shortest = pi('m', arity('X', 'N', large), arity(m('y', 'z'), prepend, m('x', d('x', 'y'))))
        use = pi('b', 'X', arity(edge('x', 'b'), closer('y'), impossible(closer('x')), closer('b'), 'R'))
        return telescope(times + [
            ('lt', order), ('le', order), ('base', le('z', 'z')),
            ('strict', over('uv', 'N', arrow(le('u', 'v'), lt('u', s('v'))))),
            ('floor', pi('v', 'N', impossible(lt('v', 'z')))),
            ('irrefl', pi('v', 'N', impossible(lt('v', 'v')))),
            ('edge', relation), ('d', arity('X', 'X', 'N')), ('subst', subst),
            ('diagonal', pi('i', 'X', substitution('N', 'z', d('i', 'i')))),
            ('positive', positive), ('bound', bound), ('x', 'X'), ('y', 'X'),
            ('apart', impossible(path('X', 'x', 'y'))), ('shortest', shortest), ('R', universe), ('use', use)
        ], 'R')

    def expected_return():
        run, tick = op('run'), op('tick')
        stream = arrow('N', 'X')
        positive = pi('m', arrow('N', universe), arity(
            m(s('z')), pi('t', 'N', arrow(m('t'), m(s('t')))), m('k')))
        advance = over('ab', 'N', arrow(m('a', 'b'), m(s('a'), s('b'))))
        offset = pi('m', arity('N', 'N', universe), arity(m('z', 'k'), advance, m('i', 'j')))
        collision = over('kij', 'N', arity(
            positive, offset, path('X', app('f', 'i'), app('f', 'j')), 'F'))
        finite = quantify([('f', stream), ('F', universe)], arrow(collision, 'F'))
        step = pi('t', 'N', substitution('X', tick(run('t')), run(s('t'))))
        same, after = path('X', 'u', 'v'), path('X', tick('u'), tick('v'))
        recurrence = over('ij', 'N', arrow(offset, path('X', run('i'), run('j'))))
        use = pi('k', 'N', arity(positive, path('X', run('z'), run('k')), recurrence, 'R'))
        return telescope(times + [
            ('finite', finite), ('tick', arrow('X', 'X')), ('run', stream), ('step', step),
            ('reflect', over('uv', 'X', arrow(after, same))), ('congr', over('uv', 'X', arrow(same, after))),
            ('R', universe), ('use', use)
        ], 'R')

    types = {
        'substrate_path': expected_path,
        'substrate_cut': expected_cut,
        'substrate_return': expected_return,
    }
    logic, finite = 'InquirySubstrate.vr', 'InquirySubstrateControls.vr'
    specs = [
        # Omitted return edge, wrong distance direction, loss of injectivity.
        (logic, 'pi-id', 'substrate_path', None,
         'p(swap(i,j,f(swap(i,j,k)))))->p(g(k))', 'p(f(swap(i,j,k))))->p(g(k))'),
        (logic, 'pi-id', 'substrate_cut', None, 'm(x,d(x,y))', 'm(x,d(y,x))'),
        (logic, 'pi-id', 'substrate_return', None,
         'Path<X>(tick(u),tick(v)))->Path<X>(u,v)', 'Path<X>(tick(u),tick(v)))->Path<X>(tick(u),tick(v))'),
        (finite, 'finite', 'substrate_inverse', 16, 'let i = write(c,d,a)', 'let i = write(a,b,a)'),
        (finite, 'finite', 'substrate_period', 16, 't!=(a && b)', 't!=(a || b)'),
        (finite, 'finite', 'substrate_empty', 16,
         'initial || (a && b && c && d)', 'initial || (a && b)'),
        (finite, 'finite', 'substrate_renew', 4, 'let v = write(a,b,false)', 'let v = write(a,b,true)'),
        (finite, 'finite', 'substrate_ports', 27, 'closer(i,next(i),base)', 'closer(next(i),i,base)'),
        (finite, 'finite', 'substrate_width', 9, 'let d = closer(j,k,j)!=g', 'let d = closer(i,j,j)!=g'),
        (finite, 'finite', 'substrate_bridge', 9, 'let w = swap(i,j,v)', 'let w = v'),
        (finite, 'finite', 'substrate_encode', 8, 'a!=f,r,x!=y,x)', 'a!=f,r,x!=y,y)'),
        (finite, 'finite', 'substrate_dispatch', 32, 'm && (b==r)', 'm && (b!=r)'),
        (finite, 'finite', 'substrate_triple', 32, 'let h = pulse(m,r,b!=g)', 'let h = pulse(m,r,b)'),
        (finite, 'finite', 'substrate_orbit', 64, 'let c4 = choose(m,c,b3)', 'let c4 = choose(m,b3,c)'),
        (finite, 'finite', 'substrate_window', 32, ' || eligible(e,b,a,c,d)', ''),
    ]
    return types, specs


def check_controls(source, compact, expect):
    """Generate the finite contracts from the board, cut and five-wire rules."""
    body = compact(source)

    def require(fragment):
        expect(body.count(compact(fragment)) == 1, 'wrong substrate control: ' + fragment.split('{', 1)[0])

    def test(name, inputs, claim, carrier='Bool'):
        args = ','.join(f'{arg}:{carrier}' for arg in inputs)
        require(f'fn substrate_{name}({args})->Bool ensures result {{ {claim} }}')

    require('fn write(a:Bool,b:Bool,t:Bool)->Bool { t!=(a && b) }')
    require('fn same(a:Bool,b:Bool,c:Bool,d:Bool)->Bool { (a==c) && (b==d) }')
    require('fn blank(a:Bool,b:Bool)->Bool { !a && !b }')

    def ticks(outputs, p='ab', q='cd'):
        lines = []
        for board in outputs:
            for site, target in zip(board, q):
                lines.append(f'let {site} = write({p[0]},{p[1]},{target});')
            p, q = board, p
        return ' '.join(lines)

    test('inverse', 'abcd', ticks(['uv']) + ticks(['ij'], 'cd', 'ab') +
         'same(write(a,b,u),write(a,b,v),c,d) && same(write(c,d,i),write(c,d,j),a,b)')
    chain = ['uv', 'wx', 'yz', 'ij']
    previous = 'ab'
    returns = []
    for name, pair in zip(('one', 'two', 'three', 'four'), chain):
        returns.append(f'let {name} = same({",".join(pair)},a,b) && same({",".join(previous)},c,d);')
        previous = pair
    test('period', 'abcd', ticks(chain) + ' '.join(returns) +
         'let matched = (a==b) && (c==d); (one==(same(a,b,c,d) && !(a && b))) && '
         '(two==(!(a && b) && !(c && d))) && (three==(one || matched)) && '
         '(four==(!matched || (!a && !c))) && (one || two || three || four)')
    test('empty', 'abcd', ticks(chain[:3]) +
         'let initial = blank(a,b) || blank(c,d); '
         'let seen = initial || blank(u,v) || blank(w,x) || blank(y,z); '
         '(seen==(initial || (a && b && c && d))) && (seen==(initial || blank(u,v)))')
    test('renew', 'ab', ticks(chain[:3], q=('false', 'false')) +
         '((u && v)==(a && b)) && (blank(w,x)==(a==b)) && '
         '((same(y,z,a,b) && blank(w,x))==(a==b)) && ((same(w,x,a,b) && blank(u,v))==!(a && b))')

    sites = ('Site.A', 'Site.B', 'Site.C')
    require('type Site is A | B | C;')
    cycle = ','.join(f'{a}=>{b}' for a, b in zip(sites, sites[1:] + sites[:1]))
    require('fn next(i:Site)->Site { match i { ' + cycle + ' } }')
    rows = ','.join(f'{a}=>match j {{ {a}=>true,_=>false }}' for a in sites)
    require('fn equal(i:Site,j:Site)->Bool { match i { ' + rows + ' } }')
    require('fn far(i:Site,j:Site)->Bool { !equal(i,j) && !equal(next(i),j) }')
    require('fn closer(i:Site,j:Site,t:Site)->Bool { '
            '(!equal(i,t) && equal(j,t)) || (far(i,t) && !far(j,t)) }')
    require('fn cut(i:Site,t:Site,base:Site)->Bool { closer(i,next(i),t)!=closer(i,next(i),base) }')
    test('ports', ('i', 't', 'base'),
         '!cut(i,base,base) && ((cut(i,i,base)!=cut(i,t,base))==!equal(i,t))', 'Site')
    neighbours = 'let j = next(i); let k = next(j); '
    test('width', ('i', 'base'), neighbours +
         'let f = closer(i,j,base); let g = closer(j,k,base); '
         'let a = closer(i,j,i)!=f; let b = closer(i,j,j)!=f; '
         'let c = closer(j,k,i)!=g; let d = closer(j,k,j)!=g; '
         '(a!=b) && (c!=d) && ((closer(i,j,k)!=f)==b) && ((closer(j,k,k)!=g)==c)', 'Site')
    require('fn swap(i:Site,j:Site,t:Site)->Site { '
            'if equal(t,i) { j } else { if equal(t,j) { i } else { t } } }')
    test('bridge', 'it', neighbours +
         'let u = swap(i,j,t); let v = swap(j,k,u); let w = swap(i,j,v); '
         'equal(w,swap(i,k,t)) && (equal(v,swap(i,k,t))==equal(t,i))', 'Site')

    require('fn balanced(a:Bool,b:Bool,c:Bool,d:Bool)->Bool { '
            '((a!=b) && (c!=d)) || ((a==b) && (c==d) && (a!=c)) }')
    row = 'a:Bool,b:Bool,c:Bool,d:Bool,e:Bool'
    require(f'fn eligible({row})->Bool' + ' { (a!=b) && (c!=d) && ((a!=e) || (c!=e)) }')
    require(f'fn twice({row})->Bool' + ' { '
            '(a && b) || (c && d) || ((a || b) && (c || d)) || (e && (a || b || c || d)) }')
    require(f'fn middle({row})->Bool' + ' { twice(a,b,c,d,e) && twice(!a,!b,!c,!d,!e) }')
    require(f'fn parity({row})->Bool' + ' { ((a!=b)!=(c!=d))!=e }')
    require('fn pulse(m:Bool,r:Bool,b:Bool)->Bool { m && (b==r) }')
    require('fn choose(m:Bool,a:Bool,b:Bool)->Bool { if m { a } else { b } }')
    require(f'fn encoded({row},r:Bool,x:Bool,y:Bool)->Bool' + ' { '
            '(a==(x!=r)) && (b==!(x!=r)) && (c==(y!=r)) && (d==!(y!=r)) && (e==r) }')

    # Generate the displaced wires directly from the specified H contact.
    def step(state, pulse):
        a, b, c, d, e = state
        u, v, w, t = (f'({wire}!={pulse})' for wire in (a, c, d, e))
        return v, w, t, b, u

    def args(state):
        return ','.join(wire.removeprefix('(').removesuffix(')') for wire in state)

    test('encode', 'rxy',
         'let a=x!=r; let b=!a; let c=y!=r; let d=!c; let f=balanced(a,c,d,r); '
         f'encoded({args(step("abcdr", "f"))},r,x!=y,x) && (eligible(a,b,c,d,r)==(x || y))')
    after = args(step('abcde', 'f'))
    test('dispatch', 'abcde',
         'let m=middle(a,b,c,d,e); let r=parity(a,b,c,d,e); let f=balanced(a,c,d,e); '
         f'(f==pulse(m,r,b)) && (middle({after})==m) && (parity({after})==r)')
    state = 'qbqdq'
    pulses = []
    for pulse in 'fgh':
        pulses.append(f'let {pulse}=pulse(m,r,{args([state[1]])});')
        state = step(state, pulse)
    expect(state[0] == state[2] == state[4], 'inconsistent three-cycle')
    test('triple', 'mrbdq', ' '.join(pulses) +
         f'let b3={args([state[1]])}; let d3={args([state[3]])}; ({state[0]}==q) && '
         '(b3==choose(m,b,d)) && (d3==choose(m,d,b))')

    def rotate(a, b, c, d, e):
        return c, b, d, e, a

    # Iterate the proved three-step normal form, then rotate at each round.
    state = 'abcde'
    choices = []
    for phase in range(1, 5):
        a, b, c, d, e = state
        choices.append(f'let b{phase}=choose(m,{b},{d}); let c{phase}=choose(m,{d},{b});')
        state = rotate(a, f'b{phase}', c, f'c{phase}', e)
        if phase == 1:
            first = args(state)
    returned = ' && '.join(f'({u}=={v})' for u, v in zip(state, 'abcde'))
    test('orbit', 'abcdem', ' '.join(choices) + f'let returned={returned}; let layer=middle(a,b,c,d,e); '
         f'(middle({first})==layer) && (returned==(m || ((a==b) && (a==c) && (a==d) && (a==e))))')

    def visits(middle):
        state = 'abcde'
        checks = []
        for _ in range(3):
            a, b, c, d, e = state
            state = rotate(a, b, c, d, e) if middle else rotate(a, d, c, b, e)
            checks.append(f'eligible({args(state)})')
        return ' || '.join(checks)

    test('window', 'abcde', 'let m=middle(a,b,c,d,e); let seen=eligible(a,b,c,d,e) || '
         f'(if m {{ {visits(True)} }} else {{ {visits(False)} }}); seen==m')

    # Separate Python audit. Run all twelve raw H contacts without the
    # conserved-bit reduction, and recognize live rows by direct encoding.
    def raw_step(row):
        a, b, c, d, e = row
        gate = (a, c, d, e)
        u, v, w, t = (wire ^ (sum(gate) == 2) for wire in gate)
        return v, w, t, b, u

    def encode(r, x, y):
        return x ^ r, 1 ^ x ^ r, y ^ r, 1 ^ y ^ r, r

    live = set()
    for r, x, y in product(range(2), repeat=3):
        row = encode(r, x, y)
        expect(raw_step(row) == encode(r, x ^ y, x), 'wrong physical encoded step')
        if x or y:
            live.add(row)
    for start in product(range(2), repeat=5):
        row = start
        seen = False
        for _ in range(4):
            seen |= row in live
            a, b, c, d, e = row
            row = raw_step(raw_step(raw_step(row)))
            expect(row == ((a, b, c, d, e) if sum(start) in (2, 3) else (a, d, c, b, e)),
                   'wrong three-step reduction')
            row = rotate(*row)
        expect(seen == (sum(start) in (2, 3)), 'wrong four-round window')
        expect(not seen or row == start, 'wrong middle-layer return')
