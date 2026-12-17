"""Independent propositions and finite models for silent waiting."""

from itertools import product


def install(app, arity, pi, arrow, quantify, telescope, substitution, universe):
    def op(name):
        return lambda *args: app(name, *args)

    def eq(carrier, a, b):
        return 'id', carrier, a, b

    def over(names, carrier, result):
        return quantify([(name, carrier) for name in names], result)

    def transport(carrier, i, j):
        return over((i, j), carrier, pi('p', arrow(carrier, universe), arity(
            eq(carrier, i, j), app('p', i), app('p', j))))

    edge, read, rank, lt, trap, p, q = map(op, ('edge', 'read', 'rank', 'lt', 'trap', 'p', 'q'))
    h, s, m, stock, pay, fill, add, le = map(op, ('h', 's', 'm', 'stock', 'pay', 'fill', 'add', 'le'))
    large = {'Universe': {'Concrete': 1}}
    predicate = arrow('X', large)
    system = [('X', universe), ('Y', universe), ('edge', arity('X', 'X', universe)),
              ('read', arrow('X', 'Y'))]

    def wait(i, j):
        return edge(i, j), eq('Y', read(i), read(j))

    # Induct over every silent successor. The trap condition instead
    # asks for a single successor in the subset at each occupied state.
    silent = wait('i', 'j')
    step = pi('i', 'X', arrow(pi('j', 'X', arity(*silent, p('j'))), p('i')))
    inside = quantify([('i', 'X'), ('F', universe)], arity(
        trap('i'), pi('j', 'X', arity(*silent, trap('j'), 'F')), 'F'))

    def accessible(x):
        return pi('p', predicate, arrow(step, p(x)))

    def expected_rank():
        drop = over('ij', 'X', arity(*silent, lt(rank('j'), rank('i'))))
        descend = pi('a', 'L', arrow(pi('b', 'L', arrow(lt('b', 'a'), q('b'))), q('a')))
        induction = pi('q', arrow('L', large), arrow(descend, q(rank('x'))))
        return telescope(system + [
            ('L', universe), ('lt', arity('L', 'L', universe)), ('rank', arrow('X', 'L')),
            ('subst', transport('L', 'a', 'b')), ('drop', drop), ('x', 'X'),
            ('ind', induction), ('p', predicate), ('step', step)
        ], p('x'))

    def expected_exclude():
        return telescope(system + [
            ('x', 'X'), ('acc', accessible('x')), ('trap', predicate), ('start', trap('x')),
            ('inside', inside), ('R', universe)
        ], 'R')

    history = system + [('subst', transport('X', 'i', 'j')), ('N', universe), ('z', 'N'),
                        ('s', arrow('N', 'N')), ('h', arrow('N', 'X'))]
    actual, quiet = wait(h('t'), h(s('t')))

    def record(*premises):
        return quantify([('t', 'N'), ('F', universe)], arrow(arity(*premises, 'F'), 'F'))

    def expected_history():
        use = pi('trap', predicate, arity(trap(h('z')), inside, 'R'))
        return telescope(history + [
            ('record', record(actual, quiet)), ('R', universe), ('use', use)
        ], 'R')

    def expected_first():
        def neg(prop):
            return pi('F', universe, arrow(prop, 'F'))

        same = eq('Y', 'a', 'b')
        decide = quantify([('a', 'Y'), ('b', 'Y'), ('R', universe)], arity(
            arrow(same, 'R'), arrow(neg(same), 'R'), 'R'))
        now = pi('t', 'N', arrow(neg(quiet), m('t')))
        later = pi('t', 'N', arity(quiet, m(s('t')), m('t')))
        return telescope(history + [
            ('record', record(actual)), ('acc', accessible(h('z'))), ('decide', decide),
            ('m', arrow('N', universe)), ('now', now), ('later', later)
        ], m('z'))

    def expected_balance():
        def law(prop):
            return over('abc', 'N', prop)

        unit = pi('a', 'N', substitution('N', 'a', add('a', 'z')))
        assoc = law(substitution('N', add(add('a', 'b'), 'c'), add('a', add('b', 'c'))))
        left = law(arrow(le('b', 'c'), le(add('a', 'b'), add('a', 'c'))))
        right = law(arrow(le('a', 'b'), le(add('a', 'c'), add('b', 'c'))))
        trans = law(arity(le('a', 'b'), le('b', 'c'), le('a', 'c')))
        charge, refill = pay('i', 'j'), fill('i', 'j')
        balance = le(add(charge, stock('j')), add(stock('i'), refill))
        local = over('ij', 'X', arity(*silent, balance))
        prepend = quantify([('i', 'X'), ('j', 'X'), ('t', 'N'), ('c', 'N')], arity(
            *silent, m('j', 't', 'c'), m('i', add(charge, 't'), add(refill, 'c'))))
        run = pi('m', arity('X', 'N', 'N', universe), arity(
            m('y', 'z', 'z'), prepend, m('x', 'bill', 'credit')))
        return telescope(system + [
            ('N', universe), ('z', 'N'), ('add', arity('N', 'N', 'N')), ('le', arity('N', 'N', universe)),
            ('unit', unit), ('assoc', assoc), ('left', left), ('right', right), ('trans', trans),
            ('stock', arrow('X', 'N')), ('pay', arity('X', 'X', 'N')), ('fill', arity('X', 'X', 'N')),
            ('local', local), ('x', 'X'), ('y', 'X'), ('nonneg', le('z', stock('y'))),
            ('bill', 'N'), ('credit', 'N'), ('run', run)
        ], le('bill', add(stock('x'), 'credit')))

    types = {
        'waiting_rank': expected_rank,
        'waiting_exclude': expected_exclude,
        'waiting_history': expected_history,
        'waiting_first': expected_first,
        'waiting_balance': expected_balance,
    }
    logic, finite = 'InquiryWaiting.vr', 'InquiryWaitingControls.vr'
    specs = [
        (logic, 'pi-id', 'waiting_rank', None, 'lt(rank(j),rank(i))', 'lt(rank(i),rank(j))'),
        (logic, 'pi-id', 'waiting_exclude', None,
         'trap(j))->F)->F,\n    R:Type', 'trap(i))->F)->F,\n    R:Type'),
        (logic, 'pi-id', 'waiting_history', None,
         'edge(h(t),h(s(t))),Path<Y>(read(h(t)),read(h(s(t)))))->F',
         'edge(h(t),h(s(t))),Path<Y>(read(h(t)),read(h(t))))->F'),
        (logic, 'pi-id', 'waiting_first', None,
         'read(h(s(t)))),m(s(t)))->m(t)', 'read(h(s(t)))),m(t))->m(t)'),
        (logic, 'pi-id', 'waiting_balance', None,
         'm(i,add(pay(i,j),t),add(fill(i,j),c))', 'm(i,add(pay(i,j),t),c)'),
        (finite, 'finite', 'waiting_graph', 64, 'd || !(c || d || v)', 'd'),
        (finite, 'finite', 'waiting_fuel', 32, '!y || (x && a)', '!y || (x || a)'),
    ]
    return types, specs


