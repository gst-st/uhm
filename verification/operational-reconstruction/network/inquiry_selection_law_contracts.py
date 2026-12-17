"""Independent types and exhaustive controls for transporting selected outcomes."""

from itertools import permutations, product
from math import prod


def install(app, arity, pi, arrow, quantify, telescope, substitution, universe):
    def op(name):
        return lambda *args: app(name, *args)

    def eq(i, j, carrier='X'):
        return 'id', carrier, i, j

    def states(names):
        return [(name, 'X') for name in names]

    def subst(carrier):
        return quantify([('i', carrier), ('j', carrier), ('p', arrow(carrier, universe))],
                        arity(eq('i', 'j', carrier), app('p', 'i'), app('p', 'j')))

    a, m, t, allowed, s, d = map(op, ('a', 'm', 't', 'R', 's', 'd'))
    endo = arrow('X', 'X')
    action = [('m', arity('X', 'X', 'X')), ('a', endo)]
    ax, ay = a('x'), a('y')
    first, second = m('x', 'y'), m(ax, ay)
    law = eq(a(first), second)
    trace = eq(t('y', first), t(ay, second), 'B')
    experiment = [('X', universe), ('B', universe)] + action + [
        ('t', arity('X', 'X', 'B')), ('R', arity('X', 'X', 'X', universe)),
        ('x', 'X'), ('y', 'X'), ('first', allowed('x', 'y', first))]
    valid = allowed('x', 'y', 'z')
    stable = pi('z', 'X', arrow(valid, eq(t('y', 'z'), t(ay, a('z')), 'B')))

    def expected_recover():
        carry = pi('z', 'X', arrow(valid, allowed(ax, ay, a('z'))))
        separate = quantify(states('uv'), arity(
            allowed(ax, ay, 'u'), allowed(ax, ay, 'v'),
            eq(t(ay, 'u'), t(ay, 'v'), 'B'), eq('u', 'v')))
        return telescope(experiment + [
            ('second', allowed(ax, ay, second)), ('carry', carry), ('separate', separate),
            ('stable', stable), ('subst', subst('B')), ('trace', trace)
        ], law)

    def expected_trace():
        return telescope(experiment + [
            ('stable', stable), ('subst', subst('X')), ('moved', law)
        ], trace)

    def expected_refusal():
        def choices(target, result):
            return pi('F', universe, arity(arrow(eq(target, result), 'F'),
                                           arrow(eq(s(target), result), 'F'), 'F'))

        quiet, again = eq('y', first), eq(ay, second)
        return telescope([('X', universe)] + action + [
            ('s', endo), ('subst', subst('X')), ('x', 'X'), ('y', 'X'),
            ('advance', eq(a(s('y')), s(ay))),
            ('first', choices('y', first)), ('second', choices(ay, second)),
            ('keep', arrow(quiet, again)), ('reflect', arrow(again, quiet))
        ], law)

    def expected_production():
        call, desc, res = map(op, ('prod', 'desc', 'res'))
        args = [('i', 'X'), ('p', 'P'), ('r', 'R')]
        carry = quantify(args + states('j'), arrow(call('i', 'p', 'r', 'j'),
                         call(a('i'), app('b', 'p'), app('c', 'r'), a('j'))))
        unique = quantify(args + states('uv'), arity(
            call('i', 'p', 'r', 'u'), call('i', 'p', 'r', 'v'), eq('u', 'v')))
        return telescope([
            ('X', universe), ('P', universe), ('R', universe),
            ('prod', arity('X', 'P', 'R', 'X', universe)),
            ('desc', arrow('X', 'P')), ('res', arrow('X', 'R')), ('d', endo),
            ('a', endo), ('b', arrow('P', 'P')), ('c', arrow('R', 'R')),
            ('carry', carry), ('unique', unique), ('x', 'X'),
            ('name', substitution('P', app('b', desc('x')), desc(ax))),
            ('fuel', substitution('R', app('c', res('x')), res(ax))),
            ('first', call('x', desc('x'), res('x'), d('x'))),
            ('second', call(ax, desc(ax), res(ax), d(ax)))
        ], eq(a(d('x')), d(ax)))

    def expected_fixed():
        g = op('g')
        return telescope([
            ('X', universe), ('d', endo), ('g', endo), ('subst', subst('X')), ('x', 'X'),
            ('law', eq(g(d('x')), d(g('x')))), ('fixed', eq(g('x'), 'x'))
        ], eq(g(d('x')), d('x')))

    def expected_paths():
        u, v, w = map(op, 'uvw')
        fixed = arrow(eq(w(u('x')), 'x'), eq(w(u('y')), 'y'))
        return telescope([
            ('X', universe), ('u', endo), ('v', endo), ('w', endo),
            ('left', pi('i', 'X', substitution('X', w(v('i')), 'i'))),
            ('right', pi('i', 'X', substitution('X', v(w('i')), 'i'))),
            ('subst', subst('X')), ('x', 'X'), ('y', 'X'), ('meet', eq(v('x'), u('x'))),
            ('fixed', fixed)
        ], eq(u('y'), v('y')))

    types = {
        'selection_recover': expected_recover,
        'selection_trace': expected_trace,
        'selection_refusal': expected_refusal,
        'selection_production': expected_production,
        'selection_fixed': expected_fixed,
        'selection_paths': expected_paths,
    }
    logic, finite = 'InquirySelectionLaw.vr', 'InquirySelectionLawControls.vr'
    specs = [
        (logic, 'pi-id', 'selection_recover', None,
         't(a(y),u),t(a(y),v)', 't(a(y),u),t(y,v)'),
        (logic, 'pi-id', 'selection_trace', None,
         'moved:Path<X>(a(m(x,y)),m(a(x),a(y)))', 'moved:Path<X>(a(m(x,y)),m(a(x),y))'),
        (logic, 'pi-id', 'selection_refusal', None, 'a(s(y)),s(a(y))', 'a(s(y)),a(y)'),
        (logic, 'pi-id', 'selection_production', None, 'q(c(res(x))))->q(res(a(x)))',
         'q(c(res(x))))->q(res(x))'),
        (logic, 'pi-id', 'selection_fixed', None, 'fixed:Path<X>(g(x),x)', 'fixed:Path<X>(g(x),g(x))'),
        (logic, 'pi-id', 'selection_paths', None, 'meet:Path<X>(v(x),u(x))', 'meet:Path<X>(v(x),v(x))'),
        (finite, 'finite', 'selection_fibre', 162, 'r && !same(y,u)', '!r && !same(y,u)'),
        (finite, 'finite', 'selection_routes', 324, '(r==s) || same(x,y)', '(r==s) && same(x,y)'),
        (finite, 'finite', 'selection_panel', 16, '!d && !q && b }', '!d && b }'),
        (finite, 'finite', 'selection_parity', 32, 'let b = z==q', 'let b = z!=q'),
    ]
    return types, specs


