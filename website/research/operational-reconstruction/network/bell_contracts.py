"""Independent statements and negative controls for both Bell profiles."""


def check_controls(source, replay, compact, expect):
    """Pin the CHSH rows, fair seeds, reversible actions and lossy controls."""
    def require(fragment):
        expect(compact(source).count(compact(fragment)) == 1,
               'wrong Bell control: ' + fragment.split('{', 1)[0])

    label = {-2: 'Neg', 0: 'Zero', 2: 'Pos'}
    def branch(sign):
        return ('if second { PairSum.' + label[sign + 1] +
                ' } else { PairSum.' + label[sign - 1] + ' }')

    require('fn pair_sum(first:Bool,second:Bool)->PairSum { if first { ' +
            branch(1) + ' } else { ' + branch(-1) + ' } }')
    for name, value in [('zero', 0), ('positive', 2)]:
        require(f'fn {name}(s:PairSum)->Bool {{ match s {{ PairSum.{label[value]}=>true,_=>false }} }}')

    require('fn pr_left(x:Bool,y:Bool,r:Bool)->Bool { r }')
    require('fn pr_right(x:Bool,y:Bool,r:Bool)->Bool { r!=(x && y) }')
    require('fn agrees(x:Bool,y:Bool,r:Bool)->Bool { pr_left(x,y,r)==pr_right(x,y,r) }')
    fair = ' && '.join(f'(pr_{side}(x,y,false)!=pr_{side}(x,y,true))' for side in ('left', 'right'))
    require('fn bell_uniform(x:Bool,y:Bool)->Bool ensures result { ' + fair + ' }')

    def rows(term):
        return ''.join(f'let {name} = pair_sum({term(x,0)},{term(x,1)});'
                       for x, name in enumerate(('upper', 'lower')))

    def local(x, y):
        return f'a{x}' + ('!=' if x * y else '==') + f'b{y}'

    def joint(x, y):
        return ('!' if x * y else '') + f'agrees({str(bool(x)).lower()},{str(bool(y)).lower()},r)'

    require('fn bell_local(a0:Bool,a1:Bool,b0:Bool,b1:Bool)->Bool ensures result { ' +
            rows(local) + ' zero(upper)!=zero(lower) }')
    require('fn bell_pr(r:Bool)->Bool ensures result { ' +
            rows(joint) + ' positive(upper) && positive(lower) }')

    def control(fragment):
        expect(compact(replay).count(compact(fragment)) == 1,
               'wrong Bell replay control: ' + fragment.split('{', 1)[0])

    control('fn toggle(x:Bool)->Bool { !x }')
    control('fn rising(x:Bool)->Bool { !x && toggle(x) }')
    control('fn falling(x:Bool)->Bool { x && !toggle(x) }')
    control('fn bell_unstable(x:Bool)->Bool ensures result { let y = toggle(x); '
            '(toggle(y)==x) && (if x { falling(x) && rising(y) } else { rising(x) && falling(y) }) }')

    # Generate both rotations and equality independently on Z/3Z.
    dial = ('Dial.Zero', 'Dial.One', 'Dial.Two')
    keys = (*dial[:-1], '_')
    tests = ','.join(f'{key}=>match y {{ {value}=>true,_=>false }}'
                     for key, value in zip(keys, dial))
    control('fn same(x:Dial,y:Dial)->Bool { match x { ' + tests + ' } }')
    for name, delta in [('advance', 1), ('retreat', -1)]:
        table = ','.join(f'{key}=>{dial[(i + delta) % len(dial)]}' for i, key in enumerate(keys))
        control(f'fn {name}(x:Dial)->Dial {{ match x {{ {table} }} }}')
    control('fn press(row:Bool,button:Bool,x:Dial)->Dial { '
            'if row && button { retreat(x) } else { advance(x) } }')
    control('fn bell_failed_transfer(x:Dial)->Bool ensures result { '
            'let y = press(true,false,x); let z = press(false,true,x); '
            'same(press(true,true,y),x) && same(press(false,false,x),z) && '
            '!same(press(false,true,z),x) && same(y,press(false,false,x)) && !same(press(true,true,x),z) }')

    control('fn keep(x:Bool)->Bool { x }')
    control('fn collapse(x:Bool)->Bool { false }')
    control('fn bell_lost_mark(x:Bool)->Bool ensures result { '
            'let u = keep(x); let v = collapse(x); '
            '(keep(toggle(u))!=u) && (collapse(toggle(v))==v) }')


def check_flow_controls(source, compact, expect):
    def require(fragment):
        expect(compact(source).count(compact(fragment)) == 1,
               'wrong Bell flow control: ' + fragment.split('{', 1)[0])

    require('fn switch_bit(x:Bool)->Bool { false }')
    require('fn bell_transient(lane:Bool)->Bool ensures result { '
            'let other = !lane; let merged = switch_bit(true); '
            '(other!=lane) && ((!other)==lane) && (merged==switch_bit(false)) && '
            '!merged && (switch_bit(merged)==merged) }')

    require('fn cycle_left(a:Bool,b:Bool)->Bool { b }')
    require('fn cycle_right(a:Bool,b:Bool)->Bool { !a }')
    require('fn record(a:Bool,b:Bool,relation:Bool)->Bool { (a==b)==relation }')
    pairs = ('ab', 'cd', 'ef', 'gh')
    steps = ''.join(f'let {v} = cycle_{side}({x},{y});'
                    for (x, y), nxt in zip(pairs, pairs[1:])
                    for v, side in zip(nxt, ('left', 'right')))
    gate = ''.join(f'let {name} = record({x},{y},relation);'
                   for name, (x, y) in zip(('first', 'second', 'third', 'fourth'), pairs))
    require('fn bell_filtered(a:Bool,b:Bool,relation:Bool)->Bool ensures result { ' + steps + gate +
            '(cycle_left(g,h)==a) && (cycle_right(g,h)==b) && '
            '(a!=e) && (b!=f) && (c!=g) && (d!=h) && ((a==b)!=(c==d)) && '
            '(first!=second) && (first==third) && (second==fourth) && '
            '(if first { ((a==b)==relation) && ((e==f)==relation) } '
            'else { ((c==d)==relation) && ((g==h)==relation) }) }')