def check_controls(source, compact, expect):
    """Bind both finite contracts and independently check the graph and stock formulas."""
    contracts = []

    def declare(name, args, body):
        signature = ','.join(f'{arg}:Bool' for arg in args)
        check = 'ensures result' if name.startswith('waiting_') else ''
        contracts.append(f'fn {name}({signature})->Bool {check} {{ {body} }}')

    loops = [f'let {label}={loop} || !({a} || {b} || {out});'
             for label, loop, (a, b, out) in [('l', 'a', 'abu'), ('r', 'd', 'cdv')]]
    declare('waiting_graph', 'abucdv', ''.join(loops) +
            'let trap=l || ((l || b) && (c || r)); let two=(l && (l || b)) || (b && (c || r)); '
            'let forced=!a && (u || b) && (!b || (!c && !d && v)); let possible=u || (b && v); '
            '(trap==two) && (forced==!trap) && (!forced || possible)')
    declare('paid', 'xya', '(x || a) && (!y || (x && a))')
    via = ' || '.join(f'(paid(x,{y},a) && paid({y},z,b))' for y in ('false', 'true'))
    declare('waiting_fuel', 'xyzab', 'let path=paid(x,y,a) && paid(y,z,b); let via=' + via + '; '
            'let covers=((x && a) || (x && b) || (a && b)) && (!z || (x && a && b)); '
            'let cycle=paid(x,y,a) && paid(y,x,b); '
            '(!path || covers) && (via==covers) && (cycle==((x==y) && a && b))')
    expect(compact(source) == compact(''.join(contracts)), 'wrong waiting controls')

    # Compute the largest subset with a silent successor by pruning.
    # Compute possible exit separately by backward reachability from 2.
    for flags in product((False, True), repeat=6):
        a, b, u, c, d, v = flags
        rows = [{j for j in range(3) if flags[3*i + j]} or {i} for i in range(2)]
        trap, reach = {0, 1}, {2}
        for _ in rows:
            trap = {i for i in trap if rows[i] & trap}
            reach |= {i for i, row in enumerate(rows) if row & reach}
        forced = not a and (u or b) and (not b or (not c and not d and v))
        expect((0 not in trap) == forced, 'forced exit mismatch')
        expect((0 in reach) == (u or (b and v)), 'possible exit mismatch')

    for x, y, z, a, b in product(range(2), repeat=5):
        ends = {v for t, v in product(range(2), repeat=2) if 1+t <= x+a and 1+v <= t+b}
        expect((z in ends) == (2+z <= x+a+b), 'two-payment mismatch')
        cycle = 1+y <= x+a and 1+x <= y+b
        expect(cycle == (x == y and a == b == 1), 'refill cycle mismatch')
