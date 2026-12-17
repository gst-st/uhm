"""Independent Pi/Id specifications for the coefficient-order bridge."""

from itertools import combinations_with_replacement
from math import prod


def install(app, arity, pi, arrow, quantify, telescope, universe):
    def op(name):
        return lambda *args: app(name, *args)

    def scalar(names):
        return [(n, 'R') for n in names]

    def rule(names, *terms):
        return quantify(scalar(names), arity(*terms))

    def path(a, b):
        return 'id', 'R', a, b

    add, mul, le, pos, pred = map(op, ('add', 'mul', 'le', 'pos', 'P'))
    relation = arity('R', 'R', universe)
    op_type = arity('R', 'R', 'R')
    ordered = rule('ab', path('a', 'b'), le('a', 'b'))
    plus = rule('abcd', le('a', 'b'), le('c', 'd'),
                le(add('a', 'c'), add('b', 'd')))

    def lift():
        emb, dbl, succ, gap, lo, hi, lhs, rhs = map(op, 'emb dbl succ gap lo hi lhs rhs'.split())
        zero = emb('cz')
        ctor = arrow('C', 'C')
        pair = [('n', 'C'), ('m', 'C')]

        def step(f, g):
            return quantify(pair, arrow(pred('n', 'm'), pred(f('n'), g('m'))))

        digits = quantify([('i', 'I'), ('P', arity('C', 'C', universe))],
                          arity(pred('cz', 'cz'), step(dbl, dbl), step(succ, succ),
                                step(lambda n: n, succ), pred(lo('i'), hi('i'))))
        common = pi('x', 'X', rule('ab', pred('a', 'b'),
                                    pred(mul('a', gap('x')), mul('b', gap('x')))))
        factors = quantify([('i', 'I'), ('P', relation)],
                           arity(pred(emb(lo('i')), emb(hi('i'))), common, pred(lhs('i'), rhs('i'))))
        row = pi('i', 'I', rule('ab', pred('a', 'b'),
                                 pred(add('a', lhs('i')), add('b', rhs('i')))))
        rows = pi('P', relation, arity(pred(zero, zero), row, pred('l', 'r')))

        def count_rule(f, target):
            return pi('n', 'C', rule('a', path(emb('n'), 'a'), path(f('a'), emb(target('n')))))

        inputs = [(name, universe) for name in 'CRXI']
        inputs += [('cz', 'C'), ('dbl', ctor), ('succ', ctor), ('emb', arrow('C', 'R')),
                   ('one', 'R'), ('add', op_type), ('mul', op_type), ('le', relation),
                   ('gap', arrow('X', 'R')), ('ordered', ordered), ('plus', plus),
                   ('rise', rule('ab', le('a', 'b'), le('a', add('b', 'one')))),
                   ('scale', rule('abc', le(zero, 'c'), le('a', 'b'),
                                  le(mul('a', 'c'), mul('b', 'c')))),
                   ('gaps', pi('x', 'X', rule('a', path(gap('x'), 'a'), le(zero, 'a')))),
                   ('double_emb', count_rule(lambda x: add(x, x), dbl)),
                   ('succ_emb', count_rule(lambda x: add(x, 'one'), succ)),
                   ('transport', rule('abcd', path('a', 'c'), path('b', 'd'), le('a', 'b'), le('c', 'd')))]
        inputs += [(name, arrow('I', 'C')) for name in ['lo', 'hi']] + [('digits', digits)]
        inputs += [(name, arrow('I', 'R')) for name in ['lhs', 'rhs']] + [('factors', factors)]
        inputs += scalar('lr') + [('rows', rows)]
        return telescope(inputs, le('l', 'r'))

    def spread():
        delta, u, den = map(op, ('delta', 'u', 'D'))
        inputs = [('R', universe), ('Q', universe), ('X', universe), ('gap', arrow('X', 'R')),
                  ('le', relation), ('pos', arrow('R', universe)),
                  ('add', op_type), ('mul', op_type)] + scalar(['z', 'one', 'c', 'k', 'floor', 'cap', 'S', 'H'])
        inputs += [(name, arrow('Q', 'R')) for name in ['delta', 'u', 'D', 'off']] + [('bias', 'R')]
        gap = op('gap')

        def certificate(target):
            return pi('P', relation,
                      arity(pred('z','z'), pred('one','one'),
                            rule('ab', pred('a','b'), pred('a',add('b','one'))),
                            rule('abcd', pred('a','b'), pred('c','d'),
                                 pred(add('a','c'), add('b','d'))),
                            pi('x', 'X', rule('ab', pred('a','b'),
                                              pred(mul('a',gap('x')),mul('b',gap('x'))))),
                            rule('abcd', path('a','c'), path('b','d'), pred('a','b'), pred('c','d')),
                            target))

        inputs += [('ordered', ordered), ('plus', plus),
                   ('rise', rule('ab', le('a', 'b'), le('a', add('b', 'one')))),
                   ('times', rule('abd', le('z','d'), le('a','b'),
                                  le(mul('a','d'), mul('b','d')))),
                   ('gaps', pi('x','X', rule('a', path(gap('x'),'a'), le('z','a')))),
                   ('transport', rule('abde', path('a','d'), path('b','e'), le('a','b'), le('d','e'))),
                   ('transit', rule('abd', le('a', 'b'), le('b', 'd'), le('a', 'd'))),
                   ('scale', rule('abd', pos('d'), le('a', 'b'), le(mul('d', 'a'), mul('d', 'b')))),
                   ('cancel', rule('abd', pos('d'), le(mul('a', 'd'), mul('b', 'd')), le('a', 'b'))),
                   ('remove', rule('abd', le(add('a', 'd'), add('b', 'd')), le('a', 'b'))),
                   ('prod', rule('ab', pos('a'), pos('b'), pos(mul('a', 'b')))),
                   ('dist', rule('abde', le(add(mul('d', 'a'), mul('d', 'b')), 'e'),
                                 le(mul('d', add('a', 'b')), 'e'))),
                   ('annihilate', path(mul('c', 'z'), 'z')), ('weight', pos('k'))]
        sq = mul(den('q'), den('q'))
        row = pi('q', 'Q', rule('ab', pred('a', 'b'),
                                 pred(add('a', delta('q')), add('b', u('q')))))
        inputs += [('denominator', pi('q', 'Q', rule('a', path(den('q'), 'a'), pos('a')))),
                   ('cleared', pi('q', 'Q', certificate(
                          pred(add(mul(mul('c', delta('q')), sq), app('off', 'q')),
                             add(mul(u('q'), sq), app('off', 'q')))))),
                   ('rows', pi('P', relation, arity(pred('z', 'z'), row, pred('S', 'H')))),
                   ('cubic', certificate(pred(add(add(mul('k','H'),'floor'),'bias'), add('cap','bias'))))]
        return telescope(inputs, le(add(mul('k', mul('c', 'S')), 'floor'), 'cap'))

    types = {'lift_coefficients': lift, 'lift_spread': spread}
    specs = [
        ('TripleLift.vr', 'pi-id', 'lift_coefficients', None,
         'P(n,succ(m)))->P(lo(i),hi(i))', 'P(succ(n),m))->P(lo(i),hi(i))'),
        ('TripleLift.vr', 'pi-id', 'lift_spread', None,
         'add(mul(u(q),mul(D(q),D(q))),off(q))',
         'add(mul(u(q),D(q)),off(q))'),
    ]
    return types, specs


