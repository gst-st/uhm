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

    def factor():
        eq, hrel, f, g, q = map(op, ('E', 'H', 'f', 'g', 'q'))
        trans = quantify(xs('ijk'), arity(eq(i, j), eq(j, k), eq(i, k)))
        push = quantify([('i', 'Y'), ('j', 'Y')], arity(hrel(i, j), eq(q(i), q(j))))
        a, b, x = 'abx'
        return telescope([
            ('X', universe), ('Y', universe), ('E', rel), ('H', arity('Y', 'Y', universe)),
            ('Void', universe), ('f', arity('X', 'X')), ('g', arity('Y', 'Y')),
            ('q', arity('Y', 'X')), ('trans', trans), ('push', push),
            ('a', 'Y'), ('b', 'Y'), ('x', 'X'), ('back', hrel(g(a), b)),
            ('cover', eq(q(b), x)), ('link', eq(f(q(a)), q(g(a)))),
            ('missing', quantify(xs('i'), arity(eq(f(i), x), 'Void')))], 'Void')

    def cancel():
        eq, add = op('E'), op('add')
        trans = quantify(xs('ijk'), arity(eq(i, j), eq(j, k), eq(i, k)))
        cut = quantify(xs('ijk'), arity(eq(add(i, k), add(j, k)), eq(i, j)))
        a, b, u, v, z = 'abuvz'
        return telescope([
            ('X', universe), ('E', rel), ('add', arity('X', 'X', 'X')),
            ('trans', trans), ('cancel', cut), *xs('abuvz'),
            ('left', eq(add(u, z), a)), ('same', eq(a, b)), ('right', eq(b, add(v, z)))],
            eq(u, v))

    def polarity():
        le, eq, t = map(op, ('L', 'E', 't'))
        anti = quantify(xs('ij'), arity(le(i, j), le(j, i), eq(i, j)))
        rev = quantify(xs('ij'), arity(le(i, j), le(t(j), t(i))))
        x = 'x'
        return telescope([
            ('X', universe), ('L', rel), ('E', rel), ('t', arity('X', 'X')),
            ('anti', anti), ('rev', rev), *xs(x), ('first', le(x, t(t(x)))),
            ('second', le(t(x), t(t(t(x)))))], eq(t(t(t(x))), t(x)))

    def wire():
        eq, flip, g, fst, snd = map(op, ('E', 'flip', 'g', 'fst', 'snd'))
        trans = quantify(xs('ijk'), arity(eq(i, j), eq(j, k), eq(i, k)))
        apply = quantify(xs('ij'), arity(eq(i, j), eq(g(i), g(j))))
        read = quantify(xs('ij'), arity(eq(i, j), eq(fst(i), fst(j))))
        x = 'x'
        return telescope([
            ('X', universe), ('E', rel),
            *((s, arity('X', 'X')) for s in ('flip', 'g', 'fst', 'snd')),
            ('trans', trans), ('apply', apply), ('read', read), *xs(x),
            ('same', eq(x, flip(x))), ('natural', eq(g(flip(x)), flip(g(x)))),
            ('exchange', eq(fst(flip(g(x))), snd(g(x))))], eq(fst(g(x)), snd(g(x))))

    def separating():
        eq, d, b = map(op, ('E', 'd', 'b'))
        trans = quantify(xs('ijk'), arity(eq(i, j), eq(j, k), eq(i, k)))
        lift = quantify(xs('ij'), arity(eq(i, j), eq(d(i), d(j))))
        x, y = 'xy'
        return telescope([
            ('X', universe), ('E', rel), ('Void', universe),
            ('d', arity('X', 'X')), ('b', arity('X', 'X')),
            ('trans', trans), ('push', lift), *xs('xy'),
            ('same', eq(x, y)), ('hit', arity(eq(d(x), b(y)), 'Void')),
            ('neutral', eq(d(y), b(y)))], 'Void')

    def crossed():
        eq = op('E')
        chain = quantify(xs('ijk'), arity(eq(i, j), eq(j, k), eq(i, k)))
        back = quantify(xs('ij'), arity(eq(i, j), eq(j, i)))
        return telescope([
            ('X', universe), ('E', rel), ('chain', chain), ('back', back),
            *xs(['left', 'right', 'u', 'v', 'reference']),
            ('first', eq('left', 'u')), ('second', eq('right', 'v')),
            ('a', eq('u', 'reference')), ('b', eq('v', 'reference'))], eq('left', 'right'))

    def delayed():
        eq, hrel, step, offer = map(op, ('E', 'H', 'step', 'offer'))
        forward = quantify(xs('ij'), arity(eq(i, j), eq(step(i), step(j))))
        observe = quantify(xs('ij'), arity(eq(i, j), hrel(offer(i), offer(j))))
        return telescope([
            ('X', universe), ('Y', universe), ('E', rel), ('H', arity('Y', 'Y', universe)),
            ('Void', universe), ('step', arity('X', 'X')), ('offer', arity('X', 'Y')),
            ('forward', forward), ('observe', observe), *xs(['on', 'off']),
            ('merge', eq('on', 'off')),
            ('distinguish', arity(hrel(offer(step('on')), offer(step('off'))), 'Void'))], 'Void')

    def rewind():
        eq, f = op('E'), op('f')
        back = quantify(xs('ij'), arity(eq(f(i), f(j)), eq(i, j)))
        return telescope([
            ('X', universe), ('E', rel), ('Void', universe), ('f', arity('X', 'X')),
            ('rewind', back), *xs('xy'), ('separate', arity(eq('x', 'y'), 'Void')),
            ('merge', eq(f(f('x')), f(f('y'))))], 'Void')

    def label_fibre():
        eq, pred, label, read = map(op, ('E', 'P', 'label', 'viewed'))
        lift = quantify([('i', 'Y'), ('j', 'Y')], arity(eq(i, j), read(i), read(j)))
        return telescope([
            ('X', universe), ('Y', universe), ('E', arity('Y', 'Y', universe)),
            ('P', arity('X', universe)), ('Void', universe), ('label', arity('X', 'Y')),
            ('viewed', arity('Y', universe)), ('transported', lift), *xs('xy'),
            ('invariant', eq(label('y'), label('x'))), ('blank', arity(pred('x'), 'Void')),
            ('hit', pred('y')), ('encode', arity(pred('y'), read(label('y')))),
            ('decode', arity(read(label('x')), pred('x')))], 'Void')

    def wave_collision():
        eq, early, gap = map(op, ('E', 'earlier', 'gap'))
        back = quantify(xs('ij'), arity(eq(early(i), early(j)), eq(i, j)))
        return telescope([
            ('X', universe), ('E', rel), ('Void', universe), ('earlier', arity('X', 'X')),
            ('gap', arity('X', 'X')), ('cancel', back), *xs('xy'),
            ('hit', eq(early('x'), early(gap('y')))),
            ('outside', arity(eq('x', gap('y')), 'Void'))], 'Void')

    def vital_alternative():
        private, offer, lives = map(op, ('G', 'H', 'L'))
        prepend = quantify(xs('ij'), arity(private(i, j), lives(j), lives(i)))
        cases = arity(arity(private('x', 'y'), 'Void'), arity(offer('x', 'y'), 'Void'), 'Void')
        return telescope([
            ('X', universe), ('G', rel), ('H', rel), ('L', arity('X', universe)),
            ('Void', universe), *xs('xy'), ('tail', lives('y')),
            ('exposed', arity(lives('x'), 'Void')), ('prepend', prepend), ('cases_', cases),
            ('lost', arity(offer('x', 'y'), lives('y'), 'Void'))], 'Void')

    def threshold_balance():
        le, add = op('L'), op('add')
        trans = quantify(xs('ijk'), arity(le(i, j), le(j, k), le(i, k)))
        mono = quantify(xs('ijk'), arity(le(j, k), le(add(i, j), add(i, k))))
        strip = quantify(xs('ijk'), arity(le(add(i, k), add(j, k)), le(i, j)))
        return telescope([
            ('X', universe), ('L', rel), ('add', arity('X', 'X', 'X')),
            ('trans', trans), ('mono', mono), ('strip', strip), *xs('abcd'),
            ('tot', le(add('c', 'd'), add('a', 'b'))), ('more', le('b', 'd'))],
            le('c', 'a'))

    def double_delay():
        e, p, f, g, r, w = map(op, ('E', 'P', 'f', 'g', 'r', 'w'))
        endo = arity('X', 'X')
        flip = quantify(xs('ij'), arity(e(i, j), e(g(r(i)), r(f(j)))))
        even = quantify(xs('ij'), arity(e(i, r(j)), p(w(i), w(j))))
        return telescope([
            ('X', universe), ('V', universe), ('E', rel), ('P', arity('V', 'V', universe)),
            ('f', endo), ('g', endo), ('r', endo), ('w', arity('X', 'V')),
            ('flip', flip), ('even', even), *xs('xy'), ('hit', e('y', f('x')))],
            p(w(g(r('y'))), w(f(f('x')))))

    def spliced_loop():
        le = op('L')
        trans = quantify(xs('ijk'), arity(le(i, j), le(j, k), le(i, k)))
        strict = quantify(xs('i'), arity(le(i, i), 'V'))
        return telescope([
            ('X', universe), ('L', rel), ('V', universe), ('trans', trans),
            ('strict', strict), *xs('xyz'), ('a', le('x', 'y')), ('b', le('y', 'z')),
            ('c', le('z', 'x'))], 'V')

    def carry_pin():
        same, pin = op('S'), op('P')
        trans = quantify(xs('ijk'), arity(same(i, j), same(j, k), same(i, k)))
        along = quantify(xs('ij'), arity(pin(i), same(i, j), pin(j)))
        return telescope([
            ('X', universe), ('S', rel), ('P', arity('X', universe)), ('trans', trans),
            ('along', along), *xs('xyz'), ('a', same('x', 'y')), ('b', same('y', 'z')),
            ('pin', pin('x'))], pin('z'))

    def ancestry_chain():
        e, a, b, f, g, h0 = map(op, ('E', 'a', 'b', 'f', 'g', 'h'))
        endo, read = arity('X', 'X'), arity('X', 'B')
        trans = quantify([(s, 'B') for s in 'ijk'], arity(e(i, j), e(j, k), e(i, k)))
        return telescope([
            ('X', universe), ('B', universe), ('E', arity('B', 'B', universe)),
            ('a', endo), ('b', endo), ('f', read), ('g', read), ('h', read),
            ('chain', trans), ('x', 'X'), ('late', e(h0('x'), g(b('x')))),
            ('early', e(g(b('x')), f(a(b('x')))))], e(h0('x'), f(a(b('x')))))

    def missing_input():
        e, see, hide = map(op, ('E', 'seen', 'hidden'))
        endo = arity('X', 'X')
        recover = quantify(xs('ij'), arity(e(see(i), see(j)), e(hide(i), hide(j)), e(i, j)))
        return telescope([
            ('X', universe), ('E', rel), ('V', universe), ('seen', endo), ('hidden', endo),
            ('recover', recover), *xs('xy'), ('apart', arity(e('x', 'y'), 'V')),
            ('same', e(see('x'), see('y'))), ('lost', e(hide('x'), hide('y')))], 'V')

    def entropy_flow():
        le, lt, mul = map(op, ('L', 'S', 'mul'))
        lower = quantify(xs('ijk'), arity(lt(i, j), le(j, k), lt(i, k)))
        less = quantify(xs('ijk'), arity(lt(i, j), lt(mul(i, k), mul(j, k))))
        cancel = quantify(xs('ijk'), arity(lt(mul(k, i), mul(k, j)), lt(i, j)))
        return telescope([
            ('X', universe), ('L', rel), ('S', rel), ('mul', arity('X', 'X', 'X')),
            ('lower', lower), ('less', less), ('cancel', cancel), *xs('abcd'),
            ('bound', le(mul('c', 'd'), mul('a', 'b'))), ('drop', lt('a', 'c'))], lt('d', 'b'))

    def cycle_observation():
        e, d, t, r = map(op, ('E', 'D', 't', 'r'))
        compose = quantify(xs('ijk'), arity(e(i, j), e(j, k), e(i, k)))
        advance = quantify(xs('ij'), arity(e(i, j), e(t(i), t(j))))
        readout = quantify(xs('ij'), arity(e(i, j), d(r(i), r(j))))
        return telescope([
            ('X', universe), ('B', universe), ('E', rel), ('D', arity('B', 'B', universe)),
            ('t', arity('X', 'X')), ('r', arity('X', 'B')), ('compose', compose),
            ('advance', advance), ('readout', readout), *xs('xy'),
            ('u', e(t(t('x')), 'y')), ('v', e(t('y'), 'x'))], d(r(t(t(t('x')))), r('x')))

    def display_history():
        e, f, g, o, p, q = map(op, ('E', 'f', 'g', 'o', 'p', 'q'))
        compose = quantify([(n, 'B') for n in 'ijk'], arity(e(i, j), e(j, k), e(i, k)))
        lift = quantify([(n, 'B') for n in 'ij'], arity(e(i, j), e(p(i), p(j))))
        first = o(f('x'))
        second = o(g(f('x')))
        return telescope([
            ('X', universe), ('B', universe), ('E', arity('B', 'B', universe)),
            ('f', arity('X', 'X')), ('g', arity('X', 'X')), ('o', arity('X', 'B')),
            ('p', arity('B', 'B')), ('q', arity('B', 'B')), ('compose', compose),
            ('carry', lift), ('x', 'X'), ('left', e(p(first), o('x'))),
            ('right', e(q(second), first))], e(p(q(second)), o('x')))

    def split_obstruction():
        e, p = map(op, ('E', 'p'))
        chain = quantify(xs('ijk'), arity(e(i, k), e(j, k), e(i, j)))
        inj = quantify(xs('ij'), arity(e(p(i), p(j)), e(i, j)))
        return telescope([
            ('X', universe), ('E', rel), ('V', universe), ('p', arity('X', 'X')),
            ('chain', chain), ('inj', inj), *xs('xyz'), ('a', e(p('x'), 'z')),
            ('b', e(p('y'), 'z')), ('different', arity(e('x', 'y'), 'V'))], 'V')

    def continuation_step():
        e, t, s, d = map(op, ('E', 't', 'obsFn', 'd'))
        chain = quantify([(n, 'V') for n in 'ijk'], arity(e(i, j), e(j, k), e(i, k)))
        flip = quantify([(n, 'V') for n in 'ij'], arity(e(i, j), e(j, i)))
        deriv = quantify([(n, 'V') for n in 'ij'], arity(e(i, j), e(d(i), d(j))))
        return telescope([
            ('X', universe), ('V', universe), ('E', arity('V', 'V', universe)),
            ('t', arity('X', 'X')), ('obsFn', arity('X', 'V')), ('d', arity('V', 'V')),
            ('chain', chain), ('flip', flip), ('applyD', deriv), *xs('xy'),
            ('stepX', e(s(t('x')), d(s('x')))), ('stepY', e(s(t('y')), d(s('y')))),
            ('same', e(s('x'), s('y')))], e(s(t('x')), s(t('y'))))

    def return_pull():
        e, left, right = map(op, ('E', 'l', 'r'))
        merge = quantify(xs('ij'), arity(e(left(i), left(j)), e(right(i), right(j)), e(i, j)))
        return telescope([
            ('X', universe), ('E', rel), ('l', arity('X', 'X')), ('r', arity('X', 'X')),
            ('merge', merge), *xs('xy'), ('a', e(left(left('x')), left(left('y')))),
            ('b', e(right(left('x')), right(left('y')))),
            ('c', e(left(right('x')), left(right('y')))),
            ('d', e(right(right('x')), right(right('y'))))], e('x', 'y'))

    def seed_pin():
        e, left, right = map(op, ('E', 'l', 'r'))
        chain = quantify(xs('ijk'), arity(e(i, j), e(j, k), e(i, k)))
        rev = quantify(xs('ij'), arity(e(i, j), e(j, i)))

        def lift(f):
            return quantify(xs('ij'), arity(e(i, j), e(f(i), f(j))))

        x, y, s, t = 'xyst'
        return telescope([
            ('X', universe), ('E', rel), ('l', arity('X', 'X')), ('r', arity('X', 'X')),
            *xs('st'), ('chain', chain), ('rev', rev), ('left', lift(left)), ('right', lift(right)),
            *xs('xy'), ('pin', arity(e(x, left(x)), e(s, right(x)))),
            ('hit', e(x, y)), ('last', e(y, left(y))), ('back', e(t, right(y)))], e(s, t))

    def blank_required():
        e, f = op('E'), op('f')
        chain = quantify(xs('ijk'), arity(e(i, j), e(j, k), e(i, k)))
        rev = quantify(xs('ij'), arity(e(i, j), e(j, i)))
        lift = quantify(xs('ij'), arity(e(i, j), e(f(i), f(j))))
        x, y, z = 'xyz'
        return telescope([
            ('X', universe), ('E', rel), ('f', arity('X', 'X')),
            ('chain', chain), ('rev', rev), ('applyF', lift), *xs('xyz'),
            ('a', e(x, f(f(x)))), ('b', e(y, f(f(y)))), ('u', e(f(x), z)),
            ('v', e(f(y), z))], e(x, y))

    def bridge_pin():
        e, mass, a, b, m = map(op, ('E', 'M', 'a', 'b', 'm'))
        chain = quantify([(n, 'V') for n in 'ijk'], arity(mass(i, j), mass(j, k), mass(i, k)))
        measure = quantify(xs('ij'), arity(e(i, j), mass(m(i), m(j))))
        local = quantify(xs('i'), arity(mass(m(a(i)), m(i)), e(a(i), i)))
        x = 'x'
        return telescope([
            ('X', universe), ('V', universe), ('E', rel), ('M', arity('V', 'V', universe)),
            ('a', arity('X', 'X')), ('b', arity('X', 'X')), ('m', arity('X', 'V')),
            ('chain', chain), ('measure', measure), ('localLaw', local), ('x', 'X'),
            ('stable', e(b(a(x)), x)), ('cut', mass(m(a(x)), m(b(a(x)))))], e(a(x), x))

    def tag_collision():
        e, hrel, p, t = map(op, ('E', 'H', 'p', 't'))
        join = quantify(xs('ijk'), arity(e(i, k), e(j, k), e(i, j)))
        recover = quantify(xs('ij'), arity(e(p(i), p(j)), hrel(t(i), t(j)), e(i, j)))
        x, y, z = 'xyz'
        return telescope([
            ('X', universe), ('Y', universe), ('E', rel), ('H', arity('Y', 'Y', universe)),
            ('p', arity('X', 'X')), ('t', arity('X', 'Y')), ('together', join), ('recover', recover),
            *xs('xyz'), ('left', e(p(x), z)), ('right', e(p(y), z)),
            ('same', hrel(t(x), t(y)))], e(x, y))

    def aim_separation():
        p, e, h, read = map(op, ('P', 'E', 'H', 'read'))
        transport = quantify(xs('ab'), arity(e('a', 'b'), h(read('a'), read('b'))))
        return telescope([
            ('X', universe), ('Y', universe), ('P', arity('X', universe)), ('E', rel),
            ('H', arity('Y', 'Y', universe)), ('read', arity('X', 'Y')), ('V', universe),
            *xs('xy'), ('unique', arity(p('x'), p('y'), e('x', 'y'))),
            ('transport', transport), ('apart', arity(h(read('x'), read('y')), 'V')),
            ('left', p('x')), ('right', p('y'))], 'V')

    def aim_reserve():
        p, s, f, g = map(op, ('P', 'S', 'f', 'g'))
        def back(h):
            return quantify(xs('a'), arity(p(h('a')), p('a')))
        return telescope([
            ('X', universe), ('P', arity('X', universe)), ('S', arity('X', universe)),
            ('f', arity('X', 'X')), ('g', arity('X', 'X')), ('before', back(f)),
            ('back', back(g)), ('costs', quantify(xs('a'), arity(s('a'), p('a')))),
            ('x', 'X'), ('possible', s(g(f('x'))))], p('x'))

    def principle_retract():
        r, p, f, g = map(op, ('R', 'P', 'f', 'g'))
        keep = quantify(xs('ab'), arity(r('a', 'b'), p('b'), p('a')))
        def lift(h):
            return quantify(xs('ab'), arity(r('a', 'b'), r(h('a'), h('b'))))
        return telescope([
            ('X', universe), ('R', rel), ('P', arity('X', universe)), ('f', arity('X', 'X')),
            ('g', arity('X', 'X')), ('V', universe), ('keep', keep),
            ('left', lift(f)), ('right', lift(g)), *xs('xy'), ('yes', p(g(f('y')))),
            ('no', arity(p(g(f('x'))), 'V')), ('approval', r('x', 'y'))], 'V')

    def principle_chain():
        r, p = map(op, ('R', 'P'))
        both = quantify(xs('abc'), arity(r('a', 'b'), r('b', 'c'), r('a', 'c')))
        return telescope([
            ('X', universe), ('R', rel), ('P', arity('X', universe)), ('both', both),
            *xs('xyz'), ('l', r('x', 'y')), ('r', r('y', 'z')),
            ('first', arity(p('y'), p('x'))), ('last', arity(p('z'), p('y'))),
            ('Result', universe), ('pack', arity(r('x', 'z'), arity(p('z'), p('x')), 'Result'))],
            'Result')

    def criterion_extend():
        r, p, add = map(op, ('R', 'P', 'add'))
        keep = quantify(xs('ab'), arity(r('a', 'b'), p('b'), p('a')))
        extend = quantify(xs('abc'), arity(r('a', 'b'), r(add('a', 'c'), add('b', 'c'))))
        return telescope([
            ('X', universe), ('R', rel), ('P', arity('X', universe)), ('add', arity('X', 'X', 'X')),
            ('keep', keep), ('extend', extend), *xs('xyz'), ('order', r('x', 'y')),
            ('available', p(add('y', 'z')))], p(add('x', 'z')))

    def criterion_apart():
        r, p, add = map(op, ('R', 'P', 'add'))
        test = quantify(xs('abc'), arity(r('a', 'b'), p(add('b', 'c')), p(add('a', 'c'))))
        return telescope([
            ('X', universe), ('R', rel), ('P', arity('X', universe)), ('add', arity('X', 'X', 'X')),
            ('V', universe), ('test', test), *xs('xyz'), ('order', r('x', 'y')),
            ('yes', p(add('y', 'z'))), ('no', arity(p(add('x', 'z')), 'V'))], 'V')

    def priority_turn():
        l, h, fire, finish, w = map(op, ('L', 'H', 'fire', 'finish', 'w'))
        release = quantify([('a', 'X'), ('b', 'I')], arity(l('a', 'b'), h(fire('a'), 'b')))
        feed = quantify([('a', 'X'), ('y', 'Y'), ('b', 'I')],
                        arity(l('a', 'b'), h('y', 'b'), l(finish('a', 'y'), w('b'))))
        return telescope([
            ('X', universe), ('Y', universe), ('I', universe),
            ('L', arity('X', 'I', universe)), ('H', arity('Y', 'I', universe)),
            ('fire', arity('X', 'Y')), ('finish', arity('X', 'Y', 'X')),
            ('w', arity('I', 'I')), ('release', release), ('feed', feed),
            ('x', 'X'), ('i', 'I'), ('lead', l('x', 'i'))], l(finish('x', fire('x')), w('i')))

    def priority_blind():
        e, read, blind = map(op, ('E', 'read', 'blind'))
        join = quantify([(k, 'Z') for k in 'abc'], arity(e('a', 'c'), e('b', 'c'), e('a', 'b')))
        return telescope([
            ('X', universe), ('Y', universe), ('Z', universe), ('E', arity('Z', 'Z', universe)),
            ('V', universe), ('read', arity('X', 'Z')), ('blind', arity('Y', 'Z')),
            ('join', join), *xs('xy'), ('m', 'Y'),
            ('left', e(read('x'), blind('m'))), ('right', e(read('y'), blind('m'))),
            ('separated', arity(e(read('x'), read('y')), 'V'))], 'V')

    def value_memory():
        save, pick, e, s = map(op, ('save', 'pick', 'E', 'S'))
        respects = quantify([('a', 'Y'), ('b', 'Y'), ('w', 'X')],
                            arity(e('a', 'b'), s(pick('a', 'w'), pick('b', 'w'))))
        return telescope([
            ('X', universe), ('Y', universe), ('Z', universe), ('save', arity('X', 'Y')),
            ('pick', arity('Y', 'X', 'Z')), ('E', arity('Y', 'Y', universe)),
            ('S', arity('Z', 'Z', universe)), ('Void', universe), ('respects', respects),
            *xs('xy'), ('merged', e(save('x'), save('y'))),
            ('opposite', arity(s(pick(save('x'), 'y'), pick(save('y'), 'y')), 'Void'))], 'Void')

    def value_repeat():
        e, f, g = map(op, ('E', 'F', 'G'))
        advance = quantify(xs('ab'), arity(e('a', 'b'), e(f('a'), f('b'))))
        later = quantify(xs('ab'), arity(e('a', 'b'), e(g('a'), g('b'))))
        return telescope([
            ('X', universe), ('E', rel), ('F', arity('X', 'X')), ('G', arity('X', 'X')),
            ('Void', universe), ('advance', advance), ('later', later), *xs('ij'),
            ('collision', e(i, j)), ('apart', arity(e(g(f(i)), g(f(j))), 'Void'))], 'Void')

    def origin_cross():
        f, l, p, s = map(op, ('F', 'L', 'P', 'S'))
        lower = quantify(xs('abc'), arity(f('a', 'c'), l('b', 'c'), f('a', 'b')))
        right = quantify(xs('ab'), arity(p('a', 'b'), f('a', 'b'), p('a', s('b'))))
        return telescope([
            ('X', universe), ('F', rel), ('L', rel), ('P', rel), ('S', arity('X', 'X')),
            ('lower', lower), ('right', right), *xs('ij'), ('near', l(j, s(j))),
            ('edge', f(i, s(j))), ('start', p(i, j))], p(i, s(s(j))))

    def origin_order():
        l = op('L')
        trans = quantify(xs('abc'), arity(l('a', 'b'), l('b', 'c'), l('a', 'c')))
        return telescope([
            ('X', universe), ('L', rel), ('Void', universe),
            ('trans', trans), *xs('xyzuvw'), ('down', arity(l('y', 'x'), l('w', 'v'))),
            ('high', l('u', 'w')), ('low', l('v', 'z')),
            ('strict', arity(l('u', 'z'), 'Void')), ('bad', l('y', 'x'))], 'Void')

    def need_return():
        f, l, r = op('F'), op('L'), op('R')
        lower = quantify(xs('abc'), arity(l('b', 'c'), f('a', 'c'), f('a', 'b')))
        join = quantify([(v, 'Y') for v in 'uvw'],
                        arity(r('u', 'v'), r('v', 'w'), r('u', 'w')))
        return telescope([
            ('X', universe), ('F', rel), ('L', rel), ('Y', universe),
            ('R', arity('Y', 'Y', universe)), ('lower', lower), ('join', join),
            *xs('inh'), ('x', 'Y'), ('y', 'Y'), ('near', l('n', h)), ('far', f(i, h)),
            ('back', f('n', i)), ('write', r('x', 'y')),
            ('merge', arity(f('n', i), f(i, 'n'), r('y', 'x')))], r('x', 'x'))

    def need_separation():
        l, t = op('L'), op('t')
        shift = quantify(xs('ab'), arity(l('a', 'b'), l(t('a'), t('b'))))
        trans = quantify(xs('abc'), arity(l('a', 'b'), l('b', 'c'), l('a', 'c')))
        return telescope([
            ('X', universe), ('L', rel), ('t', arity('X', 'X')), ('Void', universe),
            ('shift', shift), ('trans', trans), *xs('rij'), ('base', l('r', i)),
            ('gap', l(t(i), j)), ('late', arity(l(t('r'), j), 'Void'))], 'Void')

    def contact_confined():
        r, m = op('R'), op('m')
        chain = quantify(xs('ijk'), arity(r(i, j), r(j, k), r(i, k)))
        both = quantify(xs('ijkl'), arity(r(i, j), r(k, 'l'), r(m(i, k), m(j, 'l'))))
        return telescope([
            ('X', universe), ('R', rel), ('m', arity('X', 'X', 'X')),
            ('chain', chain), ('both', both), *xs('absy'),
            ('stop', r('s', m('b', 's'))), ('limit', r('b', 'a')), ('inside', r('s', 'y'))],
            r('s', m('a', 'y')))

    def contact_exclusion():
        f, l = op('F'), op('L')
        lower = quantify(xs('ijk'), arity(l(j, k), f(i, k), f(i, j)))
        excludes = arity(f(i, i), f('n', i), f(i, i), f(i, 'n'), 'Void')
        return telescope([
            ('X', universe), ('F', rel), ('L', rel), ('Void', universe),
            ('lower', lower), *xs('inv'), ('diag', f(i, i)), ('reverse', f('n', i)),
            ('later', l('n', 'v')), ('claimed', f(i, 'v')), ('excludes', excludes)], 'Void')

    def trace_incompatibility():
        e = op('E')
        flip = quantify(xs('ij'), arity(e(i, j), e(j, i)))
        join = quantify(xs('ijk'), arity(e(i, j), e(j, k), e(i, k)))
        return telescope([('X', universe), ('E', rel), ('Void', universe),
                          ('flip', flip), ('join', join), *xs('xyz'),
                          ('distinct', arity(e('z', 'x'), 'Void')),
                          ('left', e('y', 'x')), ('right', e('y', 'z'))], 'Void')

    def trace_common_phase():
        l, witness = op('L'), op('W')
        trans = quantify(xs('ijk'), arity(l(i, j), l(j, k), l(i, k)))
        realize = quantify(xs('ij'), arity(l(i, j), witness(j), witness(i)))
        return telescope([('X', universe), ('L', rel), ('W', arity('X', universe)),
                          ('trans', trans), ('realize', realize), *xs('xyz'),
                          ('less', l('x', 'y')), ('fit', l('y', 'z')),
                          ('row', witness('z'))], witness('x'))

    def bit_triangle():
        e, g = op('E'), op('g')
        chain = quantify(xs('ijk'), arity(e(i, j), e(j, k), e(i, k)))
        carry = quantify(xs('ij'), arity(e(i, j), e(g(i), g(j))))
        return telescope([
            ('X', universe), ('E', rel), ('g', arity('X', 'X')),
            ('chain', chain), ('carry', carry), *xs('xyz'),
            ('p', e(g('x'), 'y')), ('q', e(g('y'), 'z')), ('r', e(g('z'), 'x'))],
            e(g(g(g('x'))), 'x'))

    def bit_growth():
        le, lt = op('le'), op('lt')
        args = [(name, 'N') for name in 'ijk']
        cmp = arity('N', 'N', universe)
        return telescope([
            ('N', universe), ('le', cmp), ('lt', cmp),
            ('compose', quantify(args, arity(le(i, j), lt(j, k), lt(i, k)))),
            *((name, 'N') for name in 'xyzs'), ('lo', le('x', 'y')),
            ('rise', lt('y', 'z')), ('rest', le('z', 's')),
            ('extend', quantify(args, arity(lt(i, j), le(j, k), lt(i, k))))], lt('x', 's'))

    def motion_reflect():
        le, f = op('L'), op('f')
        chain = quantify(xs('ijk'), arity(le(i, j), le(j, k), le(i, k)))
        lift = quantify(xs('ij'), arity(le(i, j), le(f(i), f(j))))
        return telescope([
            ('X', universe), ('L', rel), ('f', arity('X', 'X')), ('chain', chain),
            ('carry', lift), *xs('xy'), ('left', le('x', f(f('x')))),
            ('right', le(f(f('y')), 'y')), ('image', le(f('x'), f('y')))], le('x', 'y'))

    def motion_splice():
        path, add = op('P'), op('add')
        merge = quantify(xs('ijk') + [('s', 'N'), ('t', 'N')],
                         arity(path(i, j, 's'), path(j, k, 't'), path(i, k, add('s', 't'))))
        return telescope([
            ('X', universe), ('N', universe), ('P', arity('X', 'X', 'N', universe)),
            ('add', arity('N', 'N', 'N')), ('join', merge), *xs('abcd'),
            ('u', 'N'), ('v', 'N'), ('one', 'N'),
            ('start', path('a', 'b', 'u')), ('middle', path('b', 'c', 'one')),
            ('finish', path('c', 'd', 'v'))], path('a', 'd', add(add('u', 'one'), 'v')))

    def path_balance():
        e, add = op('E'), op('add')
        join = quantify(xs('ijkpq'), arity(e(add(i, 'p'), j), e(add(j, 'q'), k),
                                           e(add(i, add('p', 'q')), k)))
        cut = quantify(xs('ijkt'), arity(e(add(i, j), 't'), e(add(i, k), 't'), e(j, k)))
        return telescope([
            ('X', universe), ('E', rel), ('add', arity('X', 'X', 'X')),
            ('join', join), ('cut', cut), *xs('xywzabcd'),
            ('u', e(add('x', 'a'), 'y')), ('v', e(add('y', 'b'), 'z')),
            ('r', e(add('x', 'c'), 'w')), ('s', e(add('w', 'd'), 'z'))],
            e(add('a', 'b'), add('c', 'd')))

    def contact_transport(name):
        def eq(u, v):
            return 'id', 'X', u, v

        a, b, x, y = 'abxy'
        act, back, other = map(op, ('L', 'B', 'M'))
        binary = arity('X', 'X', 'X')
        actions = [('X', universe), ('L', binary)]
        transport = quantify(xs('ijk'), eq(act(act(i, j), act(i, k)), act(i, act(j, k))))
        law = [*actions, ('transport', transport)]
        answer = [*xs('ij'), ('T', universe)]
        preimage = quantify(xs(k), arity(eq(act(i, k), j), 'T'))
        onto = ('onto', quantify(answer, arity(preimage, 'T')))

        def diagonal(z):
            return act(z, z)

        d = diagonal(x)
        if name == 'commute':
            return telescope([*law, *xs('ab')], eq(diagonal(act(a, b)), act(a, diagonal(b))))
        if name == 'row':
            return telescope([*law, onto, *xs('xy')], eq(act(d, y), act(x, y)))
        if name == 'rigid':
            same = quantify(xs(k), eq(act(i, k), act(j, k)))
            faithful = quantify(xs('ij'), arity(same, eq(i, j)))
            return telescope([*law, onto, ('faithful', faithful), (x, 'X')], eq(d, x))
        if name == 'twice':
            twice = quantify(xs('ij'), eq(act(i, act(i, j)), j))
            return telescope([*law, ('twice', twice), (x, 'X')], eq(diagonal(d), x))
        if name in ('undo', 'redo'):
            hit = quantify(xs('ij'), eq(act(i, back(i, j)), j))
            undo = quantify(xs('ij'), eq(back(i, act(i, j)), j))
            result = back(d, d) if name == 'undo' else diagonal(back(x, x))
            return telescope([*law, ('B', binary), ('hit', hit), ('undo', undo), (x, 'X')],
                             eq(result, x))
        if name == 'unique':
            cancel = quantify(xs('ijk'), arity(eq(other(i, j), other(i, k)), eq(j, k)))
            apart = quantify([('F', universe)], arity(eq(i, j), 'F'))
            decide = quantify(answer, arity(arity(eq(i, j), 'T'), arity(apart, 'T'), 'T'))
            off = quantify(xs('ij'), arity(apart, eq(act(i, j), other(i, j))))
            return telescope([*actions, ('M', binary), onto, ('cancel', cancel), ('decide', decide),
                              ('off', off), (x, 'X')], eq(d, other(x, x)))
        raise ValueError(name)

    def contact_exchange(name):
        def eq(u, v):
            return 'id', 'X', u, v

        a, b, c, p, q, f, successor, motive = map(op, 'ABCPQFsH')
        x, y, n, t, o = 'xynto'
        endo = arity('X', 'X')
        pair = [('X', universe), ('A', endo), ('B', endo)]
        aa = ('aa', quantify(xs(i), eq(a(a(i)), i)))
        bb = ('bb', quantify(xs(i), eq(b(b(i)), i)))
        conserve = ('conserve', quantify(xs(i), eq(c(b(i)), b(a(i)))))
        if name == 'forced':
            return telescope([*pair, ('C', endo), bb, conserve, (y, 'X')], eq(c(y), b(a(b(y)))))
        if name == 'realize':
            return telescope([*pair, bb, (x, 'X')], eq(b(a(b(b(x)))), b(a(x))))
        if name == 'closed':
            return telescope([*pair, ('C', endo), aa, bb, conserve, (x, 'X')], eq(c(c(x)), x))

        power = arity('N', 'X', 'X')
        args = [(t, 'N'), (i, 'X')]
        step = quantify([(t, 'N')], arity(motive(t), motive(successor(t))))
        steps = quantify([('H', arity('N', universe))], arity(motive(o), step, motive(n)))
        indices = [('N', universe), (o, 'N'), ('s', arity('N', 'N'))]
        first = ('first', quantify(xs(i), eq(p(o, i), i)))
        second = ('second', quantify(xs(i), eq(q(o, i), i)))
        advance = ('advance', quantify(args, eq(p(successor(t), i), b(a(p(t, i))))))
        retreat = ('retreat', quantify(args, eq(q(successor(t), i), q(t, a(b(i))))))
        if name == 'order':
            return telescope([*pair, *indices, ('Q', power), second, retreat,
                              (n, 'N'), ('steps', steps), (x, 'X')],
                             eq(q(successor(n), x), a(b(q(n, x)))))
        if name == 'reply':
            every = quantify([(t, 'N')], motive(t))
            induction = quantify([('H', arity('N', universe))], arity(motive(o), step, every))
            initial = quantify(xs(i), eq(f(o, i), b(i)))
            keep = quantify(args, eq(f(successor(t), f(t, i)), b(a(i))))
            return telescope([*pair, aa, bb, *indices, ('P', power), ('F', power),
                              first, advance, ('initial', initial), ('keep', keep),
                              ('steps', induction), (n, 'N'), (x, 'X')], eq(f(n, x), p(n, b(x))))

        iteration = [*pair, aa, bb, *indices, ('P', power), ('Q', power),
                     first, second, advance, retreat, (n, 'N'), ('steps', steps)]

        def same(z):
            return eq(p(n, b(z)), q(n, a(z)))

        def odd(z):
            return eq(p(n, p(n, b(a(z)))), z)

        if name == 'odd':
            return telescope([*iteration, ('same', quantify(xs(i), same(i))), (x, 'X')], odd(x))
        if name == 'same':
            return telescope([*iteration, ('odd', quantify(xs(i), odd(i))), (x, 'X')], same(x))
        raise ValueError(name)

    def echo(name):
        def eq(u, v):
            return 'id', 'X', u, v

        a, x, y, z = 'axyz'
        if name in ('compound', 'span', 'unmask'):
            row = op('L')
            transport = quantify(xs('ijk'), eq(row(row(i, j), row(i, k)), row(i, row(j, k))))
            flip = quantify(xs('ij'), eq(row(i, row(i, j)), j))
            stem = [('X', universe), ('L', arity('X', 'X', 'X')), ('transport', transport)]

            def forward(r, t):
                return row(r, row(a, t))

            def back(r, t):
                return row(a, row(r, t))

            def agree(t):
                return eq(row(x, t), row(y, t))

            if name == 'span':
                return telescope([*stem, *xs('xyuv'), ('left', agree('u')), ('right', agree('v'))],
                                 agree(row('u', 'v')))
            if name == 'unmask':
                return telescope([*stem, ('flip', flip), *xs('axy'), ('same', agree(row(a, a)))],
                                 agree(a))
            return telescope([*stem, ('flip', flip), *xs('axyz')],
                             eq(forward(row(x, y), z), forward(x, back(y, forward(x, z)))))
        p, b, u, v = map(op, 'PBUV')
        args = [('X', universe), ('P', arity('X', 'X')), ('B', arity('X', 'X'))]
        undo = ('undo', quantify(xs(i), eq(p(b(i)), i)))
        if name == 'hit':
            return telescope([*args, undo, *xs('az'), ('hit', eq(b(z), a))], eq(p(a), z))
        if name == 'extend':
            return telescope([*args, ('U', arity('X', 'X')), ('V', arity('X', 'X')), undo,
                              ('first', quantify(xs(i), eq(u(u(i)), i))),
                              ('second', quantify(xs(i), eq(v(v(i)), i))), (z, 'X')],
                             eq(v(u(p(b(u(v(z)))))), z))
        raise ValueError(name)

    def experiment(name):
        def eq(u, v):
            return 'id', 'X', u, v

        act = op('L')
        transport = quantify(xs('ijk'), eq(act(act(i, j), act(i, k)), act(i, act(j, k))))
        stem = [('X', universe), ('L', arity('X', 'X', 'X')), ('transport', transport)]
        cancel = ('cancel', quantify(xs('ijk'), arity(eq(act(i, j), act(i, k)), eq(j, k))))
        r, x, y, z, t, s = 'rxyzts'
        if name == 'total':
            # Derive the output term from the four local renewals independently.
            def response(chain):
                value = t
                for actor in chain:
                    value = act(actor, value)
                return value

            start = [r, x, z]
            chain = start.copy()
            for edge in (0, 1, 1, 0):
                a, b = chain[edge:edge+2]
                chain[edge:edge+2] = [b, act(b, a)]
            return telescope([*stem, *xs('rxzt')], eq(response(chain), response(start)))
        if name == 'prepare':
            preimage = quantify(xs(k), arity(eq(act(i, k), j), 'T'))
            onto = quantify([*xs('ij'), ('T', universe)], arity(preimage, 'T'))
            quiet = quantify(xs(i), eq(act(act(x, r), i), act(r, i)))
            return telescope([*stem, ('onto', onto), *xs('rxzt'), ('quiet', quiet)],
                             eq(act(act(z, act(x, r)), t), act(act(z, r), t)))
        if name == 'pullback':
            same = quantify(xs(i), eq(act(act(s, x), i), act(act(s, y), i)))
            return telescope([*stem, cancel, *xs('sxyt'), ('same', same)], eq(act(x, t), act(y, t)))
        updated = act(s, x)
        quiet = eq(act(updated, act(s, t)), act(s, act(updated, t)))
        unchanged = eq(act(x, t), act(updated, t))
        if name == 'detect':
            return telescope([*stem, cancel, *xs('sxt'), ('quiet', quiet)], unchanged)
        if name == 'silent':
            return telescope([*stem, *xs('sxt'), ('unchanged', unchanged)], quiet)
        raise ValueError(name)

    def learn(name):
        def eq(u, v):
            return 'id', 'X', u, v

        act, f, d, r, m = map(op, ('act', 'F', 'D', 'R', 'M'))
        a, c, p, q, t, u, v, x, y, s = 'acpqtuvxys'
        unary = arity('X', 'X')
        if name in ('swap_equal', 'swap_inverse'):
            forward = quantify(xs(i), eq(f(d(i)), r(f(i))))
            relation = (('same', quantify(xs(i), eq(r(i), d(i)))) if name == 'swap_equal'
                        else ('undo', quantify(xs(i), eq(d(r(i)), i))))
            return telescope([('X', universe), ('F', unary), ('D', unary), ('R', unary),
                              ('forward', forward), relation, *xs(t)], eq(f(r(t)), d(f(t))))

        def drive(pair, value):
            for row in pair:
                value = act(row, value)
            return value

        def generated(start, controls, update, end):
            # Induction over arbitrary finite runs starting from the supplied state.
            state = 'ijk'[:len(start)]
            pred = arity(*(['X'] * len(state)), universe)
            step = quantify(xs(state + controls), arity(m(*state), m(*update)))
            return quantify([('M', pred)], arity(m(*start), step, m(*end)))

        base = [('X', universe), ('act', arity('X', 'X', 'X'))]
        transport = ('transport', quantify(xs('ijk'), eq(act(act(i, j), act(i, k)), act(i, act(j, k)))))
        flip = ('flip', quantify(xs('ij'), eq(act(i, act(i, j)), j)))
        if name == 'rows':
            word = generated((x, y, act(x, y)), s, [act(s, z) for z in 'ijk'], 'uvw')
            return telescope([*base, transport, *xs('xyuvw'), ('word', word)], eq('w', act(u, v)))
        pair = (a, c)
        if name in ('forward', 'word'):
            replies = tuple(map(f, pair))
            preserve = quantify(xs('ij'), eq(f(act(i, j)), act(f(i), f(j))))
            args = [*base, ('F', unary), ('preserve', preserve)]
            if name == 'forward':
                return telescope([*args, *xs('act')], eq(f(drive(pair, t)), drive(replies, f(t))))
            run = generated((t, f(t)), 'ac', (drive(pair, i), drive(replies, j)), 'uv')
            return telescope([*args, *xs('tuv'), ('run', run)], eq(f(u), v))
        medial = ('medial', quantify(xs('ijkh'), eq(act(act(i, j), act(k, h)), act(act(i, k), act(j, h)))))
        if name == 'parity':
            word = generated(pair, s, (act(s, j), act(s, i)), 'uv')
            return telescope([*base, medial, flip, *xs('acuvt'), ('word', word)],
                             eq(drive((u, v), t), drive(pair, t)))
        if name == 'correct':
            old = (u, v)
            error = (drive(old, y), 'z')
            corrected = drive(error, drive(old, drive(old, t)))
            return telescope([*base, transport, medial, flip, *xs('uvyzt')],
                             eq(corrected, drive((y, 'z'), t)))
        renew = generated(pair, '', (j, act(j, i)), 'pq')
        args = [*xs('acpqt'), ('renew', renew)]
        if name == 'retain':
            return telescope([*base, transport, *args], eq(drive((p, q), t), drive(pair, t)))
        if name == 'reverse':
            return telescope([*base, transport, flip, *args], eq(drive((q, p, *pair), t), t))
        raise ValueError(name)

    def grow(name):
        def eq(u, v, carrier='X'):
            return 'id', carrier, u, v

        a, b, c, s, t, u, v, x, y, z = 'abcstuvxyz'
        d, r, e, f, response, read = map(op, ('d', 'r', 'e', 'f', 'H', 'read'))
        unary = arity('X', 'X')
        index = [(s, 'K')]

        def route(start, end, joint, vertical=None, higher=False):
            m = op('M')
            state = 'ijk'[:len(start)]
            level = {'Universe': {'Concrete': 1}} if higher else universe
            pred = arity(*(['X'] * len(start)), level)
            steps = [quantify(xs(state), arity(m(*state), m(*joint)))]
            if vertical is not None:
                steps.append(quantify([*index, *xs(state)], arity(m(*state), m(*vertical))))
            return quantify([('M', pred)], arity(m(*start), *steps, m(*end)))

        if name in ('acquire', 'exchange', 'commute', 'track'):
            act = op('act')

            def drive(rows, value):
                for actor in rows:
                    value = act(actor, value)
                return value

            table = [('X', universe), ('act', arity('X', 'X', 'X'))]
            if name != 'exchange':
                table.append(('transport', quantify(xs('ijk'),
                              eq(act(act(i, j), act(i, k)), act(i, act(j, k))))))
            table.extend([
                ('medial', quantify(xs('ijkh'), eq(act(act(i, j), act(k, h)), act(act(i, k), act(j, h))))),
                ('flip', quantify(xs('ij'), eq(act(i, act(i, j)), j)))])
            if name == 'acquire':
                law = quantify(xs(i), eq(response(d(i)), drive((a, b), response(i))))
                old = (u, v)
                residual = (drive(old, y), z)
                corrected = drive(old + old + residual, j)
                run = route((t, response(t)), 'pq', (d(d(i)), corrected))
                return telescope([*table, ('d', unary), ('H', unary), *xs('abuvxyz'), ('law', law),
                                  ('first', eq(y, response(x))), ('second', eq(z, response(d(x)))),
                                  *xs('tpq'), ('run', run)], eq(response('p'), 'q'))
            if name == 'commute':
                return telescope([*table, *xs('abcdt')], eq(drive('abcd', t), drive('cdab', t)))
            if name == 'track':
                m = op('M')
                pair = (a, b)
                step = quantify(xs('ijab'), arity(m(i, j), m(drive(pair, i), drive(pair + pair, j))))
                run = quantify([('M', rel)], arity(m(t, x), step, m(u, v)))
                return telescope([*table, *xs('txuv'), ('run', run)], eq(drive((t, u), x), v))
            # Execute four neighboring renewals independently of the closed expression.
            rows = list('abcd')
            for edge in (1, 0, 2, 1):
                left, right = rows[edge:edge+2]
                rows[edge:edge+2] = [right, act(right, left)]
            after = read(drive(rows[:2], s), drive(rows[2:], t))
            return telescope([*table, ('read', arity('X', 'X', 'X')), *xs('abcdst')],
                             eq(after, read(drive('cd', s), drive('ab', t))))

        args = [('X', universe), ('K', universe)]
        if name == 'compact':
            g, m, post = map(op, ('g', 'M', 'P'))
            fresh = [('l', 'J')]
            old_cross = quantify([*index, *xs(i)], eq(g(e(s, i)), e(s, g(i))))
            new_cross = quantify([*fresh, *xs(i)], eq(g(f('l', i)), f('l', g(i))))
            sweep = quantify(xs(i), arity(m(i), m(g(i))))
            visit = quantify([*xs(j), ('M', arity('X', {'Universe': {'Concrete': 1}}))],
                             arity(m(t), sweep, m(j)))
            apply_new = quantify([*fresh, *xs(i)], arity(m(i), m(f('l', i))))
            cover = quantify([*index, ('M', arity('X', universe))], arity(m(t), apply_new, m(e(s, t))))
            run = route('xy', 'uv', (d(i), r(j)), (i, e(s, j)))
            base = quantify(xs('ij'), arity(post(i, j), post(d(i), r(j))))
            put = quantify([*fresh, *xs('ij')], arity(post(i, j), post(i, f('l', j))))
            return telescope([*args, ('J', universe), ('d', unary), ('r', unary),
                              ('e', arity('K', 'X', 'X')), ('f', arity('J', 'X', 'X')),
                              ('g', unary), (t, 'X'), ('old', old_cross), ('fresh', new_cross),
                              ('visit', visit), ('cover', cover), *xs('xyuv'), ('run', run),
                              ('P', rel), ('seed', post(x, y)), ('base', base), ('put', put)], post(u, v))
        if name == 'keep':
            old, now, slot = map(op, ('old', 'now', 'slot'))
            kept = quantify([*index, *xs(i)], eq(now(slot(s), i), old(s, i)))
            replay = route((x, y, y), 'uvw', (d(i), r(j), r(k)), (i, old(s, j), now(slot(s), k)))
            return telescope([*args, ('J', universe), ('d', unary), ('r', unary),
                              ('old', arity('K', 'X', 'X')), ('now', arity('J', 'X', 'X')),
                              ('slot', arity('K', 'J')), ('kept', kept), *xs('xyuvw'), ('run', replay)],
                             eq(v, 'w'))
        if name == 'separate':
            args.append(('Y', universe))
        if name != 'erase':
            args.append(('d', unary))
        args.extend([('r', unary), ('e', arity('K', 'X', 'X'))])
        indexed = [*index, *xs('ij')]
        if name == 'erase':
            cancel = quantify(xs('ij'), arity(eq(r(i), r(j)), eq(i, j)))
            undo = quantify(indexed, arity(eq(e(s, i), e(s, j)), eq(i, j)))
            suffix = route((e(a, y), y), 'uv', (r(i), r(j)), (e(s, i), e(s, j)))
            return telescope([*args, ('cancel', cancel), ('undo', undo), (a, 'K'), *xs('yuv'),
                              ('suffix', suffix), ('same', eq(u, v))], eq(e(a, y), y))
        joint, vertical = (d(i), r(j)), (i, e(s, j))
        run = route('xy', 'uv', joint, vertical, higher=name == 'factor')
        if name == 'factor':
            base, post = map(op, 'BP')
            cross = quantify([*index, *xs(i)], eq(r(e(s, i)), e(s, r(i))))
            advance = quantify(xs('ij'), arity(base(i, j), base(*joint)))
            begin = quantify(xs('ij'), arity(base(i, j), post(i, j)))
            add = quantify(indexed, arity(post(i, j), post(*vertical)))
            return telescope([*args, ('cross', cross), *xs('xyuv'), ('run', run),
                              ('B', rel), ('seed', base(x, y)), ('base', advance),
                              ('P', rel), ('begin', begin), ('add', add)], post(u, v))
        if name == 'separate':
            base = quantify(xs('ij'), eq(read(*joint), read(i, j), 'Y'))
            stable = quantify(indexed, eq(read(*vertical), read(i, j), 'Y'))
            also = route('xy', (u, f(v)), joint, vertical)
            return telescope([*args, ('f', unary), ('read', arity('X', 'X', 'Y')),
                              ('base', base), ('stable', stable), *xs('xyuv'), ('before', run),
                              ('also', also)], eq(read(u, f(v)), read(u, v), 'Y'))
        raise ValueError(name)

    def born(name):
        """Generation, closed transfer and unique response on a generated ray."""
        c, d, e, i, j, k, n, o, r, t, u, v, w, x, y, z = 'cdeijknortuvwxyz'
        pred, act, flip, orient, emit = map(op, ('M', 'act', 'J', 's', 'b'))
        add, mul, edge, way, height, tally, stock = map(op, ('a', 'mul', 'Edge', 'way', 'h', 'L', 'H'))
        succ, plus, minus, readout, amplitude = map(op, ('succ', 'plus', 'minus', 'q', 'p'))

        def eq(domain, first, second):
            return 'id', domain, first, second

        def same(first, second):
            return eq('R', first, second)

        def types(names):
            return [(symbol, universe) for symbol in names]

        def vals(*names):
            return [(symbol, 'R') for symbol in names]

        def ray(names, body):
            return quantify([(symbol, 'N') for symbol in names], body)

        def numeric(names, body):
            return quantify(vals(*names), body)

        def cancel_left(prefix):
            return numeric('uv', arity(same(add(prefix, u), add(prefix, v)), same(u, v)))

        if name == 'origin':
            seed = 'seed'
            step = quantify(xs('ij'), arity(pred(i), pred(j), pred(act(i, j))))
            made = quantify([('M', arity('X', universe))], arity(pred(seed), step, pred(x)))
            move = quantify(xs('ij'), eq('X', flip(act(i, j)), act(flip(i), flip(j))))
            observe = quantify(xs('i'), eq('A', emit(flip(i)), orient(emit(i))))
            return telescope([
                *types('XA'), ('J', arity('X', 'X')), ('s', arity('A', 'A')), ('b', arity('X', 'A')),
                ('act', arity('X', 'X', 'X')), (seed, 'X'), ('initial', eq('X', flip(seed), seed)),
                ('equivar', move), ('emit', observe), (x, 'X'), ('made', made)],
                eq('A', emit(x), orient(emit(x))))

        add_type = ('a', arity('R', 'R', 'R'))
        mul_type = ('mul', arity('R', 'R', 'R'))
        assoc = ('assoc', numeric('uvw', same(add(add(u, v), w), add(u, add(v, w)))))
        path_type = arity('X', 'X', 'R', universe)
        potential = ('h', arity('X', 'R'))
        if name == 'flow':
            local = quantify([*xs('ij'), (r, 'R')], arity(edge(i, j, r), same(add(height(i), r), height(j))))
            step = quantify([*xs('ij'), *vals(r, t)], arity(pred(i, r), edge(i, j, t), pred(j, add(r, t))))
            loop = quantify([('M', arity('X', 'R', universe))], arity(pred(x, e), step, pred(x, c)))
            return telescope([
                *types('XR'), add_type, (e, 'R'), potential, ('Edge', path_type), ('transfer', local), assoc,
                (x, 'X'), ('unit', same(add(height(x), e), height(x))), ('cancel', cancel_left(height(x))),
                (c, 'R'), ('loops', loop)], same(c, e))
        if name == 'potential':
            join = quantify([*xs('ijk'), *vals(r, t)], arity(
                way(i, j, r), way(j, k, t), way(i, k, add(r, t))))
            flat = numeric('t', arity(way(o, o, t), same(t, e)))
            cancel = numeric('uvw', arity(same(add(u, w), add(v, w)), same(u, v)))
            return telescope([
                *types('XR'), add_type, (e, 'R'), ('way', path_type), (o, 'X'), potential,
                ('b', arity('X', 'R')), ('join', join), ('paths', quantify(xs('i'), way(o, i, height(i)))),
                ('back', quantify(xs('i'), way(i, o, emit(i)))), ('flat', flat), ('cancel', cancel),
                *xs('xy'), (r, 'R'), ('leg', way(x, y, r))], same(add(height(x), r), height(y)))

        next_type = ('succ', arity('N', 'N'))
        length = [(z, 'N'), next_type]
        if name == 'return':
            front, out = 'IO'
            swap = numeric('uvw', same(add(add(u, v), w), add(add(u, w), v)))
            count = quantify([(t, 'N'), (u, 'R')], same(tally(succ(t), u), add(tally(t, u), u)))
            book = ray('t', same(add(stock(succ(t)), out), add(stock(t), front)))
            steps = quantify([('M', arity('N', universe))], arity(
                pred(z), ray('t', arity(pred(t), pred(succ(t)))), pred(n)))
            repeat = numeric('uv', arity(same(tally(n, u), tally(n, v)), same(u, v)))
            return telescope([
                *types('NR'), add_type, (e, 'R'), *length, ('H', arity('N', 'R')), ('L', arity('N', 'R', 'R')),
                *vals(front, out), assoc, ('swap', swap), ('empty', numeric('u', same(tally(z, u), e))),
                ('tally', count), ('book', book), ('cancel', cancel_left(stock(z))), (n, 'N'), ('steps', steps),
                ('back', same(stock(n), stock(z))), ('faithful', repeat)], same(out, front))

        pair_ops = [('plus', arity('X', 'X', 'X')), ('minus', arity('X', 'X', 'X'))]
        q_type = ('q', arity('X', 'R'))

        def total(left, right):
            return add(readout(left), readout(right))

        def mixed(left, right):
            return total(plus(left, right), minus(left, right))

        def twice(amount):
            return add(amount, amount)

        if name == 'gain':
            return telescope([
                *types('XR'), add_type, mul_type, (k, 'R'), q_type, *pair_ops, *xs('xz'),
                ('high', eq('X', plus(x, z), x)), ('low', eq('X', minus(x, z), x)),
                ('dark', same(total(x, z), readout(x))), ('unit', same(mul(k, readout(x)), k)),
                ('balance', same(mixed(x, z), mul(k, total(x, z))))], same(k, total(x, x)))
        if name == 'channel':
            pair, mix, read = map(op, ('pair', 'mix', 'read'))
            channels = quantify(xs('ij'), eq('Y', mix(pair(i, j)), pair(plus(i, j), minus(i, j))))
            dist = numeric('uvw', same(mul(add(u, v), w), add(mul(u, w), mul(v, w))))
            return telescope([
                *types('XYR'), add_type, mul_type, *vals(k, d), *pair_ops, ('pair', arity('X', 'X', 'Y')),
                ('mix', arity('Y', 'Y')), q_type, ('read', arity('Y', 'R')), ('channels', channels),
                ('separate', quantify(xs('ij'), same(read(pair(i, j)), total(i, j)))),
                ('unit', numeric('u', same(mul(d, u), u))), ('dist', dist), ('gain', same(k, twice(d))),
                *xs('xy'), ('balance', same(read(mix(pair(x, y))), mul(k, read(pair(x, y)))))],
                same(mixed(x, y), twice(total(x, y))))
        if name == 'even':
            return telescope([
                *types('XR'), add_type, (e, 'R'), *pair_ops, q_type, *xs('zx'),
                ('left', eq('X', plus(z, x), x)), ('zero', same(readout(z), e)),
                ('unit', same(add(e, readout(x)), readout(x))), ('cancel', cancel_left(readout(x))),
                ('para', same(mixed(z, x), twice(total(z, x))))], same(readout(minus(z, x)), readout(x)))
        if name == 'recursion':
            up = ray('t', eq('X', plus(amplitude(t), v), amplitude(succ(t))))
            down = ray('t', eq('X', minus(amplitude(succ(t)), v), amplitude(t)))
            para = ray('t', same(mixed(amplitude(t), v), twice(total(amplitude(t), v))))
            return telescope([
                *types('XRN'), add_type, *pair_ops, q_type, ('p', arity('N', 'X')), next_type, (v, 'X'),
                ('up', up), ('down', down), ('para', para), (n, 'N')],
                same(total(amplitude(succ(succ(n))), amplitude(n)), twice(total(amplitude(succ(n)), v))))
        if name == 'square':
            line, grid, measure = map(op, ('v', 'g', 'F'))
            vv = 'vv'
            triple = [u, vv, w]
            med = same(add(add(u, vv), add(w, r)), add(add(u, w), add(vv, r)))
            cut = arity(same(add(u, w), add(vv, w)), same(u, vv))
            row = ray('ij', same(grid(succ(i), j), add(grid(i, j), line(j))))
            col = ray('ij', same(grid(i, succ(j)), add(grid(i, j), line(i))))
            rec = ray('i', same(add(measure(succ(succ(i))), measure(i)), twice(add(measure(succ(i)), d))))
            step = ray('i', arity(pred(i), pred(succ(i)), pred(succ(succ(i)))))
            made = quantify([('M', arity('N', universe))], arity(pred(z), pred(succ(z)), step, pred(n)))
            return telescope([
                *types('NR'), add_type, (e, 'R'), *length, (d, 'R'), ('v', arity('N', 'R')),
                ('g', arity('N', 'N', 'R')), ('F', arity('N', 'R')),
                ('assoc', numeric(triple, same(add(add(u, vv), w), add(u, add(vv, w))))),
                ('comm', numeric([u, vv], same(add(u, vv), add(vv, u)))),
                ('medial', numeric([*triple, r], med)), ('cancel', numeric(triple, cut)),
                ('unit', numeric('u', same(add(e, u), u))), ('empty', same(line(z), e)),
                ('inc', ray('i', same(line(succ(i)), add(line(i), d)))),
                ('base', ray('j', same(grid(z, j), e))), ('row', row), ('col', col),
                ('zero', same(measure(z), e)), ('one', same(measure(succ(z)), d)), ('recur', rec),
                (n, 'N'), ('made', made)], same(measure(n), grid(n, n)))
        raise ValueError(name)

    def yardstick(name):
        """Refinement by successful words, crossed tests and actual calibration."""
        a, b, c, d, e, f, g, i, j, k, m, n, o, p, q, r, t, u, v, w, x, y, z = 'abcdefgijkmnopqrtuvwxyz'
        left, right, rel, pred, act, cons, succ = map(op, ('L', 'R', 'R', 'M', 'step', 'cons', 's'))
        made, seen, port, allowed = map(op, ('Made', 'seen', 'port', 'P'))

        def bind(ty, names):
            return [(key, ty) for key in names]

        def over(ty, names, body):
            return quantify(bind(ty, names), body)

        def eq(lhs, rhs, ty='X'):
            return 'id', ty, lhs, rhs

        def deny(prop):
            return arity(prop, 'Void')

        def fold(domain, *cases):
            return quantify([('M', arity(*domain, universe))], arity(*cases))

        result = ('C', universe)
        other = ('T', universe)
        void = ('Void', universe)
        absurd = ('absurd', quantify([other], arity('Void', 'T')))

        def decision(binders, question):
            return quantify([*binders, other], arity(arity(question, 'T'), arity(deny(question), 'T'), 'T'))

        if name in ('stable', 'complete', 'refute'):
            ok = op('O')
            header = bind(universe, 'XAWN')
            if name == 'refute':
                header.append(void)
            header.extend([
                (e, 'W'), ('cons', arity('A', 'W', 'W')), ('step', arity('A', 'X', 'X')),
                (z, 'N'), ('s', arity('N', 'N')), ('O', arity('X', universe)), ('L', arity('X', 'W', universe)),
                ('R', arity('N', 'X', 'X', universe))])
            initial = rel(z, i, j)
            before = rel(m, i, j)
            after = rel(succ(m), i, j)
            child = rel(m, act(a, i), act(a, j))
            children = over('A', a, child)
            round_args = [(m, 'N'), *xs('ij')]
            if name == 'stable':
                header.extend([
                    ('now', over('X', 'ij', arity(initial, ok(j), ok(i)))),
                    ('drop', quantify(round_args, arity(after, before))),
                    ('advance', quantify([*round_args, (a, 'A')], arity(after, child)))])
            else:
                header.extend([
                    ('start', over('X', 'ij', arity(arity(ok(j), ok(i)), initial))),
                    ('meet', quantify(round_args, arity(before, children, after)))])
            letters = [(a, 'A'), (t, 'W')]
            whole, tail = left(i, cons(a, t)), left(act(a, i), t)
            header.extend([
                ('read', over('X', i, arity(left(i, e), ok(i)))), ('idle', over('X', i, arity(ok(i), left(i, e)))),
                ('take', quantify([(i, 'X'), *letters], arity(whole, tail))),
                ('give', quantify([(i, 'X'), *letters], arity(tail, whole)))])
            if name == 'refute':
                scan = quantify([*round_args, other], arity(
                    arity(children, 'T'), over('A', a, arity(deny(child), 'T')), 'T'))
                header.extend([('decide', decision(xs(i), ok(i))), ('scan', scan), absurd])
            grow = over('N', m, arity(pred(m), pred(succ(m))))
            header.extend([(n, 'N'), ('time', fold('N', pred(z), grow, pred(n)))])
            if name == 'stable':
                plateau = over('X', 'ij', arity(rel(n, i, j), rel(succ(n), i, j)))
                push = quantify(letters, arity(pred(t), pred(cons(a, t))))
                return telescope([*header, ('plateau', plateau), *xs('xy'), ('test', rel(n, x, y)),
                                  (w, 'W'), ('word', fold('W', pred(e), push, pred(w))),
                                  ('h', left(y, w))], left(x, w))
            if name == 'complete':
                return telescope([*header, *xs('xy'), ('all', over('W', t, arity(left(y, t), left(x, t))))],
                                 rel(n, x, y))
            use = over('W', t, arity(left(y, t), deny(left(x, t)), 'C'))
            return telescope([*header, *xs('xy'), ('failed', deny(rel(n, x, y))), result, ('use', use)], 'C')

        if name == 'reverse':
            fresh = op('Q')
            old = over('W', t, arity(allowed(t), right(t), left(t)))
            new = over('W', t, arity(fresh(t), left(t), right(t)))
            return telescope([
                ('W', universe), void, *bind(arity('W', universe), 'PQLR'), ('old', old), ('fresh', new),
                *bind('W', 'uv'), ('before', allowed(u)), ('left', left(u)), ('miss', deny(right(u))),
                ('after', fresh(v)), ('right', right(v)), ('fail', deny(left(v))), result,
                ('use', arity(deny(fresh(u)), deny(allowed(v)), deny(eq(u, v, 'W')), 'C'))], 'C')

        if name == 'enlarge':
            one, two, embed = map(op, ('A', 'B', 'embed'))
            carry = over('W', t, arity(left(t), one(embed(t))))
            reflect = over('W', t, arity(two(embed(t)), right(t)))
            reverse = over('V', v, arity(one(v), two(v)))
            return telescope([
                *bind(universe, 'WV'), void, *bind(arity('W', universe), 'LR'), *bind(arity('V', universe), 'AB'),
                ('embed', arity('W', 'V')), ('carry', carry), ('reflect', reflect), (u, 'W'),
                ('yes', left(u)), ('no', deny(right(u))), result,
                ('use', arity(one(embed(u)), deny(two(embed(u))), deny(reverse), 'C'))], 'C')

        if name == 'square':
            win = op('W')
            test = decision([(i, 'K'), (j, 'P')], win(i, j))
            old, lost = win(c, p), deny(win(d, q))
            a1, a2 = win(c, q), win(d, p)
            return telescope([
                *bind(universe, 'KP'), void, ('W', arity('K', 'P', universe)),
                *bind('K', 'cd'), *bind('P', 'pq'), ('old', old), ('lost', lost), ('test', test), result,
                ('criterion', arity(old, a1, deny(a2), lost, 'C')), ('choices', arity(old, a2, deny(a1), lost, 'C')),
                ('either', arity(old, deny(a1), deny(a2), lost, 'C')), ('together', arity(old, a1, a2, lost, 'C'))], 'C')

        if name == 'frozen':
            old = over('W', t, arity(right(c, p, t), left(c, p, t)))
            fresh = over('W', t, arity(left(d, q, t), right(d, q, t)))
            forth = over('W', t, arity(left(d, p, t), left(d, q, t)))
            back = over('W', t, arity(right(d, q, t), right(d, p, t)))
            opposite = over('W', t, arity(left(d, p, t), right(d, p, t)))
            change = arity(arity(left(c, p, u), left(d, p, u)), arity(right(d, p, u), right(c, p, u)), 'Void')
            return telescope([
                *bind(universe, 'KPW'), void, *bind(arity('K', 'P', 'W', universe), 'LR'),
                *bind('K', 'cd'), *bind('P', 'pq'), ('old', old), ('fresh', fresh), ('forth', forth), ('back', back),
                *bind('W', 'uv'), ('first', left(c, p, u)), ('miss', deny(right(c, p, u))),
                ('last', right(d, q, v)), ('fail', deny(left(d, q, v))), result,
                ('use', arity(opposite, right(d, p, v), deny(left(d, p, v)), deny(eq(c, d, 'K')), change, 'C'))], 'C')

        if name == 'calibrate':
            issue, token = map(op, ('issue', 'Token'))
            blank, fee = 'blank', 'fee'
            boot = over('X', i, made(issue(i, blank, fee, i)))
            inspect = quantify([(i, 'X'), (b, 'B'), (r, 'Q'), (j, 'X'), other], arity(
                made(issue(i, b, r, j)), arity(eq(b, blank, 'B'), eq(r, fee, 'Q'), eq(j, i), 'T'), 'T'))
            sample = [(o, 'S'), (u, 'V')]
            store = over('S', o, arity(made(o), token(o, seen(o))))
            receipt = quantify(sample, arity(token(o, u), made(o)))
            faithful = quantify(sample, arity(token(o, u), eq(u, seen(o), 'V')))
            out = issue(x, k, a, y)
            valid = [eq(k, blank, 'B'), eq(a, fee, 'Q'), eq(y, x)]
            learn = arity(*valid, token(out, seen(out)))
            unpack = quantify([(v, 'V'), other], arity(token(out, v), arity(*valid, eq(v, seen(out), 'V'), 'T'), 'T'))
            reject = over('V', v, arity(deny(made(out)), token(out, v), 'Void'))
            return telescope([
                *bind(universe, 'XBQSV'), void, (blank, 'B'), (fee, 'Q'), ('issue', arity('X', 'B', 'Q', 'X', 'S')),
                ('Made', arity('S', universe)), ('seen', arity('S', 'V')), ('Token', arity('S', 'V', universe)),
                ('pay', boot), ('inspect', inspect), ('store', store), ('receipt', receipt), ('faithful', faithful),
                (x, 'X'), (k, 'B'), (a, 'Q'), (y, 'X'), result, ('use', arity(learn, unpack, reject, 'C'))], 'C')

        if name == 'reader':
            accept = over('S', i, arity(made(i), eq(seen(i), 'yes', 'V')))
            reject = over('S', i, arity(deny(made(i)), eq(seen(i), 'no', 'V')))
            match = eq(seen(i), u, 'V')
            use = arity(over('S', i, arity(made(i), match)), over('S', i, arity(match, made(i))), 'C')
            return telescope([
                *bind(universe, 'SV'), void, ('Made', arity('S', universe)), ('seen', arity('S', 'V')),
                *bind('V', ('yes', 'no')), ('positive', accept), ('negative', reject),
                ('split', decision([(i, 'S')], made(i))), ('apart', deny(eq('no', 'yes', 'V'))), absurd,
                (o, 'S'), ('paid', made(o)), (u, 'V'), ('token', eq(u, seen(o), 'V')), result, ('use', use)], 'C')

        pulse, free, held = map(op, ('f', 'Free', 'Held'))
        if name == 'program':
            read = over('S', o, arity(made(o), eq(seen(o), u, 'V')))
            out = port(pulse(i))
            latch = over('X', i, arity(free(i), made(out), eq(seen(out), u, 'V'), held(i)))
            cycle = fold('X', pred(pulse(x)), over('X', i, arity(pred(i), pred(pulse(i)))), pred(x))
            use = over('X', z, arity(free(z), eq(pulse(z), x), made(port(pulse(z))), held(z), 'C'))
            return telescope([
                *bind(universe, 'XSV'), (f, arity('X', 'X')), ('port', arity('X', 'S')), ('seen', arity('S', 'V')),
                (u, 'V'), ('Made', arity('S', universe)), *bind(arity('X', universe), ('Free', 'Held')),
                ('push', over('X', i, arity(free(i), free(pulse(i))))), ('read', read), ('latch', latch),
                (x, 'X'), ('seed', free(x)), ('paid', made(port(x))), ('cycle', cycle), result, ('use', use)], 'C')

        if name == 'scan':
            ok, trial = map(op, ('OK', 'Try'))
            advance = over('X', i, arity(trial(i), deny(ok(i)), trial(pulse(i))))
            save = over('X', i, arity(trial(i), ok(i), held(i)))
            route = fold('X', pred(y), over('X', i, arity(pred(pulse(i)), pred(i))), pred(x))
            return telescope([
                ('X', universe), void, (f, arity('X', 'X')), *bind(arity('X', universe), ('OK', 'Try', 'Held')),
                ('split', decision(xs(i), ok(i))), ('advance', advance), ('save', save), *xs('xy'),
                ('initial', trial(x)), ('last', ok(y)), ('route', route), result,
                ('use', over('X', z, arity(trial(z), ok(z), held(z), 'C')))], 'C')

        if name == 'reuse':
            retry = app(g, z)
            same = eq(retry, pulse(z))
            return telescope([
                ('X', universe), *bind(arity('X', 'X'), 'fg'), ('P', arity('X', universe)), (x, 'X'),
                ('check', over('X', i, arity(allowed(i), eq(i, x)))), (z, 'X'), ('paid', allowed(pulse(z))), result,
                ('use', arity(arity(allowed(retry), same), arity(same, allowed(retry)), 'C'))], 'C')

        if name == 'turn':
            unique = over('X', 'ij', arity(allowed(i), allowed(j), eq(i, j)))
            probe = allowed(pulse(k, i))
            idle = quantify([(k, 'K'), (i, 'X'), (t, 'W')], arity(probe, left(k, i, t)))
            check = quantify([(k, 'K'), (i, 'X')], arity(left(k, i, e), probe))
            cancel = over('X', 'ij', arity(eq(pulse(c, i), pulse(c, j)), eq(i, j)))

            def wins(source, winner, loser):
                includes = over('W', t, arity(left(source, loser, t), left(source, winner, t)))
                return [includes, left(source, winner, e), deny(left(source, loser, e))]

            return telescope([
                *bind(universe, 'KXW'), void, (e, 'W'), (f, arity('K', 'X', 'X')), ('P', arity('X', universe)),
                ('L', arity('K', 'X', 'W', universe)), ('unique', unique), ('idle', idle), ('check', check),
                *bind('K', 'cd'), *xs('uv'), ('paid', allowed(pulse(c, u))),
                ('changed', deny(eq(pulse(d, u), pulse(c, u)))), ('found', allowed(pulse(d, v))),
                ('cancel', cancel), result,
                ('use', arity(*wins(c, u, v), *wins(d, v, u), deny(eq(u, v)), 'C'))], 'C')

        if name == 'rename':
            h, step2, enc1, enc2, choose, put = map(op, ('h', 'g', 'left', 'right', 'choose', 'put'))
            link = quantify([(a, 'A'), (i, 'X')], eq(step2(a, h(i)), h(pulse(a, i))))
            hide = over('X', i, eq(enc2(h(i)), enc1(i), 'V'))
            start = pred(x, h(x), put(r, enc1(x)), put(r, enc2(h(x))))
            one, two = pulse(choose(b, u), i), step2(choose(b, v), j)
            grow = quantify([(b, 'I'), *xs('ij'), *bind('T', 'uv')], arity(
                pred(i, j, u, v), pred(one, two, put(u, enc1(one)), put(v, enc2(two)))))
            run = fold('XXTT', start, grow, pred(y, z, p, q))
            conflict = quantify([(d, arity('T', 'X'))], arity(eq(app(d, p), x), eq(app(d, q), h(x)), 'Void'))
            return telescope([
                *bind(universe, 'XAIVT'), void, ('h', arity('X', 'X')), *bind(arity('A', 'X', 'X'), 'fg'),
                *bind(arity('X', 'V'), ('left', 'right')), ('choose', arity('I', 'T', 'A')), ('put', arity('T', 'V', 'T')),
                ('link', link), ('hide', hide), (x, 'X'), ('diff', deny(eq(x, h(x)))), (r, 'T'),
                *xs('yz'), *bind('T', 'pq'), ('run', run), result, ('use', arity(eq(p, q, 'T'), conflict, 'C'))], 'C')

        if name == 'signal':
            addition, second = map(op, ('add', 'g'))
            first, after = pulse(u), second(u)
            cancel = over('Q', 'ij', arity(eq(addition(first, i), addition(first, j)), eq(i, j, 'Q')))
            unique = over('X', 'ij', arity(allowed(i), allowed(j), eq(i, j)))
            idle = over('W', t, arity(allowed(after), left(u, t)))
            neutral, unchanged = eq(d, z, 'Q'), eq(after, first)
            lose = arity(deny(neutral), left(u, e), 'Void')
            displacement = over('W', t, arity(deny(left(u, t)), neutral, 'Void'))
            use = arity(arity(neutral, unchanged), arity(unchanged, neutral), lose, displacement, 'C')
            return telescope([
                *bind(universe, 'XQW'), void, *bind('Q', 'zd'), ('add', arity('X', 'Q', 'X')),
                *bind(arity('X', 'X'), 'fg'), ('P', arity('X', universe)), ('L', arity('X', 'W', universe)),
                (e, 'W'), (u, 'X'), ('paid', allowed(first)), ('join', eq(after, addition(first, d))),
                ('unit', eq(addition(first, z), first)), ('cancel', cancel), ('unique', unique), ('idle', idle),
                ('check', arity(left(u, e), allowed(after))), result, ('use', use)], 'C')

        observe, trace, seek = map(op, ('O', 'trace', 'seek'))
        only = ('only', over('X', i, arity(observe(i), eq(i, u))))
        if name == 'control':
            window = op('W')
            stop = over('X', i, arity(observe(i), eq(seek(i), i)))
            scan = over('X', i, arity(deny(observe(i)), eq(seek(i), pulse(i))))
            rest = over('X', i, arity(eq(i, u), eq(trace(i), i)))
            push = over('X', i, arity(deny(eq(i, u)), eq(trace(i), pulse(i))))
            grow = quantify([(m, 'N'), *xs('ij')], arity(pred(m, i, j), pred(succ(m), seek(i), trace(j))))
            path = fold('NXX', pred(z, x, x), grow, pred(n, y, q))
            return telescope([
                *bind(universe, 'XN'), void, (z, 'N'), ('s', arity('N', 'N')), ('O', arity('X', universe)),
                ('W', arity('N', universe)), *bind(arity('X', 'X'), (f, 'seek', 'trace')), (u, 'X'),
                ('stored', observe(u)), only, ('stop', stop), ('scan', scan), ('rest', rest), ('pulse', push),
                ('test', decision(xs(i), eq(i, u))), (x, 'X'), (n, 'N'), *xs('yq'), ('path', path),
                ('realize', arity(window(n), observe(y))), ('sound', arity(observe(y), window(n))), result,
                ('use', arity(eq(y, q), arity(window(n), observe(q)), arity(observe(q), window(n)), 'C'))], 'C')

        if name == 'stale':
            hold = over('X', i, eq(trace(i, i), i))
            push = over('X', 'ij', arity(deny(eq(i, j)), eq(trace(i, j), pulse(i))))
            bad, fixed = observe(trace(u, v)), eq(pulse(u), u)
            return telescope([
                ('X', universe), void, ('O', arity('X', universe)), (f, arity('X', 'X')),
                ('trace', arity('X', 'X', 'X')), *xs('uv'), ('paid', observe(u)), only, ('hold', hold),
                ('push', push), ('wrong', deny(eq(u, v))), result,
                ('use', arity(observe(trace(u, u)), arity(bad, fixed), arity(fixed, bad), 'C'))], 'C')

        def time(index):
            grow = over('N', m, arity(pred(m), pred(succ(m))))
            return [(index, 'N'), ('time', fold('N', pred(z), grow, pred(index)))]

        clock = [(z, 'N'), ('s', arity('N', 'N'))]
        extra, new = op('h'), op('g')
        if name == 'combine':
            add = op('add')
            unit = over('N', k, eq(add(k, z), k, 'N'))
            plus = over('N', 'km', eq(add(k, succ(m)), succ(add(k, m)), 'N'))
            idle = over('X', i, eq(extra(z, i), i))
            more = quantify([(m, 'N'), (i, 'X')], eq(extra(succ(m), i), pulse(extra(m, i))))
            return telescope([
                *bind(universe, 'XN'), *clock, ('add', arity('N', 'N', 'N')), (f, arity('X', 'X')),
                ('h', arity('N', 'X', 'X')), ('unit', unit), ('plus', plus), ('idle', idle), ('more', more),
                (k, 'N'), *time(d), (u, 'X')], eq(extra(add(k, d), u), extra(d, extra(k, u))))

        compose = over('X', i, eq(new(i), extra(pulse(i))))
        returned = eq(extra(x), x)
        if name == 'period':
            cancel = over('X', 'ij', arity(eq(new(i), new(j)), eq(i, j)))
            ready = quantify([(i, 'X'), (t, 'W')], arity(eq(pulse(i), x), left(i, t)))
            now = over('X', i, arity(eq(new(i), x), right(i, e)))
            zero = over('X', i, arity(right(i, e), eq(new(i), x)))
            top = over('W', t, arity(left(q, t), left(p, t)))
            preservation = arity(top, right(q, e), right(p, e))
            use = arity(arity(eq(p, q), returned), arity(returned, eq(p, q)), arity(preservation, returned), 'C')
            return telescope([
                *bind(universe, 'XW'), *bind(arity('X', 'X'), 'fgh'), *xs('xpq'),
                ('compose', compose), ('old', eq(pulse(p), x)), ('fresh', eq(new(q), x)),
                ('cancel', cancel), *bind(arity('X', 'W', universe), 'LR'), (e, 'W'),
                ('ready', ready), ('now', now), ('zero', zero), result, ('use', use)], 'C')

        if name == 'uniform':
            shift = op('shift')
            args = [(a, 'A'), (i, 'X')]
            commute = quantify(args, eq(extra(shift(a, i)), shift(a, extra(i))))
            grow = quantify(args, arity(pred(i), pred(shift(a, i))))
            orbit = fold('X', pred(x), grow, pred(pulse(u)))
            return telescope([
                *bind(universe, 'XA'), *bind(arity('X', 'X'), 'hfg'), ('shift', arity('A', 'X', 'X')),
                ('commute', commute), ('combine', compose), (x, 'X'), ('back', returned), (u, 'X'),
                ('orbit', orbit)], eq(new(u), pulse(u)))

        if name in ('windows', 'collapse'):
            args = [(i, 'X'), (m, 'N')]
            ready = eq(pulse(i), x)
            zero = over('X', i, arity(left(i, z), ready))
            split = quantify([*args, other], arity(
                left(i, succ(m)), arity(ready, 'T'), arity(left(pulse(i), m), 'T'), 'T'))
            laws = [('zero', zero), ('split', split)]
            if name == 'windows':
                now = quantify(args, arity(eq(new(i), x), right(i, m)))
                push = quantify(args, arity(right(new(i), m), right(i, succ(m))))
                return telescope([
                    *bind(universe, 'XN'), *clock, *bind(arity('X', 'X'), 'fg'), (x, 'X'),
                    *bind(arity('X', 'N', universe), 'LR'), ('same', over('X', i, eq(pulse(i), new(i)))),
                    *laws, ('now', now), ('push', push), *time(n), (u, 'X'), ('h', left(u, n))], right(u, n))
            now = quantify(args, arity(ready, left(i, m)))
            reopen = quantify([('h', arity('X', 'X'))], arity(eq(extra(pulse(u)), x), deny(returned), left(u, n), 'Void'))
            use = arity(arity(left(u, n), eq(u, x)), arity(eq(u, x), left(u, n)), reopen, 'C')
            return telescope([
                *bind(universe, 'XN'), void, *clock, (f, arity('X', 'X')), (x, 'X'), ('L', arity('X', 'N', universe)),
                *laws, ('now', now), (u, 'X'), ('fixed', eq(pulse(u), u)), *time(n), result, ('use', use)], 'C')

        raise ValueError(name)

    def motive(name):
        """Surviving responders, language inclusion, transfer and identification."""
        a, b, c, d, e, i, j, k, l, o, p, q, r, s, t, u, v, w, x, y, z = 'abcdeijklopqrstuvwxyz'
        act, cons, edge, can, link, pred = map(op, ('step', 'cons', 'E', 'A', 'R', 'M'))
        present, candidate, read, mark = map(op, ('P', 'Q', 'read', 'mark'))

        def bind(ty, names):
            return [(key, ty) for key in names]

        def over(ty, names, body):
            return quantify(bind(ty, names), body)

        def eq(lhs, rhs, ty='X'):
            return 'id', ty, lhs, rhs

        def deny(prop):
            return arity(prop, 'Void')

        def fold(domain, *cases):
            return quantify([('M', arity(*domain, universe))], arity(*cases))

        result = ('C', universe)
        other = ('T', universe)
        void = ('Void', universe)
        absurd = ('absurd', quantify([other], arity('Void', 'T')))
        if name == 'survivor':
            only, move, reply = map(op, ('Only', 'moveOne', 'reply'))
            carry = quantify([(k, 'K'), (a, 'A'), (i, 'H'), (v, 'X')], arity(
                only(k), link(k, i, v), link(k, act(a, i), move(k, a, v))))
            exact = quantify([(k, 'K'), (t, 'I'), (i, 'H'), (v, 'X')], arity(
                only(k), link(k, i, v), eq(read(t, i), reply(t, k, v), 'Y')))
            grow = quantify([(a, 'A'), *bind('H', 'ij')], arity(
                pred(i, j), pred(act(a, i), act(a, j))))
            return telescope([
                *bind(universe, 'HKXAIY'), ('Only', arity('K', universe)), ('R', arity('K', 'H', 'X', universe)),
                ('step', arity('A', 'H', 'H')), ('moveOne', arity('K', 'A', 'X', 'X')),
                ('read', arity('I', 'H', 'Y')), ('reply', arity('I', 'K', 'X', 'Y')),
                ('carry', carry), ('exactRead', exact), (k, 'K'), ('solo', only(k)), *bind('H', 'pq'),
                (u, 'X'), ('left', link(k, p, u)), ('right', link(k, q, u)), *bind('H', 'xy'),
                ('path', fold('HH', pred(p, q), grow, pred(x, y))), (t, 'I')], eq(read(t, x), read(t, y), 'Y'))

        if name == 'joint':
            left, right, both, decode = map(op, ('l', 'r', 'both', 'd'))
            exact = over('H', i, eq(both(left(i), right(i)), read(i), 'Y'))
            blind = quantify([(d, arity('X', 'Y'))], arity(
                eq(decode(left(p)), read(p), 'Y'), eq(decode(left(q)), read(q), 'Y'), 'Void'))
            return telescope([
                *bind(universe, 'HXZY'), void, (l, arity('H', 'X')), (r, arity('H', 'Z')), ('read', arity('H', 'Y')),
                ('both', arity('X', 'Z', 'Y')), ('exactPair', exact), *bind('H', 'pq'),
                ('same', eq(left(p), left(q))), ('apart', deny(eq(read(p), read(q), 'Y'))),
                result, ('use', arity(deny(eq(right(p), right(q), 'Z')), blind, 'C'))], 'C')

        words = [(e, 'W'), ('cons', arity('D', 'W', 'W'))]
        transition = ('step', arity('X', 'D', 'X'))
        answer = ('E', arity('X', 'D', 'K', universe))
        language = ('A', arity('X', 'W', universe))
        empty = ('empty', over('X', i, can(i, e)))
        dk = [(d, 'D'), (k, 'K')]
        dkt = [*dk, (t, 'W')]

        def decomposition(src):
            close = quantify([(src, 'X'), *dkt], arity(
                edge(src, d, k), can(act(src, d), t), can(src, cons(d, t))))
            observe = over('K', k, arity(edge(src, d, k), can(act(src, d), t), 'T'))
            unpack = quantify([(src, 'X'), (d, 'D'), (t, 'W'), other], arity(can(src, cons(d, t)), observe, 'T'))
            return [('close', close), ('openWord', unpack)]

        if name == 'simulate':
            args = [(i, 'X'), *dk, (j, 'X'), (t, 'W')]
            close = quantify(args, arity(edge(i, d, k, j), can(j, t), can(i, cons(d, t))))
            match = quantify([*xs('ip'), *dk, (j, 'X'), result], arity(
                link(i, p), edge(i, d, k, j), quantify([(l, 'K'), (q, 'X')], arity(
                    edge(p, d, l, q), link(j, q), 'C')), 'C'))
            grow = quantify(args, arity(edge(i, d, k, j), pred(j, t), pred(i, cons(d, t))))
            run = fold('XW', over('X', i, pred(i, e)), grow, pred(x, w))
            return telescope([
                *bind(universe, 'XDKW'), *words, ('E', arity('X', 'D', 'K', 'X', universe)), language,
                ('R', arity('X', 'X', universe)), empty, ('close', close), ('matchStep', match),
                *xs('xy'), ('start', link(x, y)), (w, 'W'), ('run', run)], can(y, w))

        if name == 'damage':
            grow = quantify([*xs('ij'), *dkt], arity(
                edge(j, d, k), pred(act(i, d), act(j, d), t), pred(i, j, cons(d, t))))
            prefix = fold('XXW', pred(p, q, cons(a, e)), grow, pred(x, y, w))
            return telescope([
                *bind(universe, 'XDKW'), void, *words, transition, answer, language, empty,
                *decomposition(i), *xs('pq'), (a, 'D'), (b, 'K'), ('last', edge(q, a, b)),
                ('none', over('K', k, deny(edge(p, a, k)))), *xs('xy'), (w, 'W'), ('prefix', prefix),
                result, ('use', arity(can(y, w), deny(can(x, w)), 'C'))], 'C')

        if name == 'filter':
            cell, nxt, run = map(op, ('cell', 'next', 'run'))
            ids = [(i, 'S'), (d, 'D')]
            first = quantify([*ids, (t, 'W')], eq(run(i, cons(d, t)), run(nxt(i, d), t), 'S'))
            record = [present(i), edge(cell(i), d, k)]
            keep = quantify([*ids, (k, 'K')], arity(*record, present(nxt(i, d))))
            was = quantify([*ids, other], arity(present(nxt(i, d)), over('K', k, arity(*record, 'T')), 'T'))
            track = quantify(ids, arity(present(nxt(i, d)), eq(cell(nxt(i, d)), act(cell(i), d))))
            grow = quantify([(d, 'D'), (t, 'W')], arity(pred(t), pred(cons(d, t))))
            live, able = present(run(s, w)), can(cell(s), w)
            return telescope([
                *bind(universe, 'SXDKW'), *words, ('P', arity('S', universe)), ('cell', arity('S', 'X')),
                ('next', arity('S', 'D', 'S')), ('run', arity('S', 'W', 'S')), transition, answer, language,
                ('idle', over('S', i, eq(run(i, e), i, 'S'))), ('first', first), ('keep', keep), ('was', was),
                ('track', track), ('empty', over('X', u, can(u, e))), *decomposition(u), (s, 'S'),
                ('initial', present(s)), (w, 'W'), ('word', fold('W', pred(e), grow, pred(w))),
                result, ('use', arity(arity(able, live), arity(live, able), 'C'))], 'C')

        def subset(lhs, rhs):
            return over('W', t, arity(lhs(t), rhs(t)))

        if name == 'strict':
            better = op('B')
            use = arity(subset(present, candidate), candidate(w), deny(present(w)), 'C')
            return telescope([
                ('W', universe), void, *bind(arity('W', universe), 'ABPQ'), ('readOld', subset(present, can)),
                ('recordNew', subset(better, candidate)), ('includeAll', subset(can, better)),
                (w, 'W'), ('win', better(w)), ('lose', deny(can(w))), result, ('use', use)], 'C')

        if name == 'select':
            decide = quantify([(t, 'W'), other], arity(arity(candidate(t), 'T'), arity(deny(candidate(t)), 'T'), 'T'))
            safe = over('W', t, arity(present(t), deny(candidate(t)), 'Void'))
            use = arity(subset(present, candidate), deny(subset(candidate, present)), 'C')
            return telescope([
                ('W', universe), void, *bind(arity('W', universe), 'PQ'), ('decide', decide), ('safe', safe),
                (w, 'W'), ('won', candidate(w)), ('lost', deny(present(w))), absurd, result, ('use', use)], 'C')

        le, total = map(op, ('L', 'm'))
        order = ('L', arity('Q', 'Q', universe))
        if name == 'price':
            load, here, there, hold, write = map(op, ('load', 'Here', 'There', 'Hold', 'Write'))
            cancel = over('Q', 'ijk', arity(le(total(i, j), total(i, k)), le(j, k)))
            keep = over('D', i, arity(here(i), le(load(i), total(b, c)), hold(i)))
            rescue = over('D', i, arity(there(i), le(load(i), b), write(i)))
            use = arity(write(a), deny(hold(a)), hold(d), deny(write(d)), 'C')
            return telescope([
                *bind(universe, 'DQ'), void, ('m', arity('Q', 'Q', 'Q')), (z, 'Q'), order,
                ('unit', over('Q', i, eq(total(i, z), i, 'Q'))), ('refl', over('Q', i, le(i, i))),
                ('cancel', cancel), *bind('Q', 'bc'), ('price', deny(le(c, z))), ('load', arity('D', 'Q')),
                *bind(arity('D', universe), ['Here', 'There', 'Hold', 'Write']),
                ('original', over('D', i, arity(hold(i), here(i)))), ('keep', keep), ('rescue', rescue),
                ('charge', over('D', i, arity(write(i), le(load(i), b)))), *bind('D', 'ad'),
                ('gone', deny(here(a))), ('spare', there(a)), ('light', le(load(a), b)),
                ('present', here(d)), ('heavy', eq(load(d), total(b, c), 'Q')), result, ('use', use)], 'C')

        def equivalence(lhs, rhs):
            return arity(quantify([other], arity(*lhs, arity(*rhs, 'T'), 'T')),
                         quantify([other], arity(*rhs, arity(*lhs, 'T'), 'T')), 'C')

        if name == 'loss':
            high, low = le('need', 'total'), le('need', b)
            use = equivalence(['Hold', deny('Write')], ['Here', high, deny(low)])
            return telescope([
                ('Q', universe), void, order, *bind(universe, ['Here', 'Hold', 'Write']),
                *bind('Q', ['need', b, 'total']), ('original', arity('Hold', 'Here')), ('full', arity('Hold', high)),
                ('keep', arity('Here', high, 'Hold')), ('available', arity('Here', low, 'Write')),
                ('charge', arity('Write', low)), result, ('use', use)], 'C')

        if name == 'gain':
            inspect = quantify([other], arity('Write', arity('Here', 'Spare', 'T'), arity('There', 'Spare', 'T'), 'T'))
            use = equivalence(['Write', deny('Hold')], [deny('Here'), 'There', 'Spare'])
            return telescope([
                *bind(universe, ['Here', 'There', 'Spare', 'Total', 'Hold', 'Write']), void,
                ('more', arity('Spare', 'Total')), ('keep', arity('Here', 'Total', 'Hold')),
                ('source', arity('Hold', 'Here')), ('backup', arity('There', 'Spare', 'Write')),
                ('inspect', inspect), result, absurd, ('use', use)], 'C')

        if name == 'demand':
            allowed, hold, write, born, reply = map(op, ('Allowed', 'Hold', 'Write', 'Born', 'Reply'))
            carry = lambda target: over('D', d, arity(reply(w, d), target))
            mode = quantify([(w, 'W'), other], arity(
                arity(carry(hold(d)), 'T'), arity(carry(born(w)), carry(write(d)), 'T'), 'T'))
            use = arity(born(p), over('D', d, arity(allowed(d), write(d))), 'C')
            return telescope([
                *bind(universe, 'WD'), void, *bind(arity('D', universe), ['Allowed', 'Hold', 'Write']),
                ('Born', arity('W', universe)), ('Reply', arity('W', 'D', universe)), ('mode', mode), (a, 'D'),
                ('possible', allowed(a)), ('lost', deny(hold(a))), (p, 'W'),
                ('robust', over('D', d, arity(allowed(d), reply(p, d)))), result, ('absurd', arity('Void', 'C')),
                ('use', use)], 'C')

        if name == 'transfer':
            context, pause, put, choose, report = map(op, ('context', 'pause', 'put', 'act', 'report'))
            di = [(d, 'D'), (i, 'S')]
            iu = [(i, 'S'), (u, 'X')]
            retain = quantify(di, eq(mark(pause(d, i)), mark(i)))
            frame = quantify(iu, eq(context(put(i, u)), context(i), 'K'))
            ext = over('S', 'ij', arity(eq(context(i), context(j), 'K'), eq(mark(i), mark(j)), eq(i, j, 'S')))
            grow = quantify(di, arity(pred(i), pred(pause(d, i))))
            graft = put('host', mark(y))
            use = arity(eq(mark(y), mark(x)), eq(choose(t, graft), choose(t, x), 'A'),
                        eq(report(graft, choose(t, graft)), report(x, choose(t, x)), 'Y'), 'C')
            return telescope([
                *bind(universe, 'SKXDIAY'), ('context', arity('S', 'K')), ('mark', arity('S', 'X')),
                ('pause', arity('D', 'S', 'S')), ('put', arity('S', 'X', 'S')), ('act', arity('I', 'S', 'A')),
                ('report', arity('S', 'A', 'Y')), ('retain', retain), ('write', quantify(iu, eq(mark(put(i, u)), u))),
                ('frame', frame), ('ext', ext), *bind('S', [x, y, 'host']), ('matched', eq(context('host'), context(x), 'K')),
                ('delay', fold('S', pred(x), grow, pred(y))), (t, 'I'), result, ('use', use)], 'C')

        tij = [(t, 'I'), *bind('S', 'ij')]
        if name == 'conflict':
            sign, put, report, decode = map(op, ('sign', 'put', 'report', 'decode'))
            grow = quantify(tij, arity(pred(i, j), pred(act(t, i), act(t, j))))
            path = fold('SS', pred(put(mark(a)), put(mark(b))), grow, pred(x, y))
            conflict = arity(eq(decode(report(x)), sign(a), 'V'), eq(decode(report(y)), sign(b), 'V'), 'Void')
            return telescope([
                *bind(universe, 'EXSIYV'), void, ('mark', arity('E', 'X')), ('sign', arity('E', 'V')),
                ('put', arity('X', 'S')), ('step', arity('I', 'S', 'S')), ('report', arity('S', 'Y')),
                ('decode', arity('Y', 'V')), *bind('E', 'ab'), ('shared', eq(mark(a), mark(b))),
                ('opposed', deny(eq(sign(a), sign(b), 'V'))), *bind('S', 'xy'), ('path', path),
                result, ('use', arity(eq(report(x), report(y), 'Y'), conflict, 'C'))], 'C')

        first, second = map(op, 'pq')
        if name == 'anchor':
            change = op('change')
            args = [*xs('ij'), (b, 'B')]
            cancel = quantify([*bind('V', 'ij'), (b, 'B')], arity(
                eq(change(i, b), change(j, b), 'V'), eq(i, j, 'V')))

            def obey(label):
                return quantify(args, arity(edge(i, j, b), eq(label(j), change(label(i), b), 'V')))

            forward = quantify(args, arity(pred(i), edge(i, j, b), pred(j)))
            back = quantify(args, arity(pred(j), edge(i, j, b), pred(i)))
            return telescope([
                *bind(universe, 'XVB'), ('E', arity('X', 'X', 'B', universe)), ('change', arity('V', 'B', 'V')),
                *bind(arity('X', 'V'), 'pq'), ('cancel', cancel), ('left', obey(first)), ('right', obey(second)),
                *xs('xy'), ('pin', eq(first(x), second(x), 'V')),
                ('path', fold('X', pred(x), forward, back, pred(y)))], eq(first(y), second(y), 'V'))

        if name == 'mask':
            pin, mask = op('Pin'), op('r')
            args = [*xs('ij'), (b, 'V')]
            commute = over('V', 'ijk', eq(total(total(i, j), k), total(total(i, k), j), 'V'))
            cancel = over('V', 'ijk', arity(eq(total(i, j), total(i, k), 'V'), eq(j, k, 'V')))
            fits = quantify(args, arity(edge(i, j, b), eq(first(j), total(first(i), b), 'V')))
            flat = quantify(args, arity(edge(i, j, b), eq(mask(i), mask(j), 'V')))
            shifted = lambda site: total(first(site), mask(site))
            obey = quantify(args, arity(edge(i, j, b), eq(shifted(j), total(shifted(i), b), 'V')))
            keep = over('X', i, arity(pin(i), eq(shifted(i), first(i), 'V')))
            return telescope([
                *bind(universe, 'XV'), void, (z, 'V'), ('m', arity('V', 'V', 'V')),
                ('E', arity('X', 'X', 'V', universe)), ('Pin', arity('X', universe)),
                ('unit', over('V', i, eq(total(i, z), i, 'V'))), ('commute', commute), ('cancel', cancel),
                *bind(arity('X', 'V'), 'pr'), ('fits', fits), ('flat', flat),
                ('fixed', over('X', i, arity(pin(i), eq(mask(i), z, 'V')))),
                (x, 'X'), ('shifted', deny(eq(mask(x), z, 'V'))), result,
                ('use', arity(obey, keep, deny(eq(shifted(x), first(x), 'V')), 'C'))], 'C')

        if name == 'world':
            physical, tag, choose, update, decode = map(op, ('physical', 'tag', 'choose', 'update', 'd'))
            law = quantify([(a, 'A'), (i, 'S')], eq(physical(act(a, i)), update(a, physical(i))))
            observed = lambda site: act(choose(t, physical(site)), site)
            grow = quantify(tij, arity(pred(i, j), pred(observed(i), observed(j))))
            clash = quantify([(d, arity('X', 'V'))], arity(
                eq(decode(physical(x)), tag(p), 'V'), eq(decode(physical(y)), tag(q), 'V'), 'Void'))
            return telescope([
                *bind(universe, 'SXVIA'), void, ('physical', arity('S', 'X')), ('tag', arity('S', 'V')),
                ('choose', arity('I', 'X', 'A')), ('step', arity('A', 'S', 'S')), ('update', arity('A', 'X', 'X')),
                ('law', law), *bind('S', 'pq'), ('same', eq(physical(p), physical(q))),
                ('apart', deny(eq(tag(p), tag(q), 'V'))), *bind('S', 'xy'),
                ('path', fold('SS', pred(p, q), grow, pred(x, y))),
                result, ('use', arity(eq(physical(x), physical(y)), clash, 'C'))], 'C')

        if name == 'rebuild':
            live, spared, allowed = map(op, ('Live', 'Spared', 'Allowed'))
            some = quantify([(d, 'D'), other], arity(allowed(d), over('K', k, arity(spared(d, k), 'T')), 'T'))
            data = [allowed(d), live(i, k), spared(d, k)]
            restore = quantify([(i, 'X'), *dk, (j, 'K')], arity(*data, live(act(i, d), j)))
            close = quantify([(i, 'X'), *dkt], arity(*data, can(act(i, d), t), can(i, cons(d, t))))
            grow = quantify([(d, 'D'), (t, 'W')], arity(allowed(d), pred(t), pred(cons(d, t))))
            return telescope([
                *bind(universe, 'XDKW'), *words, transition, ('Live', arity('X', 'K', universe)),
                ('Spared', arity('D', 'K', universe)), ('Allowed', arity('D', universe)), language,
                ('someSite', some), ('restore', restore), empty, ('close', close), (x, 'X'),
                ('start', over('K', k, live(x, k))), (w, 'W'), ('word', fold('W', pred(e), grow, pred(w)))],
                can(x, w))

        if name == 'record':
            nxt = op('next')
            di = [(d, 'D'), (i, 'S')]
            prior = quantify(di, arity(present(nxt(d, i)), present(i)))
            previous = quantify(di, arity(candidate(nxt(d, i)), candidate(i)))
            sign = over('S', i, arity(present(i), deny(candidate(i)), eq(mark(i), v, 'V')))
            move = quantify(di, arity(pred(i), pred(nxt(d, i))))
            use = arity(deny(candidate(y)), arity(present(y), eq(mark(y), mark(o), 'V')), 'C')
            return telescope([
                *bind(universe, 'SDV'), void, ('next', arity('D', 'S', 'S')), *bind(arity('S', universe), 'PQ'),
                ('mark', arity('S', 'V')), (v, 'V'), ('prior', prior), ('previous', previous), ('sign', sign),
                (o, 'S'), ('lost', deny(candidate(o))), (y, 'S'),
                ('path', fold('S', pred(o), move, pred(y))), result, ('use', use)], 'C')
        raise ValueError(name)

    def own_goal(name):
        """Production ports, inclusion of deadline sets and local action choice."""
        b, d, i, j, n, o, r, t, u, v, w, x, y, z = 'bdijnortuvwxyz'
        step, succ, ready, win, port, pred = map(op, ('f', 's', 'A', 'W', 'P', 'M'))
        controller, run = map(op, ('c', 'run'))

        def bind(ty, names):
            return [(key, ty) for key in names]

        def over(ty, names, body):
            return quantify(bind(ty, names), body)

        def eq(lhs, rhs, ty='X'):
            return 'id', ty, lhs, rhs

        def deny(prop):
            return arity(prop, 'Void')

        def fold(domain, initial, advance, last):
            return quantify([('M', arity(*domain, universe))], arity(initial, advance, last))

        result = ('C', universe)
        void = ('Void', universe)
        absurd = ('absurd', quantify([result], arity('Void', 'C')))
        pulse = ('f', arity('X', 'X'))
        relation = arity('X', 'X', universe)
        source = ('P', arity('X', universe))
        pay = ('paid', port(x))
        check = ('check', over('X', i, arity(port(i), eq(i, x))))
        make, reach = map(op, ('Make', 'R'))
        if name == 'cycle':
            fee = 'fee'
            accept = over('X', i, make(i, i, fee))
            inspect = quantify([*xs('ij'), (r, 'Q')], arity(make(i, j, r), eq(j, i)))
            cancel = over('X', 'ij', arity(reach(i), reach(j), eq(step(i), step(j)), eq(i, j)))
            cycle = fold('X', pred(step(x)), over('X', i, arity(pred(i), pred(step(i)))), pred(x))
            unique = quantify([(u, 'X'), (r, 'Q')], arity(reach(u), make(x, step(u), r), eq(u, v)))
            use = over('X', v, arity(reach(v), eq(step(v), x), make(x, step(v), fee), unique, 'C'))
            return telescope([
                *bind(universe, 'XQ'), ('Make', arity('X', 'X', 'Q', universe)), (fee, 'Q'), pulse,
                ('R', arity('X', universe)), ('accept', accept), ('inspect', inspect),
                ('closed', over('X', i, arity(reach(i), reach(step(i))))), ('cancel', cancel),
                (x, 'X'), ('live', reach(x)), ('cycle', cycle), result, ('use', use)], 'C')

        if name == 'opposed':
            other = op('g')
            use = arity(port(step(z)), deny(port(step(step(z)))), deny(port(other(z))),
                        port(other(other(z))), deny(port(z)), port(x), 'C')
            return telescope([
                ('X', universe), void, source, pulse, ('g', arity('X', 'X')), *xs('xz'), pay, check,
                ('first', eq(step(z), x)), ('moves', deny(eq(step(x), x))), ('late', deny(eq(other(z), x))),
                ('second', eq(other(other(z)), x)), result, ('use', use)], 'C')

        types = bind(universe, 'XN')
        clock = ('s', arity('N', 'N'))
        condition = ('A', arity('X', universe))
        window = ('W', arity('X', 'N', universe))
        common = [*types, void, (z, 'N'), clock, pulse, condition, window]
        at = [(i, 'X'), (n, 'N')]
        now = ('now', quantify(at, arity(ready(i), win(i, n))))
        push = ('push', quantify(at, arity(win(step(i), n), win(i, succ(n)))))
        zero = ('zero', over('X', i, arity(win(i, z), ready(i))))
        split = ('split', quantify([*at, result], arity(win(i, succ(n)), arity(ready(i), 'C'),
                                                       arity(win(step(i), n), 'C'), 'C')))
        extend = ('extend', quantify(at, arity(win(i, n), win(i, succ(n)))))
        induction = over('N', n, arity(pred(n), pred(succ(n))))
        time = ('time', fold('N', pred(z), induction, pred(t)))
        start = [(x, 'X'), (t, 'N'), time, ('h', win(x, t))]
        if name == 'extend':
            return telescope([*types, (z, 'N'), clock, pulse, condition, window, now, push, zero, split,
                              *start], win(x, succ(t)))

        if name == 'include':
            cases = fold('N', pred(z), over('N', n, pred(succ(n))), pred(t))
            return telescope([
                *common, zero, split, extend, (x, 'X'), ('absent', deny(ready(x))), (t, 'N'),
                ('time', cases), absurd, ('h', win(x, t))], win(step(x), t))

        if name == 'gain':
            test = quantify([(i, 'X'), result], arity(arity(ready(i), 'C'), arity(deny(ready(i)), 'C'), 'C'))
            use = over('N', d, arity(win(step(x), d), deny(win(x, d)), 'C'))
            return telescope([
                *common, now, push, zero, split, ('test', test), (x, 'X'), ('unready', deny(ready(x))),
                (t, 'N'), time, ('h', win(x, t)), result, ('absurd', arity('Void', 'C')), ('use', use)], 'C')

        if name == 'reason':
            return telescope([
                *types, void, clock, pulse, condition, window, now, push, (x, 'X'), (d, 'N'),
                ('newWindow', win(step(x), d)), ('missing', deny(win(x, d))), result,
                ('use', arity(deny(ready(x)), win(x, succ(d)), 'C'))], 'C')

        if name == 'harm':
            use = arity(over('N', n, win(u, n)), deny(win(step(u), z)), 'C')
            return telescope([
                *types, void, (z, 'N'), pulse, source, window, (x, 'X'), check,
                ('now', quantify(at, arity(port(step(i)), win(i, n)))),
                ('zero', over('X', i, arity(win(i, z), port(step(i))))),
                (u, 'X'), ('moves', deny(eq(step(x), x))), ('ready', port(step(u))), result, ('use', use)], 'C')

        if name == 'reserve':
            def paid(phase):
                return port('slot', step(phase), 'stock')

            def constraints(place, amount, word):
                return [eq(place, 'blank', 'B'), eq(amount, 'fee', 'Q'), eq(word, x)]

            inspect = quantify([(b, 'B'), (i, 'X'), (r, 'Q'), ('T', universe)], arity(
                port(b, i, r), arity(*constraints(b, r, i), 'T'), 'T'))
            before = over('X', 'ij', arity(reach(step(i), j), reach(i, j)))
            case = quantify([*at, ('T', universe)], arity(win(i, succ(n)), arity(paid(i), 'T'),
                                                         arity(win(step(i), n), 'T'), 'T'))
            use = over('X', v, arity(reach(u, v), paid(v), *constraints('slot', 'stock', step(v)), 'C'))
            return telescope([
                *bind(universe, 'XNBQ'), (z, 'N'), clock, pulse, (x, 'X'), ('blank', 'B'), ('fee', 'Q'),
                ('P', arity('B', 'X', 'Q', universe)), window, ('R', relation), ('inspect', inspect),
                ('idle', over('X', i, reach(i, i))), ('before', before), ('slot', 'B'), ('stock', 'Q'),
                ('zero', over('X', i, arity(win(i, z), paid(i)))), ('split', case),
                (u, 'X'), (t, 'N'), time, ('h', win(u, t)), result, ('use', use)], 'C')

        if name == 'neutral':
            edge = op('E')
            choice = quantify([*xs('ij'), result], arity(
                edge(i, j), arity(eq(j, i), 'C'), arity(eq(j, step(i)), 'C'), 'C'))
            move = over('X', 'ij', arity(pred(i), edge(i, j), pred(j)))
            return telescope([
                *types, void, clock, pulse, window, ('E', relation), push, ('choices', choice),
                (x, 'X'), ('empty', over('N', n, deny(win(x, n)))), (y, 'X'),
                ('run', fold('X', pred(x), move, pred(y))), (t, 'N'), ('h', win(y, t))], 'Void')

        policy = [('c', arity('X', 'X')), ('run', arity('X', 'N', 'X'))]
        idle = ('idle', over('X', i, eq(run(i, z), i)))
        tick = ('tick', quantify(at, eq(run(i, succ(n)), run(controller(i), n))))
        if name == 'scan':
            rule = quantify([(i, 'X'), result], arity(
                arity(ready(i), eq(controller(i), i), 'C'), arity(deny(ready(i)), eq(controller(i), step(i)), 'C'), 'C'))
            return telescope([
                *common, now, zero, split, *policy, ('rule', rule), idle, tick, absurd, *start], ready(run(x, t)))

        if name == 'sound':
            legal = quantify([(i, 'X'), result], arity(
                arity(eq(controller(i), i), 'C'), arity(eq(controller(i), step(i)), 'C'), 'C'))
            return telescope([
                *types, (z, 'N'), clock, pulse, condition, window, ('now', over('X', i, arity(ready(i), win(i, z)))),
                push, extend, *policy, ('legal', legal), idle, tick, (x, 'X'), (t, 'N'), time,
                ('h', ready(run(x, t)))], win(x, t))

        if name == 'continue':
            sound = quantify(at, arity(ready(run(i, n)), win(i, n)))
            meets = over('N', n, arity(win(x, n), ready(run(x, n))))
            return telescope([
                *types, clock, *policy, condition, window, tick, ('sound', sound), (x, 'X'), ('meets', meets),
                (d, 'N'), ('h', win(x, succ(d)))], win(controller(x), d))

        legal = ('legal', quantify([result], arity(arity(eq(y, x), 'C'), arity(eq(y, step(x)), 'C'), 'C')))
        timely = over('N', n, arity(win(x, succ(n)), win(y, n)))
        if name == 'force':
            return telescope([
                *types, void, clock, pulse, window, push, *xs('xy'), (d, 'N'), ('gain', win(step(x), d)),
                ('miss', deny(win(x, d))), legal, ('onAdvance', timely),
                ('absurd', arity('Void', eq(y, step(x))))], eq(y, step(x)))

        if name == 'retreat':
            use = arity(ready(x), deny(ready(step(x))), eq(y, x), 'C')
            return telescope([
                *types, void, clock, pulse, condition, window, now, split, extend, *xs('xy'), (d, 'N'),
                ('keep', win(x, d)), ('loss', deny(win(step(x), d))), legal, ('onTime', timely),
                result, ('absurd', arity('Void', 'C')), ('use', use)], 'C')

        if name == 'delay':
            lag = op('lag')
            commute = over('X', i, eq(lag(step(i)), step(lag(i))))
            orbit = fold('X', pred(x), over('X', i, arity(pred(i), pred(step(i)))), pred(u))
            fix = eq(lag(x), x)
            use = arity(arity(port(lag(x)), eq(lag(u), u)), arity(fix, port(u), port(lag(u))),
                        arity(fix, port(lag(u)), port(u)), arity(arity(port(x), port(lag(x))), fix), 'C')
            return telescope([
                ('X', universe), pulse, ('lag', arity('X', 'X')), source, (x, 'X'), pay, check,
                ('commute', commute), (u, 'X'), ('orbit', orbit), result, ('use', use)], 'C')

        if name == 'channel':
            total, hear, send, valid = map(op, ('m', 'hear', 'send', 'B'))

            def received(phase, signal):
                return hear(phase, total(send(phase), signal))

            local = over('X', i, eq(hear(i, send(i)), step(i)))
            quiet = quantify([(i, 'X'), (b, 'Q')], arity(valid(b), eq(received(i, b), hear(i, send(i)))))
            move = quantify([*xs('ij'), (b, 'Q')], arity(pred(i, j), valid(b), pred(received(i, b), step(j))))
            actual = port(received(u, w))
            match = eq(step(v), x)
            use = arity(eq(u, v), arity(actual, match), arity(match, actual), 'C')
            return telescope([
                *bind(universe, 'XQ'), ('m', arity('Q', 'Q', 'Q')), ('hear', arity('X', 'Q', 'X')),
                ('send', arity('X', 'Q')), pulse, ('B', arity('Q', universe)), ('local', local),
                ('quiet', quiet), source, (x, 'X'), pay, check, *xs('ouv'), ('path', fold('XX', pred(o, o), move, pred(u, v))),
                (w, 'Q'), ('peer', valid(w)), result, ('use', use)], 'C')
        raise ValueError(name)

    def individuation(name):
        """One-seed terms, independent local dynamics and shared pulses."""
        a, b, c, e, i, j, k, l, n, o, p, q, r, s, t, u, v, w, x, y, z = 'abceijklnopqrstuvwxyz'
        m, act, comb, gen, rel, read, pred = map(op, ('m', 'f', 'p', 'G', 'D', 'read', 'M'))

        def bind(ty, names):
            return [(key, ty) for key in names]

        def over(ty, names, body):
            return quantify(bind(ty, names), body)

        def eq(lhs, rhs, ty='X'):
            return 'id', ty, lhs, rhs

        def deny(ty):
            return arity(ty, 'Void')

        def fold(domain, initial, *cases):
            return quantify([('M', arity(*domain, universe))], arity(initial, *cases))

        def size(lhs, rhs):
            return eq(lhs, rhs, 'N')

        def same(lhs, rhs):
            return eq(read(lhs), read(rhs), 'Y')

        result = ('C', universe)
        void = ('Void', universe)
        counts = ('m', arity('N', 'N', 'N'))
        action = ('f', arity('X', 'X', 'X'))
        canonical = ('p', arity('N', 'X'))
        tree = ('G', arity('N', 'X', universe))
        sensor = ('read', arity('X', 'Y'))
        relation = arity('X', 'X', universe)
        mass = ('mass', over('N', 'ijk', size(m(m(i, j), k), m(i, m(j, k)))))
        join = ('join', quantify([*bind('N', 'ij'), *xs('uv')], arity(
            gen(i, u), gen(j, v), gen(m(i, j), act(u, v)))))
        grow = quantify([*bind('N', 'jk'), *xs('vw')], arity(
            gen(j, v), gen(k, w), pred(j, v), pred(k, w), pred(m(j, k), act(v, w))))
        induction = ('tree', quantify([(i, 'N'), (u, 'X'), ('M', arity('N', 'X', universe))],
                                       arity(gen(i, u), pred(o, e), grow, pred(i, u))))

        if name == 'normal':
            trans = over('X', 'uvw', arity(rel(u, v), rel(v, w), rel(u, w)))
            under = over('X', 'uv', arity(rel(u, v), rel(act(u, e), act(v, e))))
            rotate = quantify([*bind('N', 'ijk'), *xs('uvw')], arity(
                gen(i, u), gen(j, v), gen(k, w), rel(act(u, act(v, w)), act(act(u, v), w))))
            return telescope([
                *bind(universe, 'NX'), (o, 'N'), (e, 'X'), counts, action, canonical, tree, ('D', relation), mass,
                ('base', eq(comb(o), e)), ('next', over('N', i, eq(comb(m(i, o)), act(comb(i), e)))),
                join, induction, ('idle', rel(e, e)), ('trans', trans), ('under', under), ('rotate', rotate),
                (n, 'N'), (x, 'X'), ('built', gen(n, x))], rel(x, comb(n)))

        if name == 'equal':
            turn = op('R')
            normal = quantify([(i, 'N'), (u, 'X')], arity(gen(i, u), rel(u, comb(i))))
            move = over('X', 'ab', arity(pred(a), turn(i, a, b), pred(b)))
            walk = quantify([(i, 'N'), *xs('uv'), ('M', arity('X', universe))],
                            arity(gen(i, u), rel(u, v), pred(u), move, pred(v)))
            return telescope([
                *bind(universe, 'NXY'), tree, canonical, sensor, ('D', relation),
                ('R', arity('N', 'X', 'X', universe)), ('normal', normal), ('walk', walk), (n, 'N'),
                *xs('xy'), ('left', gen(n, x)), ('right', gen(n, y)),
                ('quiet', over('X', 'ab', arity(turn(n, a, b), same(a, b))))], same(x, y))

        if name == 'turn':
            left, right = act(act(r, s), t), act(r, act(s, t))
            args = [*bind('N', 'ij'), *xs('uvw')]
            context = [pred(i, u, v), gen(j, w)]
            wrap_l = quantify(args, arity(*context, pred(m(i, j), act(u, w), act(v, w))))
            wrap_r = quantify(args, arity(*context, pred(m(j, i), act(w, u), act(w, v))))
            frame = fold('NXX', pred(m(m(a, b), c), left, right), wrap_l, wrap_r, pred(n, x, y))
            return telescope([
                *bind(universe, 'NXY'), void, counts, action, tree, sensor, mass, join,
                *bind('N', 'abc'), *xs('rst'), ('one', gen(a, r)), ('two', gen(b, s)), ('three', gen(c, t)),
                (n, 'N'), *xs('xy'), ('frame', frame), ('apart', deny(same(x, y))), result,
                ('use', arity(gen(n, x), gen(n, y), deny(eq(left, right)), 'C'))], 'C')

        if name == 'first':
            turn, quiet = op('R'), op('Q')
            extend = over('X', 'ij', arity(quiet(i), turn(i, j), same(i, j), quiet(j)))
            decide = quantify([*xs('ij'), ('T', universe)], arity(
                turn(i, j), arity(same(i, j), 'T'), arity(deny(same(i, j)), 'T'), 'T'))
            step = over('X', 'ij', arity(pred(i), turn(i, j), pred(j)))
            use = over('X', 'ij', arity(quiet(i), turn(i, j), same(x, i), deny(same(i, j)), 'C'))
            return telescope([
                *bind(universe, 'XY'), void, sensor, ('R', relation), ('Q', arity('X', universe)),
                ('extend', extend), ('decide', decide), *xs('xy'), ('start', quiet(x)), ('apart', deny(same(x, y))),
                ('path', fold('X', pred(x), step, pred(y))), result, ('absurd', arity('Void', 'C')), ('use', use)], 'C')

        if name == 'three':
            pair = m(o, o)
            triple = m(pair, o)
            args = [*bind('N', 'ij'), result]
            one = over('N', 'ij', deny(size(m(i, j), o)))
            two = quantify(args, arity(size(m(i, j), pair), arity(size(i, o), size(j, o), 'C'), 'C'))
            three = quantify(args, arity(size(m(i, j), triple), arity(size(i, pair), size(j, o), 'C'),
                                         arity(size(i, o), size(j, pair), 'C'), 'C'))
            left, right = act(act(e, e), e), act(e, act(e, e))
            return telescope([
                *bind(universe, 'NXY'), void, (o, 'N'), (e, 'X'), counts, action, sensor, tree,
                ('one', one), ('two', two), ('three', three), ('absurd', quantify([result], arity('Void', 'C'))),
                induction, ('same', same(left, right)), (x, 'X'), ('built', gen(triple, x))], same(x, left))

        lhs, rhs = map(op, ('l', 'r'))
        view = arity('S', 'X')
        channel = arity('A', 'S', 'S')
        ai = [(a, 'A'), (i, 'S')]
        if name == 'symmetry':
            swap, flip, step = map(op, ('swap', 'flip', 'step'))
            law = quantify(ai, eq(swap(step(a, i)), step(flip(a), swap(i)), 'S'))
            move = quantify(ai, arity(pred(i), eq(flip(a), a, 'A'), pred(step(a, i))))
            return telescope([
                *bind(universe, 'SAX'), ('swap', arity('S', 'S')), ('flip', arity('A', 'A')), ('step', channel),
                *bind(view, 'lr'), ('law', law), ('sites', over('S', i, eq(lhs(swap(i)), rhs(i)))),
                (o, 'S'), ('fixed', eq(swap(o), o, 'S')), (s, 'S'), ('run', fold('S', pred(o), move, pred(s)))],
                eq(lhs(s), rhs(s)))

        if name == 'commute':
            left, right = map(op, ('L', 'R'))

            def own(func, projection):
                return quantify([*ai, (j, 'S')], arity(eq(projection(i), projection(j)),
                    eq(projection(func(a, i)), projection(func(a, j)))))

            ext = over('S', 'ij', arity(eq(lhs(i), lhs(j)), eq(rhs(i), rhs(j)), eq(i, j, 'S')))
            return telescope([
                *bind(universe, 'SAX'), *bind(view, 'lr'), *bind(channel, 'LR'),
                ('frameL', quantify(ai, eq(rhs(left(a, i)), rhs(i)))),
                ('frameR', quantify(ai, eq(lhs(right(a, i)), lhs(i)))),
                ('ownL', own(left, lhs)), ('ownR', own(right, rhs)), ('ext', ext),
                *bind('A', 'uv'), (s, 'S')], eq(left(u, right(v, s)), right(v, left(u, s)), 'S'))

        if name == 'orbit':
            local, peer = map(op, ('own', 'peer'))
            commute = quantify([*bind('A', 'ab'), (i, 'S')], eq(local(a, peer(b, i)), peer(b, local(a, i)), 'S'))
            keep = quantify([*ai, (j, 'S')], arity(pred(i, j), pred(local(a, i), local(a, j))))
            skip = quantify([*ai, (j, 'S')], arity(pred(i, j), pred(peer(a, i), j)))
            return telescope([
                *bind(universe, 'SAX'), (l, view), *bind(channel, ['own', 'peer']),
                ('frame', quantify(ai, eq(lhs(peer(a, i)), lhs(i)))), ('commute', commute),
                *bind('S', 'oxy'), ('run', fold('SS', pred(o, o), keep, skip, pred(x, y))), (u, 'A')],
                eq(lhs(local(u, x)), lhs(local(u, y))))

        hear = op('hear')
        total = ('m', arity('Q', 'Q', 'Q'))
        receiver = ('hear', arity('X', 'Q', 'X'))
        if name == 'packet':
            chain = quantify([(i, 'X'), *bind('Q', 'ab')], eq(hear(i, m(a, b)), hear(hear(i, a), b)))
            ia = [(i, 'X'), (a, 'Q')]
            slide = quantify(ia, eq(hear(hear(i, a), w), hear(hear(i, w), a)))
            move = quantify(ia, arity(pred(i), pred(hear(i, a))))
            pulse = over('Q', a, arity(pred(a), pred(m(a, w))))
            return telescope([
                *bind(universe, 'XQ'), total, receiver, (o, 'X'), *bind('Q', 'zw'), ('quiet', eq(hear(o, w), o)),
                ('empty', over('X', i, eq(hear(i, z), i))), ('chain', chain), ('slide', slide),
                (x, 'X'), ('path', fold('X', pred(o), move, pred(x))), *bind('Q', 'pq'),
                ('peer', fold('Q', pred(z), pulse, pred(q)))], eq(hear(x, m(p, q)), hear(x, p)))

        if name == 'tune':
            rest = op('rest')
            comm = over('N', 'ij', size(m(i, j), m(j, i)))
            cancel = over('N', 'ijk', arity(size(m(i, j), m(i, k)), size(j, k)))
            balance = over('N', 'ij', size(m(i, rest(m(i, j), i)), m(i, j)))
            use = arity(size(rest(m(a, b), a), b), size(rest(m(a, b), b), a),
                        eq(hear(a, x, rest(m(a, b), b)), x), eq(hear(b, y, rest(m(a, b), a)), y), 'C')
            return telescope([
                *bind(universe, 'NX'), counts, ('rest', arity('N', 'N', 'N')), ('hear', arity('N', 'X', 'N', 'X')),
                ('comm', comm), ('cancel', cancel), ('balance', balance), *bind('N', 'ab'), *xs('xy'),
                ('cycleL', eq(hear(a, x, a), x)), ('cycleR', eq(hear(b, y, b), y)), result, ('use', use)], 'C')

        if name == 'feedback':
            send, valid = map(op, ('send', 'B'))
            quiet = quantify([(i, 'X'), *bind('Q', 'ab')], arity(valid(b), eq(hear(i, m(a, b)), hear(i, a))))
            move = quantify([*xs('ij'), (a, 'A'), *bind('Q', 'uv')], arity(pred(i, j), valid(u), valid(v),
                pred(hear(i, m(send(p, a, i), u)), hear(j, m(send(q, a, j), v)))))
            return telescope([
                *bind(universe, 'XAQP'), total, receiver, ('send', arity('P', 'A', 'X', 'Q')),
                ('B', arity('Q', universe)), ('quiet', quiet), *bind('P', 'pq'), ('copy', eq(q, p, 'P')),
                *xs('oxy'), ('run', fold('XX', pred(o, o), move, pred(x, y)))], eq(x, y))

        if name == 'memory':
            full, save = map(op, ('full', 'save'))
            old, young = save(full(e), p), save('blank', q)
            first, second = act(act(e, e), e), act(e, act(e, e))
            apart = arity(deny(same(first, second)), deny(same(x, y)))
            use = arity(eq(p, q), eq(x, first), eq(y, second), apart, 'C')
            return telescope([
                *bind(universe, 'XHY'), void, action, sensor, ('blank', 'H'), ('full', arity('X', 'H')),
                ('save', arity('H', 'X', 'X')), ('fresh', over('X', i, eq(save('blank', i), i))),
                ('older', over('X', 'ij', eq(save(full(i), j), act(i, j)))), *xs('epq'),
                ('keep', eq(p, e)), ('copy', eq(q, e)), *xs('xy'), ('left', eq(x, act(old, young))),
                ('right', eq(y, act(young, old))), result, ('use', use)], 'C')

        if name == 'repair':
            step, correct = map(op, ('step', 'correct'))
            test = quantify([(i, 'X'), result], arity(
                arity(eq(i, y), 'C'), arity(eq(correct(i), step(i)), 'C'), 'C'))
            move = over('X', 'ij', arity(pred(i, j), pred(step(i), correct(j))))
            tail = over('X', i, arity(pred(i), pred(correct(i))))
            return telescope([
                ('X', universe), *bind(arity('X', 'X'), ['step', 'correct']), (y, 'X'),
                ('rest', eq(correct(y), y)), ('test', test), *xs('oxt'),
                ('trial', fold('XX', pred(o, o), move, pred(y, x))),
                ('later', fold('X', pred(x), tail, pred(t)))], eq(t, y))

        if name == 'distinct':
            first, second = act(act(e, e), e), act(e, act(e, e))
            grow = quantify([*bind('S', 'ij'), (t, 'Q')], arity(pred(i, j),
                pred(hear(p, a, i, t), hear(q, b, j, t))))
            return telescope([
                *bind(universe, 'XSQ'), void, action, ('hear', arity('X', 'X', 'S', 'Q', 'S')),
                *xs('epqab'), ('same', eq(p, q)), ('left', eq(a, first)), ('right', eq(b, second)),
                *bind('S', 'oxy'), ('run', fold('SS', pred(o, o), grow, pred(x, y))),
                ('split', deny(eq(x, y, 'S'))), result, ('use', arity(deny(eq(a, b)), deny(eq(first, second)), 'C'))], 'C')

        if name == 'stop':
            earlier, policy = map(op, ('L', 'act'))
            trans = over('N', 'ijk', arity(earlier(i, j), earlier(j, k), earlier(i, k)))
            go = over('X', v, arity(deny(eq(v, y)), eq(policy(v), 'pulse', 'A')))
            first = over('N', i, arity(earlier(i, t), deny(eq(lhs(i), y))))
            late = over('N', i, arity(earlier(i, u), deny(eq(rhs(i), y))))
            before = over('N', i, arity(earlier(i, t), eq(policy(lhs(i)), policy(rhs(i)), 'A')))
            differ = deny(eq(policy(lhs(t)), policy(rhs(t)), 'A'))
            return telescope([
                *bind(universe, 'NXA'), void, ('L', arity('N', 'N', universe)), *bind(arity('N', 'X'), 'lr'),
                ('act', arity('X', 'A')), (y, 'X'), *bind('A', ['halt', 'pulse']), ('trans', trans),
                ('rest', eq(policy(y), 'halt', 'A')), ('go', go), ('apart', deny(eq('halt', 'pulse', 'A'))),
                *bind('N', 'tu'), ('early', earlier(t, u)), ('hit', eq(lhs(t), y)), ('first', first),
                ('late', late), result, ('use', arity(before, differ, 'C'))], 'C')
        raise ValueError(name)

    def autonomy(name):
        """Mixed effects, observable phases, paid copies and inherited counts."""
        a, b, c, d, e, g, h, i, j, k, l, p, s, t, u, v, w, x, y, z = 'abcdeghijklpstuvwxyz'
        cat, can, gen, left, right, pred = map(op, ('cat', 'Can', 'G', 'L', 'R', 'M'))
        m, n, pos = map(op, ('m', 'n', 'P'))

        def bind(ty, names):
            return [(key, ty) for key in names]

        def over(ty, names, body):
            return quantify(bind(ty, names), body)

        def eq(lhs, rhs, ty='Q'):
            return 'id', ty, lhs, rhs

        def fold(domain, initial, growth, final):
            return quantify([('M', arity(*domain, universe))], arity(initial, growth, final))

        result = ('C', universe)
        concat = ('cat', arity('W', 'W', 'W'))
        relation = arity('W', 'W', universe)
        addition = ('m', arity('Q', 'Q', 'Q'))
        product = ('n', arity('Q', 'Q', 'Q'))

        if name == 'future':
            read = op('read')
            assoc = over('W', 'abc', eq(cat(cat(a, b), c), cat(a, cat(b, c)), 'W'))

            def effect(src, dst, prefix, suffix, test):
                observe = lambda word: read(cat(cat(prefix, word), suffix), test)
                return eq(observe(src), observe(dst), 'Y')

            def same(src, dst):
                return quantify([*bind('W', 'hs'), (j, 'I')], effect(src, dst, h, s, j))

            return telescope([
                *bind(universe, 'WIY'), concat, ('read', arity('W', 'I', 'Y')), ('assoc', assoc),
                *bind('W', 'xyuv'), ('one', same(x, u)), ('two', same(y, v)), *bind('W', 'pt'), (i, 'I')],
                effect(cat(x, y), cat(u, v), p, t, i))

        if name == 'closed':
            join = over('W', 'ab', arity(gen(a), gen(b), gen(cat(a, b))))

            def compose(side):
                return over('W', 'abij', arity(side(a, i), side(b, j), side(cat(a, b), cat(i, j))))

            match = [gen(a), left(a, i), right(a, j)]
            pack = over('W', 'aij', arity(*match, can(i, j)))
            witness = quantify([*bind('W', 'ij'), result], arity(
                can(i, j), over('W', a, arity(*match, 'C')), 'C'))
            return telescope([
                ('W', universe), concat, ('G', arity('W', universe)), *bind(relation, ['L', 'R', 'Can']),
                ('join', join), ('left', compose(left)), ('right', compose(right)), ('pack', pack),
                ('witness', witness), *bind('W', 'xyuv'), ('first', can(x, y)), ('second', can(u, v))],
                can(cat(x, u), cat(y, v)))

        if name == 'assemble':
            letter = op('letter')
            combine = over('W', 'ijab', arity(can(i, j), can(a, b), can(cat(i, a), cat(j, b))))
            grow = quantify([(t, 'W'), (a, 'A')], arity(pred(t), pred(cat(t, letter(a)))))
            return telescope([
                *bind(universe, 'WA'), concat, (e, 'W'), ('letter', arity('A', 'W')), ('Can', relation),
                ('nil', over('W', i, eq(cat(e, i), i, 'W'))), ('endWord', over('W', i, eq(cat(i, e), i, 'W'))),
                ('combine', combine), ('idle', can(e, e)), ('left', over('A', a, can(letter(a), e))),
                ('right', over('A', a, can(e, letter(a)))), *bind('W', 'xy'),
                ('first', fold('W', pred(e), grow, pred(x))), ('second', fold('W', pred(e), grow, pred(y)))],
                can(x, y))

        if name == 'extract':
            def match(word, fst, snd):
                lhs, rhs = op('l'), op('r')
                return [over('H', h, eq(lhs(h, word), lhs(h, fst), 'X')),
                        over('H', h, eq(rhs(h, word), rhs(h, snd), 'Y'))]

            pair = quantify([*bind('W', 'ij'), result], arity(
                over('W', w, arity(gen(w), *match(w, i, j), 'C')), 'C'))
            use = over('W', 'ab', arity(gen(a), gen(b), *match(a, x, e), *match(b, e, y), 'C'))
            return telescope([
                *bind(universe, 'WHXY'), (e, 'W'), ('l', arity('H', 'W', 'X')), ('r', arity('H', 'W', 'Y')),
                ('G', arity('W', universe)), ('pair', pair), *bind('W', 'xy'), result, ('use', use)], 'C')

        phase, advance = map(op, ('p', 'f'))
        if name == 'phase':
            add, lhs, rhs, proj = map(op, ('add', 'l', 'r', 'g'))
            law = over('N', 'ij', eq(phase(add(i, j)), m(phase(i), phase(j))))
            return telescope([
                *bind(universe, 'NXYQ'), (z, 'N'), ('add', arity('N', 'N', 'N')), addition,
                ('l', arity('N', 'X')), ('r', arity('N', 'Y')), ('p', arity('N', 'Q')),
                ('f', arity('X', 'Q')), ('g', arity('Y', 'Q')),
                ('left', over('N', i, eq(phase(i), advance(lhs(i))))),
                ('right', over('N', i, eq(phase(i), proj(rhs(i))))), ('sum', law),
                ('unit', over('Q', u, eq(m(phase(z), u), u))), *bind('N', 'kt'),
                ('early', eq(lhs(add(t, k)), lhs(z), 'X')), ('late', eq(rhs(t), rhs(z), 'Y'))],
                eq(phase(k), phase(z)))

        if name == 'adjacent':
            succ = op('s')
            tick = over('N', i, eq(phase(succ(i)), advance(phase(i))))
            grow = over('N', i, arity(pred(i), pred(succ(i))))
            return telescope([
                *bind(universe, 'NQ'), (z, 'N'), ('s', arity('N', 'N')), ('p', arity('N', 'Q')),
                ('f', arity('Q', 'Q')), ('tick', tick), (k, 'N'), ('first', eq(phase(k), phase(z))),
                ('second', eq(phase(succ(k)), phase(z))), (t, 'N'),
                ('time', fold('N', pred(z), grow, pred(t)))], eq(phase(t), phase(z)))

        if name == 'cycles':
            first, second, shared, gain, loss = map(op, ('a', 'b', 'c', 'gain', 'loss'))
            medial = over('Q', 'ijuv', eq(m(m(i, j), m(u, v)), m(m(i, u), m(j, v))))
            swap = over('Q', 'iju', eq(m(m(i, j), u), m(m(i, u), j)))
            grow = quantify([*bind('Q', 'ijuv'), (t, 'T')], arity(pred(i, j, u, v),
                pred(m(i, first(t)), m(j, second(t)), m(u, gain(t)), m(v, loss(t)))))
            return telescope([
                *bind(universe, 'QT'), (z, 'Q'), addition, ('medial', medial), ('swap', swap),
                *bind(arity('T', 'Q'), ['a', 'b', 'c', 'gain', 'loss']),
                ('first', over('T', t, eq(first(t), m(shared(t), gain(t))))),
                ('second', over('T', t, eq(second(t), m(shared(t), loss(t))))), *bind('Q', 'xygl'),
                ('path', fold('QQQQ', pred(z, z, z, z), grow, pred(x, y, g, l)))], eq(m(x, l), m(y, g)))

        if name == 'margin':
            comm = over('Q', 'ij', eq(m(i, j), m(j, i)))
            assoc = over('Q', 'iju', eq(m(m(i, j), u), m(i, m(j, u))))
            cancel = over('Q', 'iju', arity(eq(m(i, u), m(j, u)), eq(i, j)))
            use = arity(eq(x, m(y, d)), arity(eq(x, y), 'Void'), 'C')
            return telescope([
                ('Q', universe), ('Void', universe), (z, 'Q'), addition, ('comm', comm), ('assoc', assoc),
                ('unit', over('Q', i, eq(m(i, z), i))), ('cancel', cancel), *bind('Q', 'xygld'),
                ('paid', eq(m(x, l), m(y, g))), ('surplus', eq(g, m(l, d))),
                ('positive', arity(eq(d, z), 'Void')), result, ('use', use)], 'C')

        if name == 'inherit':
            lhs = over('Q', 'ijk', eq(n(m(i, j), k), m(n(i, k), n(j, k))))
            rhs = over('Q', 'ijk', eq(n(i, m(j, k)), m(n(i, j), n(i, k))))
            assoc = over('Q', 'ijk', eq(m(m(i, j), k), m(i, m(j, k))))
            positive = over('Q', 'ij', arity(pos(i), pos(j), pos(n(i, j))))
            extra = over('Q', 'ij', arity(pos(j), pos(m(i, j))))
            grow = over('Q', 'ijku', arity(pred(i, j), pos(m(k, u)), pred(n(i, m(k, u)), n(j, k))))
            use = over('Q', d, arity(eq(x, m(y, d)), pos(d), 'C'))
            return telescope([
                ('Q', universe), addition, product, ('P', arity('Q', universe)), ('left', lhs),
                ('right', rhs), ('assoc', assoc), ('product', positive), ('extra', extra), *bind('Q', 'abg'),
                ('start', eq(a, m(b, g))), ('strict', pos(g)), *bind('Q', 'xy'),
                ('path', fold('QQ', pred(a, b), grow, pred(x, y))), result, ('use', use)], 'C')

        if name == 'extinct':
            grow = over('Q', 'ijku', arity(pred(i, j), pred(n(i, k), n(j, u))))
            path = fold('QQ', pred(n(a, z), n(b, z)), grow, pred(x, y))
            return telescope([
                ('Q', universe), (z, 'Q'), product, ('barren', over('Q', i, eq(n(i, z), z))),
                ('absent', over('Q', i, eq(n(z, i), z))), *bind('Q', 'abxy'), ('path', path), result,
                ('use', arity(eq(x, z), eq(y, z), 'C'))], 'C')

        power, succ = map(op, ('pow', 's'))
        initial = ('base', eq(power(z), 'o'))

        def twice(key):
            return over('N', key, eq(power(succ(key)), m(power(key), power(key))))

        if name == 'cohort':
            put, miss, born, hits = map(op, ('put', 'Miss', 'Born', 'hits'))
            ai = [(a, 'A'), (i, 'X')]
            child = [*ai, (j, 'X')]
            inherit = quantify(child, arity(born(a, i, j), eq(j, i, 'X')))
            skip = quantify([(t, 'W'), *ai], arity(
                miss(a, i), eq(hits(put(t, a), i), hits(t, i), 'N')))
            hit = quantify([(t, 'W'), *child], arity(
                born(a, i, j), eq(hits(put(t, a), i), succ(hits(t, i)), 'N')))
            stay = quantify([(t, 'W'), *ai, (u, 'Q')], arity(
                pred(t, i, u), miss(a, i), pred(put(t, a), i, u)))
            grow = quantify([(t, 'W'), *child, (u, 'Q')], arity(
                pred(t, i, u), born(a, i, j), pred(put(t, a), j, m(u, u))))
            path = quantify([('M', arity('W', 'X', 'Q', universe))],
                            arity(pred(e, b, 'o'), stay, grow, pred(w, y, x)))
            use = arity(eq(y, b, 'X'), eq(x, power(hits(w, b))), 'C')
            return telescope([
                *bind(universe, 'WAXNQ'), (e, 'W'), ('put', arity('W', 'A', 'W')), (z, 'N'),
                (s, arity('N', 'N')), ('o', 'Q'), addition, ('pow', arity('N', 'Q')), initial,
                ('twice', twice(k)), ('Miss', arity('A', 'X', universe)), ('Born', arity('A', 'X', 'X', universe)),
                ('hits', arity('W', 'X', 'N')), ('inherit', inherit), ('empty', over('X', i, eq(hits(e, i), z, 'N'))),
                ('skip', skip), ('hit', hit), (b, 'X'), (w, 'W'), (y, 'X'), (x, 'Q'), ('path', path),
                result, ('use', use)], 'C')

        if name == 'ratio':
            add = op('add')
            tick = over('N', 'ij', eq(add(i, succ(j)), succ(add(i, j)), 'N'))
            split = over('Q', 'uv', eq(n(u, m(v, v)), m(n(u, v), n(u, v))))
            grow = over('N', i, arity(pred(i), pred(succ(i))))
            return telescope([
                *bind(universe, 'NQ'), (z, 'N'), (s, arity('N', 'N')), ('add', arity('N', 'N', 'N')),
                ('o', 'Q'), addition, product, ('pow', arity('N', 'Q')), ('zero', over('N', i, eq(add(i, z), i, 'N'))),
                ('tick', tick), initial, ('twice', twice(i)), ('unit', over('Q', u, eq(n(u, 'o'), u))),
                ('split', split), *bind('N', 'abd'), *bind('Q', 'xy'), ('left', eq(x, power(a))),
                ('right', eq(y, power(b))), ('lead', eq(a, add(b, d), 'N')),
                ('gap', fold('N', pred(z), grow, pred(d)))], eq(x, n(y, power(d))))
        raise ValueError(name)

    def receiver(name):
        """Sparse shared signals, autonomous projections and joint receiver claims."""
        a, b, c, d, e, h, i, j, k, o, p, q, r, s, t, u, v, w, x, y, z = 'abcdehijkopqrstuvwxyz'
        m, le, gen, cut, out, pred = map(op, ('m', 'L', 'G', 'Cut', 'Out', 'M'))

        def bind(ty, names):
            return [(key, ty) for key in names]

        def over(ty, names, body):
            return quantify(bind(ty, names), body)

        def eq(lhs, rhs, ty='Q'):
            return 'id', ty, lhs, rhs

        def deny(prop):
            return arity(prop, 'Void')

        def fold(domain, initial, growth, final):
            return quantify([('M', arity(*domain, universe))], arity(initial, growth, final))

        result = ('C', universe)
        void = ('Void', universe)
        addition = ('m', arity('Q', 'Q', 'Q'))
        order = ('L', arity('Q', 'Q', universe))
        cuts = ('Cut', arity('Q', 'Q', 'Q', universe))
        output = ('Out', arity('Q', 'Q', universe))
        trans = ('trans', over('Q', 'ijk', arity(le(i, j), le(j, k), le(i, k))))
        plus = ('plus', over('Q', 'ijk', arity(le(i, j), le(m(i, k), m(j, k)))))
        cancel = ('cancel', over('Q', 'ijk', arity(le(m(i, j), m(i, k)), le(j, k))))
        comm = ('comm', over('Q', 'ij', eq(m(i, j), m(j, i))))
        top = m(c, c)
        if name == 'bridge':
            cat = op('cat')
            add = over('Q', 'ijuv', arity(le(i, j), le(u, v), le(m(i, u), m(j, v))))
            residue = quantify([*bind('Q', 'ij'), result], arity(
                le(i, j), over('Q', r, arity(eq(m(r, i), j), 'C')), 'C'))
            join = quantify([*bind('W', 'wb'), *bind('Q', 'ij')], arity(
                gen(w, i), gen(b, j), gen(cat(w, b), m(i, j))))
            wi = [(w, 'W'), (i, 'Q')]
            realize = quantify([*wi, *bind('Q', 'rt')], arity(gen(w, i), eq(m(r, i), t), cut(t, r, i)))
            tie = quantify(wi, arity(gen(w, i), cut(m(i, i), i, i), out(i, m(i, i))))
            win = quantify([*wi, *bind('Q', 'ru')], arity(gen(w, i), cut(m(i, i), r, u), deny(le(u, r)), out(i, u)))
            use = over('Q', r, arity(eq(m(r, top), m(d, d)), deny(le(top, r)), cut(m(d, d), r, top),
                                     out(c, top), out(d, top), 'C'))
            return telescope([
                *bind(universe, 'QW'), void, addition, order, ('G', arity('W', 'Q', universe)),
                ('cat', arity('W', 'W', 'W')), cuts, output, trans, ('add', add), cancel,
                ('residue', residue), ('join', join), ('realize', realize), ('tie', tie), ('win', win),
                *bind('Q', 'cd'), *bind('W', 'pq'), ('small', gen(p, c)), ('large', gen(q, d)),
                ('order', le(c, d)), ('lower', le(d, top)), ('strict', deny(le(top, d))),
                ('refl', le(top, top)), result, ('use', use)], 'C')

        if name == 'limit':
            part = over('Q', 'ij', le(i, m(i, j)))
            rest = over('Q', r, arity(eq(m(u, r), m(i, i)), deny(le(u, r)), 'C'))
            record = quantify([*bind('Q', 'iu'), result], arity(out(i, u), rest, 'C'))
            return telescope([
                ('Q', universe), void, addition, order, output, trans, plus, cancel, ('part', part),
                ('record', record), *bind('Q', 'cdz'), ('left', out(c, z)), ('right', out(d, z)),
                ('apart', le(top, d))], 'Void')

        if name == 'boundary':
            anti = over('Q', 'ij', arity(le(i, j), le(j, i), eq(i, j)))
            floor = over('Q', u, arity(out(c, u), le(a, u)))
            bridge = arity(le(c, a), le(a, top), deny(le(top, a)), out(a, top))
            overlap = over('Q', u, arity(out(c, u), out(a, u), eq(x, y, 'K')))
            decide = quantify([result], arity(arity(le(top, a), 'C'), arity(deny(le(top, a)), 'C'), 'C'))
            return telescope([
                *bind(universe, 'QK'), void, addition, order, output, ('anti', anti),
                *bind('Q', 'ca'), *bind('K', 'xy'), ('weak', le(c, a)), ('intact', out(c, top)),
                ('floor', floor), ('bridge', bridge), ('overlap', overlap), ('apart', deny(eq(x, y, 'K'))),
                ('decide', decide), ('absurd', arity('Void', eq(a, top)))], eq(a, top))

        if name == 'portion':
            rest = over('Q', r, arity(eq(m(i, r), t), cut(t, r, i), 'C'))
            move = quantify([*bind('Q', 'it'), result], arity(gen(i), le(i, t), rest, 'C'))
            win = over('Q', r, arity(cut(top, r, u), deny(le(r, u)), out(c, r)))
            floor = over('Q', r, arity(out(c, r), le(a, r)))
            return telescope([
                ('Q', universe), void, addition, (z, 'Q'), order, ('G', arity('Q', universe)), cuts, output,
                comm, ('zero', over('Q', i, eq(m(i, z), i))), trans, plus, cancel,
                *bind('Q', 'cau'), ('boundary', eq(a, top)), ('positive', deny(le(u, z))),
                ('small', le(u, c)), ('strict', deny(le(c, u))), ('room', le(c, top)), ('enabled', gen(u)),
                ('moveOne', move), ('win', win), ('floor', floor)], 'Void')

        if name == 'local':
            own, other, cons, reply, key = map(op, ('own', 'other', 'cons', 'reply', 'key'))
            at = [(a, 'A'), (t, 'W')]
            extend = quantify(at, arity(gen(t), gen(cons(a, t))))
            first = quantify([*at, (i, 'X')], arity(
                gen(t), eq(reply(cons(a, t), i), reply(t, own(a, i)), 'Y')))
            quiet = quantify([(b, 'B'), (t, 'W'), (i, 'X')], arity(
                gen(t), eq(reply(t, other(b, i)), reply(t, i), 'Y')))
            same = over('W', t, arity(gen(t), eq(reply(t, i), reply(t, j), 'Y')))
            classify = over('X', 'ij', arity(same, eq(key(i), key(j), 'K')))
            keep = quantify([(a, 'A'), *xs('ij')], arity(pred(i, j), pred(own(a, i), own(a, j))))
            skip = quantify([(b, 'B'), *xs('ij')], arity(pred(i, j), pred(other(b, i), j)))
            path = quantify([('M', rel)], arity(pred(x, x), keep, skip, pred(p, q)))
            return telescope([
                *bind(universe, 'XABWYK'), ('own', arity('A', 'X', 'X')), ('other', arity('B', 'X', 'X')),
                ('cons', arity('A', 'W', 'W')), ('G', arity('W', universe)), ('reply', arity('W', 'X', 'Y')),
                ('key', arity('X', 'K')), ('extend', extend), ('first', first), ('quiet', quiet),
                ('classify', classify), *xs('xpq'), ('path', path)], eq(key(p), key(q), 'K'))

        stock, edge = map(op, ('stock', 'N'))
        meter = ('stock', arity('X', 'Q'))
        if name == 'joint':
            key, ask, pay, distinct = map(op, ('key', 'ask', 'Pay', 'Apart'))
            add, has, total = map(op, ('add', 'has', 'total'))
            ix = [(i, 'I'), (y, 'X')]
            pair = bind('I', 'ij')
            task = [(i, 'I'), (s, 'T')]
            live = quantify([*ix, result], arity(over('X', b, arity(pay(i, y, b), 'C')), 'C'))
            debit = quantify([*ix, (b, 'X')], arity(pay(i, y, b), le(m(ask(i, key(i, y)), stock(b)), stock(y))))
            spare = quantify([*pair, *xs('yb')], arity(
                pay(i, y, b), distinct(i, j), eq(key(j, y), key(j, b), 'K')))
            later = quantify([*pair, (s, 'T')], arity(has(j, s), has(j, add(i, s))))
            step = quantify([*task, (x, 'X')], eq(total(add(i, s), x), m(ask(i, key(i, x)), total(s, x))))
            fresh = over('I', j, arity(has(j, s), distinct(i, j)))
            grow = quantify(task, arity(pred(s), fresh, pred(add(i, s))))
            prefix = over('Q', 'uvr', arity(le(v, r), le(m(u, v), m(u, r))))
            return telescope([
                *bind(universe, 'XIKQT'), addition, (z, 'Q'), order, trans, ('prefix', prefix), meter,
                ('key', arity('I', 'X', 'K')), ('ask', arity('I', 'K', 'Q')), ('Pay', arity('I', 'X', 'X', universe)),
                ('Apart', arity('I', 'I', universe)), ('live', live), ('debit', debit), ('spare', spare),
                ('nil', 'T'), ('add', arity('I', 'T', 'T')), ('has', arity('I', 'T', universe)),
                ('total', arity('T', 'X', 'Q')), ('here', quantify(task, has(i, add(i, s)))), ('later', later),
                ('empty', over('X', x, eq(total('nil', x), z))), ('nonnegative', over('X', y, le(z, stock(y)))),
                ('sum', step), (h, 'T'), ('plan', fold('T', pred('nil'), grow, pred(h))), (o, 'X')],
                le(total(h, o), stock(o)))

        if name == 'funding':
            draw, give = map(op, ('draw', 'give'))
            aij = [(a, 'A'), *xs('ij')]
            assoc = over('Q', 'uvr', eq(m(m(u, v), r), m(u, m(v, r))))
            ledger = quantify(aij, arity(edge(a, i, j), le(m(stock(j), draw(a, i)), m(stock(i), give(a, i)))))
            grow = quantify([*aij, *bind('Q', 'uv')], arity(
                pred(i, u, v), edge(a, i, j), pred(j, m(u, draw(a, i)), m(v, give(a, i)))))
            return telescope([
                *bind(universe, 'XAQ'), addition, (z, 'Q'), order, trans, plus, ('assoc', assoc), comm,
                meter, *bind(arity('A', 'X', 'Q'), ['draw', 'give']), ('N', arity('A', 'X', 'X', universe)),
                ('ledger', ledger), (o, 'X'), ('base', le(m(stock(o), z), m(stock(o), z))),
                (x, 'X'), *bind('Q', 'pb'), ('path', fold('XQQ', pred(o, z, z), grow, pred(x, p, b))),
                ('need', 'Q'), ('ready', le('need', stock(x)))], le(m('need', p), m(stock(o), b)))

        if name == 'family':
            step, run, snoc, real, read, probe = map(op, ('step', 'run', 'snoc', 'R', 'read', 'probe'))
            ta = [(t, 'W'), (a, 'A')]
            iz = [(i, 'X'), (z, 'Q')]
            aiz = [(a, 'A'), *iz]
            last = quantify([*ta, (i, 'X')], eq(run(snoc(t, a), i), step(a, run(t, i)), 'X'))
            live = quantify([*aiz, result], arity(real(i, z), over('Q', u, arity(edge(a, z, u), 'C')), 'C'))
            carry = quantify([*aiz, (u, 'Q')], arity(real(i, z), edge(a, z, u), real(step(a, i), u)))
            ready = quantify([*iz, result], arity(real(i, z), over('Y', y, arity(probe(z, y), 'C')), 'C'))
            sound = quantify([*iz, (y, 'Y')], arity(real(i, z), probe(z, y), eq(read(i), y, 'Y')))
            grow = quantify(ta, arity(pred(t), pred(snoc(t, a))))
            joint = over('X', i, arity(real(i, b), real(run(w, i), z)))
            same = over('X', i, arity(real(i, b), eq(read(run(w, i)), y, 'Y')))
            use = quantify([(z, 'Q'), (y, 'Y')], arity(probe(z, y), joint, same, 'C'))
            return telescope([
                *bind(universe, 'XQAWY'), ('step', arity('A', 'X', 'X')), ('run', arity('W', 'X', 'X')),
                (e, 'W'), ('snoc', arity('W', 'A', 'W')), ('R', arity('X', 'Q', universe)),
                ('N', arity('A', 'Q', 'Q', universe)), ('read', arity('X', 'Y')), ('probe', arity('Q', 'Y', universe)),
                ('empty', over('X', i, eq(run(e, i), i, 'X'))), ('last', last), ('live', live),
                ('carry', carry), ('ready', ready), ('sound', sound), (b, 'Q'), (x, 'X'), ('occupied', real(x, b)),
                (w, 'W'), ('word', fold('W', pred(e), grow, pred(w))), result, ('use', use)], 'C')
        raise ValueError(name)

    def division(name):
        """Pooling decisions, fresh-input debits and the lower signal threshold."""
        a, b, c, d, f, g, i, j, k, p, r, s, t, u, v, x, y, z = 'abcdfgijkprstuvxyz'
        m, le, win, pred = map(op, ('m', 'L', 'W', 'M'))

        def amounts(names):
            return [(key, 'Q') for key in names]

        def over(names, body):
            return quantify(amounts(names), body)

        def eq(lhs, rhs):
            return 'id', 'Q', lhs, rhs

        def deny(prop):
            return arity(prop, 'Void')

        result = ('C', universe)
        void = ('Void', universe)
        add = ('m', arity('Q', 'Q', 'Q'))
        order = ('L', arity('Q', 'Q', universe))
        world = [('Q', universe), void, add, (z, 'Q')]
        absurd = ('absurd', quantify([result], arity('Void', 'C')))
        right = ('right', over(u, eq(m(u, z), u)))
        if name in ('forbid', 'winner'):
            relation = ('W', arity('Q', 'Q', universe))
            exclusive = ('exclusive', over('uv', arity(win(u, v), win(v, u), 'Void')))
            shares = [*amounts('xyd'), ('positive', deny(eq(d, z)))]
            if name == 'forbid':
                lone = over(u, arity(deny(eq(u, z)), win(u, z)))
                pool = over('ijuv', arity(win(i, j), win(u, v), win(m(i, u), m(j, v))))
                return telescope([
                    *world, relation, right, exclusive, ('lone', lone), ('pool', pool), *shares,
                    ('larger', eq(y, m(x, d))), ('win', win(x, y))], 'Void')
            cancel = over('iuv', arity(eq(m(i, u), m(i, v)), eq(u, v)))
            occupied = over('ij', arity(win(i, j), eq(i, z), 'Void'))
            solo = over('iju', arity(win(i, j), win(u, z), win(m(i, u), j)))
            total = quantify([*amounts('ij'), result], arity(
                deny(eq(i, j)), arity(win(i, j), 'C'), arity(win(j, i), 'C'), 'C'))
            return telescope([
                *world, relation, right, ('cancel', cancel), exclusive, ('occupied', occupied),
                ('unopposed', solo), ('total', total), *shares, ('larger', eq(x, m(y, d))), absurd], win(x, y))

        trans = ('trans', over('ijk', arity(le(i, j), le(j, k), le(i, k))))
        plus = ('plus', over('ijk', arity(le(i, j), le(m(i, k), m(j, k)))))
        prefix = ('prefix', over('ijk', arity(le(j, k), le(m(i, j), m(i, k)))))
        assoc = ('assoc', over('ijk', eq(m(m(i, j), k), m(i, m(j, k)))))
        cancel = ('cancel', over('ijk', arity(le(m(i, j), m(i, k)), le(j, k))))
        part = ('part', over('ij', le(i, m(i, j))))
        gap = le(m(s, g), t)
        balance = le(m(t, p), m(s, r))
        reserve = [(b, 'Q'), ('base', le(m(z, b), b))]

        def path(growth):
            return quantify([('M', arity('Q', 'Q', universe))], arity(pred(z, b), growth, pred(d, f)))

        if name == 'debit':
            return telescope([
                ('Q', universe), add, order, trans, plus, assoc, cancel, *amounts('stgrp'),
                ('gap', gap), ('balance', balance)], le(m(g, p), r))
        if name == 'series':
            grow = over('urstgp', arity(pred(u, r), gap, balance, pred(m(u, g), p)))
            return telescope([
                ('Q', universe), add, (z, 'Q'), order, trans, plus, prefix, assoc, cancel,
                *reserve, *amounts('df'), ('path', path(grow))], le(m(d, f), b))
        if name == 'exhaust':
            def copies(portion):
                tick = over(u, arity(pred(u), pred(m(u, portion))))
                return quantify([('M', arity('Q', universe))], arity(pred(z), tick, pred(d)))

            escape = over(d, arity(copies(v), deny(le(d, r)), 'C'))
            arch = quantify([*amounts('vr'), result], arity(deny(eq(v, z)), escape, 'C'))
            grow = over('urp', arity(pred(u, r), le(m(g, p), r), pred(m(u, g), p)))
            runs = quantify([(d, 'Q'), result], arity(copies(g), over(f, arity(path(grow), 'C')), 'C'))
            return telescope([
                *world, order, trans, prefix, assoc, part, ('arch', arch), *reserve,
                (g, 'Q'), ('positive', deny(eq(g, z))), ('runs', runs)], 'Void')

        def positive(value):
            return deny(le(value, z))

        live = ('alive', positive(c))
        base = ('base', le(m(c, c), m(c, c)))
        if name == 'below':
            compare = quantify([result], arity(arity(le(d, c), 'C'), arity(le(c, d), 'C'), 'C'))
            use = over(s, arity(deny(le(s, c)), le(s, m(c, c)), deny(le(a, s)), le(m(s, g), a), 'C'))
            return telescope([
                *world, order, right, trans, plus, prefix, cancel, *amounts('cdga'), live,
                ('part', positive(d)), ('positive', positive(g)), ('room', le(m(m(c, d), g), a)),
                base, ('compare', compare), result, ('use', use)], 'C')
        if name == 'successor':
            reaches = le(a, m(c, d))
            none = over(d, arity(positive(d), deny(reaches), 'Void'))
            decide = quantify([(d, 'Q'), result], arity(arity(reaches, 'C'), arity(deny(reaches), 'C'), 'C'))
            diff = quantify([(t, 'Q'), result], arity(
                deny(le(t, a)), over(d, arity(eq(t, m(a, d)), 'C')), 'C'))
            least = over(d, arity(positive(d), le(g, d)))
            rise = over(t, arity(deny(le(t, a)), le(m(a, g), t)))
            return telescope([
                *world, order, right, prefix, cancel, *amounts('cag'), live, ('above', deny(le(a, c))),
                ('cut', eq(a, m(c, g))), ('none', none), ('decide', decide), ('difference', diff),
                absurd, result, ('use', arity(positive(g), le(a, m(c, c)), least, rise, 'C'))], 'C')
        if name == 'floor':
            difference = over(d, arity(eq(i, m(j, d)), positive(d), deny(le(i, j)), 'C'))
            compare = quantify([*amounts('ij'), result], arity(arity(le(i, j), 'C'), difference, 'C'))
            outputs = over(t, arity(deny(le(t, a)), le(t, m(a, a)), gap))
            no_gap = over('sg', arity(deny(le(s, c)), le(s, m(c, c)), positive(g), outputs, 'Void'))
            return telescope([
                *world, order, right, trans, prefix, cancel, part, ('compare', compare), absurd,
                *amounts('ca'), live, base, ('noGap', no_gap)], le(a, c))

        e, w, q = 'ewq'
        cons, pay, snoc, rev, reverse = map(op, ('cons', 'Pay', 'snoc', 'rev', 'B'))
        types = [('Q', universe), ('W', universe)]
        words = [(e, 'W'), ('cons', arity('Q', 'W', 'W'))]
        paid = ('Pay', arity('W', 'Q', universe))
        dv = [(d, 'Q'), (v, 'W')]
        cost = over(i, arity(pay(w, i), le(c, i)))
        enough = over(i, arity(le(c, i), pay(w, i)))
        if name == 'probe':
            residue = quantify([*amounts('ij'), result], arity(
                le(i, j), over(r, arity(eq(j, m(i, r)), 'C')), 'C'))
            spend = quantify([*dv, (u, 'Q')], arity(pay(v, u), pay(cons(d, v), m(d, u))))
            first = over(u, arity(eq(i, m(d, u)), pay(v, u), 'C'))
            peel = quantify([*dv, (i, 'Q'), result], arity(pay(cons(d, v), i), first, 'C'))
            grow = quantify([*dv, (s, 'Q')], arity(pred(v, s), pred(cons(d, v), m(d, s))))
            word = quantify([('M', arity('W', 'Q', universe))], arity(pred(e, z), grow, pred(w, c)))
            return telescope([
                *types, add, (z, 'Q'), *words, order, paid, assoc, ('free', over(i, le(z, i))), prefix,
                ('residue', residue), ('empty', over(i, pay(e, i))), ('spend', spend), ('peel', peel),
                (w, 'W'), (c, 'Q'), ('word', word), result, ('use', arity(cost, enough, 'C'))], 'C')
        if name == 'restore':
            move = arity('W', 'Q', 'Q', 'Q', 'Q', universe)
            flip = quantify(dv, ('id', 'W', rev(cons(d, v)), snoc(rev(v), d)))
            idle = over('ij', reverse(e, i, j, i, j))
            last = quantify([(v, 'W'), *amounts('dijrt')], arity(
                reverse(v, i, j, m(d, r), t), reverse(snoc(v, d), i, j, r, m(d, t))))
            start = over('ij', pred(e, i, j, i, j))
            extend = quantify([*dv, *amounts('ijrt')], arity(
                pred(v, i, m(d, j), r, t), pred(cons(d, v), m(d, i), j, r, t)))
            path = quantify([('M', move)], arity(start, extend, pred(w, x, y, p, q)))
            return telescope([
                *types, add, *words, ('snoc', arity('W', 'Q', 'W')), ('rev', arity('W', 'W')),
                ('base', ('id', 'W', rev(e), e)), ('flip', flip), ('B', move), ('empty', idle), ('last', last),
                (w, 'W'), *amounts('xypq'), ('path', path)], reverse(rev(w), q, p, y, x))
        if name == 'verdict':
            comm = over('ij', eq(m(i, j), m(j, i)))
            anti = over('ij', arity(le(i, j), le(j, i), eq(i, j)))
            compare = quantify([result], arity(arity(le(c, y), 'C'), arity(le(y, c), 'C'), 'C'))
            left, right_pay, strict, tie = pay(w, x), pay(w, y), deny(le(x, y)), eq(x, y)
            use = arity(arity(left, deny(right_pay), strict),
                        arity(strict, left), arity(strict, right_pay, 'Void'),
                        arity(left, right_pay, tie), arity(tie, left), arity(tie, right_pay), 'C')
            return telescope([
                *types, void, add, order, paid, ('comm', comm), trans, plus, prefix, cancel,
                ('anti', anti), *amounts('xyc'), ('total', eq(m(x, y), m(c, c))), (w, 'W'),
                ('cost', cost), ('pay', enough), ('compare', compare),
                ('absurd', arity('Void', left)), result, ('use', use)], 'C')
        raise ValueError(name)

    def channel(name):
        """Shared physical outcomes, finite representative lists and hidden dependence."""
        a, b, d, e, h, i, j, k, l, o, p, q, s, t, u, w, x, y, z = 'abdehijklopqstuwxyz'
        step, real, move, pred, cons = map(op, ('step', 'R', 'N', 'M', 'cons'))

        def eq(ty, left, right):
            return 'id', ty, left, right

        def bind(ty, names):
            return [(key, ty) for key in names]

        def over(ty, names, body):
            return quantify(bind(ty, names), body)

        def fold(domain, initial, growth, result):
            return quantify([('M', arity(*domain, universe))], arity(initial, growth, result))

        result = ('C', universe)
        action = ('step', arity('A', 'X', 'X'))
        link = ('R', arity('X', 'Z', universe))
        physical = ('N', arity('A', 'Z', 'Z', universe))
        aiz = [(a, 'A'), (i, 'X'), (z, 'Z')]
        ijz = [*xs('ij'), (z, 'Z')]
        at = [(a, 'A'), (t, 'W')]
        grow = quantify(at, arity(pred(t), pred(cons(a, t))))
        word = [(w, 'W'), ('word', fold('W', pred(e), grow, pred(w)))]
        experiment = [(e, 'W'), ('cons', arity('A', 'W', 'W'))]
        transfer = quantify([*aiz, (u, 'Z')], arity(real(i, z), move(a, z, u), real(step(a, i), u)))
        shared = [*xs('xy'), (b, 'Z'), ('left', real(x, b)), ('right', real(y, b))]

        if name in ('overlap', 'predict'):
            live = quantify([*aiz, result], arity(real(i, z), over('Z', u, arity(move(a, z, u), 'C')), 'C'))
            common = [action, link, physical, ('live', live), ('carry', transfer)]
            if name == 'overlap':
                advance = quantify([(a, 'A'), *xs('ij')], arity(pred(i, j), pred(step(a, i), step(a, j))))
                use = over('Z', z, arity(real(p, z), real(q, z), 'C'))
                return telescope([
                    *bind(universe, 'XZA'), *common, *shared, *xs('pq'),
                    ('path', fold('XX', pred(x, y), advance, pred(p, q))), result, ('use', use)], 'C')
            reply, probe, see = map(op, ('reply', 'probe', 'see'))
            first = quantify([(d, 'I'), *at, (i, 'X')], eq('Y', reply(d, cons(a, t), i), reply(d, t, step(a, i))))
            diz = [(d, 'I'), (i, 'X'), (z, 'Z')]
            ready = quantify([*diz, result], arity(real(i, z), over('O', o, arity(probe(d, z, o), 'C')), 'C'))
            exact = quantify([*diz, (o, 'O')], arity(real(i, z), probe(d, z, o), eq('Y', reply(d, e, i), see(d, o))))
            return telescope([
                *bind(universe, 'XZAIWYO'), *common, *experiment, ('reply', arity('I', 'W', 'X', 'Y')),
                ('first', first), ('probe', arity('I', 'Z', 'O', universe)), ('see', arity('I', 'O', 'Y')),
                ('ready', ready), ('exactRead', exact), *shared, (d, 'I'), *word],
                eq('Y', reply(d, w, x), reply(d, w, y)))

        if name == 'cover':
            reach, key, more, has, add, fits, hit = map(op, ('reach', 'key', 'more', 'has', 'add', 'Fits', 'hit'))
            zs = [(z, 'Z'), (s, 'T')]
            jl = [(j, 'X'), (l, 'L')]
            agree = quantify(ijz, arity(real(i, z), real(j, z), eq('K', key(i), key(j))))
            none = quantify([(u, 'Z'), result], arity(has(u, 'nil'), 'C'))
            split = quantify([(u, 'Z'), *zs, result], arity(
                has(u, more(z, s)), arity(eq('Z', u, z), 'C'), arity(has(u, s), 'C'), 'C'))
            occupied = quantify([('B', universe)], arity(over('X', j, arity(reach(j), real(j, z), 'B')), 'B'))
            insert = quantify(zs, arity(pred(s), occupied, pred(more(z, s))))
            meets = quantify([(i, 'X'), result], arity(
                reach(i), over('Z', u, arity(real(i, u), has(u, h), 'C')), 'C'))
            extend = quantify([*zs, *jl], arity(fits(s, l), reach(j), real(j, z), fits(more(z, s), add(j, l))))
            first = quantify(jl, hit(key(j), add(j, l)))
            later = quantify([(k, 'K'), *jl], arity(hit(k, l), hit(k, add(j, l))))
            use = over('L', l, arity(fits(h, l), over('X', i, arity(reach(i), hit(key(i), l))), 'C'))
            return telescope([
                *bind(universe, 'XZKTL'), link, ('reach', arity('X', universe)), ('key', arity('X', 'K')),
                ('agree', agree), ('nil', 'T'), ('more', arity('Z', 'T', 'T')), ('has', arity('Z', 'T', universe)),
                ('none', none), ('split', split), (h, 'T'), ('table', fold('T', pred('nil'), insert, pred(h))),
                ('meets', meets), ('empty', 'L'), ('add', arity('X', 'L', 'L')),
                ('Fits', arity('T', 'L', universe)), ('hit', arity('K', 'L', universe)), ('start', fits('nil', 'empty')),
                ('extend', extend), ('first', first), ('later', later), result, ('use', use)], 'C')

        if name == 'compose':
            outer, actual = map(op, ('S', 'P'))
            de = bind('D', 'de')
            lift = quantify([(a, 'A'), (z, 'Z'), *de, result], arity(
                outer(z, d), actual(a, d, e), over('Z', u, arity(move(a, z, u), outer(u, e), 'C')), 'C'))
            advance = quantify([(a, 'A'), (i, 'X'), *de], arity(pred(i, d), actual(a, d, e), pred(step(a, i), e)))
            use = over('Z', z, arity(real(y, z), outer(z, q), 'C'))
            return telescope([
                *bind(universe, 'XZDA'), action, link, ('S', arity('Z', 'D', universe)), physical,
                ('P', arity('A', 'D', 'D', universe)), ('inner', transfer), ('outer', lift),
                (x, 'X'), (b, 'Z'), (p, 'D'), ('high', real(x, b)), ('low', outer(b, p)), (y, 'X'), (q, 'D'),
                ('path', fold('XD', pred(x, p), advance, pred(y, q))), result, ('use', use)], 'C')

        if name == 'pack':
            place, actual, allow = map(op, ('place', 'actual', 'allow'))
            iq = [(i, 'I'), (q, 'Q')]
            ready = quantify([*iq, result], arity(over('O', o, arity(actual(q, place(i), o), 'C')), 'C'))
            valid = quantify([*iq, (o, 'O')], arity(actual(q, place(i), o), allow(i, q, o)))
            identify = over('O', o, arity(allow(i, q, o), allow(j, q, o), eq('I', i, j)))
            test = quantify([*bind('I', 'ij'), result], arity(over('Q', q, arity(identify, 'C')), 'C'))
            return telescope([
                *bind(universe, 'IZQO'), ('place', arity('I', 'Z')), ('actual', arity('Q', 'Z', 'O', universe)),
                ('allow', arity('I', 'Q', 'O', universe)), ('ready', ready), ('valid', valid), ('test', test),
                *bind('I', 'xy'), ('same', eq('Z', place(x), place(y)))], eq('I', x, y))

        if name == 'bypass':
            track, demand = map(op, ('track', 'D'))
            current = track(cons(a, t), i, j, z)
            left, right = move(a, i, z, u), move(a, j, z, u)
            edge = [*at, *ijz, (u, 'Z')]
            back = quantify([*at, (i, 'X'), (o, 'O')], arity(demand(t, step(a, i), o), demand(cons(a, t), i, o)))
            both = over('O', o, arity(demand(e, i, o), demand(e, j, o), 'C'))
            common = quantify([*ijz, result], arity(track(e, i, j, z), both, 'C'))
            live = quantify([*at, *ijz, result], arity(current, over('Z', u, arity(left, 'C')), 'C'))
            follow = quantify(edge, arity(current, left, right, track(t, step(a, i), step(a, j), u)))
            forbidden = arity(right, 'Void')
            decide = quantify([(a, 'A'), (j, 'X'), *bind('Z', 'zu'), result], arity(
                arity(right, 'C'), arity(forbidden, 'C'), 'C'))
            conflict = over('O', o, arity(demand(w, x, o), demand(w, y, o), 'Void'))
            use = quantify(edge, arity(current, left, forbidden, 'C'))
            return telescope([
                *bind(universe, ['X', 'Z', 'A', 'W', 'O', 'Void']), action, *experiment,
                ('N', arity('A', 'X', 'Z', 'Z', universe)), ('track', arity('W', 'X', 'X', 'Z', universe)),
                ('D', arity('W', 'X', 'O', universe)), ('back', back), ('common', common), ('live', live),
                ('follow', follow), ('decide', decide), *word, *xs('xy'), (b, 'Z'), ('start', track(w, x, y, b)),
                ('conflict', conflict), result, ('absurd', arity('Void', 'C')), ('use', use)], 'C')

        v, r, c = 'vrc'
        key, le, twice = map(op, ('key', 'L', 'twice'))
        order = ('L', arity('Q', 'Q', universe))
        trans = ('trans', over('Q', 'uvr', arity(le(u, v), le(v, r), le(u, r))))
        mono = ('mono', over('Q', 'uv', arity(le(u, v), le(twice(u), twice(v)))))
        scale = [('twice', arity('Q', 'Q')), order]
        projection = ('key', arity('X', 'K'))

        def above(mark, floor):
            return arity(le(mark, floor), 'Void')

        if name == 'reduce':
            value = op('c')

            def band(state):
                return above(u, value(state)), le(u, twice(value(state)))

            agree = quantify([*xs('ij'), (u, 'Q')], arity(*band(i), *band(j), eq('K', key(i), key(j))))
            compare = quantify([result], arity(
                arity(le(value(o), value(x)), 'C'), arity(le(value(x), value(o)), 'C'), 'C'))
            use = over('X', j, arity(eq('K', key(x), key(j)), le(value(o), value(j)), le(twice(value(j)), b), 'C'))
            return telescope([
                *bind(universe, ['X', 'Q', 'K', 'Void']), ('c', arity('X', 'Q')), projection, *scale,
                ('refl', over('Q', u, le(u, u))), trans, mono, ('agree', agree), *xs('ox'), (b, 'Q'),
                ('cap', over('X', i, le(twice(value(i)), b))), ('compare', compare), *bind('Q', 'zt'),
                ('strict', above(z, value(x))), ('top', le(z, twice(value(x)))),
                ('returned', above(t, value(o))), ('noGain', le(t, z)), result, ('use', use)], 'C')
        if name == 'levels':
            add, has = map(op, ('add', 'has'))
            us = [(u, 'Q'), (s, 'T')]
            first = quantify(us, has(u, add(u, s)))
            later = quantify([*bind('Q', 'uv'), (s, 'T')], arity(has(u, s), has(u, add(v, s))))
            grow = quantify(us, arity(pred(u, s), pred(twice(u), add(twice(u), s))))
            decide = quantify([(u, 'Q'), result], arity(arity(le(u, c), 'C'), arity(above(u, c), 'C'), 'C'))
            use = over('Q', z, arity(has(z, k), above(z, c), le(z, twice(c)), 'C'))
            return telescope([
                *bind(universe, ['Q', 'T', 'Void']), *scale, trans, mono,
                ('nil', 'T'), ('add', arity('Q', 'T', 'T')), ('has', arity('Q', 'T', universe)),
                ('first', first), ('later', later), *bind('Q', 'ah'), (k, 'T'),
                ('ladder', fold('QT', pred(a, 'nil'), grow, pred(h, k))),
                *bind('Q', 'bc'), ('low', le(a, c)), ('high', le(twice(c), b)),
                ('cut', above(twice(h), b)), ('decide', decide), result,
                ('absurd', arity('Void', 'C')), ('use', use)], 'C')
        if name in ('return', 'lift'):
            run, snoc, route, peak = map(op, ('run', 'snoc', 'route', 'peak'))
            machine = [*bind(universe, 'XQAWK'), action, ('run', arity('W', 'X', 'X')),
                       (e, 'W'), ('snoc', arity('W', 'A', 'W'))]
            transition = ('N', arity('A', 'Q', 'Q', universe))
            sa = [(s, 'W'), (a, 'A')]
            aiz = [(a, 'A'), (i, 'X'), (z, 'Q')]
            physical_edge = [*sa, *bind('Q', 'zu')]
            empty = ('empty', eq('X', run(e, x), x))
            last = ('last', quantify(sa, eq('X', run(snoc(s, a), x), step(a, run(s, x)))))
            returned = eq('K', key(run(w, x)), key(o))
            if name == 'return':
                carry = quantify([*aiz, (u, 'Q')], arity(real(i, z), move(a, z, u), real(step(a, i), u)))
                agree = quantify([*xs('ij'), (z, 'Q')], arity(real(i, z), real(j, z), eq('K', key(i), key(j))))
                grow = quantify(physical_edge, arity(pred(s, z), move(a, z, u), pred(snoc(s, a), u)))
                return telescope([
                    *machine, ('R', arity('X', 'Q', universe)), transition, projection, ('carry', carry),
                    ('agree', agree), *xs('xo'), *bind('Q', 'bt'), (w, 'W'), ('start', real(x, b)),
                    ('finish', real(o, t)), empty, last,
                    ('route', fold('WQ', pred(e, b), grow, pred(w, t)))], returned)
            live = quantify([*aiz, result], arity(real(key(i), z), over('Q', u, arity(move(a, z, u), 'C')), 'C'))
            carry = quantify([*aiz, (u, 'Q')], arity(real(key(i), z), move(a, z, u), real(key(step(a, i)), u)))
            bound = quantify([(k, 'K'), (t, 'Q')], arity(real(k, t), le(t, peak(k))))
            extend = quantify(physical_edge, arity(route(s, b, z), move(a, z, u), route(snoc(s, a), b, u)))
            grow = quantify(sa, arity(pred(s), pred(snoc(s, a))))
            use = over('Q', t, arity(route(w, b, t), real(key(o), t), le(t, b), 'C'))
            return telescope([
                *machine, projection, ('R', arity('K', 'Q', universe)), transition,
                ('peak', arity('K', 'Q')), order, trans, ('live', live), ('carry', carry), ('bound', bound),
                ('route', arity('W', 'Q', 'Q', universe)), *xs('xo'), (b, 'Q'),
                ('origin', eq('Q', peak(key(x)), b)), ('present', real(key(x), b)),
                ('ordered', le(peak(key(o)), peak(key(x)))), ('seed', route(e, b, b)), ('extend', extend),
                empty, last, (w, 'W'), ('word', fold('W', pred(e), grow, pred(w))),
                ('back', returned), result, ('use', use)], 'C')
        raise ValueError(name)

    def predictive(name):
        """Finite experiments, paths of copies and coupled predictive classes."""
        a, b, d, e, g, h, i, j, k, l, o, p, q, r, s, t, u, v, w, x, y, z = 'abdeghijklopqrstuvwxyz'
        step, read, pred = map(op, ('step', 'read', 'M'))

        def eq(ty, left, right):
            return 'id', ty, left, right

        def bind(ty, names):
            return [(key, ty) for key in names]

        def over(ty, names, body):
            return quantify(bind(ty, names), body)

        def fold(domain, initial, growth, result):
            return quantify([('M', arity(*domain, universe))], arity(initial, growth, result))

        action = ('step', arity('A', 'X', 'X'))
        ai = [(a, 'A'), (i, 'X')]
        result = ('C', universe)

        def reached(start, end):
            grow = quantify(ai, arity(pred(i), pred(step(a, i))))
            return 'path', fold('X', pred(start), grow, pred(end))

        if name == 'plateau':
            cons, reply, region, short, longer = map(op, ('cons', 'reply', 'R', 'short', 'longer'))
            at = [(a, 'A'), (t, 'W')]

            def same(left, right):
                return over('W', t, arity(short(t), eq('Y', reply(t, left), reply(t, right))))

            first = quantify([*at, (i, 'X')], eq('Y', reply(cons(a, t), i), reply(t, step(a, i))))
            closed = quantify(ai, arity(region(i), region(step(a, i))))
            extend = quantify(at, arity(short(t), longer(cons(a, t))))
            stable = quantify([*xs('ij'), (u, 'W')], arity(
                region(i), region(j), same(i, j), longer(u), eq('Y', reply(u, i), reply(u, j))))
            grow = quantify(at, arity(pred(t), pred(cons(a, t))))
            return telescope([
                *bind(universe, 'XAWY'), action, ('cons', arity('A', 'W', 'W')),
                ('reply', arity('W', 'X', 'Y')), ('first', first), ('R', arity('X', universe)),
                ('closed', closed), *bind(arity('W', universe), ['short', 'longer']), (e, 'W'),
                ('base', short(e)), ('extend', extend), ('stable', stable), (w, 'W'),
                ('word', fold('W', pred(e), grow, pred(w))), *xs('xy'),
                ('rx', region(x)), ('ry', region(y)), ('same', same(x, y))], eq('Y', reply(w, x), reply(w, y)))

        reading = ('read', arity('V', 'X', 'Y'))
        if name == 'route':
            src, dst, run, snoc, valid = map(op, ('src', 'dst', 'run', 'snoc', 'G'))
            td = [(t, 'W'), (d, 'D')]
            copy = quantify([(d, 'D'), (i, 'X')], eq('Y', read(dst(d), step(d, i)), read(src(d), i)))
            last = quantify([*td, (i, 'X')], eq('X', run(snoc(t, d), i), step(d, run(t, i))))
            append = quantify(td, arity(valid(t), valid(snoc(t, d))))
            edge = over('D', d, arity(pred(src(d)), pred(dst(d))))
            all_states = over('X', i, eq('Y', read(r, run(t, i)), read(s, i)))
            return telescope([
                *bind(universe, 'XVDYW'), *bind(arity('D', 'V'), ['src', 'dst']), reading,
                ('step', arity('D', 'X', 'X')), ('run', arity('W', 'X', 'X')), (e, 'W'),
                ('snoc', arity('W', 'D', 'W')), ('copy', copy),
                ('empty', over('X', i, eq('X', run(e, i), i))), ('last', last),
                ('G', arity('W', universe)), ('seed', valid(e)), ('append', append), *bind('V', 'sr'),
                ('path', fold('V', pred(s), edge, pred(r))), result,
                ('use', over('W', t, arity(valid(t), all_states, 'C')))], 'C')

        if name in ('frozen', 'cone'):
            edge, forward, back = map(op, 'EFB')
            graph = [*bind(universe, 'XVAY'), reading, action, ('E', arity('V', 'V', universe))]

            def after(value):
                return over('X', i, eq('Y', read(v, step(a, i)), value))

            def local(write):
                copy = over('V', u, arity(edge(u, v), after(read(u, i)), 'C'))
                return 'local', quantify([(a, 'A'), (v, 'V'), result], arity(write, copy, 'C'))

            if name == 'frozen':
                closed = over('V', 'uv', arity(edge(u, v), forward(u), forward(v)))
                initial = over('V', v, eq('Y', read(v, o), 'blank'))
                return telescope([
                    *graph, ('F', arity('V', universe)), ('forward', closed), local(arity(forward(v), 'C')),
                    (o, 'X'), ('blank', 'Y'), ('initial', initial), (x, 'X'), reached(o, x),
                    ('Void', universe), ('absurd', quantify([result], arity('Void', 'C'))),
                    (r, 'V'), ('outside', arity(forward(r), 'Void'))], eq('Y', read(r, x), 'blank'))
            closed = over('V', 'uv', arity(edge(u, v), back(v), back(u)))
            same = over('V', v, arity(back(v), eq('Y', read(v, x), read(v, y))))
            grow = quantify([*ai, (j, 'X')], arity(pred(i, j), pred(step(a, i), step(a, j))))
            return telescope([
                *graph, ('B', arity('V', universe)), ('back', closed),
                local(over('Y', y, arity(after(y), 'C'))), *xs('xy'), ('same', same),
                *xs('pq'), ('path', fold('XX', pred(x, y), grow, pred(p, q))),
                (r, 'V'), ('detect', back(r))], eq('Y', read(r, p), read(r, q)))

        if name == 'capture':
            rep = op('rep')

            def witness(state):
                return over('K', l, arity(eq('X', state, rep(l)), 'C'))

            closed = quantify([(a, 'A'), (k, 'K'), result], arity(witness(step(a, rep(k))), 'C'))
            return telescope([
                *bind(universe, 'XAK'), action, ('rep', arity('K', 'X')), ('closed', closed),
                (x, 'X'), (k, 'K'), ('entry', eq('X', x, rep(k))), (y, 'X'),
                reached(x, y), result, ('use', witness(y))], 'C')

        if name == 'panel':
            less, val, sub, more, has, rows = map(op, ('L', 'b', 'g', 'more', 'has', 'rows'))
            order = over('N', 'ij', arity(less(i, j), less(sub(i), sub(j))))
            constant = over('N', 'ij', eq('Y', val(sub(i)), val(sub(j))))
            thin = quantify([(b, arity('N', 'Y')), result], arity(
                quantify([(g, arity('N', 'N'))], arity(order, constant, 'C')), 'C'))
            none = quantify([(t, 'W'), result], arity(has(t, 'nil'), 'C'))
            split = quantify([*bind('W', 'tw'), (s, 'T'), result], arity(
                has(t, more(w, s)), arity(eq('W', t, w), 'C'), arity(has(t, s), 'C'), 'C'))
            grow = quantify([(w, 'W'), (s, 'T')], arity(pred(s), pred(more(w, s))))
            row = over('W', t, arity(has(t, h), eq('Y', rows(i, t), rows(j, t))))
            return telescope([
                *bind(universe, 'NWYT'), ('L', arity('N', 'N', universe)), *bind('N', 'pq'),
                ('before', less(p, q)), ('thin', thin), ('nil', 'T'), ('more', arity('W', 'T', 'T')),
                ('has', arity('W', 'T', universe)), ('none', none), ('split', split),
                (h, 'T'), ('panel', fold('T', pred('nil'), grow, pred(h))), ('rows', arity('N', 'W', 'Y')),
                result, ('use', over('N', 'ij', arity(less(i, j), row, 'C')))], 'C')

        if name == 'exchange':
            left, right, act, react, rel_x, rel_y = map(op, ('left', 'right', 'f', 'g', 'P', 'Q'))
            send = over('X', 'ij', arity(rel_x(i, j), eq('U', left(i), left(j))))
            answer = over('Y', 'uv', arity(rel_y(u, v), eq('V', right(u), right(v))))
            keep = quantify([(a, 'A'), (b, 'V'), *xs('ij')], arity(
                rel_x(i, j), rel_x(act(a, b, i), act(a, b, j))))
            hold = quantify([(a, 'A'), (b, 'U'), *bind('Y', 'uv')], arity(
                rel_y(u, v), rel_y(react(a, b, u), react(a, b, v))))

            def pair(first, second):
                return [(first, 'X'), (second, 'Y')]

            grow = quantify([(a, 'A'), *pair(i, u), *pair(j, v)], arity(pred(i, u, j, v),
                pred(act(a, right(u), i), react(a, left(i), u), act(a, right(v), j), react(a, left(j), v))))
            return telescope([
                *bind(universe, 'XYAUV'), ('left', arity('X', 'U')), ('right', arity('Y', 'V')),
                ('f', arity('A', 'V', 'X', 'X')), ('g', arity('A', 'U', 'Y', 'Y')),
                ('P', arity('X', 'X', universe)), ('Q', arity('Y', 'Y', universe)),
                ('send', send), ('returnMsg', answer), ('keep', keep), ('hold', hold),
                *pair(x, y), *pair(z, t), ('first', rel_x(x, z)), ('second', rel_y(y, t)),
                *pair(p, q), *pair(r, s), ('path', fold('XYXY', pred(x, y, z, t), grow, pred(p, q, r, s))),
                result, ('use', arity(rel_x(p, r), rel_y(q, s), 'C'))], 'C')

        if name == 'leak':
            hidden, reply, decode, code, predict = map(op, ('hidden', 'reply', 'decode', 'code', 'predict'))
            recover = over('U', u, eq('U', decode(reply(u)), u))
            exact = over('X', i, eq('Y', reply(hidden(i)), predict(code(i))))
            return telescope([
                *bind(universe, 'XUYK'), ('hidden', arity('X', 'U')), ('reply', arity('U', 'Y')),
                ('decode', arity('Y', 'U')), ('code', arity('X', 'K')), ('predict', arity('K', 'Y')),
                ('recover', recover), ('exactReply', exact), *xs('xy'),
                ('merged', eq('K', code(x), code(y)))], eq('U', hidden(x), hidden(y)))
        if name == 'program':
            run, cat, goal, more, has, out = map(op, ('run', 'cat', 'goal', 'more', 'has', 'out'))
            bw = bind('W', 'bw')
            vs = [(v, 'V'), (s, 'T')]
            uvs = [(u, 'V'), *vs]
            ui = [(u, 'V'), (i, 'X')]
            append = quantify([*bw, (i, 'X')], eq('X', run(cat(b, w), i), run(w, run(b, i))))
            none = quantify([(u, 'V'), result], arity(has(u, 'nil'), 'C'))
            split = quantify([*uvs, result], arity(
                has(u, more(v, s)), arity(eq('V', u, v), 'C'), arity(has(u, s), 'C'), 'C'))
            shrink = quantify(uvs, arity(out(u, more(v, s)), out(u, s)))

            def frame(region, word):
                return quantify(ui, arity(out(u, region), eq('Y', read(u, run(word, i)), read(u, i))))

            write = over('X', i, eq('Y', read(v, run(b, i)), goal(v)))
            grow = quantify([*vs, *bw], arity(pred(s, w), out(v, s), write,
                frame(more(v, s), b), pred(more(v, s), cat(b, w))))
            filled = quantify(ui, arity(has(u, h), eq('Y', read(u, run(k, i)), goal(u))))
            return telescope([
                *bind(universe, 'XVYWT'), reading, ('goal', arity('V', 'Y')), ('run', arity('W', 'X', 'X')),
                (e, 'W'), ('cat', arity('W', 'W', 'W')), ('empty', over('X', i, eq('X', run(e, i), i))),
                ('append', append), ('nil', 'T'), ('more', arity('V', 'T', 'T')),
                *bind(arity('V', 'T', universe), ['has', 'out']), ('none', none), ('split', split),
                ('shrink', shrink), (h, 'T'), (k, 'W'), ('plan', fold('TW', pred('nil', e), grow, pred(h, k))),
                result, ('use', arity(filled, frame(h, k), 'C'))], 'C')
        if name == 'steer':
            run, cat, returns, short, more, has, fits = map(
                op, ('run', 'cat', 'Returns', 'short', 'more', 'has', 'fits'))
            words = bind('W', 'wv')
            js = [(j, 'X'), (s, 'T')]
            append = quantify([*words, (i, 'X')], eq('X', run(cat(w, v), i), run(v, run(w, i))))
            stay = quantify([(i, 'X'), (v, 'W')], arity(returns(i), returns(run(v, i))))
            one = over('W', v, arity(short(v), returns(run(v, i)), 'C'))
            arrive = quantify([(i, 'X'), result], arity(one, 'C'))
            none = quantify([(i, 'X'), result], arity(has(i, 'nil'), 'C'))
            split = quantify([(i, 'X'), *js, result], arity(
                has(i, more(j, s)), arity(eq('X', i, j), 'C'), arity(has(i, s), 'C'), 'C'))
            budget = quantify([*words, *js], arity(fits(w, s), short(v), fits(cat(w, v), more(j, s))))
            grow = quantify(js, arity(pred(s), pred(more(j, s))))
            use = over('W', w, arity(fits(w, h), over('X', i, returns(run(w, i))), 'C'))
            return telescope([
                *bind(universe, 'XWT'), ('run', arity('W', 'X', 'X')), (e, 'W'), ('cat', arity('W', 'W', 'W')),
                ('append', append), ('Returns', arity('X', universe)), ('stay', stay),
                ('short', arity('W', universe)), ('arrive', arrive), ('nil', 'T'), ('more', arity('X', 'T', 'T')),
                ('has', arity('X', 'T', universe)), ('none', none), ('split', split),
                ('fits', arity('W', 'T', universe)), ('start', fits(e, 'nil')), ('budget', budget),
                (h, 'T'), ('batch', fold('T', pred('nil'), grow, pred(h))),
                ('cover', over('X', i, has(i, h))), result, ('use', use)], 'C')
        raise ValueError(name)

    def access(name):
        """Finite action prefixes, predictive representations and return words."""
        a, b, c, d, e, n, o, p, q, r, s, t, u, v, w, x, y, z = 'abcdenopqrstuvwxyz'
        m, le, way, pred = map(op, ('m', 'L', 'way', 'M'))
        step, run, snoc, cons = map(op, ('step', 'run', 'snoc', 'cons'))

        def eq(ty, left, right):
            return 'id', ty, left, right

        def bind(ty, names):
            return [(key, ty) for key in names]

        def over(ty, names, body):
            return quantify(bind(ty, names), body)

        def fold(domain, initial, growth, result):
            return quantify([('M', arity(*domain, universe))], arity(initial, growth, result))

        add = ('m', arity('R', 'R', 'R'))
        order = ('L', arity('R', 'R', universe))
        action = ('step', arity('A', 'X', 'X'))
        execution = ('run', arity('W', 'X', 'X'))
        ai = [(a, 'A'), (i, 'X')]
        if name == 'portion':
            gen = op('G')
            tick = over('R', t, arity(pred(t), pred(m(t, u))))
            return telescope([
                ('R', universe), add, order, ('G', arity('R', universe)), ('Void', universe),
                *bind('R', 'zxrun'), ('first', gen(z)), ('empty', le(z, x)), ('fits', le(u, r)),
                ('extend', over('R', t, arity(gen(t), gen(m(t, u))))),
                ('add', over('R', t, arity(le(t, x), le(u, r), le(m(t, u), m(x, r))))),
                ('same', over('R', t, arity(gen(t), le(t, m(x, r)), le(t, x)))),
                ('ticks', fold('R', pred(z), tick, pred(n))),
                ('refused', arity(le(n, x), 'Void'))], 'Void')
        if name == 'pump':
            join = quantify([*xs('ijk'), *bind('R', 'uv')], arity(
                way(i, j, u), way(j, k, v), way(i, k, m(u, v))))
            mono = over('R', 'uvst', arity(le(u, v), le(s, t), le(m(u, s), m(v, t))))
            tick = over('R', t, arity(pred(t), pred(m(t, 'unit'))))
            use = over('R', r, arity(way(o, x, r), le(m(n, 'unit'), r), 'C'))
            return telescope([
                *bind(universe, 'XR'), ('way', arity('X', 'X', 'R', universe)), add, order,
                ('join', join), ('mono', mono), *xs('ox'), *bind('R', ['p', 'd', 'unit']),
                ('entry', way(o, x, p)), ('circuit', way(x, x, d)),
                ('gap', le('unit', d)), ('base', le(p, p)), (n, 'R'),
                ('ticks', fold('R', pred(p), tick, pred(n))), ('C', universe), ('use', use)], 'C')
        if name == 'erase':
            cost, need, cat = map(op, ('cost', 'need', 'cat'))
            pair = [*bind('W', 'ab'), (i, 'X')]
            append = quantify(pair, eq('X', run(cat(a, b), i), run(b, run(a, i))))
            ledger = quantify(pair, eq('R', cost(cat(a, b), i), m(cost(a, i), cost(b, run(a, i)))))
            mono = over('R', 'uvst', arity(le(u, v), le(m(m(s, u), t), m(m(s, v), t))))

            def demand(word):
                return m(cost(word, o), need(run(word, o)))

            return telescope([
                *bind(universe, 'XWR'), execution, ('cost', arity('W', 'X', 'R')),
                ('need', arity('X', 'R')), ('cat', arity('W', 'W', 'W')), add, (z, 'R'), order,
                ('append', append), ('ledger', ledger), ('zero', over('R', u, eq('R', m(u, z), u))),
                ('mono', mono), (o, 'X'), *bind('W', 'pc'),
                ('closed', eq('X', run(c, run(p, o)), run(p, o))),
                ('free', le(cost(c, run(p, o)), z))], le(demand(cat(p, c)), demand(p)))
        if name == 'reserve':
            net, draw, f = map(op, ('net', 'draw', 'F'))
            trans = over('R', 'uvt', arity(le(u, v), le(v, t), le(u, t)))
            plus = over('R', 'tuv', arity(le(u, v), le(m(t, u), m(t, v))))
            assoc = over('R', 'uvt', eq('R', m(m(u, v), t), m(u, m(v, t))))
            pay = quantify(ai, le(draw(a, i), f(i)))
            keep = quantify(ai, le(m(net(a, i), f(step(a, i))), f(i)))
            grow = quantify([*ai, (t, 'R')], arity(pred(i, t), pred(step(a, i), m(t, net(a, i)))))
            return telescope([
                *bind(universe, 'XAR'), action, ('net', arity('A', 'X', 'R')),
                ('draw', arity('A', 'X', 'R')), ('F', arity('X', 'R')), add, (z, 'R'), order,
                ('trans', trans), ('plus', plus), ('assoc', assoc), ('pay', pay), ('keep', keep),
                (o, 'X'), (b, 'R'), ('start', le(m(z, f(o)), b)), (x, 'X'), (c, 'R'),
                ('path', fold('XR', pred(o, z), grow, pred(x, c))), (q, 'A')], le(m(c, draw(q, x)), b))

        if name in ('residual', 'separate'):
            reply, code, read, update = map(op, ('reply', 'code', 'read', 'update'))
            at = [(a, 'A'), (t, 'W')]
            first = quantify([*at, (i, 'X')], eq('Y', reply(cons(a, t), i), reply(t, step(a, i))))
            answers = [action, ('cons', arity('A', 'W', 'W')), ('reply', arity('W', 'X', 'Y')),
                       ('first', first)]
            if name == 'residual':
                same = over('W', t, eq('Y', reply(t, x), reply(t, y)))
                return telescope([
                    *bind(universe, 'XAWY'), *answers, *xs('xy'), ('same', same), (q, 'A'), (w, 'W')],
                    eq('Y', reply(w, step(q, x)), reply(w, step(q, y))))
            observe = over('X', i, eq('Y', reply(e, i), read(code(i))))
            advance = quantify(ai, eq('K', code(step(a, i)), update(a, code(i))))
            grow = quantify(at, arity(pred(t), pred(cons(a, t))))
            return telescope([
                *bind(universe, 'XAWYK'), *answers, (e, 'W'), ('code', arity('X', 'K')),
                ('update', arity('A', 'K', 'K')), ('read', arity('K', 'Y')),
                ('observe', observe), ('advance', advance), (w, 'W'),
                ('word', fold('W', pred(e), grow, pred(w))), *xs('xy'), ('Void', universe),
                ('apart', arity(eq('Y', reply(w, x), reply(w, y)), 'Void')),
                ('merged', eq('K', code(x), code(y)))], 'Void')

        ta = [(t, 'W'), (a, 'A')]
        machine = [*bind(universe, 'XAW'), action, execution, (e, 'W'), ('snoc', arity('W', 'A', 'W'))]
        grow = quantify(ta, arity(pred(t), pred(snoc(t, a))))
        word = [(w, 'W'), ('word', fold('W', pred(e), grow, pred(w)))]

        def last(start):
            return eq('X', run(snoc(t, a), start), step(a, run(t, start)))

        def closed(condition):
            return quantify(ai, arity(condition(i), condition(step(a, i))))

        local = [*machine, *xs('xo'), ('empty', eq('X', run(e, x), x)), ('last', quantify(ta, last(x)))]
        if name == 'return':
            use = over('W', t, arity(eq('X', run(t, x), o), 'C'))
            return telescope([*local, ('covers', fold('X', pred(x), closed(pred), pred(o))),
                              ('C', universe), ('use', use)], 'C')
        if name == 'trap':
            region = op('P')
            return telescope([
                *local, *word, ('back', eq('X', run(w, x), o)), ('P', arity('X', universe)),
                ('inside', region(x)), ('closed', closed(region))], region(o))
        if name == 'reset':
            cancel = quantify([*ai, (j, 'X')], arity(eq('X', step(a, i), step(a, j)), eq('X', i, j)))
            return telescope([
                *machine, ('empty', over('X', i, eq('X', run(e, i), i))),
                ('last', quantify([*ta, (i, 'X')], last(i))), ('cancel', cancel),
                *word, *xs('xyo'), ('left', eq('X', run(w, x), o)),
                ('right', eq('X', run(w, y), o))], eq('X', x, y))
        raise ValueError(name)

    def stock(name):
        """Return words, isolation, net changes, unit extraction and full transfer records."""
        a, b, c, d, e, g, i, j, k, n, p, q, r, t, u, v, x, y, z = 'abcdegijknpqrtuvxyz'
        m = op('m')

        def eq(left, right, ty='X'):
            return 'id', ty, left, right

        ctx = [('X', universe), ('m', arity('X', 'X', 'X'))]
        assoc = ('assoc', quantify(xs('ijk'), eq(m(m(i, j), k), m(i, m(j, k)))))
        comm = ('comm', quantify(xs('ij'), eq(m(i, j), m(j, i))))
        unit = ('unit', quantify(xs(i), eq(m(i, e), i)))
        cancel_left = quantify(xs('ijk'), arity(eq(m(i, j), m(i, k)), eq(j, k)))
        cancel_right = quantify(xs('ijk'), arity(eq(m(i, k), m(j, k)), eq(i, j)))
        if name == 'loop':
            add, scale, positive = map(op, ('add', 'scale', 'positive'))
            repeat = quantify([(i, 'N'), (j, 'N'), (x, 'X')],
                              eq(scale(add(i, j), x), m(scale(i, x), scale(j, x))))
            free = quantify([(i, 'N'), (x, 'X')], arity(positive(i), eq(scale(i, x), e), eq(x, e)))
            return telescope([
                *ctx, (e, 'X'), ('N', universe), ('add', arity('N', 'N', 'N')),
                ('scale', arity('N', 'X', 'X')), unit, ('cancel', cancel_left), ('repeat', repeat),
                (n, 'N'), (k, 'N'), ('positive', arity('N', universe)), ('gap', positive(k)),
                ('free', free), (d, 'X'), ('hit', eq(scale(add(n, k), d), scale(n, d)))], eq(d, e))
        if name == 'tail':
            return telescope([
                *ctx, assoc, ('cancel', cancel_right), *xs('bpqdtexy'),
                ('before', eq(x, m(b, p))), ('after', eq(y, m(b, q))),
                ('tested', eq(m(m(p, d), t), e)), ('reference', eq(m(q, t), e))], eq(y, m(x, d)))
        if name in ('isolate', 'embed'):
            trial = [*xs('abcdpquv'), ('entry', eq(u, m(m(a, b), p))),
                     ('exit', eq(v, m(m(c, d), q))), ('fixed', eq(p, q))]
            pair, whole = eq(m(a, b), m(c, d)), eq(u, v)
            if name == 'isolate':
                return telescope([*ctx, ('cancel', cancel_right), *trial, ('whole', whole)], pair)
            return telescope([*ctx, *trial, ('pair', pair)], whole)
        if name == 'compose':
            return telescope([
                *ctx, assoc, comm, *xs('xyzabcd'),
                ('first', eq(m(y, a), m(x, b))), ('second', eq(m(z, c), m(y, d)))],
                eq(m(z, m(a, c)), m(x, m(b, d))))
        if name in ('net', 'next'):
            routes = [*xs('xyzabcd'), ('left', eq(m(y, a), m(x, b))), ('right', eq(m(z, c), m(x, d)))]
            net, same = eq(m(b, c), m(d, a)), eq(y, z)
            if name == 'net':
                return telescope([*ctx, assoc, comm, ('cancel', cancel_left), *routes, ('same', same)], net)
            return telescope([*ctx, assoc, comm, ('cancel', cancel_right), *routes, ('net', net)], same)
        if name == 'units':
            allowed, less, pred = map(op, ('A', 'L', 'M'))
            remove = quantify(xs('ij'), arity(allowed(i), allowed(m(i, j)), allowed(j)))
            gap = quantify(xs(i), arity(allowed(i), less(i, q), eq(i, z)))
            step = quantify(xs(i), arity(pred(i), pred(m(q, i))))
            built = quantify([('M', arity('X', universe))], arity(pred(z), step, pred(y)))
            return telescope([
                *ctx, *xs('zq'), ('A', arity('X', universe)), ('L', rel),
                ('left', quantify(xs(i), eq(m(z, i), i))),
                ('right', quantify(xs(i), eq(m(i, z), i))), assoc, ('remove', remove),
                ('unit', allowed(q)), ('gap', gap), *xs('xyr'), ('stock', allowed(x)),
                ('division', eq(x, m(y, r))), ('below', less(r, q)), ('built', built)], eq(x, y))
        if name in ('observe', 'graph'):
            read, flow, graph = map(op, ('read', 'flow', 'R'))
            records = [('S', universe), ('X', universe), ('T', universe),
                       ('read', arity('S', 'X')), ('flow', arity('S', 'T')), ('R', arity('X', 'T', universe))]
            pair = [(x, 'X'), (u, 'T'), (v, 'T')]
            if name == 'observe':
                covers = quantify([(i, 'S')], graph(read(i), flow(i)))
                unique = quantify(pair, arity(graph(x, u), graph(x, v), eq(u, v, 'T')))
                return telescope([
                    *records, ('covers', covers), ('unique', unique),
                    (a, 'S'), (b, 'S'), ('same', eq(read(a), read(b)))], eq(flow(a), flow(b), 'T'))
            witness = quantify([(i, 'S')], arity(eq(read(i), x), eq(flow(i), u, 'T'), 'C'))
            observed = quantify([(x, 'X'), (u, 'T'), ('C', universe)], arity(graph(x, u), witness, 'C'))
            stable = quantify([(i, 'S'), (j, 'S')], arity(eq(read(i), read(j)), eq(flow(i), flow(j), 'T')))
            return telescope([
                *records, ('observed', observed), ('stable', stable), *pair,
                ('first', graph(x, u)), ('second', graph(x, v))], eq(u, v, 'T'))
        if name == 'circulation':
            decode = op('decode')
            return telescope([
                *ctx, (e, 'X'), unit, ('cancel', cancel_right), ('strip', cancel_left),
                *xs('xyzpg'), ('Void', universe), ('nonzero', arity(eq(g, e), 'Void')),
                ('first', eq(m(y, p), m(x, p))), ('second', eq(m(z, m(p, g)), m(x, m(p, g)))),
                ('decode', arity('X', 'X', 'X')), ('small', eq(decode(x, y), p)),
                ('large', eq(decode(x, z), m(p, g)))], 'Void')
        raise ValueError(name)

    def reproduction(name):
        """Stock transfer, exact block composition and resource replacement."""
        a, b, c, d, e, i, j, k, n, r, s, t, x, y, z = 'abcdeijknrstxyz'
        m, first, second, run = map(op, ('m', 'P', 'Q', 'R'))

        def eq(left, right, ty='X'):
            return 'id', ty, left, right

        def bind(ty, names, body):
            return quantify([(key, ty) for key in names], body)

        def carry(block):
            return bind('X', 'ijt', arity(block(i, j), block(m(i, t), m(j, t))))

        ctx = [('X', universe), ('m', arity('X', 'X', 'X'))]
        relations = [('P', rel), ('Q', rel), ('R', rel)]
        join = ('join', bind('X', 'ijk', arity(first(i, j), second(j, k), run(i, k))))
        assoc = ('assoc', bind('X', 'ijk', eq(m(m(i, j), k), m(i, m(j, k)))))
        if name == 'frame':
            middle = bind('X', j, arity(first(i, j), second(j, k), 'C'))
            split = quantify([*xs('ik'), ('C', universe)], arity(run(i, k), middle, 'C'))
            return telescope([
                *ctx, *relations, ('first', carry(first)), ('second', carry(second)),
                ('split', split), join, *xs('xyd'), ('run', run(x, y))],
                run(m(x, d), m(y, d)))
        if name == 'realize':
            return telescope([
                *ctx, *relations, assoc, join, *xs('abcdrst'),
                ('first', bind('X', i, first(m(a, i), m(b, i)))),
                ('second', bind('X', i, second(m(c, i), m(d, i)))),
                ('align', eq(m(b, r), m(c, s)))],
                run(m(m(a, r), t), m(m(d, s), t)))
        if name == 'factor':
            def witness(left, right, entry, exit_, result):
                return bind('X', t, arity(eq(left, m(entry, t)), eq(right, m(exit_, t)), result))

            def factor(premise, entry, exit_):
                return quantify([*xs('ij'), ('C', universe)],
                                arity(premise, witness(i, j, entry, exit_, 'C'), 'C'))

            return telescope([
                *ctx, ('P', rel), ('Q', rel), assoc, *xs('abcdrs'),
                ('first', factor(first(i, j), a, b)), ('second', factor(second(i, j), c, d)),
                ('least', factor(eq(m(b, i), m(c, j)), r, s)),
                *xs('xyz'), ('p', first(x, y)), ('q', second(y, z)), ('B', universe),
                ('use', witness(x, z, m(a, r), m(d, s), 'B'))], 'B')
        if name == 'repeat':
            succ, stock, pred = map(op, ('succ', 'H', 'M'))
            step = bind('N', i, eq(stock(succ(i)), m(stock(i), d)))
            advance = bind('N', i, arity(pred(i), pred(succ(i))))
            made = quantify([('M', arity('N', universe))], arity(pred(z), advance, pred(n)))
            return telescope([
                ('X', universe), ('N', universe), ('m', arity('X', 'X', 'X')), ('R', rel),
                ('carry', carry(run)), *xs('xyd'), ('run', run(x, y)), ('gain', eq(y, m(x, d))),
                (z, 'N'), ('succ', arity('N', 'N')), ('H', arity('N', 'X')),
                ('start', eq(stock(z), x)), ('step', step), (n, 'N'), ('made', made)],
                run(stock(n), stock(succ(n))))
        if name == 'cover':
            comm = bind('X', 'ij', eq(m(i, j), m(j, i)))
            return telescope([
                *ctx, *relations, assoc, ('comm', comm), ('carry', carry(second)), join,
                *xs('xde'), ('p', first(x, m(x, d))), ('q', second(x, m(x, e)))],
                run(x, m(x, m(d, e))))
        if name == 'conserve':
            add, meter = map(op, ('a', 'q'))
            linear = bind('X', 'ij', eq(meter(m(i, j)), add(meter(i), meter(j)), 'E'))
            cancel = bind('E', 'ijk', arity(eq(add(i, j), add(i, k), 'E'), eq(j, k, 'E')))
            positive = bind('X', i, arity(eq(meter(i), e, 'E'), eq(i, z)))
            return telescope([
                ('X', universe), ('E', universe), ('m', arity('X', 'X', 'X')),
                ('a', arity('E', 'E', 'E')), ('q', arity('X', 'E')), (z, 'X'), (e, 'E'),
                ('add', linear), ('unit', bind('E', i, eq(add(i, e), i, 'E'))),
                ('cancel', cancel), ('positive', positive), *xs('xyd'), ('gain', eq(y, m(x, d))),
                ('closed', eq(meter(y), meter(x), 'E'))], eq(d, z))
        if name == 'refill':
            symbols = ('need', 'spent', 'made', 'start', 'finish')
            need, spent, made, start, finish = map(op, symbols)
            le = op('L')
            trans = bind('X', 'ijk', arity(le(i, j), le(j, k), le(i, k)))
            plus = bind('X', 'ijk', arity(le(i, j), le(m(i, k), m(j, k))))
            cancel = bind('X', 'ijk', arity(le(m(i, j), m(i, k)), le(j, k)))
            balance = bind('T', i, eq(m(start(i), made(i)), m(finish(i), spent(i))))
            return telescope([
                ('T', universe), *ctx, ('L', rel), *((key, arity('T', 'X')) for key in symbols),
                ('trans', trans), ('plus', plus), ('cancel', cancel), ('balance', balance),
                ('enough', bind('T', i, le(start(i), finish(i)))),
                ('cover', bind('T', i, le(need(i), spent(i)))), (t, 'T')], le(need(t), made(t)))
        if name == 'determined':
            read, tick, take, give = map(op, ('r', 'f', 'take', 'give'))
            u = 'u'
            cancel = bind('X', 'ijk', arity(eq(m(i, k), m(j, k)), eq(i, j)))
            balance = bind('S', u, eq(m(read(tick(u)), take(read(u))), m(read(u), give(read(u)))))
            return telescope([
                *ctx, ('S', universe), ('r', arity('S', 'X')), ('f', arity('S', 'S')),
                ('take', arity('X', 'X')), ('give', arity('X', 'X')),
                ('cancel', cancel), ('balance', balance), (a, 'S'), (b, 'S'), ('same', eq(read(a), read(b)))],
                eq(read(tick(a)), read(tick(b))))
        if name == 'price':
            succ, stock, lost, debit, pred = map(op, ('succ', 'H', 'L', 'D', 'M'))
            advance = bind('N', i, arity(pred(i), pred(succ(i))))
            made = quantify([('M', arity('N', universe))], arity(pred(z), advance, pred(n)))
            return telescope([
                *ctx, ('N', universe), (z, 'N'), ('succ', arity('N', 'N')),
                *((key, arity('N', 'X')) for key in 'HLD'), assoc,
                ('init', eq(m(stock(z), lost(z)), stock(z))),
                ('step', bind('N', i, eq(m(stock(succ(i)), debit(i)), stock(i)))),
                ('loss', bind('N', i, eq(lost(succ(i)), m(debit(i), lost(i))))),
                (n, 'N'), ('made', made), ('target', 'X'), ('hit', eq(stock(n), 'target'))],
                eq(m('target', lost(n)), stock(z)))
        raise ValueError(name)

    def energy(name):
        """Coverage after deletion, common returns and reservoir records."""
        i, j, k, t, u, v, x, y, z = 'ijktuvxyz'
        a, b, e, q, r = 'abeqr'
        f, kept, run, m = map(op, ('F', 'K', 'run', 'm'))

        def eq(domain, left, right):
            return 'id', domain, left, right

        def types(names):
            return [(ty, universe) for ty in names]

        if name in ('prefix', 'reflect'):
            p, w = 'pw'
            related, cat = op('E'), op('cat')
            append = quantify([(a, 'W'), (b, 'W'), (i, 'X')],
                              eq('X', run(cat(a, b), i), run(b, run(a, i))))
            args = [*types('XW'), ('E', rel), ('run', arity('W', 'X', 'X')),
                    ('cat', arity('W', 'W', 'W')), ('append', append), *xs('xy')]
            joined = related(run(w, x), run(w, y))
            merge = ('merge', related(run(q, u), run(q, v)))
            if name == 'prefix':
                safe = quantify([(w, 'W')], arity(joined, 'Void'))
                return telescope([
                    *args, ('Void', universe), ('safe', safe), (p, 'W'), (q, 'W'), *xs('uv'),
                    ('left', eq('X', run(p, x), u)), ('right', eq('X', run(p, y), v)), merge], 'Void')
            safe = quantify([(w, 'W'), *types('C')], arity(joined, 'C'))
            reached = quantify([(p, 'W')], arity(eq('X', run(p, x), i), eq('X', run(p, y), j), 'C'))
            reach = quantify([*xs('ij'), *types('C')], arity(arity(related(i, j), 'C'), reached, 'C'))
            return telescope([*args, ('safe', safe), ('reach', reach), (q, 'W'), *xs('uv'), merge],
                             related(u, v))

        if name in ('cover', 'essential', 'return'):
            args = [*types('XYW' if name == 'return' else 'XY'), ('F', arity('X', 'Y'))]
            collision = eq('Y', f(x), f(y))
            if name == 'return':
                return telescope([
                    *args, ('run', arity('W', 'Y', 'X')), *xs('xy'), (u, 'W'), (v, 'W'),
                    ('first', eq('X', run(u, f(x)), x)), ('second', eq('X', run(v, f(y)), y)),
                    ('common', eq('W', u, v)), ('same', collision)], eq('X', x, y))
            hit = eq('Y', f(i), f(t))
            if name == 'cover':
                split = quantify(types('C'), arity(arity(eq('X', x, t), 'C'), arity(kept(t), 'C'), 'C'))
                use = quantify(xs(i), arity(kept(i), hit, 'B'))
                return telescope([
                    *args, ('K', arity('X', universe)), *xs('xyt'), ('merge', collision),
                    ('keep', kept(y)), ('split', split), ('B', universe), ('use', use)], 'B')
            miss = quantify(xs(i), arity(arity(eq('X', x, i), 'Void'), hit, 'Void'))
            return telescope([
                *args, *xs('xyt'), ('Void', universe), ('apart', arity(eq('X', x, y), 'Void')),
                ('miss', miss), ('merge', collision)], 'Void')

        addition = ('m', arity('E', 'E', 'E'))
        if name == 'balance':
            def values(names):
                return [(s, 'E') for s in names]

            assoc = quantify(values('ijk'), eq('E', m(m(i, j), k), m(i, m(j, k))))
            comm = quantify(values('ij'), eq('E', m(i, j), m(j, i)))
            cancel = quantify(values('ijk'), arity(eq('E', m(i, j), m(i, k)), eq('E', j, k)))
            return telescope([
                ('E', universe), addition, ('assoc', assoc), ('comm', comm), ('cancel', cancel),
                *values('aberq'), ('debit', eq('E', a, m(b, q))), ('closed', eq('E', m(a, e), m(b, r)))],
                eq('E', r, m(e, q)))
        if name == 'records':
            level, start, finish, out, pack, decode = map(op, ('level', 'start', 'finish', 'out', 'pack', 'decode'))

            def inputs(names, body):
                return quantify([(s, 'I') for s in names], body)

            initial = inputs(i, eq('E', level(start(i)), e))
            transfer = inputs(i, eq('E', level(finish(i)), m(level(start(i)), q)))
            reset = inputs(i, eq('S', out(i), pack(z, finish(i))))
            recover = inputs(i, eq('I', decode(out(i)), i))
            common = inputs(i, eq('E', level(finish(i)), m(e, q)))
            injective = inputs('ij', arity(eq('R', finish(i), finish(j)), eq('I', i, j)))
            return telescope([
                *types('IVRSE'), addition, ('level', arity('R', 'E')),
                ('start', arity('I', 'R')), ('finish', arity('I', 'R')), ('out', arity('I', 'S')),
                ('pack', arity('V', 'R', 'S')), ('decode', arity('S', 'I')), (z, 'V'), (e, 'E'), (q, 'E'),
                ('initial', initial), ('transfer', transfer), ('reset', reset), ('recover', recover),
                ('C', universe), ('use', arity(common, injective, 'C'))], 'C')
        raise ValueError(name)

    def order(name):
        """Two three-input tests, single-tick words and reversible cascades."""
        a, b, c, d, e, f, g, h = 'abcdefgh'
        i, j, k, t, u, v, x, y, z = 'ijktuvxyz'

        def eq(first, second, domain='X'):
            return 'id', domain, first, second

        if name in ('decode', 'injective'):
            enc, dec, forward, back = map(op, ('enc', 'dec', 'f', 'g'))
            args = [
                *((ty, universe) for ty in 'PQR'),
                ('enc', arity('P', 'Q')), ('dec', arity('Q', 'P')),
                ('f', arity('Q', 'R')), ('g', arity('R', 'Q')),
                ('first', quantify([(i, 'P')], eq(dec(enc(i)), i, 'P'))),
                ('second', quantify([(j, 'Q')], eq(back(forward(j)), j, 'Q'))),
                (x, 'P')]
            if name == 'decode':
                return telescope(args, eq(dec(back(forward(enc(x)))), x, 'P'))
            same = eq(forward(enc(x)), forward(enc(y)), 'R')
            return telescope([*args, (y, 'P'), ('same', same)], eq(x, y, 'P'))

        binary = arity('X', 'X', 'X')
        if name in ('ticks', 'words'):
            m, pred, pair, compare = map(op, ('m', 'M', 'p', 'D'))
            assoc = quantify(xs('ijk'), eq(m(m(i, j), k), m(i, m(j, k))))
            if name == 'ticks':
                def generated(end):
                    step = quantify(xs(i), arity(pred(i), pred(m(i, t))))
                    return quantify([('M', arity('X', universe))], arity(pred(z), step, pred(end)))

                return telescope([
                    ('X', universe), *xs('zt'), ('m', binary),
                    ('l', quantify(xs(i), eq(m(z, i), i))), ('r', quantify(xs(i), eq(m(i, z), i))),
                    ('assoc', assoc), *xs('xy'), ('first', generated(x)), ('second', generated(y))],
                    eq(m(x, y), m(y, x)))
            law = eq(compare(pair(i, j), pair(u, v)), pair(m(i, v), m(j, u)), 'P')
            p1, p2, p3, p4 = pair(a, b), pair(c, d), pair(e, f), pair(g, h)
            return telescope([
                ('X', universe), ('P', universe), ('m', binary),
                ('p', arity('X', 'X', 'P')), ('D', arity('P', 'P', 'P')), ('assoc', assoc),
                ('comm', quantify(xs('ij'), eq(m(i, j), m(j, i)))),
                ('compare', quantify(xs('ijuv'), law)), *xs('abcdefgh')],
                eq(compare(compare(p1, p2), compare(p3, p4)),
                   compare(compare(p1, p3), compare(p2, p4)), 'P'))

        sub = op('F')
        args = [('X', universe), (z, 'X'), ('F', binary),
                ('low', quantify(xs(i), eq(sub(i, z), i)))]
        dark = ('dark', quantify(xs(i), eq(sub(i, i), z)))

        def drift(a, b, c):
            return eq(sub(sub(a, c), sub(b, c)), sub(a, b))

        def commute(a, b, c):
            return eq(sub(sub(a, b), c), sub(sub(a, c), b))

        def square(a, b, c, d):
            return eq(sub(sub(a, b), sub(c, d)), sub(sub(a, c), sub(b, d)))

        common = ('drift', quantify(xs('ijk'), drift(i, j, k)))
        med = ('med', quantify(xs('ijuv'), square(i, j, u, v)))
        if name == 'restore':
            return telescope([*args, common, *xs('xt')], eq(sub(sub(x, t), sub(z, t)), x))
        if name == 'cancel_signal':
            return telescope([*args, common, *xs('xyt'), ('same', eq(sub(x, t), sub(y, t)))], eq(x, y))
        if name == 'cancel_reference':
            return telescope([*args, dark, common, *xs('xyt'), ('same', eq(sub(t, x), sub(t, y)))], eq(x, y))
        if name == 'interchange':
            return telescope([*args, common, ('commute', quantify(xs('ijk'), commute(i, j, k))),
                              *xs('abcd')], square(a, b, c, d))
        if name == 'drift':
            return telescope([*args, dark, med, *xs('xyt')], drift(x, y, t))
        if name == 'commute':
            return telescope([*args, med, *xs('xyt')], commute(x, y, t))
        raise ValueError(name)

    def phase(name):
        """Contact responses, inversion and the passive signed exchange."""
        i, j, k, t, u, v, w, x, y, z = 'ijktuvwxyz'
        a, low, high, pair, left, right = map(op, ('a', 'F', 'H', 'p', 'U', 'V'))
        step, neg, q, le = map(op, ('J', 'n', 'q', 'L'))

        def eq(first, second, domain='X'):
            return 'id', domain, first, second

        def law(symbol):
            return quantify(xs('ijuv'), eq(symbol(a(i, u), a(j, v)),
                                            a(symbol(i, j), symbol(u, v))))

        binary = arity('X', 'X', 'X')
        carrier = [('X', universe), (z, 'X'), ('a', binary)]
        idle = [('l', quantify(xs(t), eq(a(z, t), t))),
                ('r', quantify(xs(t), eq(a(t, z), t)))]
        common = [('H', binary)]
        response = [('F', binary)]
        low_axis = ('low', quantify(xs(t), eq(low(t, z), t)))
        dark = ('dark', quantify(xs(t), eq(low(t, t), z)))
        if name in ('reflect', 'through', 'idle', 'compare', 'batch', 'recover'):
            def inv(arg):
                return low(z, arg)

            def batch(first, second):
                return low(first, inv(second))

            primitive = [('X', universe), (z, 'X'), *response]
            med = ('med', quantify(xs('ijuv'), eq(low(low(i, j), low(u, v)),
                                                  low(low(i, u), low(j, v)))))
            if name == 'reflect':
                return telescope([*primitive, low_axis, dark, med, (x, 'X')], eq(inv(inv(x)), x))
            if name == 'through':
                return telescope([*primitive, dark, med, *xs('xy')], eq(inv(low(x, y)), low(inv(x), inv(y))))
            if name == 'idle':
                return telescope([*primitive, low_axis, (x, 'X')], eq(batch(x, z), x))
            if name == 'recover':
                diff = ('diff', quantify(xs('ij'), eq(low(i, j), a(i, inv(j)))))
                return telescope([*primitive, ('a', binary), *xs('xy'), diff,
                                  ('rev', eq(inv(inv(y)), y))], eq(batch(x, y), a(x, y)))
            outer = low if name == 'compare' else batch
            return telescope([*primitive, dark, med, *xs('xyuv')],
                             eq(outer(batch(x, u), batch(y, v)), batch(outer(x, y), outer(u, v))))
        join = ('join', law(low))
        pool = ('pool', law(high))
        if name in ('compensate', 'common'):
            front = [*carrier, *response, *common, *idle, join]
            silent = ('dark', eq(low(high(y, z), low(y, z)), z))
            if name == 'compensate':
                return telescope([
                    *front, low_axis, *xs('xy'), ('high', eq(high(y, z), y)), silent],
                    eq(a(y, low(x, y)), x))
            return telescope([
                *front, pool, low_axis, ('high', quantify(xs(t), eq(high(t, z), t))),
                *xs('xy'), silent, ('twin', eq(high(high(y, z), low(y, z)), a(y, y)))],
                eq(high(x, y), a(x, y)))
        if name in ('swap', 'assoc'):
            shared = ('shared', quantify(xs('ij'), eq(high(i, j), a(i, j))))
            args = [*carrier, *common, *idle, pool, shared, *xs('xy')]
            if name == 'swap':
                return telescope(args, eq(a(x, y), a(y, x)))
            return telescope([*args, (w, 'X')], eq(a(a(x, y), w), a(x, a(y, w))))

        args = [*carrier, *response, *idle, join]
        if name == 'difference':
            return telescope([*args, low_axis, *xs('xy')], eq(low(x, y), a(x, low(z, y))))
        if name == 'reverse':
            return telescope([*args, low_axis, dark, (y, 'X'), ('undo', eq(a(y, low(z, y)), z))],
                             eq(low(z, low(z, y)), y))

        pack = ('p', arity('X', 'X', 'Y'))
        if name == 'word':
            update = arity('Y', 'Y')
            first = eq(left(pair(i, j)), pair(low(i, j), j), 'Y')
            second = eq(right(pair(i, j)), pair(i, a(j, i)), 'Y')
            return telescope([
                *args, dark, ('Y', universe), pack, ('U', update), ('V', update),
                ('first', quantify(xs('ij'), first)), ('second', quantify(xs('ij'), second)),
                *xs('xy'), ('undo', eq(a(y, low(x, y)), x))],
                eq(left(right(left(pair(x, y)))), pair(low(z, y), x), 'Y'))
        if name == 'passive':
            def ords(names, value):
                return quantify([(s, 'R') for s in names], value)

            trans = ords('ijk', arity(le(i, j), le(j, k), le(i, k)))
            anti = ords('ij', arity(le(i, j), le(j, i), eq(i, j, 'R')))
            turn = quantify(xs('ij'), eq(step(pair(i, j)), pair(neg(j), i), 'Y'))
            passive = quantify(xs('ij'), le(q(step(pair(i, j))), q(pair(i, j))))
            return telescope([
                ('X', universe), ('Y', universe), ('R', universe), pack,
                ('n', arity('X', 'X')), ('J', arity('Y', 'Y')),
                ('q', arity('Y', 'R')), ('L', arity('R', 'R', universe)), ('turn', turn),
                ('twice', quantify(xs(i), eq(neg(neg(i)), i))), ('passive', passive),
                ('trans', trans), ('anti', anti), *xs('xy')],
                eq(q(step(pair(x, y))), q(pair(x, y)), 'R'))
        raise ValueError(name)

    def branch(name):
        """Phase update, generated runs and rotation of conditional counts."""
        a, b, e, i, j, n, r, t, x, y, z = 'abeijnrtxyz'
        phase, flip, emit, act, step, succ, run, add, total, end, hits, left, right, pred = map(
            op, ('J', 's', 'b', 'act', 'd', 'succ', 'u', 'k', 'c', 'U', 'F', 'P', 'Q', 'M'))

        def eq(domain, l, r):
            return 'id', domain, l, r

        def types(names):
            return [(v, universe) for v in names]

        def each(statement):
            return quantify(xs(i), statement)

        def recur(statement):
            return quantify([(t, 'N'), (i, 'X')], statement)

        mirror = ('J', arity('X', 'X'))
        advance = ('d', arity('X', 'X'))
        transfer = ('transfer', each(eq('X', step(phase(i)), phase(step(i)))))
        increment = ('k', arity('R', 'X', 'R'))
        if name == 'cycle':
            commute = each(eq('X', end(step(i)), step(end(i))))
            window = each(eq('R', add(hits(step(i)), i), add(hits(i), end(i))))
            cancel = quantify([(a, 'R'), (b, 'R'), (i, 'X')],
                              arity(eq('R', add(a, i), add(b, i)), eq('R', a, b)))
            reach = quantify([(j, 'X'), ('M', arity('X', universe))],
                             arity(pred(x), each(arity(pred(i), pred(step(i)))), pred(j)))
            return telescope([
                *types('XR'), advance, ('U', arity('X', 'X')), increment, ('F', arity('X', 'R')),
                ('commute', commute), ('window', window), ('cancel', cancel), (x, 'X'),
                ('back', eq('X', end(x), x)), ('reach', reach), (y, 'X')], eq('R', hits(y), hits(x)))

        steps = quantify([('M', arity('N', universe))], arity(
            pred(z), quantify([(t, 'N')], arity(pred(t), pred(succ(t)))), pred(n)))
        length = [(z, 'N'), ('succ', arity('N', 'N'))]
        generated = [(n, 'N'), ('steps', steps), (x, 'X')]
        endpoint = ('u', arity('N', 'X', 'X'))
        equations = [('zero', each(eq('X', run(z, i), i))),
                     ('step', recur(eq('X', run(succ(t), i), run(t, step(i)))))]
        if name in ('fixed', 'update', 'emit'):
            args = [*types('XAN' if name == 'emit' else 'XA'), mirror, ('s', arity('A', 'A')),
                    ('b', arity('X', 'A'))]
            if name == 'fixed':
                gap = arity(eq('A', emit(x), flip(emit(x))), 'Void')
                return telescope([*args, (x, 'X'), ('emit', eq('A', emit(phase(x)), flip(emit(x)))),
                                  ('Void', universe), ('apart', gap), ('same', eq('X', phase(x), x))], 'Void')
            event = ('emit', each(eq('A', emit(phase(i)), flip(emit(i)))))
            if name == 'update':
                move = quantify([(a, 'A'), (i, 'X')], eq('X', act(flip(a), phase(i)), phase(act(a, i))))
                return telescope([*args, ('act', arity('A', 'X', 'X')), event, ('transfer', move), (x, 'X')],
                                 eq('X', act(emit(phase(x)), phase(x)), phase(act(emit(x), x))))
            use = arity(eq('X', run(n, phase(x)), phase(run(n, x))),
                        eq('A', emit(run(n, phase(x))), flip(emit(run(n, x)))), 'C')
            return telescope([*args, advance, *length, endpoint, event, transfer, *equations, *generated,
                              ('C', universe), ('use', use)], 'C')

        tally = arity('N', 'X', 'R')
        start = [*types('XRN'), advance]
        if name == 'window':
            swap = quantify([(r, 'R'), *xs('ij')], eq('R', add(add(r, i), j), add(add(r, j), i)))
            count = recur(eq('R', total(succ(t), i), add(total(t, step(i)), i)))
            return telescope([
                *start, *length, endpoint, (e, 'R'), increment, ('c', tally), ('swap', swap),
                *equations, ('empty', each(eq('R', total(z, i), e))), ('count', count), *generated],
                eq('R', add(total(n, step(x)), x), add(total(n, x), run(n, x))))
        if name == 'balance':
            count = recur(eq('R', left(succ(t), i), add(left(t, step(i)), i)))
            other = recur(eq('R', right(succ(t), i), add(right(t, step(i)), phase(i))))
            return telescope([
                *start, mirror, *length, (e, 'R'), increment, ('P', tally), ('Q', tally), transfer,
                ('left', each(eq('R', left(z, i), e))), ('right', each(eq('R', right(z, i), e))),
                ('count', count), ('other', other), *generated,
                ('shift', eq('R', left(n, phase(x)), left(n, x)))], eq('R', right(n, x), left(n, x)))
        raise ValueError(name)

    def symmetry(name):
        """Command exchange, execution from a pair and tests after a prefix."""
        a, e, i, j, p, t, u, v, w, x, y, z = 'aeijptuvwxyz'
        cons, cat, flip, reflect, read, update, ev, pred = map(
            op, ('cons', 'm', 's', 'S', 'F', 'f', 'ev', 'M'))

        def eq(domain, left, right):
            return 'id', domain, left, right

        def types(names):
            return [(n, universe) for n in names]

        def words(names, body):
            return quantify([(n, 'W') for n in names], body)

        join = ('m', arity('W', 'W', 'W'))
        exchange = ('S', arity('W', 'W'))
        evaluate = ('ev', arity('W', 'X', 'X', 'R'))
        if name in ('word', 'pair', 'run'):
            args = [*types('AW' if name == 'word' else 'AWXR'), (e, 'W'), ('cons', arity('A', 'W', 'W'))]
            if name != 'pair':
                args.append(join)
            args.append(('s', arity('A', 'A')))
            if name != 'run':
                args.append(exchange)
            if name != 'word':
                args.extend([('f', arity('A', 'X', 'X', 'X')), evaluate])
            front = [(a, 'A'), (t, 'W')]
            if name != 'run':
                twice = quantify([(a, 'A')], eq('A', flip(flip(a)), a))
                letter = quantify(front, eq('W', reflect(cons(a, t)), cons(flip(a), reflect(t))))
                args.extend([('twice', twice), ('empty', eq('W', reflect(e), e)), ('letter', letter)])
            if name != 'pair':
                push = quantify([*front, (p, 'W')], eq('W', cat(cons(a, t), p), cons(a, cat(t, p))))
                args.extend([('unit', words(p, eq('W', cat(e, p), p))), ('push', push)])
            if name == 'pair':
                args.append(('read', quantify(xs('ij'), eq('R', ev(e, i, j), ev(e, j, i)))))
            if name != 'word':
                inputs = [*front, *xs('ij')]
                pair = (update(a, i, j), update(flip(a), j, i))
                args.append(('step', quantify(inputs, eq('R', ev(cons(a, t), i, j), ev(t, *pair)))))
            if name == 'run':
                prepend = quantify(inputs, arity(pred(t, *pair), pred(cons(a, t), i, j)))
                run = quantify([('M', arity('W', 'X', 'X', universe))],
                               arity(pred(e, x, y), prepend, pred(u, z, z)))
                return telescope([*args, *xs('zxy'), (u, 'W'), ('run', run), (v, 'W')],
                                 eq('R', ev(cat(u, v), z, z), ev(v, x, y)))
            word = quantify([('M', arity('W', universe))], arity(
                pred(e), quantify(front, arity(pred(t), pred(cons(a, t)))), pred(w)))
            args.extend([(w, 'W'), ('word', word)])
            if name == 'pair':
                return telescope([*args, *xs('xy')], eq('R', ev(reflect(w), x, y), ev(w, y, x)))
            concat = words(p, eq('W', reflect(cat(w, p)), cat(reflect(w), reflect(p))))
            use = arity(eq('W', reflect(reflect(w)), w), concat, 'C')
            return telescope([*args, ('C', universe), ('use', use)], 'C')
        if name in ('transport', 'retained'):
            args = [*types('WR'), join, exchange, ('F', arity('W', 'R'))]
            direct = read(cat(u, v))
            mirror = read(cat(u, reflect(v)))
            other = read(cat(reflect(u), v))
            transport = eq('R', mirror, other)
            if name == 'transport':
                twice = words(i, eq('W', reflect(reflect(i)), i))
                concat = words('ij', eq('W', reflect(cat(i, j)), cat(reflect(i), reflect(j))))
                keep = words(i, eq('R', read(reflect(i)), read(i)))
                return telescope([*args, ('twice', twice), ('concat', concat), ('keep', keep),
                                  (u, 'W'), (v, 'W')], transport)
            retained = words(v, eq('R', direct, mirror))
            indistinguishable = words(v, eq('R', direct, other))
            use = arity(arity(retained, indistinguishable), arity(indistinguishable, retained), 'C')
            return telescope([*args, (u, 'W'), ('transport', words(v, transport)),
                              ('C', universe), ('use', use)], 'C')
        if name == 'break':
            run = words(t, eq('R', ev(cat(u, t), z, z), ev(t, x, y)))
            swap = eq('R', ev(reflect(v), x, y), ev(v, y, x))
            local = arity(eq('R', ev(v, x, y), ev(v, y, x)), 'Void')
            whole = arity(eq('R', ev(cat(u, v), z, z), ev(cat(u, reflect(v)), z, z)), 'Void')
            use = arity(arity(local, whole), arity(whole, local), 'C')
            return telescope([*types('WXR'), join, exchange, evaluate, *xs('zxy'), (u, 'W'), (v, 'W'),
                              ('run', run), ('swap', swap), ('Void', universe), ('C', universe),
                              ('use', use)], 'C')
        raise ValueError(name)

    def geometry(name):
        """Observable programs, identification on fibres, and response under reflection."""
        i, j, k, a, b, c, p, q, o, x, y, z = 'ijkabcpqoxyz'

        def eq(domain, left, right):
            return 'id', domain, left, right

        def types(names):
            return [(n, universe) for n in names]

        def over(domain, names, body):
            return quantify([(n, domain) for n in names], body)

        if name == 'program':
            step, seed, ev, pre, join, follow, merge, choose, link, pred = map(
                op, ('step', 'seed', 'ev', 'pre', 'join', 'follow', 'merge', 'choose', 'R', 'M'))
            stable = quantify([(a, 'A'), *xs('ij')], arity(link(i, j), link(step(a, i), step(a, j))))
            seen = quantify([(o, 'O'), *xs('ij')], arity(
                link(i, j), eq('V', ev(seed(o), i), ev(seed(o), j))))
            ap = [(a, 'A'), (p, 'T')]
            kpq = [(k, 'K'), (p, 'T'), (q, 'T')]
            before = quantify([*ap, (i, 'X')], eq('V', ev(pre(a, p), i), ev(p, step(a, i))))
            together = quantify([*kpq, (i, 'X')], eq(
                'V', ev(join(k, p, q), i), merge(k, ev(p, i), ev(q, i))))
            branch = quantify([*kpq, (i, 'X')], eq(
                'V', ev(follow(k, p, q), i), ev(q, step(choose(k, ev(p, i)), i))))
            generated = over(arity('T', universe), ['M'], arity(
                over('O', o, pred(seed(o))),
                quantify(ap, arity(pred(p), pred(pre(a, p)))),
                quantify(kpq, arity(pred(p), pred(q), pred(join(k, p, q)))),
                quantify(kpq, arity(pred(p), pred(q), pred(follow(k, p, q)))), pred('t')))
            return telescope([
                *types('XAOTVK'), ('R', rel), ('step', arity('A', 'X', 'X')), ('seed', arity('O', 'T')),
                ('ev', arity('T', 'X', 'V')), ('pre', arity('A', 'T', 'T')),
                ('join', arity('K', 'T', 'T', 'T')), ('follow', arity('K', 'T', 'T', 'T')),
                ('merge', arity('K', 'V', 'V', 'V')), ('choose', arity('K', 'V', 'A')),
                ('stable', stable), ('seen', seen), ('before', before), ('together', together),
                ('branch', branch), ('t', 'T'), ('generated', generated), *xs('xy'), ('same', link(x, y))],
                eq('V', ev('t', x), ev('t', y)))
        if name in ('conflict', 'section'):
            key, val, rep, decode, d, f = map(op, ('key', 'value', 'rep', 'decode', 'd', 'f'))
            args = [*types('XKY'), ('key', arity('X', 'K')), ('value', arity('X', 'Y'))]
            decoder = arity('K', 'Y')
            if name == 'conflict':
                return telescope([
                    *args, *xs('xy'), ('same', eq('K', key(x), key(y))), ('Void', universe),
                    ('apart', arity(eq('Y', val(x), val(y)), 'Void')), ('decode', decoder),
                    ('left', eq('Y', decode(key(x)), val(x))), ('right', eq('Y', decode(key(y)), val(y)))],
                    'Void')
            covered = quantify(xs(i), eq('K', key(rep(key(i))), key(i)))
            constant = quantify(xs('ij'), arity(eq('K', key(i), key(j)), eq('Y', val(i), val(j))))
            exact = quantify(xs(i), eq('Y', d(key(i)), val(i)))
            unique = quantify([('f', decoder), (i, 'X')], arity(
                eq('Y', f(key(i)), val(i)), eq('Y', f(key(i)), d(key(i)))))
            use = over(decoder, ['d'], arity(exact, unique, 'C'))
            return telescope([*args, ('rep', arity('K', 'X')), ('covered', covered), ('constant', constant),
                              ('C', universe), ('use', use)], 'C')
        if name in ('mirror', 'null'):
            m, raw, pair, defect, transform = map(op, ('m', 'q', 'B', 'defect', 'S'))
            args = [*types('WR'), ('m', arity('W', 'W', 'W')), ('q', arity('W', 'R')),
                    ('B', arity('W', 'W', 'R')), ('defect', arity('R', 'R', 'R', 'R')),
                    ('S', arity('W', 'W'))]
            polar = over('W', 'ij', eq('R', pair(i, j), defect(raw(m(i, j)), raw(i), raw(j))))
            transport = over('W', 'ij', eq('W', m(transform(i), transform(j)), transform(m(i, j))))
            keep = over('W', i, eq('R', raw(transform(i)), raw(i)))
            symmetry = [('polar', polar), ('transport', transport), ('keep', keep)]
            probes = [*((n, 'W') for n in 'xyz'),
                      ('fixed', eq('W', transform(x), x)), ('sent', eq('W', transform(y), z))]
            if name == 'mirror':
                return telescope([*args, *symmetry, *probes], eq('R', pair(x, z), pair(x, y)))
            add, neg = map(op, ('add', 'neg'))
            neutral = over('R', a, eq('R', defect(a, a, 'zero'), 'zero'))
            total = over('W', 'ijk', eq('R', pair(i, m(j, k)), add(pair(i, j), pair(i, k))))
            inverse = over('R', a, eq('R', add(a, neg(a)), 'zero'))
            cancel = over('R', 'abc', arity(eq('R', add(a, b), add(a, c)), eq('R', b, c)))
            unique = over('R', a, arity(eq('R', a, neg(a)), eq('R', a, 'zero')))
            value = pair(x, y)
            use = arity(eq('R', value, neg(value)), arity(unique, eq('R', value, 'zero')), 'C')
            return telescope([
                *args, ('add', arity('R', 'R', 'R')), ('neg', arity('R', 'R')), ('zero', 'R'),
                *symmetry, ('neutral', neutral), ('sum', total), ('inverse', inverse), ('cancel', cancel),
                *probes, ('empty', eq('R', raw(m(y, z)), 'zero')),
                ('restore', eq('R', raw(m(x, m(y, z))), raw(x))), ('C', universe), ('use', use)], 'C')
        raise ValueError(name)

    def selection(name):
        """Induction principles for joint generation and single-tree selection."""
        i, u, v, x, y, r = 'iuvxyr'
        s, t, a, b = 'stab'
        leaf, node, seed, act, ev, pred = map(op, ('leaf', 'node', 'seed', 'act', 'ev', 'M'))

        def eq(domain, left, right):
            return 'id', domain, left, right

        def over(domain, names, body):
            return quantify([(n, domain) for n in names], body)

        def binary(domain):
            return arity(domain, domain, domain)

        def types(names):
            return [(n, universe) for n in names]

        def tree(carrier, var, join, end):
            return over(arity(carrier, universe), ['M'], arity(
                over('I', i, pred(var(i))),
                over(carrier, 'uv', arity(pred(u), pred(v), pred(join(u, v)))), pred(end)))

        syntax = [('leaf', arity('I', 'T')), ('node', binary('T'))]
        if name == 'graph':
            start, pair, p, q = map(op, ('start', 'pair', 'p', 'q'))
            return telescope([
                *types('ITXW'), *syntax, ('seed', arity('I', 'X')), ('act', binary('X')),
                ('start', arity('I', 'W')), ('pair', binary('W')), ('p', arity('W', 'T')),
                ('q', arity('W', 'X')), ('ev', arity('T', 'X')),
                ('first', over('I', i, eq('T', p(start(i)), leaf(i)))),
                ('second', over('I', i, eq('X', q(start(i)), seed(i)))),
                ('fst', over('W', 'uv', eq('T', p(pair(u, v)), node(p(u), p(v))))),
                ('snd', over('W', 'uv', eq('X', q(pair(u, v)), act(q(u), q(v))))),
                ('init', over('I', i, eq('X', ev(leaf(i)), seed(i)))),
                ('step', over('T', 'st', eq('X', ev(node(s, t)), act(ev(s), ev(t))))),
                ('z', 'W'), ('generated', tree('W', start, pair, 'z'))], eq('X', q('z'), ev(p('z'))))
        if name == 'uniform':
            carrier, chosen, p, q = map(op, ('X', 'chosen', 'p', 'q'))
            domain = carrier(r)

            def family(body):
                return over('A', r, body)

            base = over('I', i, eq(domain, ev(r, leaf(i)), seed(r, i)))
            step = over('T', 'uv', eq(domain, ev(r, node(u, v)), act(r, ev(r, u), ev(r, v))))
            combine = over('T', 'uv', over(domain, 'xy', arity(
                pred(u, x), pred(v, y), pred(node(u, v), act(r, x, y)))))
            joint = over(arity('T', domain, universe), ['M'], arity(
                over('I', i, pred(leaf(i), seed(r, i))), combine, pred(p(r), q(r))))
            return telescope([
                *types('ITA'), ('X', arity('A', universe)), *syntax,
                ('seed', family(arity('I', domain))), ('act', family(binary(domain))),
                ('ev', family(arity('T', domain))), ('init', family(base)), ('step', family(step)),
                ('t', 'T'), ('chosen', family(domain)), ('p', arity('A', 'T')), ('q', family(domain)),
                ('left', family(eq('T', p(r), t))), ('right', family(eq(domain, q(r), chosen(r)))),
                ('joint', family(joint)), ('k', 'A')], eq(carrier('k'), chosen('k'), ev('k', t)))
        f, g = map(op, 'fg')
        if name == 'transport':
            first, second, link = map(op, 'abR')
            left = over('T', 'uv', eq('X', f(node(u, v)), first(f(u), f(v))))
            right = over('T', 'uv', eq('Y', g(node(u, v)), second(g(u), g(v))))
            base = over('I', i, link(f(leaf(i)), g(leaf(i))))
            closed = quantify([(x, 'X'), (y, 'Y'), ('p', 'X'), ('q', 'Y')], arity(
                link(x, y), link('p', 'q'), link(first(x, 'p'), second(y, 'q'))))
            return telescope([
                *types('ITXY'), *syntax, (a, binary('X')), (b, binary('Y')), ('f', arity('T', 'X')),
                ('g', arity('T', 'Y')), ('R', arity('X', 'Y', universe)), ('left', left),
                ('right', right), ('base', base), ('closed', closed), (t, 'T'),
                ('tree', tree('T', leaf, node, t))], link(f(t), g(t)))
        if name == 'unique':
            return telescope([
                *types('IT'), *syntax, ('ev', arity('T', 'T')),
                ('init', over('I', i, eq('T', ev(leaf(i)), leaf(i)))),
                ('step', over('T', 'uv', eq('T', ev(node(u, v)), node(ev(u), ev(v))))),
                (s, 'T'), (t, 'T'), ('first', tree('T', leaf, node, s)),
                ('second', tree('T', leaf, node, t)), ('same', eq('T', ev(s), ev(t)))],
                eq('T', s, t))
        combine = quantify(xs('uvxy'), arity(pred(u, v), pred(x, y), pred(act(u, x), act(v, y))))
        if name == 'diagonal':
            mark, join = map(op, ('mark', 'combine'))
            agree = over('I', i, eq('Y', mark(f(i)), mark(g(i))))
            factor = quantify(xs('uv'), eq('Y', mark(act(u, v)), join(mark(u), mark(v))))
            joint = over(rel, ['M'], arity(over('I', i, pred(f(i), g(i))), combine, pred(a, b)))
            return telescope([
                *types('IXY'), ('f', arity('I', 'X')), ('g', arity('I', 'X')), ('act', binary('X')),
                ('mark', arity('X', 'Y')), ('combine', binary('Y')), ('agree', agree), ('factor', factor),
                *xs('ab'), ('joint', joint)], eq('Y', mark(a), mark(b)))
        if name == 'rectangle':
            supp = op('S')
            rectangle = quantify([*xs('ab'), ('M', rel)], arity(
                supp(a), supp(b), over('I', i, pred(seed(i), seed(i))), combine, pred(a, b)))
            return telescope([
                *types('IX'), ('seed', arity('I', 'X')), ('act', binary('X')), ('S', arity('X', universe)),
                ('rectangle', rectangle), *xs('st'), ('first', supp(s)), ('second', supp(t))],
                eq('X', s, t))
        m, splice = map(op, 'mr')
        if name == 'successor':
            p, q, d, advance, join = map(op, ('P', 'q', 'd', 'next', 'combine'))
            merge = quantify(xs('ijk'), arity(p(i, j), p(i, k), eq('Y', q(j), q(k))))
            project = quantify(xs('ij'), eq('Y', q(m(i, j)), join(q(i), q(j))))
            pair = quantify(xs('ij'), over('Y', 'uv', arity(
                pred(i, u), pred(j, v), pred(m(i, j), join(u, v)))))
            step = quantify([*xs('ij'), (u, 'Y')], arity(
                pred(i, u), p(i, j), pred(j, advance(u))))
            mixed = over(arity('X', 'Y', universe), ['M'], arity(
                quantify(xs(i), pred(i, q(i))), pair, step, pred(x, y)))
            return telescope([
                *types('XY'), ('P', rel), ('q', arity('X', 'Y')), ('d', arity('X', 'X')),
                ('next', arity('Y', 'Y')), ('m', binary('X')), ('combine', binary('Y')),
                ('baseline', quantify(xs(i), p(i, d(i)))),
                ('advance', quantify(xs(i), eq('Y', advance(q(i)), q(d(i))))),
                ('merge', merge), ('project', project), (x, 'X'), (y, 'Y'), ('mixed', mixed)],
                eq('Y', y, q(x)))
        c, e = 'ce'
        exchange = eq('X', m(splice(a, b), splice(c, e)), splice(m(a, c), m(b, e)))
        if name == 'splice':
            left, right = map(op, 'ld')

            def stable(domain, coord):
                return quantify(xs('ijuv'), arity(
                    eq(domain, coord(i), coord(j)), eq(domain, coord(u), coord(v)),
                    eq(domain, coord(m(i, u)), coord(m(j, v)))))

            separate = quantify(xs('ij'), arity(
                eq('L', left(i), left(j)), eq('D', right(i), right(j)), eq('X', i, j)))
            rectangle = eq('X', splice(splice(a, b), splice(c, e)), splice(a, e))
            use = arity(eq('X', splice(x, x), x), rectangle, exchange, 'K')
            return telescope([
                *types('XLD'), ('l', arity('X', 'L')), ('d', arity('X', 'D')),
                ('m', binary('X')), ('r', binary('X')), ('separate', separate),
                ('left', quantify(xs('ij'), eq('L', left(splice(i, j)), left(i)))),
                ('right', quantify(xs('ij'), eq('D', right(splice(i, j)), right(j)))),
                ('stableL', stable('L', left)), ('stableD', stable('D', right)),
                *xs('xabce'), ('K', universe), ('use', use)], 'K')
        if name == 'factors':
            h = op('h')

            def value(eval_tree):
                return over('T', 'uv', eq('X', eval_tree(node(u, v)), m(eval_tree(u), eval_tree(v))))

            def factors_at(term):
                return eq('X', h(term), splice(f(term), g(term)))

            return telescope([
                *types('ITX'), *syntax, ('m', binary('X')), ('r', binary('X')),
                *((n, arity('T', 'X')) for n in 'fgh'), ('exchange', quantify(xs('abce'), exchange)),
                ('left', value(f)), ('right', value(g)), ('both', value(h)),
                ('base', over('I', i, factors_at(leaf(i)))), (t, 'T'),
                ('tree', tree('T', leaf, node, t))], factors_at(t))
        raise ValueError(name)

    def composition(name):
        """Ground equation closure, lift of classes and obstruction to a record."""
        i, j, k, l, z = 'ijklz'
        x, y, a, b, u, v = 'xyabuv'

        def eq(domain, left, right):
            return 'id', domain, left, right

        def over(domain, names, body):
            return quantify([(n, domain) for n in names], body)

        def binary(domain):
            return arity(domain, domain, domain)

        node = op('node')
        if name == 'derivation':
            act, val, seed, c = map(op, ('act', 'val', 'E', 'C'))
            ts = [('T', universe), ('X', universe), ('node', binary('T')),
                  ('act', binary('X')), ('val', arity('T', 'X')), ('E', arity('T', 'T', universe))]
            computes = over('T', 'ij', eq('X', val(node(i, j)), act(val(i), val(j))))
            premise = over('T', 'ij', arity(seed(i, j), eq('X', val(i), val(j))))
            rules = [
                over('T', 'ij', arity(seed(i, j), c(i, j))),
                over('T', 'i', c(i, i)),
                over('T', 'ij', arity(c(i, j), c(j, i))),
                over('T', 'ijk', arity(c(i, j), c(j, k), c(i, k))),
                over('T', 'ijkl', arity(c(i, j), c(k, l), c(node(i, k), node(j, l))))]
            fold = over(arity('T', 'T', universe), ['C'], arity(*rules, c('s', 't')))
            return telescope([*ts, ('computes', computes), ('premise', premise), ('s', 'T'),
                              ('t', 'T'), ('derive', fold)], eq('X', val('s'), val('t')))
        if name == 'embedding':
            leaf, first, second, f, g, embed, pred = map(op, ('leaf', a, b, 'f', 'g', 'embed', 'M'))
            small = over('T', 'ij', eq('X', f(node(i, j)), first(f(i), f(j))))
            large = over('T', 'ij', eq('Y', g(node(i, j)), second(g(i), g(j))))
            morph = quantify(xs('xy'), eq('Y', embed(first(x, y)), second(embed(x), embed(y))))
            base = over('I', 'i', eq('Y', g(leaf(i)), embed(f(leaf(i)))))
            fold = over(arity('T', universe), ['M'], arity(
                over('I', 'i', pred(leaf(i))),
                over('T', 'ij', arity(pred(i), pred(j), pred(node(i, j)))), pred('t')))
            return telescope([*((s, universe) for s in 'ITXY'), ('leaf', arity('I', 'T')),
                              ('node', binary('T')), (a, binary('X')), (b, binary('Y')),
                              ('f', arity('T', 'X')), ('g', arity('T', 'Y')),
                              ('embed', arity('X', 'Y')), ('small', small), ('large', large),
                              ('preserve', morph), ('base', base), ('t', 'T'), ('tree', fold)],
                             eq('Y', g('t'), embed(f('t'))))

        r, p, m, q, tick = map(op, ('R', 'P', 'm', 'q', 'tick'))
        if name in ('exclude', 'related'):
            sym = quantify(xs('ij'), arity(r(i, j), r(j, i)))
            trans = quantify(xs('ijk'), arity(r(i, j), r(j, k), r(i, k)))
            carry = quantify([*xs('ijk'), ('C', universe)], arity(
                r(i, j), p(i, k), quantify(xs(l), arity(p(j, l), r(k, l), 'C')), 'C'))
            args = [('X', universe), ('R', rel), ('P', rel)]
            if name == 'exclude':
                args.append(('Void', universe))
            args += [('sym', sym), ('trans', trans), ('carry', carry),
                     *xs('abxyu' if name == 'exclude' else 'abxyuv'),
                     ('ab', r(a, b)), ('xy', r(x, y))]
            if name == 'exclude':
                miss = quantify(xs(z), arity(p(y, z), r(b, z), 'Void'))
                return telescope([*args, ('allowed', p(x, u)), ('hit', r(a, u)), ('miss', miss)], 'Void')

            def good(target, start, end):
                refuse = quantify(xs(z), arity(p(start, z), r(target, z), 'C'))
                return over(universe, ['C'], arity(
                    arity(r(target, end), 'C'), arity(r(end, start), refuse, 'C'), 'C'))

            return telescope([*args, ('first', p(x, u)), ('second', p(y, v)),
                              ('left', good(a, x, u)), ('right', good(b, y, v))], r(u, v))
        allowed = quantify(xs('ij'), p(j, m(i, j)))
        direct = quantify(xs('ij'), arity(p(j, i), eq('X', m(i, j), i)))
        if name == 'lift':
            respect = quantify(xs('ijkl'), arity(r(i, j), r(k, l), r(m(i, k), m(j, l))))
            accept = quantify(xs(z), arity(p(y, z), r(a, z), 'C'))
            return telescope([('X', universe), ('R', rel), ('P', rel), ('m', binary('X')),
                              ('refl', quantify(xs(i), r(i, i))), ('allowed', allowed),
                              ('direct', direct), ('respect', respect), *xs('xya'),
                              ('xy', r(x, y)), ('target', p(x, a)), ('C', universe), ('accept', accept)],
                             'C')
        if name == 'obstacle':
            valid = quantify(xs('ij'), eq('Y', q(m(i, j)), tick(i, q(j))))
            absent = quantify(xs(z), arity(p(y, z), eq('Y', q(a), q(z)), 'Void'))
            return telescope([('X', universe), ('Y', universe), ('P', rel), ('m', binary('X')),
                              ('q', arity('X', 'Y')), ('tick', arity('X', 'Y', 'Y')),
                              ('allowed', allowed), ('direct', direct), ('valid', valid), *xs('xya'),
                              ('same', eq('Y', q(x), q(y))), ('target', p(x, a)),
                              ('Void', universe), ('absent', absent)], 'Void')
        raise ValueError(name)

    def response_switch(name):
        def eq(left, right):
            return 'id', 'R', left, right

        def pair(left, right):
            return quantify([(i, 'W'), (j, 'W')], eq(left, right))

        b, s, t, u, neg = map(op, ('B', 'S', 'T', 'U', 'neg'))

        def st(z):
            return s(t(z))

        def stu(z):
            return st(u(z))

        def adj(label):
            f = op(label)
            return 'adj' + label, pair(b(f(i), j), b(i, f(j)))

        def exchange(labels):
            f, g = map(op, labels)
            return 'swap' + labels, pair(b(f(g(i)), j), neg(b(g(f(i)), j)))

        def keep(label):
            f = op(label)
            return 'keep' + label, pair(b(f(i), f(j)), b(i, j))

        x, y = 'xy'
        probes = [(x, 'W'), (y, 'W')]
        args = [('W', universe), ('R', universe), ('B', arity('W', 'W', 'R')),
                ('S', arity('W', 'W')), ('T', arity('W', 'W'))]
        sign = ('neg', arity('R', 'R'))
        if name in ('transport', 'triple_skew', 'triple_square', 'central_s', 'central_t', 'central_u'):
            args.extend([('U', arity('W', 'W')), sign])
            if name == 'transport':
                return telescope([*args, adj('S'), exchange('TU'), *probes],
                                 eq(b(stu(x), y), neg(b(s(u(t(x))), y))))
            args.append(('undo', quantify([('r', 'R')], eq(neg(neg('r')), 'r'))))
            pairs = ('ST', 'SU', 'TU')
            if name.startswith('central_'):
                label = name[-1].upper()
                f = op(label)
                args.extend(adj(key) for key in ('S' if label == 'U' else 'ST'))
                args.extend(exchange(key) for key in pairs if label in key)
                return telescope([*args, *probes], eq(b(stu(f(x)), y), b(f(stu(x)), y)))
            args.extend(map(adj, 'STU'))
            args.extend(map(exchange, pairs))
            if name == 'triple_skew':
                return telescope([*args, *probes], eq(b(stu(x), y), neg(b(x, stu(y)))))
            return telescope([*args, *map(keep, 'STU'), *probes], eq(b(stu(stu(x)), y), neg(b(x, y))))
        if name == 'norm':
            return telescope([*args, keep('S'), keep('T'), (x, 'W')], eq(b(st(x), st(x)), b(x, x)))
        args.append(sign)
        if name == 'intervene':
            return telescope([*args, exchange('ST'), keep('T'), *probes],
                             eq(b(st(t(x)), t(y)), neg(b(st(x), y))))
        args.extend([adj('S'), adj('T'), exchange('ST')])
        if name == 'skew':
            return telescope([*args, *probes], eq(b(st(x), y), neg(b(x, st(y)))))
        if name == 'square':
            return telescope([*args, keep('S'), keep('T'), *probes], eq(b(st(st(x)), y), neg(b(x, y))))
        if name == 'orthogonal':
            fixed = quantify([('r', 'R')], arity(eq('r', neg('r')), eq('r', 'zero')))
            return telescope([*args, ('sym', pair(b(i, j), b(j, i))),
                              ('zero', 'R'), ('fixed', fixed), (x, 'W')], eq(b(st(x), x), 'zero'))
        raise ValueError(name)

    def response_splitter(name):
        def eq(left, right):
            return 'id', 'R', left, right

        def pair(left, right):
            return quantify([(i, 'W'), (j, 'W')], eq(left, right))

        def scalar(names, left, right):
            return quantify([(v, 'R') for v in names], eq(left, right))

        read, p, n, s, add, neg = map(op, ('B', 'P', 'N', 'S', 'add', 'neg'))
        x, y = 'xy'
        probes = [(x, 'W'), (y, 'W')]
        forms = [(f, arity('W', 'W', 'R')) for f in 'BPN']
        args = [('W', universe), ('R', universe), *forms, ('S', arity('W', 'W')),
                ('add', arity('R', 'R', 'R')), ('neg', arity('R', 'R')),
                ('split', pair(read(i, j), add(p(i, j), n(i, j)))),
                ('stable', pair(p(s(i), j), p(i, j))),
                ('reverse', pair(n(s(i), j), neg(n(i, j))))]
        if name == 'read':
            return telescope([*args, *probes], eq(read(s(x), y), add(p(x, y), neg(n(x, y)))))
        if name == 'double':
            a, b, c = 'abc'
            assoc = scalar('abc', add(add(a, b), c), add(a, add(b, c)))
            comm = scalar('ab', add(a, b), add(b, a))
            inverse = scalar(a, add(a, neg(a)), 'zero')
            unit = scalar(a, add(a, 'zero'), a)
            return telescope([*args, ('zero', 'R'), ('assoc', assoc), ('comm', comm),
                              ('inverse', inverse), ('unit', unit), *probes],
                             eq(add(p(x, y), p(x, y)), add(read(x, y), read(s(x), y))))
        args.extend([('symP', pair(p(i, j), p(j, i))), ('symN', pair(n(i, j), n(j, i)))])
        if name == 'adjoint':
            return telescope([*args, *probes], eq(read(s(x), y), read(x, s(y))))
        if name == 'preserve':
            undo = scalar('r', neg(neg('r')), 'r')
            return telescope([*args, ('undo', undo), *probes], eq(read(s(x), s(y)), read(x, y)))
        raise ValueError(name)

    def organize(name):
        def eq(left, right):
            return 'id', 'X', left, right

        def pointwise(effect, value):
            return quantify(xs(i), eq(app(effect, i), value))

        unary = arity('X', 'X')

        def maps(names):
            return [(key, unary) for key in names]

        a, b, s, t, u, v, x, y = 'abstuvxy'
        act, d, e, f, g, m, p, q, w = map(op, ('act', 'd', 'e', 'f', 'g', 'M', 'P', 'q', 'w'))

        def pair(first, last, value):
            return act(last, act(first, value))

        def orbit(pred, step, end, higher=False):
            level = {'Universe': {'Concrete': 1}} if higher else universe
            holds = op(pred)
            advance = quantify(xs(i), arity(holds(i), holds(step)))
            return quantify([(pred, arity('X', level))], arity(holds(t), advance, holds(end)))

        table = [('X', universe), ('act', arity('X', 'X', 'X'))]
        if name == 'scan':
            transport = quantify(xs('ijk'), eq(act(act(i, j), act(i, k)), act(i, act(j, k))))
            medial = quantify(xs('ijkh'), eq(act(act(i, j), act(k, h)), act(act(i, k), act(j, h))))
            flip = quantify(xs('ij'), eq(act(i, act(i, j)), j))
            once = pair(a, b, i)
            visit = orbit('M', pair(a, b, once), y, higher=True)
            reached = orbit('P', once, u)
            use = quantify(xs(u), arity(reached, eq(pair(t, u, t), y), 'T'))
            return telescope([*table, ('transport', transport), ('medial', medial), ('flip', flip),
                              *xs('abty'), ('visit', visit), ('T', universe), ('use', use)], 'T')

        family = arity(unary, universe)

        def seed(pred):
            return quantify(maps('f'), arity(pointwise('f', i), pred('f')))

        def extend(pred, controls, image):
            return quantify([*controls, *maps('fg')],
                            arity(pred('f'), pointwise('g', image), pred('g')))

        def program(result, *steps):
            return quantify([('M', family)], arity(seed(m), *steps, m(result)))

        if name == 'match':
            cross = quantify(xs('abi'), eq(d(pair(a, b, i)), pair(a, b, d(i))))
            word = program('w', extend(m, xs('ab'), pair(a, b, f(i))))
            return telescope([*table, *maps('d'), ('cross', cross), *maps('w'), ('word', word),
                              *xs('tux'), ('hit', eq(pair(t, u, t), w(t))),
                              ('visit', orbit('M', d(i), x))], eq(pair(t, u, x), w(x)))
        same = ('same', pointwise('q', w(i)))
        if name == 'replace':
            keep = quantify(maps('f'), m('f', 'f'))
            # Compose both subtrees in execution order.
            join = quantify(maps('fghkuv'), arity(m('f', 'g'), m('h', 'k'),
                            pointwise('u', app('h', f(i))), pointwise('v', app('k', g(i))), m(u, v)))
            tree = quantify([('M', arity(unary, unary, universe))],
                            arity(m('w', 'q'), keep, join, m('old', 'newer')))
            return telescope([('X', universe), *maps('wq'), same, *maps(['old', 'newer']),
                              ('tree', tree), *xs(x)], eq(app('newer', x), app('old', x)))

        bank = [('X', universe), ('K', universe), ('e', arity('K', 'X', 'X'))]
        index = [(s, 'K')]
        if name == 'expand':
            step = extend(m, index, e(s, f(i)))
            word = program('w', step)
            run = program('out', step, extend(m, [], q(f(i))))
            return telescope([*bank, *maps('wq'), same, ('word', word), ('out', unary),
                              ('program', run), ('P', family), ('seed', seed(p)),
                              ('add', extend(p, index, e(s, f(i)))), ('equal', extend(p, [], f(i)))],
                             p('out'))
        if name == 'need':
            idle = quantify([('T', universe)], arity(eq(t, y), 'T'))
            miss = quantify([*index, ('T', universe)], arity(eq(e(s, t), y), 'T'))
            one = quantify([*index, *maps('f')], arity(pointwise('f', e(s, i)), m('f')))
            choice = program('g', one, m('q'))
            return telescope([*bank, *maps('q'), *xs('ty'), ('idle', idle), ('miss', miss),
                              *maps('g'), ('choice', choice), ('hit', eq(g(t), y)), *xs(x)], eq(g(x), q(x)))
        raise ValueError(name)

    def retained(name):
        def eq(u, v):
            return 'id', 'X', u, v

        if name == 'relay':
            row = op('L')
            u, v, x = 'uvx'
            transport = quantify(xs('ijk'), eq(row(row(i, j), row(i, k)), row(i, row(j, k))))
            return telescope([('X', universe), ('L', arity('X', 'X', 'X')), ('law', transport),
                              *xs('uvx')], eq(row(row(row(v, u), v), row(row(v, u), x)), row(v, row(u, x))))
        if name in ('inverse', 'unique'):
            first, second = map(op, 'AB')
            a, x = 'ax'
            endo = arity('X', 'X')
            args = [('X', universe), ('A', endo), ('B', endo),
                    ('aa', quantify(xs(i), eq(first(first(i)), i))),
                    ('bb', quantify(xs(i), eq(second(second(i)), i))), (a, 'X')]
            if name == 'inverse':
                return telescope(args, eq(second(first(first(second(a)))), a))
            return telescope([*args, (x, 'X'), ('hit', eq(second(first(x)), a))], eq(x, first(second(a))))
        if name != 'orbit':
            raise ValueError(name)
        a, p, successor, f, r, motive = map(op, 'APsFRH')
        t, o, n, x = 'tonx'
        endo = arity('X', 'X')
        onto = quantify([(i, 'X'), ('V', universe)],
                        arity(quantify(xs(j), arity(eq(p(j), i), 'V')), 'V'))
        power = arity('N', 'X', 'X')
        ti = [(t, 'N'), (i, 'X')]
        every = quantify([(t, 'N')], motive(t))
        step = quantify([(t, 'N')], arity(motive(t), motive(successor(t))))
        induction = quantify([('H', arity('N', universe))], arity(motive(o), step, every))
        return telescope([('X', universe), ('A', endo), ('P', endo),
                          ('reverse', quantify(xs(i), eq(p(a(p(i))), a(i)))), ('onto', onto),
                          ('N', universe), (o, 'N'), ('s', arity('N', 'N')), ('F', power), ('R', power),
                          ('first', quantify(xs(i), eq(f(o, i), i))),
                          ('advance', quantify(ti, eq(f(successor(t), i), p(p(f(t, i)))))),
                          ('start', quantify(xs(i), eq(r(o, i), a(i)))),
                          ('carry', quantify(ti, eq(r(successor(t), p(i)), p(r(t, i))))),
                          ('steps', induction), (n, 'N'), (x, 'X')], eq(r(n, x), f(n, a(x))))

    def moving(name):
        def eq(l, r):
            return 'id', 'X', l, r

        def cancel(f):
            return quantify(xs('ij'), arity(eq(f(i), f(j)), eq(i, j)))

        p, b, actor, q = map(op, 'pbhq')
        endo = arity('X', 'X')
        x, y, a = 'xya'
        if name == 'fresh':
            return telescope([('X', universe), ('p', endo), ('q', endo),
                ('cp', cancel(p)), ('cq', cancel(q)), *xs('xya'),
                ('hit', eq(p(q(x)), a)), ('again', eq(p(q(y)), a))], eq(x, y))
        args = [('X', universe), *[(v, endo) for v in 'pbh'],
                ('transport', quantify(xs(i), eq(actor(p(i)), p(b(i)))))]
        if name == 'force':
            return telescope([*args, ('cancel', cancel(p)),
                ('step', quantify(xs(i), eq(actor(i), p(p(b(i)))))), *xs(x)], eq(p(b(p(x))), b(x)))
        onto = quantify([(i, 'X'), ('V', universe)],
                        arity(quantify(xs(j), arity(eq(p(j), i), 'V')), 'V'))
        return telescope([*args, ('onto', onto), ('rev', quantify(xs(i), eq(p(b(p(i))), b(i)))),
            *xs(x)], {'step': eq(actor(x), p(p(b(x)))), 'keep': eq(p(actor(p(x))), actor(x))}[name])

    def arrival(name):
        def eq(l, r, ty='X'):
            return 'id', ty, l, r

        if name == 'route':
            add = op('add')
            a, b, c, d, h = 'abcdh'
            return telescope([
                ('X', universe), ('add', arity('X', 'X', 'X')),
                ('assoc', quantify(xs('ijk'), eq(add(add(i, j), k), add(i, add(j, k))))),
                ('swap', quantify(xs('ij'), eq(add(i, j), add(j, i)))),
                *xs('abcdh'), ('via', eq(add(a, b), add(d, h)))], eq(add(add(a, b), c), add(add(d, c), h)))
        read = op('read')
        if name == 'merge':
            f, g = map(op, 'fg')
            return telescope([
                *[(t, universe) for t in 'MQA'], ('read', arity('M', 'Q', 'A')),
                ('f', arity('Q', 'A')), ('g', arity('Q', 'A')), ('r', 'M'), ('s', 'M'),
                ('same', eq('r', 's', 'M')),
                ('first', quantify([(i, 'Q')], eq(read('r', i), f(i), 'A'))),
                ('second', quantify([(i, 'Q')], eq(read('s', i), g(i), 'A'))), ('q', 'Q')],
                eq(f('q'), g('q'), 'A'))
        if name == 'writer':
            pick, code, goal = map(op, ('pick', 'code', 'goal'))
            return telescope([
                *[(t, universe) for t in 'XWQAM'], ('pick', arity('W', 'X')), ('code', arity('X', 'M')),
                ('read', arity('M', 'Q', 'A')), ('goal', arity('X', 'Q', 'A')),
                ('works', quantify([(i, 'X'), (j, 'Q')], eq(read(code(i), j), goal(i, j), 'A'))),
                ('x', 'X'), ('w', 'W'),
                ('agree', quantify([(j, 'Q')], eq(goal(pick('w'), j), goal('x', j), 'A'))), ('q', 'Q')],
                eq(read(code(pick('w')), 'q'), goal('x', 'q'), 'A'))
        raise ValueError(name)

    def shared(name):
        def eq(l, r, ty='X'):
            return 'id', ty, l, r

        if name == 'retains':
            rest, seen, decode = map(op, ('rest', 'seen', 'decode'))
            ij = [('i', 'I'), ('j', 'I')]
            return telescope([
                *[(z, universe) for z in 'IRY'], ('rest', arity('I', 'R')), ('seen', arity('I', 'Y')),
                ('decode', arity('R', 'Y', 'I')),
                ('read', quantify(ij[:1], eq(decode(rest(i), seen(i)), i, 'I'))),
                ('home', 'Y'), ('fixed', quantify(ij[:1], eq(seen(i), 'home', 'Y'))), *ij,
                ('same', eq(rest(i), rest(j), 'R'))], eq(i, j, 'I'))
        if name == 'context':
            t, f, g = map(op, 'tfg')
            return telescope([('X', universe), *[(z, arity('X', 'X')) for z in 'tfg'],
                ('cancel', quantify(xs('ij'), arity(eq(t(i), t(j)), eq(i, j)))),
                ('same', quantify(xs(i), eq(t(f(i)), t(g(i))))), *xs('x')], eq(f('x'), g('x')))
        add = op('add')
        a, b, c, d = 'abcd'
        args = [('X', universe), ('add', arity('X', 'X', 'X')),
                ('assoc', quantify(xs('ijk'), eq(add(add(i, j), k), add(i, add(j, k))))),
                ('swap', quantify(xs('ij'), eq(add(i, j), add(j, i))))]
        if name == 'balance':
            return telescope([*args, *xs('uvabh'), ('left', eq('u', add(a, h))),
                              ('right', eq('v', add(b, h)))], eq(add(a, 'v'), add(b, 'u')))
        if name == 'rectangle':
            return telescope([*args, *xs('abcd')], eq(add(add(a, b), add(c, d)), add(add(a, d), add(c, b))))
        raise ValueError(name)

    def response_return(name):
        endo = arity('X', 'X')
        a, b, c, d, f, p, r, t, u, v, w = map(op, 'abcdfprtuvw')
        x = 'x'

        def eq(l, right, ty='X'):
            return 'id', ty, l, right

        def base(ops):
            return [('X', universe)] + [(sym, endo) for sym in ops]

        def cancel(z):
            return quantify(xs('ij'), arity(eq(z(i), z(j)), eq(i, j)))

        def each(left, right):
            return quantify(xs(i), eq(left, right))

        if name == 'renewal':
            return telescope([
                *base('abcf'), ('cancel', cancel(b)), ('carry', each(c(b(i)), b(a(i)))),
                ('left', each(f(b(i)), b(f(i)))), ('right', each(f(c(i)), c(f(i)))),
                *xs(x)], eq(f(a(x)), a(f(x))))
        if name == 'power':
            witness = quantify(xs(j), arity(eq(t(j), i), 'P'))
            onto = quantify([*xs(i), ('P', universe)], arity(witness, 'P'))
            return telescope([
                *base('tpr'), ('onto', onto), ('shift', each(r(t(i)), t(p(i)))),
                ('slide', each(p(t(i)), t(p(i)))), *xs(x)], eq(r(x), p(x)))
        if name == 'cancel':
            return telescope([
                *base('tuvcd'), ('cancel', cancel(t)), ('left', each(c(t(i)), t(u(i)))),
                ('right', each(d(t(i)), t(v(i)))), ('same', each(c(i), d(i))),
                *xs(x)], eq(u(x), v(x)))
        if name == 'blind':
            return telescope([
                *base('tw'), ('step', cancel(t)), ('word', cancel(w)), *xs(x),
                ('one', eq(w(t(x)), x)), ('two', eq(w(t(t(x))), x))], eq(t(x), x))
        if name == 'slot':
            U, W = map(op, 'UW')
            ij = [('i', 'I'), ('j', 'I')]
            distinct = quantify(ij, arity(eq(U(i), U(j)), eq(i, j, 'I')))
            word = quantify([('m', 'M'), ('q', 'Q'), *xs('xy')], arity(
                eq(W('m', 'q', x), W('m', 'q', 'y')), eq(x, 'y')))
            return telescope([
                *[(z, universe) for z in 'IXMQ'], ('U', arity('I', 'X')),
                ('W', arity('M', 'Q', 'X', 'X')), ('state', distinct), ('word', word),
                ('c', arity('I', 'M')), ('d', arity('I', 'Q')), *xs('b'),
                ('hit', quantify(ij[:1], eq(W(c(i), d(i), U(i)), 'b'))), *ij,
                ('msg', eq(c(i), c(j), 'M')), ('check', eq(d(i), d(j), 'Q'))], eq(i, j, 'I'))
        if name == 'product':
            mul, s, g, step, P = map(op, ('mul', 's', 'g', 'h', 'P'))
            assoc = quantify(xs('ijk'), eq(mul(mul(i, j), k), mul(i, mul(j, k))))
            index = [('t', 'N')]
            advance = quantify(index, arity(P('t'), P(s('t'))))
            steps = quantify([('P', arity('N', universe))], arity(P('o'), advance, P('n')))

            def grow(z, factor):
                return quantify(index, eq(z(s('t')), mul(z('t'), factor('t'))))

            return telescope([
                ('X', universe), ('mul', arity('X', 'X', 'X')), ('assoc', assoc),
                ('N', universe), ('o', 'N'), ('s', arity('N', 'N')), ('n', 'N'), *xs('b'),
                *[(z, arity('N', 'X')) for z in 'uvgh'], ('start', eq(v('o'), mul('b', u('o')))),
                ('fresh', grow(u, g)), ('later', grow(v, step)),
                ('repeat', quantify(index, eq(step('t'), g('t')))), ('steps', steps)],
                eq(v('n'), mul('b', u('n'))))
        raise ValueError(name)

    def contact_scale(name):
        x, s, t = 'xst'
        a, b, c, d, f, g, r, u, v, w = map(op, 'abcdfgruvw')
        endo = arity('X', 'X')

        def base(ops):
            return [('X', universe)] + [(p, endo) for p in ops]

        def eq(l, right, carrier='X'):
            return 'id', carrier, l, right

        def cancel(z):
            return quantify(xs('ij'), arity(eq(z(i), z(j)), eq(i, j)))

        def onto(z):
            witness = quantify(xs(j), arity(eq(z(j), i), 'P'))
            return quantify([*xs(i), ('P', universe)], arity(witness, 'P'))

        def commute(p, q):
            return quantify(xs(i), eq(p(q(i)), q(p(i))))

        if name in ('renew', 'reverse'):
            moves = [('first', quantify(xs(i), eq(u(a(i)), a(b(i))))),
                     ('second', quantify(xs(i), eq(w(a(i)), a(u(i)))))]
            if name == 'renew':
                slide = quantify(xs(i), eq(a(a(b(i))), b(a(a(i)))))
                return telescope([*base('abuw'), ('onto', onto(a)), *moves, ('slide', slide),
                                  *xs(x)], eq(w(x), b(x)))
            return telescope([*base('abuw'), *moves, ('same', quantify(xs(i), eq(w(i), b(i)))),
                              *xs(x)], eq(b(a(a(x))), a(a(b(x)))))
        if name == 'seed':
            double = lambda z: a(a(z))
            pair = lambda z: b(a(z))
            return telescope([*base('ab'), ('onto', onto(a)), ('swap', commute(double, pair)),
                              *xs(x)], eq(double(b(x)), b(double(x))))
        if name == 'extend':
            return telescope([
                *base('cuvw'), ('onto', onto(u)),
                ('push', quantify(xs(i), eq(w(u(i)), u(v(i))))),
                ('first', commute(c, u)), ('second', commute(c, v)), *xs(x)],
                eq(c(w(x)), w(c(x))))
        if name == 'normalize':
            return telescope([
                *base('dfg'), ('cancel', cancel(d)),
                ('split', quantify(xs(i), eq(d(g(i)), f(i)))), ('carry', commute(d, f)),
                ('square', quantify(xs(i), eq(f(f(i)), d(d(i))))), *xs(x)], eq(g(g(x)), x))
        if name == 'phase':
            act, read, prev, m = map(op, ('act', 'read', 'prev', 'M'))
            step = quantify(xs('ijst'), arity(m(act(s, i), act(t, j)), m(i, j)))
            path = quantify([('M', rel)], arity(quantify(xs(i), m(i, i)), step, m(x, 'y')))
            return telescope([
                ('X', universe), ('Y', universe), ('act', arity('X', 'X', 'X')),
                ('read', arity('X', 'Y')), ('prev', arity('Y', 'Y')),
                ('past', quantify(xs('ij'), eq(prev(read(act(i, j))), read(j), 'Y'))),
                *xs('xy'), ('meet', path)], eq(read(x), read('y'), 'Y'))
        if name == 'decoder':
            out = op('h')
            return telescope([
                *base('fgh'), ('left', quantify(xs(i), eq(out(i), f(g(i))))),
                ('right', quantify(xs(i), eq(out(i), g(f(i))))), *xs(x)], eq(f(g(x)), g(f(x))))
        if name == 'difference':
            return telescope([
                *base('rfg'), ('cancel', cancel(r)), ('first', commute(r, f)),
                ('second', commute(r, g)),
                ('swap', quantify(xs(i), eq(r(f(r(g(i)))), r(g(r(f(i))))))), *xs(x)],
                eq(f(g(x)), g(f(x))))
        raise ValueError(name)

    def orbit_support(name):
        def eq(l, r, carrier='X'):
            return 'id', carrier, l, r

        def preimage(src, dst, fn):
            witness = quantify([(j, src)], arity(eq(fn(j), i, dst), 'P'))
            return quantify([(i, dst), ('P', universe)], arity(witness, 'P'))

        x, y, z, a, b, c = 'xyzabc'
        t, n, o = 'tno'
        f, act, pred, m = map(op, ('f', 'act', 'P', 'M'))
        endo = arity('X', 'X')
        T, U, E = map(op, 'TUE')
        s, p, q = map(op, 'spq')
        if name in ('cover', 'return'):
            lifts = [
                ('X', universe), ('Y', universe), ('T', endo), ('U', arity('Y', 'Y')),
                ('E', arity('Y', 'X')),
                ('push', quantify([(i, 'Y')], eq(T(E(i)), E(U(i)))))]
            if name == 'cover':
                take = quantify(xs(i), arity(eq(T(i), x), 'R'))
                return telescope([
                    *lifts, ('expose', preimage('Y', 'X', E)), ('past', preimage('Y', 'Y', U)),
                    *xs(x), ('R', universe), ('use', take)], 'R')
            advance = quantify([(t, 'N')], arity(m(t), m(s(t))))
            return telescope([
                *lifts, ('N', universe), (o, 'N'), ('s', arity('N', 'N')), (n, 'N'), (y, 'Y'),
                ('p', arity('N', 'Y')), ('q', arity('N', 'X')),
                ('start', eq(p(o), y, 'Y')), ('read', eq(q(o), E(y))),
                ('inside', quantify([(t, 'N')], eq(p(s(t)), U(p(t)), 'Y'))),
                ('outside', quantify([(t, 'N')], eq(q(s(t)), T(q(t))))),
                ('steps', quantify([('M', arity('N', universe))], arity(m(o), advance, m(n)))),
                ('closed', eq(p(s(n)), y, 'Y'))], eq(q(s(n)), E(y)))

        if name == 'period':
            advance = quantify([('r', 'N')], arity(m('r'), m(s('r'))))
            steps = quantify([(t, 'N'), ('M', arity('N', universe))], arity(m(o), advance, m(t)))
            return telescope([
                ('X', universe), ('T', endo), ('past', preimage('X', 'X', T)),
                ('N', universe), (o, 'N'), ('s', arity('N', 'N')), (n, 'N'), (k, 'N'),
                ('p', arity('N', 'X', 'X')), ('base', quantify(xs(i), eq(p(o, i), i))),
                ('step', quantify([(t, 'N'), *xs(i)], eq(p(s(t), i), T(p(t, i))))),
                ('steps', steps), ('closed', quantify(xs(i), eq(p(s(k), p(n, i)), p(n, i)))),
                *xs(x)], eq(p(s(k), x), x))

        if name == 'separate':
            g, u = op('g'), op('u')
            step = quantify(xs(i), arity(m(i), m(u(u(i)))))
            path = quantify([('M', arity('X', universe))], arity(m(a), step, m(u(a))))
            return telescope([
                ('X', universe), ('u', endo), ('f', endo), ('g', endo), *xs(a),
                ('cancel', quantify(xs('ij'), arity(eq(f(i), f(j)), eq(i, j)))),
                ('carry', quantify(xs(i), eq(g(u(i)), u(f(i))))),
                ('flip', quantify(xs(i), eq(u(f(u(i))), f(i)))),
                ('same', quantify(xs(i), eq(f(i), g(i)))), ('walk', path)], eq(u(a), a))

        if name == 'central':
            row, other = op('z'), op('t')
            d, e = 'de'

            def invariant(r):
                return quantify(xs('de'), arity(eq(r(s(d)), s(e)), eq(r(s(row(d))), s(row(e)))))

            return telescope([
                ('X', universe), ('s', endo), ('z', endo), ('t', endo),
                ('cancel', quantify(xs('ij'), arity(eq(s(i), s(j)), eq(i, j)))),
                ('onto', preimage('X', 'X', s)), ('alongS', invariant(s)),
                ('alongT', invariant(other)), *xs(x)], eq(other(row(x)), row(other(x))))

        if name in ('square', 'exchange'):
            edge = op('R')
            push = quantify(xs('ij'), arity(edge(i, j), edge(f(i), f(j))))
            cancel = quantify(xs('ij'), arity(eq(f(i), f(j)), eq(i, j)))
            thin = quantify([*xs('ijkl'), ('P', universe)], arity(
                edge(i, j), edge(i, k), edge(i, 'l'), arity(eq(j, k), 'P'),
                arity(eq(j, 'l'), 'P'), arity(eq(k, 'l'), 'P'), 'P'))
            graph = [('X', universe), ('R', rel), ('f', endo),
                     ('push', push), ('cancel', cancel), ('thin', thin)]
            step = quantify(xs('ij'), arity(edge(i, j), edge(j, i), m(i), m(j)))
            path = quantify([('M', arity('X', universe))], arity(m(a), step, m(x)))
            if name == 'square':
                return telescope([*graph, *xs('ax'), ('fixed', eq(f(a), a)),
                                  ('path', path)], eq(f(f(x)), x))
            return telescope([
                *graph, *xs('abcx'), ('fa', eq(f(a), a)), ('edge', edge(a, b)), ('other', edge(a, c)),
                ('apart', quantify([('P', universe)], arity(eq(b, c), 'P'))),
                ('active', quantify([('P', universe)], arity(eq(f(x), x), 'P'))),
                ('path', path)], eq(f(b), c))

        def reach(initial, target, extra=()):
            step = quantify(xs('ij'), arity(m(j), m(act(i, j))))
            return quantify([*extra, ('M', arity('X', universe))],
                            arity(m(initial), step, m(target)))

        rows = [('X', universe), ('act', arity('X', 'X', 'X'))]
        if name in ('joint', 'diagonal'):
            left = quantify(xs('ijk'), arity(pred(j, k), pred(act(i, j), k)))
            other = pred(j, act(i, k)) if name == 'joint' else pred(act(i, j), act(i, k))
            shift = quantify(xs('ijk'), arity(pred(j, k), other))
            probe = reach('u', x) if name == 'joint' else reach(z, x, xs(z))
            return telescope([
                *rows, ('P', rel), ('left', left), ('shift', shift), *xs('uvxy'),
                ('seed', pred('u', 'v')), ('probe', probe), ('marker', reach('v', y))], pred(x, y))

        carry = quantify(xs('ijk'), eq(act(act(i, j), act(i, k)), act(i, act(j, k))))
        if name == 'spread':
            witness = quantify(xs(k), arity(eq(act(i, k), j), 'P'))
            onto = quantify([*xs('ij'), ('P', universe)], arity(witness, 'P'))
            return telescope([
                *rows, ('carry', carry), ('onto', onto), *xs('abx'),
                ('quiet', quantify(xs(i), eq(act(a, i), i))), ('path', reach(a, b))], eq(act(b, x), x))
        if name == 'generate':
            twice = quantify(xs('ij'), eq(act(i, act(i, j)), j))
            flip = quantify(xs('ij'), arity(m(i, j), m(j, i)))
            advance = quantify(xs('ij'), arity(m(i, j), m(j, act(j, i))))
            walk = quantify([('M', rel)], arity(m(a, b), flip, advance, m(y, x)))
            return telescope([
                *rows, ('carry', carry), ('twice', twice), *xs('abyx'), ('walk', walk),
                ('P', arity('X', universe)),
                ('left', quantify(xs(i), arity(pred(i), pred(act(a, i))))),
                ('right', quantify(xs(i), arity(pred(i), pred(act(b, i))))),
                *xs(z), ('seed', pred(z))], pred(act(x, z)))
        raise ValueError(name)

    def encounter_echo(name):
        def eq(l, r):
            return 'id', 'X', l, r

        x, y, z = 'xyz'
        endo = arity('X', 'X')
        if name in ('conserve', 'recover', 'gap'):
            a, b, c, d = map(op, 'ABCD')

            def old(t):
                return b(a(t))

            def new(t):
                return c(b(t))

            decoder = [('X', universe), *((s, endo) for s in 'ABCD'),
                       ('before', quantify(xs(i), eq(d(old(i)), i)))]
            if name == 'recover':
                keep = quantify(xs(i), eq(new(i), old(i)))
                return telescope([*decoder, ('conserve', keep), *xs(x)], eq(d(new(x)), x))
            both = [*decoder, ('after', quantify(xs(i), eq(d(new(i)), i)))]
            if name == 'conserve':
                preimage = quantify(xs(j), arity(eq(old(j), i), 'T'))
                onto = quantify([*xs(i), ('T', universe)], arity(preimage, 'T'))
                return telescope([*both, ('onto', onto), *xs(x)], eq(new(x), old(x)))
            return telescope([*both, *xs('xy'), ('Void', universe),
                              ('differ', arity(eq(new(x), old(x)), 'Void')),
                              ('hit', eq(old(y), new(x)))], 'Void')
        if name == 'counter':
            g, d, other, choose = map(op, ('G', 'D', 'H', 'choose'))
            apart = arity(eq(i, j), 'Void')
            hit = quantify(xs('iab'), eq(choose(i, i, 'a', 'b'), 'a'))
            miss = quantify(xs('ijab'), arity(apart, eq(choose(i, j, 'a', 'b'), 'b')))
            decide = quantify([*xs('ij'), ('T', universe)],
                              arity(arity(eq(i, j), 'T'), arity(apart, 'T'), 'T'))
            recover = quantify(xs(i), eq(d(other(i)), i))
            differ = arity(eq(other(d(z)), g(d(z))), 'Void')
            use = quantify([('H', endo)], arity(recover, differ, 'R'))
            return telescope([
                ('X', universe), ('G', endo), ('D', endo), *xs(z), ('Void', universe),
                ('undo', quantify(xs(i), eq(d(g(i)), i))),
                ('hole', quantify(xs(i), arity(eq(g(i), z), 'Void'))),
                ('choose', arity('X', 'X', 'X', 'X', 'X')),
                ('hit', hit), ('miss', miss), ('decide', decide), ('R', universe), ('use', use)], 'R')

        if name in ('collision', 'switch'):
            g, h, m, r, p, s, motive = map(op, 'GHmrpsA')
            n, t, o = 'nto'
            routes = [('X', universe), ('G', endo), ('H', endo), *xs(x)]
            time = [('N', universe), (o, 'N'), ('s', arity('N', 'N'))]
            experiment = [('m', endo), ('r', endo), ('p', arity('N', 'X', 'X')), (n, 'N')]
            start = quantify(xs(i), eq(p(o, i), i))
            step = quantify([(t, 'N'), *xs(i)], eq(p(s(t), i), r(m(p(t, i)))))
            advance = quantify([(t, 'N')], arity(motive(t), motive(s(t))))
            steps = quantify([('A', arity('N', universe))], arity(motive(o), advance, motive(n)))
            evidence = [
                ('mx', eq(m(x), h(x))), ('my', eq(m(y), g(y))),
                ('start', start), ('step', step), ('steps', steps),
                ('backX', eq(p(s(n), x), x)), ('backY', eq(p(s(n), y), y))]
            if name == 'collision':
                return telescope([*routes, *xs(y), ('hit', eq(h(x), g(y))),
                                  *time, *experiment, *evidence], eq(x, y))

            preimage = quantify(xs(j), arity(eq(g(j), i), 'T'))
            onto = quantify([*xs(i), ('T', universe)], arity(preimage, 'T'))
            answer = [*xs(y), ('T', universe)]
            apart = quantify([('F', universe)], arity(eq(x, y), 'F'))
            decide = quantify(answer, arity(arity(eq(x, y), 'T'), arity(apart, 'T'), 'T'))
            trial = quantify(answer, arity(apart, quantify([*experiment, *evidence], 'T'), 'T'))
            return telescope([*routes, *time, ('onto', onto), ('decide', decide), ('trial', trial)],
                             eq(h(x), g(x)))

        if name in ('row_twice', 'row_preserve'):
            act = op('L')
            a, b = 'ab'
            c = act(a, b)

            def twice(row):
                return quantify(xs(i), eq(act(row, act(row, i)), i))

            def preserve(row):
                return quantify(xs('ij'), eq(act(row, act(i, j)), act(act(row, i), act(row, j))))

            rows = [('X', universe), ('L', arity('X', 'X', 'X')), *xs('ab'),
                    ('aa', twice(a)), ('pushA', preserve(a))]
            if name == 'row_twice':
                return telescope([*rows, ('bb', twice(b)), *xs(x)], eq(act(c, act(c, x)), x))
            return telescope([*rows, ('pushB', preserve(b)), *xs('xy')],
                             eq(act(c, act(x, y)), act(act(c, x), act(c, y))))

        def word(first, second):
            m = op('M')
            left = quantify(xs(i), arity(m(i), m(first(i))))
            right = quantify(xs(i), arity(m(i), m(second(i))))
            return quantify([('M', arity('X', universe))], arity(m(x), left, right, m(y)))

        if name == 'word':
            a, b, w = map(op, 'abw')
            return telescope([
                ('X', universe), ('a', endo), ('b', endo), ('w', endo),
                ('throughA', quantify(xs(i), eq(w(a(w(i))), a(i)))),
                ('throughB', quantify(xs(i), eq(w(b(w(i))), b(i)))),
                *xs('xy'), ('seed', eq(w(x), x)), ('word', word(a, b))], eq(w(y), y))
        u, v = map(op, 'uv')
        pair = [('X', universe), ('u', endo), ('v', endo)]
        vv = ('vv', quantify(xs(i), eq(v(v(i)), i)))
        fixed, equal = eq(v(u(x)), x), eq(u(x), v(x))
        if name == 'equal':
            return telescope([*pair, vv, *xs(x), ('fixed', fixed)], equal)
        if name == 'fixed':
            return telescope([*pair, vv, *xs(x), ('equal', equal)], fixed)
        if name == 'orbit':
            uu = ('uu', quantify(xs(i), eq(u(u(i)), i)))
            return telescope([*pair, uu, vv, *xs('xy'), ('seed', fixed),
                              ('word', word(u, v))], eq(v(u(y)), y))
        raise ValueError(name)

    def pulse_origin(name):
        def state(l, r):
            return 'id', 'X', l, r

        x, b, c, l, r, o = 'xbclro'
        f, a, g = map(op, ('f', 'a', 'g'))
        if name in ('cover', 'disjoint'):
            root = 'root'
            half, motive = map(op, ('H', 'M'))
            pred = arity('X', universe)
            letters = [(b, 'B'), (i, 'X')]
            alphabet = [('X', universe), ('B', universe), ('a', arity('X', 'X')),
                        ('g', arity('B', 'X', 'X')), (root, 'X'), ('H', pred)]
            step = ('step', quantify(letters, arity(half(i), half(g(b, i)))))
            commute = ('commute', quantify(letters, state(a(g(b, i)), g(b, a(i)))))
            other = quantify(letters, arity(motive(i), motive(g(b, i))))
            if name == 'cover':
                flip = quantify(xs(i), arity(motive(i), motive(a(i))))
                word = quantify([('M', pred)], arity(motive(root), flip, other, motive(x)))
                return telescope([
                    *alphabet, ('start', half(root)), step,
                    ('twice', quantify(xs(i), state(a(a(i)), i))), commute,
                    (x, 'X'), ('word', word), ('R', universe),
                    ('left', arity(half(x), 'R')), ('right', arity(half(a(x)), 'R'))], 'R')
            generate = quantify([(j, 'X'), ('M', pred)],
                                arity(half(j), motive(root), other, motive(j)))
            return telescope([
                *alphabet, step, ('generate', generate),
                ('inverse', quantify(letters, state(g(b, g(b, i)), i))), commute,
                ('Void', universe), ('independent', arity(half(a(root)), 'Void')),
                (x, 'X'), ('left', half(x)), ('right', half(a(x)))], 'Void')

        contexts = [('X', universe), ('C', universe)]
        family = ('f', arity('C', 'X', 'X'))
        if name == 'commute':
            move, local, frame = map(op, ('F', x, c))
            s = 's'
            return telescope([
                ('S', universe), *contexts, ('F', arity('S', 'S')), ('g', arity('S', 'S')),
                (x, arity('S', 'X')), (c, arity('S', 'C')), family,
                ('local', quantify([(i, 'S')], state(local(move(i)), f(frame(i), local(i))))),
                (s, 'S'), ('outside', state(local(g(s)), local(s))),
                ('stable', state(local(g(move(s))), local(move(s)))),
                ('square', ('id', 'S', move(g(s)), g(move(s))))],
                state(f(frame(g(s)), local(s)), f(frame(s), local(s))))

        def mode(t, swap):
            u, v = (r, l) if swap else (l, r)
            return state(f(t, l), u), state(f(t, r), v)

        def modes(t):
            return arity(arity(*mode(t, False), 'T'), arity(*mode(t, True), 'T'), 'T')

        answer = [('T', universe)]
        if name == 'switch':
            other = a(c)
            return telescope([
                *contexts, family, ('a', arity('C', 'C')), (c, 'C'), *xs('lr'),
                ('modes', quantify([(i, 'C'), *answer], modes(i))), ('R', universe),
                ('varies', arity(state(f(c, l), f(other, l)), state(f(c, r), f(other, r)), 'R')),
                ('rise', arity(*mode(c, False), *mode(other, True), 'R')),
                ('fall', arity(*mode(c, True), *mode(other, False), 'R'))], 'R')

        points = 'olrb'
        cases = arity(*(arity(state(i, p), 'T') for p in points), 'T')
        rows = [(c, 'C'), *xs(points), ('rows', quantify([(i, 'X'), *answer], cases))]
        if name == 'active':
            return telescope([
                *contexts, family, *rows, ('empty', state(f(c, o), o)), ('full', state(f(c, b), b)),
                ('modes', quantify(answer, modes(c))), (x, 'X'), ('R', universe),
                ('changed', arity(state(f(c, x), x), 'R')),
                ('exchange', arity(*mode(c, True), 'R'))], 'R')

        def weight(p, q):
            return 'id', 'W', app('w', p), app('w', q)

        conserve = [*contexts, ('W', universe), family, ('w', arity('X', 'W')), *rows,
                    ('conserve', quantify(xs(i), weight(f(c, i), i)))]
        if name == 'extreme':
            return telescope([
                *conserve, *((key, quantify(answer, arity(weight(p, o), 'T')))
                             for key, p in zip(('left', 'right', 'last'), 'lrb'))],
                state(f(c, o), o))
        if name == 'contact':
            cancel = quantify(xs('ij'), arity(state(f(c, i), f(c, j)), state(i, j)))
            return telescope([
                *conserve, ('cancel', cancel), ('mixed', weight(r, l)), ('R', universe),
                ('low', arity(weight(o, l), 'R')), ('high', arity(weight(b, l), 'R')),
                ('apart', arity(state(l, r), 'R')), ('idle', arity(*mode(c, False), 'R')),
                ('swap', arity(*mode(c, True), 'R'))], 'R')
        raise ValueError(name)

    def endogenous_memory(name):
        s, t = 'st'
        f, x, y, z, pack = map(op, ('F', 'x', 'y', 'z', 'pack'))
        world = [('X', universe), ('B', universe)]
        endo = arity('X', 'X')
        cells = ('pack', arity('B', 'B', 'B', 'X'))

        def state(l, r):
            return 'id', 'X', l, r

        def bit(l, r):
            return 'id', 'B', l, r

        if name in ('lock', 'merge'):
            g, d = map(op, ('G', 'D'))
            target = f(s) if name == 'lock' else f(f(s))
            return telescope([
                ('X', universe), ('F', endo), ('G', endo), ('D', endo),
                ('inverse', quantify(xs(i), state(g(f(i)), i))),
                (s, 'X'), ('go', state(d(s), f(s))), ('back', state(d(target), g(target)))],
                state(d(d(s)), s) if name == 'lock' else state(d(target), d(s)))
        if name == 'exchange':
            left, right = map(op, ('L', 'R'))
            triple = [(v, 'B') for v in 'ijk']
            a, b, c = 'abc'
            return telescope([
                *world, cells, ('L', endo), ('R', endo),
                ('left', quantify(triple, state(left(pack(i, j, k)), pack(j, i, k)))),
                ('right', quantify(triple, state(right(pack(i, j, k)), pack(i, k, j)))),
                (a, 'B'), (b, 'B'), (c, 'B')], state(right(left(pack(a, b, c))), pack(b, c, a)))

        system = [*world, ('F', endo), *((v, arity('X', 'B')) for v in 'xyz')]
        coords = [cells, ('eta', quantify(xs(i), state(i, pack(x(i), y(i), z(i)))))]
        reading = [('read', quantify(xs(i), bit(x(f(i)), y(i)))),
                   ('relay', quantify(xs(i), bit(y(f(i)), z(i))))]
        write = ('write', quantify(xs(i), bit(z(f(i)), x(i))))
        observed = [*system, *coords, *reading]
        closed = [*observed, write, (s, 'X')]
        triple_return = state(s, f(f(f(s))))
        fixed = state(s, f(s))
        xy = bit(x(s), y(s))
        yz = bit(y(s), z(s))
        if name == 'return':
            return telescope(closed, triple_return)
        if name == 'steady':
            return telescope([*closed, ('xy', xy), ('yz', yz)], fixed)
        if name == 'mixed':
            early = arity(arity(fixed, 'Void'), arity(state(s, f(f(s))), 'Void'), 'Void')
            return telescope([
                *system, *reading, (s, 'X'), ('third', triple_return), ('Void', universe),
                ('mixed', arity(xy, yz, 'Void')), ('early', early)], 'Void')
        if name == 'window':
            return telescope([*observed, (s, 'X')], state(s, pack(x(s), x(f(s)), x(f(f(s))))))

        q, u, v = map(op, ('q', 'u', 'v'))
        memory = [('Q', universe), ('q', arity('X', 'Q'))]
        forecast = arity('B', 'Q', 'B')
        first = quantify(xs(i), bit(x(f(i)), u(x(i), q(i))))
        second = quantify(xs(i), bit(x(f(f(i))), v(x(i), q(i))))
        if name == 'fibre':
            return telescope([
                *observed, *memory, ('u', forecast), ('v', forecast),
                ('first', first), ('second', second), *xs('st'),
                ('present', bit(x(s), x(t))), ('tied', ('id', 'Q', q(s), q(t)))], state(s, t))
        if name == 'write':
            return telescope([
                *system, *reading, write, *memory, ('v', forecast), ('late', second), *xs('st'),
                ('seen', bit(x(f(s)), x(f(t)))), ('lost', ('id', 'Q', q(f(s)), q(f(t))))],
                bit(x(s), x(t)))
        raise ValueError(name)

    def feedback_order(name):
        x, y, t, n, z, u, v, o = 'xytnzuvo'
        q, f, g, run = map(op, ('q', 'F', 'g', 'run'))
        observe, choice, need = map(op, ('h', 'choice', 'Need'))
        sensor = [('S', universe), ('O', universe)]
        policy = [('h', arity('X', 'S')), ('choice', arity('S', 'O'))]
        projection = ('q', arity('X', 'Y'))
        states = [('X', universe), ('Y', universe)]
        endo = arity('X', 'X')
        pair = xs('ij')
        clock = [(t, 'N')]

        def path(ty, l, r):
            return 'id', ty, l, r

        def fibre(l, r):
            return path('Y', q(l), q(r))

        def transport(args, ty, l, r):
            return quantify([*args, ('P', arity(ty, universe))], arity(app('P', l), app('P', r)))

        cx, cy = choice(observe(x)), choice(observe(y))
        if name == 'project':
            A, B, a, b, branch, pred = map(op, ('actA', 'actB', 'a', 'b', 'branch', 'P'))
            orders = quantify([(o, 'O'), ('P', arity('O', universe))],
                              arity(pred('ab'), pred('ba'), pred(o)))
            first = transport(xs(i), 'X', B(A(i)), branch('ab', i))
            second = transport(xs(i), 'X', A(B(i)), branch('ba', i))
            square_a = transport(xs(i), 'Y', a(q(i)), q(A(i)))
            square_b = transport(xs(i), 'Y', b(q(i)), q(B(i)))
            commute = quantify([(t, 'Y')], path('Y', a(b(t)), b(a(t))))
            return telescope([
                *states, *sensor, projection, *policy, ('actA', endo), ('actB', endo),
                ('a', arity('Y', 'Y')), ('b', arity('Y', 'Y')), ('ab', 'O'), ('ba', 'O'),
                ('branch', arity('O', 'X', 'X')), ('orders', orders), ('first', first),
                ('second', second), ('squareA', square_a), ('squareB', square_b),
                ('commute', commute), (x, 'X')], path('Y', q(branch(cx, x)), b(a(q(x)))))
        if name == 'fibre':
            project = quantify(xs(i), path('Y', q(f(i)), g(q(i))))
            return telescope([
                *states, projection, ('F', endo), ('g', arity('Y', 'Y')), ('project', project),
                *xs('xy'), ('same', fibre(x, y))], fibre(f(x), f(y)))

        observed = [('X', universe), *sensor, *policy]
        seen = path('S', observe(x), observe(y))
        if name == 'choice':
            return telescope([*observed, *xs('xy'), ('seen', seen)], path('O', cx, cy))
        if name == 'conflict':
            subst = quantify([(u, 'S'), (v, 'S'), ('P', arity('S', universe))],
                             arity(path('S', u, v), app('P', u), app('P', v)))
            disjoint = quantify([(o, 'O')], arity(need(x, o), need(y, o), 'Void'))
            return telescope([
                *observed, ('Need', arity('X', 'O', universe)), ('Void', universe),
                ('subst', subst), *xs('xy'), ('blind', seen), ('disjoint', disjoint),
                ('left', need(x, cx)), ('right', need(y, cy))], 'Void')
        if name == 'merge':
            succ, rank, lt, le, pred = map(op, ('s', 'rank', 'lt', 'le', 'M'))
            order = arity('N', 'N', universe)
            peel = quantify([('a', 'N'), ('b', 'N'), *clock],
                            arity(lt('a', 'b'), le('b', succ(t)), le('a', t)))
            eq = path('X', i, j)
            apart = arity(eq, 'Void')
            zero = quantify(pair, arity(fibre(i, j), le(rank(i, j), z), eq))
            split = quantify([*pair, ('R', universe)],
                             arity(arity(eq, 'R'), arity(apart, 'R'), 'R'))
            keep = quantify(pair, arity(fibre(i, j), fibre(f(i), f(j))))
            drop = quantify(pair, arity(fibre(i, j), apart, lt(rank(f(i), f(j)), rank(i, j))))
            push = quantify([*clock, *pair], arity(eq, path('X', run(t, i), run(t, j))))
            initial = transport(xs(i), 'X', i, run(z, i))
            step = transport([*clock, *xs(i)], 'X', run(t, f(i)), run(succ(t), i))
            advance = quantify(clock, arity(pred(t), pred(succ(t))))
            ind = quantify([('M', arity('N', universe))], arity(pred(z), advance, pred(n)))
            return telescope([
                *states, ('N', universe), ('Void', universe), projection, ('F', endo),
                ('run', arity('N', 'X', 'X')), (z, 'N'), ('s', arity('N', 'N')),
                ('rank', arity('X', 'X', 'N')), ('lt', order), ('le', order), ('peel', peel),
                ('zero', zero), ('split', split), ('keep', keep), ('drop', drop), ('push', push),
                ('initial', initial), ('step', step), *xs('xy'), (n, 'N'), ('ind', ind),
                ('tied', fibre(x, y)), ('bound', le(rank(x, y), n))],
                path('X', run(n, x), run(n, y)))
        raise ValueError(name)

    def scale_tail(name):
        e, run, long, f = map(op, ('E', 'run', 'Long', 'f'))
        a, b, m, n, p, v, w, x, y = 'abmnpvwxy'
        word = [(w, 'W')]
        world = [('X', universe), ('W', universe)]
        execution = [('E', rel), ('run', arity('W', 'X', 'X'))]
        actions = [*execution, ('f', arity('A', 'X', 'X'))]

        def eq(u, z):
            return 'id', 'X', u, z

        def hit(t, u, z):
            return eq(run(t, u), run(t, z))

        def accept(u, z):
            return quantify(word, arity(hit(w, u, z), 'R'))

        def transport(binders, u, z):
            return quantify([*binders, ('P', arity('X', universe))],
                            arity(app('P', u), app('P', z)))

        # E eliminates to one uniform threshold, C to one common word.
        def eliminate(witness):
            return quantify([*xs('ij'), ('R', universe)], arity(e(i, j), witness, 'R'))

        tail = quantify(word, arity(long(n, w), hit(w, i, j)))
        unpack = eliminate(quantify([(n, 'N')], arity(tail, 'R')))
        pack = quantify([*xs('ij'), (n, 'N')], arity(tail, e(i, j)))
        length = ('Long', arity('N', 'W', universe))
        thresholds = [*world, ('N', universe), *execution, length, ('unpack', unpack)]
        tied = [*xs('xy'), ('tied', e(x, y))]
        if name == 'witness':
            enough = quantify([(n, 'N')], long(n, app('fill', n)))
            return telescope([
                *thresholds, ('fill', arity('N', 'W')), ('enough', enough),
                *tied, ('R', universe), ('accept', accept(x, y))], 'R')
        if name == 'preserve':
            cat = app('cat', p, w)
            longer = quantify([(n, 'N'), *word], arity(long(n, w), long(n, cat)))
            compose = transport([*word, (i, 'X')], run(cat, i), run(w, run(p, i)))
            return telescope([
                *thresholds, ('pack', pack), ('cat', arity('W', 'W', 'W')), (p, 'W'),
                ('longer', longer), ('compose', compose), *tied], e(run(p, x), run(p, y)))

        pick = eliminate(accept(i, j))
        common = quantify([*xs('ij'), *word], arity(hit(w, i, j), e(i, j)))
        if name == 'reflect':
            first = transport([(a, 'A'), *word, (i, 'X')],
                              run(w, f(a, i)), run(app('cons', a, w), i))
            return telescope([
                *world, ('A', universe), *actions, ('cons', arity('A', 'W', 'W')), ('first', first),
                ('pick', pick), ('common', common), *xs('xy'), (b, 'A'),
                ('merged', e(f(b, x), f(b, y)))], e(x, y))
        if name == 'fold':
            pred = op('M')
            step = [(a, 'A'), *xs('ij')]
            push = quantify([(v, 'W'), *xs('ij')], arity(eq(i, j), hit(v, i, j)))
            reflect = quantify(step, arity(e(f(a, i), f(a, j)), e(i, j)))
            advance = quantify(step, arity(pred(i, j), pred(f(a, i), f(a, j))))
            fold = quantify([('M', rel)], arity(pred(x, y), advance, pred(run(w, x), run(w, y))))
            return telescope([
                *world, ('A', universe), ('N', universe), *actions, length, ('zero', 'N'),
                ('pack', pack), ('push', push), ('reflect', reflect),
                *xs('xy'), *word, ('word', fold), ('hit', hit(w, x, y))], e(x, y))
        if name == 'kernel':
            preserve = quantify([(p, 'W'), *xs('ij')], arity(e(i, j), e(run(p, i), run(p, j))))
            safe = quantify([(v, 'W'), *xs('ij')],
                            arity(hit(v, run(m, i), run(m, j)), hit(m, i, j)))
            return telescope([
                *world, *execution, ('pick', pick), ('common', common), ('preserve', preserve),
                (m, 'W'), ('safe', safe), *xs('xy'), *word, ('collision', hit(w, x, y))],
                hit(m, x, y))
        raise ValueError(name)

    def trace_local():
        e, d, step, send, run = map(op, ('E', 'D', 'step', 'send', 'run'))
        a, b, w, x, y = 'abwxy'
        return telescope([
            ('X', universe), ('A', universe), ('W', universe), ('E', rel),
            ('D', arity('X', 'X')), ('step', arity('A', 'X', 'X')),
            ('send', arity('A', 'W')), ('run', arity('W', 'X', 'X')),
            ('chain', quantify(xs('ijk'), arity(e(i, j), e(j, k), e(i, k)))),
            ('flip', quantify(xs('ij'), arity(e(i, j), e(j, i)))),
            ('follow', quantify([(w, 'W'), *xs('ij')],
                                arity(e(i, j), e(run(w, i), run(w, j))))),
            ('square', quantify([(a, 'A'), (i, 'X')], e(run(send(a), d(i)), d(step(a, i))))),
            *xs('xy'), (b, 'A'), ('merged', e(d(x), d(y)))], e(d(step(b, x)), d(step(b, y))))

    def trace_chain(hrel, reverse=False):
        r, s, t = 'rst'
        return quantify([(z, 'B') for z in 'rst'],
                        arity(hrel(s, r) if reverse else hrel(r, s), hrel(s, t), hrel(r, t)))

    def trace_reflect():
        e, hrel, d, step, read, m = map(op, ('E', 'H', 'D', 'step', 'read', 'M'))
        a, x, y, u, v = 'axyuv'
        def closed(r):
            return quantify([(a, 'A'), *xs('ij')],
                            arity(r(i, j), r(step(a, i), step(a, j))))
        word = quantify([('M', rel)], arity(m(x, y), closed(m), m(u, v)))
        return telescope([
            ('X', universe), ('A', universe), ('B', universe), ('E', rel),
            ('H', arity('B', 'B', universe)), ('D', arity('X', 'X')),
            ('step', arity('A', 'X', 'X')), ('read', arity('X', 'B')),
            ('stable', closed(lambda p, q: e(d(p), d(q)))),
            ('observe', quantify(xs('ij'), arity(e(i, j), hrel(read(i), read(j))))),
            ('safe', quantify(xs('i'), hrel(read(d(i)), read(i)))),
            ('join', trace_chain(hrel, reverse=True)), ('chain', trace_chain(hrel)),
            *xs('xyuv'), ('merged', e(d(x), d(y))), ('word', word)], hrel(read(u), read(v)))

    def trace_paid():
        e, hrel, paid, d, send, org = map(op, ('E', 'H', 'Paid', 'D', 'send', 'org'))
        w, p, q, x, y, u, v, a = 'wpqxyuva'
        carry = quantify([(i, 'X'), (w, 'W'), (j, 'X')],
                         arity(paid(i, w, j), paid(d(i), send(w), d(j))))
        det = quantify([*xs('ij'), (w, 'W'), *xs('pq')],
                       arity(e(i, j), paid(i, w, p), paid(j, w, q), e(p, q)))
        return telescope([
            ('X', universe), ('W', universe), ('B', universe), ('Void', universe),
            ('E', rel), ('H', arity('B', 'B', universe)), ('Paid', arity('X', 'W', 'X', universe)),
            ('D', arity('X', 'X')), ('send', arity('W', 'W')), ('org', arity('X', 'B')),
            ('carry', carry), ('det', det),
            ('see', quantify(xs('ij'), arity(e(i, j), hrel(org(i), org(j))))),
            ('chain', trace_chain(hrel)), *xs('xyuv'), (a, 'W'),
            ('left', paid(x, a, u)), ('right', paid(y, a, v)),
            ('first', hrel(org(u), org(d(u)))), ('last', hrel(org(d(v)), org(v))),
            ('apart', arity(hrel(org(u), org(v)), 'Void')), ('hit', e(d(x), d(y)))], 'Void')

    def trace_cut():
        symbols = ('Port', 'Miss', 'Src', 'Gate', 'Bypass', 'A')
        port, miss, src, gate, bypass, agree = map(op, symbols)
        parent, m = op('P'), op('M')
        predicate = arity('V', universe)
        node = [(i, 'V')]
        def parents(prop):
            return quantify([(j, 'V')], arity(parent(j, i), prop(j)))
        cases = quantify([*node, ('R', universe)], arity(
            arity(port(i), 'R'), arity(miss(i), src(i), 'R'), arity(miss(i), gate(i), 'R'), 'R'))
        edge = quantify([*node, (j, 'V')],
                        arity(miss(i), parent(j, i), bypass(j), bypass(i)))
        fold = quantify([('M', predicate)],
                        arity(quantify(node, arity(parents(m), m(i))), m('v')))
        return telescope([
            ('V', universe), ('Void', universe), ('P', arity('V', 'V', universe)),
            *((name, predicate) for name in symbols), ('cases_', cases),
            ('source', quantify(node, arity(miss(i), src(i), bypass(i)))), ('edge', edge),
            ('same', quantify(node, arity(port(i), agree(i)))),
            ('combine', quantify(node, arity(gate(i), parents(agree), agree(i)))),
            ('absurd', quantify(node, arity('Void', agree(i)))), ('v', 'V'), ('fold', fold),
            ('blocked', arity(bypass('v'), 'Void'))], agree('v'))

    def repert_branch():
        r, e, step, port = map(op, ('R', 'E', 'step', 'port'))
        return telescope([
            ('X', universe), ('A', universe), ('R', rel), ('E', arity('A', 'A', universe)),
            ('Void', universe), ('step', arity('X', 'X')), ('port', arity('X', 'A')),
            ('keep', quantify(xs('ij'), arity(r(step(i), step(j)), r(i, j)))),
            ('read', quantify(xs('ij'), arity(r(i, j), e(port(i), port(j))))),
            *xs('xy'), ('apart', arity(e(port('x'), port('y')), 'Void')),
            ('hit', r(step('x'), step('y')))], 'Void')

    def repert_inside():
        r, t, d = map(op, ('R', 'T', 'D'))
        def reflects(f):
            return quantify(xs('ij'), arity(r(f(i), f(j)), r(i, j)))
        return telescope([
            ('X', universe), ('R', rel), ('T', arity('X', 'X')), ('D', arity('X', 'X')),
            ('step', reflects(d)), ('route', reflects(t)), *xs('xy'),
            ('hit', r(d(t('x')), d(t('y'))))], r('x', 'y'))

    def repert_pulse():
        e, hrel, f, p = map(op, ('E', 'H', 'F', 'p'))
        chain = quantify([(s, 'Y') for s in 'uvw'],
                         arity(hrel('u', 'v'), hrel('v', 'w'), hrel('u', 'w')))
        return telescope([
            ('X', universe), ('Y', universe), ('E', rel), ('H', arity('Y', 'Y', universe)),
            ('Void', universe), ('F', arity('X', 'X')), ('p', arity('X', 'Y')),
            ('read', quantify(xs('ij'), arity(e(i, j), hrel(p(i), p(j))))),
            ('chain', chain), *xs('xz'), ('left', hrel(p('x'), p(f('x')))),
            ('right', hrel(p(f('z')), p('z'))), ('apart', arity(hrel(p('x'), p('z')), 'Void')),
            ('hit', e(f('x'), f('z')))], 'Void')

    def effect_return():
        r, p, q = map(op, ('R', 'P', 'Q'))
        x, y = 'xy'
        step = lambda f: quantify(xs('ij'), arity(r(i,j), r(f(i),f(j))))
        return telescope([
            ('X', universe), ('R', rel), ('P', arity('X', 'X')), ('Q', arity('X', 'X')),
            ('chain', quantify(xs('ijk'), arity(r(i,j),r(j,k),r(i,k)))),
            ('rev', quantify(xs('ij'), arity(r(i,j),r(j,i)))),
            ('push', step(p)), ('step', step(q)), *xs('xy'),
            ('left', r(x,p(x))), ('right', r(y,q(y))), ('first', r(p(x),p(y))),
            ('second', r(q(x),q(y))), ('square', r(p(q(y)),q(p(y))))], r(x,y))

    def effect_stop():
        seen, stop, back = map(op, ('Seen', 'Stop', 'Back'))
        return telescope([
            ('X', universe), ('Seen', rel), ('Stop', arity('X', universe)),
            ('Back', arity('X', universe)), ('Void', universe),
            ('causal', quantify(xs('ij'), arity(seen(i,j), stop(i), stop(j)))),
            ('valid', quantify(xs('i'), arity(stop(i), back(i)))),
            *xs('xy'), ('tied', seen('x','y')), ('miss', arity(back('y'),'Void')),
            ('early', stop('x'))], 'Void')

    def effect_probe():
        r, a, g = map(op, ('R', 'H', 'g'))
        join = quantify([(s,'Y') for s in 'uvw'],
                        arity(a('u','v'),a('v','w'),a('u','w')))
        return telescope([
            ('X', universe), ('Y', universe), ('R', rel), ('H', arity('Y', 'Y', universe)),
            ('Void', universe), ('g', arity('X', 'Y')),
            ('read', quantify(xs('ij'), arity(r(i,j),a(g(i),g(j))))),
            *xs('xy'), ('left','Y'), ('right','Y'), ('join',join),
            ('a',a('left',g('x'))), ('b',a(g('y'),'right')),
            ('apart',arity(a('left','right'),'Void')), ('matchState',r('x','y'))], 'Void')

    def owner_split():
        e, hrel, f, see = map(op, ('E', 'H', 'f', 'see'))
        step = quantify(xs('ij'), arity(e(i, j), e(f(i), f(j))))
        read = quantify(xs('ij'), arity(e(i, j), hrel(see(i), see(j))))
        return telescope([
            ('X', universe), ('Y', universe), ('E', rel), ('H', arity('Y', 'Y', universe)),
            ('Void', universe), ('f', arity('X', 'X')), ('see', arity('X', 'Y')),
            ('step', step), ('read', read), *xs('xy'),
            ('apart', arity(hrel(see(f('x')), see(f('y'))), 'Void')), ('same', e('x', 'y'))], 'Void')

    return {**{'contact_transport_' + name: (lambda key=name: contact_transport(key))
               for name in ('commute', 'row', 'rigid', 'twice', 'undo', 'redo', 'unique')},
            **{'contact_exchange_' + name: (lambda key=name: contact_exchange(key))
               for name in ('forced', 'realize', 'closed', 'odd', 'same', 'order', 'reply')},
            **{'echo_' + name: (lambda key=name: echo(key)) for name in ('hit', 'extend', 'compound', 'unmask', 'span')},
            **{'experiment_' + name: (lambda key=name: experiment(key))
               for name in ('total', 'prepare', 'pullback', 'detect', 'silent')},
            **{'learn_' + name: (lambda key=name: learn(key)) for name in
               ('rows', 'forward', 'word', 'retain', 'reverse', 'parity', 'swap_equal', 'swap_inverse',
                'correct')},
            **{'grow_' + name: (lambda key=name: grow(key)) for name in
               ('acquire', 'factor', 'keep', 'separate', 'erase', 'exchange', 'commute', 'track', 'compact')},
            **{'organize_' + name: (lambda key=name: organize(key))
               for name in ('scan', 'match', 'replace', 'expand', 'need')},
            **{'composition_' + name: (lambda key=name: composition(key))
               for name in ('derivation', 'embedding', 'exclude', 'related', 'lift', 'obstacle')},
            **{'selection_' + name: (lambda key=name: selection(key))
               for name in ('graph', 'uniform', 'transport', 'unique', 'diagonal', 'rectangle',
                            'successor', 'splice', 'factors')},
            **{'geometry_' + name: (lambda key=name: geometry(key))
               for name in ('program', 'conflict', 'section', 'mirror', 'null')},
            **{'symmetry_' + name: (lambda key=name: symmetry(key))
               for name in ('word', 'pair', 'run', 'transport', 'retained', 'break')},
            **{'born_' + name: (lambda key=name: born(key))
               for name in ('origin', 'flow', 'potential', 'return', 'gain', 'channel',
                            'even', 'recursion', 'square')},
            **{'phase_' + name: (lambda key=name: phase(key))
               for name in ('reflect', 'through', 'idle', 'compare', 'batch', 'recover',
                            'compensate', 'common', 'difference', 'swap', 'assoc', 'reverse', 'word', 'passive')},
            **{'order_' + name: (lambda key=name: order(key))
               for name in ('restore', 'cancel_signal', 'cancel_reference', 'interchange', 'drift',
                            'commute', 'ticks', 'words', 'decode', 'injective')},
            **{'energy_' + name: (lambda key=name: energy(key))
               for name in ('cover', 'essential', 'prefix', 'reflect', 'return', 'balance', 'records')},
            **{'reproduction_' + name: (lambda key=name: reproduction(key))
               for name in ('frame', 'realize', 'factor', 'repeat', 'cover', 'conserve', 'refill',
                            'determined', 'price')},
            **{'access_' + name: (lambda key=name: access(key))
               for name in ('pump', 'erase', 'reserve', 'residual', 'separate', 'return', 'trap', 'reset',
                            'portion')},
            **{'yardstick_' + name: (lambda key=name: yardstick(key))
               for name in ('stable', 'complete', 'refute', 'reverse', 'enlarge', 'square', 'frozen',
                            'calibrate', 'reader', 'program', 'scan', 'reuse', 'turn', 'rename', 'signal',
                            'control', 'stale', 'combine', 'period', 'uniform', 'windows', 'collapse')},
            **{'motive_' + name: (lambda key=name: motive(key))
               for name in ('survivor', 'joint', 'simulate', 'damage', 'filter', 'strict', 'select', 'price',
                            'loss', 'gain', 'demand', 'transfer', 'conflict', 'anchor', 'mask', 'world',
                            'rebuild', 'record')},
            **{'owngoal_' + name: (lambda key=name: own_goal(key))
               for name in ('cycle', 'opposed', 'extend', 'include', 'gain', 'reason', 'harm', 'reserve',
                            'neutral', 'scan', 'sound', 'continue', 'force', 'retreat', 'delay', 'channel')},
            **{'individuation_' + name: (lambda key=name: individuation(key))
               for name in ('normal', 'equal', 'turn', 'first', 'three', 'symmetry', 'commute',
                            'orbit', 'packet', 'tune', 'feedback', 'memory', 'repair', 'distinct', 'stop')},
            **{'autonomy_' + name: (lambda key=name: autonomy(key))
               for name in ('future', 'closed', 'assemble', 'extract', 'phase', 'adjacent',
                            'cycles', 'margin', 'inherit', 'extinct', 'cohort', 'ratio')},
            **{'receiver_' + name: (lambda key=name: receiver(key))
               for name in ('bridge', 'limit', 'boundary', 'portion', 'local', 'joint', 'funding', 'family')},
            **{'division_' + name: (lambda key=name: division(key))
               for name in ('forbid', 'winner', 'debit', 'series', 'exhaust', 'below', 'successor', 'floor',
                            'probe', 'restore', 'verdict')},
            **{'channel_' + name: (lambda key=name: channel(key))
               for name in ('overlap', 'predict', 'cover', 'compose', 'pack', 'bypass',
                            'return', 'reduce', 'levels', 'lift')},
            **{'predictive_' + name: (lambda key=name: predictive(key))
               for name in ('plateau', 'route', 'frozen', 'cone', 'capture', 'panel', 'exchange', 'leak',
                            'program', 'steer')},
            **{'stock_' + name: (lambda key=name: stock(key))
               for name in ('loop', 'tail', 'isolate', 'embed', 'compose', 'net', 'next', 'units',
                            'observe', 'graph', 'circulation')},
            **{'branch_' + name: (lambda key=name: branch(key))
               for name in ('update', 'fixed', 'emit', 'window', 'cycle', 'balance')},
            **{'response_switch_' + name: (lambda key=name: response_switch(key))
               for name in ('skew', 'norm', 'square', 'orthogonal', 'intervene', 'transport',
                            'triple_skew', 'triple_square', 'central_s', 'central_t', 'central_u')},
            **{'response_splitter_' + name: (lambda key=name: response_splitter(key))
               for name in ('read', 'adjoint', 'preserve', 'double')},
            **{'retained_' + name: (lambda key=name: retained(key)) for name in ('relay', 'orbit', 'inverse', 'unique')},
            **{'moving_' + name: (lambda key=name: moving(key))
               for name in ('step', 'force', 'keep', 'fresh')},
            **{'arrival_' + name: (lambda key=name: arrival(key))
               for name in ('route', 'merge', 'writer')},
            **{'shared_' + name: (lambda key=name: shared(key))
               for name in ('retains', 'context', 'balance', 'rectangle')},
            **{'response_return_' + name: (lambda key=name: response_return(key))
               for name in ('renewal', 'power', 'cancel', 'blind', 'slot', 'product')},
            **{'contact_scale_' + name: (lambda key=name: contact_scale(key))
               for name in ('seed', 'extend', 'normalize', 'phase', 'decoder', 'difference',
                            'renew', 'reverse')},
            **{'orbit_support_' + name: (lambda key=name: orbit_support(key))
               for name in ('cover', 'return', 'joint', 'diagonal', 'period',
                            'square', 'exchange', 'spread', 'generate', 'central', 'separate')},
            **{'encounter_echo_' + name: (lambda key=name: encounter_echo(key))
               for name in ('conserve', 'recover', 'gap', 'counter', 'collision', 'switch',
                            'equal', 'fixed', 'orbit', 'word', 'row_twice', 'row_preserve')},
            **{'pulse_origin_' + name: (lambda key=name: pulse_origin(key))
               for name in ('cover', 'disjoint', 'extreme', 'contact', 'active', 'switch', 'commute')},
            **{'endogenous_memory_' + name: (lambda key=name: endogenous_memory(key))
               for name in ('exchange', 'window', 'fibre', 'write', 'return', 'steady', 'mixed', 'lock', 'merge')},
            **{'feedback_order_' + name: (lambda key=name: feedback_order(key))
               for name in ('project', 'fibre', 'choice', 'conflict', 'merge')},
            **{'scale_tail_' + name: (lambda key=name: scale_tail(key))
               for name in ('witness', 'preserve', 'reflect', 'fold', 'kernel')},
            'trace_local': trace_local, 'trace_reflect': trace_reflect,
            'trace_paid': trace_paid, 'trace_cut': trace_cut,
            'repert_branch': repert_branch, 'repert_inside': repert_inside,
            'repert_pulse': repert_pulse, 'effect_return': effect_return, 'effect_probe': effect_probe, 'effect_stop': effect_stop,
            'aim_separation': aim_separation, 'aim_reserve': aim_reserve,
            'principle_retract': principle_retract, 'principle_chain': principle_chain,
            'criterion_extend': criterion_extend, 'criterion_apart': criterion_apart,
            'priority_turn': priority_turn, 'priority_blind': priority_blind,
            'value_memory': value_memory, 'value_repeat': value_repeat,
            'origin_cross': origin_cross, 'origin_order': origin_order,
            'need_return': need_return, 'need_separation': need_separation,
            'contact_confined': contact_confined, 'contact_exclusion': contact_exclusion,
            'trace_incompatibility': trace_incompatibility, 'trace_common_phase': trace_common_phase,
            'bit_triangle': bit_triangle, 'bit_growth': bit_growth,
            'motion_reflect': motion_reflect, 'motion_splice': motion_splice,
            'path_balance': path_balance, 'owner_split': owner_split,
            'bridge_pin': bridge_pin, 'tag_collision': tag_collision,
            'seed_pin': seed_pin, 'blank_required': blank_required,
            'continuation_step': continuation_step, 'return_pull': return_pull,
            'display_history': display_history, 'split_obstruction': split_obstruction,
            'entropy_flow': entropy_flow, 'cycle_observation': cycle_observation,
            'ancestry_chain': ancestry_chain, 'missing_input': missing_input,
            'spliced_loop': spliced_loop, 'carry_pin': carry_pin,
            'double_delay': double_delay, 'work_chain': chain, 'work_depart': depart,
            'origin_factor': factor, 'origin_cancel': cancel,
            'polarity_three': polarity, 'wire_lock': wire,
            'separating_row': separating, 'crossed_step': crossed,
            'delayed_offer': delayed, 'rewind_pair': rewind, 'label_fibre': label_fibre,
            'wave_collision': wave_collision, 'vital_alternative': vital_alternative,
            'threshold_balance': threshold_balance}, [
        ('Aim.vr', 'pi-id', 'aim_separation', None,
         'right:P(y)', 'right:P(x)'),
        ('Aim.vr', 'pi-id', 'aim_reserve', None,
         'possible:S(g(f(x)))', 'possible:S(f(g(x)))'),
        ('AimControls.vr', 'finite', 'aim_first', 8,
         'high&&(mid||low)', 'high&&(mid&&low)'),
        ('AimControls.vr', 'finite', 'aim_gate', 8,
         'exclusive&&receiver', 'exclusive&&reversed'),
        ('Principle.vr', 'pi-id', 'principle_retract', None,
         'yes:P(g(f(y)))', 'yes:P(f(g(y)))'),
        ('Principle.vr', 'pi-id', 'principle_chain', None,
         'last:fn(P(z))->P(y)', 'last:fn(P(y))->P(z)'),
        ('PrincipleControls.vr', 'finite', 'principle_pair', 16,
         'first!=second', 'first==second'),
        ('PrincipleControls.vr', 'finite', 'principle_review', 64,
         'old&&(!e||f)', 'old&&(!f||e)'),
        ('Criterion.vr', 'pi-id', 'criterion_extend', None,
         'available:P(add(y,z))', 'available:P(add(x,z))'),
        ('Criterion.vr', 'pi-id', 'criterion_apart', None,
         'yes:P(add(y,z))', 'yes:P(add(z,y))'),
        ('CriterionControls.vr', 'finite', 'criterion_two', 32,
         '(base&&middle&&g)', '(base&&middle)'),
        ('CriterionControls.vr', 'finite', 'criterion_split', 16,
         'merged&&!actual', 'merged&&actual'),
        ('Priority.vr', 'pi-id', 'priority_turn', None,
         'lead:L(x,i)', 'lead:L(x,w(i))'),
        ('Priority.vr', 'pi-id', 'priority_blind', None,
         'right:E(read(y),blind(m))', 'right:E(read(x),blind(m))'),
        ('PriorityControls.vr', 'finite', 'priority_image', 32,
         'i&&l)||(!i&&r', 'i&&r)||(!i&&l'),
        ('PriorityControls.vr', 'finite', 'priority_three', 64,
         '(ab&&bc)', '(ab||bc)'),
        ('InternalValue.vr', 'pi-id', 'value_memory', None,
         'merged:E(save(x),save(y))', 'merged:E(save(y),save(x))'),
        ('InternalValue.vr', 'pi-id', 'value_repeat', None,
         'collision:E(i,j)', 'collision:E(j,i)'),
        ('InternalValueControls.vr', 'finite', 'value_future', 32,
         '(release||retry)', '(release&&retry)'),
        ('InternalValueControls.vr', 'finite', 'value_decoder', 32,
         'd&&(!loss||!c)', 'd&&(!loss||c)'),
        ('NeedOrigin.vr', 'pi-id', 'origin_cross', None, 'near:L(j,S(j))', 'near:L(j,S(i))'),
        ('NeedOrigin.vr', 'pi-id', 'origin_order', None, 'high:L(u,w)', 'high:L(u,v)'),
        ('NeedOriginControls.vr', 'finite', 'origin_meet', 64, '(zero&&c)', '(zero&&b)'),
        ('NeedOriginControls.vr', 'finite', 'origin_scale', 64, '(a==c)&&(b==d)', '(a==c)'),
        ('ContactTransport.vr', 'pi-id', 'contact_transport_commute', None,
         'L(L(a,b),L(a,b))==L(a,L(b,b))', 'L(L(a,b),L(a,b))==L(b,L(a,b))'),
        ('ContactTransport.vr', 'pi-id', 'contact_transport_row', None,
         'x:X,y:X):L(L(x,x),y)==L(x,y)', 'x:X,y:X):L(L(x,x),y)==L(y,x)'),
        ('ContactTransport.vr', 'pi-id', 'contact_transport_rigid', None,
         'L(i,k),L(j,k)))->Path<X>(i,j)', 'L(i,k),L(j,k)))->Path<X>(i,i)'),
        ('ContactTransport.vr', 'pi-id', 'contact_transport_twice', None,
         'Path<X>(L(i,L(i,j)),j)', 'Path<X>(L(i,L(i,j)),L(i,j))'),
        ('ContactTransport.vr', 'pi-id', 'contact_transport_undo', None,
         'x:X):B(L(x,x),L(x,x))==x', 'x:X):B(L(x,x),L(x,x))==L(x,x)'),
        ('ContactTransport.vr', 'pi-id', 'contact_transport_redo', None,
         'x:X):L(B(x,x),B(x,x))==x', 'x:X):L(B(x,x),B(x,x))==B(x,x)'),
        ('ContactTransport.vr', 'pi-id', 'contact_transport_unique', None,
         'M(i,j),M(i,k)))->Path<X>(j,k)', 'M(i,j),M(i,k)))->Path<X>(j,j)'),
        ('ContactTransport.vr', 'pi-id', 'contact_exchange_forced', None,
         'y:X):C(y)==B(A(B(y)))', 'y:X):C(y)==A(B(y))'),
        ('ContactTransport.vr', 'pi-id', 'contact_exchange_realize', None,
         'x:X):B(A(B(B(x))))==B(A(x))', 'x:X):B(A(B(B(x))))==A(B(x))'),
        ('ContactTransport.vr', 'pi-id', 'contact_exchange_closed', None,
         'C(B(i)),B(A(i))),\n    x:X):C(C(x))', 'C(B(i)),B(A(B(i)))),\n    x:X):C(C(x))'),
        ('ContactTransport.vr', 'pi-id', 'contact_exchange_odd', None,
         'same:fn<i:meta X>()->Path<X>(P(n,B(i)),Q(n,A(i)))',
         'same:fn<i:meta X>()->Path<X>(P(n,B(i)),Q(n,B(i)))'),
        ('ContactTransport.vr', 'pi-id', 'contact_exchange_same', None,
         'odd:fn<i:meta X>()->Path<X>(P(n,P(n,B(A(i)))),i)',
         'odd:fn<i:meta X>()->Path<X>(P(n,P(n,i)),i)'),
        ('ContactTransport.vr', 'pi-id', 'contact_exchange_order', None,
         'x:X):Q(s(n),x)==A(B(Q(n,x)))', 'x:X):Q(s(n),x)==B(A(Q(n,x)))'),
        ('ContactTransport.vr', 'pi-id', 'contact_exchange_reply', None,
         'F(s(t),F(t,i)),B(A(i))', 'F(s(t),F(t,i)),A(B(i))'),
        ('ContactTransportControls.vr', 'finite', 'contact_transport_rows', 36,
         'same(b,act(s,Point.B))', 'same(a,act(s,Point.A))'),
        ('ContactTransportControls.vr', 'finite', 'contact_transport_conj', 108,
         'Row.FlipB=>flip(v)', 'Row.FlipB=>flip(u)'),
        ('ContactTransportControls.vr', 'finite', 'contact_transport_three', 216,
         'common||single||pair||separate', 'common||single||separate'),
        ('ContactTransportControls.vr', 'finite', 'contact_transport_counter', 9,
         'Point.A=>Row.Id,Point.B=>Row.FlipB', 'Point.A=>Row.FlipA,Point.B=>Row.FlipB'),
        ('RetainedRoute.vr', 'pi-id', 'retained_relay', None,
         'L(i,L(j,k))', 'L(i,L(k,j))'),
        ('RetainedRoute.vr', 'pi-id', 'retained_orbit', None,
         'R(s(t),P(i)),P(R(t,i))', 'R(s(t),P(i)),R(t,P(i))'),
        ('RetainedRoute.vr', 'pi-id', 'retained_inverse', None,
         'a:X):B(A(A(B(a))))', 'a:X):B(A(B(A(a))))'),
        ('RetainedRoute.vr', 'pi-id', 'retained_unique', None,
         'hit:Path<X>(B(A(x)),a)', 'hit:Path<X>(A(B(x)),a)'),
        ('RetainedControls.vr', 'finite', 'retained_gate', 64,
         '!(many&&loss)', '!loss'),
        ('RetainedControls.vr', 'finite', 'retained_stop', 8,
         '!first||demand', '!second||demand'),
        ('ContactEcho.vr', 'pi-id', 'echo_hit', None,
         'hit:Path<X>(B(z),a)', 'hit:Path<X>(P(z),a)'),
        ('ContactEcho.vr', 'pi-id', 'echo_extend', None,
         'z:X):V(U(P(B(U(V(z))))))', 'z:X):V(U(P(B(V(U(z))))))'),
        ('ContactEcho.vr', 'pi-id', 'echo_compound', None,
         'a:X,x:X,y:X,z:X):\n    L(L(x,y)', 'a:X,x:X,y:X,z:X):\n    L(L(y,x)'),
        ('ContactEcho.vr', 'pi-id', 'echo_unmask', None,
         'same:Path<X>(L(x,L(a,a)),L(y,L(a,a)))', 'same:Path<X>(L(x,L(a,a)),L(y,a))'),
        ('ContactEcho.vr', 'pi-id', 'echo_span', None,
         'right:Path<X>(L(x,v),L(y,v))', 'right:Path<X>(L(x,u),L(y,u))'),
        # Counterexamples to each altered statement under L(a,b) = 2a-b mod 5.
        # In declaration order the free data (omitting proof arguments) are
        # (0,0,1,0), (0,1,1,0), (2,0,1,0), (2,0,0), (2,0,4), respectively.
        ('ContactExperimenter.vr', 'pi-id', 'experiment_total', None,
         't:X):\n    L(L(L(z,L(x,r)),z)', 't:X):\n    L(L(L(z,L(x,r)),x)'),
        ('ContactExperimenter.vr', 'pi-id', 'experiment_prepare', None,
         'quiet:fn<i:meta X>()->Path<X>(L(L(x,r),i),L(r,i))',
         'quiet:fn<i:meta X>()->Path<X>(L(L(x,z),i),L(z,i))'),
        ('ContactExperimenter.vr', 'pi-id', 'experiment_pullback', None,
         'same:fn<i:meta X>()->Path<X>(L(L(s,x),i),L(L(s,y),i))',
         'same:fn<i:meta X>()->Path<X>(L(L(s,x),i),L(L(x,y),i))'),
        ('ContactExperimenter.vr', 'pi-id', 'experiment_detect', None,
         'quiet:Path<X>(L(L(s,x),L(s,t)),L(s,L(L(s,x),t)))',
         'quiet:Path<X>(L(L(s,x),L(s,t)),L(s,L(x,t)))'),
        ('ContactExperimenter.vr', 'pi-id', 'experiment_silent', None,
         'unchanged:Path<X>(L(x,t),L(L(s,x),t))', 'unchanged:Path<X>(L(x,t),L(L(s,x),s))'),
        # False variants in the reflection table act(x,y) = 2x-y mod 5.
        # For rows use x=0, y=1 and the single row s=2. For the others use
        # (a,c,t)=(1,2,0), F(x)=2x, one step of each run (s=0 for parity).
        # Then D adds 2, R adds 4. The forward law holds and the drives
        # commute, yet F(R(0))=3 and D(F(0))=2.
        ('ContactLearning.vr', 'pi-id', 'learn_rows', None,
         'w==act(u,v)', 'w==act(v,u)'),
        ('ContactLearning.vr', 'pi-id', 'learn_forward', None,
         '==act(F(c),act(F(a),F(t)))', '==act(F(c),act(a,F(t)))'),
        ('ContactLearning.vr', 'pi-id', 'learn_word', None,
         'M(act(c,act(a,i)),act(F(c),act(F(a),j)))', 'M(act(c,act(a,i)),act(F(a),act(F(c),j)))'),
        ('ContactLearning.vr', 'pi-id', 'learn_retain', None,
         'act(q,act(p,t))==act(c,act(a,t))', 'act(q,act(a,t))==act(c,act(a,t))'),
        ('ContactLearning.vr', 'pi-id', 'learn_reverse', None,
         'act(c,act(a,act(p,act(q,t))))==t', 'act(c,act(a,act(q,act(p,t))))==t'),
        ('ContactLearning.vr', 'pi-id', 'learn_parity', None,
         'M(act(s,j),act(s,i))', 'M(act(s,i),act(s,j))'),
        ('ContactLearning.vr', 'pi-id', 'learn_swap_equal', None,
         'Path<X>(R(i),D(i))', 'Path<X>(R(i),D(D(i)))'),
        ('ContactLearning.vr', 'pi-id', 'learn_swap_inverse', None,
         'Path<X>(D(R(i)),i)', 'Path<X>(D(R(i)),R(D(i)))'),
        # One old drive before the error gives 4 instead of 1 for
        # (u,v,y,z,t)=(1,2,0,4,3) in the same reflection table.
        ('ContactLearning.vr', 'pi-id', 'learn_correct', None,
         'act(v,act(u,act(v,act(u,t))))', 'act(v,act(u,t))'),
        # Erasing the correction in act(i,j)=2i-j mod 5 fails at the first block.
        # Let H(i)=2i, d(i)=i+2, (a,b,u,v,x,y,z,t)=(0,2,1,2,0,0,4,1).
        # The question reaches 0 with stale prediction 1 instead of 0.
        ('ContactGrowth.vr', 'pi-id', 'grow_acquire', None,
         'M(d(d(i)),act(z,act(act(v,act(u,y)),act(v,act(u,act(v,act(u,j)))))))',
         'M(d(d(i)),act(v,act(u,act(v,act(u,j)))))'),
        # Commuting with r squared does not suffice. On three points take
        # d=id, r=(01), e=(12), B={(0,2)}, P=B union {(0,1)}. From (0,2)
        # a vertical then a joint step reaches (0,0), outside P.
        ('ContactGrowth.vr', 'pi-id', 'grow_factor', None,
         'Path<X>(r(e(s,i)),e(s,r(i)))', 'Path<X>(r(r(e(s,i))),e(s,r(r(i))))'),
        # On bits with identity joint step start at (0,0). Omit the sole
        # flip on replay, mistake the old endpoint for the flipped one
        # (identity old verticals, read second), or omit the initial flip
        # before an empty common suffix, respectively.
        ('ContactGrowth.vr', 'pi-id', 'grow_keep', None,
         'M(i,old(s,j),now(slot(s),k))', 'M(i,old(s,j),k)'),
        ('ContactGrowth.vr', 'pi-id', 'grow_separate', None, 'M(u,f(v))', 'M(u,v)'),
        ('ContactGrowth.vr', 'pi-id', 'grow_erase', None, 'M(e(a,y),y)', 'M(y,y)'),
        # Reverse a pair in the mod 5 table at (a,b,c,d,s,t)=(0,1,1,2,0,3).
        # Reading the second component gives 0 vs 1. The joint actions give 2 vs 3.
        ('ContactGrowth.vr', 'pi-id', 'grow_exchange', None,
         '==read(act(d,act(c,s)),act(b,act(a,t)))', '==read(act(d,act(c,s)),act(a,act(b,t)))'),
        ('ContactGrowth.vr', 'pi-id', 'grow_commute', None,
         '==act(b,act(a,act(d,act(c,t))))', '==act(b,act(a,act(c,act(d,t))))'),
        # In the same table choose (a,b,t,x)=(0,1,0,3). Advancing the
        # input just once gives 0. The pair (0,2) sends 3 to 2.
        ('ContactGrowth.vr', 'pi-id', 'grow_track', None,
         'M(act(b,act(a,i)),act(b,act(a,act(b,act(a,j)))))', 'M(act(b,act(a,i)),act(b,act(a,j)))'),
        # Coverage at t alone cannot replace a sweep. On three points let
        # d=r=g=f=id, e=(12), t=0. From (0,1), e reaches (0,2) outside
        # the closed singleton {(0,1)}, even though e and f fix t.
        ('ContactGrowth.vr', 'pi-id', 'grow_compact', None,
         'fn<i:meta X>(M(i))->M(g(i)))->M(j)', 'fn<i:meta X>(M(i))->M(g(i)))->M(t)'),
        # In act(i,j)=2i-j mod 4 take a=t=0, b=1 and y=2. D visits 2,
        # but both carriers in the orbit {0,2} give the pair image 0.
        ('ContactOrganization.vr', 'pi-id', 'organize_scan', None,
         'M(act(b,act(a,act(b,act(a,i)))))', 'M(act(b,act(a,i)))'),
        # On three points only row 0 swaps 1 and 2. With d=w=id the
        # pair (0,1) agrees at 0 but differs at the unvisited 1.
        ('ContactOrganization.vr', 'pi-id', 'organize_match', None,
         'fn<i:meta X>(M(i))->M(d(i)))->M(x)', 'fn<i:meta X>(M(i))->M(d(i)))->M(t)'),
        # Translate by 2 then negate mod 5. Reordering gives 2 at 0 instead of 3.
        ('ContactOrganization.vr', 'pi-id', 'organize_replace', None,
         'Path<X>(v(i),k(g(i))))->M(u,v)', 'Path<X>(v(i),g(k(i))))->M(u,v)'),
        # The bit flip squares to identity, yet adding it to an identity-only
        # bank adds a new program effect.
        ('ContactOrganization.vr', 'pi-id', 'organize_expand', None,
         'Path<X>(q(i),w(i)),\n    word:', 'Path<X>(q(q(i)),w(i)),\n    word:'),
        # Testing misses at y instead of t allows g=e_s to add 1 mod 3,
        # with q=(01), t=0, y=1, x=2. Both hit 1 at 0 and differ at 2.
        ('ContactOrganization.vr', 'pi-id', 'organize_need', None,
         'miss:fn<s:meta K,T:meta Type>(Path<X>(e(s,t),y))->T',
         'miss:fn<s:meta K,T:meta Type>(Path<X>(e(s,y),y))->T'),
        # Swap histories 1 and 2. The basic probe merges 0 with 1. Two
        # actions preserve this partition but one action can distinguish them.
        ('ActionGeometry.vr', 'pi-id', 'geometry_program', None,
         '(R(i,j))->R(step(a,i),step(a,j))', '(R(i,j))->R(step(a,step(a,i)),step(a,step(a,j)))'),
        # Constant key and distinct values on two histories. A decoder
        # calibrated on the first history alone need not cover the second.
        ('ActionGeometry.vr', 'pi-id', 'geometry_conflict', None,
         'right:Path<Y>(decode(key(y)),value(y))', 'right:Path<Y>(decode(key(y)),value(x))'),
        # In that same model identical histories agree, whereas the
        # two different histories in the unique fibre disagree.
        ('ActionGeometry.vr', 'pi-id', 'geometry_section', None,
         'constant:fn<i:meta X,j:meta X>(Path<K>(key(i),key(j)))',
         'constant:fn<i:meta X,j:meta X>(Path<X>(i,j))'),
        # With q(n)=n^2, S(n)=-n and x=z=1,y=-1, reversing both
        # arguments only proves joint invariance, not equality with x fixed.
        ('ActionGeometry.vr', 'pi-id', 'geometry_mirror', None,
         'fixed:Path<W>(S(x),x),sent:Path<W>(S(y),z)):B(x,z)',
         'fixed:Path<W>(S(x),y),sent:Path<W>(S(y),z)):B(x,z)'),
        # In characteristic two take q(a,b)=ab, S identity, x=(1,0)
        # and y=z=(0,1). B(x,y)=1=-1 so the fixed-scalar law is necessary.
        ('ActionGeometry.vr', 'pi-id', 'geometry_null', None,
         'fn(fn<a:meta R>(Path<R>(a,neg(a)))->Path<R>(a,zero))->Path<R>(B(x,y),zero)',
         'Path<R>(B(x,y),zero)'),
        # A three-cycle satisfies s^3=id and fails the conclusion on one letter.
        ('ActionSymmetryOrigin.vr', 'pi-id', 'symmetry_word', None,
         'undo:fn<a:meta A>()->Path<A>(s(s(a)),a)', 'undo:fn<a:meta A>()->Path<A>(s(s(s(a))),a)'),
        # With f(a,i,j)=i, s=id and OR as reader, feeding both slots in
        # the same order copies the first bit. One command separates 01 and 10.
        ('ActionSymmetryOrigin.vr', 'pi-id', 'symmetry_pair', None,
         'ev(t,f(a,i,j),f(s(a),j,i))),\n    w:W', 'ev(t,f(a,i,j),f(s(a),i,j))),\n    w:W'),
        # Use bit complement, f(a,i,j)=i XOR a and AND as reader. Command 0
        # takes 00 to 01. Repeating it from 01 gives 00, from 10 gives 11.
        ('ActionSymmetryOrigin.vr', 'pi-id', 'symmetry_run', None,
         'M(e,x,y),fn<a:meta A', 'M(e,y,x),fn<a:meta A'),
        # A first-bit reader is invariant under double complementation
        # and distinguishes u=[0] from its image even for the empty suffix.
        ('ActionSymmetryOrigin.vr', 'pi-id', 'symmetry_transport', None,
         'Path<R>(F(S(i)),F(i))', 'Path<R>(F(S(S(i))),F(i))'),
        # With the empty history, testing the mirrored suffix on both sides
        # is automatic. A first-bit reader still distinguishes [0] from [1].
        ('ActionSymmetryOrigin.vr', 'pi-id', 'symmetry_retained', None,
         'transport:fn<v:meta W>()->Path<R>(F(m(u,S(v))),F(m(S(u),v)))',
         'transport:fn<v:meta W>()->Path<R>(F(m(u,S(v))),F(m(S(u),S(v))))'),
        # In the XOR/AND example the empty history preserves 00. Substituting
        # 00 for the claimed endpoint 01 admits a spurious witness v=[0].
        ('ActionSymmetryOrigin.vr', 'pi-id', 'symmetry_break', None,
         'ev(m(u,t),z,z),ev(t,x,y)', 'ev(m(u,t),z,z),ev(t,z,z)'),
        # For all six mutants use bits, x=0, J=not, emission the identity.
        # Set s=id and act(a,i)=a XOR i. The double mirror test holds but
        # act(1,1)=0 differs from the reflected act(0,0).
        ('ActionBranchLaw.vr', 'pi-id', 'branch_update', None,
         'b(J(i)),s(b(i))),\n    transfer:fn<a:', 'b(J(J(i))),s(b(i))),\n    transfer:fn<a:'),
        # With s=not the phase has period two, yet its action changes.
        ('ActionBranchLaw.vr', 'pi-id', 'branch_fixed', None,
         'same:Path<X>(J(x),x)', 'same:Path<X>(J(J(x)),x)'),
        # One step of d=s=not separates the first action from the next.
        ('ActionBranchLaw.vr', 'pi-id', 'branch_emit', None,
         's(b(u(n,x)))))->C', 's(b(x))))->C'),
        # In each counting test take one step and k(r,i)=r+i. With d=not
        # the shifted count is 1 and the unshifted count is 0.
        ('ActionBranchLaw.vr', 'pi-id', 'branch_window', None,
         'k(c(n,d(x)),x)==k(c(n,x),u(n,x))', 'k(c(n,d(x)),x)==k(c(n,x),x)'),
        # The same shift with U=d and y=1 returns only after TWO windows.
        ('ActionBranchLaw.vr', 'pi-id', 'branch_cycle', None,
         'back:Path<X>(U(x),x)', 'back:Path<X>(U(U(x)),x)'),
        # With d=id the reflected phase lies outside the observed orbit.
        ('ActionBranchLaw.vr', 'pi-id', 'branch_balance', None,
         'shift:Path<R>(P(n,J(x)),P(n,x))', 'shift:Path<R>(P(n,J(J(x))),P(n,x))'),
        # A reflected seed can produce an oriented reading even for a projection.
        ('ActionBornLaw.vr', 'pi-id', 'born_origin', None,
         'initial:Path<X>(J(seed),seed)', 'initial:Path<X>(J(J(seed)),seed)'),
        # On a one-vertex loop a constant potential absorbs no nonzero increment.
        ('ActionBornLaw.vr', 'pi-id', 'born_flow', None,
         'Path<R>(a(h(i),r),h(j))', 'Path<R>(a(h(i),r),a(h(j),r))'),
        # Take every path weight as available, including nonzero loop weights.
        ('ActionBornLaw.vr', 'pi-id', 'born_potential', None,
         'way(o,o,t))->Path<R>(t,e)', 'way(o,o,t))->Path<R>(e,e)'),
        # A store increasing by one per step covers unequal flow for any finite run.
        ('ActionBornLaw.vr', 'pi-id', 'born_return', None,
         'back:Path<R>(H(n),H(z))', 'back:Path<R>(H(n),H(n))'),
        # One dark calibration output gives unit gain.
        ('ActionBornLaw.vr', 'pi-id', 'born_gain', None,
         'low:Path<X>(minus(x,z),x)', 'low:Path<X>(minus(x,z),z)'),
        # A mixer copying its first input can balance two copies of that input.
        ('ActionBornLaw.vr', 'pi-id', 'born_channel', None,
         'mul(k,read(pair(x,y)))', 'mul(k,read(pair(x,x)))'),
        # At unit input and unit background the second output may read three.
        ('ActionBornLaw.vr', 'pi-id', 'born_even', None,
         'zero:Path<R>(q(z),e)', 'zero:Path<R>(q(z),q(x))'),
        # With v outside the ray, q(v)=1 and q(p(t))=2t satisfy the altered mixer.
        ('ActionBornLaw.vr', 'pi-id', 'born_recursion', None,
         'Path<X>(minus(p(succ(t)),v),p(t))', 'Path<X>(minus(p(succ(t)),v),p(succ(t)))'),
        # F(n) = n(n-1) satisfies the same second difference with altered slope.
        ('ActionBornLaw.vr', 'pi-id', 'born_square', None,
         'one:Path<R>(F(succ(z)),d)', 'one:Path<R>(F(succ(z)),e)'),
        # Integer subtraction with z=0 refutes each altered one-contact
        # circuit below. In particular, reverting a wire changes its sign.
        ('ActionInterference.vr', 'pi-id', 'phase_reflect', None,
         'x:X):F(z,F(z,x))==x', 'x:X):F(z,F(z,x))==z'),
        ('ActionInterference.vr', 'pi-id', 'phase_through', None,
         'x:X,y:X):F(z,F(x,y))==F(F(z,x),F(z,y))', 'x:X,y:X):F(z,F(x,y))==F(F(z,y),F(z,x))'),
        ('ActionInterference.vr', 'pi-id', 'phase_idle', None,
         'x:X):F(x,F(z,z))==x', 'x:X):F(F(z,z),x)==x'),
        ('ActionInterference.vr', 'pi-id', 'phase_compare', None,
         'F(F(x,F(z,u)),F(y,F(z,v)))==F(F(x,y),F(z,F(u,v)))',
         'F(F(x,F(z,u)),F(y,F(z,v)))==F(F(x,y),F(z,F(v,u)))'),
        ('ActionInterference.vr', 'pi-id', 'phase_batch', None,
         '==F(F(x,F(z,y)),F(z,F(u,F(z,v))))', '==F(F(x,F(z,y)),F(z,F(u,F(v,z))))'),
        ('ActionInterference.vr', 'pi-id', 'phase_recover', None,
         '):F(x,F(z,y))==a(x,y)', '):F(x,F(y,z))==a(x,y)'),
        # With both readers projecting their first input the revised second
        # pass is legal, yet y+F(x,y)=x fails for y=1 on integer addition.
        ('ActionInterference.vr', 'pi-id', 'phase_compensate', None,
         'high:Path<X>(H(y,z),y),dark:Path<X>(F(H(y,z),F(y,z)),z)',
         'high:Path<X>(H(y,z),y),dark:Path<X>(F(H(y,z),F(y,z)),y)'),
        # F subtracts but H projects the first input. A single copy is
        # reproduced and the right input no longer contributes to H.
        ('ActionInterference.vr', 'pi-id', 'phase_common', None,
         'twin:Path<X>(H(H(y,z),F(y,z)),a(y,y))', 'twin:Path<X>(H(H(y,z),F(y,z)),y)'),
        # A constant zero F ignores its left input.
        ('ActionInterference.vr', 'pi-id', 'phase_difference', None,
         'F(t,z),t),x:X,y:X\n    ):F(x,y)', 'F(t,z),z),x:X,y:X\n    ):F(x,y)'),
        # Making H a projection preserves composition on arbitrary carriers,
        # including the noncommutative free monoid and nonassociative
        # unital binary trees respectively.
        ('ActionInterference.vr', 'pi-id', 'phase_swap', None,
         'H(i,j),a(i,j)),x:X,y:X\n    ):a(x,y)', 'H(i,j),i),x:X,y:X\n    ):a(x,y)'),
        ('ActionInterference.vr', 'pi-id', 'phase_assoc', None,
         'H(i,j),a(i,j)),x:X,y:X,w:X', 'H(i,j),i),x:X,y:X,w:X'),
        # A single sign flip does not reproduce the signal 1 over integers.
        ('ActionInterference.vr', 'pi-id', 'phase_reverse', None,
         '):F(z,F(z,y))==y', '):F(z,y)==y'),
        # Feed the difference into both contacts. The input (1,0)
        # now produces (2,-1) rather than (0,1).
        ('ActionInterference.vr', 'pi-id', 'phase_word', None,
         'V(p(i,j)),p(i,a(j,i))', 'V(p(i,j)),p(i,F(j,i))'),
        # The reading x^2 is unchanged under a half turn, but changes
        # under one signed interchange on the pair (1,0).
        ('ActionInterference.vr', 'pi-id', 'phase_passive', None,
         'L(q(J(p(i,j))),q(p(i,j)))', 'L(q(J(J(p(i,j)))),q(p(i,j)))'),
        # Subtracting t again on integers loses twice t.
        ('ActionOrderBudget.vr', 'pi-id', 'order_restore', None,
         '):F(F(x,t),F(z,t))==x', '):F(F(x,t),F(t,z))==x'),
        # Truncated subtraction passes drift at zero but identifies 0 and 1 at reference 1.
        ('ActionOrderBudget.vr', 'pi-id', 'order_cancel_signal', None,
         'F(F(i,k),F(j,k)),F(i,j)),\n    x:X,y:X,t:X,same:Path<X>(F(x,t)',
         'F(F(i,z),F(j,z)),F(i,j)),\n    x:X,y:X,t:X,same:Path<X>(F(x,t)'),
        # First projection passes the blank diagonal and forgets every reference.
        ('ActionOrderBudget.vr', 'pi-id', 'order_cancel_reference', None,
         'Path<X>(F(i,i),z),\n    drift:', 'Path<X>(F(z,z),z),\n    drift:'),
        # Right division in S3 passes drift and commutation with the identity.
        # Set a=d=identity and take b,c to be noncommuting transpositions.
        ('ActionOrderBudget.vr', 'pi-id', 'order_interchange', None,
         'Path<X>(F(F(i,j),k),F(F(i,k),j))', 'Path<X>(F(F(i,j),z),F(F(i,z),j))'),
        # Addition on integers adds the common reference twice.
        ('ActionOrderBudget.vr', 'pi-id', 'order_drift', None,
         'Path<X>(F(i,i),z),\n    med:', 'Path<X>(F(z,z),z),\n    med:'),
        # Second projection preserves the blank alone and returns the last reference.
        ('ActionOrderBudget.vr', 'pi-id', 'order_commute', None,
         'Path<X>(F(i,z),i),\n    med:', 'Path<X>(F(z,z),z),\n    med:'),
        # In the free monoid choose x=t and y a different letter.
        ('ActionOrderBudget.vr', 'pi-id', 'order_ticks', None,
         'M(m(i,t)))->M(y)', 'M(m(i,y)))->M(y)'),
        # Take d,f to be different letters and all other words empty.
        # The first coordinates then read df and fd.
        ('ActionOrderBudget.vr', 'pi-id', 'order_words', None,
         'Path<X>(m(i,j),m(j,i))', 'Path<X>(m(i,i),m(i,i))'),
        # A constant encoder and decoder keep the encoded image but lose the input.
        ('ActionOrderBudget.vr', 'pi-id', 'order_decode', None,
         'Path<P>(dec(enc(i)),i),\n    second:fn<j:meta Q>()->Path<Q>(g(f(j)),j),\n    x:P)',
         'Path<Q>(enc(dec(enc(i))),enc(i)),\n    second:fn<j:meta Q>()->Path<Q>(g(f(j)),j),\n    x:P)'),
        # Even with enc=dec=id, a constant final f identifies distinct inputs.
        ('ActionOrderBudget.vr', 'pi-id', 'order_injective', None,
         'Path<Q>(g(f(j)),j),\n    x:P,y:P', 'Path<R>(f(g(f(j))),f(j)),\n    x:P,y:P'),
        # Take F=id, x=t=0 and retain only y=1. The output 0 is lost.
        ('ActionLocalEnergy.vr', 'pi-id', 'energy_cover', None,
         'merge:Path<Y>(F(x),F(y)),keep:', 'merge:Path<Y>(F(x),F(x)),keep:'),
        # Let F(0)=F(1)=0 and F(2)=1. Deleting t=2 loses its output
        # even though the collision between x=0 and y=1 persists.
        ('ActionLocalEnergy.vr', 'pi-id', 'energy_essential', None,
         'fn(Path<X>(x,i))->Void,Path<Y>(F(i),F(t))', 'fn(Path<X>(t,i))->Void,Path<Y>(F(i),F(t))'),
        # XOR on bits protects 0 and 1 under each common word. Prefixes
        # p=0 and q=1 respectively send both points to 0.
        ('ActionLocalEnergy.vr', 'pi-id', 'energy_prefix', None,
         'right:Path<X>(run(p,y),v)', 'right:Path<X>(run(q,y),v)'),
        # On bit pairs allow flipping bit one and overwriting bit two.
        # From 00 every state is reachable, and 00,10 never merge.
        # Overwriting bit two still merges 00 and 01.
        ('ActionLocalEnergy.vr', 'pi-id', 'energy_reflect', None,
         'Path<X>(run(p,y),j))->C)->C', 'Path<X>(run(p,y),run(p,y)))->C)->C'),
        # A constant command can be undone separately by writing 0 or 1.
        ('ActionLocalEnergy.vr', 'pi-id', 'energy_return', None,
         'common:Path<W>(u,v)', 'common:Path<W>(u,u)'),
        # Integer addition with a=b=e=r=0 and q=1 refutes an unfunded transfer.
        ('ActionLocalEnergy.vr', 'pi-id', 'energy_balance', None,
         'debit:Path<E>(a,m(b,q))', 'debit:Path<E>(a,b)'),
        # With all levels zero, start(i)=i, finish(i)=0 on bits, the
        # original reservoir can still decode i while the final one cannot.
        ('ActionLocalEnergy.vr', 'pi-id', 'energy_records', None,
         'Path<S>(out(i),pack(z,finish(i)))', 'Path<S>(out(i),pack(z,start(i)))'),
        # All stocks below are nonnegative integers. If P discards all stock
        # and Q is the identity, the composite loses each extra unit.
        ('ActionReproduction.vr', 'pi-id', 'reproduction_frame', None,
         '(P(i,j))->P(m(i,t),m(j,t))', '(P(i,j))->P(m(i,t),j)'),
        # P is identity and Q consumes one. Swapping r=0 and s=1 in
        # the match admits the empty input with a=b=d=t=0 and c=1.
        ('ActionReproduction.vr', 'pi-id', 'reproduction_realize', None,
         'align:Path<X>(m(b,r),m(c,s))', 'align:Path<X>(m(b,s),m(c,r))'),
        # Two identities have a=b=c=d=0. The weakened match permits
        # r=0,s=1, so it cannot reconstruct the empty output from zero.
        ('ActionReproduction.vr', 'pi-id', 'reproduction_factor', None,
         'Path<X>(i,m(r,t)),Path<X>(j,m(s,t))', 'Path<X>(i,m(r,t)),Path<X>(j,j)'),
        # A one-unit consumption from 1 to 0 cannot execute 1 to 2.
        ('ActionReproduction.vr', 'pi-id', 'reproduction_repeat', None,
         'run:R(x,y),gain:Path<X>(y,m(x,d))', 'run:R(x,y),gain:Path<X>(x,m(y,d))'),
        # Identity followed by one-unit consumption fails at x=d=0, e=1.
        ('ActionReproduction.vr', 'pi-id', 'reproduction_cover', None,
         'q:Q(x,m(x,e))', 'q:Q(m(x,e),x)'),
        # The constant zero meter conceals a unit surplus.
        ('ActionReproduction.vr', 'pi-id', 'reproduction_conserve', None,
         '(Path<E>(q(i),e))->Path<X>(i,z)', '(Path<E>(q(i),e))->Path<X>(i,i)'),
        # An untouched catalyst can be present in the required amount
        # at both ends, with neither consumption nor production.
        ('ActionReproduction.vr', 'pi-id', 'reproduction_refill', None,
         'L(need(i),spent(i))', 'L(need(i),start(i))'),
        # With no flow and identity dynamics, distinct readings persist.
        ('ActionReproduction.vr', 'pi-id', 'reproduction_determined', None,
         'same:Path<X>(r(a),r(b))', 'same:Path<X>(r(a),r(a))'),
        # Forget the debit. A single step from stock 1 to 0 costs one.
        ('ActionReproduction.vr', 'pi-id', 'reproduction_price', None,
         'Path<X>(L(succ(i)),m(D(i),L(i)))', 'Path<X>(L(succ(i)),L(i))'),
        # A positive start n=1 still permits gap k=0 and increment d=1.
        ('ActionStockNecessity.vr', 'pi-id', 'stock_loop', None,
         'gap:positive(k)', 'gap:positive(n)'),
        # Different returns close both sums with p=0, d=1, q=t=-1.
        ('ActionStockNecessity.vr', 'pi-id', 'stock_tail', None,
         'reference:Path<X>(m(q,t),e)', 'reference:Path<X>(m(q,d),e)'),
        # One unit can pass from a to the background with b=d=0.
        ('ActionStockNecessity.vr', 'pi-id', 'stock_isolate', None,
         'fixed:Path<X>(p,q),whole', 'fixed:Path<X>(m(a,p),m(c,q)),whole'),
        # Mixing the two times admits a=b=1, c=d=0 in an empty background.
        ('ActionStockNecessity.vr', 'pi-id', 'stock_embed', None,
         'pair:Path<X>(m(a,b),m(c,d))', 'pair:Path<X>(m(a,c),m(b,d))'),
        # A second run from x=0 instead of y=1 loses the first receipt.
        ('ActionStockNecessity.vr', 'pi-id', 'stock_compose', None,
         'second:Path<X>(m(z,c),m(y,d))', 'second:Path<X>(m(z,c),m(x,d))'),
        # Two routes each receiving one and spending zero agree at the end.
        ('ActionStockNecessity.vr', 'pi-id', 'stock_net', None,
         'm(b,c)==m(d,a)', 'm(b,d)==m(a,c)'),
        # Equal gross amounts permit opposite changes from 1 to 0 and to 2.
        ('ActionStockNecessity.vr', 'pi-id', 'stock_next', None,
         'net:Path<X>(m(b,c),m(d,a))', 'net:Path<X>(m(a,b),m(c,d))'),
        # {0,2,3,...} is closed under addition, but 3 leaves remainder 1.
        ('ActionStockNecessity.vr', 'pi-id', 'stock_units', None,
         '(A(i),A(m(i,j)))->A(j)', '(A(i),A(j))->A(m(i,j))'),
        # With a constant reading and two distinct transfers each transfer
        # identifies its reading. Neither converse below follows.
        ('ActionStockNecessity.vr', 'pi-id', 'stock_observe', None,
         'fn<x:meta X,u:meta T,v:meta T>(R(x,u),R(x,v))->Path<T>(u,v)',
         'fn<x:meta X,y:meta X,u:meta T>(R(x,u),R(y,u))->Path<X>(x,y)'),
        ('ActionStockNecessity.vr', 'pi-id', 'stock_graph', None,
         '(Path<X>(read(i),read(j)))->Path<T>(flow(i),flow(j))',
         '(Path<T>(flow(i),flow(j)))->Path<X>(read(i),read(j))'),
        # A loss g=1 on the second route leaves z=x-1, revealing the route.
        ('ActionStockNecessity.vr', 'pi-id', 'stock_circulation', None,
         'second:Path<X>(m(z,m(p,g)),m(x,m(p,g)))', 'second:Path<X>(m(z,m(p,g)),m(x,p))'),
        # Zero-cost loops cannot cross p even with unit = 1.
        ('ActionAccessBasis.vr', 'pi-id', 'access_pump', None,
         'gap:L(unit,d)', 'gap:L(d,unit)'),
        # A loop spending one strictly increases the same next demand.
        ('ActionAccessBasis.vr', 'pi-id', 'access_erase', None,
         'free:L(cost(c,run(p,o)),z)', 'free:L(z,cost(c,run(p,o)))'),
        # Draw one and immediately receive it back at a single state.
        # Net is zero, but a zero reserve cannot fund the first draw.
        ('ActionAccessBasis.vr', 'pi-id', 'access_reserve', None,
         'pay:fn<a:meta A,i:meta X>()->L(draw(a,i),F(i))',
         'pay:fn<a:meta A,i:meta X>()->L(net(a,i),F(i))'),
        # Take x = y, q a bit flip, w empty and observe the bit.
        ('ActionAccessBasis.vr', 'pi-id', 'access_residual', None,
         'reply(w,step(q,x))==reply(w,step(q,y))', 'reply(w,step(q,x))==reply(w,y)'),
        # Equal visible bits can hide different second bits. Expose
        # them on the next action and let the putative update be idle.
        ('ActionAccessBasis.vr', 'pi-id', 'access_separate', None,
         'Path<K>(code(step(a,i)),update(a,code(i)))', 'Path<K>(code(i),update(a,code(i)))'),
        # Every closed set containing x contains x, even at a sink x != o.
        ('ActionAccessBasis.vr', 'pi-id', 'access_return', None,
         'M(step(a,i)))->M(o)', 'M(step(a,i)))->M(x)'),
        # For the constant action to o, the singleton {x} with x != o
        # is closed under preimages and is left after one action.
        ('ActionAccessBasis.vr', 'pi-id', 'access_trap', None,
         '(P(i))->P(step(a,i))', '(P(step(a,i)))->P(i)'),
        # A flip sends x to y = o, the empty word sends y to o.
        ('ActionAccessBasis.vr', 'pi-id', 'access_reset', None,
         'right:Path<X>(run(w,y),o)', 'right:Path<X>(run(e,y),o)'),
        # With x = 0, r = 1, u = n = 2 no nonzero multiple fits either
        # stock. All generated requests agree despite the positive gap.
        ('ActionAccessBasis.vr', 'pi-id', 'access_portion', None,
         'fits:L(u,r)', 'fits:L(r,u)'),
        # Two states both fail now. A single action makes only the
        # second successful. Drop holds but stage zero is not stable.
        ('ActionYardstick.vr', 'pi-id', 'yardstick_stable', None,
         'plateau:fn<i:meta X,j:meta X>(R(n,i,j))->R(s(n),i,j)',
         'plateau:fn<i:meta X,j:meta X>(R(s(n),i,j))->R(n,i,j)'),
        # At depth zero a permanently failing state does not preserve
        # the successes of a permanently successful one.
        ('ActionYardstick.vr', 'pi-id', 'yardstick_complete', None,
         'all:fn<t:meta W>(L(y,t))->L(x,t)', 'all:fn<t:meta W>(L(x,t))->L(y,t)'),
        # Exchange those same two states. The reverse comparison fails
        # but no word succeeds on the failing side.
        ('ActionYardstick.vr', 'pi-id', 'yardstick_refute', None,
         'failed:fn(R(n,x,y))->Void', 'failed:fn(R(n,y,x))->Void'),
        # L={u}, R={v}, P={u}, Q={u,v} gives a new witness without
        # discarding the old one, since the two become incomparable.
        ('ActionYardstick.vr', 'pi-id', 'yardstick_reverse', None,
         'fresh:fn<t:meta W>(Q(t),L(t))->R(t)', 'fresh:fn<t:meta W>(Q(t),R(t))->R(t)'),
        # Adding the old winner's only success to its rival ties them.
        ('ActionYardstick.vr', 'pi-id', 'yardstick_enlarge', None,
         'reflect:fn<t:meta W>(B(embed(t)))->R(t)', 'reflect:fn<t:meta W>(R(t))->R(t)'),
        # A witness present on the diagonal only has already been
        # lost at (d,p), yet is restored at (d,q).
        ('ActionYardstick.vr', 'pi-id', 'yardstick_square', None,
         'lost:fn(W(d,q))->Void', 'lost:fn(W(d,p))->Void'),
        # Under d the frozen pair can both fail everywhere, with only
        # the new right alternative succeeding. Under c only left wins.
        ('ActionYardstick.vr', 'pi-id', 'yardstick_frozen', None,
         'back:fn<t:meta W>(R(d,q,t))->R(d,p,t)', 'back:fn<t:meta W>(R(d,p,t))->R(d,q,t)'),
        # Store every emitted symbol, including refusals. This obeys
        # faithfulness but can calibrate from an occupied destination.
        ('ActionYardstick.vr', 'pi-id', 'yardstick_calibrate', None,
         'receipt:fn<o:meta S,u:meta V>(Token(o,u))->Made(o)',
         'receipt:fn<o:meta S,u:meta V>(Made(o))->Made(o)'),
        # A constant positive lamp conceals an actual refusal.
        ('ActionYardstick.vr', 'pi-id', 'yardstick_reader', None,
         'fn(Made(i))->Void)->Path<V>(seen(i),no)', 'fn(Made(i))->Void)->Path<V>(seen(i),yes)'),
        # The empty path would certify zero as a return under the
        # natural successor even though it has no predecessor.
        ('ActionYardstick.vr', 'pi-id', 'yardstick_program', None,
         'cycle:fn<M:meta fn(X)->Type>(M(f(x))', 'cycle:fn<M:meta fn(X)->Type>(M(x)'),
        # Zero can be tried and only its successor would succeed.
        # Without funding for a retry no phase is both tried and good.
        ('ActionYardstick.vr', 'pi-id', 'yardstick_scan', None,
         'fn(OK(i))->Void)->Try(f(i))', 'fn(OK(i))->Void)->Try(i)'),
        # Accepting both bits permits a changed pulse to pass.
        ('ActionYardstick.vr', 'pi-id', 'yardstick_reuse', None,
         'check:fn<i:meta X>(P(i))->Path<X>(i,x)', 'check:fn<i:meta X>(P(i))->Path<X>(i,i)'),
        # The old constant-zero map accepts both inputs for zero.
        # The new bit flip is injective and accepts only the second.
        ('ActionYardstick.vr', 'pi-id', 'yardstick_turn', None,
         'Path<X>(f(c,i),f(c,j)))->Path<X>(i,j)', 'Path<X>(f(d,i),f(d,j)))->Path<X>(i,j)'),
        # With two identity encodings the hidden bit flip is directly
        # observable, even before taking any actions.
        ('ActionYardstick.vr', 'pi-id', 'yardstick_rename', None,
         'Path<V>(right(h(i)),left(i))', 'Path<V>(right(i),left(i))'),
        # On the bit group put d=1 and let the new wiring omit
        # this contribution. The old phase then still succeeds.
        ('ActionYardstick.vr', 'pi-id', 'yardstick_signal', None,
         'join:Path<X>(g(u),add(f(u),d))', 'join:Path<X>(g(u),add(f(u),z))'),
        # If every phase is accepted, seek stays at one while the
        # trace controller with marker zero flips one to zero.
        ('ActionYardstick.vr', 'pi-id', 'yardstick_control', None,
         'only:fn<i:meta X>(O(i))->Path<X>(i,u),\n    stop:',
         'only:fn<i:meta X>(O(i))->Path<X>(i,i),\n    stop:'),
        # Let v=u=0 and let f flip the bit. This "stale" trace
        # holds at zero, even though the pulse would move zero.
        ('ActionYardstick.vr', 'pi-id', 'yardstick_stale', None,
         'wrong:fn(Path<X>(u,v))->Void', 'wrong:fn(Path<X>(f(u),v))->Void'),
        # Left projection in place of addition ignores the second
        # carrier. With the bit flip and d=1 the actions disagree.
        ('ActionYardstick.vr', 'pi-id', 'yardstick_combine', None,
         'Path<N>(add(k,s(m)),s(add(k,m)))', 'Path<N>(add(k,s(m)),add(k,m))'),
        # The old and new identity pulses have the same marker even
        # if an unapplied extra action flips the bit.
        ('ActionYardstick.vr', 'pi-id', 'yardstick_period', None,
         'compose:fn<i:meta X>()->Path<X>(g(i),h(f(i)))',
         'compose:fn<i:meta X>()->Path<X>(g(i),f(i))'),
        # The constant-zero extra action fixes zero but does not
        # commute with the flip that reaches one from zero.
        ('ActionYardstick.vr', 'pi-id', 'yardstick_uniform', None,
         'Path<X>(h(shift(a,i)),shift(a,h(i)))', 'Path<X>(shift(a,h(i)),shift(a,h(i)))'),
        # At deadline zero the identity action can write zero from
        # zero, whereas the bit flip cannot.
        ('ActionYardstick.vr', 'pi-id', 'yardstick_windows', None,
         'same:fn<i:meta X>()->Path<X>(f(i),g(i))', 'same:fn<i:meta X>()->Path<X>(f(i),f(i))'),
        # With a bit flip the trial phase one produces zero now,
        # even though it is distinct from zero.
        ('ActionYardstick.vr', 'pi-id', 'yardstick_collapse', None,
         'fixed:Path<X>(f(u),u)', 'fixed:Path<X>(f(u),x)'),
        # Identity local codes distinguish two different histories
        # before any command. The altered right premise uses p again.
        ('ActionMotive.vr', 'pi-id', 'motive_survivor', None,
         'right:R(k,q,u)', 'right:R(k,p,u)'),
        # If the left code contains the whole bit, its decoder is
        # exact even when the right code is constant.
        ('ActionMotive.vr', 'pi-id', 'motive_joint', None,
         'same:Path<X>(l(p),l(q))', 'same:Path<X>(l(p),l(p))'),
        # The old machine accepts ab, the new one loops on a only.
        # Matching the previous old state would forget the pending b.
        ('ActionMotive.vr', 'pi-id', 'motive_simulate', None,
         'E(p,d,l,q),R(j,q)', 'E(p,d,l,q),R(i,q)'),
        # The old side can answer only the first event and the new
        # side only the second. Neither survives the two-event word.
        ('ActionMotive.vr', 'pi-id', 'motive_damage', None,
         'E(j,d,k),M(step(i,d),step(j,d),t)', 'E(i,d,k),M(step(i,d),step(j,d),t)'),
        # Unconditional deletion now satisfies keep, even when a
        # reply is possible on every event.
        ('ActionMotive.vr', 'pi-id', 'motive_filter', None,
         '(P(i),E(cell(i),d,k))->P(next(i,d))', '(P(next(i,d)),E(cell(i),d,k))->P(next(i,d))'),
        # Disjoint singleton languages also have a forward witness.
        ('ActionMotive.vr', 'pi-id', 'motive_strict', None,
         'includeAll:fn<t:meta W>(A(t))->B(t)', 'includeAll:fn<t:meta W>(A(t))->A(t)'),
        # With P and Q disjoint singletons, a witness in Q is lost
        # by P. The altered check on Q alone misses reverse survival.
        ('ActionMotive.vr', 'pi-id', 'motive_select', None,
         'safe:fn<t:meta W>(P(t),fn(Q(t))->Void)->Void', 'safe:fn<t:meta W>(Q(t),fn(Q(t))->Void)->Void'),
        # With b=c=1, load 2 is too costly after writing even when
        # a backup survives and holding would have lost the original.
        ('ActionMotive.vr', 'pi-id', 'motive_price', None,
         'light:L(load(a),b)', 'light:L(load(a),m(b,c))'),
        # At need=b=1 and total=2, requiring the entire initial
        # stock to fit would allow a false refusal despite a live site.
        ('ActionMotive.vr', 'pi-id', 'motive_loss', None,
         'available:fn(Here,L(need,b))->Write', 'available:fn(Here,L(total,b))->Write'),
        # Without monotonicity both sites may be live, Spare true,
        # Total false. Writing then succeeds without losing the first.
        ('ActionMotive.vr', 'pi-id', 'motive_gain', None,
         'more:fn(Spare)->Total', 'more:fn(Total)->Spare'),
        # A singleton menu disabling only writing permits robust
        # retention of the original without a birth.
        ('ActionMotive.vr', 'pi-id', 'motive_demand', None,
         'lost:fn(Hold(a))->Void', 'lost:fn(Write(a))->Void'),
        # A pause can toggle a context bit while retaining the mark.
        # Matching the later context may change an action using it.
        ('ActionMotive.vr', 'pi-id', 'motive_transfer', None,
         'matched:Path<K>(context(host),context(x))', 'matched:Path<K>(context(host),context(y))'),
        # Different traces can encode the signs exactly, with identity
        # transfer, reporting and decoding and the empty experiment.
        ('ActionMotive.vr', 'pi-id', 'motive_conflict', None,
         'shared:Path<X>(mark(a),mark(b))', 'shared:Path<X>(mark(a),mark(a))'),
        # A constant comparison update erases the predecessor value.
        # Fixing the successor then does not identify the predecessor.
        ('ActionMotive.vr', 'pi-id', 'motive_anchor', None,
         'Path<V>(change(i,b),change(j,b))', 'Path<V>(i,j)'),
        # Flipping only one endpoint of a binary agreement edge
        # violates that comparison without changing the anchored end.
        ('ActionMotive.vr', 'pi-id', 'motive_mask', None,
         'Path<V>(r(i),r(j))', 'Path<V>(r(i),r(i))'),
        # Let the next physical bit reveal the tag. With identity
        # update, checking only the result admits that disclosure.
        ('ActionMotive.vr', 'pi-id', 'motive_world', None,
         'physical(step(a,i)),update(a,physical(i))', 'physical(step(a,i)),update(a,physical(step(a,i)))'),
        # Keeping just the survivor fails after two contacts that
        # first spare only the left and then only the right.
        ('ActionMotive.vr', 'pi-id', 'motive_rebuild', None,
         'Spared(d,k))->Live(step(i,d),j)', 'Spared(d,k))->Live(step(i,d),k)'),
        # Adding a previously absent Q leaves its forward persistence
        # intact, yet revives the other entry and changes the trace.
        ('ActionMotive.vr', 'pi-id', 'motive_record', None,
         'previous:fn<d:meta D,i:meta S>(Q(next(d,i)))->Q(i)',
         'previous:fn<d:meta D,i:meta S>(Q(i))->Q(next(d,i))'),
        # Counting the empty word as a return lets the successor on
        # naturals pass at x=0, which has no predecessor.
        ('ActionOwnGoal.vr', 'pi-id', 'owngoal_cycle', None,
         'cycle:fn<M:meta fn(X)->Type>(M(f(x))', 'cycle:fn<M:meta fn(X)->Type>(M(x)'),
        # Toggle f, identity g, z=1 and x=0. Two g pulses return z
        # without ever supplying the inherited zero.
        ('ActionOwnGoal.vr', 'pi-id', 'owngoal_opposed', None,
         'second:Path<X>(g(g(z)),x)', 'second:Path<X>(g(g(z)),z)'),
        # A first success after exactly two steps cannot be moved
        # back to a one-step deadline.
        ('ActionOwnGoal.vr', 'pi-id', 'owngoal_extend', None,
         'h:W(x,t)):W(x,s(t))', 'h:W(x,s(s(t)))):W(x,s(t))'),
        # On a three-cycle, only phase 1 is ready. From phase 0 a
        # budget of one suffices. From phase 2 it does not.
        ('ActionOwnGoal.vr', 'pi-id', 'owngoal_include', None,
         'h:W(x,t)):W(f(x),t)', 'h:W(x,t)):W(f(f(x)),t)'),
        # A ready state followed by a nonready one already covers
        # all deadlines, so no strictly new window can appear.
        ('ActionOwnGoal.vr', 'pi-id', 'owngoal_gain', None,
         'unready:fn(A(x))->Void', 'unready:fn(A(f(x)))->Void'),
        # A hit two pulses away at d=0 gives no one-pulse success.
        ('ActionOwnGoal.vr', 'pi-id', 'owngoal_reason', None,
         'newWindow:W(f(x),d)', 'newWindow:W(f(f(x)),d)'),
        # If f sends both u and x to x, with u distinct from x,
        # the second pulse still leaves a successful proposal.
        ('ActionOwnGoal.vr', 'pi-id', 'owngoal_harm', None,
         'u:X,moves:fn(Path<X>(f(x),x))->Void', 'u:X,moves:fn(Path<X>(f(x),u))->Void'),
        # A positive budget would allow an occupied slot to be
        # silently replaced. A zero budget still requires a real blank.
        ('ActionOwnGoal.vr', 'pi-id', 'owngoal_reserve', None,
         'fn(P(slot,f(i),stock))->T', 'fn(P(blank,f(i),stock))->T'),
        # Identity f traps the unready state. An unchecked command
        # can jump directly to a different, ready state.
        ('ActionOwnGoal.vr', 'pi-id', 'owngoal_neutral', None,
         'E(i,j),fn(Path<X>(j,i))->C', 'E(i,j),fn(Path<X>(j,j))->C'),
        # A controller that always waits misses a one-pulse deadline.
        ('ActionOwnGoal.vr', 'pi-id', 'owngoal_scan', None,
         'fn(fn(A(i))->Void,Path<X>(c(i),f(i)))', 'fn(fn(A(i))->Void,Path<X>(c(i),i))'),
        # A jump to a ready state is impossible by waiting or by
        # the identity pulse, even if an unrestricted controller does it.
        ('ActionOwnGoal.vr', 'pi-id', 'owngoal_sound', None,
         'fn(Path<X>(c(i),i))->C,fn(Path<X>(c(i),f(i)))', 'fn(Path<X>(c(i),c(i)))->C,fn(Path<X>(c(i),f(i)))'),
        # A two-step detour to an absorbing goal meets the relaxed
        # promise one tick late, but fails the first one-step deadline.
        ('ActionOwnGoal.vr', 'pi-id', 'owngoal_continue', None,
         'meets:fn<n:meta N>(W(x,n))->A(run(x,n))', 'meets:fn<n:meta N>(W(x,n))->A(run(x,s(n)))'),
        # Ignoring the consumed tick permits y=x even when f(x)
        # would immediately succeed and x would not.
        ('ActionOwnGoal.vr', 'pi-id', 'owngoal_force', None,
         'onAdvance:fn<n:meta N>(W(x,s(n)))', 'onAdvance:fn<n:meta N>(W(x,n))'),
        # Let x and f(x) both be ready, f(f(x)) unready, and d=0.
        # Advancing once is then just as timely as waiting.
        ('ActionOwnGoal.vr', 'pi-id', 'owngoal_retreat', None,
         'loss:fn(W(f(x),d))->Void', 'loss:fn(W(f(f(x)),d))->Void'),
        # A reset to x fixes x and erases the next phase of a toggle.
        ('ActionOwnGoal.vr', 'pi-id', 'owngoal_delay', None,
         'lag(f(i)),f(lag(i))', 'lag(f(i)),lag(i)'),
        # Own emission is zero, hearing is addition and B={0}. An
        # unchecked peer unit at the writing pulse corrupts the word.
        ('ActionOwnGoal.vr', 'pi-id', 'owngoal_channel', None,
         'peer:B(w)', 'peer:B(send(u))'),
        # Row-major table 120/210/122 on 0,1,2 satisfies (uv)v=u(vv).
        # Seed 0 gives 0(0(00))=0 and (((00)0)0)=1 at four leaves.
        ('ActionIndividuation.vr', 'pi-id', 'individuation_normal', None,
         'D(f(u,f(v,w)),f(f(u,v),w))', 'D(f(u,f(v,v)),f(f(u,v),v))'),
        # A single turn x -> y reaches the common normal y. Testing
        # only loops puts no restriction on distinct readings at x,y.
        ('ActionIndividuation.vr', 'pi-id', 'individuation_equal', None,
         'quiet:fn<a:meta X,b:meta X>(R(n,a,b))', 'quiet:fn<a:meta X,b:meta X>(R(n,b,b))'),
        # With addition and unit leaves the same triple now appears
        # under two different contexts, with outputs 4 and 6.
        ('ActionIndividuation.vr', 'pi-id', 'individuation_turn', None,
         'M(m(i,j),f(u,w),f(v,w))', 'M(m(i,j),f(u,w),f(v,v))'),
        # One visible turn from x to y. Q contains only y, so no
        # incoming prefix certificate exists at the source x.
        ('ActionIndividuation.vr', 'pi-id', 'individuation_first', None,
         'start:Q(x)', 'start:Q(y)'),
        # On bits let f(i,j)=1-i, e=0. The left triple returns e
        # while the right triple reads 1.
        ('ActionIndividuation.vr', 'pi-id', 'individuation_three', None,
         'same:Path<Y>(read(f(f(e,e),e)),read(f(e,f(e,e))))', 'same:Path<Y>(read(f(f(e,e),e)),read(e))'),
        # Swapping two input bits twice fixes an asymmetric command
        # as well. Writing the pair (0,1) breaks the diagonal.
        ('ActionIndividuation.vr', 'pi-id', 'individuation_symmetry', None,
         'M(i),Path<A>(flip(a),a)', 'M(i),Path<A>(flip(flip(a)),a)'),
        # The left site copies the right bit while the right toggles.
        # Updating in opposite orders disagrees on the left.
        ('ActionIndividuation.vr', 'pi-id', 'individuation_commute', None,
         'Path<X>(l(i),l(j)))->Path<X>(l(L(a,i))', 'Path<X>(r(i),r(j)))->Path<X>(l(L(a,i))'),
        # Set the right bit to one, then query the left by copying
        # the right. Repeating the set before the query is idempotent.
        ('ActionIndividuation.vr', 'pi-id', 'individuation_orbit', None,
         'own(a,peer(b,i)),peer(b,own(a,i))', 'own(a,peer(b,i)),peer(b,own(a,peer(b,i)))'),
        # Under ordinary addition only the zero pulse is silent.
        # One peer pulse w=1 already changes the result.
        ('ActionIndividuation.vr', 'pi-id', 'individuation_packet', None,
         'quiet:Path<X>(hear(o,w),o)', 'quiet:Path<X>(hear(o,z),o)'),
        # Returning the local period i satisfies the altered balance.
        # A residue modulo two notices a foreign period of three.
        ('ActionIndividuation.vr', 'pi-id', 'individuation_tune', None,
         'm(i,rest(m(i,j),i)),m(i,j)', 'm(i,rest(m(i,j),i)),m(i,i)'),
        # Hearing by addition, B={0}. A second execution with v=1
        # escapes while the first receives only u=0.
        ('ActionIndividuation.vr', 'pi-id', 'individuation_feedback', None,
         'M(i,j),B(u),B(v)', 'M(i,j),B(u),B(u)'),
        # With f(i,j)=1-i, e=0 the triples differ. An invented prior
        # occupant on the second side would give x=y=0 instead.
        ('ActionIndividuation.vr', 'pi-id', 'individuation_memory', None,
         'y,f(save(blank,q),save(full(e),p))', 'y,f(save(full(e),q),save(full(e),p))'),
        # For two toggling maps the empty trial hits the target.
        # A single extra pulse leaves it.
        ('ActionIndividuation.vr', 'pi-id', 'individuation_repair', None,
         'rest:Path<X>(correct(y),y)', 'rest:Path<X>(correct(y),step(y))'),
        # A receiver which echoes its description can split on one
        # common pulse if the descriptions differ, even with f constant.
        ('ActionIndividuation.vr', 'pi-id', 'individuation_distinct', None,
         'same:Path<X>(p,q)', 'same:Path<X>(p,p)'),
        # Testing the right side only before t permits both sites
        # to stop at t and issue exactly the same command.
        ('ActionIndividuation.vr', 'pi-id', 'individuation_stop', None,
         'late:fn<i:meta N>(L(i,u),Path<X>(r(i),y))', 'late:fn<i:meta N>(L(i,t),Path<X>(r(i),y))'),
        # Read whether the word ends in ac. With x=a,u=b and y=v=c,
        # tests forced to end in a miss the difference at empty p,t.
        ('ActionAutonomy.vr', 'pi-id', 'autonomy_future', None,
         'read(cat(cat(h,x),s),j),read(cat(cat(h,u),s),j)',
         'read(cat(cat(h,x),cat(s,x)),j),read(cat(cat(h,u),cat(s,x)),j)'),
        # If both effects are word equality, a and b are individually
        # available on the diagonal, but ab and ba cannot be paired.
        ('ActionAutonomy.vr', 'pi-id', 'autonomy_closed', None,
         'second:Can(u,v)):Can(cat(x,u),cat(y,v))', 'second:Can(u,v)):Can(cat(x,u),cat(v,y))'),
        # Can(i,j) iff i <= j for natural counts. A simultaneous tick
        # and a right tick never implement a left tick alone.
        ('ActionAutonomy.vr', 'pi-id', 'autonomy_assemble', None,
         'left:fn<a:meta A>()->Can(letter(a),e)', 'left:fn<a:meta A>()->Can(letter(a),letter(a))'),
        # Identical displays can simulate either program in tandem,
        # but cannot isolate a program with a nonempty effect.
        ('ActionAutonomy.vr', 'pi-id', 'autonomy_extract', None,
         'Path<Y>(r(h,w),r(h,j))', 'Path<Y>(r(h,w),r(h,i))'),
        # Two parity clocks both reset at t+k with t=k=1.
        ('ActionAutonomy.vr', 'pi-id', 'autonomy_phase', None,
         'late:Path<Y>(r(t),r(z))', 'late:Path<Y>(r(add(t,k)),r(z))'),
        # A parity clock returns at k=2 and k+2, but not at 1.
        ('ActionAutonomy.vr', 'pi-id', 'autonomy_adjacent', None,
         'second:Path<Q>(p(s(k)),p(z))', 'second:Path<Q>(p(s(s(k))),p(z))'),
        # One round with c=0, gain=1, loss=0 would pay both types 1.
        ('ActionAutonomy.vr', 'pi-id', 'autonomy_cycles', None,
         'Path<Q>(b(t),m(c(t),loss(t)))', 'Path<Q>(b(t),m(c(t),gain(t)))'),
        # Reversing the compensation allows x=g=0 and y=l=d=1.
        ('ActionAutonomy.vr', 'pi-id', 'autonomy_margin', None,
         'surplus:Path<Q>(g,m(l,d))', 'surplus:Path<Q>(l,m(g,d))'),
        # At k=0,u=1, checking positivity of an unused rate permits
        # both lineages to vanish in one generation.
        ('ActionAutonomy.vr', 'pi-id', 'autonomy_inherit', None,
         'M(n(i,m(k,u)),n(j,k))', 'M(n(i,k),n(j,k))'),
        # With a=1 and no further generations the first type survives.
        ('ActionAutonomy.vr', 'pi-id', 'autonomy_extinct', None,
         'M(n(a,z),n(b,z))', 'M(n(a,a),n(b,z))'),
        # A successful transition can change the active type. If
        # only the new type succeeds next, the seed misses that hit.
        ('ActionAutonomy.vr', 'pi-id', 'autonomy_cohort', None,
         '(Born(a,i,j))->Path<X>(j,i)', '(Born(a,i,j))->Path<X>(j,j)'),
        # One success on the second side only gives x=1 and y=2.
        ('ActionAutonomy.vr', 'pi-id', 'autonomy_ratio', None,
         'lead:Path<N>(a,add(b,d))', 'lead:Path<N>(b,add(a,d))'),
        # At c=1,d=2 the duplicated transfer leaves an equal half.
        # The tie returns 4, not the proposed common output 2.
        ('ActionReceiver.vr', 'pi-id', 'receiver_bridge', None,
         'strict:fn(L(m(c,c),d))->Void', 'strict:fn(L(m(d,d),c))->Void'),
        # Merely ordering the centers is compatible with overlap.
        # Both can equal 1 and release the entire amount 2.
        ('ActionReceiver.vr', 'pi-id', 'receiver_limit', None,
         'apart:L(m(c,c),d)', 'apart:L(c,d)'),
        # c=1,a=3 with only the intact outputs 2 and 6. The weaker
        # floor allows distinct keys without 2 equalling 3.
        ('ActionReceiver.vr', 'pi-id', 'receiver_boundary', None,
         '(Out(c,u))->L(a,u)', '(Out(c,u))->L(c,u)'),
        # Transferring the whole half u=c makes a tie. Its only
        # required output is then the intact boundary amount a.
        ('ActionReceiver.vr', 'pi-id', 'receiver_portion', None,
         'strict:fn(L(c,u))->Void', 'strict:fn(L(m(c,c),u))->Void'),
        # Idempotently reset the hidden bit. The next local action
        # exposes it, even if the immediate reading was unchanged.
        ('ActionReceiver.vr', 'pi-id', 'receiver_local', None,
         'reply(t,other(b,i)),reply(t,i)', 'reply(t,other(b,i)),reply(t,other(b,other(b,i)))'),
        # Two keys each read the entire shared reserve. Either
        # recipient can take the sole unit and erase the other claim.
        ('ActionReceiver.vr', 'pi-id', 'receiver_joint', None,
         'Path<K>(key(j,y),key(j,b))', 'Path<K>(key(j,y),key(j,y))'),
        # A free step can create one unreported unit if its final
        # stock is also used as the initial stock in the ledger.
        ('ActionReceiver.vr', 'pi-id', 'receiver_funding', None,
         'L(m(stock(j),draw(a,i)),m(stock(i),give(a,i)))',
         'L(m(stock(j),draw(a,i)),m(stock(j),give(a,i)))'),
        # One shared carrier and a silent initial reading. The two
        # logical successors require different carriers and readings,
        # while the physical transition keeps the original occupants.
        ('ActionReceiver.vr', 'pi-id', 'receiver_family', None,
         'N(a,z,u))->R(step(a,i),u)', 'N(a,z,u))->R(i,u)'),
        # Let every positive amount beat zero, but let the smaller of
        # two positive shares win. Merely preserving the first win
        # gives no way to test the pooled tie at (1+1,2+0).
        ('ActionDivision.vr', 'pi-id', 'division_forbid', None,
         '(W(i,j),W(u,v))->W(m(i,u),m(j,v))', '(W(i,j),W(u,v))->W(i,j)'),
        # If zero may win, strict less-than meets all the remaining
        # conditions and no solo win against zero triggers pooling.
        ('ActionDivision.vr', 'pi-id', 'division_winner', None,
         '(W(i,j),Path<Q>(i,z))->Void', '(W(i,j),Path<Q>(i,j))->Void'),
        # Reusing the delivered t as funding lets 1 become 2 from
        # empty reserves, with a claimed shortfall of one.
        ('ActionDivision.vr', 'pi-id', 'division_debit', None,
         'balance:L(m(t,p),m(s,r))', 'balance:L(m(t,p),m(s,m(r,t)))'),
        # Start with one, spend one to turn 1 into 2. Carrying the
        # pre-trial reserve forward would retain the spent unit.
        ('ActionDivision.vr', 'pi-id', 'division_series', None,
         'L(m(t,p),m(s,r)))->M(m(u,g),p)', 'L(m(t,p),m(s,r)))->M(m(u,g),r)'),
        # The empty run exists for every requested horizon if the
        # obligation to deliver that many debits is dropped.
        ('ActionDivision.vr', 'pi-id', 'division_exhaust', None,
         'M(m(u,g),p))->M(d,f))->C)->C', 'M(m(u,g),p))->M(z,f))->C)->C'),
        # c=d=g=1 and a=2 on the integers leave no intermediate
        # sample when the extra gap has not been reserved.
        ('ActionDivision.vr', 'pi-id', 'division_below', None,
         'room:L(m(m(c,d),g),a)', 'room:L(m(c,d),a)'),
        # c=2, a=4, g=2. Merely excluding increments below c instead
        # of below a misses d=1 and the allowed return t=5.
        ('ActionDivision.vr', 'pi-id', 'division_successor', None,
         'fn(L(a,m(c,d)))->Void)->Void', 'fn(L(c,m(c,d)))->Void)->Void'),
        # For c=2, a=3 the largest input 4 can return 4 for free.
        # Service on that input alone misses the smaller allowed 3.
        ('ActionDivision.vr', 'pi-id', 'division_floor', None,
         'fn(L(s,c))->Void,L(s,m(c,c)),fn(L(g,z))->Void',
         'fn(L(s,c))->Void,Path<Q>(s,m(c,c)),fn(L(g,z))->Void'),
        # Skipping the head in the running sum prices a single unit
        # at zero, even though the empty source cannot pay it.
        ('ActionDivision.vr', 'pi-id', 'division_probe', None,
         'M(cons(d,v),m(d,s))', 'M(cons(d,v),s)'),
        # With string concatenation, removing a then b from "ab"
        # leaves "ba" in the other account. It cannot pay a first.
        ('ActionDivision.vr', 'pi-id', 'division_restore', None,
         '):B(rev(w),q,p,y,x)', '):B(w,q,p,y,x)'),
        # Calibrating to x alone lets x=1 and y=2 both pay a
        # single unit despite unequal shares.
        ('ActionDivision.vr', 'pi-id', 'division_verdict', None,
         'total:Path<Q>(m(x,y),m(c,c))', 'total:Path<Q>(m(x,y),m(c,y))'),
        # An idle physical step preserves the original occupants.
        # The two logical successors can have disjoint private slots.
        ('ActionNecessity.vr', 'pi-id', 'channel_overlap', None,
         'N(a,z,u))->R(step(a,i),u),\n    x:X,y:X,b:Z', 'N(a,z,u))->R(i,u),\n    x:X,y:X,b:Z'),
        # Two stable bits using a single physical slot and a constant
        # probe can still disagree if logical replies ignore that probe.
        ('ActionNecessity.vr', 'pi-id', 'channel_predict', None,
         'Path<Y>(reply(d,e,i),see(d,o))', 'Path<Y>(reply(d,e,i),reply(d,e,i))'),
        # A single listed slot holds both bits. One representative
        # cannot cover both keys if the key is the hidden bit.
        ('ActionNecessity.vr', 'pi-id', 'channel_cover', None,
         'Path<K>(key(i),key(j)),\n    nil:T', 'Path<K>(key(i),key(i)),\n    nil:T'),
        # Both upper layers are singletons. Only physical 0 realizes
        # the intermediary. A flip to 1 preserves no such witness.
        ('ActionNecessity.vr', 'pi-id', 'channel_compose', None,
         '(N(a,z,u),S(u,e))->C', '(N(a,z,u),S(u,d))->C'),
        # One slot and both physical outcomes. Each index allows just
        # its own bit. Realizability of each demand does not suffice.
        ('ActionNecessity.vr', 'pi-id', 'channel_pack', None,
         '(actual(q,place(i),o))->allow(i,q,o)', '(allow(i,q,o))->actual(q,place(i),o)'),
        # For a one-command conflict, only the right side can move.
        # There is no shared completion and no left-only edge either.
        ('ActionNecessity.vr', 'pi-id', 'channel_bypass', None,
         'fn<u:meta Z>(N(a,i,z,u))->C', 'fn<u:meta Z>(N(a,j,z,u))->C'),
        # Two distinct fixed keys with disjoint supports. The empty
        # route from x ends at x without returning to the key of o.
        ('ActionNecessity.vr', 'pi-id', 'channel_return', None,
         'finish:R(o,t)', 'finish:R(x,t)'),
        # c(x)=1, c(o)=2, b=4. Returning from z=2 to t=3 gains a
        # unit. The two disjoint bands need not have the same key.
        ('ActionNecessity.vr', 'pi-id', 'channel_reduce', None,
         'noGain:L(t,z)', 'noGain:L(z,t)'),
        # a=1, h=c=2, b=4. Stopping a level early records only 2,
        # which lies exactly at the excluded lower endpoint.
        ('ActionNecessity.vr', 'pi-id', 'channel_levels', None,
         'cut:fn(L(twice(h),b))->Void', 'cut:fn(L(twice(twice(h)),b))->Void'),
        # Each key admits only its peak. A reset from peak 1 to the
        # initial peak 2 has a logical return but must gain physically.
        ('ActionNecessity.vr', 'pi-id', 'channel_lift', None,
         'ordered:L(peak(key(o)),peak(key(x)))', 'ordered:L(peak(key(x)),peak(key(o)))'),
        # Two panels containing only the empty word always agree, yet
        # a single shift can bring different hidden bits into view.
        ('ActionPredictive.vr', 'pi-id', 'predictive_plateau', None,
         '(short(t))->longer(cons(a,t))', '(short(t))->longer(t)'),
        # With a single edge s -> r, an idle command preserves the
        # destination value and cannot transport a different source bit.
        ('ActionPredictive.vr', 'pi-id', 'predictive_route', None,
         'read(dst(d),step(d,i)),read(src(d),i)', 'read(dst(d),step(d,i)),read(dst(d),i)'),
        # Write one at s, copy s -> r. The singleton {s} is backward
        # closed and r no longer blank.
        ('ActionPredictive.vr', 'pi-id', 'predictive_frozen', None,
         '(E(u,v),F(u))->F(v)', '(E(u,v),F(v))->F(u)'),
        # The singleton sink {r} is forward closed. Copying s -> r can
        # expose different bits at s despite initial agreement at r.
        ('ActionPredictive.vr', 'pi-id', 'predictive_cone', None,
         '(E(u,v),B(v))->B(u)', '(E(u,v),B(u))->B(v)'),
        # The image {0} is left by a flip. Merely representing each
        # unadvanced state puts no constraint on the successor.
        ('ActionPredictive.vr', 'pi-id', 'predictive_capture', None,
         'Path<X>(step(a,rep(k)),rep(l))', 'Path<X>(rep(k),rep(l))'),
        # Without monochromatic thinning, one natural-valued site
        # returning its row index separates all strictly ordered pairs.
        ('ActionPredictive.vr', 'pi-id', 'predictive_panel', None,
         'Path<Y>(b(g(i)),b(g(j)))', 'Path<Y>(b(g(i)),b(g(i)))'),
        # A universal left relation tolerates sending different hidden
        # bits. Copy them to two equal receivers with equality on Y.
        ('ActionPredictive.vr', 'pi-id', 'predictive_exchange', None,
         'Path<U>(left(i),left(j))', 'Path<U>(left(i),left(i))'),
        # A constant reply to either hidden bit has a right inverse
        # when Y is a singleton. The constant code predicts it exactly.
        ('ActionPredictive.vr', 'pi-id', 'predictive_leak', None,
         'fn<u:meta U>()->Path<U>(decode(reply(u)),u)', 'fn<v:meta Y>()->Path<Y>(reply(decode(v)),v)'),
        # Target bits (0,1). First site setter writes 0. Second setter
        # writes 1 at the first site, then copies it to the second.
        # Running the old program first produces (1,1) from every start.
        ('ActionPredictive.vr', 'pi-id', 'predictive_program', None,
         'M(more(v,s),cat(b,w))', 'M(more(v,s),cat(w,b))'),
        # Drop persistence of the target predicate. Each bit reaches
        # zero in at most one flip, yet no word of flips sends both
        # bits there. The singleton target is not closed under a flip.
        ('ActionPredictive.vr', 'pi-id', 'predictive_steer', None,
         '(Returns(i))->Returns(run(v,i))', '(Returns(i))->Returns(i)'),
        # Reverse just the first projection. Pair two distinct leaves, with
        # X the two labels and act returning the first operand.
        ('ActionSelection.vr', 'pi-id', 'selection_graph', None,
         'p(pair(u,v)),node(p(u),p(v))', 'p(pair(u,v)),node(p(v),p(u))'),
        # Let different runs choose different leaves, with the same two
        # labelled inputs in each. Local generation alone cannot fix t.
        ('ActionSelection.vr', 'pi-id', 'selection_uniform', None,
         'Path<T>(p(r),t)', 'Path<T>(p(r),p(r))'),
        # Opposite projections on two letters preserve the reversed
        # version of the equality relation. They disagree at node(0,1).
        ('ActionSelection.vr', 'pi-id', 'selection_transport', None,
         'R(a(x,p),b(y,q))', 'R(a(x,p),b(q,y))'),
        # Every evaluator obeys its step rule, including at distinct leaves.
        ('ActionSelection.vr', 'pi-id', 'selection_unique', None,
         'same:Path<T>(ev(s),ev(t))', 'same:Path<T>(ev(node(s,t)),node(ev(s),ev(t)))'),
        # Identify 0 with 1. Return the first operand except that 1 acting
        # on 0 gives 2. Self-applications miss this off-diagonal failure.
        ('ActionSelection.vr', 'pi-id', 'selection_diagonal', None,
         'mark(act(u,v)),combine(mark(u),mark(v))', 'mark(act(u,u)),combine(mark(u),mark(u))'),
        # With two distinct inputs each result is individually available
        # on the diagonal. This does not generate their cross pair.
        ('ActionSelection.vr', 'pi-id', 'selection_rectangle', None,
         ')->M(a,b),\n    s:X,t:X', ')->M(a,a),\n    s:X,t:X'),
        # On a three-cycle P steps backward but d and next step forward.
        # With q identity and equal binary operations, one step separates them.
        ('ActionSelection.vr', 'pi-id', 'selection_successor', None,
         'baseline:fn<i:meta X>()->P(i,d(i))', 'baseline:fn<i:meta X>()->P(d(i),i)'),
        # Take r((a,b),(c,e))=(a,e), m the first projection, and inputs
        # b,e with different right coordinates. Reversing that pair fails.
        ('ActionSelection.vr', 'pi-id', 'selection_splice', None,
         'r(m(a,c),m(b,e))))->K', 'r(m(a,c),m(e,b))))->K'),
        # With the same r but m returning the transpose of its first input,
        # testing exchange only on identical arms misses the mixed input
        # obtained by combining (0,0) and (1,1). A two-leaf term suffices.
        ('ActionSelection.vr', 'pi-id', 'selection_factors', None,
         'Path<X>(m(r(a,b),r(c,e)),r(m(a,c),m(b,e))),\n    left:fn<u:meta T',
         'Path<X>(m(r(a,a),r(c,c)),r(m(a,c),m(a,c))),\n    left:fn<u:meta T'),
        # Two distinct leaves with no initial equations refute a diagonal-only
        # derivation. Opposite projections on two letters refute a reversed embedding.
        ('ActionCongruence.vr', 'pi-id', 'composition_derivation', None,
         ')->C(s,t)):val(s)==val(t)', ')->C(s,s)):val(s)==val(t)'),
        ('ActionCongruence.vr', 'pi-id', 'composition_embedding', None,
         'embed(a(x,y)),b(embed(x),embed(y))', 'embed(a(x,y)),b(embed(y),embed(x))'),
        # With R equality and P the order 0 <= 1, choose x=y=0 and a=b=u=v=1.
        # A forward transfer exists while the reverse fails. Both routes hit 1.
        ('ActionCongruence.vr', 'pi-id', 'composition_exclude', None,
         'miss:fn<z:meta X>(P(y,z),R(b,z))', 'miss:fn<z:meta X>(P(z,y),R(b,z))'),
        ('ActionCongruence.vr', 'pi-id', 'composition_related', None,
         ')->C)->C):R(u,v)', ')->C)->C):R(u,y)'),
        ('ActionCongruence.vr', 'pi-id', 'composition_lift', None,
         'accept:fn<z:meta X>(P(y,z),R(a,z))', 'accept:fn<z:meta X>(P(z,y),R(a,z))'),
        # P equality, q identity, m and tick second projections. x=a=0 and y=1.
        ('ActionCongruence.vr', 'pi-id', 'composition_obstacle', None,
         'same:Path<Y>(q(x),q(y))', 'same:Path<Y>(q(x),q(x))'),
        # Dot product on Z^2 with S(a,b)=(a,-b), T(a,b)=(b,a) refutes
        # each alteration. Take x=(1,0), y=(0,1) except y=x for square.
        ('ResponseSwitch.vr', 'pi-id', 'response_switch_skew', None,
         '==neg(B(x,S(T(y))))', '==B(x,S(T(y)))'),
        ('ResponseSwitch.vr', 'pi-id', 'response_switch_norm', None,
         'B(S(T(x)),S(T(x)))==B(x,x)', 'B(S(T(x)),T(S(x)))==B(x,x)'),
        ('ResponseSwitch.vr', 'pi-id', 'response_switch_square', None,
         'B(S(T(S(T(x)))),y)==neg(B(x,y))', 'B(S(T(S(T(x)))),y)==B(x,y)'),
        ('ResponseSwitch.vr', 'pi-id', 'response_switch_orthogonal', None,
         'x:W):B(S(T(x)),x)==zero', 'x:W):B(S(x),x)==zero'),
        ('ResponseSwitch.vr', 'pi-id', 'response_switch_intervene', None,
         'B(S(T(T(x))),T(y))==', 'B(S(T(x)),T(y))=='),
        # Dot product on Z^4 with S(a,b,c,d)=(a,b,-c,-d),
        # T(a,b,c,d)=(c,-d,a,-b), U(a,b,c,d)=(d,c,b,a).
        # Choose x=e1 and y=e2,e2,e1,e2,e4,e3 respectively.
        ('ResponseSwitch.vr', 'pi-id', 'response_switch_transport', None,
         '==neg(B(S(U(T(x))),y))', '==B(S(U(T(x))),y)'),
        ('ResponseSwitch.vr', 'pi-id', 'response_switch_triple_skew', None,
         '==neg(B(x,S(T(U(y)))))', '==B(x,S(T(U(y))))'),
        ('ResponseSwitch.vr', 'pi-id', 'response_switch_triple_square', None,
         'B(S(T(U(S(T(U(x)))))),y)==neg(B(x,y))', 'B(S(T(U(S(T(U(x)))))),y)==B(x,y)'),
        ('ResponseSwitch.vr', 'pi-id', 'response_switch_central_s', None,
         '==B(S(S(T(U(x)))),y)', '==neg(B(S(S(T(U(x)))),y))'),
        ('ResponseSwitch.vr', 'pi-id', 'response_switch_central_t', None,
         '==B(T(S(T(U(x)))),y)', '==neg(B(T(S(T(U(x)))),y))'),
        ('ResponseSwitch.vr', 'pi-id', 'response_switch_central_u', None,
         '==B(U(S(T(U(x)))),y)', '==neg(B(U(S(T(U(x)))),y))'),
        # Dot product on Z^2 split into coordinate products P and N.
        # For S(a,b)=(a,-b), x=y=(1,1) gives B=2, B(Sx,y)=0, 2P=2.
        ('ResponseSwitch.vr', 'pi-id', 'response_splitter_read', None,
         '==add(P(x,y),neg(N(x,y)))', '==add(P(x,y),N(x,y))'),
        ('ResponseSwitch.vr', 'pi-id', 'response_splitter_adjoint', None,
         'B(S(x),y)==B(x,S(y))', 'B(S(x),y)==B(x,y)'),
        ('ResponseSwitch.vr', 'pi-id', 'response_splitter_preserve', None,
         'B(S(x),S(y))==B(x,y)', 'B(S(x),y)==B(x,y)'),
        ('ResponseSwitch.vr', 'pi-id', 'response_splitter_double', None,
         '==add(B(x,y),B(S(x),y))', '==add(B(x,y),B(x,y))'),
        ('ReportDecoder.vr', 'finite', 'report_decoder', 64,
         'if (a==c)&&(b==d)', 'if (a==c)||(b==d)'),
        ('MovingRecord.vr', 'pi-id', 'moving_step', None,
         'x:X):h(x)==p(p(b(x)))', 'x:X):h(x)==p(b(x))'),
        ('MovingRecord.vr', 'pi-id', 'moving_force', None,
         'step:fn<i:meta X>()->Path<X>(h(i),p(p(b(i))))', 'step:fn<i:meta X>()->Path<X>(h(i),p(b(i)))'),
        ('MovingRecord.vr', 'pi-id', 'moving_keep', None,
         'x:X):p(h(p(x)))==h(x)', 'x:X):p(h(x))==h(x)'),
        ('MovingRecord.vr', 'pi-id', 'moving_fresh', None,
         'again:Path<X>(p(q(y)),a)', 'again:Path<X>(p(q(x)),a)'),
        ('MovingRecordControls.vr', 'finite', 'moving_scan', 16,
         'else { c||d }', 'else { c }'),
        ('MovingRecordControls.vr', 'finite', 'moving_append', 128,
         '((a==c)&&(b==d))', '((a||b)==(c||d))'),
        ('ArrivalProfiles.vr', 'pi-id', 'arrival_route', None,
         'via:Path<X>(add(a,b),add(d,h))', 'via:Path<X>(add(a,b),add(a,h))'),
        ('ArrivalProfiles.vr', 'pi-id', 'arrival_merge', None,
         'same:Path<M>(r,s)', 'same:Path<M>(r,r)'),
        ('ArrivalProfiles.vr', 'pi-id', 'arrival_writer', None,
         'goal(pick(w),j),goal(x,j)', 'goal(pick(w),j),goal(pick(w),j)'),
        ('ArrivalControls.vr', 'finite', 'arrival_wait', 32,
         'ok==(!ab&&!ba)', 'ok==(!ab||!ba)'),
        ('SharedRecord.vr', 'pi-id', 'shared_retains', None,
         'Path<R>(rest(i),rest(j))', 'Path<R>(rest(i),rest(i))'),
        ('SharedRecord.vr', 'pi-id', 'shared_context', None,
         't(f(i)),t(g(i))', 't(f(i)),t(f(i))'),
        ('SharedRecord.vr', 'pi-id', 'shared_balance', None,
         'v,add(b,h)', 'v,add(a,h)'),
        ('SharedRecord.vr', 'pi-id', 'shared_rectangle', None,
         'add(add(a,d),add(c,b))\nproof', 'add(add(a,d),add(c,c))\nproof'),
        ('SharedContact.vr', 'finite', 'shared_grant', 16,
         'let serve = c;', 'let serve = true;'),
        ('SharedContact.vr', 'finite', 'shared_block', 8,
         'let tie = s&&x&&y;', 'let tie = s&&x;'),
        ('ResponseReturn.vr', 'pi-id', 'response_return_renewal', None,
         'f(c(i)),c(f(i))', 'f(c(i)),f(c(i))'),
        ('ResponseReturn.vr', 'pi-id', 'response_return_power', None,
         'p(t(i)),t(p(i))', 'p(t(i)),p(t(i))'),
        ('ResponseReturn.vr', 'pi-id', 'response_return_cancel', None,
         'd(t(i)),t(v(i))', 'd(t(i)),t(u(i))'),
        ('ResponseReturn.vr', 'pi-id', 'response_return_blind', None,
         'w(t(t(x))),x', 'w(t(x)),x'),
        ('ResponseReturn.vr', 'pi-id', 'response_return_slot', None,
         'Path<Q>(d(i),d(j))', 'Path<Q>(d(i),d(i))'),
        ('ResponseReturn.vr', 'pi-id', 'response_return_product', None,
         'h(t),g(t)', 'g(t),g(t)'),
        ('ContactScale.vr', 'pi-id', 'contact_scale_renew', None,
         'a(a(b(i))),b(a(a(i)))', 'a(a(b(i))),a(a(b(i)))'),
        ('ContactScale.vr', 'pi-id', 'contact_scale_reverse', None,
         'w(i),b(i)', 'w(i),w(i)'),
        ('ContactScale.vr', 'pi-id', 'contact_scale_seed', None,
         'b(a(a(a(i)))))', 'b(a(a(i))))'),
        ('ContactScale.vr', 'pi-id', 'contact_scale_extend', None,
         'c(v(i)),v(c(i))', 'c(v(i)),c(v(i))'),
        ('ContactScale.vr', 'pi-id', 'contact_scale_normalize', None,
         'f(f(i)),d(d(i))', 'f(f(i)),d(i)'),
        ('ContactScale.vr', 'pi-id', 'contact_scale_phase', None,
         'M(act(s,i),act(t,j))', 'M(act(s,i),act(t,i))'),
        ('ContactScale.vr', 'pi-id', 'contact_scale_decoder', None,
         'h(i),g(f(i))', 'h(i),f(g(i))'),
        ('ContactScale.vr', 'pi-id', 'contact_scale_difference', None,
         'r(f(r(g(i)))),r(g(r(f(i))))', 'r(f(r(g(i)))),r(f(r(g(i))))'),
        ('OrbitSupport.vr', 'pi-id', 'orbit_support_cover', None,
         'Path<X>(E(j),i))->P', 'Path<X>(E(j),E(j)))->P'),
        ('OrbitSupport.vr', 'pi-id', 'orbit_support_return', None,
         'closed:Path<Y>(p(s(n)),y)', 'closed:Path<Y>(p(o),y)'),
        ('OrbitSupport.vr', 'pi-id', 'orbit_support_joint', None,
         'right:fn<i:meta X,j:meta X,k:meta X>(P(j,k))->P(j,act(i,k))',
         'right:fn<i:meta X,j:meta X,k:meta X>(P(j,k))->P(act(i,j),k)'),
        ('OrbitSupport.vr', 'pi-id', 'orbit_support_diagonal', None,
         'P(j,k))->P(act(i,j),k),\n    both:', 'P(j,k))->P(act(i,j),act(i,k)),\n    both:'),
        ('OrbitSupport.vr', 'pi-id', 'orbit_support_period', None,
         'Path<X>(T(j),i))->P', 'Path<X>(T(j),T(i)))->P'),
        ('OrbitSupport.vr', 'pi-id', 'orbit_support_square', None,
         'fixed:Path<X>(f(a),a)', 'fixed:Path<X>(a,a)'),
        ('OrbitSupport.vr', 'pi-id', 'orbit_support_exchange', None,
         'M(i))->M(j))->M(x)):f(b)==c', 'M(i))->M(j))->M(a)):f(b)==c'),
        ('OrbitSupport.vr', 'pi-id', 'orbit_support_spread', None,
         'quiet:fn<i:meta X>()->Path<X>(act(a,i),i)',
         'quiet:fn<i:meta X>()->Path<X>(act(a,act(a,i)),i)'),
        ('OrbitSupport.vr', 'pi-id', 'orbit_support_generate', None,
         'right:fn<i:meta X>(P(i))->P(act(b,i))', 'right:fn<i:meta X>(P(i))->P(act(a,i))'),
        ('OrbitSupport.vr', 'pi-id', 'orbit_support_separate', None,
         'M(u(u(i))))->M(u(a))):u(a)==a','M(u(i)))->M(u(a))):u(a)==a'),
        ('OrbitSupport.vr', 'pi-id', 'orbit_support_central', None,
         'Path<X>(t(s(d)),s(e)))->Path<X>(t(s(z(d))),s(z(e)))',
         'Path<X>(s(s(d)),s(e)))->Path<X>(s(s(z(d))),s(z(e)))'),
        ('EncounterEcho.vr', 'pi-id', 'encounter_echo_conserve', None,
         'Path<X>(B(A(j)),i))->T', 'Path<X>(B(A(j)),B(A(i))))->T'),
        ('EncounterEcho.vr', 'pi-id', 'encounter_echo_recover', None,
         'conserve:fn<i:meta X>()->Path<X>(C(B(i)),B(A(i)))',
         'conserve:fn<i:meta X>()->Path<X>(C(B(i)),A(B(i)))'),
        ('EncounterEcho.vr', 'pi-id', 'encounter_echo_gap', None,
         'hit:Path<X>(B(A(y)),C(B(x)))', 'hit:Path<X>(B(A(y)),C(B(y)))'),
        ('EncounterEcho.vr', 'pi-id', 'encounter_echo_counter', None,
         'hole:fn<i:meta X>(Path<X>(G(i),z))', 'hole:fn<i:meta X>(Path<X>(G(G(i)),z))'),
        ('EncounterEcho.vr', 'pi-id', 'encounter_echo_collision', None,
         'backX:Path<X>(p(s(n),x),x),backY:Path<X>(p(s(n),y),y)',
         'backX:Path<X>(p(n,x),x),backY:Path<X>(p(n,y),y)'),
        ('EncounterEcho.vr', 'pi-id', 'encounter_echo_switch', None,
         'Path<X>(m(x),H(x)),Path<X>(m(y),G(y))',
         'Path<X>(m(x),H(x)),Path<X>(m(y),H(y))'),
        ('EncounterEcho.vr', 'pi-id', 'encounter_echo_equal', None,
         'fixed:Path<X>(v(u(x)),x)', 'fixed:Path<X>(u(v(x)),x)'),
        ('EncounterEcho.vr', 'pi-id', 'encounter_echo_fixed', None,
         'equal:Path<X>(u(x),v(x))):v(u(x))==x', 'equal:Path<X>(u(x),v(x))):u(v(x))==x'),
        ('EncounterEcho.vr', 'pi-id', 'encounter_echo_orbit', None,
         'uu:fn<i:meta X>()->Path<X>(u(u(i)),i)', 'uu:fn<i:meta X>()->Path<X>(u(u(i)),u(i))'),
        ('EncounterEcho.vr', 'pi-id', 'encounter_echo_word', None,
         'throughB:fn<i:meta X>()->Path<X>(w(b(w(i))),b(i))',
         'throughB:fn<i:meta X>()->Path<X>(w(a(w(i))),a(i))'),
        ('EncounterEcho.vr', 'pi-id', 'encounter_echo_row_twice', None,
         'bb:fn<i:meta X>()->Path<X>(L(b,L(b,i)),i)',
         'bb:fn<i:meta X>()->Path<X>(L(b,L(b,i)),L(b,i))'),
        ('EncounterEcho.vr', 'pi-id', 'encounter_echo_row_preserve', None,
         'pushB:fn<i:meta X,j:meta X>()->Path<X>(L(b,L(i,j)),L(L(b,i),L(b,j)))',
         'pushB:fn<i:meta X,j:meta X>()->Path<X>(L(a,L(i,j)),L(L(a,i),L(a,j)))'),
        ('PulseOrigin.vr', 'pi-id', 'pulse_origin_cover', None,
         'twice:fn<i:meta X>()->Path<X>(a(a(i)),i)', 'twice:fn<i:meta X>()->Path<X>(a(a(i)),a(i))'),
        ('PulseOrigin.vr', 'pi-id', 'pulse_origin_disjoint', None,
         'Path<X>(g(b,g(b,i)),i)', 'Path<X>(g(b,g(b,i)),g(b,i))'),
        ('PulseOrigin.vr', 'pi-id', 'pulse_origin_extreme', None,
         'last:fn<T:meta Type>(Path<W>(w(b),w(o)))->T',
         'last:fn<T:meta Type>(Path<W>(w(b),w(l)))->T'),
        ('PulseOrigin.vr', 'pi-id', 'pulse_origin_contact', None,
         'Path<X>(f(c,i),f(c,j)))->Path<X>(i,j)', 'Path<X>(f(c,i),f(c,j)))->Path<X>(i,i)'),
        ('PulseOrigin.vr', 'pi-id', 'pulse_origin_active', None,
         'full:Path<X>(f(c,b),b)', 'full:Path<X>(f(c,o),o)'),
        ('PulseOrigin.vr', 'pi-id', 'pulse_origin_switch', None,
         'f(c,r),f(a(c),r)))->R', 'f(c,r),f(a(c),l)))->R'),
        ('PulseOrigin.vr', 'pi-id', 'pulse_origin_commute', None,
         'square:Path<S>(F(g(s)),g(F(s)))', 'square:Path<S>(F(g(s)),F(g(s)))'),
        ('PulseOriginControls.vr', 'finite', 'pulse_origin_pair', 256,
         'twice&&commute&&independent', 'twice&&commute'),
        ('PulseOriginControls.vr', 'finite', 'pulse_origin_context', 256,
         'conserve&&distinct(a,b,c,d)', 'conserve'),
        ('PulseOriginControls.vr', 'finite', 'pulse_origin_ends', 256,
         'ends(a,b)&&ends(c,d)', 'ends(a,b)&&ends(c,b)'),
        ('PulseOriginControls.vr', 'finite', 'pulse_origin_mixed', 256,
         'idle(a,b)&&swap(c,d)', 'swap(a,b)&&swap(c,d)'),
        ('PulseOriginControls.vr', 'finite', 'pulse_origin_permutation', 9,
         'differs(i,j)&&u&&v', 'u&&v'),
        ('EndogenousMemory.vr', 'pi-id', 'endogenous_memory_exchange', None,
         'R(pack(i,j,k)),pack(i,k,j)', 'R(pack(i,j,k)),pack(i,j,k)'),
        ('EndogenousMemory.vr', 'pi-id', 'endogenous_memory_window', None,
         'pack(x(s),x(F(s)),x(F(F(s))))', 'pack(x(s),x(F(s)),x(F(s)))'),
        ('EndogenousMemory.vr', 'pi-id', 'endogenous_memory_fibre', None,
         'second:fn<i:meta X>()->Path<B>(x(F(F(i))),', 'second:fn<i:meta X>()->Path<B>(x(F(i)),'),
        ('EndogenousMemory.vr', 'pi-id', 'endogenous_memory_write', None,
         'lost:Path<Q>(q(F(s)),q(F(t)))', 'lost:Path<Q>(q(s),q(t))'),
        ('EndogenousMemory.vr', 'pi-id', 'endogenous_memory_return', None,
         'z(F(i)),x(i)),s:X):s==F(F(F(s)))', 'z(F(i)),z(i)),s:X):s==F(F(F(s)))'),
        ('EndogenousMemory.vr', 'pi-id', 'endogenous_memory_steady', None,
         'yz:Path<B>(y(s),z(s))', 'yz:Path<B>(y(s),y(s))'),
        ('EndogenousMemory.vr', 'pi-id', 'endogenous_memory_mixed', None,
         'third:Path<X>(s,F(F(F(s))))', 'third:Path<X>(s,s)'),
        ('EndogenousMemory.vr', 'pi-id', 'endogenous_memory_lock', None,
         'D(D(s))==s', 'D(D(s))==F(s)'),
        ('EndogenousMemory.vr', 'pi-id', 'endogenous_memory_merge', None,
         'D(F(F(s)))==D(s)', 'D(F(F(s)))==s'),
        ('EndogenousMemoryControls.vr', 'finite', 'endogenous_memory_rhythm', 8,
         'choose(x,x1(x,y,z),x2(x,y,z))', 'choose(true,x1(x,y,z),x2(x,y,z))'),
        ('EndogenousMemoryControls.vr', 'finite', 'endogenous_memory_round', 8,
         'receive(z,receive(y,x))', 'receive(z,receive(x,y))'),
        ('EndogenousMemoryControls.vr', 'finite', 'endogenous_memory_period', 8,
         'constant = (x==y)&&(y==z)', 'constant = false'),
        ('EndogenousMemoryControls.vr', 'finite', 'endogenous_memory_pairs', 64,
         '(x==u)&&first&&second', '(x==u)&&first'),
        ('EndogenousMemoryControls.vr', 'finite', 'endogenous_memory_one_bit', 32,
         '((p==a)&&(q==b))||((p==c)&&(q==d))', '(p==a)||(p==c)'),
        ('EndogenousMemoryControls.vr', 'finite', 'endogenous_memory_trace', 8,
         'w = z1(!x,y,z)', 'w = z1(x,y,z)'),
        ('EndogenousMemoryControls.vr', 'finite', 'endogenous_memory_clamp', 16,
         'lost = x2(a,b,k)', 'lost = x2(a,k,c)'),
        ('EndogenousMemoryControls.vr', 'finite', 'endogenous_memory_cut', 16,
         'now==(left&&(x!=y))', 'now==(x!=y)'),
        ('FeedbackOrder.vr', 'pi-id', 'feedback_order_project', None,
         'a(b(t)),b(a(t))', 'a(b(t)),a(b(t))'),
        ('FeedbackOrder.vr', 'pi-id', 'feedback_order_fibre', None,
         'same:Path<Y>(q(x),q(y))', 'same:Path<Y>(q(x),q(x))'),
        ('FeedbackOrder.vr', 'pi-id', 'feedback_order_choice', None,
         'seen:Path<S>(h(x),h(y))', 'seen:Path<S>(h(x),h(x))'),
        ('FeedbackOrder.vr', 'pi-id', 'feedback_order_conflict', None,
         'right:Need(y,choice(h(y)))', 'right:Need(x,choice(h(y)))'),
        ('FeedbackOrder.vr', 'pi-id', 'feedback_order_merge', None,
         'lt(rank(F(i),F(j)),rank(i,j))', 'lt(rank(i,j),rank(F(i),F(j)))'),
        ('FeedbackOrderControls.vr', 'finite', 'feedback_order_commands', 3,
         'swap12(actA(i))', 'actA(swap12(i))'),
        ('FeedbackOrderControls.vr', 'finite', 'feedback_order_fixed', 18,
         'same(branch(reverse,u),i)', 'same(branch(!reverse,u),i)'),
        ('FeedbackOrderControls.vr', 'finite', 'feedback_order_register', 3,
         'branch(two(i),i)', 'branch(one(i),i)'),
        ('FeedbackOrderControls.vr', 'finite', 'feedback_order_rank', 9,
         'else { near(u,v) }', 'else { same(u,v) }'),
        ('FeedbackOrderControls.vr', 'finite', 'feedback_order_unique', 8,
         'hits==(!a&&!b&&c)', 'hits==(!a&&c)'),
        ('FeedbackOrderControls.vr', 'finite', 'feedback_order_blind', 4,
         'branch(first,Site.Two)', 'branch(!first,Site.Two)'),
        ('FeedbackOrderControls.vr', 'finite', 'feedback_order_phase', 6,
         'timed(!p,timed(p,x))', 'timed(p,timed(p,x))'),
        ('ScaleTail.vr', 'pi-id', 'scale_tail_witness', None,
         'tied:E(x,y),R:Type', 'tied:E(x,x),R:Type'),
        ('ScaleTail.vr', 'pi-id', 'scale_tail_preserve', None,
         'Long(n,cat(p,w))', 'Long(n,cat(w,p))'),
        ('ScaleTail.vr', 'pi-id', 'scale_tail_reflect', None,
         'P(run(cons(a,w),i))', 'P(run(cons(a,w),f(a,i)))'),
        ('ScaleTail.vr', 'pi-id', 'scale_tail_fold', None,
         'M(f(a,i),f(a,j))', 'M(f(a,i),j)'),
        ('ScaleTail.vr', 'pi-id', 'scale_tail_kernel', None,
         'Path<X>(run(v,run(m,i)),run(v,run(m,j)))', 'Path<X>(run(m,run(v,i)),run(m,run(v,j)))'),
        ('ScaleTailControls.vr', 'finite', 'scale_pair_rank', 16,
         'same(act(b,u),u)', 'same(act(b,x),u)'),
        ('ScaleTailControls.vr', 'finite', 'scale_pair_relations', 16,
         'let e = l&&r', 'let e = l||r'),
        ('ScaleTailControls.vr', 'finite', 'scale_pair_bridge', 2,
         'merges(!a,y,z)', 'merges(a,y,z)'),
        ('ScaleTailControls.vr', 'finite', 'scale_two_maps', 16,
         '(!afterA)||e', '(!afterA)||c'),
        ('TraceDelay.vr', 'pi-id', 'trace_local', None,
         'E(run(send(a),D(i)),D(step(a,i)))', 'E(run(send(a),D(i)),step(a,D(i)))'),
        ('TraceDelay.vr', 'pi-id', 'trace_reflect', None,
         'M(step(a,i),step(a,j))', 'M(step(a,i),j)'),
        ('TraceDelay.vr', 'pi-id', 'trace_paid', None,
         'right:Paid(y,a,v)', 'right:Paid(y,send(a),v)'),
        ('TraceDelay.vr', 'pi-id', 'trace_cut', None,
         'P(j,i),Bypass(j)', 'P(i,j),Bypass(j)'),
        ('TraceDelayControls.vr', 'finite', 'trace_focus', 343,
         'act(u,act(a,y))', 'act(a,act(u,y))'),
        ('TraceDelayControls.vr', 'finite', 'trace_sharp', 7,
         'let second = Addr.D;', 'let second = Addr.A;'),
        ('TraceDelayControls.vr', 'finite', 'trace_copies', 512,
         'gate(a,b,c,d,z,z)', 'gate(a,b,c,d,z,x)'),
        ('Repertoire.vr', 'pi-id', 'repert_branch', None, 'hit:R(step(x),step(y))', 'hit:R(step(x),step(x))'),
        ('Repertoire.vr', 'pi-id', 'repert_inside', None, 'hit:R(D(T(x)),D(T(y)))', 'hit:R(D(T(x)),T(D(y)))'),
        ('Repertoire.vr', 'pi-id', 'repert_pulse', None, 'right:H(p(F(z)),p(z))', 'right:H(p(F(z)),p(x))'),
        ('RepertoireControls.vr', 'finite', 'repert_parity', 64, 'let s = ((c!=u)!=(d!=v));', 'let s = ((c!=u)!=(b!=v));'),
        ('RepertoireControls.vr', 'finite', 'repert_cell', 16, 'let next = (i==j)&&(b==d);', 'let next = i==j;'),
        ('EffectReturn.vr', 'pi-id', 'effect_return', None, 'second:R(Q(x),Q(y))', 'second:R(Q(x),Q(x))'),
        ('EffectReturn.vr', 'pi-id', 'effect_stop', None, 'tied:Seen(x,y)', 'tied:Seen(x,x)'),
        ('EffectReturn.vr', 'pi-id', 'effect_probe', None, 'b:H(g(y),right)', 'b:H(g(x),right)'),
        ('EffectControls.vr', 'finite', 'effect_modes', 16, '(!one)||(f0==f1)', 'one||(f0==f1)'),
        ('EffectControls.vr', 'finite', 'effect_paths', 16, '(state!=program)!=resource', '(state!=program)!=state'),
        ('EffectControls.vr', 'finite', 'effect_tag', 64, 'let r = x!=a', 'let r = y!=a'),
        ('CarrierNeed.vr', 'pi-id', 'need_return', None, 'near:L(n,h)', 'near:L(h,n)'),
        ('CarrierNeed.vr', 'pi-id', 'need_separation', None, 'gap:L(t(i),j)', 'gap:L(t(j),i)'),
        ('CarrierNeedControls.vr', 'finite', 'need_window', 32, 'same||(h&&second)', 'same||second'),
        ('CarrierNeedControls.vr', 'finite', 'need_triangle', 64, '(!b||a)&&(!c||b)', '(!b||a)&&(!b||c)'),
        ('MovingGoal.vr', 'pi-id', 'contact_confined', None, 'inside:R(s,y)', 'inside:R(y,s)'),
        ('MovingGoal.vr', 'pi-id', 'contact_exclusion', None, 'later:L(n,v)', 'later:L(v,n)'),
        ('MovingGoalControls.vr', 'finite', 'contact_row', 128, 'let lower = !far||near', 'let lower = !near||far'),
        ('MovingGoalControls.vr', 'finite', 'contact_route', 16, 'let hi = a!=b', 'let hi = a==b'),
        ('MovingGoalControls.vr', 'finite', 'contact_split', 16, 'let sameReply = (y==v)', 'let sameReply = (y!=v)'),
        ('ReturnControl.vr', 'finite', 'phase_pairs', 16, 'resolves == ((a!=c)&&(b!=d))', 'resolves == ((a!=c)||(b!=d))'),
        ('ReturnControl.vr', 'finite', 'phase_triples', 16, 'unique == ((a!=c)||(b!=d))', 'unique == ((a!=c)&&(b!=d))'),
        ('ReturnControl.vr', 'finite', 'phase_margin', 256, 'turn && full', 'turn'),
        ('TraceConstraint.vr', 'pi-id', 'trace_incompatibility', None, 'right:E(y,z)', 'right:E(z,y)'),
        ('TraceConstraint.vr', 'pi-id', 'trace_common_phase', None, 'fit:L(y,z)', 'fit:L(z,y)'),
        ('TraceConstraintControls.vr', 'finite', 'trace_star', 16, 'let bc = b!=c', 'let bc = b==c'),
        ('TraceConstraintControls.vr', 'finite', 'trace_four', 16, '(a&&c)||(b&&d)', '(a&&c)&&(b&&d)'),
        ('TraceConstraintControls.vr', 'finite', 'trace_boundary', 8, 'alone && !withOne', 'alone && withOne'),
        ('TraceConstraintControls.vr', 'finite', 'trace_seven', 128, '!(c||e||f||g)', '!(c||e||f)'),
        ('FirstBit.vr', 'pi-id', 'bit_triangle', None, 'q:E(g(y),z)', 'q:E(g(x),z)'),
        ('FirstBit.vr', 'pi-id', 'bit_growth', None, 'rest:le(z,s)', 'rest:le(s,z)'),
        ('FirstBitControls.vr', 'finite', 'bit_period', 16, 'let j = c&&d', 'let j = c||d'),
        ('FirstBitControls.vr', 'finite', 'bit_hosts', 32, 'let moved = !t || apart', 'let moved = t || apart'),
        ('FirstBitControls.vr', 'finite', 'bit_fanout', 4, 'let x = b', 'let x = a'),
        ('FirstBitControls.vr', 'finite', 'bit_bank', 8, 'let supply = !u', 'let supply = u'),
        ('MotionPair.vr', 'pi-id', 'motion_reflect', None, 'image:L(f(x),f(y))', 'image:L(f(y),f(x))'),
        ('MotionPair.vr', 'pi-id', 'motion_splice', None, 'middle:P(b,c,one)', 'middle:P(c,b,one)'),
        ('MotionPairControls.vr', 'finite', 'joint_open', 64, 'let cross = (a&&d)', 'let cross = (a&&c)'),
        ('MotionPairControls.vr', 'finite', 'pair_suffices', 64, 'let omitOne = (x!=a)', 'let omitOne = (x==a)'),
        ('MotionPairControls.vr', 'finite', 'joint_sources', 16, 'let both = (a&&d)', 'let both = (a&&c)'),
        ('MotionPairControls.vr', 'finite', 'fourth_corner', 256, '((p||s)==(q||r))', '((p||s)==(q||s))'),
        ('MotionPairControls.vr', 'finite', 'control_bit', 16, 'changed==(b&&d)', 'changed==(b||d)'),
        ('ContactField.vr', 'pi-id', 'path_balance', None, 'r:E(add(x,c),w)', 'r:E(add(x,c),y)'),
        ('ContactField.vr', 'pi-id', 'owner_split', None, 'same:E(x,y)', 'same:E(x,x)'),
        ('ContactFieldControls.vr', 'finite', 'slot_conflict', 64, 'a && (e||f)', 'a && (e||d)'),
        ('ContactFieldControls.vr', 'finite', 'loan_step', 16, 'let debit = !on', 'let debit = on'),
        ('ContactFieldControls.vr', 'finite', 'owner_cycle', 4, 'let t3 = if full', 'let t3 = if !full'),
        ('BondGenesis.vr', 'pi-id', 'bridge_pin', None, 'stable:E(b(a(x)),x)', 'stable:E(x,x)'),
        ('BondGenesis.vr', 'pi-id', 'tag_collision', None, 'same:H(t(x),t(y))', 'same:H(t(x),t(x))'),
        ('BondGenesisControls.vr', 'finite', 'bond_sector', 16, 'let z = a==d;', 'let z = a==c;'),
        ('BondGenesisControls.vr', 'finite', 'time_label', 8, 'let twice = late && !y;', 'let twice = late && y;'),
        ('BondGenesisControls.vr', 'finite', 'press_port', 8, 'let x9 = if x8', 'let x9 = if !x8'),
        ('CarrierChoice.vr', 'pi-id', 'seed_pin', None, 'last:E(y,l(y))', 'last:E(y,y)'),
        ('CarrierChoice.vr', 'pi-id', 'blank_required', None, 'v:E(f(y),z)', 'v:E(f(x),z)'),
        ('CarrierChoiceControls.vr', 'finite', 'socket_exchange', 16, 'let z = if s { a }', 'let z = if s { b }'),
        ('CarrierChoiceControls.vr', 'finite', 'split_returns', 64, 'let rx = x;', 'let rx = y;'),
        ('CarrierChoiceControls.vr', 'finite', 'boundary_carry', 16, 'let z = c!=(a&&b);', 'let z = c!=(a||b);'),
        ('ReturnMemory.vr', 'pi-id', 'continuation_step', None, 'same:E(obsFn(x),obsFn(y))',
         'same:E(obsFn(x),obsFn(x))'),
        ('ReturnMemory.vr', 'pi-id', 'return_pull', None, 'c:E(l(r(x)),l(r(y)))', 'c:E(l(r(x)),l(l(y)))'),
        ('ReturnMemoryControls.vr', 'finite', 'seven_replies', 32, 'let n = if v', 'let n = if u'),
        ('ReturnMemoryControls.vr', 'finite', 'six_ambiguous', 2, 'let lastRight = !v;', 'let lastRight = !u;'),
        ('ReturnMemoryControls.vr', 'finite', 'adjacent_blocks', 256, 'let lv = if v', 'let lv = if u'),
        ('RecordOrigins.vr', 'pi-id', 'display_history', None, 'right:E(q(o(g(f(x)))),o(f(x)))',
         'right:E(q(o(g(f(x)))),o(x))'),
        ('RecordOrigins.vr', 'pi-id', 'split_obstruction', None, 'b:E(p(y),z)', 'b:E(p(x),z)'),
        ('RecordOriginsControls.vr', 'finite', 'recover_site', 8, 'let m = x!=y;', 'let m = x!=e;'),
        ('RecordOriginsControls.vr', 'finite', 'mark_slice', 8, 'let peer = x!=d;', 'let peer = y!=d;'),
        ('RecordOriginsControls.vr', 'finite', 'keep_marks', 256, 'let d = t!=w;', 'let d = t!=s;'),
        ('RenewalExchange.vr', 'pi-id', 'entropy_flow', None, 'drop:S(a,c)', 'drop:S(c,a)'),
        ('RenewalExchange.vr', 'pi-id', 'cycle_observation', None, 'v:E(t(y),x)', 'v:E(y,x)'),
        ('RenewalExchangeControls.vr', 'finite', 'correlation_orbit', 8, 'let e1 = x!=y;', 'let e1 = x!=e;'),
        ('RenewalExchangeControls.vr', 'finite', 'restore_pair', 8, 'let y = h!=swap;', 'let y = h;'),
        ('RenewalExchangeControls.vr', 'finite', 'slot_read', 16, 'let v1 = u!=out;', 'let v1 = v!=out;'),
        ('Lineage.vr', 'pi-id', 'ancestry_chain', None, 'late:E(h(x),g(b(x)))', 'late:E(h(x),g(x))'),
        ('Lineage.vr', 'pi-id', 'missing_input', None, 'lost:E(hidden(x),hidden(y))', 'lost:E(hidden(x),hidden(x))'),
        ('LineageControls.vr', 'finite', 'two_input', 64, 'parent!=a', 'parent!=b'),
        ('LineageControls.vr', 'finite', 'prepared_pair', 64, 'v!=(u!=b)', 'v!=(u!=a)'),
        ('LineageControls.vr', 'finite', 'swap_record', 16, 'let side = (u!=s)!=v;', 'let side = (u!=s)!=z;'),
        ('LineageControls.vr', 'finite', 'shared_origin', 64, '((a!=c) || (x==z))', '((a!=c) || (x==y))'),
        ('LocalArrows.vr', 'pi-id', 'spliced_loop', None, 'c:L(z,x)', 'c:L(x,z)'),
        ('LocalArrows.vr', 'pi-id', 'carry_pin', None, 'pin:P(x)', 'pin:P(y)'),
        ('ArrowControls.vr', 'finite', 'cell_order', 16, 'next!=u;', 'next!=v;'),
        ('ArrowControls.vr', 'finite', 'closed_path', 16, 'let r = q!=b;', 'let r = p!=b;'),
        ('ArrowControls.vr', 'finite', 'common_first', 8, '!x && !y && !z', '!x && !y && z'),
        ('Correlations.vr', 'pi-id', 'double_delay', None, 'w(f(f(x))))\nproof', 'w(f(x)))\nproof'),
        ('CorrelationControls.vr', 'finite', 'hidden_return', 8, 'let high = (!before)!=v;', 'let high = before!=v;'),
        ('CorrelationControls.vr', 'finite', 'contact_echo', 16, 'let w = v!=a;', 'let w = v!=b;'),
        ('CorrelationControls.vr', 'finite', 'pair_order', 16, 'gather==((s!=t)', 'gather==((s==t)'),
        ('Retention.vr', 'pi-id', 'threshold_balance', None, 'more:L(b,d)', 'more:L(d,b)'),
        ('Retention.vr', 'pi-id', 'wave_collision', None, 'earlier(gap(y))', 'earlier(y)'),
        ('Retention.vr', 'pi-id', 'vital_alternative', None, 'tail:L(y)', 'tail:L(x)'),
        ('RetentionControls.vr', 'finite', 'return_at_capacity', 256,
         '!perm || !holds', '!holds'),
        ('RetentionControls.vr', 'finite', 'last_offer', 64, 't && private1', 't && private0'),
        ('Pending.vr', 'pi-id', 'rewind_pair', None, 'merge:E(f(f(x)),f(f(y)))', 'merge:E(f(f(x)),f(f(x)))'),
        ('Pending.vr', 'pi-id', 'label_fibre', None, 'invariant:E(label(y),label(x))',
         'invariant:E(label(x),label(y))'),
        ('PendingControls.vr', 'finite', 'counter_boundary', 16, 'high3!=(low3 && d)', 'high3'),
        ('PendingControls.vr', 'finite', 'phase_reversal', 8, 'old && prev', 'old && low'),
        ('PendingControls.vr', 'finite', 'two_writes', 256, 'first && from_blank && from_full',
         'first && from_blank'),
        ('Readiness.vr', 'pi-id', 'delayed_offer', None, 'merge:E(on,off)', 'merge:E(off,on)'),
        ('ReadinessControls.vr', 'finite', 'readiness_windows', 256,
         '|| (d && a);', '|| (c && a);'),
        ('FirstContact.vr', 'pi-id', 'separating_row', None, 'same:E(x,y)', 'same:E(x,x)'),
        ('FirstContact.vr', 'pi-id', 'crossed_step', None, 'b:E(v,reference)', 'b:E(u,reference)'),
        ('ContactControls.vr', 'finite', 'granted_pair', 128, 'a && x && y', 'a && x'),
        ('ContactControls.vr', 'finite', 'phase_classes', 64, 'let z2 = z1!=y1;', 'let z2 = z1;'),
        ('Actuality.vr', 'pi-id', 'polarity_three', None, 'first:L(x,t(t(x)))', 'first:L(x,t(x))'),
        ('Actuality.vr', 'pi-id', 'wire_lock', None, 'same:E(x,flip(x))', 'same:E(x,x)'),
        ('ActualityControls.vr', 'finite', 'polarity_three_sites', 64, 'fits(q,r,i,j)', 'fits(q,r,j,i)'),
        ('ActualityControls.vr', 'finite', 'neutral_table', 16, 'hit && va && aa;', 'hit && va;'),
        ('FirstSource.vr', 'pi-id', 'origin_factor', None, 'back:H(g(a),b)', 'back:H(g(b),b)'),
        ('FirstSource.vr', 'pi-id', 'origin_cancel', None, 'right:E(b,add(v,z))', 'right:E(a,add(v,z))'),
        ('FirstControls.vr', 'finite', 'origin_history', 64, 'ab && c && ca', 'ab && c && ba'),
        ('FirstControls.vr', 'finite', 'origin_rest', 16, '!priced || grant;', '!priced && grant;'),
        ('FirstControls.vr', 'finite', 'origin_bridge', 16, 'let y = c!=hit;', 'let y = c;'),
        ('Work.vr', 'pi-id', 'work_chain', None, 'finish:L(add(e,z)', 'finish:L(add(e,s)'),
        ('Work.vr', 'pi-id', 'work_depart', None, 'probe:E(f(x),a)', 'probe:E(f(a),a)'),
        ('WorkControls.vr', 'finite', 'work_charge', 16, 'ab && ac && ad', 'ab && ac'),
        ('WorkControls.vr', 'finite', 'work_sink', 16, 'let paid = q!=u', 'let paid = q'),
    ]
