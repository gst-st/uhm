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

    def strips():
        f, g, h, v, w, arc, deriv, psd, pair, eff, sub, neg = map(
            op, 'f g h v w arc deriv psd pair eff sub neg'.split())
        fun = arrow('K','K')
        witness = pi('u','K',arity(arc('u'),eq('K',f('t'),add(f('z'),mul('t',g('u')))),'A'))
        mean = quantify(bind('f g',fun)+[('t','K'), ('A',universe)],arity(deriv('f','g'),arc('t'),witness,'A'))
        inputs = bind('K M J',universe)+ops+[('sub',scalar)]+bind('neg n',fun)
        inputs += [('le',order), ('z','K'), ('one','K'), ('arc',arrow('K',universe)),
                   ('deriv',arity(fun,fun,universe)), ('psd',arrow('M',universe)),
                   ('pair',arity('M','M','K')), ('mean',mean), ('trans',trans),
                   ('scale',rule('a b',arc('a'),le('b','z'),le(mul('a','b'),'z'))),
                   ('drop',rule('a b c',eq('K','c',add('a','b')),le('b','z'),le('c','a'))),
                   ('start',rule('a b c u',eq('K','c',add('a',mul('one','b'))),
                                 le('b','u'),le('c',add('a','u')))),
                   ('pairing',quantify(bind('m t','M'),arity(psd('m'),psd('t'),le('z',pair('m','t'))))),
                   ('sum',rule('a b c',eq('K','c',add('a','b')),le('z','a'),le('z','b'),le('z','c'))),
                   ('times',rule('a b',le('z','a'),le('z','b'),le('z',mul('a','b')))),
                   ('isolate',rule('a b t',eq('K','t',sub('a','b')),le('z','t'),le('b','a'))),
                   ('abs',rule('a b',le('a','b'),le(neg('a'),'b'),le(n('a'),'b')))]
        at = lambda term: pi('i','J',arrow(arc('one'),term))
        inputs += bind('h v w',arrow('J',fun))+[('eff',arrow('J','M')), ('s','M'), ('q','K')]
        inputs += [('last',arc('one')), ('weight',le('z','q')), ('target',psd('s')),
                   ('speed',at(deriv(h('i'),v('i')))), ('accel',at(deriv(v('i'),w('i')))),
                   ('curve',pi('i','J',rule('t',arc('t'),le(w('i','t'),'z')))),
                   ('effective',at(psd(eff('i')))),
                   ('endpoint',at(eq('K',h('i','one'),add(pair(eff('i'),'s'),mul('q',pair('s','s'))))))]
        inputs += bind('xp xm yp ym','J')+bind('c x y bound','K')+[('cap',le('c','bound'))]
        for index, change in [('xp',neg('x')),('xm','x'),('yp',neg('y')),('ym','y')]:
            inputs.append(('split_'+index,eq('K',add(h(index,'z'),v(index,'z')),sub('c',change))))
        inputs += [('A',universe), ('take',arity(le(n('x'),'bound'),le(n('y'),'bound'),'A'))]
        return telescope(inputs,'A')

    def affine(rounding=False):
        pred, r, x, size, err = map(op, 'P r x size err'.split())
        inputs = bind('K I',universe)+ops+[('d',scalar), ('n',arrow('K','K')), ('le',order)]
        plus = rule('a b c f u v',le(d('a','b'),'u'),le(d('c','f'),'v'),
                    le(d(add('a','c'),add('b','f')),add('u','v')))
        tri = rule('a b u v',le(n('a'),'u'),le(d('a','b'),'v'),le(n('b'),add('u','v')))
        def row(term, target):
            return pi('i','I',rule('t',eq('K',term('i'),'t'),target))
        if rounding:
            q = op('q')
            inputs += bind('z one p','K')+[('trans',trans)]
            inputs += [('between',rule('a b',le('b','a'),le('a',add('b','one')),le(d('a','b'),'one'))),
                       ('times',rule('a b t v',le(d('a','b'),'one'),le(n('t'),'v'),
                                 le(d(mul('a','t'),mul('b','t')),'v'))),
                       ('plus',plus),
                       ('dist',rule('a b c',eq('K','c','c'),eq('K',
                          mul('p',add('a',mul('b','c'))),add(mul('p','a'),mul(mul('p','b'),'c'))))),
                       ('subst',rule('a b c t',eq('K','a','b'),le(d('b','c'),'t'),le(d('a','c'),'t'))),
                       ('tri',tri), ('scale',rule('a b',le('z','p'),le(n('a'),'b'),
                                             le(n(mul('p','a')),mul('p','b'))))]
            inputs += bind('q r x size',arrow('I','K')) + bind('a b budget w ceiling','K')
            inputs += [('positive',le('z','p')), ('base',le(d(mul('p','z'),'z'),'z')),
                       ('precise',le(n('a'),'w')), ('width',le(mul('p','w'),'ceiling')),
                       ('lower',row(q,le(r('i'),mul('p','t')))), ('upper',row(q,le(mul('p','t'),add(r('i'),'one'))))]
            start, end, cost, cap = pred('z','z','z'), pred('a','b','budget'), size('i'), 'ceiling'
            result = 'b'
        else:
            q = op('p')
            inputs += [('plus',plus), ('product',rule('a b t u v',le(d('a','b'),'u'),le(n('t'),'v'),
                                    le(d(mul('a','t'),mul('b','t')),mul('u','v')))), ('tri',tri)]
            inputs += bind('p r x err size',arrow('I','K'))+bind('source rounded budget a b delta cap','K')
            inputs += [('initial',le(d('a','b'),'delta')), ('value',le(n('source'),'cap')),
                       ('coeff',row(q,le(d('t',r('i')),err('i'))))]
            start, end = pred('a','b','delta'), pred('source','rounded','budget')
            cost, cap, result = mul(err('i'),size('i')), 'cap', 'rounded'
        step = pi('i','I',rule('u v s',pred('u','v','s'),pred(
                  add('u',mul(q('i'),x('i'))),add('v',mul(r('i'),x('i'))),add('s',cost))))
        inputs += [('box',row(x,le(n('t'),size('i')))),
                   ('rows',pi('P',arity('K','K','K',universe),arity(start,step,end)))]
        return telescope(inputs,le(n(result),add(cap,'budget')))

    def tilt():
        sub, minus, pair = map(op, 'sub tilt pair'.split())
        ident = lambda x, y: eq('K', x, y)
        inputs = bind('K M',universe)+bind('add sub',scalar)
        inputs += [('tilt',arity('M','M','M')), ('pair',arity('M','M','K')),
                   ('chain',rule('a b c',ident('a','b'),ident('b','c'),ident('a','c'))),
                   ('plus',rule('a b c d',ident('a','b'),ident('c','d'),ident(add('a','c'),add('b','d')))),
                   ('carry',rule('a b c',ident('c','c'),ident(add(sub('a','b'),'c'),sub(add('a','c'),'b')))),
                   ('collect',rule('a b c d',ident('d','d'),ident(add(sub('a','b'),sub('c','d')),
                                                                 sub(add('a','c'),add('b','d'))))),
                   ('bilinear',quantify(bind('a b c','M'),arrow(eq('M','c','c'),ident(
                         pair(minus('a','b'),'c'),sub(pair('a','c'),pair('b','c'))))))]
        inputs += bind('y d s u','M') + bind('p r','K')
        def tangent(y):
            return add(add(pair(y,'s'),'p'),add(pair(y,'u'),'r'))
        return telescope(inputs,ident(tangent(minus('y','d')),
                         sub(tangent('y'),add(pair('d','s'),pair('d','u')))))

    controls = [
        ('interval_tilt', tilt, 'add(pair(d,s),pair(d,u))))\nproof', 'sub(pair(d,s),pair(d,u))))\nproof'),
        ('interval_strips', strips, 'yminus:Path<K>(add(h(ym,z),v(ym,z)),sub(c,y))',
         'yminus:Path<K>(add(h(ym,z),v(ym,z)),sub(c,neg(y)))'),
        ('interval_affine', affine, 'add(s,mul(err(i),size(i)))', 'add(s,err(i))'),
        ('interval_rounding', lambda: affine(True), 'add(s,size(i))))->', 's))->'),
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


def digit_source(indices, raw, rounded, low_bits, label):
    """Native per-bit check of the actual signed dyadic floors.

    Source and result are read separately. The low block contributes its
    nonzero flag. Its correction to the high bits is +1 in magnitude for
    inexact negative numerators. The native check enforces the initial
    carry, every transition and absence of overflow.
    """
    places = 18
    limbs = range(3)
    for i in indices:
        if type(raw[i]) is not int or type(rounded[i]) is not int:
            raise ValueError('nonintegral shift witness')
        if not (0 < abs(rounded[i]) < 1 << (places*len(limbs)) and
                1 << low_bits <= abs(raw[i]) < 1 << (places*len(limbs)+low_bits)):
            raise ValueError('not in the range for a nonzero 54-bit quotient')

    def declare(cls, keys):
        return 'type '+cls+' is '+' | '.join(f'N{i}' for i in keys)+';'

    def boolean(x):
        return 'true' if x else 'false'

    def select(data):
        options = [f'Coord.N{i}=>{data(i)}' for i in indices]
        return 'match i { '+','.join(options)+' }'

    def mask(bit):
        def row(i,k):
            ones = [f'Place.N{j}=>true' for j in range(places) if bit(i,j+k*places)]
            if len(ones) in (0, places):
                return boolean(ones)
            return 'match j { '+','.join(ones)+',_=>false }'
        return 'match limb { '+','.join(f'Limb.N{k}=>'+select(lambda i: row(i,k)) for k in limbs)+' }'

    def carry(i,j):
        shift = low_bits + j
        return raw[i] < 0 and abs(raw[i]) % (1 << shift) > (1 << shift)-(1 << low_bits)

    def discarded(i):
        return abs(raw[i]) % (1 << low_bits) != 0

    return '\n'.join([
        declare('Coord',indices), declare('Place',range(places)), declare('Limb',limbs),
        'fn carry(i:Coord,limb:Limb,j:Place)->Bool { '+mask(carry)+' }',
        'fn succ(j:Place)->Place { match j { '+','.join(f'Place.N{k}=>Place.N{(k+1)%places}'
                                                         for k in range(places))+' } }',
        f'fn {label}(i:Coord,limb:Limb,j:Place)->Bool ensures result {{',
        '    let a = '+mask(lambda i,j: (abs(raw[i])>>(low_bits+j)) & 1)+';',
        '    let b = '+mask(lambda i,j: (abs(rounded[i])>>j) & 1)+';',
        '    let cin = carry(i,limb,j);',
        '    let last = match j { Place.N17=>true, _=>false };',
        '    let done = last && match limb { Limb.N2=>true,_=>false };',
        '    let upper = if last { match limb { Limb.N0=>Limb.N1,_=>Limb.N2 } } else { limb };',
        '    let cout = !done && carry(i,upper,succ(j));',
        '    let low = '+select(lambda i: boolean(discarded(i)))+';',
        '    let s = '+select(lambda i: boolean(raw[i] < 0))+';',
        '    let t = '+select(lambda i: boolean(rounded[i] < 0))+';',
        '    let edge = match j { Place.N0=>match limb { Limb.N0=>cin == (s && low), _=>true },_=>true };',
        '    edge && (s == t) && ((cin != a) == b) && ((cin && a) == cout)',
        '}', ''])


def grid_rounding(root, expect):
    """Rebuild the count cube using the fixed dyadics shared with Lean.

    The Python boundary is explicit: read the frame and centre, check all
    four Hessians on the whole count box, recover the affine normal forms
    and supply signed bits of the numerators and integer strip proposals.
    The native finite case check never receives a Python rounding verdict.
    """
    import re
    from fractions import Fraction
    import triple_pair_local as local
    import triple_pair_grid as grid

    source = (root/'TripleWitness.lean').read_text()

    def witness(name, m, n):
        prefix = f'def {name} : Array Nat := #['
        expect(source.count(prefix) == 1, 'ambiguous dyadic witness')
        packed = source.split(prefix)[1].split(']')[0].strip().split(',')
        expect(len(packed) == m and all(re.fullmatch('0x[0-9a-f]+', s.strip()) for s in packed),
               'invalid packed witness')
        integers = [int(s, 16) for s in packed]
        expect(all(x < 1 << (256*n) for x in integers), 'invalid witness padding')
        return [[(x >> (256*j)) % (1 << 256) - (1 << 255) for j in range(n)] for x in integers]

    w = local._Box(witness('frame',35,28))
    y = local._Box(witness('centre',1,15)[0])
    unit = local.UNIT
    limit = 16
    trial = Fraction(4994368923149319267,10**22)
    seed = local.CANDIDATE
    den = sum(seed[0])
    expect(sum(seed[1]) == den and all(min(row) > 6*limit for row in seed),
           'count cube not in open simplex')
    anchor = [x for row in seed for x in row[:6]]
    local._check(w, y, unit >> 108)
    offset = [unit*v-den*m for v, m in zip(anchor, y.m[:12], strict=True)]
    radii = [(abs(x)+limit*unit+den-1)//den for x in offset]
    for dx, rad in zip(offset,radii,strict=True):
        expect(abs(dx)+den*((unit >> 108)+(unit >> 33)) < (limit+1)*unit,
               'root cube outside count domain')
        expect(abs(dx)+limit*unit <= rad*den, 'rounded radius misses segment')
    t = trial**2 * 10**6 * unit
    y.m[12] = t.numerator//t.denominator
    expect(y.m[12] <= t < y.m[12]+1, 'wrong one-sided level')

    # The tilt is on a dual coordinate, independent of the count perturbation.
    # Both dual signs and the entire segment have to pass the matrix tests.
    for axis in (13, 14):
        for sign in (-1, 1):
            mid = y.m.copy()
            mid[axis] += sign*(unit//8)
            h = local._system(local._Box(mid, radii+[0]*3), w, certify=True, penalty=4)
            expect(local._positive(-h), 'failed tilted Hessian')

    raw = grid._tangent(y, w, anchor, den, limit)
    rounded = grid._integer_bands(raw, limit)
    # Check both affine forms independently of the selected count shift.
    f, j = local._system(y, w)
    targets = [(f[0]-f[2],j[0,:12]-j[2,:12]), (f[1]*2,j[1,:12]*2)]
    a, b, c = f[0], f[1], f[2]
    phi = (y[13]*a + y[14]*b*2 + (local._Box(unit)-y[13])*c
           - (a*a + b*b*2 + c*c)*2)
    gradient = f[3:] - (a*j[0,:12] + b*j[1,:12]*2 + c*j[2,:12])*4
    # Direct supremum over each independent affine count coordinate.
    upper = den*unit*(phi.m.item()+phi.r.item())
    for dx, g, e in zip(offset,gradient.m,gradient.r,strict=True):
        upper += dx*g + limit*unit*abs(g) + (abs(dx)+limit*unit)*e
    expect(upper > 0, 'nonpositive envelope')

    numerators, outputs = [], []
    padding = 1 + len(offset)*limit
    for (u, du), (normal, bias, width), (row, intercept, bound) in zip(
            targets,raw,rounded,strict=True):
        expect(tuple(unit*g for g in du.m) == normal, 'changed strip slope')
        expect(den*unit*u.m.item()+sum(x*g for x,g in zip(offset,du.m,strict=True)) == bias,
               'changed strip intercept')
        error = den*unit*u.r.item() + sum((abs(x)+limit*unit)*e
                                           for x,e in zip(offset,du.r,strict=True))
        expect(width == 8*upper+error, 'wrong strip allowance')
        numerators.extend(n*10**14 for n in (*normal,bias,-width))
        outputs.extend((*row,intercept,padding-bound))
    expect(len(outputs) == len(numerators) == 28, 'incomplete strip data')
    record = dict(limit=limit, trial=[trial.numerator,trial.denominator],
                  denominator_bits=2*local.BITS, padding=padding,
                  signed_numerators=numerators, integer_bands=rounded)
    return record, numerators, outputs


def rounding_instances(numerators, outputs, bits):
    """Emit native finite predicates, paired with numerical counterchecks."""
    for start in range(0,28,4):
        indices = range(start,start+4)
        label = f'signed_grid_{start:02d}'
        correct = digit_source(indices, numerators, outputs, bits, label)
        bad = list(outputs)
        width = next((i for i in indices if i%14 == 13), None)
        if width is not None:
            # The encoded width is padding minus the proposed bound.
            bad[width] += 1
            mutation = 'missing_width_unit'
        else:
            bad[start] = -bad[start]
            mutation = 'reversed_normal'
        wrong = digit_source(indices, numerators, bad, bits, label)
        yield label, correct, wrong, mutation
