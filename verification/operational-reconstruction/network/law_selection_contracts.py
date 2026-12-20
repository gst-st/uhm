"""Independent dependent types for contextual tests and transport across scales."""


def install(app, arity, pi, arrow, quantify, telescope, universe):
    def op(name):
        return lambda *args: app(name, *args)

    def vars_of(names, carrier):
        return [(name, carrier) for name in names]

    def relation(carrier):
        return arity(carrier, carrier, universe)

    def transitive(carrier, rel):
        return quantify(vars_of('ijr', carrier), arity(rel('i', 'j'), rel('j', 'r'), rel('i', 'r')))

    m, d, E, M, read = map(op, ('m', 'd', 'E', 'M', 'read'))

    def contexts(rel, backwards=False):
        # The same four constructors act on evaluations going forward
        # and on distinguishing experiments going back to their inputs.
        def extend(args, first, second):
            before, after = rel('i', 'j'), rel(first, second)
            step = arrow(after, before) if backwards else arrow(before, after)
            return quantify(vars_of(args, 'X'), step)

        return [extend('aij', m('a', 'i'), m('a', 'j')),
                extend('aij', m('i', 'a'), m('j', 'a')),
                extend('ij', m('i', 'i'), m('j', 'j')),
                extend('ij', d('i'), d('j'))]

    left, right, _, update = contexts(E)
    algebra = [('X', universe), ('m', arity('X', 'X', 'X')), ('d', arrow('X', 'X')),
               ('E', relation('X')), ('trans', transitive('X', E)),
               ('left', left), ('right', right), ('update', update)]

    def expected_transport():
        run = pi('M', relation('X'), arity(M('x', 'y'), *contexts(M), M('p', 'q')))
        return telescope(algebra + vars_of('xypq', 'X') + [
            ('required', E('x', 'y')), ('run', run)
        ], E('p', 'q'))

    def expected_reject():
        pair = vars_of('ij', 'X')
        reports = ('id', 'B', read('i'), read('j'))
        sound = quantify(pair, arrow(E('i', 'j'), reports))
        apart = pi('F', universe, arrow(reports, 'F'))
        hit = quantify(pair, arrow(apart, M('i', 'j')))
        witness = pi('M', relation('X'), arity(hit, *contexts(M, backwards=True), M('x', 'y')))
        return telescope(algebra + [
            ('B', universe), ('read', arrow('X', 'B')), ('sound', sound),
            ('x', 'X'), ('y', 'X'), ('witness', witness), ('R', universe), ('required', E('x', 'y'))
        ], 'R')

    fine, middle, coarse, h, k, F, enabled = map(op, ('fine', 'middle', 'coarse', 'h', 'k', 'F', 'enabled'))
    scales = [('X', universe), ('Y', universe)]
    maps = [('fine', arrow('X', 'X')), ('middle', arrow('Y', 'Y'))]
    projection = ('h', arrow('X', 'Y'))
    endpoints = [('x', 'X'), ('p', 'X'), ('q', 'Y'), ('base', E(h('x'), h('x')))]
    stable = quantify(vars_of('ij', 'Y'), arrow(E('i', 'j'), E(middle('i'), middle('j'))))

    def expected_two():
        def local(i):
            return E(h(fine(i)), middle(h(i)))

        return telescope(scales + maps + [
            projection, ('E', relation('Y')), ('trans', transitive('Y', E)), ('stable', stable),
            ('x', 'X'), ('first', local('x')), ('second', local(fine('x')))
        ], E(h(fine(fine('x'))), middle(middle(h('x')))))

    def expected_run():
        step = quantify([('a', 'A'), ('i', 'X'), ('j', 'Y')], arity(
            enabled('a', 'i'), M('i', 'j'), M(fine('a', 'i'), middle('a', 'j'))))
        run = pi('M', arity('X', 'Y', universe), arity(M('x', h('x')), step, M('p', 'q')))
        compatible = quantify([('a', 'A'), ('i', 'X')], arrow(
            enabled('a', 'i'), E(h(fine('a', 'i')), middle('a', h('i')))))
        preserve = quantify([('a', 'A')] + vars_of('ij', 'Y'), arrow(
            E('i', 'j'), E(middle('a', 'i'), middle('a', 'j'))))
        return telescope(scales + [
            ('A', universe), ('fine', arity('A', 'X', 'X')), ('middle', arity('A', 'Y', 'Y')),
            projection, ('E', relation('Y')), ('enabled', arity('A', 'X', universe)),
            ('trans', transitive('Y', E)), ('stable', preserve), ('local', compatible)
        ] + endpoints + [('run', run)], E(h('p'), 'q'))

    def expected_tower():
        P, succ = map(op, ('P', 'succ'))

        def counted(carrier, tick, count):
            step = quantify([('t', 'N'), ('s', carrier)], arrow(
                P('t', 's'), P(succ('t'), tick('s'))))
            return pi('P', arity('N', carrier, universe), arity(
                P('zero', 'u'), step, P(count, 'v')))

        block = counted('X', fine, 'b')
        inner = quantify(vars_of('uv', 'X'), arrow(block, E(h('v'), middle(h('u')))))
        outer = quantify(vars_of('uv', 'Y'), arrow(counted('Y', middle, 'c'), F(k('v'), coarse(k('u')))))
        carry = quantify(vars_of('ij', 'Y'), arrow(E('i', 'j'), F(k('i'), k('j'))))
        step = quantify([('n', 'N'), ('u', 'X'), ('v', 'X'), ('w', 'Y')], arity(
            block, M('n', 'u', 'w'), M(succ('n'), 'v', middle('w'))))
        run = pi('M', arity('N', 'X', 'Y', universe), arity(
            M('zero', 'x', h('x')), step, M('c', 'p', 'q')))
        return telescope(scales + [
            ('Z', universe), ('N', universe), ('zero', 'N'), ('succ', arrow('N', 'N')),
            ('b', 'N'), ('c', 'N')
        ] + maps + [
            ('coarse', arrow('Z', 'Z')), projection, ('k', arrow('Y', 'Z')),
            ('E', relation('Y')), ('F', relation('Z')),
            ('mid', transitive('Y', E)), ('top', transitive('Z', F)), ('stable', stable),
            ('carry', carry), ('inner', inner), ('outer', outer)
        ] + endpoints + [('run', run)], F(k(h('p')), coarse(k(h('x')))))

    def expected_path():
        B, R, P, advance = map(op, ('B', 'R', 'P', 'next'))
        base = B('u', 'x')
        target = advance('u')
        def leaf(rel):
            return quantify(vars_of('ux', 'X'), arrow(base, rel('u', 'x')))

        node = quantify(vars_of('uxy', 'X'), arity(
            R('u', 'x'), R(target, 'y'), R(target, F('x', 'y'))))
        edge = pi('P', relation('X'), arity(
            pi('y', 'X', arrow(B(target, 'y'), P('u', 'y'))),
            pi('y', 'X', arrow(P('u', 'y'), P('u', F('x', 'y')))), P('u', 'k')))
        step = quantify(vars_of('uxk', 'X'), arity(M('u', 'x'), edge, M(target, 'k')))
        walk = pi('M', relation('X'), arity(leaf(M), step, M('a', 'z')))
        return telescope([
            ('X', universe), ('F', arity('X', 'X', 'X')), ('next', arrow('X', 'X')),
            ('B', relation('X')), ('R', relation('X')), ('leaf', leaf(R)), ('node', node),
            ('a', 'X'), ('z', 'X'), ('walk', walk)
        ], R('a', 'z'))

    types = {
        'law_context_transport': expected_transport,
        'law_context_reject': expected_reject,
        'law_scale_two': expected_two,
        'law_scale_run': expected_run,
        'law_scale_tower': expected_tower,
        'law_path_realize': expected_path,
    }
    # Each mutation changes one premise while keeping the source well formed.
    mutations = [
        ('law_context_transport', 'M(m(i,i),m(j,j)),', 'M(m(i,i),m(j,x)),'),
        ('law_context_reject', 'read(i),read(j)))->F)->M(i,j)', 'read(i),read(d(j))))->F)->M(i,j)'),
        ('law_scale_two', 'second:E(h(fine(fine(x))),middle(h(fine(x))))', 'second:E(h(fine(fine(x))),h(fine(x)))'),
        ('law_scale_run', 'E(h(fine(a,i)),middle(a,h(i)))', 'E(h(fine(a,i)),middle(a,h(fine(a,i))))'),
        ('law_scale_tower', ')->P(c,v)', ')->P(b,v)'),
        ('law_path_realize', 'R(next(u),y))->R(next(u),F(x,y))', 'R(u,y))->R(next(u),F(x,y))'),
    ]
    return types, [('LawSelection.vr', 'pi-id', name, None, old, new) for name, old, new in mutations]
