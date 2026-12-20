"""Independent types and single-premise mutations for reciprocal contact."""


def install(app, arity, pi, arrow, quantify, telescope, universe):
    def op(name):
        return lambda *args: app(name, *args)

    def xs(names):
        return [(n, 'X') for n in names]

    def trans(a, b, c):
        return quantify(xs('ijk'), arity(a('i', 'j'), b('j', 'k'), c('i', 'k')))

    E, d, f, L, P, D, m = map(op, ('E', 'd', 'f', 'L', 'P', 'D', 'm'))
    unary = arrow('X', 'X')
    rel = arity('X', 'X', universe)

    def routing():
        direct = arity(E('u', 'r'), E('v', 's'), 'F')
        swap = arity(E('u', 's'), E('v', 'r'), 'F')
        route = pi('F', universe, arity(direct, swap, 'F'))
        return telescope([('X', universe), ('E', rel), ('compose', trans(E, E, E)),
                          *xs('uvrs'), ('clock', E('s', 'v')), ('route', route)], E('u', 'r'))

    def retention():
        def different(j):
            return pi('F', universe, arrow(('id', 'X', j, 'i'), 'F'))

        mono = quantify(xs('ij'), arrow(L('i', 'j'), L(f('i'), f('j'))))
        step = quantify(xs('ij'), arity(L('i', 'j'), different('j'), L(d('i'), 'j')))
        fresh = pi('i', 'X', different(f(d('i'))))
        orbit = pi('P', arrow('X', universe), arity(P('x'),
                   pi('i', 'X', arity(L('i', d('i')), P('i'), P(d('i')))), P('z')))
        return telescope([('X', universe), ('d', unary), ('f', unary), ('L', rel),
                          ('trans', trans(L, L, L)), ('mono', mono),
                          ('discrete', step), ('fresh', fresh), *xs('xz'), ('base', L('x', f('x'))),
                          ('orbit', orbit)], L('z', f('z')))

    def overshoot():
        successor = quantify(xs('ij'), arrow(D('i', 'j'), L(d('i'), 'j')))
        mono = quantify(xs('ijk'), arrow(L('i', 'j'), L(m('i', 'k'), m('j', 'k'))))
        return telescope([('X', universe), ('d', unary), ('m', arity('X', 'X', 'X')),
                          ('L', rel), ('D', rel), ('successor', successor), ('mono', mono),
                          ('chain', trans(D, L, D)), *xs('xy'), ('apart', D('x', 'y')),
                          ('ahead', D(d('x'), m(d('x'), 'x')))], D(d('x'), m('y', 'x')))

    types = {'joint_routing': routing, 'joint_retention': retention, 'joint_overshoot': overshoot}
    changes = [
        ('joint_routing', 'clock:E(s,v)', 'clock:E(v,s)'),
        ('joint_retention', 'Path<X>(f(d(i)),i)', 'Path<X>(f(i),i)'),
        ('joint_overshoot', 'ahead:D(d(x),m(d(x),x))', 'ahead:D(x,m(d(x),x))'),
    ]
    return types, [('JointContact.vr', 'pi-id', name, None, a, b) for name, a, b in changes]
