"""Independent specifications and mutations for reversible copying and recycling."""


def install(app, arity, pi, arrow, quantify, telescope, substitution, universe):
    def op(name):
        return lambda *args: app(name, *args)

    def kinds(names):
        return [(name, universe) for name in names]

    def over(names, carrier, result):
        return quantify([(name, carrier) for name in names], result)

    def path(carrier, source, target):
        return ('id', carrier, source, target)

    code, act, back, m = map(op, ('code', 'act', 'back', 'm'))

    def expected_resource():
        def inverse(f, g):
            return quantify([('x', 'X'), ('u', 'T')],
                            substitution('T', f('x', g('x', 'u')), 'u'))

        target = code('x')
        def copy(t):
            return substitution('T', act('x', t), target)

        reset = substitution('T', back('x', target), 't')
        unique = pi('u', 'T', arity(copy('t'), copy('u'), path('T', 'u', 't')))
        use = arity(arrow(copy('t'), path('T', back('x', target), 't')),
                    arrow(reset, path('T', act('x', 't'), target)), unique, 'R')
        contact = arity('X', 'T', 'T')
        return telescope(kinds('XT') + [
            ('code', arrow('X', 'T')), ('act', contact), ('back', contact),
            ('undo', inverse(back, act)), ('redo', inverse(act, back)),
            ('x', 'X'), ('t', 'T'), ('R', universe), ('use', use)
        ], 'R')

    def expected_trace():
        init, edge, visible, rest = map(op, ('init', 'edge', 'visible', 'rest'))

        def aligned(before, after):
            return pi('a', 'A', over('ijuv', 'S', arity(
                edge('a', 'i', 'u'), edge('a', 'j', 'v'), before, after)))

        def agree(u, v):
            return path('V', visible(u), visible(v)), path('E', rest(u), rest(v))

        distinct = over('de', 'D', arrow(path('S', init('d'), init('e')), path('D', 'd', 'e')))
        reverse = aligned(path('S', 'u', 'v'), path('S', 'i', 'j'))
        joint = over('uv', 'S', arity(*agree('u', 'v'), path('S', 'u', 'v')))
        run = pi('m', arity('S', 'S', universe), arity(
            m(init('d'), init('e')), aligned(m('i', 'j'), m('u', 'v')), m('l', 'r')))
        same, lost = agree('l', 'r')
        return telescope(kinds('DSAVE') + [
            ('init', arrow('D', 'S')), ('distinct', distinct),
            ('edge', arity('A', 'S', 'S', universe)), ('reverse', reverse),
            ('visible', arrow('S', 'V')), ('rest', arrow('S', 'E')), ('joint', joint),
            ('d', 'D'), ('e', 'D'), ('l', 'S'), ('r', 'S'), ('run', run),
            ('same', same), ('lost', lost)
        ], path('D', 'd', 'e'))

    def expected_relay():
        blank = app('blank', 'j')
        wire = app('wire', 'i', 'j')
        link = [('i', 'I'), ('j', 'I')]
        hop = link + [('a', 'T')]
        contact = arity('I', 'I', 'T', 'T', 'T')
        subst = quantify([('a', 'T'), ('b', 'T'), ('p', arrow('T', universe))],
                         arity(path('T', 'a', 'b'), app('p', 'a'), app('p', 'b')))

        def output(a, b):
            return act('i', 'j', a, b)

        def reset(b):
            return path('T', back('i', 'j', 'a', output('a', b)), b)

        copy = quantify(link + [('x', 'X')], arrow(wire,
                        path('T', output(code('i', 'x'), blank), code('j', 'x'))))
        undo = quantify(hop + [('b', 'T')], arrow(wire, reset('b')))
        start, end = m('src', code('src', 'x')), m('dst', 'y')
        here, there = m('i', 'a'), m('j', output('a', blank))
        pred = arity('I', 'T', universe)
        run = pi('m', pred, arity(start, quantify(hop, arity(wire, here, there)), end))
        restore = pi('m', pred, arity(end, quantify(hop, arity(wire, reset(blank), there, here)), start))
        use = arity(path('T', 'y', code('dst', 'x')), restore, 'R')
        return telescope(kinds('IXT') + [
            ('wire', arity('I', 'I', universe)), ('code', arity('I', 'X', 'T')),
            ('blank', arrow('I', 'T')), ('act', contact), ('back', contact),
            ('subst', subst), ('copy', copy), ('undo', undo),
            ('x', 'X'), ('src', 'I'), ('dst', 'I'), ('y', 'T'), ('run', run),
            ('R', universe), ('use', use)
        ], 'R')

    def expected_stock():
        add, s = op('add'), op('s')
        shift = over('ij', 'N', substitution('N', add(s('i'), 'j'), add('i', s('j'))))
        reorder = over('ijr', 'N', substitution('N', add(add('i', 'j'), 'r'), add(add('i', 'r'), 'j')))
        extend = over('ijr', 'N', arrow(path('N', 'i', 'j'), path('N', add('i', 'r'), add('j', 'r'))))
        blank, copy = m(s('i'), 'j', 'k'), m('i', s('j'), 'k')
        supply = over('ijkr', 'N', arrow(m('i', 'j', 'k'), m(add('i', 'r'), 'j', add('k', 'r'))))
        run = pi('m', arity('N', 'N', 'N', universe),
                 arity(m('b', 'c', add('b', 'c')), over('ijk', 'N', arrow(blank, copy)),
                       over('ijk', 'N', arrow(copy, blank)), supply, m('u', 'v', 'budget')))
        return telescope([
            ('N', universe), ('s', arrow('N', 'N')), ('add', arity('N', 'N', 'N')),
            ('shift', shift), ('reorder', reorder), ('extend', extend),
            ('b', 'N'), ('c', 'N'), ('u', 'N'), ('v', 'N'), ('budget', 'N'), ('run', run)
        ], path('N', add('u', 'v'), 'budget'))

    types = {
        'exchange_resource': expected_resource,
        'exchange_trace': expected_trace,
        'exchange_relay': expected_relay,
        'exchange_stock': expected_stock,
    }
    specs = [
        # One-way reset, lost predecessor, wrong blank and free copying.
        ('InquiryExchange.vr', 'pi-id', 'exchange_resource', None,
         'p(act(x,back(x,u))))->p(u)', 'p(act(x,back(x,u))))->p(act(x,back(x,u)))'),
        ('InquiryExchange.vr', 'pi-id', 'exchange_trace', None,
         'Path<S>(u,v))->Path<S>(i,j)', 'Path<S>(u,v))->Path<S>(u,v)'),
        ('InquiryExchange.vr', 'pi-id', 'exchange_relay', None,
         'm(i,a))->m(j,act(i,j,a,blank(j)))', 'm(i,a))->m(j,act(i,j,a,blank(i)))'),
        ('InquiryExchange.vr', 'pi-id', 'exchange_stock', None,
         'm(s(i),j,k))->m(i,s(j),k)', 'm(i,j,k))->m(i,s(j),k)'),
        ('InquiryExchangeControls.vr', 'finite', 'exchange_table', 256,
         'apart(c,d,e,f) && apart(c,d,g,h)', 'apart(c,d,g,h)'),
        ('InquiryExchangeControls.vr', 'finite', 'exchange_rails', 16,
         'route(!t,t,mode)', 'route(!t,t,!mode)'),
        ('InquiryExchangeControls.vr', 'finite', 'exchange_calibration', 8,
         '((l!=r) && (t==l))', '(l!=r)'),
        ('InquiryExchangeControls.vr', 'finite', 'exchange_order', 8,
         'turn(home,last,u,!u)', 'turn(middle,last,u,!u)'),
        ('InquiryExchangeControls.vr', 'finite', 'exchange_residue', 16,
         'route(t,!d,swap)', 'route(t,d,swap)'),
    ]
    return types, specs