def check_tables(expect):
    """Check actual tables, including pairs of calls that share a cell."""
    sites = range(3)
    cells = list(product(sites, repeat=2))
    succ = (1, 2, 0)
    counts = dict(tables=0, pairs=0, refusal_invariant=0, equivariant=0,
                  in_scope=0, in_scope_equivariant=0, failures_without_support=0,
                  failures_without_successor_transport=0)
    for table in product(sites, repeat=len(cells)):
        m = dict(zip(cells, table))
        counts['tables'] += 1
        support = all(m[x, y] in (y, succ[y]) for x, y in cells)
        for a in permutations(sites):
            carry = all(a[succ[y]] == succ[a[y]] for y in sites)
            trace = all((m[x, y] == y) == (m[a[x], a[y]] == a[y]) for x, y in cells)
            law = all(a[m[x, y]] == m[a[x], a[y]] for x, y in cells)
            counts['pairs'] += 1
            counts['refusal_invariant'] += trace
            counts['equivariant'] += law
            expect(not law or trace, 'transport changed a refusal')
            if support and carry:
                expect(trace == law, 'refusal failed to recover a two-choice action')
                counts['in_scope'] += 1
                counts['in_scope_equivariant'] += law
            elif trace and not law:
                counts['failures_without_support'] += carry
                counts['failures_without_successor_transport'] += support
    expect(counts['failures_without_support'] and counts['failures_without_successor_transport'],
           'missing one-premise counterexample')
    return counts


def check_stabilizers(expect):
    """Compare the product over orbits with direct search for all compatible maps."""
    sites = range(3)
    perms = list(permutations(sites))
    maps = list(product(sites, repeat=3))
    cells = list(product(sites, repeat=2))
    rows = []
    # A finite nonempty set of permutations closed under composition is a group.
    for mask in product((False, True), repeat=len(perms)):
        group = [g for g, bit in zip(perms, mask) if bit]
        if not group or any(tuple(g[h[i]] for i in sites) not in group for g in group for h in group):
            continue
        reps = [i for i in sites if i == min(g[i] for g in group)]
        total = possible = choices = 0
        for flags in product((False, True), repeat=len(cells)):
            allowed = {ij for ij, bit in zip(cells, flags) if bit}
            if any((g[i], g[j]) not in allowed for g in group for i, j in allowed):
                continue
            count = sum(all((i, d[i]) in allowed for i in sites) and
                        all(g[d[i]] == d[g[i]] for i in sites for g in group) for d in maps)
            predicted = prod(sum((i, j) in allowed and all(g[j] == j for g in group if g[i] == i)
                                 for j in sites) for i in reps)
            expect(count == predicted, 'stabilizer selection count mismatch')
            total += 1
            possible += count != 0
            choices += count
        rows.append(dict(group=[''.join(map(str, g)) for g in group], invariant_relations=total,
                         selectable=possible, selections=choices))
    expect(len(rows) == 6, 'incomplete subgroup search')
    return rows


