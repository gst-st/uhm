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

    types = {
        'sign_restore': expected_restore,
        'sign_quotient': expected_quotient,
        'sign_class': expected_class,
        'sign_opposite': expected_opposite,
    }
    specs = [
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
    ]
    return types, specs
