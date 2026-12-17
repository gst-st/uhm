"""Independent types, finite obligations and graph search for command retention."""

from itertools import product


def install(app, arity, pi, arrow, quantify, telescope, substitution, universe):
    def eq(a, b):
        return 'id', 'B', a, b

    def op(name):
        return lambda *args: app(name, *args)

    miss, hit, live, read, h0, h1, test = map(op, ('miss', 'hit', 'live', 'read', 'h0', 'h1', 'test'))
    pred = arrow('X', universe)
    relation = arity('X', 'X', universe)
    system = [('X', universe), ('miss', relation), ('hit', relation), ('s', 'X')]

    def step(*args):
        return quantify([('i', 'X'), ('j', 'X')], arity(*args))

    def lift(edge, source, target):
        return step(edge('i', 'j'), app(source, 'i'), app(target, 'j'))

    # The two-predicate eliminator for paths containing the event.
    # Expose the very same rules as the conclusion of the suffix lemma.
    rules = [('p', pred), ('q', pred), ('base', app('p', 's')),
             ('quiet', lift(miss, 'p', 'p')), ('first', lift(hit, 'p', 'q')),
             ('keep', lift(miss, 'q', 'q')), ('repeat', lift(hit, 'q', 'q'))]
    after = quantify(rules, app('q', 'x'))
    before = pi('p', pred, arity(app('p', 's'), lift(miss, 'p', 'p'), app('p', 'x')))
    suffix = pi('m', pred, arity(app('m', 'x'), lift(miss, 'm', 'm'), lift(hit, 'm', 'm'),
                                 app('m', 'y')))

    reachable = [('live', pred), ('base', live('s')), ('quiet', lift(miss, 'live', 'live'))]

    def reader(bit):
        keep = step(miss('i', 'j'), live('i'), eq(read('i'), bit), eq(read('j'), bit))
        return [('B', universe), (bit, 'B'), ('read', arrow('X', 'B'))], ('keep', keep)

    def expected_before():
        data, keep = reader('zero')
        quiet = [('X', universe), ('miss', relation), ('s', 'X')]
        return telescope(quiet + reachable + data + [
            ('start', eq(read('s'), 'zero')), keep, ('x', 'X'), ('before', before)
        ], eq(read('x'), 'zero'))

    def expected_after():
        data, keep = reader('one')
        return telescope(system + reachable + [('fired', lift(hit, 'live', 'live'))] + data + [
            keep, ('mark', step(hit('i', 'j'), live('i'), eq(read('j'), 'one'))),
            ('x', 'X'), ('after', after)
        ], eq(read('x'), 'one'))

    def expected_extend():
        return telescope(system + [('x', 'X'), ('after', after), ('y', 'X'), ('tail', suffix)] + rules,
                         app('q', 'y'))

    # Quantification over predicates puts the history folds in Type(1).
    cls = arrow('X', {'Universe': {'Concrete': 1}})
    classes = [('X', universe), ('h0', cls), ('h1', cls), ('B', universe), ('zero', 'B'), ('one', 'B')]
    off = pi('i', 'X', arrow(h0('i'), eq(read('i'), 'zero')))
    on = pi('i', 'X', arrow(h1('i'), eq(read('i'), 'one')))

    def expected_merge():
        subst = quantify([('a', 'B'), ('b', 'B'), ('p', arrow('B', universe))],
                         arity(eq('a', 'b'), app('p', 'a'), app('p', 'b')))
        apart = pi('F', universe, arrow(eq('zero', 'one'), 'F'))
        return telescope(classes + [
            ('subst', subst), ('apart', apart), ('read', arrow('X', 'B')), ('off', off), ('on', on),
            ('x', 'X'), ('before', h0('x')), ('after', h1('x')), ('R', universe)
        ], 'R')

    def expected_classifier():
        binders = [('i', 'X'), ('F', universe)]
        disjoint = quantify(binders, arity(h0('i'), h1('i'), 'F'))
        absent = pi('R', universe, arrow(h1('i'), 'R'))
        cases = quantify(binders, arity(arity(h1('i'), eq(test('i'), 'one'), 'F'),
                                         arity(absent, eq(test('i'), 'zero'), 'F'), 'F'))
        use = pi('read', arrow('X', 'B'), arity(off, on, 'out'))
        return telescope(classes + [
            ('disjoint', disjoint), ('test', arrow('X', 'B')), ('cases', cases),
            ('out', universe), ('use', use)
        ], 'out')

    hom, comp = op('H'), op('c')

    def objs(names):
        return [(name, 'X') for name in names]

    def parallel(i, j, u, v):
        return 'id', hom(i, j), u, v

    composition = quantify(objs('ijk'), arity(hom('i', 'j'), hom('j', 'k'), hom('i', 'k')))
    arrows = [('X', universe), ('H', relation), ('c', composition)]

    def expected_epi():
        # A step is indexed by its co-arrow. The two records always
        # have the same target, and follow precisely the same co-arrow.
        leg = objs('ij') + [('p', hom('j', 'i'))]
        pair = [(u, hom('i', 'a')) for u in 'uv']
        allowed = app('step', 'i', 'j', 'p')
        pushed = [comp('j', 'i', 'a', 'p', u) for u in 'uv']
        epi = quantify(leg + objs('a') + pair, arity(
            allowed, parallel('j', 'a', *pushed), parallel('i', 'a', 'u', 'v')))
        apart = pi('F', universe, arrow(parallel('x', 'a', 'f', 'g'), 'F'))
        family = pi('i', 'X', arity(hom('i', 'a'), hom('i', 'a'), universe))
        advance = quantify(leg + pair, arity(
            allowed, app('m', 'i', 'u', 'v'), app('m', 'j', *pushed)))
        chain = pi('m', family, arity(app('m', 'x', 'f', 'g'), advance, app('m', 'y', 'b', 'd')))
        return telescope(arrows + [
            ('step', quantify(objs('ij'), arrow(hom('j', 'i'), universe))), ('epi', epi),
            ('a', 'X'), ('x', 'X'), ('f', hom('x', 'a')), ('g', hom('x', 'a')), ('apart', apart),
            ('y', 'X'), ('b', hom('y', 'a')), ('d', hom('y', 'a')), ('chain', chain),
            ('R', universe), ('merged', parallel('y', 'a', 'b', 'd'))
        ], 'R')

    def expected_fresh():
        def push(f):
            return comp('x', 'y', 'y', 'p', f)

        def back(f):
            return comp('x', 'y', 'x', 'p', f)

        def forth(f):
            return comp('y', 'x', 'y', f, 'p')

        def post(f):
            return comp('x', 'x', 'y', f, 'p')

        xx, xy, yy = hom('x', 'x'), hom('x', 'y'), hom('y', 'y')
        epi = quantify([('u', yy), ('v', yy)], arrow(
            parallel('x', 'y', push('u'), push('v')), parallel('y', 'y', 'u', 'v')))
        proper = quantify([('r', hom('y', 'x')), ('F', universe)], arity(
            parallel('x', 'x', back('r'), 'idx'), parallel('y', 'y', forth('r'), 'idy'), 'F'))
        subst = quantify([('u', xx), ('v', xx), ('m', arrow(xx, universe))], arity(
            parallel('x', 'x', 'u', 'v'), app('m', 'u'), app('m', 'v')))
        return telescope(arrows + objs('xy') + [
            ('p', xy), ('idx', xx), ('idy', yy), ('epi', epi), ('proper', proper), ('subst', subst),
            ('left', substitution(xy, post('idx'), 'p')), ('right', substitution(xy, 'p', push('idy'))),
            ('f', hom('y', 'x')), ('assoc', parallel('x', 'y', push(forth('f')), post(back('f')))),
            ('R', universe), ('old', parallel('x', 'x', back('f'), 'idx'))
        ], 'R')

    def expected_slide():
        a, d, rel = map(op, ('a', 'd', 'rel'))
        trans = quantify(objs('ijk'), arity(rel('i', 'j'), rel('j', 'k'), rel('i', 'k')))
        mono = quantify(objs('ij'), arrow(rel('i', 'j'), rel(d('i'), d('j'))))
        square = pi('i', 'X', arrow(('id', 'X', 'i', 'i'), rel(d(a('i')), a(d('i')))))
        tick = quantify(objs('ij'), arrow(app('m', 'i', 'j'), app('m', d('i'), d('j'))))
        trial = pi('m', relation, arity(app('m', a('x'), 'x'), tick, app('m', 'u', 'v')))
        return telescope([
            ('X', universe), ('a', arrow('X', 'X')), ('d', arrow('X', 'X')), ('rel', relation),
            ('trans', trans), ('mono', mono), ('square', square), ('x', 'X'),
            ('base', rel(a('x'), a('x'))), ('u', 'X'), ('v', 'X'), ('trial', trial)
        ], rel('u', a('v')))

    types = {
        'retention_before': expected_before,
        'retention_after': expected_after,
        'retention_extend': expected_extend,
        'retention_merge': expected_merge,
        'retention_classifier': expected_classifier,
        'retention_epi': expected_epi,
        'retention_fresh': expected_fresh,
        'retention_slide': expected_slide,
    }
    logic, finite = 'InquiryRetention.vr', 'InquiryRetentionControls.vr'
    transfer = 'InquiryRetentionTransfer.vr'
    specs = [
        (logic, 'pi-id', 'retention_before', None,
         'start:Path<B>(read(s),zero)', 'start:Path<B>(read(s),read(s))'),
        (logic, 'pi-id', 'retention_after', None,
         'mark:fn<i:meta X,j:meta X>(hit(i,j),live(i))->Path<B>(read(j),one)',
         'mark:fn<i:meta X,j:meta X>(hit(i,j),live(i))->Path<B>(read(i),one)'),
        (logic, 'pi-id', 'retention_extend', None,
         'tail:fn<m:meta fn(X)->Type>(m(x)', 'tail:fn<m:meta fn(X)->Type>(m(s)'),
        (logic, 'pi-id', 'retention_merge', None, 'Path<B>(zero,one)', 'Path<B>(zero,zero)'),
        (logic, 'pi-id', 'retention_classifier', None, '(h0(i),h1(i))->F', '(h1(i),h1(i))->F'),
        (finite, 'finite', 'retention_graph', 256, 'p || (q && (c || w))', 'p || (q && c)'),
        (transfer, 'pi-id', 'retention_epi', None,
         'm(j,c(j,i,a,p,u),c(j,i,a,p,v))', 'm(j,c(j,i,a,p,u),c(j,i,a,p,u))'),
        (transfer, 'pi-id', 'retention_fresh', None,
         'Path<H(y,y)>(u,v)', 'Path<H(y,y)>(u,u)'),
        (transfer, 'pi-id', 'retention_slide', None,
         'rel(d(a(i)),a(d(i)))', 'rel(a(d(i)),d(a(i)))'),
    ]
    return types, specs


