"""Independent statement and negative controls for both Bell profiles."""


def check_controls(source, compact, expect):
    """Tie the finite contracts to the signed CHSH rows and both fair seeds."""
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


def install(app, arity, pi, arrow, quantify, telescope, substitution, universe):
    def expected_bound():
        def scalar(names, body):
            return quantify([(name, 'K') for name in names], body)

        def row(names, body):
            return quantify([('h', 'I')] + [(name, fiber) for name in names], body)

        def equal(x, y):
            return substitution('K', x, y)

        def op(name):
            return lambda *args: app(name, *args)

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
    ]
    return {'bell_quadratic': expected_bound}, specs
