"""Native gate, detached action and orbit contracts, specified independently."""


def install(app, arity, pi, arrow, quantify, telescope, substitution, universe):
    def op(name):
        return lambda *args: app(name, *args)

    def kinds(names):
        return [(name, universe) for name in names]

    def path(carrier, source, target):
        return ('id', carrier, source, target)

    action, m = op('act'), op('m')
    family = arrow('S', {'Universe': {'Concrete': 1}})

    def expected_orbit():
        route, gate, model = map(op, ('route', 'gate', 'model'))
        step = [('a', 'A'), ('i', 'S')]
        after = route('a', 'i')

        def equivariant(law):
            return quantify(step, substitution('S', route('a', law('i')), law(after)))

        word = pi('m', family, arity(m('x'), quantify(step, arrow(m('i'), m(after))), m('y')))
        return telescope(kinds('SA') + [
            ('route', arity('A', 'S', 'S')), ('gate', arrow('S', 'S')), ('model', arrow('S', 'S')),
            ('first', equivariant(gate)), ('second', equivariant(model)), ('x', 'S'), ('y', 'S'),
            ('seed', substitution('S', gate('x'), model('x'))), ('path', word)
        ], path('S', gate('y'), model('y')))

    def expected_neutral():
        i, j, k = 'ijk'
        triple = [(name, 'A') for name in (i, j, k)]
        assoc = quantify(triple, substitution('A', action(action(i, j), k), action(i, action(j, k))))
        cancel = quantify(triple, arrow(path('A', action(i, j), action(i, k)), path('A', j, k)))
        subst = quantify([(i, 'A'), (j, 'A'), ('p', arrow('A', universe))],
                         arity(path('A', i, j), app('p', i), app('p', j)))
        identity = path('A', action('e', 'z'), 'z')
        detach = path('A', action(action('y', 'e'), 'z'), action('y', 'z'))
        return telescope([
            ('A', universe), ('act', arity('A', 'A', 'A')),
            ('assoc', assoc), ('cancel', cancel), ('subst', subst),
            ('x', 'A'), ('e', 'A'), ('seed', path('A', action('x', 'e'), 'x')),
            ('y', 'A'), ('z', 'A'), ('R', universe), ('use', arity(identity, detach, 'R'))
        ], 'R')

    def expected_line():
        pack, contact = op('pack'), op('contact')
        refs = [('r', 'R'), ('s', 'R')]
        pair = [('x', 'A'), ('y', 'A')]
        local = quantify(refs + pair, substitution(
            'S', contact(pack('r', 'x'), pack('s', 'y')), pack('s', action('x', 'y'))))
        detach = quantify(pair, substitution('A', action(action('x', 'e'), 'y'), action('x', 'y')))
        step = quantify([('u', 'S'), ('t', 'R')], arrow(m('u'), m(contact('u', pack('t', 'e')))))
        run = pi('m', family, arity(m(pack('r', 'x')), step, m('last')))
        return telescope(kinds('SAR') + [
            ('pack', arity('R', 'A', 'S')), ('contact', arity('S', 'S', 'S')),
            ('act', arity('A', 'A', 'A')), ('e', 'A'), ('local', local), ('detach', detach),
            ('r', 'R'), ('x', 'A'), ('last', 'S'), ('run', run), ('s', 'R'), ('z', 'A')
        ], path('S', contact('last', pack('s', 'z')), pack('s', action('x', 'z'))))

    types = {
        'assembly_orbit': expected_orbit,
        'assembly_neutral': expected_neutral,
        'assembly_line': expected_line,
    }
    logic = 'InquiryAssemblyGate.vr'
    finite = 'InquiryAssemblyGateControls.vr'
    specs = [
        (logic, 'pi-id', 'assembly_orbit', None,
         'p(route(a,gate(i))))->p(gate(route(a,i)))', 'p(route(a,gate(i))))->p(route(a,gate(i)))'),
        (logic, 'pi-id', 'assembly_neutral', None,
         'seed:Path<A>(act(x,e),x)', 'seed:Path<A>(act(e,x),x)'),
        (logic, 'pi-id', 'assembly_line', None,
         'm(u))->m(contact(u,pack(t,e)))', 'm(u))->m(contact(u,pack(t,x)))'),
        (finite, 'finite', 'assembly_balance', 16,
         '(a==b) && (c==d) && (a!=c)', '(a==b) && (c==d) && (a==c)'),
        (finite, 'finite', 'assembly_symmetry', 16,
         '(a!=b) && (c!=d)', '(a!=b) && (c==d)'),
        (finite, 'finite', 'assembly_contact', 16,
         'packed(d,mirror(r,x),a,r,x)', 'packed(a,mirror(r,x),d,r,x)'),
        (finite, 'finite', 'assembly_reference', 16,
         'out(code(s,y),f)!=s', 'out(code(s,y),f)!=r'),
        (finite, 'finite', 'assembly_detached', 32,
         'half(child,code(t,z),mirror(t,z),s)', 'half(child,code(t,z),mirror(t,z),r)'),
        (finite, 'finite', 'assembly_boundary', 16,
         'half(code(r,x),b,c,r)', 'half(code(r,x),b,!b,r)'),
        (finite, 'finite', 'assembly_switch', 16,
         'half(a,b,f,d)', 'half(a,b,e,d)'),
        (finite, 'finite', 'assembly_seed', 4,
         'half(false,false,u,v)', 'half(false,false,u,u)'),
        (finite, 'finite', 'assembly_inherit', 8,
         'let l = send(p,p,false)', 'let l = send(p,p,true)'),
        (finite, 'finite', 'assembly_projection', 8,
         '((child==y)==(y==e))', '(child==y)'),
    ]
    return types, specs