def check_controls(source, compact, expect):
    """Pin the native controls before the separate Python searches."""
    expected = """
        type Site is A | B | C;
        fn succ(i:Site)->Site { match i { Site.A=>Site.B,Site.B=>Site.C,Site.C=>Site.A } }
        fn flip(i:Site)->Site { match i { Site.A=>Site.A,Site.B=>Site.C,Site.C=>Site.B } }
        fn route(k:Site,r:Bool,i:Site)->Site {
            let j=if r { flip(i) } else { i };
            match k { Site.A=>j,Site.B=>succ(j),Site.C=>succ(succ(j)) }
        }
        fn same(i:Site,j:Site)->Bool {
            match i {
                Site.A=>match j { Site.A=>true,_=>false },
                Site.B=>match j { Site.B=>true,_=>false },
                Site.C=>match j { Site.C=>true,_=>false }
            }
        }
        fn selection_fibre(k:Site,r:Bool,y:Site,u:Site,v:Site)->Bool ensures result {
            let z=route(k,r,y);
            let valid=(same(y,u) || same(succ(y),u)) && (same(z,v) || same(succ(z),v));
            let trace=same(y,u)==same(z,v);
            let law=same(route(k,r,u),v);
            let carry=same(route(k,r,succ(y)),succ(z));
            (carry==!r) && (!law || trace) &&
                (!valid || ((trace && !law)==(r && !same(y,u) && !same(z,v))))
        }
        fn selection_routes(k:Site,r:Bool,l:Site,s:Bool,x:Site,y:Site)->Bool ensures result {
            let meet=same(route(k,r,x),route(l,s,x));
            let agree=same(route(k,r,y),route(l,s,y));
            !meet || (agree==((r==s) || same(x,y)))
        }
        fn shown(q:Bool,a:Bool,b:Bool)->Bool { if q { b } else { a } }
        fn left_after(d:Bool,q:Bool,a:Bool,b:Bool)->Bool { false }
        fn right_after(d:Bool,q:Bool,a:Bool,b:Bool)->Bool { !d && !q && b }
        fn selection_panel(a:Bool,b:Bool,d:Bool,q:Bool)->Bool ensures result {
            let first=shown(q,a,b);
            let fresh=shown(!q,a,b);
            let l=left_after(d,q,a,b);
            let r=right_after(d,q,a,b);
            let next=shown(!q,l,r);
            let lost=if q { a } else { d && b };
            ((first!=fresh)==(a!=b)) && ((next!=fresh)==lost) &&
                ((first!=next)==((a!=b)!=lost)) && !l && (r==(!d && !q && b))
        }
        fn selection_parity(stop:Bool,q:Bool,lo:Bool,hi:Bool,z:Bool)->Bool ensures result {
            let a=z!=q;
            let b=z==q;
            let even=shown(q,z,z);
            let other=shown(q,a,b);
            let merged=(even==other) &&
                (left_after(true,q,z,z)==left_after(true,q,a,b)) &&
                (right_after(true,q,z,z)==right_after(true,q,a,b));
            let out0=if stop || !even { lo } else { hi };
            let out1=if stop || !other { lo } else { hi };
            merged && (a!=b) && (out0 || (out1!=(a!=b)))
        }
    """
    expect(compact(source) == compact(expected), 'wrong selection law controls')
    return dict(states=3, action=check_tables(expect), stabilizers=check_stabilizers(expect),
                panel=check_panel(expect))


def check_panel(expect):
    """Decide every Boolean goal by a least fixed point on labelled preparations."""
    bits = (False, True)
    starts = [(a, b, None) for a, b in product(bits, repeat=2)]
    parity = tuple(a != b for a, b, _ in starts)
    counts = []
    for destructive in bits:
        def step(state, query):
            a, b, _ = state
            if query:
                return False, False, b
            return False, False if destructive else b, a

        def possible(goal):
            # A node contains current states and required answers. Each node
            # has a common display, so the next query must be shared.
            root = frozenset(zip(starts, goal))
            todo, edges = [root], {}
            while todo:
                node = todo.pop()
                if node in edges:
                    continue
                edges[node] = []
                for q in bits:
                    groups = {}
                    for state, wanted in node:
                        child = step(state, q)
                        groups.setdefault(child[2], set()).add((child, wanted))
                    children = set(map(frozenset, groups.values()))
                    edges[node].append(children)
                    todo.extend(children)
            solved = {n for n in edges if len({value for _, value in n}) == 1}
            while True:
                more = {n for n in edges if any(cs <= solved for cs in edges[n])} - solved
                if not more:
                    return root in solved
                solved.update(more)

        goals = {g for g in product(bits, repeat=4) if possible(g)}
        expect((parity in goals) == (not destructive), 'incorrect one-copy parity decision')
        expect(len(goals) == (6 if destructive else 16), 'incorrect adaptive panel capacity')
        counts.append(dict(destructive=destructive, realizable=len(goals), parity=parity in goals))
    return counts
