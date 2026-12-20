"""Independent Pi types and negative controls for source and instrument selection."""


def install(app, arity, pi, arrow, quantify, telescope, universe):
    def op(name):
        return lambda *args: app(name, *args)

    def xs(names):
        return [(name, 'X') for name in names]

    m, d, E, P, ok, pick, port, read = map(op, ('m', 'd', 'E', 'P', 'ok', 'pick', 'port', 'read'))
    binary = arity('X', 'X', universe)
    trans = quantify(xs('ijk'), arity(E('i', 'j'), E('j', 'k'), E('i', 'k')))
    common = [('d', arrow('X', 'X')), ('E', binary), ('trans', trans)]
    valid = ('ok', arity('X', 'R', universe))

    def collision():
        sym = quantify(xs('ij'), arrow(E('i', 'j'), E('j', 'i')))
        act = quantify(xs('aij'), arrow(E('i', 'j'), E(m('a', 'i'), m('a', 'j'))))
        return telescope([('X', universe), ('m', arity('X', 'X', 'X')), *common,
                          ('sym', sym), ('act', act), *xs('xy'), ('pair', E('x', 'y')),
                          ('live', E(d('x'), m('x', 'x'))),
                          ('stall', E(m('x', 'y'), 'y'))], E('x', d('x')))

    def supply():
        step = quantify(xs('ij'), arrow(E('i', 'j'), E(d('i'), d('j'))))
        factor = quantify(xs('ij'), arity(E('i', 'j'), ok('j', pick('j')), ok('j', pick('i'))))
        extend = pi('i', 'X', arrow(P('x', 'i'), P('x', d('i'))))
        reach = pi('P', binary, arity(P('x', 'x'), extend, P('x', 'z')))
        return telescope([('X', universe), *common, ('step', step), ('R', universe),
                          ('pick', arrow('X', 'R')), valid, ('factor', factor),
                          *xs('xz'), ('base', E('x', 'x')), ('live', E('x', d('x'))),
                          ('works', ok('z', pick('z'))), ('reach', reach)], ok('z', pick('x')))

    def blind():
        same = pi('P', arity('X', 'Y', universe), arrow(P('y', port('y')), P('y', port('x'))))
        apart = pi('r', 'R', arity(ok('x', 'r'), ok('y', 'r'), 'F'))
        return telescope([('X', universe), ('Y', universe), ('R', universe),
                          ('port', arrow('X', 'Y')), ('read', arrow('Y', 'R')), valid,
                          *xs('xy'), ('left', ok('x', read(port('x')))),
                          ('right', ok('y', read(port('y')))), ('same', same),
                          ('F', universe), ('apart', apart)], 'F')

    types = {'source_collision': collision, 'source_supply': supply, 'source_blind': blind}
    mutations = [
        ('source_collision', 'stall:E(m(x,y),y)', 'stall:E(m(y,x),y)'),
        ('source_supply', 'P(x,d(i)))->P(x,z)', 'P(x,d(i)))->P(x,x)'),
        ('source_blind', ')->P(y,port(x))', ')->P(y,port(y))'),
    ]
    return types, [('SourceOrigin.vr', 'pi-id', name, None, a, b) for name, a, b in mutations]
