"""Independent statement signatures and mutation controls for closed development."""


def install(app, arity, quantify, telescope, universe):
    def xs(names):
        return [(n, 'X') for n in names]

    def rel(x, y):
        return app('R', x, y)

    def act(x, y):
        return app('m', x, y)

    i, j, k, l = 'ijkl'
    trans = quantify(xs('ijk'), arity(rel(i, j), rel(j, k), rel(i, k)))
    mono = quantify(xs('ijkl'), arity(rel(i, j), rel(k, l), rel(act(i, k), act(j, l))))
    common = [('X', universe), ('R', arity('X', 'X', universe)), ('m', arity('X', 'X', 'X')),
              ('trans', trans), ('mono', mono), *xs('zbs')]

    def close():
        return telescope([*common, ('stop', rel('z', act('z', 'z'))),
                          ('left', rel('z', 'b')), ('right', rel('z', 's'))],
                         rel('z', act('b', 's')))

    def old():
        return telescope([*common, ('a', 'X'), ('cap', rel('z', act('a', 'z'))),
                          ('address', rel('a', 'b')), ('signal', rel('z', 's'))],
                         rel('z', act('b', 's')))

    return {'dev_close': close, 'dev_old': old}, [
        ('Development.vr', 'pi-id', 'dev_close', None, 'stop:R(z,m(z,z))', 'stop:R(m(z,z),z)'),
        ('Development.vr', 'pi-id', 'dev_old', None, 'cap:R(z,m(a,z))', 'cap:R(z,m(z,a))'),
        ('ReturnPort.vr', 'finite', 'dev_loan', 16, 'e!=t,q!=t', 'e,q!=t'),
        ('ReturnPort.vr', 'finite', 'dev_dispatch', 32, 'let w = h && (b==r)', 'let w = h && (d==r)'),
        ('ReturnPort.vr', 'finite', 'dev_dual', 64, 'middle(!a,!c,!e,!q)', 'middle(!a,!c,!e,q)'),
        ('ReturnPort.vr', 'finite', 'dev_orbit', 32, 'let b3 = c2!=w2', 'let b3 = b2!=w2'),
    ]
