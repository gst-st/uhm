"""Independent Pi/Id signatures and host obligations for TripleInterval.vr."""


def install(app, arity, pi, arrow, quantify, telescope, universe):
    def op(name):
        return lambda *xs: app(name, *xs)

    def bind(names, domain):
        return [(key, domain) for key in names.split()]

    def eq(domain, u, v):
        return 'id', domain, u, v

    def rule(names, *terms):
        return quantify(bind(names, 'K'), arity(*terms))

    def tri(domain):
        return quantify(bind('u v w', domain), rule('a b', le(d('u','v'),'a'),
                        le(d('v','w'),'b'), le(d('u','w'),add('a','b'))))

    le, lt, add, mul, d, n = map(op, 'le lt add mul d n'.split())
    scalar = arity('K', 'K', 'K')
    order = arity('K', 'K', universe)
    ops = bind('add mul', scalar)
    relations = bind('le lt', order)
    trans = rule('i j k', le('i','j'), le('j','k'), le('i','k'))
    mono = rule('i j k', le('i','j'), le(mul('k','i'), mul('k','j')))

    def product():
        p = op('p')
        case = bind('u v w', 'V')
        left = quantify(case, rule('s', le(d('v','w'),'s'),
                        le(d(p('u','v'),p('u','w')),mul(n('u'),'s'))))
        right = quantify(case, arrow(eq('V','w','w'),
                         le(d(p('u','w'),p('v','w')),mul(d('u','v'),n('w')))))
        size = quantify(case[:2], rule('s', le(d('u','v'),'s'), le(n('v'),add(n('u'),'s'))))
        bound = add('eps', add(mul(n('a'),'rb'),mul('ra',add(n('b'),'rb'))))
        inputs = bind('V K', universe)
        inputs += [('p', arity('V','V','V')), ('d', arity('V','V','K')), ('n', arrow('V','K'))]
        inputs += ops + [('le',order), ('trans',trans),
                         ('times',rule('i j k l', le('i','j'), le('k','l'),
                                       le(mul('i','k'),mul('j','l')))),
                         ('tri',tri('V')), ('left',left), ('right',right), ('size',size)]
        inputs += bind('a b x y m', 'V') + bind('ra rb eps cap', 'K')
        inputs += [('ex',le(d('a','x'),'ra')), ('ey',le(d('b','y'),'rb')),
                   ('round',le(d('m',p('a','b')),'eps')), ('out',le(bound,'cap'))]
        return telescope(inputs, le(d('m',p('x','y')),'cap'))

    def interval_sum():
        total, pred = op('sum'), op('P')
        m, x, r = map(op, ('m','x','r'))
        inputs = bind('V K I',universe) + [('z','V'), ('o','K'), ('sum',arity('V','V','V')),
                                           ('d',arity('V','V','K')), ('add',scalar), ('le',order)]
        inputs += bind('m x',arrow('I','V')) + [('r',arrow('I','K'))] + bind('l h','V') + [('b','K')]
        combine = quantify(bind('u v w t','V'), rule('a c',le(d('u','v'),'a'),le(d('w','t'),'c'),
                           le(d(total('u','w'),total('v','t')),add('a','c'))))
        entry = pi('i','I',rule('a',eq('K',r('i'),'a'),le(d(m('i'),x('i')),'a')))
        fold = quantify([('i','I')]+bind('u v','V'),rule('a',pred('u','v','a'),
                        pred(total('u',m('i')),total('v',x('i')),add('a',r('i')))))
        rows = pi('P',arity('V','V','K',universe),arity(pred('z','z','o'),fold,pred('l','h','b')))
        inputs += [('base',le(d('z','z'),'o')), ('combine',combine), ('entry',entry), ('rows',rows)]
        return telescope(inputs,le(d('l','h'),'b'))

    def reciprocal():
        p = op('P')
        inputs = [('K',universe), ('le',order), ('mul',scalar), ('trans',trans), ('mono',mono),
                  ('cancel',rule('i j k',le(mul('i','k'),mul('j','k')),le('i','j')))]
        inputs += bind('lo x hi a y b one','K')
        inputs += [('low',le('lo','x')), ('high',le('x','hi')), ('down',le(mul('a','hi'),'one')),
                   ('up',le('one',mul('b','lo'))), ('inv',eq('K',mul('y','x'),'one')),
                   ('subst',quantify(bind('i j','K')+[('P',arrow('K',universe))],
                                     arity(eq('K','i','j'),p('j'),p('i')))),
                   ('F',universe), ('take',arity(le('a','y'),le('y','b'),'F'))]
        return telescope(inputs,'F')

    def tail():
        plus, prod, below, gap = map(op, 'plus prod below gap'.split())
        inputs = bind('M K',universe) + bind('plus prod',arity('M','M','M')) + [('n',arrow('M','K'))]
        inputs += ops + [('le',order), ('below',arrow('K',universe)), ('gap',arrow('K','K')), ('trans',trans)]
        bounds = [le(n('u'),'a'),le(n('v'),'b')]
        inputs += [('bound',quantify(bind('u v t','M'), rule('a b',eq('M','t',plus('u','v')),
                              *bounds,le(n('t'),add('a','b'))))),
                   ('times',quantify(bind('u v','M'), rule('a b',*bounds,le(n(prod('u','v')),mul('a','b'))))),
                   ('move',rule('i j k',below('k'),le('i',add('j',mul('k','i'))),le(mul(gap('k'),'i'),'j'))),
                   ('cancel',rule('i j k',below('k'),le(mul(gap('k'),'i'),mul(gap('k'),'j')),le('i','j')))]
        inputs += bind('E R T','M') + bind('e r cap','K')
        inputs += [('err',le(n('E'),'e')), ('size',le(n('R'),'r')), ('unit',below('e')),
                   ('recur',eq('M','T',plus(prod('E',prod('E','R')),prod('E','T')))),
                   ('refl',rule('a b',eq('K','a','b'),le('a','b'))),
                   ('slack',le(mul('e',mul('e','r')),mul(gap('e'),'cap')))]
        return telescope(inputs,le(n('T'),'cap'))

    def root():
        sub, g, pre, f = map(op, 'sub g R F'.split())
        end = arrow('X','X')

        def ball(x):
            return le(d('c',x),'r')

        def lip(t):
            return quantify(bind('u v','X'), arity(ball('u'),ball('v'),
                            le(d(t('u'),t('v')),mul('k',d('u','v')))))

        def step(x):
            return sub(x,pre(f(x)))

        least = pi('y','X',arrow(ball('y'),le(d('x',g('x')),d('y',g('y')))))
        attain = pi('x','X',arity(ball('x'),least,'A'))
        compact = quantify([('g',end), ('k','K'), ('A',universe)],arity(lip(g),attain,'A'))
        inputs = bind('X K',universe) + [('sub',arity('X','X','X')), ('d',arity('X','X','K'))]
        inputs += ops + relations + bind('c z','X') + bind('r one','K')
        inputs += [('trans',trans), ('mono',mono), ('tri',tri('X')), ('centre',ball('c')), ('compact',compact),
                   ('separate',quantify(bind('u v','X'),rule('k',lt('k','one'),
                    le(d('u','v'),mul('k',d('u','v'))),eq('X','u','v')))),
                   ('remove',quantify(bind('u v','X'),arrow(eq('X','u',sub('u','v')),eq('X','v','z'))))]
        inputs += bind('R F',end) + bind('k delta','K')
        inputs += [('reflect',pi('u','X',arrow(eq('X',pre('u'),'z'),eq('X','u','z')))),
                   ('lip',lip(step)), ('err',le(d('c',step('c')),'delta')),
                   ('budget',le(add('delta',mul('k','r')),'r')), ('shrink',lt('k','one')),
                   ('A',universe), ('take',pi('x','X',arity(ball('x'),eq('X',f('x'),'z'),'A')))]
        return telescope(inputs,'A')

    def exclusion():
        f, g, h, v, w, arc, deriv, psd, pair = map(op, 'f g h v w arc deriv psd pair'.split())
        fun = arrow('K','K')
        witness = pi('u','K',arity(arc('u'),eq('K',f('t'),add(f('z'),mul('t',g('u')))),'A'))
        mean = quantify(bind('f g',fun)+[('t','K'), ('A',universe)],arity(deriv('f','g'),arc('t'),witness,'A'))
        inputs = bind('K M',universe)+ops+relations+bind('z one','K')
        inputs += [('arc',arrow('K',universe)), ('deriv',arity(fun,fun,universe)),
                   ('psd',arrow('M',universe)), ('pair',arity('M','M','K')), ('mean',mean),
                   ('positive',rule('t',arc('t'),lt('z','t'))),
                   ('scale',rule('a b',lt('z','a'),lt('b','z'),lt(mul('a','b'),'z'))),
                   ('shift',rule('a b c',eq('K','a','z'),lt('b','z'),eq('K','c',add('a','b')),lt('c','z'))),
                   ('pairing',quantify(bind('m n','M'),arity(psd('m'),psd('n'),le('z',pair('m','n')))))]
        inputs += [(key,rule('a b',le('z','a'),le('z','b'),le('z',operation('a','b'))))
                   for key, operation in [('sum',add), ('times',mul)]]
        inputs += [('conflict',quantify(bind('a b','K')+[('A',universe)],
                    arity(eq('K','a','b'),lt('a','z'),le('z','b'),'A')))]
        inputs += bind('h v w',fun)+bind('u0 s0','M')+[('q','K')]
        inputs += [('last',arc('one')), ('speed',deriv('h','v')), ('acc',deriv('v','w')),
                   ('base',eq('K',h('z'),'z')), ('stationary',eq('K',v('z'),'z')),
                   ('curve',rule('t',arc('t'),lt(w('t'),'z'))), ('weight',le('z','q')),
                   ('effective',psd('u0')), ('endpoint',eq('K',h('one'),
                    add(pair('u0','s0'),mul('q',pair('s0','s0'))))),
                   ('N',universe), ('L',universe), ('nonneg',arrow('N',universe)),
                   ('compress',arity('N','L','M'))]
        compress, nonneg = op('compress'), op('nonneg')
        inputs += [('preserve',quantify([('m','N'),('t','L')],arrow(nonneg('m'),psd(compress('m','t'))))),
                   ('subst',quantify(bind('p q','M'),arity(eq('M','p','q'),psd('p'),psd('q')))),
                   ('matrix','N'), ('graph','L'), ('schur',eq('M',compress('matrix','graph'),'s0')),
                   ('A',universe), ('rival',nonneg('matrix'))]
        return telescope(inputs,'A')

    def lipschitz():
        g, row, part, slope = map(op, 'g row part slope'.split())

        def inside(t):
            return le(d('c',t),'r')

        def norm(i, u, v):
            return part(i,g(u),g(v))

        inputs = bind('X I K',universe) + [('d',arity('X','X','K')), ('part',arity('I','X','X','K')),
              ('le',order), ('mul',scalar), ('c','X'), ('r','K'), ('k','K'), ('g',arrow('X','X')),
              ('slope',arity('I','X','X','X','K')), ('row',arity('I','X','K')), ('trans',trans)]
        peak = pi('i','I',arrow(eq('K',d('u','v'),part('i','u','v')),'A'))
        secant = pi('t','X',arity(inside('t'),eq('K',norm('i','u','v'),slope('i','t','u','v')),'A'))
        ends = bind('u v','X')+[('A',universe)]
        inputs += [('mono',rule('i j l',le('i','j'),le(mul('i','l'),mul('j','l')))),
                   ('peak',quantify(ends,arrow(peak,'A'))),
                   ('secant',quantify([('i','I')]+ends,arity(inside('u'),inside('v'),secant,'A'))),
                   ('estimate',quantify([('i','I')]+bind('t u v','X'),arrow(inside('t'),
                        le(slope('i','t','u','v'),mul(row('i','t'),d('u','v')))))),
                   ('envelope',quantify([('i','I'),('t','X')],arrow(inside('t'),le(row('i','t'),'k')))),
                   ('subst',rule('i j l',eq('K','i','j'),le('j','l'),le('i','l')))]
        inputs += bind('x y','X')+[('left',inside('x')), ('right',inside('y'))]
        return telescope(inputs,le(d(g('x'),g('y')),mul('k',d('x','y'))))

    def eigen():
        diag, rad = op('diag'), op('rad')
        row = le(mul(diag('i'),'w'),add(mul('value','w'),mul(rad('i'),'w')))
        coordinate = quantify([('i','I'), ('w','K')],arity(lt('z','w'),row,'A'))
        inputs = bind('I K',universe)+[('z','K')]+ops+relations+bind('diag rad',arrow('I','K'))
        inputs += [('value','K'), ('stretch',rule('a b w',lt('a','b'),lt('z','w'),lt(mul('a','w'),mul('b','w')))),
                   ('step',rule('a b t',lt('a','b'),le('b',add('t','a')),lt('z','t'))),
                   ('cancel',rule('a w',lt('z','w'),lt('z',mul('a','w')),lt('z','a'))),
                   ('strict',pi('i','I',rule('t',eq('K',diag('i'),'t'),lt(rad('i'),'t')))),
                   ('coordinate',pi('A',universe,arrow(coordinate,'A')))]
        return telescope(inputs,lt('z','value'))

    def preconditioner():
        sub, linear, a, b, pre, jac = map(op, 'sub linear a b pre jac'.split())
        end = arrow('X','X')

        def zero(x):
            return eq('X',x,'z')

        rank = quantify(bind('a b',end),arity(linear('a'),linear('b'),
                   pi('x','X',arrow(zero(a(b('x'))),zero('x'))),
                   pi('u','X',arrow(zero(a('u')),zero('u')))))
        kx = mul('k',n('x'))
        inputs = bind('X K',universe)+[('z','X'), ('one','K'), ('n',arrow('X','K')), ('mul',scalar)]
        inputs += relations+[('sub',arity('X','X','X')), ('linear',arrow(end,universe)), ('rank',rank)]
        inputs += [('same',quantify(bind('x y','X'),rule('k',zero('y'),le(n(sub('x','y')),kx),le(n('x'),kx)))),
                   ('separate',pi('x','X',rule('k',lt('k','one'),le(n('x'),kx),zero('x'))))]
        inputs += bind('pre jac',end)+[('k','K'), ('a',linear('pre')), ('b',linear('jac')), ('shrink',lt('k','one'))]
        inputs += [('residual',pi('x','X',rule('t',eq('K',n('x'),'t'),le(n(sub('x',pre(jac('x')))),mul('k','t'))))),
                   ('u','X'), ('h',zero(pre('u')))]
        return telescope(inputs,zero('u'))

    def unique():
        sub, pre, f = map(op, 'sub pre f'.split())

        def ball(x):
            return le(d('c',x),'r')

        def step(x):
            return sub(x,pre(f(x)))

        inputs = bind('X K',universe)+bind('z c','X')+bind('r k one','K')
        inputs += [('sub',arity('X','X','X')), ('d',arity('X','X','K')), ('mul',scalar)]+relations
        inputs += [('erase',quantify(bind('x y','X'),arrow(eq('X','y','z'),eq('X',sub('x','y'),'x')))),
                   ('move',quantify(bind('u v x y','X'),rule('a',eq('X','u','x'),eq('X','v','y'),
                            le(d('u','v'),'a'),le(d('x','y'),'a')))),
                   ('separate',quantify(bind('x y','X'),rule('b',lt('b','one'),
                            le(d('x','y'),mul('b',d('x','y'))),eq('X','x','y'))))]
        inputs += bind('pre f',arrow('X','X'))
        inputs += [('zero',pi('x','X',arrow(eq('X','x','z'),eq('X',pre('x'),'z')))),
                   ('lip',quantify(bind('u v','X'), arity(ball('u'),ball('v'),
                            le(d(step('u'),step('v')),mul('k',d('u','v')))))),
                   ('shrink',lt('k','one')), ('a','X'), ('b','X'), ('ha',ball('a')), ('hb',ball('b')),
                   ('fa',eq('X',f('a'),'z')), ('fb',eq('X',f('b'),'z'))]
        return telescope(inputs,eq('X','a','b'))

    controls = [
        ('interval_unique', unique, 'fb:Path<X>(f(b),z)', 'fb:Path<X>(f(a),z)'),
        ('interval_lipschitz', lipschitz, 'le(row(i,t),k)', 'le(row(i,c),k)'),
        ('interval_eigen', eigen, 'lt(rad(i),t)', 'le(rad(i),t)'),
        ('interval_preconditioner', preconditioner, 'le(n(sub(x,pre(jac(x)))),mul(k,t))', 'le(n(sub(x,pre(x))),mul(k,t))'),
        ('interval_product', product, 'mul(ra,add(n(b),rb)))),cap)):', 'mul(ra,n(b)))),cap)):'),
        ('interval_sum', interval_sum, 'add(a,r(i))))->P(l,h,b)', 'add(a,a)))->P(l,h,b)'),
        ('interval_reciprocal', reciprocal, 'down:le(mul(a,hi),one)', 'down:le(mul(a,lo),one)'),
        ('inverse_tail', tail, 'slack:le(mul(e,mul(e,r)),mul(gap(e),cap))', 'slack:le(mul(e,mul(e,mul(e,r))),mul(gap(e),cap))'),
        ('interval_root', root, 'budget:le(add(delta,mul(k,r)),r)', 'budget:le(delta,r)'),
        ('interval_exclusion', exclusion, 'effective:psd(u0)', 'effective:psd(s0)'),
    ]
    types = {name: factory for name, factory, _, _ in controls}
    specs = [('TripleInterval.vr','pi-id',name,None,old,new) for name, _, old, new in controls]
    return types, specs

