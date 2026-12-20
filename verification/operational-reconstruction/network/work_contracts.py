"""Statement bindings for storage, motion and local conservation."""


def install(app, arity, quantify, telescope, universe):
    def xs(names):
        return [(n, 'X') for n in names]

    def op(symbol):
        return lambda *args: app(symbol, *args)

    rel = arity('X', 'X', universe)
    i, j, k, h = 'ijkh'

    def chain():
        le, add = op('L'), op('add')
        trans = quantify(xs('ijk'), arity(le(i, j), le(j, k), le(i, k)))
        plus = quantify(xs('ijk'), arity(le(j, k), le(add(i, j), add(i, k))))
        swap = quantify(xs('ijkh'), arity(le(h, add(i, add(j, k))), le(h, add(j, add(i, k)))))
        d, e, u, v, s, t, z = 'deuvstz'
        return telescope([
            ('X', universe), ('L', rel), ('add', arity('X', 'X', 'X')),
            ('trans', trans), ('plus', plus), ('swap', swap), *xs('deuvstz'),
            ('start', le(add(d, t), add(u, s))), ('finish', le(add(e, z), add(v, t)))],
            le(add(d, add(e, z)), add(v, add(u, s))))

    def depart():
        eq, f = op('E'), op('f')
        join = quantify(xs('ijk'), arity(eq(i, j), eq(k, j), eq(i, k)))
        cancel = quantify(xs('ij'), arity(eq(f(i), f(j)), eq(i, j)))
        return telescope([
            ('X', universe), ('E', rel), ('f', arity('X', 'X')), ('Void', universe),
            ('join', join), ('cancel', cancel), *xs('xa'),
            ('apart', arity(eq('x', 'a'), 'Void')), ('probe', eq(f('x'), 'a')),
            ('rest', eq(f('a'), 'a'))], 'Void')

    return {'work_chain': chain, 'work_depart': depart}, [
        ('Work.vr', 'pi-id', 'work_chain', None, 'finish:L(add(e,z)', 'finish:L(add(e,s)'),
        ('Work.vr', 'pi-id', 'work_depart', None, 'probe:E(f(x),a)', 'probe:E(f(a),a)'),
        ('WorkControls.vr', 'finite', 'work_charge', 16, 'ab && ac && ad', 'ab && ac'),
        ('WorkControls.vr', 'finite', 'work_sink', 16, 'let paid = q!=u', 'let paid = q'),
    ]
