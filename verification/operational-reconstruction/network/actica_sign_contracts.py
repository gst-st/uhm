"""Independent logical signatures and semantic mutations for ActicaSign.vr."""


def install(app, arity, pi, arrow, quantify, telescope, substitution, UNIVERSE):
    def mul(x, y):
        return app('mul', x, y)

    def eq(x, y):
        return substitution('X', x, y)

    def variables(names):
        return [(name, 'X') for name in names]

    base = [('X', UNIVERSE), ('mul', arity('X', 'X', 'X')), ('e', 'X')]
    left = pi('a', 'X', eq('a', mul('e', 'a')))
    right = pi('a', 'X', eq(mul('a', 'e'), 'a'))
    assoc = quantify(variables('abc'), eq(mul(mul('a', 'b'), 'c'), mul('a', mul('b', 'c'))))
    monoid = base + [('left', left), ('right', right), ('assoc', assoc)]

    def expected_restore():
        # A left inverse is supplied locally to an arbitrary continuation.
        witness = pi('b', 'X', arrow(eq(mul('b', 'a'), 'e'), 'R'))
        restore = quantify([('a', 'X'), ('R', UNIVERSE)], arrow(witness, 'R'))
        return telescope(monoid + variables('xy') + [
            ('undo', eq(mul('y', 'x'), 'e')), ('restore', restore)],
            ('id', 'X', mul('x', 'y'), 'e'))

    def expected_quotient():
        central = pi('a', 'X', eq(mul('h', 'a'), mul('a', 'h')))
        quotient = mul('x', 'b')
        return telescope(monoid + variables('xhb') + [
            ('undo', eq(mul('b', 'h'), 'e')), ('central', central),
            ('square', eq(mul('x', 'x'), mul('h', 'h')))],
            ('id', 'X', mul(quotient, quotient), 'e'))

    def expected_class():
        def rel(x, y):
            return app('rel', x, y)

        trans = quantify(variables('xyz'), arity(rel('x', 'y'), rel('y', 'z'), rel('x', 'z')))
        stable = quantify(variables('cxy'),
                          arrow(rel('x', 'y'), rel(mul('c', 'x'), mul('c', 'y'))))
        square = mul('a', 'a')
        emit = arity(rel('e', square), rel('e', 'j'), 'R')
        return telescope(base + [('rel', arity('X', 'X', UNIVERSE)), ('right', right),
            ('trans', trans), ('stable', stable)] + variables('aj') + [
            ('same', rel('e', 'a')), ('square', eq(square, 'j')),
            ('R', UNIVERSE), ('emit', emit)], 'R')

    def expected_opposite():
        def act(x, s):
            return app('act', x, s)

        def signal_eq(x, y):
            return substitution('V', x, y)

        compose = quantify(variables('xy') + [('s', 'V')],
                           signal_eq(act('x', act('y', 's')), act(mul('x', 'y'), 's')))
        unit = pi('s', 'V', signal_eq(act('e', 's'), 's'))
        flip = pi('s', 'V', signal_eq(act('j', 's'), app('neg', 's')))
        return telescope(base + [
            ('V', UNIVERSE), ('act', arity('X', 'V', 'V')), ('neg', arrow('V', 'V')),
            ('compose', compose), ('unit', unit)] + variables('abj') + [
            ('measured', eq(mul('a', 'a'), 'j')), ('undo', eq(mul('b', 'a'), 'e')),
            ('involution', eq(mul('j', 'j'), 'e')), ('flip', flip), ('v', 'V')],
            ('id', 'V', act('b', 'v'), app('neg', act('a', 'v'))))

    def loop(a, b):
        return eq(mul(mul(a, b), a), b)

    def expected_loop():
        return telescope(base + [('right', right), ('assoc', assoc)] + variables('abc') + [
            ('undo', eq(mul('c', 'a'), 'e')), ('cross', eq(mul('a', 'b'), mul('b', 'c')))],
            loop('a', 'b'))

    def expected_loop_squares():
        product = mul('a', 'b')
        square = mul('a', 'a')
        emit = arity(eq(mul(product, product), square), eq(square, mul('b', 'b')), 'R')
        semigroup = [('X', UNIVERSE), ('mul', arity('X', 'X', 'X')), ('assoc', assoc)]
        return telescope(semigroup + variables('ab') + [
            ('aba', loop('a', 'b')), ('bab', loop('b', 'a')),
            ('R', UNIVERSE), ('emit', emit)], 'R')

    def expected_loop_four():
        unit = pi('x', 'X', eq(mul('e', 'x'), 'x'))
        square = mul('a', 'a')
        return telescope(base + [('left', unit), ('assoc', assoc)] + variables('abd') + [
            ('undo', eq(mul('d', 'b'), 'e')), ('aba', loop('a', 'b')),
            ('square', eq(square, mul('b', 'b')))], ('id', 'X', mul(square, square), 'e'))

    def expected_orbit():
        def rel(x, y):
            return app('rel', x, y)

        trans = quantify(variables('xyz'), arity(rel('x', 'y'), rel('y', 'z'), rel('x', 'z')))
        stable = quantify(variables('cxy'),
                          arrow(rel('x', 'y'), rel(mul('c', 'x'), mul('c', 'y'))))
        step = pi('u', 'X', arrow(app('p', 'u'), app('p', mul('u', 't'))))
        orbit = pi('p', arrow('X', UNIVERSE), arity(app('p', 'e'), step, app('p', 'd')))
        return telescope(base + [('rel', arity('X', 'X', UNIVERSE)), ('right', right),
            ('trans', trans), ('stable', stable)] + variables('td') + [
            ('collision', rel('e', 't')), ('idle', rel('e', 'e')), ('orbit', orbit),
            ('y', 'X')], rel('y', mul('y', 'd')))

    semigroup = [('X', UNIVERSE), ('mul', arity('X', 'X', 'X')), ('assoc', assoc)]

    def expected_double():
        cancel = quantify(variables('uvt'),
                          arrow(eq(mul('u', 't'), mul('v', 't')), eq('u', 'v')))
        ax = mul('a', 'x')
        return telescope(semigroup + [('cancelR', cancel)] + variables('ax') + [
            ('repeated', eq(mul(ax, ax), mul('x', 'x')))], ('id', 'X', mul(ax, 'a'), 'x'))

    def expected_quartet():
        cancel = quantify(variables('uvt'),
                          arrow(eq(mul('t', 'u'), mul('t', 'v')), eq('u', 'v')))
        ab = mul('a', 'b')
        return telescope(semigroup + [('cancelL', cancel)] + variables('abx') + [
            ('axa', loop('a', 'x')), ('bxb', loop('b', 'x')), ('joint', loop(ab, 'x'))],
            ('id', 'X', ab, mul('b', 'a')))

    def rel(u, v):
        return app('rel', u, v)

    relation = [('rel', arity('X', 'X', UNIVERSE))]
    ac = [('assoc', assoc)]
    shift = quantify(variables('cuv'), arrow(rel('u', 'v'), rel(mul('c', 'u'), mul('c', 'v'))))
    chain = quantify(variables('ijk'), arity(rel('i', 'j'), rel('j', 'k'), rel('i', 'k')))
    stable = [('step', shift), ('chain', chain)]
    inputs = rel('x', 'y')
    ax, ay = mul('a', 'x'), mul('a', 'y')
    echo = rel(mul(ax, ax), mul(ay, ay))

    def at(z):
        return rel(mul('x', z), mul('y', z))

    def expected_feedback():
        unit = pi('u', 'X', eq(mul('e', 'u'), 'u'))
        sym = quantify(variables('ij'), arrow(rel('i', 'j'), rel('j', 'i')))
        return telescope(base + relation + [('unit', unit)] + ac + stable + [('sym', sym)] +
                         variables('adxy') + [('back', eq(mul('d', 'a'), 'e')),
                         ('tied', inputs), ('echo', echo)], at(ax))

    def expected_fold():
        return telescope(base[:2] + relation + ac + stable + variables('axy') +
                         [('initial', inputs), ('context', at(ax))], echo)

    def expected_prefix():
        return telescope(base + relation + [('unit', right)] + ac + variables('bxyz') +
                         [('restoreX', eq(mul('b', 'x'), 'e')),
                          ('atPrefix', at(mul(mul('z', 'b'), 'x')))], at('z'))

    def expected_single():
        dx, dy = mul('d', 'x'), mul('d', 'y')
        u, v = mul('a', dx), mul('a', dy)
        reads = rel(mul(u, u), mul(v, v))
        pred = arrow('X', UNIVERSE)
        decode = pi('p', pred, arity(rel(dx, dy), reads, app('p', dx), app('p', dy)))
        back = quantify(variables('ij'), arrow(rel('i', 'j'), rel(mul('d', 'i'), mul('d', 'j'))))
        return telescope(base[:2] + relation + variables('adxy') + [
            ('stableD', back), ('reachX', eq(u, 'x')), ('reachY', eq(v, 'y')),
            ('sameClass', inputs), ('sameAfter', rel(mul('x', 'x'), mul('y', 'y'))),
            ('decode', decode)], ('id', 'X', 'x', 'y'))

    def expected_reversal():
        reflect = quantify(variables('ij'), arrow(
            rel(mul('x', 'i'), mul('x', 'j')), rel('i', 'j')))
        xh = mul('x', 'h')
        return telescope(base[:2] + relation + ac + variables('xh') + [
            ('reflectX', reflect), ('lost', rel(mul(xh, xh), mul('x', 'x')))],
            rel(mul(mul('h', 'x'), 'h'), 'x'))

    def expected_repair():
        return telescope(base[:2] + relation + stable + variables('auvij') + [
            ('calibrated', eq(mul('a', 'i'), 'u')), ('before', rel('u', 'v')),
            ('after', rel('j', 'i'))], rel(mul('a', 'j'), 'v'))

    def expected_keep():
        def protection(test, motion):
            return quantify(variables('ij'), arity(app(test, 'i', 'j'),
                rel(app(motion, 'i'), app(motion, 'j')), rel('i', 'j')))
        f = arrow('X', 'X')
        test = arity('X', 'X', UNIVERSE)
        u, v = app('f', 'x'), app('f', 'y')
        return telescope(base[:1] + relation + [('f', f), ('g', f), ('first', test),
            ('second', test), ('protectF', protection('first', 'f')),
            ('protectG', protection('second', 'g'))] + variables('xy') + [
            ('sameF', app('first', 'x', 'y')), ('sameG', app('second', u, v)),
            ('finish', rel(app('g', u), app('g', v)))], inputs)

    def expected_register():
        def cell(x, i):
            return app('write', x, i)
        decode = quantify(variables('ab') + [('s', 'M'), ('t', 'M')],
            arity(app('display', 'a', 'b'), substitution('M', cell('a', 's'), cell('b', 't')),
                  rel('a', 'b')))
        return telescope(base[:1] + [('M', UNIVERSE)] + relation + [
            ('display', arity('X', 'X', UNIVERSE)), ('write', arity('X', 'M', 'M'))] +
            variables('xy') + [('i', 'M'), ('j', 'M'), ('m', 'M'), ('decode', decode),
            ('tied', app('display', 'x', 'y')), ('hitX', substitution('M', cell('x', 'i'), 'm')),
            ('hitY', substitution('M', cell('y', 'j'), 'm'))], inputs)

    def expected_displacement():
        unit = pi('u', 'X', eq(mul('e', 'u'), 'u'))
        change = mul(mul(mul('b', 'h'), 't'), 'h')
        th = mul('t', 'h')
        return telescope(base + [('unit', unit)] + ac + variables('thb') + [
            ('rightBack', eq(mul('t', 'b'), 'e'))],
            ('id', 'X', mul(mul('t', 't'), change), mul(th, th)))

    def expected_tail():
        observed = app('report', 'z')
        first, later = app('goal', 'x'), app('goal', app('next', 'x'))
        return telescope([('X', UNIVERSE), ('K', UNIVERSE), ('next', arrow('X', 'X')),
            ('report', arrow('X', 'K')), ('goal', arrow('X', 'K'))] + variables('xz') + [
            ('firstTail', substitution('K', observed, first)),
            ('nextTail', substitution('K', observed, later))], ('id', 'K', first, later))

    def expected_fixed():
        phase = app('phase', 'z')
        later = app('advance', phase)
        square = mul('z', 'z')
        return telescope(base[:2] + [('K', UNIVERSE), ('phase', arrow('X', 'K')),
            ('advance', arrow('K', 'K')), ('z', 'X'), ('squareIdle', eq(square, 'z')),
            ('clock', substitution('K', app('phase', square), later))], ('id', 'K', later, phase))

    def expected_lock():
        revisit = app('next', app('next', 'late'))
        return telescope([('X', UNIVERSE), ('next', arrow('X', 'X')),
            ('valid', arrow('X', UNIVERSE)), ('bad', 'X'), ('late', 'X'), ('R', UNIVERSE),
            ('aligned', eq(revisit, 'bad')), ('suffix', app('valid', revisit)),
            ('miss', arrow(app('valid', 'bad'), 'R'))], 'R')

    def expected_silent():
        def fit(z):
            return eq(app('act', z), app('want', z))

        def ends(z):
            return app('showAt', z), app('showAt', app('act', z))

        accepts = pi('z', 'X', arrow(fit('z'), app('quiet', *ends('z'))))
        before, after = (substitution('B', x, y) for x, y in zip(ends('x'), ends('y')))
        return telescope([('X', UNIVERSE), ('B', UNIVERSE), ('showAt', arrow('X', 'B')),
            ('act', arrow('X', 'X')), ('want', arrow('X', 'X')),
            ('quiet', arity('B', 'B', UNIVERSE))] + variables('xy') + [
            ('accepts', accepts), ('correct', fit('x')), ('before', before),
            ('after', after)], app('quiet', *ends('y')))

    def expected_delivery():
        first_step = app('tryStep', 's')
        orig, once, twice = (app('data', z) for z in ('s', first_step, app('tryStep', first_step)))
        return telescope([('S', UNIVERSE), ('X', UNIVERSE), ('data', arrow('S', 'X')),
            ('tryStep', arrow('S', 'S')), ('tick', arrow('X', 'X')), ('s', 'S'),
            ('still', eq(once, orig)), ('arrives', eq(twice, app('tick', once)))],
            ('id', 'X', twice, app('tick', orig)))

    def expected_four():
        ab, ba = mul('a', 'b'), mul('b', 'a')
        return telescope(monoid + variables('ab') + [
            ('twiceA', eq(mul('a', 'a'), 'e')), ('twiceB', eq(mul('b', 'b'), 'e')),
            ('dark', eq('e', mul(ab, ab)))], ('id', 'X', ab, ba))

    def expected_cancel_four():
        ab = mul('a', 'b')
        return telescope(monoid + variables('ab') + [
            ('twiceA', eq(mul('a', 'a'), 'e')), ('twiceB', eq(mul('b', 'b'), 'e')),
            ('swapAB', eq(ab, mul('b', 'a')))], ('id', 'X', mul(ab, ab), 'e'))

    def expected_reach():
        return telescope(base + [('right', right), ('assoc', assoc)] + variables('xyv') + [
            ('backX', eq(mul('v', 'x'), 'e'))], ('id', 'X', mul(mul('y', 'v'), 'x'), 'y'))

    symmetry = [('H', UNIVERSE), ('A', UNIVERSE)]
    renamings = [('shift', arrow('H', 'H')), ('turn', arrow('A', 'A'))]
    choose = ('choose', arrow('H', 'A'))

    def fixed_history(x):
        return substitution('H', app('shift', x), x)

    policy = pi('u', 'H', substitution('A', app('turn', app('choose', 'u')),
                                        app('choose', app('shift', 'u'))))

    def expected_probe_fix():
        action = app('choose', 'h')
        return telescope(symmetry + renamings + [choose, ('h', 'H'), ('natural', policy),
            ('steady', fixed_history('h'))], ('id', 'A', app('turn', action), action))

    def expected_loop_fix():
        sensor = quantify([('u', 'H'), ('a', 'A')], substitution('B',
            app('rename', app('watch', 'u', 'a')),
            app('watch', app('shift', 'u'), app('turn', 'a'))))
        update = quantify([('u', 'H'), ('a', 'A'), ('b', 'B')], substitution('H',
            app('shift', app('store', 'u', 'a', 'b')),
            app('store', app('shift', 'u'), app('turn', 'a'), app('rename', 'b'))))
        picked = app('choose', 'u')
        step = app('store', 'u', picked, app('watch', 'u', picked))
        closed = pi('u', 'H', arrow(app('M', 'u'), app('M', step)))
        trace = pi('M', arrow('H', {"Universe": {"Concrete": 1}}),
                   arity(app('M', 'root'), closed, app('M', 'h')))
        return telescope(symmetry + [('B', UNIVERSE)] + renamings + [
            ('rename', arrow('B', 'B')), choose, ('watch', arity('H', 'A', 'B')),
            ('store', arity('H', 'A', 'B', 'H')), ('root', 'H'), ('h', 'H'),
            ('policy', policy), ('sensor', sensor), ('update', update),
            ('seed', fixed_history('root')), ('trace', trace)],
            ('id', 'H', app('shift', 'h'), 'h'))

    def expected_precedence():
        def earlier(h, i, j):
            return app('earlier', h, i, j)

        preserved = quantify([('u', 'H'), ('i', 'A'), ('j', 'A')],
            arrow(earlier('u', 'i', 'j'), earlier(app('shift', 'u'),
                app('turn', 'i'), app('turn', 'j'))))
        return telescope(symmetry + renamings + [
            ('earlier', arity('H', 'A', 'A', UNIVERSE)), ('h', 'H'), ('a', 'A'), ('b', 'A'),
            ('covariant', preserved), ('held', fixed_history('h')),
            ('swapA', substitution('A', app('turn', 'a'), 'b')),
            ('swapB', substitution('A', app('turn', 'b'), 'a')),
            ('before', earlier('h', 'a', 'b'))], earlier('h', 'b', 'a'))

    screen = [('X', UNIVERSE), ('B', UNIVERSE), ('read', arrow('X', 'B')),
              ('probe', arrow('X', 'X')), ('cancel', arrow('X', 'X')),
              ('goal', arrow('X', UNIVERSE))]

    def resumed(x):
        return app('cancel', app('probe', x))

    def readings(x):
        return app('read', x), app('read', app('probe', x))

    def expected_screen_safe():
        same = [substitution('B', x, y) for x, y in zip(readings('x'), readings('z'))]
        guard = pi('z', 'X', arity(*same, app('goal', 'z')))
        return telescope(screen + [('x', 'X'), ('undoAt', eq(resumed('x'), 'x')),
            ('guard', guard)], app('goal', resumed('x')))

    def expected_screen_max():
        before, after = readings('x')
        sound = pi('z', 'X', arrow(app('accept', *readings('z')), app('goal', resumed('z'))))
        return telescope(screen + [('accept', arity('B', 'B', UNIVERSE)),
            ('u', 'B'), ('v', 'B'), ('x', 'X'),
            ('undoAll', pi('z', 'X', eq(resumed('z'), 'z'))), ('sound', sound),
            ('pass', app('accept', 'u', 'v')), ('firstHit', substitution('B', 'u', before)),
            ('lastHit', substitution('B', 'v', after))], app('goal', 'x'))

    def expected_response():
        def respond(x, y):
            return app('respond', x, y)

        unit = pi('i', 'X', eq('i', mul('i', 'e')))
        covariant = quantify(variables('aij'),
            eq(respond(mul('a', 'i'), 'j'), mul('a', respond('i', 'j'))))
        common = quantify(variables('aij'),
            eq(respond('i', 'j'), respond(mul('i', 'a'), mul('j', 'a'))))
        return telescope(base + [('respond', arity('X', 'X', 'X')), ('unit', unit),
            ('assoc', assoc), ('covariant', covariant), ('common', common)] + variables('xyv') +
            [('undo', eq(mul('y', 'v'), 'e'))],
            ('id', 'X', respond('x', 'y'), mul('x', mul('v', respond('e', 'e')))))

    def probe(z):
        return mul('x', mul('d', z))

    def expected_compare():
        cancel = quantify(variables('ijt'), arrow(eq(mul('i', 't'), mul('j', 't')),
                                                   ('id', 'X', 'i', 'j')))
        forward = arrow(eq(probe('z'), 'z'), ('id', 'X', 'x', 'y'))
        reverse = arrow(eq('x', 'y'), ('id', 'X', probe('z'), 'z'))
        return telescope(base[:2] + variables('xydz') + [
            ('redo', eq(mul('y', mul('d', 'z')), 'z')), ('cancelR', cancel),
            ('R', UNIVERSE), ('emit', arity(forward, reverse, 'R'))], 'R')

    undone = ('undo', eq(mul('d', mul('y', 't')), 't'))

    def expected_compare_needed():
        detect = pi('z', 'X', arrow(eq(probe('z'), 'z'), ('id', 'X', 'x', 'y')))
        return telescope(base[:2] + variables('xydt') + [undone, ('detect', detect),
            ('tied', eq(mul('x', 't'), mul('y', 't')))], ('id', 'X', 'x', 'y'))

    def expected_dark():
        def preserve(predicate):
            return pi('u', 'X', arrow(app(predicate, 'u'), app(predicate, probe('u'))))

        start = mul('y', 't')
        cycle = pi('p', arrow('X', UNIVERSE),
                   arity(app('p', probe(start)), preserve('p'), app('p', start)))
        return telescope(base[:2] + [('dark', arrow('X', UNIVERSE))] + variables('xydt') + [
            undone, ('quiet', preserve('dark')), ('cycle', cycle),
            ('after', app('dark', mul('x', 't')))], app('dark', start))

    def expected_epoch():
        def at(function, i):
            return app(function, app('code', i))

        same = eq(app('finish', 'i'), app('finish', 'j'))
        step = quantify([('i', 'P'), ('j', 'P')], arity(same, at('m', 'i'), at('m', 'j')))
        linked = pi('m', arrow('C', UNIVERSE), arity(at('m', 's'), step, at('m', 't')))
        sound = pi('i', 'P', substitution('B', at('pulse', 'i'), app('event', app('finish', 'i'))))
        return telescope([(name, UNIVERSE) for name in 'PCXB'] + [
            ('code', arrow('P', 'C')), ('finish', arrow('P', 'X')),
            ('pulse', arrow('C', 'B')), ('event', arrow('X', 'B')),
            ('sound', sound), ('s', 'P'), ('t', 'P'), ('linked', linked)],
            ('id', 'B', at('pulse', 's'), at('pulse', 't')))

    types = {
        'sign_response': expected_response,
        'sign_compare': expected_compare,
        'sign_compare_needed': expected_compare_needed,
        'sign_dark': expected_dark,
        'sign_epoch': expected_epoch,
        'sign_probe_fix': expected_probe_fix,
        'sign_loop_fix': expected_loop_fix,
        'sign_precedence': expected_precedence,
        'sign_screen_safe': expected_screen_safe,
        'sign_screen_max': expected_screen_max,
        'sign_four': expected_four,
        'sign_cancel_four': expected_cancel_four,
        'sign_reach': expected_reach,
        'sign_silent': expected_silent,
        'sign_delivery': expected_delivery,
        'sign_displacement': expected_displacement,
        'sign_tail': expected_tail,
        'sign_fixed': expected_fixed,
        'sign_lock': expected_lock,
        'sign_reversal': expected_reversal,
        'sign_repair': expected_repair,
        'sign_keep': expected_keep,
        'sign_register': expected_register,
        'sign_single': expected_single,
        'sign_feedback': expected_feedback,
        'sign_fold': expected_fold,
        'sign_prefix': expected_prefix,
        'sign_restore': expected_restore,
        'sign_quotient': expected_quotient,
        'sign_class': expected_class,
        'sign_opposite': expected_opposite,
        'sign_loop': expected_loop,
        'sign_loop_squares': expected_loop_squares,
        'sign_loop_four': expected_loop_four,
        'sign_orbit': expected_orbit,
        'sign_double': expected_double,
        'sign_quartet': expected_quartet,
    }
    specs = [
        # On C2, respond(i,j)=i is covariant. At x=0, y=v=1 it
        # misses the response formula without the common preparation.
        ('ActicaSign.vr', 'pi-id', 'sign_response', None,
         'p(respond(i,j)))->p(respond(mul(i,a),mul(j,a)))',
         'p(respond(i,j)))->p(respond(i,j))'),
        # Right projection fixes every preparation for distinct x and y.
        ('ActicaSign.vr', 'pi-id', 'sign_compare', None,
         'p(mul(j,t)))->Path<X>(i,j)', 'p(mul(j,t)))->Path<X>(mul(i,t),mul(j,t))'),
        # On C3 take mul(i,j)=j+1. All commands tie and the two-step
        # probe has no fixed point. No d undoes a step.
        ('ActicaSign.vr', 'pi-id', 'sign_compare_needed', None,
         'p(mul(d,mul(y,t))))->p(t),\n    detect:',
         'p(mul(d,mul(y,t))))->p(mul(d,mul(y,t))),\n    detect:'),
        # Left projection with x=1 and y=d=t=0. Only 1 is dark.
        # The probe takes 0 to 1 forever, so the return is essential.
        ('ActicaSign.vr', 'pi-id', 'sign_dark', None,
         'p(mul(x,mul(d,u))))->p(mul(y,t))',
         'p(mul(x,mul(d,u))))->p(mul(x,mul(d,mul(y,t))))'),
        # Two distinct codes share an endpoint but the detector just
        # copies the code. Its outputs differ on this one link.
        ('ActicaSign.vr', 'pi-id', 'sign_epoch', None,
         'q(test(code(i))))->q(event(finish(i)))', 'q(test(code(i))))->q(test(code(i)))'),
        # On two points let shift and turn exchange them and choose be identity.
        # The policy is equivariant, but neither history is fixed.
        ('ActicaSign.vr', 'pi-id', 'sign_probe_fix', None,
         'steady:fn<p:meta fn(H)->Type>(p(shift(h)))->p(h)',
         'steady:fn<p:meta fn(H)->Type>(p(shift(h)))->p(shift(h))'),
        # H=B={centre,left,right} with a reflection and a single action.
        # Copying a constant left reading moves the fixed centre to the left.
        ('ActicaSign.vr', 'pi-id', 'sign_loop_fix', None,
         'p(rename(watch(u,a))))->p(watch(shift(u),turn(a)))',
         'p(rename(watch(u,a))))->p(rename(watch(u,a)))'),
        # On two points exchanged by shift and turn, order the history
        # itself first. This is covariant but the reverse at h fails.
        ('ActicaSign.vr', 'pi-id', 'sign_precedence', None,
         'held:fn<p:meta fn(H)->Type>(p(shift(h)))->p(h)',
         'held:fn<p:meta fn(H)->Type>(p(shift(h)))->p(shift(h))'),
        # Identity read and probe, x=0 the only goal, cancellation writes 1.
        ('ActicaSign.vr', 'pi-id', 'sign_screen_safe', None,
         'undoAt:fn<p:meta fn(X)->Type>(p(cancel(probe(x))))->p(x)',
         'undoAt:fn<p:meta fn(X)->Type>(p(cancel(probe(x))))->p(cancel(probe(x)))'),
        # Probe adds one modulo three, read=[0,0,1], cancellation subtracts
        # one. Only 1 satisfies the goal. The sound pair (0,1) misses x=0.
        ('ActicaSign.vr', 'pi-id', 'sign_screen_max', None,
         'lastHit:fn<p:meta fn(B)->Type>(p(v))->p(read(probe(x)))',
         'lastHit:fn<p:meta fn(B)->Type>(p(v))->p(v)'),
        # Two neighbouring reflections of the square. Their product
        # and its reverse are inverse quarter turns, with a nonidle square.
        ('ActicaSign.vr', 'pi-id', 'sign_four', None,
         'dark:fn<p:meta fn(X)->Type>(p(e))->p(mul(mul(a,b),mul(a,b)))',
         'dark:fn<p:meta fn(X)->Type>(p(e))->p(e)'),
        ('ActicaSign.vr', 'pi-id', 'sign_cancel_four', None,
         'swapAB:fn<p:meta fn(X)->Type>(p(mul(a,b)))->p(mul(b,a))',
         'swapAB:fn<p:meta fn(X)->Type>(p(mul(a,b)))->p(mul(a,b))'),
        # In the two-element additive group, x=1, v=y=0 breaks reach.
        ('ActicaSign.vr', 'pi-id', 'sign_reach', None,
         'backX:fn<p:meta fn(X)->Type>(p(mul(v,x)))->p(e)',
         'backX:fn<p:meta fn(X)->Type>(p(mul(v,x)))->p(mul(v,x))'),
        # Two dark starts, only y turns bright. "Quiet" means a dark
        # endpoint. Ignoring the second reading would conceal a fault.
        ('ActicaSign.vr', 'pi-id', 'sign_silent', None,
         'after:fn<p:meta fn(B)->Type>(p(showAt(act(x))))->p(showAt(act(y)))',
         'after:fn<p:meta fn(B)->Type>(p(showAt(act(x))))->p(showAt(act(x)))'),
        # The first attempt toggles the payload. The second and tick
        # leave it invariant. Dropping the first changes the result.
        ('ActicaSign.vr', 'pi-id', 'sign_delivery', None,
         'still:fn<p:meta fn(X)->Type>(p(data(tryStep(s))))->p(data(s))',
         'still:fn<p:meta fn(X)->Type>(p(data(tryStep(s))))->p(data(tryStep(s)))'),
        # In the two-element additive group take t=h=0, b=1.
        # Omitting the inverse test changes the displacement.
        ('ActicaSign.vr', 'pi-id', 'sign_displacement', None,
         'rightBack:fn<p:meta fn(X)->Type>(p(mul(t,b)))->p(e)',
         'rightBack:fn<p:meta fn(X)->Type>(p(mul(t,b)))->p(mul(t,b))'),
        # Boolean toggle, identity goal, report(z)=x. Only the first
        # origin is identified by this observation.
        ('ActicaSign.vr', 'pi-id', 'sign_tail', None,
         'nextTail:fn<p:meta fn(K)->Type>(p(report(z)))->p(goal(next(x)))',
         'nextTail:fn<p:meta fn(K)->Type>(p(report(z)))->p(goal(x))'),
        # Constant zero product, z=1, phase identity, advance to zero.
        ('ActicaSign.vr', 'pi-id', 'sign_fixed', None,
         'squareIdle:fn<p:meta fn(X)->Type>(p(mul(z,z)))->p(z)',
         'squareIdle:fn<p:meta fn(X)->Type>(p(mul(z,z)))->p(mul(z,z))'),
        # Two disjoint fixed points, only late is valid, R is empty.
        ('ActicaSign.vr', 'pi-id', 'sign_lock', None,
         'aligned:fn<p:meta fn(X)->Type>(p(next(next(late))))->p(bad)',
         'aligned:fn<p:meta fn(X)->Type>(p(next(next(late))))->p(late)'),
        # Constant-zero semigroup, equality, x = 1. Squares coalesce
        # but h*x*h = 0. Weakening cancellation to transport fails.
        ('ActicaSign.vr', 'pi-id', 'sign_reversal', None,
         'reflectX:fn<i:meta X,j:meta X>(rel(mul(x,i),mul(x,j)))->rel(i,j)',
         'reflectX:fn<i:meta X,j:meta X>(rel(mul(x,i),mul(x,j)))->rel(mul(x,i),mul(x,j))'),
        # Equality, constant-zero product, u = v = 1. The command
        # never compensates even its own reference endpoint.
        ('ActicaSign.vr', 'pi-id', 'sign_repair', None,
         'calibrated:fn<p:meta fn(X)->Type>(p(mul(a,i)))->p(u)',
         'calibrated:fn<p:meta fn(X)->Type>(p(mul(a,i)))->p(mul(a,i))'),
        # Equality, identity f, constant g. Only the second trace
        # differs. Forgetting it makes protection impossible.
        ('ActicaSign.vr', 'pi-id', 'sign_keep', None,
         'sameG:second(f(x),f(y))', 'sameG:second(f(x),f(x))'),
        # Blind display, write(a,s) = a, equality, x = m != y.
        # A second hit on a different cell proves nothing.
        ('ActicaSign.vr', 'pi-id', 'sign_register', None,
         'hitY:fn<p:meta fn(M)->Type>(p(write(y,j)))->p(m)',
         'hitY:fn<p:meta fn(M)->Type>(p(write(y,j)))->p(write(y,j))'),
        # In {e,0} with the universal relation, a=d=x=0, y=e,
        # both alleged preimages coincide but a(d y) fails to reach y.
        ('ActicaSign.vr', 'pi-id', 'sign_single', None,
         'reachY:fn<p:meta fn(X)->Type>(p(mul(a,mul(d,y))))->p(y)',
         'reachY:fn<p:meta fn(X)->Type>(p(mul(a,mul(d,y))))->p(mul(a,mul(d,y)))'),
        # Identity and two resets. The bit "reset to true" ties x=e to
        # y=reset-false. Prefix a=reset-true hides the distinction on
        # squares, but x a and y a differ. Prefix cancellation matters.
        ('ActicaSign.vr', 'pi-id', 'sign_feedback', None,
         'back:fn<p:meta fn(X)->Type>(p(mul(d,a)))->p(e)',
         'back:fn<p:meta fn(X)->Type>(p(mul(d,a)))->p(mul(d,a))'),
        # In {e,0}, equality, x=0 and y=a=e. Both act alike on 0.
        ('ActicaSign.vr', 'pi-id', 'sign_fold', None,
         'initial:rel(x,y)', 'initial:rel(x,x)'),
        # In {e,0}, equality, x=0 and y=b=z=e. The prefix reaches
        # 0, not z. The commands agree on 0 and disagree on e.
        ('ActicaSign.vr', 'pi-id', 'sign_prefix', None,
         'restoreX:fn<p:meta fn(X)->Type>(p(mul(b,x)))->p(e)',
         'restoreX:fn<p:meta fn(X)->Type>(p(mul(b,x)))->p(mul(b,x))'),
        # A successor map has a left inverse but no right inverse.
        ('ActicaSign.vr', 'pi-id', 'sign_restore', None,
         'p(mul(b,a)))->p(e))->R', 'p(mul(b,x)))->p(e))->R'),
        # Two different transpositions in S3 square to the identity,
        # while their quotient has order three.
        ('ActicaSign.vr', 'pi-id', 'sign_quotient', None,
         'p(mul(h,a)))->p(mul(a,h))', 'p(mul(h,a)))->p(mul(h,a))'),
        # In C3 the partition {e,a}, {a^2} is transitive but unstable.
        ('ActicaSign.vr', 'pi-id', 'sign_class', None,
         'rel(x,y))->rel(mul(c,x),mul(c,y))', 'rel(x,y))->rel(x,y)'),
        # In C2 acting by signs on integers take a = b = e, j = -1.
        # Then a^2 = e allows B(1) = 1 while -A(1) = -1.
        ('ActicaSign.vr', 'pi-id', 'sign_opposite', None,
         'measured:fn<p:meta fn(X)->Type>(p(mul(a,a)))->p(j)',
         'measured:fn<p:meta fn(X)->Type>(p(mul(a,a)))->p(e)'),
        # Commutation alone allows a generator a of C3 with b = e
        # and c = a^-1, for which a b a differs from b.
        ('ActicaSign.vr', 'pi-id', 'sign_loop', None,
         'cross:fn<p:meta fn(X)->Type>(p(mul(a,b)))->p(mul(b,c))',
         'cross:fn<p:meta fn(X)->Type>(p(mul(a,b)))->p(mul(b,a))'),
        # If the second return only gives b a a = b, take a = e
        # and b a generator of C3. The two squares then differ.
        ('ActicaSign.vr', 'pi-id', 'sign_loop_squares', None,
         'bab:fn<p:meta fn(X)->Type>(p(mul(mul(b,a),b)))->p(a)',
         'bab:fn<p:meta fn(X)->Type>(p(mul(mul(b,a),a)))->p(b)'),
        # A stabilizer d b = b cannot cancel b. In the monoid {e,0}
        # with absorbing zero, choose a = b = 0 and d = e.
        ('ActicaSign.vr', 'pi-id', 'sign_loop_four', None,
         'undo:fn<p:meta fn(X)->Type>(p(mul(d,b)))->p(e)',
         'undo:fn<p:meta fn(X)->Type>(p(mul(d,b)))->p(b)'),
        # Equality on C2 with t=d the non-idle element.
        ('ActicaSign.vr', 'pi-id', 'sign_orbit', None,
         'collision:rel(e,t)', 'collision:rel(t,t)'),
        # With x=e, equality to a^2 is automatic even for a generator of C3.
        ('ActicaSign.vr', 'pi-id', 'sign_double', None,
         'repeated:fn<p:meta fn(X)->Type>(p(mul(mul(a,x),mul(a,x))))->p(mul(x,x))',
         'repeated:fn<p:meta fn(X)->Type>(p(mul(mul(a,x),mul(a,x))))->p(mul(a,a))'),
        # With x=e two distinct reflections in S3 satisfy (ab)x(ba)=x.
        ('ActicaSign.vr', 'pi-id', 'sign_quartet', None,
         'joint:fn<p:meta fn(X)->Type>(p(mul(mul(mul(a,b),x),mul(a,b))))',
         'joint:fn<p:meta fn(X)->Type>(p(mul(mul(mul(a,b),x),mul(b,a))))'),
    ]
    return types, specs