def check_controls(source, compact, expect):
    """Reconstruct the branch classification and bind both stroke orders."""
    from itertools import combinations, product
    body = compact(source)

    def require(fragment):
        expect(body.count(compact(fragment)) == 1, 'wrong exchange control: ' + fragment.split('{', 1)[0])

    def test(name, inputs, claim):
        args = ','.join(f'{arg}:Bool' for arg in inputs)
        require(f'fn exchange_{name}({args})->Bool ensures result {{ {claim} }}')

    require('fn apart(a:Bool,b:Bool,c:Bool,d:Bool)->Bool { (a!=c) || (b!=d) }')
    ports = list(product((False, True), repeat=2))
    rows = ('ab', 'cd', 'ef', 'gh')

    def literals(row, bits):
        return ' && '.join(name if bit else '!' + name for name, bit in zip(row, bits))

    def permute(swap):
        return ' && '.join(literals(row, pair[::-1] if swap else pair) for row, pair in zip(rows, ports))

    weight = ' && '.join(f'({row[0]}!={row[1]})' if sum(pair) == 1 else literals(row, pair)
                          for row, pair in zip(rows, ports))
    injective = ' && '.join('apart(' + ','.join(x + y) + ')' for x, y in combinations(rows, 2))
    test('table', ''.join(rows),
         f'let weight = {weight}; let injective = {injective}; '
         f'let identity = {permute(False)}; let swap = {permute(True)}; '
         '(weight && injective)==(identity || swap)')

    require('fn route(a:Bool,b:Bool,swap:Bool)->Bool { if swap { b } else { a } }')
    require('fn flag(x:Bool,l:Bool,r:Bool)->Bool { if x { r } else { l } }')
    require('fn turn(x:Bool,t:Bool,l:Bool,r:Bool)->Bool { route(t,!t,flag(x,l,r)) }')
    test('rails', 'xtlr',
         'let mode = flag(x,l,r); let first = turn(x,t,l,r); let second = route(!t,t,mode); '
         '(first!=second) && (first==(t!=mode)) && (turn(x,first,l,r)==t)')
    test('calibration', 'lrt',
         'let copy = !turn(false,t,l,r) && turn(true,t,l,r); '
         'let reset = (turn(false,false,l,r)==t) && (turn(true,true,l,r)==t); '
         'let other = !turn(false,!t,l,r) && turn(true,!t,l,r); '
         '(copy==((l!=r) && (t==l))) && (copy==reset) && !(copy && other)')
    test('order', 'xtu',
         'let middle = turn(x,t,t,!t); let last = turn(middle,u,u,!u); '
         'let end = turn(middle,last,u,!u); let home = turn(x,middle,t,!t); '
         'let early = turn(home,last,u,!u); '
         '(middle==x) && (last==x) && (end==u) && (home==t) && ((early==u)==(x==t))')
    test('residue', ('x', 't', 'd', 'swap'),
         'let left = turn(x,route(d,t,swap),t,!t); let right = turn(x,route(!d,t,swap),t,!t); '
         'let first = route(t,d,swap); let second = route(t,!d,swap); let undone = turn(x,left,t,!t); '
         '(((left==x) && (right==x))==swap) && ((first!=second)==swap) && '
         '(route(undone,first,swap)==d) && (route(first,undone,swap)==t)')
