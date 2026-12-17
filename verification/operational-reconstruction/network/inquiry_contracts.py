"""Independent propositions, finite control tables and mutations for continuing inquiry."""


def install(app, arity, pi, arrow, quantify, telescope, substitution, universe):
    def op(name):
        return lambda *args: app(name, *args)

    def kinds(names):
        return [(name, universe) for name in names]

    def over(names, carrier, result):
        return quantify([(name, carrier) for name in names], result)

    def exists(name, carrier, *conditions):
        return pi('F', universe, arrow(pi(name, carrier, arity(*conditions, 'F')), 'F'))

    def either(left, right):
        return pi('F', universe, arity(arrow(left, 'F'), arrow(right, 'F'), 'F'))

    safe, legal, reply, nxt, mark = map(op, ('safe', 'legal', 'reply', 'next', 'mark'))
    inv, pick, bad, lt, le, m = map(op, ('inv', 'pick', 'bad', 'lt', 'le', 'm'))
    pred = arrow('X', universe)
    relation = arity('X', 'X', universe)
    induction = pi('j', 'X', arrow(pi('k', 'X', arrow(lt('k', 'j'), app('p', 'k'))), app('p', 'j')))
    arena = kinds('XAD') + [
        ('safe', pred), ('legal', arity('X', 'A', universe)),
        ('reply', arity('X', 'A', 'D', universe)), ('next', arity('X', 'A', 'D', 'X')),
        ('mark', arity('X', 'A', 'D', universe)), ('lt', relation),
        ('wf', quantify([('p', pred), ('i', 'X')], arrow(induction, app('p', 'i'))))
    ]

    def live(a):
        return exists('d', 'D', reply('i', a, 'd'))

    # The action is already fixed outside the quantifier over replies.
    # A mark can discharge one demand. Otherwise the full demand remains.
    def turn(a, success, waiting, result):
        target = nxt('i', a, 'd')
        cover = quantify([('d', 'D'), ('F', universe)],
                         arity(reply('i', a, 'd'), arity(mark('i', a, 'd'), success(target), 'F'),
                               arrow(waiting(target), 'F'), 'F'))
        return arity(safe('i'), legal('i', a), live(a), cover, result)

    def expected_rank():
        a = pick('i')
        after = nxt('i', a, 'd')
        edge = [('i', 'X'), ('d', 'D')]
        discharge = quantify([('i', 'X'), ('F', universe)],
                             arity(inv('i'), pi('d', 'D', arrow(reply('i', a, 'd'), 'F')), 'F'))
        progress = quantify(edge + [('F', universe)],
                            arity(inv('i'), reply('i', a, 'd'), arrow(mark('i', a, 'd'), 'F'),
                                  arrow(lt(after, 'i'), 'F'), 'F'))
        succ, p = op('s'), op('p')
        ind = quantify([('p', arrow('N', universe)), ('n', 'N')],
                       arity(p('z'), pi('t', 'N', arrow(p('t'), p(succ('t')))), p('n')))
        step = turn(a, lambda k: m('t', k), lambda k: m(succ('t'), k), m(succ('t'), 'i'))
        types = arena + [
            ('inv', pred), ('pick', arrow('X', 'A')),
            ('protect', pi('i', 'X', arrow(inv('i'), safe('i')))),
            ('allow', pi('i', 'X', arrow(inv('i'), legal('i', a)))), ('live', discharge),
            ('keep', quantify(edge, arity(inv('i'), reply('i', a, 'd'), inv(after)))),
            ('progress', progress), ('N', universe), ('z', 'N'), ('s', arrow('N', 'N')), ('ind', ind),
            ('n', 'N'), ('x', 'X'), ('start', inv('x')), ('m', arity('N', 'X', universe)),
            ('stop', pi('i', 'X', arity(inv('i'), safe('i'), m('z', 'i')))),
            ('turn', quantify([('t', 'N'), ('i', 'X')], step))
        ]
        return telescope(types, m('n', 'x'))

    def expected_barrier():
        choice = [('i', 'X'), ('a', 'A')]
        after = nxt('i', 'a', 'd')
        witness = pi('d', 'D', arity(reply('i', 'a', 'd'), bad(after), le(after, 'i'),
                                    arrow(mark('i', 'a', 'd'), lt(after, 'i')), 'T'))
        counter = quantify(choice + [('T', universe)],
                           arity(bad('i'), safe('i'), legal('i', 'a'), live('a'), witness, 'T'))
        branch = quantify(choice, turn('a', inv, m, m('i')))
        tree = quantify([('u', 'X'), ('m', pred)], arity(inv('u'), branch, m('u')))
        types = arena + [
            ('le', relation),
            ('refl', over('ij', 'X', arrow(('id', 'X', 'i', 'j'), le('i', 'j')))),
            ('chain', over('ijk', 'X', arity(le('i', 'j'), le('j', 'k'), le('i', 'k')))),
            ('strict', over('ijk', 'X', arity(lt('i', 'j'), le('j', 'k'), lt('i', 'k')))),
            ('bad', pred), ('counter', counter), ('inv', pred), ('again', tree),
            ('x', 'X'), ('barrier', bad('x')), ('start', inv('x')), ('R', universe)
        ]
        return telescope(types, 'R')

    def expected_split():
        tie, read = op('tie'), op('read')
        step = [('i', 'X'), ('a', 'A'), ('d', 'D')]
        test = step + [('u', 'U'), ('v', 'U')]
        edge = reply('i', 'a', 'd')
        target = nxt('i', 'a', 'd')
        tied = tie(target, 'u', 'v')

        def equal(i, u, v):
            return ('id', 'B', read(i, 'a', 'd', u), read(i, 'a', 'd', v))

        def refine(i, j):
            return over('uv', 'U', arrow(tie(j, 'u', 'v'), tie(i, 'u', 'v')))

        def reject(condition):
            return pi('F', universe, arrow(condition, 'F'))

        backward = quantify(step, arity(edge, m(target), m('i')))
        suffix = pi('m', pred, arity(m('y'), backward, m(nxt('x', 'a', 'd'))))
        conclusion = arity(refine('x', 'y'), reject(tie('y', 'p', 'q')), reject(refine('y', 'x')), 'R')
        types = kinds('XADUB') + [
            ('reply', arity('X', 'A', 'D', universe)), ('next', arity('X', 'A', 'D', 'X')),
            ('tie', arity('X', 'U', 'U', universe)), ('read', arity('X', 'A', 'D', 'U', 'B')),
            ('prior', quantify(test, arity(edge, tied, tie('i', 'u', 'v')))),
            ('sample', quantify(test, arity(edge, tied, equal('i', 'u', 'v')))),
            ('x', 'X'), ('a', 'A'), ('d', 'D'), ('first', reply('x', 'a', 'd')),
            ('p', 'U'), ('q', 'U'), ('old', tie('x', 'p', 'q')), ('apart', reject(equal('x', 'p', 'q'))),
            ('y', 'X'), ('path', suffix), ('R', universe), ('use', conclusion)
        ]
        return telescope(types, 'R')

    def expected_extend():
        before, after, rep = map(op, ('before', 'after', 'rep'))

        def same(x, y):
            return substitution('D', after(x), after(y))

        def injective(code, carrier):
            equal = substitution(carrier, code(rep('i')), code(rep('j')))
            return over('ij', 'I', pi('p', arrow('I', universe),
                        arity(equal, app('p', 'i'), app('p', 'j'))))

        def fresh(x):
            return quantify([('i', 'I'), ('T', universe)], arrow(same(x, rep('i')), 'T'))

        keep = over('ab', 'U', pi('p', arrow('C', universe),
                    arity(same('a', 'b'), app('p', before('a')), app('p', before('b')))))
        hit = pi('i', 'I', arrow(same('x', rep('i')), 'F'))
        search = pi('F', universe, arity(hit, arrow(fresh('x'), 'F'), 'F'))
        types = kinds('UCDI') + [
            ('before', arrow('U', 'C')), ('after', arrow('U', 'D')), ('rep', arrow('I', 'U')),
            ('keep', keep), ('distinct', injective(before, 'C')),
            ('x', 'U'), ('y', 'U'), ('tied', substitution('C', before('x'), before('y'))),
            ('split', pi('F', universe, arrow(same('x', 'y'), 'F'))), ('search', search),
            ('R', universe), ('use', arity(injective(after, 'D'), either(fresh('x'), fresh('y')), 'R'))
        ]
        return telescope(types, 'R')

    types = {
        'inquiry_rank': expected_rank,
        'inquiry_barrier': expected_barrier,
        'inquiry_split': expected_split,
        'inquiry_extend': expected_extend,
    }
    specs = [
        # An unmarked self-loop is closed and live. Closure alone permits indefinite waiting.
        ('InquirySelection.vr', 'pi-id', 'inquiry_rank', None,
         'fn(lt(next(i,pick(i),d),i))->F', 'fn(inv(i))->F'),
        # Weak descent on marked replies would put a marked self-loop in the barrier.
        ('InquirySelection.vr', 'pi-id', 'inquiry_barrier', None,
         'fn(mark(i,a,d))->lt(next(i,a,d),i))->T', 'fn(mark(i,a,d))->le(next(i,a,d),i))->T'),
        # A later overwrite can merge an earlier split or reuse both codes.
        ('InquirySelection.vr', 'pi-id', 'inquiry_split', None,
         'tie(next(i,a,d),u,v))->tie(i,u,v)', 'tie(next(i,a,d),u,v))->tie(next(i,a,d),u,v)'),
        ('InquirySelection.vr', 'pi-id', 'inquiry_extend', None,
         'q(after(b)),p(before(a)))->p(before(b))', 'q(after(b)),p(before(a)))->p(before(a))'),
        ('InquiryControls.vr', 'finite', 'inquiry_policy', 12,
         'safe(i) && live(i) && passes', 'safe(i) && passes'),
        ('InquiryControls.vr', 'finite', 'inquiry_obstacle', 6,
         'witness(i,a,false) || witness(i,a,true)', 'witness(i,a,false) && witness(i,a,true)'),
        ('InquiryControls.vr', 'finite', 'inquiry_once', 4,
         'advance(Mode.Once,true,true)', 'advance(Mode.Once,true,false)'),
        ('InquiryControls.vr', 'finite', 'inquiry_hidden', 2,
         'admit(Mode.Ready,a) && admit(Mode.Armed,a)', 'admit(Mode.Ready,a) && admit(Mode.Armed,!a)'),
        ('InquiryControls.vr', 'finite', 'inquiry_erasure', 4,
         'fn after(x:Bool,y:Bool)->Bool { y }', 'fn after(x:Bool,y:Bool)->Bool { x }')
    ]
    return types, specs


