"""Independent native terms and semantic mutations for TripleMixture.vr."""


def install(app, arity, arrow, quantify, telescope, universe):
    def op(name):
        return lambda *args: app(name, *args)

    def repeated(names, ty):
        return [(name, ty) for name in names.split()]

    def eq(ty, x, y):
        return 'id', ty, x, y

    def rule(names, types, *terms):
        return quantify(list(zip(names, types, strict=True)), arity(*terms))

    def law(names, types, lhs, rhs, carrier='K'):
        # The final ordinary parameter of a meta telescope is reflexivity
        # on its first variable. It encodes no additional mathematical law.
        return rule(names, types, eq(types[0], names[0], names[0]), eq(carrier, lhs, rhs))

    add, mul, le = map(op, ('add', 'mul', 'le'))
    scalar = arity('K', 'K', 'K')
    order = arity('K', 'K', universe)

    def determinant():
        D, L, R, t, sub, diff = map(op, ('D', 'L', 'R', 't', 'sub', 'diff'))
        inputs = repeated('X Y Z K', universe)
        inputs += [('D', arity('X', 'Y', 'Z')), ('L', arity('K', 'K', 'X', 'X', 'X')),
                   ('R', arity('K', 'K', 'Y', 'Y', 'Y'))]
        inputs += repeated('add sub', arity('Z', 'Z', 'Z')) + repeated('mul diff', scalar)
        inputs += [('t', arity('K', 'Z', 'Z'))]
        i, j, k, x, y, z, u, h = 'ijkxyzuh'
        inputs += [
            ('first', law('ijxyh', 'KKXXY', D(L(i,j,x,y),h),
                          add(t(i,D(x,h)), t(j,D(y,h))), 'Z')),
            ('second', law('ijxhk', 'KKXYY', D(x,R(i,j,h,k)),
                           add(t(i,D(x,h)), t(j,D(x,k))), 'Z')),
            ('expand', law('ijkxy', 'KKKZZ', t(i,add(t(j,x),t(k,y))),
                           add(t(mul(i,j),x), t(mul(i,k),y)), 'Z')),
            ('comm', law('ij', 'KK', mul(i,j), mul(j,i))),
            ('group', law('xyzu', 'ZZZZ', add(add(x,y),add(z,u)), add(add(x,u),add(y,z)), 'Z')),
            ('cancel', law('xyz', 'ZZZ', sub(add(x,z),add(y,z)), sub(x,y), 'Z')),
            ('shift', law('xyzu', 'ZZZZ', sub(add(x,y),add(z,u)), sub(sub(x,u),sub(z,y)), 'Z')),
            ('scalars', law('ijx', 'KKZ', t(diff(i,j),x), sub(t(i,x),t(j,x)), 'Z')),
            ('vectors', law('ixy', 'KZZ', t(i,sub(x,y)), sub(t(i,x),t(i,y)), 'Z'))]
        inputs += repeated('a b c d', 'K') + repeated('p q', 'X') + repeated('v w', 'Y')
        a, b, c, d, p, q, v, w = 'abcdpqvw'
        left = D(L(a,b,p,q), R(d,c,v,w))
        right = D(L(c,d,p,q), R(b,a,v,w))
        det = diff(mul(a,d), mul(b,c))
        return telescope(inputs, eq('Z', sub(left,right), t(det,sub(D(p,v),D(q,w)))))

    def quarter():
        def four(x):
            return add(add(x,x), add(x,x))

        sq, pred = map(op, ('sq', 'P'))
        i, j = 'ij'
        inputs = [('K', universe)] + repeated('add mul sq', scalar) + [('le', order)]
        inputs += repeated('one q x y', 'K') + [
            ('grow', rule('ij', 'KK', eq('K',i,i), le(i,add(i,j)))),
            ('reflect', rule('ij', 'KK', le(add(i,i),add(j,j)), le(i,j))),
            ('subst', quantify([('i','K'), ('j','K'), ('P',arrow('K',universe))],
                               arity(eq('K',i,j), pred(i), pred(j)))),
            ('polar', law('ij', 'KK', add(four(mul(i,j)),sq(i,j)), mul(add(i,j),add(i,j)))),
            ('unit', eq('K', mul('one','one'), 'one')),
            ('total', eq('K', add('x','y'), 'one')),
            ('quarter', eq('K', 'one', four('q')))]
        return telescope(inputs, le(mul('x','y'), 'q'))

    def interval():
        plus, t, n, pos, pred = map(op, ('plus', 't', 'n', 'pos', 'P'))
        i, j, k, l, u, v = 'ijkluv'
        inputs = repeated('V K', universe) + repeated('add mul', scalar) + [
            ('le', order), ('pos', arrow('K',universe)), ('plus', arity('V','V','V')),
            ('t', arity('K','V','V')), ('n', arrow('V','K')),
            ('refl', rule('i', 'K', eq('K',i,i), le(i,i))),
            ('tri', rule('uvij', 'VVKK', le(n(u),i), le(n(v),j), le(n(plus(u,v)),add(i,j)))),
            ('times', rule('ijuk', 'KKVK', le(i,j), le(n(u),k), le(n(t(i,u)),mul(j,k)))),
            ('hom', law('iu', 'KV', mul(i,n(u)), n(t(i,u)))),
            ('dist', law('ijkl', 'KKKK', mul(add(i,j),mul(k,l)), mul(k,add(mul(i,l),mul(j,l))))),
            ('copy', quantify([('u','V'), ('v','V'), ('P',arrow('V',universe))],
                              arity(eq('V',u,v), pred(v), pred(u)))),
            ('transport', rule('ijkl', 'KKKK', eq('K',i,k), eq('K',j,l), le(k,l), le(i,j))),
            ('cancel', rule('ijk', 'KKK', pos(k), le(mul(k,i),mul(k,j)), le(i,j)))]
        inputs += repeated('x y a b q B', 'K') + repeated('err e f', 'V')
        mass, weight = add('a','b'), mul('x','y')
        weighted = plus(t('a','e'), t('b','f'))
        inputs += [('mass', pos(mass)), ('weight', le(weight,'q')),
                   ('lo', le(n('e'),'B')), ('hi', le(n('f'),'B')),
                   ('gap', eq('V', t(mass,'err'), t(weight,weighted)))]
        return telescope(inputs, le(n('err'), mul('q','B')))

    def rectangle():
        mix, lt = map(op, ('mix', 'lt'))
        i, j, p, q, r, s, k = 'ijpqrsk'

        def both(f, g):
            return add(mul(r,f), mul(s,g))

        def panel(prefix):
            row0 = mix('u','v',prefix+'00',prefix+'01')
            row1 = mix('u','v',prefix+'10',prefix+'11')
            return mix('x','y',row0,row1)

        split = quantify([('r','K'), ('s','K'), ('P',universe)],
                         arity(eq('K',add(r,s),'one'), arrow(lt('z',r),'P'), arrow(lt('z',s),'P'), 'P'))
        inputs = [('K', universe)] + repeated('add mul', scalar) + [('mix', arity(*'KKKKK'))]
        inputs += repeated('le lt', order) + repeated('z one', 'K') + [
            ('split', split),
            ('weak', rule('rij', 'KKK', le('z',r), lt(i,j), le(mul(r,i),mul(r,j)))),
            ('strong', rule('rij', 'KKK', lt('z',r), lt(i,j), lt(mul(r,i),mul(r,j)))),
            ('first', rule('ijpq', 'KKKK', lt(i,p), le(j,q), lt(add(i,j),add(p,q)))),
            ('second', rule('ijpq', 'KKKK', le(i,p), lt(j,q), lt(add(i,j),add(p,q)))),
            ('dist', rule('rspqk', 'KKKKK', eq('K',k,k),
                          eq('K',mul(k,mix(r,s,p,q)),both(mul(k,p),mul(k,q))))),
            ('blend', law('rsij', 'KKKK', mix(r,s,i,j), both(i,j))),
            ('carry', rule('ijpq', 'KKKK', eq('K',i,p), eq('K',j,q), lt(p,q), lt(i,j))),
            ('mono', rule('rij', 'KKK', le('z',r), le(i,j), le(mul(r,i),mul(r,j)))),
            ('chain', rule('ijpq', 'KKKK', le(i,j), lt(j,p), le(p,q), lt(i,q)))]
        inputs += repeated('x y u v g energy norm e00 e01 e10 e11 l00 l01 l10 l11', 'K')
        inputs += [('h'+var, le('z',var)) for var in 'xyuvg']
        inputs += [(x+y, eq('K',add(x,y),'one')) for x,y in ('xy','uv')]
        inputs += [('h'+idx, lt('e'+idx,mul('g','l'+idx))) for idx in ('00','01','10','11')]
        inputs += [('upper', le('energy',panel('e'))), ('lower', le(panel('l'),'norm'))]
        return telescope(inputs, lt('energy', mul('g','norm')))

    def budget():
        sq, pos, lt = map(op, ('sq','pos','lt'))
        i,j,k,p,q = 'ijkpq'
        inputs = [('K',universe)] + repeated('add mul sq', scalar)
        inputs += [('le',order), ('lt',order), ('pos',arrow('K',universe))]
        inputs += [
            ('polar', law('ij','KK', add(sq(i,j),mul(add(i,i),add(j,j))), mul(add(i,j),add(i,j)))),
            ('grow', rule('ij','KK', eq('K',i,i), le(i,add(i,j)))),
            ('carry', rule('ijk','KKK',eq('K',j,k),le(i,j),le(i,k))),
            ('left', rule('ijk','KKK',le(i,j),le(mul(k,i),mul(k,j)))),
            ('right', rule('ijk','KKK',le(i,j),le(mul(i,k),mul(j,k)))),
            ('strict', rule('ijk','KKK',pos(k),lt(i,j),lt(mul(k,i),mul(k,j)))),
            ('commute', law('ijk','KKK',mul(i,mul(j,k)),mul(j,mul(i,k)))),
            ('shift', rule('ijk','KKK',eq('K',i,j),le(j,k),le(i,k))),
            ('chain', rule('ijpq','KKKK',le(i,j),lt(j,p),le(p,q),lt(i,q)))]
        inputs += repeated('u v e g m n','K')
        r = add('u','v')
        inputs += [('nonzero',pos(mul(r,r))), ('strictBound',lt('e',mul('g','m'))),
                   ('support',le(mul(mul(r,r),'m'),'n'))]
        return telescope(inputs,lt(mul(sq('u','v'),'e'),mul('g','n')))

    def contrast():
        sq, mix = map(op, ('sq','mix'))
        i,j,k,u,v,x,y,r,s,a,b,d,h,z = 'ijkuvxyrsabdhz'
        unit = lambda i,j: eq('K',add(i,j),'one')
        diff = eq('K',a,add(b,d))
        inputs = [('K',universe)] + repeated('add mul',scalar)
        inputs += [('sq',arrow('K','K')), ('mix',arity(*'KKKKK')), ('le',order)]
        inputs += repeated('z one','K') + [
            ('grow',rule('ij','KK',le(z,j),le(i,add(i,j)))),
            ('trans',rule('ijk','KKK',le(i,j),le(j,k),le(i,k))),
            ('carry',rule('ijuv','KKKK',eq('K',i,u),eq('K',j,v),le(u,v),le(i,j))),
            ('plus',rule('ijuv','KKKK',le(i,u),le(j,v),le(add(i,j),add(u,v)))),
            ('scale',rule('xij','KKK',le(z,x),le(i,j),le(mul(x,i),mul(x,j)))),
            ('prod',rule('xy','KK',le(z,x),le(z,y),le(z,mul(x,y)))),
            ('variance',rule('xyabd','KKKKK',unit(x,y),diff,
                eq('K',add(sq(mix(x,y,a,b)),mul(mul(x,y),sq(d))),add(mul(x,sq(a)),mul(y,sq(b)))))),
            ('unit',rule('xyi','KKK',unit(x,y),eq('K',i,add(mul(x,i),mul(y,i)))))]
        inputs += repeated('x y r s a b d h','K') + [('h'+c,le(z,c)) for c in 'xyrs']
        inputs += [('xy',unit(x,y)), ('rs',unit(r,s)), ('diff',diff), ('nn',le(z,sq(d))),
                   ('lo',le(sq(a),h)), ('hi',le(sq(b),h))]
        return telescope(inputs,le(add(sq(mix(x,y,a,b)),sq(mix(r,s,a,b))),add(h,h)))

    def minor_cone():
        plus, t, norm, lt, pos = map(op, ('plus','t','norm','lt','pos'))
        a,b,c,d,h,i,j,k,l,u,v = 'abcdhijkluv'
        inputs = repeated('K V', universe) + repeated('add mul', scalar)
        inputs += [('plus',arity('V','V','V')), ('t',arity('K','V','V')), ('norm',arrow('V','K'))]
        inputs += repeated('le lt',order) + [
            ('pos',arrow('K',universe)),
            ('triangle',rule('uv','VV',eq('V',u,u),le(norm(plus(u,v)),add(norm(u),norm(v))))),
            ('scale',rule('iub','KVK',pos(i),lt(norm(u),b),lt(norm(t(i,u)),mul(i,b)))),
            ('combine',rule('abcd','KKKK',lt(a,c),lt(b,d),lt(add(a,b),add(c,d)))),
            ('chain',rule('abc','KKK',le(a,b),lt(b,c),lt(a,c))),
            ('dist',law('ijkhl','KKKKK',add(mul(i,mul(k,h)),mul(j,mul(k,l))),
                        mul(k,add(mul(i,h),mul(j,l))))),
            ('subst',rule('abc','KKK',eq('K',b,c),lt(a,b),lt(a,c)))]
        inputs += repeated('x y g H J','K') + repeated('U Vv','V')
        inputs += [('px',pos('x')), ('py',pos('y')),
                   ('left',lt(norm('U'),mul('g','H'))), ('right',lt(norm('Vv'),mul('g','J')))]
        return telescope(inputs,lt(norm(plus(t('x','U'),t('y','Vv'))),
                                    mul('g',add(mul('x','H'),mul('y','J')))))

    def polar():
        D,L,R,B = map(op, ('D','L','R','B'))
        inputs = repeated('X Y Z K',universe)
        inputs += [('D',arity('X','Y','Z')), ('L',arity(*'KKXXX')), ('R',arity(*'KKYYY')),
                   ('B',arity(*'KKZZZ')), ('add',arity(*'ZZZ'))]
        i,j,x,y,h,k,z,u = 'ijxyhkzu'
        inputs += [
            ('left',law('ijxyh','KKXXY',D(L(i,j,x,y),h),B(i,j,D(x,h),D(y,h)),'Z')),
            ('right',law('ijxhk','KKXYY',D(x,R(i,j,h,k)),B(i,j,D(x,h),D(x,k)),'Z')),
            ('distribute',law('ijxyzu','KKZZZZ',add(B(i,j,x,y),B(i,j,z,u)),
                              B(i,j,add(x,z),add(y,u)),'Z'))]
        inputs += repeated('a b','K') + repeated('p q r','X') + repeated('v w u','Y')
        a,b,p,q,r,v,w = 'abpqrvw'
        return telescope(inputs,eq('Z',add(D(L(a,b,p,q),u),D(r,R(a,b,v,w))),
                                   B(a,b,add(D(p,u),D(r,v)),add(D(q,u),D(r,w)))))

    def separator():
        U,T,lt = map(op, ('avgA','avgB','lt'))
        i,j,k = 'ijk'
        inputs = [('K',universe)] + repeated('avgA avgB',scalar) + repeated('le lt',order)
        inputs += [('first',rule('ijk','KKK',lt(i,k),lt(j,k),lt(U(i,j),k))),
                   ('second',rule('ijk','KKK',lt(i,k),lt(j,k),lt(T(i,j),k))),
                   ('chain',rule('ijk','KKK',le(i,j),lt(j,k),lt(i,k))),
                   ('relax',rule('ijk','KKK',lt(i,j),le(j,k),lt(i,k)))]
        inputs += repeated('a b c h n','K')
        inputs += [('low',le('n',T(U('a','b'),'c'))),('tangent',le('h','n')),
                   ('left',lt('a','h')),('middle',lt('b','h')),('right',lt('c','h'))]
        return telescope(inputs,lt('n','n'))

    def secant(frame=False):
        sub = op('sub')
        i,j,k = 'ijk'
        inputs = [('K',universe)] + repeated('add sub mul',scalar)
        inputs += [('factor',law('ijk','KKK',sub(mul(i,j),mul(i,k)),mul(i,sub(j,k)))),
                   ('swap',law('ijk','KKK',mul(mul(i,j),k),mul(j,mul(i,k)))),
                   ('commute',law('ij','KK',mul(i,j),mul(j,i)))]
        if frame:
            inputs += [('cancel',law('ij','KK',add(i,sub(j,i)),j)),
                       ('collect',law('ijk','KKK',add(mul(i,j),mul(i,k)),mul(i,add(j,k))))]
        inputs += repeated('a b m f g r t u v','K')
        a,b,m,f,g,r,t,u,v = 'abmfgrtuv'
        inputs += [('response',eq('K',mul(a,b),mul(m,g))),('active',eq('K',mul(m,r),u)),
                   ('boundary',eq('K',mul(m,t),g))]
        if frame:
            return telescope(inputs,eq('K',add(add(mul(f,u),mul(sub(mul(a,b),mul(m,f)),r)),
                                              mul(mul(m,v),t)),mul(g,add(u,v))))
        return telescope(inputs,eq('K',add(mul(sub(mul(a,b),mul(m,f)),r),mul(mul(m,v),t)),
                                    add(mul(sub(g,f),u),mul(g,v))))

    controls = [
        ('mixture_frame', lambda: secant(True), 'carried:Path<K>(mul(m,t),g)', 'carried:Path<K>(mul(m,t),f)'),
        ('mixture_secant', secant, 'boundary:Path<K>(mul(m,t),g)', 'boundary:Path<K>(mul(m,r),g)'),
        ('mixture_separator', separator, 'middle:lt(b,h)', 'middle:le(b,h)'),
        ('mixture_polar', polar, 'D(r,R(a,b,v,w))', 'D(r,R(a,b,w,v))'),
        ('mixture_minor_cone', minor_cone, 'right:lt(norm(Vv),mul(g,J))', 'right:lt(norm(Vv),mul(g,H))'),
        ('mixture_contrast', contrast, 'hi:le(sq(b),h)', 'hi:le(sq(a),h)'),
        ('mixture_budget', budget, 'strictBound:lt(e,mul(g,m))', 'strictBound:le(e,mul(g,m))'),
        ('mixture_determinant', determinant, 't(diff(mul(a,d),mul(b,c)),sub(D(p,v),D(q,w)))',
         't(diff(mul(b,c),mul(a,d)),sub(D(p,v),D(q,w)))'),
        ('mixture_quarter', quarter, 'le(mul(x,y),q)\nproof', 'le(mul(x,x),q)\nproof'),
        ('mixture_interval', interval, 'le(n(err),mul(q,B))', 'le(n(err),mul(mul(q,q),B))'),
        ('mixture_rectangle', rectangle, 'h11:lt(e11,mul(g,l11))', 'h11:le(e11,mul(g,l11))')]
    types = {name: fun for name, fun, _, _ in controls}
    specs = [('TripleMixture.vr', 'pi-id', name, None, old, new) for name, _, old, new in controls]
    return types, specs
