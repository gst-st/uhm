"""Separately specified Pi types for local feedback and inherited contact."""


def install(app, arity, pi, arrow, quantify, telescope, universe):
    def op(name):
        return lambda *args: app(name, *args)

    def xs(names):
        return [(name, 'X') for name in names]

    m, R, P, E, L, read, p, left, right = map(op, (
        'm', 'R', 'P', 'E', 'L', 'read', 'p', 'left', 'right'))
    rel = arity('X', 'X', universe)

    def order():
        mono = quantify(xs('abc'), arrow(R('a', 'b'), R(m('a', 'c'), m('b', 'c'))))
        step = quantify(xs('abc'), arrow(P('a', 'b', 'c'),
                         P(m('a', 'c'), m('b', 'c'), m('c', 'c'))))
        run = pi('P', arity('X', 'X', 'X', universe),
                 arity(P('x', 'y', 's'), step, P('u', 'v', 'w')))
        return telescope([('X', universe), ('m', arity('X', 'X', 'X')), ('R', rel),
                          ('mono', mono), *xs('xysuvw'), ('first', R('x', 'y')), ('run', run)],
                         R('u', 'v'))

    def survivor():
        anti = quantify(xs('ij'), arity(E('i', 'j'), E('j', 'i'), ('id', 'X', 'i', 'j')))

        def upper(v):
            return pi('i', 'X', arrow(L('x', 'i'), E('i', v)))

        return telescope([('X', universe), ('E', rel), ('L', rel), ('anti', anti),
                          *xs('xab'), ('sa', L('x', 'a')), ('sb', L('x', 'b')),
                          ('below', upper('a')), ('above', upper('b'))], ('id', 'X', 'a', 'b'))

    def fork():
        conflict = pi('i', 'U', arity(left('i'), right('i'), 'F'))
        tied = pi('P', arity('X', 'Y', universe), arrow(P('x', read('x')), P('x', read('y'))))
        return telescope([('X', universe), ('Y', universe), ('U', universe),
                          ('read', arrow('X', 'Y')), ('p', arrow('Y', 'U')),
                          ('left', arrow('U', universe)), ('right', arrow('U', universe)),
                          *xs('xy'), ('a', left(p(read('x')))), ('b', right(p(read('y')))),
                          ('F', universe), ('conflict', conflict), ('tied', tied)], 'F')

    types = {'renewal_order': order, 'renewal_survivor': survivor, 'renewal_fork': fork}
    changes = [
        ('renewal_order', 'P(m(a,c),m(b,c),m(c,c))', 'P(m(a,c),m(b,b),m(c,c))'),
        ('renewal_survivor', 'sb:L(x,b)', 'sb:L(b,x)'),
        ('renewal_fork', 'P(x,read(y))):F', 'P(x,read(x))):F'),
    ]
    return types, [('RenewalFeedback.vr', 'pi-id', name, None, a, b) for name, a, b in changes]
