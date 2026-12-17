"""Independent logical types, finite tables and negative tests for birth counts."""


def install(app, arity, pi, arrow, quantify, telescope, substitution, universe):
    def op(name):
        return lambda *args: app(name, *args)

    def kinds(names):
        return [(name, universe) for name in names]

    def over(names, carrier, result):
        return quantify([(name, carrier) for name in names], result)

    def path(carrier, u, v):
        return ('id', carrier, u, v)

    def expected_replay():
        old, fine, rep, pick, act = map(op, ('old', 'fine', 'rep', 'pick', 'act'))
        section = pi('w', 'W', substitution('D', fine('w'), fine(rep(fine('w')))))
        keep = over('uv', 'W', pi('p', arrow('C', universe),
                    arity(substitution('D', fine('u'), fine('v')),
                          app('p', old('u')), app('p', old('v')))))
        a, b = pick(old('w')), act(fine('w'))
        use = pi('act', arrow('D', 'A'), arity(pi('w', 'W', substitution('A', a, b)),
                                               pi('w', 'W', substitution('A', b, a)), 'R'))
        return telescope(kinds('WCDA') + [
            ('old', arrow('W', 'C')), ('fine', arrow('W', 'D')), ('rep', arrow('D', 'W')),
            ('section', section), ('keep', keep), ('pick', arrow('C', 'A')),
            ('R', universe), ('use', use)
        ], 'R')

    add, mul, le, lt = map(op, ('add', 'mul', 'le', 'lt'))
    count, pick, m = map(op, ('count', 'pick', 'm'))

    def expected_common():
        def maximizes(action):
            return quantify([('i', 'I'), ('b', 'A'), ('t', 'K')],
                            arrow(path('K', count('i', 'b'), 't'), le('t', count('i', action))))

        def census(left, right):
            step = quantify([('i', 'I'), ('u', 'K'), ('v', 'K')], arrow(m('u', 'v'),
                            m(add('u', count('i', 'a')), add('v', count('i', pick('i'))))))
            return pi('m', arity('K', 'K', universe), arity(m(left, right), step, m('lo', 'hi')))

        def law(names, *types):
            return over(names, 'K', arity(*types))

        tie = le('hi', 'lo')
        necessary = quantify([('j', 'I'), ('b', 'A')], arrow(tie, le(count('j', 'b'), count('j', 'a'))))
        return telescope(kinds('IAK') + [
            ('zero', 'K'), ('add', arity('K', 'K', 'K')), ('le', arity('K', 'K', universe)),
            ('refl', le('zero', 'zero')),
            ('trans', law('uvw', le('u', 'v'), le('v', 'w'), le('u', 'w'))),
            ('mono', law('uvcd', le('u', 'v'), le('c', 'd'), le(add('u', 'c'), add('v', 'd')))),
            ('cancel', law('uvcd', le('c', 'd'), le(add('v', 'd'), add('u', 'c')), le('v', 'u'))),
            ('count', arity('I', 'A', 'K')), ('pick', arrow('I', 'A')), ('best', maximizes(pick('i'))),
            ('a', 'A'), ('lo', 'K'), ('hi', 'K'), ('fold', census('zero', 'zero')),
            ('first', pi('j', 'I', census(count('j', 'a'), count('j', pick('j'))))),
            ('R', universe), ('use', arity(le('lo', 'hi'), necessary, arrow(maximizes('a'), tie), 'R'))
        ], 'R')

    successor = op('s')
    ind = quantify([('m', arrow('N', universe)), ('i', 'N')],
                   arity(m('z'), pi('j', 'N', arrow(m('j'), m(successor('j')))), m('i')))
    natural = [('N', universe), ('z', 'N'), ('s', arrow('N', 'N')), ('ind', ind)]

    def expected_lineage():
        X, Y, send, px, py, B = map(op, ('X', 'Y', 'send', 'px', 'py', 'B'))
        step = successor('i')

        def injective(t):
            hit = path(Y(t), send(t, 'u'), send(t, 'v'))
            return over('uv', X(t), arrow(hit, path(X(t), 'u', 'v')))

        def excluded(t):
            return quantify([('u', X(t)), ('F', universe)], arrow(B(t, send(t, 'u')), 'F'))

        def indexed(domain, target):
            return pi('i', 'N', arrow(domain, target))

        subst = quantify([('i', 'N'), ('u', Y('i')), ('v', Y('i')), ('p', arrow(Y('i'), universe))],
                         arity(path(Y('i'), 'u', 'v'), app('p', 'u'), app('p', 'v')))
        commute = quantify([('i', 'N'), ('u', X(step))],
                           substitution(Y('i'), py('i', send(step, 'u')), send('i', px('i', 'u'))))
        siblings = pi('i', 'N', over('uv', X(step),
                      arity(path(X('i'), px('i', 'u'), px('i', 'v')),
                            path(Y(step), send(step, 'u'), send(step, 'v')), path(X(step), 'u', 'v'))))
        prior = quantify([('i', 'N'), ('y', Y(step))], arrow(B(step, 'y'), B('i', py('i', 'y'))))
        return telescope(natural + [
            ('X', arrow('N', universe)), ('Y', arrow('N', universe)), ('send', indexed(X('i'), Y('i'))),
            ('px', indexed(X(step), X('i'))), ('py', indexed(Y(step), Y('i'))),
            ('subst', subst), ('commute', commute), ('roots', injective('z')), ('siblings', siblings),
            ('B', indexed(Y('i'), universe)), ('gap', excluded('z')), ('prior', prior),
            ('n', 'N'), ('R', universe), ('use', arity(injective('n'), excluded('n'), 'R'))
        ], 'R')

    def expected_growth():
        x, y = op('x'), op('y')

        def rule(names, *types):
            return over(names, 'N', arity(*types))

        def equation(names, left, right):
            return over(names, 'N', substitution('N', left, right))

        u, v, w, c, d = 'uvwcd'
        binary = arity('N', 'N', 'N')
        order = arity('N', 'N', universe)
        return telescope(natural + [
            ('add', binary), ('mul', binary), ('le', order), ('lt', order),
            ('refl', rule('uv', path('N', u, v), le(u, v))),
            ('weak', rule('uv', lt(u, v), le(u, v))),
            ('gap', rule('uv', lt(u, v), le(successor(u), v))),
            ('below', rule('uvw', le(u, v), lt(v, w), lt(u, w))),
            ('above', rule('uvw', lt(u, v), le(v, w), lt(u, w))),
            ('mono', rule('uvcd', le(u, v), le(c, d), le(mul(u, c), mul(v, d)))),
            ('scale', rule('ucd', lt('z', u), lt(c, d), lt(mul(u, c), mul(u, d)))),
            ('positive', rule('uv', lt('z', u), lt('z', v), lt('z', mul(u, v)))),
            ('cancel', rule('uvw', lt(mul(u, w), mul(v, w)), lt(u, v))),
            ('combine', rule('uvcd', le(u, v), lt(c, d), lt(add(u, c), add(v, d)))),
            ('zero', equation('u', 'z', mul('z', u))),
            ('left', equation('uv', add(mul(u, v), v), mul(successor(u), v))),
            ('right', equation('uv', add(mul(u, v), u), mul(u, successor(v)))),
            ('assoc', equation('uvw', mul(mul(u, v), w), mul(u, mul(v, w)))),
            ('swap', equation('uvw', mul(mul(u, v), w), mul(mul(u, w), v))),
            ('a', 'N'), ('b', 'N'), ('nonneg', le('z', 'a')), ('more', lt('a', 'b')),
            ('x', arrow('N', 'N')), ('y', arrow('N', 'N')),
            ('initial', le(x('z'), y('z'))), ('live', lt('z', y('z'))),
            ('birthX', equation('i', mul(x('i'), 'a'), x(successor('i')))),
            ('birthY', equation('i', mul(y('i'), 'b'), y(successor('i')))),
            ('k', 'N'), ('n', 'N'), ('time', le(mul('k', 'b'), 'n'))
        ], lt(mul('k', x('n')), y('n')))

    types = {
        'birth_replay': expected_replay,
        'birth_common': expected_common,
        'birth_lineage': expected_lineage,
        'birth_growth': expected_growth,
    }
    specs = [
        # Forgetting, omitted classes, spontaneous labels and neutral growth.
        ('InquiryBirth.vr', 'pi-id', 'birth_replay', None, 'p(old(u)))->p(old(v))', 'p(old(u)))->p(old(u))'),
        ('InquiryBirth.vr', 'pi-id', 'birth_common', None, 'm(count(j,a),count(j,pick(j)))', 'm(zero,zero)'),
        ('InquiryBirth.vr', 'pi-id', 'birth_lineage', None,
         'B(s(i),y))->B(i,py(i,y))', 'B(s(i),y))->B(s(i),y)'),
        ('InquiryBirth.vr', 'pi-id', 'birth_growth', None, 'more:lt(a,b)', 'more:le(a,b)'),
        ('InquiryBirthControls.vr', 'finite', 'birth_table', 16,
         'best(a,b) && best(c,d)', 'best(a,b) || best(c,d)'),
        ('InquiryBirthControls.vr', 'finite', 'birth_wiring', 8, 'opens(true,y)', 'opens(true,x)'),
        ('InquiryBirthControls.vr', 'finite', 'birth_reversal', 16,
         'respond(!k,p,q)', 'respond(!j,p,q)'),
        ('InquiryBirthControls.vr', 'finite', 'birth_debit', 8,
         'opens(false,false) && !c', 'opens(false,false)'),
        ('InquiryBirthControls.vr', 'finite', 'birth_survival', 8, '!shared && extra', 'extra'),
        ('InquiryBirthControls.vr', 'finite', 'birth_triple', 9, 'both(i,j,Port.C)', 'both(i,j,Port.B)'),
    ]
    return types, specs