def check_controls(expect):
    """Audit the concrete dyadic run, separately from the native Pi/Id proofs.

    Instrument arithmetic only during verification. Proposals may depend on
    LAPACK. Receipt constants below are portable outward bounds, not bitwise
    hashes of eigenvectors. Every inequality is retested on the current run.
    """
    from collections import Counter
    from contextlib import ExitStack
    from unittest.mock import patch

    import numpy as np
    import triple_pair_local as local

    box, unit = local._Box, local.UNIT
    counts = Counter()
    original_mul = box.__mul__
    original_dot = box.__matmul__
    original_sum = box.sum
    original_inv = local._inverse
    original_pos = local._positive
    original_rec = box.reciprocal

    def encloses(result, point, spread, scale):
        # Verify by endpoint comparisons after clearing denominators, not
        # by repeating the centre rounding and radius rounding algorithm.
        return bool(np.all((result.m-result.r)*scale <= point-spread)
                    and np.all(point+spread <= (result.m+result.r)*scale))

    def multiply(a, b):
        c = original_mul(a, b)
        counts['products'] += c.m.size
        if isinstance(b, int):
            expect(encloses(c, a.m*b, a.r*abs(b), 1), 'integer scaling')
        else:
            spread = (abs(a.m)+a.r)*(abs(b.m)+b.r) - abs(a.m*b.m)
            expect(encloses(c, a.m*b.m, spread, unit), 'rounded product')
        return c

    def dot(a, b):
        c = original_dot(a, b)
        centre = a.m @ b.m
        spread = (abs(a.m)+a.r) @ (abs(b.m)+b.r) - abs(a.m) @ abs(b.m)
        expect(encloses(c, centre, spread, unit), 'rounded dot product')
        counts['dot_entries'] += c.m.size
        return c

    def total(a, axis):
        c = original_sum(a, axis)
        low, high = (a.m-a.r).sum(axis), (a.m+a.r).sum(axis)
        expect(np.all(c.m-c.r <= low) and np.all(high <= c.m+c.r), 'sum enclosure')
        counts['sum_entries'] += c.m.size
        return c

    def reciprocal(a):
        c = original_rec(a)
        expect(np.all(a.m > a.r) and np.all(c.m > c.r), 'nonpositive reciprocal')
        expect(np.all((c.m-c.r)*(a.m+a.r) <= unit**2), 'reciprocal lower endpoint')
        expect(np.all((c.m+c.r)*(a.m-a.r) >= unit**2), 'reciprocal upper endpoint')
        counts['reciprocals'] += c.m.size
        return c

    def tail(e, size, cap):
        return 0 <= e < unit and e*e*size <= unit*(unit-e)*cap

    def inverse(a):
        c = original_inv(a)
        # Recover just the proposed point R, never assuming it is an inverse.
        eye = np.eye(len(a.m), dtype=object)*unit
        m = local._propose(np.linalg.inv(a.floating())).m
        for _ in range(3):
            m = m + ((eye - (m @ a.m)//unit) @ m)//unit
        r = box(m)
        residual = box(eye) - r @ a
        head = r + residual @ r
        # The radius left over in EACH entry has to cover the Neumann tail.
        cap = min((c.r-head.r-abs(head.m-c.m)).flat)
        e = max(sum(row) for row in abs(residual.m)+residual.r)
        size = max(sum(row) for row in abs(m))
        expect(tail(e, size, cap), 'inverse tail does not fit')
        expect(not tail(e, size, (e*e*size-1)//(unit*(unit-e))), 'undersized tail accepted')
        counts['inverse_tails'] += 1
        return c

    def dominant(a):
        # Minimum diagonal value exceeds maximum off-diagonal absolute sum.
        for i, row in enumerate(abs(a.m)+a.r):
            if a.m[i, i]-a.r[i, i] <= sum(row[:i])+sum(row[i+1:]):
                return False
        return True

    def positive(a):
        accepted = original_pos(a)
        if accepted:
            u = local._propose(np.linalg.inv(np.linalg.cholesky(a.floating())))
            congruence = u @ a @ u.t
            expect(dominant(congruence), 'uncertified positive direction')
            expect(not dominant(-congruence), 'reversed sign accepted')
            counts['dominant_rows'] += len(a.m)
        return accepted

    def inclusion(delta, k, radius):
        return 0 <= k < unit and 0 <= delta and delta*unit + k*radius < radius*unit

    w, seed = local._frame(local.CANDIDATE)
    y = local._polish(w, seed)
    radius, size = unit >> 108, unit >> 33
    with ExitStack() as scope:
        for owner, name, test in [(box, '__mul__', multiply), (box, '__matmul__', dot),
                                  (box, 'sum', total), (box, 'reciprocal', reciprocal),
                                  (local, '_inverse', inverse), (local, '_positive', positive)]:
            scope.enter_context(patch.object(owner, name, test))
        rho, contraction = local._check(w, y, radius)
        local._region(w, y, radius, rho, size)
        f, df = local._system(y, w)
        _, j = local._system(box(y.m, radius), w)
        r = inverse(df.midpoint()).midpoint()
        a, b = r @ f, local._eye(15) - r @ j
        delta = max(abs(a.m)+a.r)
        k = max(sum(row) for row in abs(b.m)+b.r)
        expect(contraction*unit == k and inclusion(delta, k, radius), 'wrong Krawczyk budget')
        expect(not inclusion(radius, k, radius) and not inclusion(delta, unit, radius),
               'failed residual or contraction mutation')
        expect(delta <= unit >> 144 and k <= unit >> 72 and
               inclusion(unit >> 144, unit >> 72, radius), 'insufficient dyadic slack')
        gamma_lo = 499436892314931930841971805
        expect(gamma_lo**2*unit*10**6 <= (y.m[12]-radius)*10**60 and
               (y.m[12]+radius)*10**60 <= (gamma_lo+1)**2*unit*10**6,
               'level outside published gain interval')
        expect(not encloses(box(0), 1, 0, unit), 'inward rounding accepted')
    return dict(scale_bits=local.BITS, root_radius_bits=108, region_radius_bits=33,
                residual_upper_bits=144, contraction_upper_bits=72, penalty=rho,
                gain_lower=gamma_lo, gain_denominator=10**30, audited=dict(counts))
