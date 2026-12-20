"""Independent logical types and negative controls for transmission."""


def install(app, arity, arrow, quantify, telescope, universe):
    def op(name):
        return lambda x, y: app(name, x, y)

    def xs(names):
        return [(n, 'X') for n in names]

    rel = arity('X', 'X', universe)
    binary = arity('X', 'X', 'X')
    L, T, add, mul = map(op, ('L', 'T', 'add', 'mul'))
    i, j, x, y, z = 'ijxyz'

    def bound():
        def lift(vs, p, q):
            return quantify(xs(vs), arrow(L(*p), L(*q)))

        times = lift('ijx', (i, j), (mul(i, x), mul(j, x)))
        add_left = lift('ijx', (i, j), (add(x, i), add(x, j)))
        expand = lift('ijxy', (mul(add(i, j), x), y), (add(mul(i, x), mul(j, x)), y))
        left, right = mul(mul(i, j), x), mul(i, mul(j, x))
        assoc = lift('ijxy', (y, left), (y, right))
        inner = lift('ijxyz', (add(z, left), y), (add(z, right), y))
        group = lift('ijxy', (add(i, add(j, x)), y), (add(add(i, j), x), y))
        collect = lift('ijxy', (y, add(mul(i, j), mul(i, x))), (y, mul(i, add(j, x))))
        n, g, a, b, d, k = 'ngabdk'
        return telescope([('X', universe), ('L', rel), ('add', binary), ('mul', binary),
                          ('times', times), ('sum', add_left), ('expand', expand),
                          ('right', assoc), ('inner', inner), ('group', group), ('collect', collect),
                          *xs('ngabdk'), ('cut', L(add(d, mul(k, a)), mul(b, k)))],
                         L(add(add(mul(b, n), mul(d, g)), mul(k, mul(a, g))),
                           mul(b, add(n, mul(k, g)))))

    def supply():
        def combine(r):
            return quantify(xs('ijx'), arity(r(i, j), L(j, x), r(i, x)))
        cancel = quantify(xs('ijx'), arrow(T(add(x, i), add(x, j)), T(i, j)))
        free = quantify(xs('ijx'), arrow(L(x, i), L(x, add(j, i))))
        c, k, p, l, f, r = 'ckplfr'
        return telescope([('X', universe), ('add', binary), ('L', rel), ('T', rel),
                          ('join', combine(L)), ('extend', combine(T)), ('cancel', cancel),
                          ('free', free), *xs('ckplfr'), ('room', L(p, l)),
                          ('total', L(add(f, l), add(c, r))), ('more', T(add(c, k), p))], T(k, r))

    types = {'relay_bound': bound, 'relay_supply': supply}
    specs = [('Transmission.vr', 'pi-id', 'relay_bound', None,
              'cut:L(add(d,mul(k,a)),mul(b,k))', 'cut:L(add(d,mul(k,b)),mul(b,k))'),
             ('Transmission.vr', 'pi-id', 'relay_supply', None, 'room:L(p,l)', 'room:L(l,p)'),
             ('TransmissionControls.vr', 'finite', 'relay_return', 4,
              '(!a && b) || (!c && d)', '(!a && b) && (!c && d)'),
             ('TransmissionControls.vr', 'finite', 'relay_copy', 32,
              '(x!=y) && pass', '(x!=y) || pass')]
    return types, specs