def history_classes(rows):
    """Traverse the product graph from (0, false) with no path-length cutoff."""
    classes = [{0}, set()]
    todo = [(0, False)]
    while todo:
        i, prior = todo.pop()
        for hit, j in rows[i]:
            seen = prior or hit
            if j not in classes[seen]:
                classes[seen].add(j)
                todo.append((j, seen))
    return classes


def local_readers(rows):
    """Search all total bit assignments using only ordinary reachability and edge laws."""
    live = {0}
    for _ in range(len(rows) - 1):
        live |= {j for i in live for _, j in rows[i]}
    edges = [(i, hit, j) for i in live for hit, j in rows[i]]
    return {bits for bits in product((False, True), repeat=len(rows))
            if not bits[0] and all(bits[j] == (bits[i] or hit) for i, hit, j in edges)}


def check_controls(source, compact, expect):
    """Bind the native two-state formula, then independently enumerate through three states."""
    signature = ','.join(f'{arg}:Bool' for arg in 'abcduvwt')
    body = """
        let p=u || (b && w); let q=v || (b && t);
        let seen0=p || (q && (c || w)); let seen1=q || (p && (b || v));
        let merge=seen0 || (b && seen1);
        let low=!u && !v && (!(b || v) || (!w && !t));
        let high=!u && !b && (!(b || v) || (!c && !w));
        let canonical=!seen0 && ((!seen1 && low) || (seen1 && high));
        ((low || high)==!merge) && (canonical==!merge) && ((low && high)==!(u || b || v))
    """
    expected = f'fn retention_graph({signature})->Bool ensures result {{ {body} }}'
    expect(compact(source) == compact(expected), 'wrong retention controls')

    # The distinguished start can always be renamed 0. Include loops,
    # empty rows, unreachable components and two labels on the same pair.
    audits = []
    for n in range(1, 4):
        states = range(n)
        edges = list(product((False, True), states, states))
        total = readable = nontrivial = 0
        for flags in product((False, True), repeat=len(edges)):
            rows = [[] for _ in states]
            for present, (hit, i, j) in zip(flags, edges):
                if present:
                    rows[i].append((hit, j))
            h0, h1 = history_classes(rows)
            readers = local_readers(rows)
            separate = h0.isdisjoint(h1)
            canonical = tuple(i in h1 for i in states)
            count = 2 ** (n - len(h0 | h1)) if separate else 0
            if len(readers) != count or (canonical in readers) != separate:
                raise ValueError(f'retention mismatch on {rows}: {h0}, {h1}, {readers}')
            if n == 2:
                a, b, c, d, u, v, w, t = flags
                p, q = u or (b and w), v or (b and t)
                expect((1 in h0) == b and (0 in h1) == (p or (q and (c or w)))
                       and (1 in h1) == (q or (p and (b or v))), 'two-state reachability')
                low = not u and not v and (not (b or v) or not (w or t))
                high = not u and not b and (not (b or v) or not (c or w))
                expect(((False, False) in readers) == low and ((False, True) in readers) == high,
                       'two-state label search')
            total += 1
            readable += separate
            nontrivial += separate and bool(h1)
        audits.append(dict(states=n, graphs=total, readable=readable, readable_with_hit=nontrivial))
    return dict(start=0, results=audits)