def check_controls(source, compact, expect):
    """Bind all finite claims to the slot comparison, contacts and incidence table."""
    body = compact(source)

    def require(fragment):
        expect(body.count(compact(fragment)) == 1, 'wrong birth control: ' + fragment.split('{', 1)[0])

    def test(name, inputs, claim, carrier='Bool'):
        args = ','.join(f'{arg}:{carrier}' for arg in inputs)
        require(f'fn birth_{name}({args})->Bool ensures result {{ {claim} }}')

    # A strict lead crosses one of the two positive count thresholds.
    thresholds = ' || '.join(f'((x {op} y) && !(u {op} v))' for op in ('||', '&&'))
    require(f'fn more(x:Bool,y:Bool,u:Bool,v:Bool)->Bool {{ {thresholds} }}')
    require('fn best(x:Bool,y:Bool)->Bool { x || !y }')
    test('table', 'abcd',
         'let x = a || b; let y = c || d; '
         'let left = best(a,b) && best(c,d); let right = best(b,a) && best(d,c); '
         '!more(a,c,x,y) && !more(b,d,x,y) && (more(x,y,a,c)==!left) && (more(x,y,b,d)==!right)')
    require('fn opens(site:Bool,a:Bool)->Bool { site==a }')
    common = 'let u = opens(false,a); let v = opens(true,a); '
    test('wiring', 'axy', common +
         'let l = opens(false,x); let r = opens(true,y); '
         '(u!=v) && (more(l,r,u,v)==(!x && y)) && (more(u,v,l,r)==(x && !y))')
    require('fn respond(j:Bool,p:Bool,q:Bool)->Bool { if j { q } else { p } }')
    test('reversal', 'jkpq',
         'let a=opens(false,respond(j,p,q)); let b=opens(true,respond(!j,p,q)); '
         'let c=opens(false,respond(k,p,q)); let d=opens(true,respond(!k,p,q)); '
         'let left=(a && c) || (a && d); let right=(b && c) || (b && d); '
         'let all=a && b && c && d; ((left || right)==((p==q) || ((j==p) && (k==p)))) && '
         '((left!=right)==(p==q)) && (all==((p!=q) && (j==p) && (k==p)))')
    test('debit', 'acd', common +
         'let l = opens(false,false) && !c; let r = opens(true,true) && !d; '
         '(more(l,r,u,v)==(!c && !d)) && (more(u,v,l,r)==(c && d))')
    test('survival', ('base', 'extra', 'shared'),
         'let first = base || (shared && extra); let second = !shared && extra; '
         '!more(base,false,first,second) && (more(first,second,base,false)==(extra && !(base && shared)))')

    # All off-diagonal entries are live. Cycle through the three
    # commands to exhibit a split policy, and test each common action.
    ports = ('Port.A', 'Port.B', 'Port.C')
    require('type Port is A | B | C;')
    rows = ','.join(f'{p}=>match a {{ {p}=>false,_=>true }}' for p in ports)
    require('fn admits(i:Port,a:Port)->Bool { match i { ' + rows + ' } }')
    require('fn both(i:Port,j:Port,a:Port)->Bool { admits(i,a) && admits(j,a) }')
    pair = ' || '.join(f'both(i,j,{p})' for p in ports)
    shared = ' && '.join(f'admits({p},i)' for p in ports)
    split = ' && '.join(f'admits({p},{q})' for p, q in zip(ports, ports[1:] + ports[:1]))
    test('triple', 'ij', f'({pair}) && !({shared}) && {split}', 'Port')