def check_registration_controls(source, compact, expect):
    def require(fragment):
        expect(compact(source).count(compact(fragment)) == 1,
               'wrong Bell registration control: ' + fragment.split('{', 1)[0])

    require('fn blank(x:Bool)->Bool { false }')
    require('fn sample(t:Bool,a:Bool)->Bool { t!=a }')
    require('fn bell_private_input(x:Bool,a:Bool)->Bool ensures result { '
            'let y = !x; let t = blank(x); let w = blank(y); '
            '(t==w) && (sample(t,a)==sample(w,a)) && '
            '(sample(t,x)==x) && (sample(w,y)==y) && (sample(t,x)!=sample(w,y)) }')
    require('fn erase(x:Bool)->Bool { false }')
    require('fn permute(x:Bool)->Bool { !x }')
    for control, claim in [
        ('erased_carry', '(x!=y) && (erase(x)==erase(y)) && (erase(x)!=mark) && (erase(y)!=mark)'),
        ('reused_birth', '(permute(x)!=permute(y)) && ((permute(x)==mark) || (permute(y)==mark))')
    ]:
        require(f'fn bell_{control}(x:Bool)->Bool ensures result {{ '
                'let y = !x; let mark = true; ' + claim + ' }')


def install(app, arity, pi, arrow, quantify, telescope, substitution, universe):
    def op(name):
        return lambda *args: app(name, *args)

    def expected_bound():
        def scalar(names, body):
            return quantify([(name, 'K') for name in names], body)

        def row(names, body):
            return quantify([('h', 'I')] + [(name, fiber) for name in names], body)

        def equal(x, y):
            return substitution('K', x, y)

        add, sub, mul, le = map(op, ('add', 'sub', 'mul', 'le'))
        q, c, join, diff = map(op, ('q', 'c', 'join', 'diff'))

        def twice(x):
            return add(x, x)

        def square(x):
            return mul(x, x)

        def measured(x, t):
            return ('id', 'K', x, t)

        fiber = app('A', 'h')
        binary = arity('K', 'K', 'K')
        types = [
            ('I', universe), ('A', arrow('I', universe)), ('K', universe),
            ('q', row('x', 'K')), ('c', row('xy', 'K')),
            ('join', row('xy', fiber)), ('diff', row('xy', fiber)),
            ('add', binary), ('sub', binary), ('mul', binary), ('zero', 'K'),
            ('le', arity('K', 'K', universe))
        ]
        order = [
            ('grow', scalar('ij', arrow(le('zero', 'i'), le('j', add('i', 'j'))))),
            ('cancel', scalar('ijk', arrow(le(add('k', 'i'), add('k', 'j')), le('i', 'j')))),
            ('mono', scalar('ijkm', arity(le('i', 'j'), le('k', 'm'),
                                           le(add('i', 'k'), add('j', 'm'))))),
            ('chain', scalar('ijk', arity(le('i', 'j'), le('j', 'k'), le('i', 'k')))),
            ('dist', scalar('ijk', equal(add(mul('i', 'j'), mul('i', 'k')),
                                         mul('i', add('j', 'k'))))),
            ('insert', scalar('ijk', equal(add('i', 'j'), add(add('k', 'j'), sub('i', 'k'))))),
            ('square', scalar('it', arrow(measured(square('i'), 't'), le('zero', 't')))),
            ('scalar', scalar('ij', equal(add(square(sub('i', 'j')), square(add('i', 'j'))),
                                          twice(add(square('i'), square('j'))))))
        ]

        # The word is local to this row and coefficient pair.
        # Its cost is measured before applying the continuation.
        mixed = twice(mul('t', mul('s', c('h', 'x', 'y'))))
        diagonal = add(mul(q('h', 'x'), square('s')), mul('t', mul('t', q('h', 'y'))))
        use_word = quantify([('word', fiber), ('cost', 'K')],
            arrow(measured(q('h', 'word'), 'cost'), app('p', add('cost', mixed))))
        expansion = quantify([('h', 'I'), ('s', 'K'), ('x', fiber), ('t', 'K'),
                              ('y', fiber), ('p', arrow('K', universe))],
                             arrow(use_word, app('p', diagonal)))
        cy, cn = (c('h', 'x', t) for t in ('y', 'n'))
        total, difference = join('h', 'y', 'n'), diff('h', 'y', 'n')
        dynamics = [
            ('nonnegative', row('x', scalar('t', arrow(measured(q('h', 'x'), 't'),
                                                        le('zero', 't'))))),
            ('expansion', expansion),
            ('plus', row('xyn', equal(c('h', 'x', total), add(cy, cn)))),
            ('minus', row('xyn', equal(c('h', 'x', difference), sub(cy, cn)))),
            ('vector', row('yn', equal(add(q('h', total), q('h', difference)),
                                       twice(add(q('h', 'y'), q('h', 'n'))))))
        ]

        rows = [('l', 'I'), ('r', 'I')]
        rows.extend((x, app('A', h)) for h, names in [('l', 'auv'), ('r', 'bwz')] for x in names)
        rows += [('d', 'K'), ('cancelD', scalar('ij', arrow(le(mul('d', 'i'), mul('d', 'j')),
                                                            le('i', 'j'))))]
        rows.extend(('q' + x, equal(q(h, x), 'd')) for h, x in zip('lrrr', 'abwz'))
        score = add(add(c('l', 'a', 'u'), c('l', 'a', 'v')),
                    sub(c('r', 'b', 'w'), c('r', 'b', 'z')))
        gap = sub(q('l', join('l', 'u', 'v')), q('r', join('r', 'w', 'z')))
        allowance = twice(mul('d', add(twice(twice('d')), gap)))
        return telescope(types + order + dynamics + rows, le(square(score), allowance))

    def kinds(names):
        return [(name, universe) for name in names]

    def over(names, ty, conclusion):
        return quantify([(name, ty) for name in names], conclusion)

    def finish(carrier, before, after):
        return [('p', arrow(carrier, universe)), ('observed', app('p', before))], app('p', after)

    def expected_orbit_sign():
        step, q, sub, lt, le = map(op, ('step', 'q', 'sub', 'lt', 'le'))

        def d(i):
            return sub(q(step(i)), q(i))

        def above(i):
            return le('b', app('f', i))

        # The induction law is for any measure f and any lower bound b.
        ih = pi('j', 'X', arity(lt(app('f', 'j'), app('f', 'i')), above('j'), app('p', 'j')))
        wf = quantify([('f', arrow('X', 'K')), ('b', 'K'), ('p', arrow('X', universe))],
                      arrow(pi('i', 'X', arity(above('i'), ih, app('p', 'i'))),
                            pi('i', 'X', arrow(above('i'), app('p', 'i')))))
        order = arity('K', 'K', universe)
        types = kinds('XK') + [
            ('step', arrow('X', 'X')), ('q', arrow('X', 'K')),
            ('sub', arity('K', 'K', 'K')), ('zero', 'K'), ('lt', order), ('le', order),
            ('compare', over('ij', 'K', pi('F', universe, arity(
                arrow(le('i', 'j'), 'F'), arrow(lt('j', 'i'), 'F'), 'F')))),
            ('trans', over('ijk', 'K', arity(lt('i', 'j'), lt('j', 'k'), lt('i', 'k')))),
            ('rise', over('ij', 'K', arrow(le('j', 'i'), le('zero', sub('i', 'j'))))),
            ('fall', over('ij', 'K', arrow(lt(sub('i', 'j'), 'zero'), lt('i', 'j')))),
            ('wf', wf), ('low', 'K'),
            ('safe', quantify([('i', 'X'), ('t', 'K')],
                              arrow(('id', 'K', q('i'), 't'), le('low', 't')))),
            ('preserve', over('ij', 'X', arrow(lt(d('i'), d('j')),
                                                lt(d(step('i')), d(step('j')))))),
            ('root', 'X')
        ]
        return telescope(types, le('zero', sub(d(step('root')), d('root'))))

    def expected_return():
        a, b, u, v, transfer = map(op, ('a', 'b', 'u', 'v', 'transfer'))
        types = kinds('XY') + [
            ('a', arrow('X', 'X')), ('b', arrow('X', 'X')),
            ('u', arrow('Y', 'Y')), ('v', arrow('Y', 'Y')), ('transfer', arrow('X', 'Y'))
        ]
        for name, src, dst in [('first', a, u), ('second', b, v)]:
            types.append((name, pi('i', 'X', substitution('Y', dst(transfer('i')), transfer(src('i'))))))
        initial = transfer('x')
        types += [('x', 'X'), ('undo', substitution('X', b(a('x')), 'x')),
                  ('same', substitution('Y', v(initial), u(initial)))]
        more, result = finish('Y', v(v(initial)), initial)
        return telescope(types + more, result)

    def shared_run(entries, level=0):
        # Simultaneously fold a single word in two or three machines.
        args, start, end, updated = zip(*entries)
        motive = arity(*(ty for _, ty in args), {'Universe': {'Concrete': level}})
        advance = quantify([('a', 'A'), *args],
                           arrow(app('m', *(var for var, _ in args)), app('m', *updated)))
        return pi('m', motive, arity(app('m', *start), advance, app('m', *end)))

    def expected_replay_marks():
        types = kinds('HAXYD') + [('step', arity('A', 'H', 'H')), ('mark', arrow('H', 'D'))]
        entries = []
        for ty, state, end in [('X', 'x', 'u'), ('Y', 'y', 'v')]:
            write, read = 'write' + ty, 'read' + ty
            types += [(write, arrow('H', ty)), (read, arrow(ty, 'H'))]
            after = app(write, app('step', 'a', app(read, state)))
            entries.append(((state, ty), app(write, 'seed'), end, after))
        for ty in 'XY':
            stored = app('read' + ty, app('write' + ty, 'i'))
            pair = (stored, 'i') if ty == 'X' else ('i', stored)
            types.append(('recover' + ty, pi('i', 'H', substitution('H', *pair))))
        types += [('seed', 'H'), ('u', 'X'), ('v', 'Y'), ('run', shared_run(entries, 1))]
        endpoints = [app('mark', app('read' + ty, end)) for ty, end in zip('XY', 'uv')]
        more, result = finish('D', *endpoints)
        return telescope(types + more, result)

    def expected_replay_futures():
        def column(ty, var, start, end):
            return ((var, ty), start, end, app('f' if ty == 'X' else 'g', 'a', var))

        def run(i, j):
            return shared_run([column('X', 'h', 'x', i), column('Y', 'k', 'y', j)])

        agree = quantify([('i', 'X'), ('j', 'Y'), ('p', arrow('D', universe))],
                         arity(run('i', 'j'), app('p', app('readX', 'i')), app('p', app('readY', 'j'))))
        tail = shared_run([column(*args) for args in zip('XYY', 'hjk', 'tuv', 'zlr')])
        types = kinds('AXYD') + [
            ('f', arity('A', 'X', 'X')), ('g', arity('A', 'Y', 'Y')),
            ('readX', arrow('X', 'D')), ('readY', arrow('Y', 'D')),
            ('x', 'X'), ('y', 'Y'), ('agree', agree), ('t', 'X'), ('u', 'Y'), ('v', 'Y'),
            ('left', run('t', 'u')), ('right', run('t', 'v')),
            ('z', 'X'), ('l', 'Y'), ('r', 'Y'), ('tail', tail)
        ]
        more, result = finish('D', app('readY', 'l'), app('readY', 'r'))
        return telescope(types + more, result)

    def expected_route_injection():
        def before(i):
            return app('source', 's', i)

        def after(i):
            return app('target', 't', app('route', i))

        # The continuation and decoder can depend on the probe s alone.
        decode = pi('i', 'X', substitution('D', app('decode', after('i')), before('i')))
        witness = quantify([('t', 'T'), ('decode', arrow('E', 'D'))], arrow(decode, 'F'))
        types = kinds('XYSTDE') + [
            ('source', arity('S', 'X', 'D')), ('target', arity('T', 'Y', 'E')),
            ('route', arrow('X', 'Y')),
            ('recover', quantify([('s', 'S'), ('F', universe)], arrow(witness, 'F'))),
            ('x', 'X'), ('y', 'X'), ('same', pi('t', 'T', substitution('E', after('x'), after('y')))),
            ('s', 'S')
        ]
        more, result = finish('D', before('x'), before('y'))
        return telescope(types + more, result)

    def expected_route_diagonal():
        q, join, add, sub = map(op, ('q', 'join', 'add', 'sub'))
        binary = arity('K', 'K', 'K')
        separate = add(*(add(q('t'), q(sign)) for sign in 'xu'))
        occupied = add(*(q(join('t', sign)) for sign in 'xu'))
        types = kinds('XK') + [
            ('q', arrow('X', 'K')), ('join', arity('X', 'X', 'X')),
            ('add', binary), ('sub', binary), ('e', 'X'), ('zero', 'K'),
            ('unit', pi('i', 'K', substitution('K', add('i', 'zero'), 'i'))),
            ('cancel', over('ij', 'K', substitution('K', 'j', sub(add('i', 'j'), 'i')))),
            ('blank', substitution('K', q('e'), 'zero')),
            ('x', 'X'), ('u', 'X'), ('undo', substitution('X', join('x', 'u'), 'e')),
            ('counts', pi('t', 'X', substitution('K', separate, occupied)))
        ]
        response = sub(q(join('x', 'x')), add(q('x'), q('x')))
        more, result = finish('K', add(q('x'), q('u')), response)
        return telescope(types + more, result)

    def expected_silent():
        x, u, y, v = map(op, 'xuyv')
        types = kinds('X') + [(name, arrow('X', 'X')) for name in 'xuyv'] + [
            ('undo', pi('i', 'X', substitution('X', 'i', u(x('i'))))),
            ('mp', pi('i', 'X', substitution('X', y(u('i')), 'i'))),
            ('pm', pi('i', 'X', substitution('X', v(x('i')), 'i'))),
            ('t', 'X'), ('p', arity('X', 'X', universe)),
            ('observed', app('p', y('t'), v('t')))
        ]
        return telescope(types, app('p', x('t'), u('t')))

    def expected_recurrent():
        f = op('f')
        m = op('m')
        motive = arrow('X', {'Universe': {'Concrete': 1}})
        step = pi('i', 'X', arrow(m('i'), m(f('i'))))

        def returns(i):
            return pi('m', motive, arity(m(f(i)), step, m(i)))

        types = kinds('X') + [
            ('f', arrow('X', 'X')), ('x', 'X'), ('y', 'X'),
            ('back', returns('x')), ('other', returns('y')),
            ('meet', substitution('X', f('y'), f('x')))
        ]
        more, result = finish('X', 'y', 'x')
        return telescope(types + more, result)

    large = {'Universe': {'Concrete': 1}}

    def expected_no_tail():
        a, s, f, run, m = map(op, ('a', 's', 'f', 'run', 'm'))

        def transport(left, right):
            return pi('p', arrow('X', large), arrow(app('p', left), app('p', right)))

        # Any stream collides. Start one clock at a positive gap and
        # advance both together, so the second time is strictly later.
        positive = pi('m', arrow('N', large), arity(m(s('z')),
                      pi('k', 'N', arrow(m('k'), m(s('k')))), m('g')))
        together = over('uv', 'N', arrow(m('u', 'v'), m(s('u'), s('v'))))
        prefix = pi('m', arity('N', 'N', large), arity(m('z', 'g'), together, m('i', 'j')))
        meeting = over('gij', 'N', arity(positive, prefix, ('id', 'X', a('j'), a('i')), 'F'))
        finite = quantify([('a', arrow('N', 'X')), ('F', large)], arrow(meeting, 'F'))
        types = kinds('XN') + [
            ('z', 'N'), ('s', arrow('N', 'N')), ('finite', finite),
            ('f', arrow('X', 'X')), ('run', arrow('N', 'X')),
            ('advance', pi('i', 'N', transport(f(run('i')), run(s('i'))))),
            ('reflect', over('uv', 'X', arrow(('id', 'X', f('u'), f('v')), ('id', 'X', 'u', 'v')))),
            ('subst', over('uv', 'X', pi('p', arrow('X', large),
                      arity(('id', 'X', 'u', 'v'), app('p', 'u'), app('p', 'v'))))),
            ('p', arrow('X', large)), ('first', app('p', f(run('z')))),
            ('step', pi('x', 'X', arrow(app('p', 'x'), app('p', f('x')))))
        ]
        return telescope(types, app('p', run('z')))

    def expected_no_plateau():
        q, b, s, m, lt, add = map(op, ('q', 'b', 's', 'm', 'lt', 'add'))
        step = pi('j', 'N', arrow(m('j'), m(s('j'))))
        induction = quantify([('m', arrow('N', universe)), ('i', 'N')],
                             arity(m('z'), step, m('i')))
        before = add(add(q('i'), q(s('z'))), add(q('i'), b('z')))
        after = add(q(s('i')), b('i'))
        types = kinds('NK') + [
            ('z', 'N'), ('s', arrow('N', 'N')), ('ind', induction),
            ('q', arrow('N', 'K')), ('b', arrow('N', 'K')),
            ('add', arity('K', 'K', 'K')), ('lt', arity('K', 'K', universe)),
            ('shift', over('acd', 'K', arrow(lt('c', 'd'), lt(add('a', 'c'), add('a', 'd'))))),
            ('pad', over('acdeh', 'K', arrow(lt('a', add('c', 'd')),
                                           lt('a', add(add('c', 'e'), add('d', 'h')))))),
            ('cancel', over('acd', 'K', arrow(lt(add('c', 'a'), add('d', 'a')), lt('c', 'd')))),
            ('undo', pi('i', 'N', substitution('K', b(s('i')), q('i')))),
            ('route', pi('i', 'N', substitution('K', before, after))),
            ('first', lt(q('z'), q(s('z')))), ('n', 'N')
        ]
        return telescope(types, lt(q('n'), q(s('n'))))

    def expected_registration():
        source, memory, valid, accept = map(op, ('source', 'memory', 'valid', 'accept'))
        origin = [('a', 'A'), ('i', 'X'), ('j', 'X'), ('t', 'M')]
        step = source('a', 'i', 'j'), valid('i', 't')
        hop = memory('a', 't', 'w')
        live = quantify(origin + [('F', universe)],
                        arity(*step, pi('w', 'M', arrow(hop, 'F')), 'F'))
        update = quantify(origin + [('w', 'M')], arity(*step, hop, valid('j', 'w')))

        # The two sources receive the same letter. No record or decision
        # is a parameter of this path.
        m = op('m')
        extend = pi('a', 'A', over('ijuv', 'X', arity(source('a', 'i', 'u'),
                    source('a', 'j', 'v'), m('i', 'j'), m('u', 'v'))))
        run = pi('m', arity('X', 'X', universe), arity(m('x', 'y'), extend, m('l', 'r')))
        types = kinds('AXM') + [
            ('source', arity('A', 'X', 'X', universe)), ('memory', arity('A', 'M', 'M', universe)),
            ('valid', arity('X', 'M', universe)), ('live', live), ('update', update),
            *((name, 'X') for name in 'xylr'), ('run', run), ('accept', arrow('M', universe)),
            ('yes', pi('t', 'M', arrow(valid('l', 't'), accept('t')))),
            ('no', pi('t', 'M', pi('F', universe, arity(valid('r', 't'), accept('t'), 'F')))),
            ('t', 'M'), ('left', valid('x', 't')), ('right', valid('y', 't')), ('R', universe)
        ]
        return telescope(types, 'R')

    def expected_clock_embedding():
        s, m, tags, batch, records, same = map(op, ('s', 'm', 'T', 'B', 'X', 'same'))
        nxt = s('i')
        family = arrow('N', universe)
        induction = quantify([('m', arrow('N', large)), ('i', 'N')],
                             arity(m('z'), pi('j', 'N', arrow(m('j'), m(s('j')))), m('i')))
        # Ordinary coproduct of the old ledger and this batch. Specify
        # its recursor and the four branches of pair elimination without
        # referring to an encoder or to the relation on records.
        branches = [(tags('i'), 'old', 'g'), (batch('i'), 'tag', 'h')]

        def rule(domain, ctor, arm):
            image = app('e', app(ctor, 'i', 'x'))
            return pi('x', domain, substitution('Y', image, app(arm, 'x')))

        combine = quantify([('i', 'N'), ('Y', universe),
                            *((arm, arrow(domain, 'Y')) for domain, _, arm in branches),
                            ('F', universe)], arrow(pi('e', arrow(tags(nxt), 'Y'),
                            arity(*(rule(*b) for b in branches), 'F')), 'F'))

        def branch(left, right):
            args = app(left[1], 'i', 'x'), app(right[1], 'i', 'y')
            return quantify([('x', left[0]), ('y', right[0])],
                            arrow(app('q', *args), app('r', *args)))

        rel = arity(tags(nxt), tags(nxt), universe)
        conclude = over('uv', tags(nxt), arrow(app('q', 'u', 'v'), app('r', 'u', 'v')))
        split = quantify([('i', 'N'), ('q', rel), ('r', rel)],
                         arity(*(branch(a, b) for a in branches for b in branches), conclude))

        def separates(domain, depth, encode):
            collision = same(depth, encode('x'), encode('y'))
            return over('xy', domain, pi('p', arrow(domain, universe),
                        arity(collision, app('p', 'x'), app('p', 'y'))))

        def lift(x):
            return app('carry', 'i', x)

        def fresh(x):
            return app('birth', 'i', x)

        def pair(body):
            return pi('i', 'N', over('uv', records('i'), body))

        injective = over('xy', tags('n'), arrow(('id', records('n'), app('e', 'x'), app('e', 'y')),
                                                ('id', tags('n'), 'x', 'y')))
        types = kinds('N') + [
            ('z', 'N'), ('s', arrow('N', 'N')), ('ind', induction), ('T', family), ('B', family),
            *((ctor, pi('i', 'N', arrow(domain, tags(nxt)))) for domain, ctor, _ in branches),
            ('combine', combine), ('split', split), ('X', family),
            ('same', pi('i', 'N', arity(records('i'), records('i'), universe))),
            ('refl', pair(arrow(('id', records('i'), 'u', 'v'), same('i', 'u', 'v')))),
            ('sym', pair(arrow(same('i', 'u', 'v'), same('i', 'v', 'u')))),
            ('start', arrow(tags('z'), records('z'))),
            ('initial', separates(tags('z'), 'z', op('start'))),
            ('carry', pi('i', 'N', arrow(records('i'), records(nxt)))),
            ('birth', pi('i', 'N', arrow(batch('i'), records(nxt)))),
            ('reflect', pair(arrow(same(nxt, lift('u'), lift('v')), same('i', 'u', 'v')))),
            ('disjoint', quantify([('i', 'N'), ('u', records('i')), ('b', batch('i')), ('F', universe)],
                                  arrow(same(nxt, lift('u'), fresh('b')), 'F'))),
            ('distinct', pi('i', 'N', separates(batch('i'), nxt, fresh))),
            ('n', 'N'), ('R', universe),
            ('use', pi('e', arrow(tags('n'), records('n')),
                       arity(separates(tags('n'), 'n', op('e')), injective, 'R')))
        ]
        return telescope(types, 'R')

    def expected_echo_layer():
        short, long, nxt, head, prev, branch = map(op, ('short', 'long', 'next', 'head', 'prev', 'branch'))
        binary = arity('X', 'X', universe)
        hit = short('i', 'origin')
        miss = pi('F', universe, arrow(hit, 'F'))
        choose = quantify([('i', 'X'), ('y', 'X'), ('z', 'X'), ('p', arrow('X', universe))],
                          arity(arrow(hit, app('p', 'y')), arrow(miss, app('p', 'z')),
                                app('p', app('choose', 'i', 'y', 'z'))))

        def distinct(collision):
            return over('ab', 'B', pi('p', arrow('B', universe),
                        arity(collision, app('p', 'a'), app('p', 'b'))))

        def exclude(collision):
            return quantify([('b', 'B'), ('F', universe)], arrow(collision, 'F'))

        # Compare n+1 blocks only through their two projections.
        # The predecessor is needed only for a noninitial n-block.
        head_match = substitution('D', head(branch('a')), head(branch('b')))
        carry = op('carry')
        reflect = over('ij', 'X', arrow(long(carry('i'), carry('j')), short('i', 'j')))
        disjoint = pi('i', 'X', exclude(long(carry('i'), branch('b'))))
        separate = distinct(long(branch('a'), branch('b')))
        types = kinds('XBD') + [
            ('short', binary), ('long', binary), ('next', arrow('X', 'X')), ('head', arrow('X', 'D')),
            ('sym', over('ij', 'X', arrow(short('i', 'j'), short('j', 'i')))),
            ('trans', over('ijk', 'X', arity(short('i', 'j'), short('j', 'k'), short('i', 'k')))),
            ('suffix', over('ij', 'X', arrow(long('i', 'j'), short(nxt('i'), nxt('j'))))),
            ('leading', over('ij', 'X', pi('p', arrow('D', universe),
                             arity(long('i', 'j'), app('p', head('i')), app('p', head('j')))))),
            ('origin', 'X'), ('prev', arrow('X', 'X')),
            ('before', pi('i', 'X', arrow(miss, short(nxt(prev('i')), 'i')))),
            ('choose', arity('X', 'X', 'X', 'X')), ('cases', choose),
            ('anchor', 'X'), ('seen', short(nxt('anchor'), 'origin')), ('branch', arrow('B', 'X')),
            ('echo', quantify([('b', 'B'), ('t', 'X')],
                              arrow(('id', 'X', branch('b'), 't'), short(nxt('t'), 'origin')))),
            ('base', arrow('D', universe)), ('home', app('base', head('anchor'))),
            ('apart', exclude(app('base', head(branch('b'))))), ('unique', distinct(head_match)),
            ('R', universe), ('use', pi('carry', arrow('X', 'X'), arity(reflect, disjoint, separate, 'R')))
        ]
        return telescope(types, 'R')

    def expected_slot_flow():
        add, le, edge, g, f, m = map(op, ('add', 'le', 'edge', 'g', 'f', 'm'))
        bound = quantify([('i', 'X'), ('t', 'K')], arrow(('id', 'K', g('i'), 't'), le('t', g('r'))))
        maximum = quantify([('g', arrow('X', 'K')), ('F', universe)],
                           arrow(pi('r', 'X', arrow(bound, 'F')), 'F'))
        backward = over('ij', 'X', arity(edge('i', 'j'), m('j'), m('i')))
        path = over('xy', 'X', pi('m', arrow('X', universe), arity(m('y'), backward, m('x'))))

        # Delete the tested edge and one outgoing copy, pairing all
        # remaining predecessor fluxes with the local outgoing flux.
        collect = pi('h', 'X', over('uv', 'K', arity(edge('h', 'j'), m('u', 'v'),
                    m(add('u', f('h')), add('v', f('j'))))))
        rest = pi('m', arity('K', 'K', universe), arity(m('zero', 'zero'), collect, m('a', 'b')))
        due, received = app('due', 'j'), app('received', 'j')
        sums = over('ab', 'K', arity(rest, substitution('K', add('b', f('j')), due),
                                     substitution('K', received, add('a', f('i'))), 'F'))
        slots = over('ij', 'X', pi('F', universe, arity(edge('i', 'j'), sums, 'F')))
        types = kinds('XK') + [
            ('edge', arity('X', 'X', universe)), ('add', arity('K', 'K', 'K')), ('zero', 'K'),
            ('le', arity('K', 'K', universe)),
            ('refl', over('uv', 'K', arrow(('id', 'K', 'u', 'v'), le('u', 'v')))),
            ('trans', over('uvw', 'K', arity(le('u', 'v'), le('v', 'w'), le('u', 'w')))),
            ('anti', over('uv', 'K', arity(le('u', 'v'), le('v', 'u'), ('id', 'K', 'u', 'v')))),
            ('mono', over('abcd', 'K', arity(le('a', 'b'), le('c', 'd'),
                                              le(add('a', 'c'), add('b', 'd'))))),
            ('cancel', over('acd', 'K', arrow(le(add('a', 'c'), add('a', 'd')), le('c', 'd')))),
            ('maximum', maximum), ('path', path), ('f', arrow('X', 'K')),
            ('due', arrow('X', 'K')), ('received', arrow('X', 'K')), ('slots', slots),
            ('stationary', pi('j', 'X', substitution('K', due, received))), ('x', 'X'), ('y', 'X')
        ]
        return telescope(types, ('id', 'K', f('x'), f('y')))

    specs = [
        # On Z^4 take the symmetric form with identity diagonal blocks
        # and cross block [[1,1],[1,-1]]. Coordinate programs have d=1,
        # both overlaps are 2, and S=4. The cost of (1,1,-1,0) is -1.
        ('BellQuadratic.vr', 'pi-id', 'bell_quadratic', None,
         'Path<K>(q(h,x),t))->le(zero,t)', 'Path<K>(q(h,x),t))->le(zero,zero)'),
        # Four equal answers give +4 if the final minus sign disappears.
        ('BellControls.vr', 'finite', 'bell_local', 16, 'a1!=b1', 'a1==b1'),
        # Removing the seed makes the right marginal deterministic.
        ('BellControls.vr', 'finite', 'bell_uniform', 4, 'r!=(x && y)', '(x && y)'),
        # This change preserves both uniform marginals but flips 01 and 10.
        ('BellControls.vr', 'finite', 'bell_pr', 2, 'r!=(x && y)', 'r!=(x || y)'),
        # Reversing order admits the two-state toggle.
        ('BellReplay.vr', 'pi-id', 'bell_orbit_sign', None,
         'lt(sub(q(step(i)),q(i)),sub(q(step(j)),q(j)))',
         'lt(sub(q(step(j)),q(j)),sub(q(step(i)),q(i)))'),
        # Without transport of button 1 the dial below has a live repeat.
        ('BellReplay.vr', 'pi-id', 'bell_return', None,
         'p(v(transfer(i))))->p(transfer(b(i)))', 'p(v(transfer(i))))->p(v(transfer(i)))'),
        # A constant encoder forgets the stored bit.
        ('BellReplay.vr', 'pi-id', 'bell_replay_marks', None,
         'p(i))->p(readY(writeY(i)))', 'p(i))->p(i)'),
        # Agreement only at the start cannot control other words.
        ('BellReplay.vr', 'pi-id', 'bell_replay_futures', None,
         'p(readX(i)))->p(readY(j))', 'p(readX(x)))->p(readY(y))'),
        # A report-dependent decoder could return the original report
        # even if every report went to the very same destination.
        ('BellReplay.vr', 'pi-id', 'bell_route_injection', None,
         'decode:meta fn(E)->D>(\n            fn<i:meta X,p:meta fn(D)->Type>(p(decode(target',
         'decode:meta fn(X,E)->D>(\n            fn<i:meta X,p:meta fn(D)->Type>(p(decode(i,target'),
        # On Z, q(t)=|t| and u=-x pass the two-copy test at rest only.
        ('BellReplay.vr', 'pi-id', 'bell_route_diagonal', None,
         'p(add(add(q(t),q(x)),add(q(t),q(u)))))->\n        p(add(q(join(t,x)),q(join(t,u))))',
         'p(add(add(q(e),q(x)),add(q(e),q(u)))))->\n        p(add(q(join(e,x)),q(join(e,u))))'),
        # A constant map merges a transient x into its fixed point y.
        # A zero-length walk from x to x does not imply recurrence.
        ('BellReplay.vr', 'pi-id', 'bell_recurrent', None,
         'm(f(x)),fn<i:meta X>(m(i))->m(f(i)))->m(x)',
         'm(x),fn<i:meta X>(m(i))->m(f(i)))->m(x)'),
        # With only the other silent branch, v can be any action.
        ('BellReplay.vr', 'pi-id', 'bell_silent', None,
         'p(v(x(i))))->p(i)', 'p(x(i)))->p(x(i))'),
        ('BellReplayControls.vr', 'finite', 'bell_unstable', 2, '{ !x }', '{ x }'),
        ('BellReplayControls.vr', 'finite', 'bell_failed_transfer', 3, 'row && button', 'button'),
        ('BellReplayControls.vr', 'finite', 'bell_lost_mark', 2, 'Bool { false }', 'Bool { x }'),
        # A constant step merges a nonrecurrent point into its fixed point.
        ('BellFlow.vr', 'pi-id', 'bell_no_tail', None,
         'Path<X>(f(u),f(v)))->Path<X>(u,v)', 'Path<X>(f(u),f(v)))->Path<X>(f(u),f(v))'),
        # A directed two-cycle with unequal per-slot fluxes is balanced
        # and communicates, but it does not conserve the local totals.
        ('BellFlow.vr', 'pi-id', 'bell_slot_flow', None,
         'p(due(j)))->p(received(j))', 'p(due(j)))->p(due(j))'),
        # Without the return of the previous count, a saturated menu
        # can give the undo lane extra reports and preserve the sum.
        ('BellCapacity.vr', 'pi-id', 'bell_no_plateau', None,
         'test(b(s(i))))->test(q(i))', 'test(b(s(i))))->test(b(s(i)))'),
        # A constant blank register can keep representing the old state
        # without representing either of two distinct terminal states.
        ('BellRegistration.vr', 'pi-id', 'bell_registration', None,
         'memory(a,t,w))->valid(j,w)', 'memory(a,t,w))->valid(i,w)'),
        # A one-bit store can repeatedly erase the old pair and still
        # have a separate fresh mark, as in bell_erased_carry below.
        ('BellRegistration.vr', 'pi-id', 'bell_clock_embedding', None,
         'carry(i,u),carry(i,v)))->same(i,u,v)', 'carry(i,u),carry(i,v)))->same(i,u,u)'),
        # In an alternating binary stream both symbols occur but only
        # one precedes the initial one-symbol block. The number of
        # distinct blocks stays two when the length grows from 1 to 2.
        ('BellRegistration.vr', 'pi-id', 'bell_echo_layer', None,
         'Path<X>(branch(b),t))->short(next(t),origin)', 'Path<X>(branch(b),t))->short(next(t),next(t))'),
        ('BellRegistrationControls.vr', 'finite', 'bell_private_input', 4, '{ t!=a }', '{ t }'),
        ('BellRegistrationControls.vr', 'finite', 'bell_erased_carry', 2,
         'fn erase(x:Bool)->Bool { false }', 'fn erase(x:Bool)->Bool { x }'),
        ('BellRegistrationControls.vr', 'finite', 'bell_reused_birth', 2,
         'fn permute(x:Bool)->Bool { !x }', 'fn permute(x:Bool)->Bool { false }'),
        # Keeping the bit removes the merge. Keeping all reports
        # removes the selection effect while preserving the raw cycle.
        ('BellFlowControls.vr', 'finite', 'bell_transient', 2, '{ false }', '{ x }'),
        ('BellFlowControls.vr', 'finite', 'bell_filtered', 8, '{ (a==b)==relation }', '{ true }'),
    ]
    return {
        'bell_quadratic': expected_bound,
        'bell_orbit_sign': expected_orbit_sign,
        'bell_return': expected_return,
        'bell_replay_marks': expected_replay_marks,
        'bell_replay_futures': expected_replay_futures,
        'bell_route_injection': expected_route_injection,
        'bell_route_diagonal': expected_route_diagonal,
        'bell_recurrent': expected_recurrent,
        'bell_silent': expected_silent,
        'bell_no_tail': expected_no_tail,
        'bell_slot_flow': expected_slot_flow,
        'bell_no_plateau': expected_no_plateau,
        'bell_registration': expected_registration,
        'bell_clock_embedding': expected_clock_embedding,
        'bell_echo_layer': expected_echo_layer,
    }, specs