def check_controls(source, compact, expect):
    """Bind the native tests to their arena and the sensor projections."""
    body = compact(source)

    def require(fragment):
        expect(body.count(compact(fragment)) == 1, 'wrong inquiry control: ' + fragment.split('{', 1)[0])

    def test(name, args, claim):
        require(f'fn inquiry_{name}({args})->Bool ensures result {{ {claim} }}')

    modes = ('Ready', 'Armed', 'Once', 'Flat', 'Empty', 'Unsafe')
    require('type Mode is ' + '|'.join(modes) + ';')
    for name, subset, default in [
        ('safe', ('Unsafe',), 'true'), ('live', ('Empty',), 'true'),
        ('inside', ('Ready', 'Armed'), 'false'), ('high', ('Ready', 'Once'), 'false')
    ]:
        value = 'false' if default == 'true' else 'true'
        rows = ','.join(f'Mode.{label}=>{value}' for label in subset)
        require(f'fn {name}(i:Mode)->Bool {{ match i {{ {rows},_=>{default} }} }}')

    # Successors in order (a,d) = 00,01,10,11.
    table = [
        ('Armed', 'Ready', 'Once', 'Once'),
        ('Unsafe', 'Empty', 'Ready', 'Ready'),
        ('Once', 'Flat', 'Once', 'Flat'),
        ('Flat',) * 4, ('Empty',) * 4, ('Ready',) * 4
    ]

    def branch(bit, left, right):
        return left if left == right else f'if {bit} {{ {right} }} else {{ {left} }}'

    rows = []
    for mode, line in zip(modes, table):
        destinations = ['Mode.' + label for label in line]
        command = branch('a', branch('d', *destinations[:2]), branch('d', *destinations[2:]))
        rows.append(f'Mode.{mode}=>{command}')
    require('fn advance(i:Mode,a:Bool,d:Bool)->Mode { match i { ' + ','.join(rows) + ' } }')
    require('fn mark(i:Mode,a:Bool,d:Bool)->Bool { '
            'match i { Mode.Ready=>a || d,Mode.Once=>a,Mode.Flat=>false,_=>true } }')

    require('fn passes(i:Mode,a:Bool,d:Bool)->Bool { let k = advance(i,a,d); '
            '!live(i) || (inside(k) && (mark(i,a,d) || (high(i) && !high(k)))) }')
    require('fn admit(i:Mode,a:Bool)->Bool { safe(i) && live(i) && passes(i,a,false) && passes(i,a,true) }')
    test('policy', 'i:Mode,a:Bool',
         'let expected = match i { Mode.Ready=>!a,Mode.Armed=>a,_=>false }; admit(i,a)==expected')
    require('fn witness(i:Mode,a:Bool,d:Bool)->Bool { let k = advance(i,a,d); '
            '!inside(k) && (high(i) || !high(k)) && (!mark(i,a,d) || (high(i) && !high(k))) }')
    require('fn block(i:Mode,a:Bool)->Bool { '
            '!safe(i) || !live(i) || witness(i,a,false) || witness(i,a,true) }')
    test('obstacle', 'i:Mode', '(block(i,false) && block(i,true))==!inside(i)')
    test('once', 'a:Bool,d:Bool',
         'let k = advance(Mode.Once,true,true); '
         'mark(Mode.Once,true,d) && live(k) && safe(k) && !mark(k,a,d) && witness(k,a,d)')
    test('hidden', 'a:Bool', 'admit(Mode.Ready,false) && admit(Mode.Armed,true) && '
         '!(admit(Mode.Ready,a) && admit(Mode.Armed,a))')
    require('fn before(x:Bool,y:Bool)->Bool { x }')
    require('fn after(x:Bool,y:Bool)->Bool { y }')
    test('erasure', 'x:Bool,y:Bool',
         'let split = (before(x,y)==before(x,!y)) && (after(x,y)!=after(x,!y)); '
         'let merge = (before(x,y)!=before(!x,y)) && (after(x,y)==after(!x,y)); '
         'let distinct = (before(x,y)!=before(!x,!y)) && (after(x,y)!=after(!x,!y)); '
         'split && merge && distinct && (after(x,!y)==after(!x,!y))')