def expansion(gaps, j, residual, tilt):
    """Evaluate the positive and negative parts separately over N[variables]."""
    from triple_ceiling import MAJORANTS
    coeff = MAJORANTS[j-1]
    terms = [gaps[i]*gaps[k] for i, k in combinations_with_replacement(range(4), 2)]

    def signed(sign, which):
        return sum(max(sign*c, 0)*term for c, term in zip(coeff[which], terms, strict=True))

    return tuple(residual*signed(sign, 0) + 5*tilt*signed(sign, 1) for sign in (1, -1))


def local_sides(j, factor=360):
    """Clear all four masses, keeping each side of the comparison unsigned."""
    from triple_ceiling import variables
    a, b, c, d, u, v = variables(6)
    r = a + 2*b + 3*c + 4*d + v
    gaps = [a, b, c, d]
    gaps[j] += u
    ap, an = expansion(gaps, j, r, u)
    p = [sum(gaps[i:]) for i in range(4)]
    mass = [sum(p[:i] + p[i+1:]) for i in range(4)]
    den = prod(mass)
    num = []
    for i in range(4):
        for k in range(i+1, 4):
            x, y = [h for h in range(4) if h not in (i, k)]
            # Third-site difference obtained by telescoping consecutive gaps.
            t = p[i]*p[k]*sum(gaps[x:y])*mass[i]*mass[k]
            num.append(t*t)
    return factor*(r+5*u)*sum(num) + an*den*den, ap*den*den