def check_controls(source, compact, expect):
    """Generate the raw wiring and all permutations apart from the source."""
    from itertools import permutations
    body = compact(source)

    def require(fragment):
        expect(body.count(compact(fragment)) == 1, 'wrong assembly gate control: ' + fragment.split('{', 1)[0])

    def test(name, inputs, claim):
        args = ','.join(f'{arg}:Bool' for arg in inputs)
        require(f'fn assembly_{name}({args})->Bool ensures result {{ {claim} }}')

    def pulse(flag, inputs, outputs):
        expect(len(inputs) == len(outputs) == 4, 'a contact must have four ports')
        decision = f'let {flag} = half({",".join(inputs)}); '
        return decision + ''.join(f'let {dst} = out({src},{flag}); '
                                  for src, dst in zip(inputs, outputs) if dst)

    require('fn half(a:Bool,b:Bool,c:Bool,d:Bool)->Bool { '
            '((a!=b) && (c!=d)) || ((a==b) && (c==d) && (a!=c)) }')
    require('fn out(bit:Bool,flip:Bool)->Bool { bit!=flip }')
    require('fn two(a:Bool,b:Bool,c:Bool,d:Bool)->Bool { '
            '(a && b) || (c && d) || ((a || b) && (c || d)) }')
    require('fn three(a:Bool,b:Bool,c:Bool,d:Bool)->Bool { '
            '(a && b && (c || d)) || (c && d && (a || b)) }')
    inverse = ' && '.join(f'(out({dst},g)=={src})' for src, dst in zip('abcd', 'ijkl'))
    test('balance', 'abcd', pulse('f', 'abcd', 'ijkl') +
         'let g = half(i,j,k,l); (f==(two(a,b,c,d) && !three(a,b,c,d))) && '
         '((a || b || c || d)==(i || j || k || l)) && (two(a,b,c,d)==two(i,j,k,l)) && '
         '(three(a,b,c,d)==three(i,j,k,l)) && ((a && b && c && d)==(i && j && k && l)) && ' + inverse)
    orders = [','.join(order) for order in permutations('abcd')]
    test('symmetry', 'abcd', f'let f = half({orders[0]}); ' +
         ' && '.join(f'(f==half({order}))' for order in orders[1:]))

    require('fn code(r:Bool,x:Bool)->Bool { x!=r }')
    require('fn mirror(r:Bool,x:Bool)->Bool { !code(r,x) }')
    require('fn packed(a:Bool,b:Bool,c:Bool,r:Bool,x:Bool)->Bool { '
            '(a==code(r,x)) && (b==mirror(r,x)) && (c==r) }')
    inputs = ('code(r,x)', 'code(s,y)', 'mirror(s,y)', 'r')
    test('contact', 'rsxy', pulse('f', inputs, 'abcd') +
         'packed(d,mirror(r,x),a,r,x) && packed(b,c,s,s,x!=y) && (packed(a,mirror(r,x),d,r,x)==!x)')
    require('fn result_bit(r:Bool,s:Bool,x:Bool,y:Bool)->Bool { '
            'let f = half(code(r,x),code(s,y),mirror(s,y),r); out(code(s,y),f)!=s }')
    test('reference', 'rsxy',
         'let v = result_bit(r,s,x,y); (v==result_bit(!r,s,x,y)) && (v==result_bit(r,!s,x,y)) && '
         '(v==result_bit(!r,!s,x,y)) && (v==(x!=y))')
    first = ('code(r,x)', 'code(s,false)', 'mirror(s,false)', 'r')
    second = ('child', 'code(t,z)', 'mirror(t,z)', 's')
    test('detached', 'rstxz',
         pulse('f', first, (None, 'child', 'other', None)) + pulse('g', second, 'abcd') +
         'packed(child,other,s,s,x) && packed(d,other,a,s,x) && '
         'packed(b,c,t,t,x!=z) && ((b!=t)==result_bit(r,t,x,z))')
    test('boundary', 'rxbc',
         'let f = half(code(r,x),b,c,r); let intact = packed(out(r,f),mirror(r,x),out(code(r,x),f),r,x); '
         'let valid = out(b,f)!=out(c,f); (valid==(b!=c)) && (intact==(valid || (!x && (r==b))))')
    test('switch', 'xpyr',
         pulse('first', 'xprr', 'abcd') + pulse('second', ('c', 'y', '!y', 'r'), 'euvf') +
         pulse('third', 'abfd', (None, None, 'g', 'h')) +
         'let z = y!=((x!=r) && (p!=r)); (out(a,third)==x) && (out(b,third)==p) && '
         '(g==r) && (h==r) && (e==r) && (u==z) && (v==!z)')
    require('fn send(x:Bool,p:Bool,y:Bool)->Bool { let f = half(x,p,false,false); '
            'let c = out(false,f); let g = half(c,y,!y,false); out(y,g) }')
    test('seed', 'uv', pulse('f', ('false','false','u','v'), ('a','b',None,None)) +
         '(out(u,f)==(u && !v)) && (out(v,f)==(v && !u)) && (a==(u && v)) && (b==a) && '
         '(send(a,b,false)==a) && (send(b,a,false)==b)')
    test('inherit', 'pxy', 'let l = send(p,p,false); (l==p) && (send(l,l,false)==l) && '
         '(send(x,l,y)==(y!=(x && p)))')
    require('fn project(x:Bool,y:Bool)->Bool { y }')
    test('projection', 'eyz',
         'let child = project(y,e); (project(e,e)==e) && (project(e,z)!=project(e,!z)) && '
         '(project(project(e,y),z)==project(e,project(y,z))) && '
         '(project(e,z)==z) && (project(child,z)==project(y,z)) && ((child==y)==(y==e))')
