"""Expected Verum judgments for the three structural arguments of the pool."""


def install(app, arity, pi, arrow, quantify, telescope, universe):
    def op(name):
        return lambda a, b: app(name, a, b)

    def xs(names):
        return [(n, 'X') for n in names]

    def eq(x, y):
        return ('id', 'X', x, y)

    def induction(step, a='x', b='y'):
        return pi('P', rel, arity(P(a, b), step, P('u', 'v')))

    def mono(f):
        return quantify(xs('abce'), arity(L('a', 'b'), L('c', 'e'),
                                          L(f('a', 'c'), f('b', 'e'))))

    rel = arity('X', 'X', universe)
    binary = arity('X', 'X', 'X')
    m, P, L, add, mul = map(op, ('m', 'P', 'L', 'add', 'mul'))

    def merge():
        def step(r):
            return quantify(xs('abc'), arrow(r('a', 'b'), r(m('a', 'c'), m('b', 'c'))))
        return telescope([('X', universe), ('m', binary), ('cong', step(eq)),
                          *xs('xyuv'), ('hit', eq('x', 'y')), ('run', induction(step(P)))],
                         eq('u', 'v'))

    def pressure():
        def twice(x):
            return add(x, x)
        trans = quantify(xs('abc'), arity(L('a', 'b'), L('b', 'c'), L('a', 'c')))
        step = quantify(xs('ijabw'), arity(P('i', 'j'), L('a', 'h'), L('b', 'h'),
                        L('w', twice(add('a', 'b'))), P(add('i', 'w'), add('j', twice(twice('d'))))))
        return telescope([('X', universe), ('add', binary), ('L', rel), ('trans', trans),
                          ('mono', mono(add)), *xs('zhduv'), ('start', L('z', 'z')),
                          ('member', L('h', 'd')), ('fold', induction(step, 'z', 'z'))],
                         L('u', 'v'))

    def ceiling():
        assoc = quantify(xs('kxyw'), arrow(L('w', mul(mul('k', 'x'), 'y')),
                                            L('w', mul('k', mul('x', 'y')))))
        step = quantify(xs('abce'), arity(P('a', 'b'), L('c', 'e'),
                                          P(mul('a', 'c'), mul('b', 'e'))))
        return telescope([('X', universe), ('mul', binary), ('L', rel), ('mono', mono(mul)),
                          ('assoc', assoc), *xs('kxyuv'), ('initial', L('x', mul('k', 'y'))),
                          ('run', induction(step))], L('u', mul('k', 'v')))

    types = {'pool_merge': merge, 'pool_pressure': pressure, 'pool_ceiling': ceiling}
    changes = [('pool_merge', 'P(m(a,c),m(b,c))', 'P(m(a,c),m(b,b))'),
               ('pool_pressure', 'member:L(h,d)', 'member:L(d,h)'),
               ('pool_ceiling', 'P(a,b),L(c,e)', 'P(a,b),L(e,c)')]
    return types, [('CausalPool.vr', 'pi-id', name, None, a, b) for name, a, b in changes]