def cubic_sides(factor=716):
    """Every sorted quartet occurs once, with the same offsets on both sides."""
    from itertools import combinations
    from triple_ceiling import variables
    g = variables(7)
    t = sum((i+1)*a for i, a in enumerate(g))
    r = sum((i+1)*a for i, a in enumerate(g) if i != 4)
    terms = []
    for q in combinations(range(7), 4):
        gaps = [sum(g[i:k]) for i, k in zip(q, q[1:]+(7,), strict=True)]
        terms.append(expansion(gaps, sum(i < 5 for i in q)-1, r, g[4]))
    hp, hn = map(sum, zip(*terms))
    return 7*hp + factor*t*t*g[-1], 168*t*t*t + 7*hn


def steps(a, b):
    """Construct a paired count by binary doubling and the two successor rules."""
    if not 0 <= a <= b:
        raise ValueError('not an ordered natural coefficient pair')
    for shift in reversed(range(b.bit_length())):
        yield 'D'
        if (a >> shift) & 1:
            yield 'B'
        if ((b-a) >> shift) & 1:
            yield 'R'


def check_rows(sides, reference, degree, expect):
    """Host instantiation of the three folds. Native checks cover the general rule."""
    from hashlib import sha256
    from triple_ceiling import Polynomial
    digest = sha256()
    lower, upper = sides
    keys = sorted(set(lower) | set(upper))
    a, b = Polynomial(), Polynomial()
    count = 0
    for key in keys:
        expect(len(key) == degree, 'wrong monomial degree')
        x, y = lower.get(key, 0), upper.get(key, 0)
        path = ''.join(steps(x, y))
        l = h = 0
        for op in path:
            if op == 'D':
                l *= 2
                h *= 2
            elif op == 'B':
                l += 1
                h += 1
            elif op == 'R':
                h += 1
            else:
                raise ValueError('invalid constructor')
        expect((l,h) == (x,y), 'paired expansion mismatch')
        # Both sides use precisely this word in the gap variables. Multiplying
        # a scalar by these variables in order gives the singleton below.
        a[key], b[key] = l, h
        digest.update((str(key) + ':' + path + '\n').encode('ascii'))
        count += len(path)
    observed = {k: v for k, v in (b-a).items() if v}
    expect(observed == {k: v for k, v in reference.items() if v}, 'signed residual mismatch')
    return dict(rows=len(keys), positive=len(observed), digit_steps=count,
                row_sha256=digest.hexdigest())


def check_controls(expect):
    """Cross-check unsigned folds against independently expanded signed residuals."""
    from triple_ceiling import MAJORANTS, local_residual, global_residual, variables
    local = []
    for j in (1, 2, 3):
        reference = local_residual(j, MAJORANTS)
        local.append(check_rows(local_sides(j), reference, 11, expect))
    gaps = variables(7)
    t = sum((i+1)*a for i, a in enumerate(gaps))
    ref = 7*global_residual(MAJORANTS) - 716*t*t*gaps[-1]
    cubic = check_rows(cubic_sides(), ref, 3, expect)
    # Strictly strengthening either multiplier must break a coefficient comparison.
    rejected = []
    for sides in [local_sides(j, 361) for j in (1,2,3)] + [cubic_sides(717)]:
        a,b = sides
        bad = next((k for k in sorted(a) if a[k] > b.get(k,0)), None)
        expect(bad is not None, 'mutated certificate still ordered')
        try:
            tuple(steps(a[bad], b.get(bad,0)))
        except ValueError:
            rejected.append(list(bad))
        else:
            raise ValueError('invalid count silently admitted')
    return dict(local=local, cubic=cubic, rejected_exponents=rejected)
