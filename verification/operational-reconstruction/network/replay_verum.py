"""Elaborate registered source, replay native judgments and require semantic mutation failures."""
import argparse
from actica_sign_contracts import install as sign_contracts
from bell_contracts import (install as bell_contracts, check_controls as check_bell_controls,
                            check_flow_controls, check_registration_controls)
from inquiry_contracts import install as inquiry_contracts, check_controls as check_inquiry_controls
from inquiry_birth_contracts import install as birth_contracts, check_controls as check_birth_controls
from inquiry_exchange_contracts import install as exchange_contracts, check_controls as check_exchange_controls
from inquiry_assembly_gate_contracts import install as gate_contracts, check_controls as check_gate_controls
from inquiry_substrate_contracts import install as substrate_contracts, check_controls as check_substrate_controls
from inquiry_activation_contracts import install as activation_contracts, check_controls as check_activation_controls
from inquiry_first_contracts import install as first_contracts, check_controls as check_first_controls
from inquiry_waiting_contracts import install as waiting_contracts, check_controls as check_waiting_controls
from inquiry_retention_contracts import install as retention_contracts, check_controls as check_retention_controls
from inquiry_selection_law_contracts import (install as selection_law_contracts,
                                              check_controls as check_selection_law_controls)
from law_selection_contracts import install as law_selection_contracts
from source_selection_contracts import install as source_selection_contracts
from renewal_feedback_contracts import install as renewal_feedback_contracts
from joint_contact_contracts import install as joint_contact_contracts
from causal_pool_contracts import install as causal_pool_contracts
from transmission_contracts import install as transmission_contracts
from development_contracts import install as development_contracts
from work_contracts import install as work_contracts
from triple_noise_contracts import (logical as noise_types, specs as noise_specs,
                                     check_counts as check_noise_counts)
from triple_lift_contracts import install as lift_contracts, check_controls as check_lift
from triple_mixture_contracts import install as mixture_contracts
from triple_interval_contracts import (install as interval_contracts, check_controls as check_interval,
                                       grid_rounding, rounding_instances)
from triple_contracts import install as triple_contracts, check_minor, check_moments, orientation_source
import hashlib
import json
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parent
def digest(data):
    return hashlib.sha256(data).hexdigest()

def expect(ok, message):
    if not ok:
        raise ValueError(message)

def identity(carrier, lhs, rhs):
    return {"Id":{"ty":carrier,"lhs":lhs,"rhs":rhs}}

def expected_corner():
    """Independent named telescope for congruence through the outgoing transporter."""
    ctx = []
    domains = []
    var = lambda name: {"Var":ctx[::-1].index(name)}
    def app(f, x):
        return {"App":[var(f),x]}
    def bind(name, domain):
        domains.append(domain)
        ctx.append(name)
    for ty in ['A','B','C']:
        bind(ty,{"Universe":{"Concrete":0}})
    for f, a, b in [('u','A','B'),('v','B','C'),('turn','B','B'),('back','B','B')]:
        domain = var(a)
        ctx.append('_')
        codomain = var(b)
        ctx.pop()
        bind(f,{"Pi":[domain,codomain]})
    bind('x',var('A'))
    def mid():
        return app('u',var('x'))
    def turned():
        return app('back',app('turn',mid()))
    bind('cancel',identity(var('B'),turned(),mid()))
    result = identity(var('C'),app('v',turned()),app('v',mid()))
    for domain in reversed(domains):
        result = {"Pi":[domain,result]}
    return result

# Independent type specifications. Bound names are lowered to native de Bruijn
# indices only after constructing the complete expected proposition.
UNIVERSE = {"Universe":{"Concrete":0}}

def app(function, *arguments):
    for argument in arguments:
        function = ('app', function, argument)
    return function

def pi(name, domain, body):
    return ('pi', name, domain, body)

def arrow(domain, body):
    return pi('_', domain, body)

def telescope(binders, conclusion):
    def lower(node, context):
        if isinstance(node, str):
            return {"Var":context[::-1].index(node)}
        if isinstance(node, dict):
            return node
        if node[0] == 'app':
            return {"App":[lower(node[1], context), lower(node[2], context)]}
        if node[0] == 'id':
            return identity(*(lower(part, context) for part in node[1:]))
        kind, name, domain, body = node
        constructor = {'pi':'Pi', 'lam':'Lam'}[kind]
        return {constructor:[lower(domain, context), lower(body, context + [name])]}
    for name, domain in reversed(binders):
        conclusion = pi(name, domain, conclusion)
    return lower(conclusion, [])

def expected_relay():
    binders=[('time',UNIVERSE)]+[(f,arrow('time',UNIVERSE)) for f in ['ab','bc','ac']]
    binders.extend((x,'time') for x in ['left','right','shortest'])
    binders += [('total',arrow('time',arrow('time','time'))),
                ('le',arrow('time',arrow('time',UNIVERSE))),
                ('left_run',app('ab','left')),('right_run',app('bc','right')),
                ('relay',pi('t','time',pi('u','time',arrow(app('ab','t'),
                         arrow(app('bc','u'),app('ac',app('total','t','u'))))))),
                ('least',pi('t','time',arrow(app('ac','t'),app('le','shortest','t'))))]
    return telescope(binders, app('le','shortest',app('total','left','right')))

def expected_scale():
    predicate = arrow('time', UNIVERSE)
    def transfers(source, target):
        return pi('t', 'time', arrow(app(source, 't'), app(target, 't')))
    def least(predicate_name, minimum):
        return pi('t', 'time', arrow(app(predicate_name, 't'), app('le', minimum, 't')))
    antisym = pi('x', 'time', pi('y', 'time', arrow(app('le', 'x', 'y'),
                 arrow(app('le', 'y', 'x'), ('id', 'time', 'x', 'y')))))
    binders = [('time', UNIVERSE), ('fine', predicate), ('coarse', predicate),
               ('le', arrow('time', predicate)), ('f', 'time'), ('c', 'time'),
               ('fine_run', app('fine', 'f')), ('coarse_run', app('coarse', 'c')),
               ('project', transfers('fine', 'coarse')), ('realize', transfers('coarse', 'fine')),
               ('least_f', least('fine', 'f')), ('least_c', least('coarse', 'c')),
               ('antisym', antisym)]
    return telescope(binders, ('id', 'time', 'f', 'c'))

def expected_loop():
    first = app('u', 'x')
    second = app('v', first)
    moved = app('g', 'x')
    binders = [('a', UNIVERSE), ('b', UNIVERSE), ('g', arrow('a', 'b')),
               ('u', arrow('a', 'a')), ('v', arrow('a', 'a')),
               ('U', arrow('b', 'b')), ('V', arrow('b', 'b')), ('x', 'a'),
               ('hu', ('id', 'b', app('g', first), app('U', moved))),
               ('hv', ('id', 'b', app('g', second), app('V', app('g', first))))]
    return telescope(binders, ('id', 'b', app('g', second), app('V', app('U', moved))))

def quantify(binders, conclusion):
    for name, domain in reversed(binders):
        conclusion = pi(name, domain, conclusion)
    return conclusion

def priced_walk_types():
    # The free walk's eliminator may target *any* vertex/price-indexed
    # family. This telescope does not mention fine ports or local lifting.
    family = arrow('b', arrow('time', UNIVERSE))
    step = quantify([('i0','b'), ('j0','b'), ('t0','time'), ('d0','time')],
                    arrow(app('edge','i0','j0','d0'), arrow(app('M','i0','t0'),
                          app('M','j0',app('plus','t0','d0')))))
    rules = [('M',family), ('step',step), ('initial',app('M','s','zero'))]
    return rules

def walk_world():
    return [('b',UNIVERSE), ('time',UNIVERSE), ('edge',arrow('b',arrow('b',arrow('time',UNIVERSE)))),
            ('plus',arrow('time',arrow('time','time')))]

def expected_empty():
    rules = priced_walk_types()
    return telescope(walk_world()+[('s','b'),('zero','time')]+rules, app('M','s','zero'))

def expected_append():
    rules = priced_walk_types()
    initial = [('s','b'),('zero','time'),('i','b'),('j','b'),('t','time'),('d','time')]
    walk = quantify(rules, app('M','i','t'))
    binders = walk_world()+initial+[('walk', walk),('passage',app('edge','i','j','d'))]+rules
    return telescope(binders, app('M','j',app('plus','t','d')))

def expected_lift():
    def port(vertex):
        return app('ports',vertex)
    def fine(i,j,t,x,y):
        return app('fine',i,j,t,x,y)
    world = walk_world()
    world.insert(2, ('ports', arrow('b', UNIVERSE)))
    world += [('fine',quantify([('i','b'),('j','b'),('t','time')],
                               arrow(port('i'),arrow(port('j'),UNIVERSE))))]
    endpoints = [('s','b'),('z','b'),('zero','time'),('total','time'),
                 ('x',port('s')),('answer',UNIVERSE)]
    walk = quantify(priced_walk_types(), app('M','z','total'))
    next_port = pi('p',port('j'),arrow(fine('i','j','d','y','p'),'r'))
    supply = quantify([('i','b'),('j','b'),('d','time'),('y',port('i')),('r',UNIVERSE)],
                      arrow(app('edge','i','j','d'),arrow(next_port,'r')))
    join = quantify([('i','b'),('j','b'),('k','b'),('t','time'),('d','time'),
                     ('a',port('i')),('y',port('j')),('p',port('k'))],
                    arrow(fine('i','j','t','a','y'),
                    arrow(fine('j','k','d','y','p'),fine('i','k',app('plus','t','d'),'a','p'))))
    finish = pi('p',port('z'),arrow(fine('s','z','total','x','p'),'answer'))
    return telescope(world+endpoints+[('walk',walk),('initial',fine('s','s','zero','x','x')),
                     ('supply',supply),('join',join),('finish',finish)],'answer')

def expected_ruler():
    cmp = lambda x, y: app('le', x, y)
    loc = lambda x: app('ruler', x)
    add = lambda x, y: app('plus', x, y)
    world = walk_world() + [('le', arrow('time', arrow('time', UNIVERSE))),
                            ('ruler', arrow('b', 'time')), ('s','b'), ('z','b'),
                            ('zero','time'), ('total','time')]
    walk = quantify(priced_walk_types(), app('M','z','total'))
    edge_bound = quantify([('i','b'), ('j','b'), ('d','time')],
                          arrow(app('edge','i','j','d'), cmp(loc('j'), add(loc('i'),'d'))))
    chain = quantify([(name,'time') for name in ['a','b0','c','d','t']],
                     arrow(cmp('a',add('b0','d')), arrow(cmp('b0',add('c','t')),
                           cmp('a',add('c',add('t','d'))))))
    return telescope(world + [('walk',walk), ('base',cmp(loc('s'),add(loc('s'),'zero'))),
                              ('link_bound',edge_bound), ('chain',chain)],
                     cmp(loc('z'),add(loc('s'),'total')))


def expected_limit():
    def function(domains, codomain):
        for domain in reversed(domains):
            codomain = arrow(domain,codomain)
        return codomain
    after = lambda n, t: app('after',n,t)
    common = lambda x, y: app('both',x,y)
    near = lambda e, a, b: app('close',e,a,b)
    finer = lambda e: app('half',e)
    sample = app('sample','p','n','x','y')
    ref = app('reference','n','x','y')
    target = app('target','x','y')
    stage_vars = [('a','scale'),('b','scale'),('n','scale')]
    left_right = [quantify(stage_vars, arrow(after('n',common('a','b')), after('n',side)))
                  for side in ('a','b')]
    types = [(name,UNIVERSE) for name in ('scale','precision','port','probe','value')]
    common_experiment = [('e','precision'),('n','scale'),('x','port'),('y','port')]
    with_probe = common_experiment[:2] + [('p','probe')] + common_experiment[2:]
    agree = quantify(with_probe, arrow(after('n',app('ready_probes','e')), near('e',sample,ref)))
    converge = quantify(common_experiment,
                        arrow(after('n',app('ready_ref','e')), near('e',ref,target)))
    twice = quantify([('e','precision'),('a','value'),('b','value'),('c','value')],
                     arrow(near(finer('e'),'a','b'),
                     arrow(near(finer('e'),'b','c'),near('e','a','c'))))
    binders = types + [('after',function(['scale','scale'],UNIVERSE)),
                       ('both',function(['scale','scale'],'scale')),
                       ('left',left_right[0]),('right',left_right[1]),
                       ('half',arrow('precision','precision')),
                       ('close',function(['precision','value','value'],UNIVERSE)),('twice',twice),
                       ('sample',function(['probe','scale','port','port'],'value')),
                       ('reference',function(['scale','port','port'],'value')),
                       ('target',function(['port','port'],'value')),
                       ('ready_probes',arrow('precision','scale')),
                       ('ready_ref',arrow('precision','scale')), ('agree',agree),('converge',converge)]
    late = after('n',common(app('ready_probes',finer('e')),app('ready_ref',finer('e'))))
    return telescope(binders + with_probe + [('late',late)], near('e',sample,target))


def expected_gap():
    pred = arrow('value', UNIVERSE)
    after = lambda n, start: app('after', n, start)
    def tail(start, test):
        return pi('n', 'scale', arrow(after('n',start), app(test,app('read','n'))))
    disjoint = pi('v','value',arrow(app('guard','v'),arrow(app('small','v'),'refute')))
    return telescope([('scale',UNIVERSE),('value',UNIVERSE),('refute',UNIVERSE),
                      ('after',arrow('scale',arrow('scale',UNIVERSE))),('read',arrow('scale','value')),
                      ('guard',pred),('small',pred),('gap_start','scale'),('zero_start','scale'),
                      ('common','scale'),('later_left',after('common','gap_start')),
                      ('later_right',after('common','zero_start')),('gap',tail('gap_start','guard')),
                      ('zero_tail',tail('zero_start','small')),('disjoint',disjoint)],'refute')


def expected_surplus():
    cp = lambda a,b: app('le',a,b)
    plus = lambda a,b: app('plus',a,b)
    double = lambda value: app('twice',value)
    cost = lambda i: app('cost',i)
    reserve = lambda i: app('reserve',i)
    error = lambda i: app('error',i)
    nxt = lambda i: app('next',i)
    proof_family = arrow('level',arrow('time',UNIVERSE))
    step = quantify([('i','level'),('a','time')],arrow(app('refines','i'),
                    arrow(app('M','i','a'),app('M',nxt('i'),double('a')))))
    iterator = pi('M',proof_family,arrow(step,arrow(app('M','start','seed'),
                                                   app('M','stop','amplified'))))
    extend = pi('i','level',arrow(app('refines','i'),
                cp(double(cost('i')),plus(cost(nxt('i')),error('i')))))
    pay = pi('i','level',arrow(app('refines','i'),
                cp(plus(error('i'),reserve(nxt('i'))),double(reserve('i')))))
    doubled = quantify([(i,'time') for i in ('a','r','t')],arrow(cp(plus('a','r'),'t'),
                       cp(plus(double('a'),double('r')),double('t'))))
    translate = quantify([(i,'time') for i in ('a','e','r','z')],arrow(cp(plus('e','r'),'z'),
                         cp(plus(plus('a','r'),'e'),plus('a','z'))))
    trans = quantify([(i,'time') for i in ('a','b','c')],arrow(cp('a','b'),
                     arrow(cp('b','c'),cp('a','c'))))
    cancel = quantify([(i,'time') for i in ('a','b','e')],arrow(cp(plus('a','e'),plus('b','e')),
                      cp('a','b')))
    return telescope([('level',UNIVERSE),('time',UNIVERSE),('next',arrow('level','level')),
                      ('twice',arrow('time','time')),('plus',arrow('time',arrow('time','time'))),
                      ('le',arrow('time',arrow('time',UNIVERSE))),('cost',arrow('level','time')),
                      ('refines',arrow('level',UNIVERSE)),('reserve',arrow('level','time')),
                      ('error',arrow('level','time')),('start','level'),('stop','level'),
                      ('seed','time'),('amplified','time'),('iterate',iterator),
                      ('initial',cp(plus('seed',reserve('start')),cost('start'))),
                      ('extend',extend),('pay',pay),('doubled',doubled),('translate',translate),
                      ('trans',trans),('cancel',cancel)],cp(plus('amplified',reserve('stop')),cost('stop')))


def expected_round_trip():
    add = lambda x,y: app('plus',x,y)
    eq = lambda x,y: ('id','value',x,y)
    half_cancel = quantify([('a','value'),('b','value')],arrow(eq(add('a','a'),add('b','b')),
                          eq('a','b')))
    return telescope([('value',UNIVERSE),('plus',arrow('value',arrow('value','value'))),
                      ('half_cancel',half_cancel),('p','value'),('q','value'),('back_p','value'),
                      ('symmetric_p',eq('p','back_p')),('back_q','value'),
                      ('symmetric_q',eq('q','back_q')),('circuit',eq(add('p','back_p'),add('q','back_q')))],
                     eq('p','q'))


def expected_trace_projection():
    # The trace must work for every indexed invariant in universe 1:
    # transporting an arbitrary observable predicate lives at that universe.
    higher = {"Universe":{"Concrete":1}}
    family = arrow('state', arrow('value', higher))
    def transition(e, x):
        return app('step', e, x)
    def update(e, v):
        return app('update', e, v)
    def read(x):
        return app('read', x)
    advance = quantify([('e','event'), ('x','state'), ('v','value')],
                       arrow(app('M','x','v'), app('M', transition('e','x'), update('e','v'))))
    trace = pi('M', family, arrow(advance, arrow(app('M','start',read('start')),
                                                app('M','stop','recorded'))))
    local = quantify([('e','event'), ('x','state'), ('pred',arrow('value',UNIVERSE))],
                     arrow(app('pred',read(transition('e','x'))), app('pred',update('e',read('x')))))
    return telescope([('event',UNIVERSE), ('state',UNIVERSE), ('value',UNIVERSE),
                      ('step',arrow('event',arrow('state','state'))),
                      ('update',arrow('event',arrow('value','value'))),
                      ('read',arrow('state','value')), ('start','state'), ('stop','state'),
                      ('recorded','value'), ('trace',trace), ('local',local)],
                     ('id','value',read('stop'),'recorded'))


def expected_decoder_fibre():
    view = lambda x: app('reading',x)
    target = lambda x: app('target',x)
    decode = lambda x: app('decode',view(x))
    return telescope([('history',UNIVERSE), ('observation',UNIVERSE), ('answer',UNIVERSE),
                      ('reading',arrow('history','observation')), ('target',arrow('history','answer')),
                      ('decode',arrow('observation','answer')), ('x','history'), ('y','history'),
                      ('indistinguishable',('id','observation',view('x'),view('y'))),
                      ('left',('id','answer',target('x'),decode('x'))),
                      ('right',('id','answer',target('y'),decode('y')))],
                     ('id','answer',target('x'),target('y')))


def expected_interaction():
    le = lambda a, b: app('le', a, b)
    lt = lambda a, b: app('lt', a, b)
    sub = lambda a, b: app('sub', a, b)
    def values(*names):
        return [(name, 'value') for name in names]
    relation = arrow('value', arrow('value', UNIVERSE))
    trans = quantify(values('a', 'b', 'c'), arrow(lt('a','b'), arrow(lt('b','c'), lt('a','c'))))
    positive = quantify(values('a','b'), arrow(lt('a','b'), lt('zero', sub('b','a'))))
    monotone = quantify(values('a','b','c','d'), arrow(le('a','c'), arrow(le('d','b'),
                        le(sub('a','b'),sub('c','d')))))
    low, true, high = sub('hlo','phi'), sub('history','phase'), sub('hhi','plo')
    finish = arrow(lt('zero',low), arrow(le(low,true), arrow(le(true,high),'result_type')))
    binders = [('value',UNIVERSE),('result_type',UNIVERSE),('le',relation),('lt',relation),
               ('sub',arrow('value', arrow('value','value')))] + values('zero','margin')
    binders += [('trans_lt',trans),('positive_difference',positive),('sub_order',monotone)]
    binders += values('plo','phase','phi','hlo','history','hhi')
    binders += [('phase_floor',le('plo','phase')),('phase_ceiling',le('phase','phi')),
                ('history_floor',le('hlo','history')),('history_ceiling',le('history','hhi')),
                ('phase_inner',lt('phi','margin')),('history_outer',lt('margin','hlo')),
                ('consume',finish)]
    return telescope(binders, 'result_type')


def expected_pooled_probe():
    eq = lambda a, b: ('id','mass',a,b)
    read = lambda a: app('read',a)
    def both(a,b):
        return app('add',read(a),read(b))
    binders = [('population',UNIVERSE),('mass',UNIVERSE),
               ('merge',arrow('population',arrow('population','population'))),
               ('add',arrow('mass',arrow('mass','mass'))),('read',arrow('population','mass'))]
    binders += [(x,'population') for x in ['a','b','after_a','after_b']]
    binders += [('additive',eq(read(app('merge','a','b')),both('a','b'))),
                ('conserve_a',eq(read('a'),read('after_a'))),
                ('conserve_b',eq(read('b'),read('after_b')))]
    return telescope(binders,eq(read(app('merge','a','b')),both('after_a','after_b')))


def expected_prefix_weights():
    higher = {"Universe":{"Concrete":1}}
    family = arrow('history',arrow('weight',arrow('weight',higher)))
    action = app('choose','h')
    next_h = app('extend','h',action,'o')
    first = app('mul','x',app('p','h',action,'o'))
    second = app('mul','y',app('q','h',action,'o'))
    step = quantify([('h','history'),('o','outcome'),('x','weight'),('y','weight')],
                    arrow(app('M','h','x','y'),app('M',next_h,first,second)))
    fold = pi('M',family,arrow(step,arrow(app('M','start','one','one'),app('M','stop','f','g'))))
    local = quantify([('h','history'),('a','action'),('o','outcome'),('property',arrow('weight',UNIVERSE))],
                     arrow(app('property',app('p','h','a','o')),app('property',app('q','h','a','o'))))
    transition = lambda codomain: arrow('history',arrow('action',arrow('outcome',codomain)))
    binders = [(x,UNIVERSE) for x in ('history','action','outcome','weight')]
    binders += [('extend',transition('history')),('choose',arrow('history','action')),
                ('p',transition('weight')),('q',transition('weight')),('mul',arrow('weight',arrow('weight','weight'))),
                ('start','history'),('stop','history'),('one','weight'),('f','weight'),('g','weight'),
                ('trace',fold),('same_row',local)]
    return telescope(binders,('id','weight','f','g'))


def expected_hit_bound():
    family = arrow('weight',arrow('weight',arrow('weight',UNIVERSE)))
    plus = lambda a,b: app('plus',a,b)
    bound = lambda a,b,c: app('le',a,plus(b,c))
    terms = [app(t,'i') for t in ['direct','probed','flagged']]
    finish = app('M',*(plus(x,t) for x,t in zip(('x','y','z'),terms)))
    step = quantify([('i','atom'),('x','weight'),('y','weight'),('z','weight')],
                    arrow(app('present','i'),arrow(app('M','x','y','z'),finish)))
    fold = pi('M',family,arrow(step,arrow(app('M','zero','zero','zero'),app('M','a','b','c'))))
    local = pi('i','atom',arrow(app('present','i'),bound(*terms)))
    combine = quantify([(n,'weight') for n in ('x','y','z','d','p','f')],
                       arrow(bound('x','y','z'),arrow(bound('d','p','f'),
                             bound(plus('x','d'),plus('y','p'),plus('z','f')))))
    binders = [('atom',UNIVERSE),('weight',UNIVERSE),('plus',arrow('weight',arrow('weight','weight'))),
               ('le',arrow('weight',arrow('weight',UNIVERSE)))]
    binders += [(t,arrow('atom','weight')) for t in ('direct','probed','flagged')]
    binders += [('present',arrow('atom',UNIVERSE))]+[(n,'weight') for n in ('zero','a','b','c')]
    binders += [('fold',fold),('base',bound('zero','zero','zero')),('local',local),('combine',combine)]
    return telescope(binders,bound('a','b','c'))


def expected_overlap_budget():
    add = lambda a,b: app('add',a,b)
    le = lambda a,b: app('le',a,b)
    square_le = lambda a,b: app('prob_le',app('square',a),app('square',b))
    def law(names, predicate):
        return quantify([(n,'magnitude') for n in names], predicate)
    binders = [('magnitude',UNIVERSE),('probability',UNIVERSE),('add',arrow('magnitude',arrow('magnitude','magnitude'))),
               ('square',arrow('magnitude','probability')),('le',arrow('magnitude',arrow('magnitude',UNIVERSE))),
               ('prob_le',arrow('probability',arrow('probability',UNIVERSE)))]
    binders += [(n,'magnitude') for n in ('floor','cap','parallel','remainder','overlap')]
    binders += [('lower',le(add('floor','cap'),'parallel')),('cauchy_cap',le('remainder','cap')),
                ('triangle',le('parallel',add('overlap','remainder'))),
                ('trans',law('xyz',arrow(le('x','y'),arrow(le('y','z'),le('x','z'))))),
                ('mono',law('xyz',arrow(le('y','z'),le(add('x','y'),add('x','z'))))),
                ('cancel',law('xyz',arrow(le(add('x','z'),add('y','z')),le('x','y')))),
                ('squaring',law('xy',arrow(le('x','y'),square_le('x','y'))))]
    return telescope(binders,square_le('floor','overlap'))


def expected_capacity():
    le = lambda a,b: app('le', a,b)
    add = lambda a,b: app('add', a,b)
    family = arrow('mass',arrow('mass',UNIVERSE))
    step = quantify([('i','message'),('x','mass'),('y','mass')],
        arrow(app('included','i'),arrow(app('M','x','y'), app('M', add('x',app('hit','i')), add('y',app('trace','i'))))))
    fold = pi('M',family,arrow(step,arrow(app('M','zero','zero'),app('M','success','spent'))))
    add_le = quantify([(n,'mass') for n in ('x','y','a','b')],
        arrow(le('x','y'),arrow(le('a','b'),le(add('x','a'),add('y','b')))))
    trans = quantify([(n,'mass') for n in ('x','y','z')],
        arrow(le('x','y'),arrow(le('y','z'),le('x','z'))))
    binders = [('message',UNIVERSE),('mass',UNIVERSE),('add',arrow('mass',arrow('mass','mass'))),
               ('le',arrow('mass',arrow('mass',UNIVERSE)))]
    binders += [(n,arrow('message','mass')) for n in ('hit','trace')]
    binders += [('included',arrow('message',UNIVERSE))]
    binders += [(n,'mass') for n in ('zero','success','spent','cap')]
    binders += [('fold',fold),('base',le('zero','zero')),
                ('local',pi('i','message',arrow(app('included','i'),le(app('hit','i'),app('trace','i'))))),('add_le',add_le),
                ('budget',le('spent','cap')),('trans',trans)]
    return telescope(binders, le('success','cap'))


def transport_world():
    return [('pair',UNIVERSE), ('code',UNIVERSE), ('event',UNIVERSE),
            ('tag',arrow('pair','code')), ('step',arrow('event',arrow('pair','pair')))]

def same_code(p, q):
    return ('id','code',app('tag',p),app('tag',q))

def stability():
    return quantify([('a','event'),('u','pair'),('v','pair')],
                    arrow(same_code('u','v'),
                          same_code(app('step','a','u'),app('step','a','v'))))

def expected_compute_type():
    representative = app('rep',app('tag','p'))
    context = transport_world() + [('rep',arrow('code','pair')), ('e','event'), ('p','pair'),
                                   ('section',same_code('p',representative)), ('stable',stability())]
    return telescope(context, same_code(app('step','e','p'),app('step','e',representative)))

def expected_type_necessary():
    def prediction(p):
        return ('id','code',app('tag',app('step','e',p)),app('update','e',app('tag',p)))
    context = transport_world() + [('update',arrow('event',arrow('code','code'))),
                                   ('e','event'), ('p','pair'), ('q','pair'),
                                   ('same',same_code('p','q')),
                                   ('left',prediction('p')), ('right',prediction('q'))]
    return telescope(context, same_code(app('step','e','p'),app('step','e','q')))

def expected_common_word():
    # Independent, synchronous trace: the same event advances both sides.
    step = quantify([('a','event'),('u','pair'),('v','pair')],
                    arrow(app('M','u','v'),app('M',app('step','a','u'),app('step','a','v'))))
    trace = pi('M',arrow('pair',arrow('pair',UNIVERSE)),
               arrow(step,arrow(app('M','p','q'),app('M','final_p','final_q'))))
    context = transport_world() + [(name,'pair') for name in ('p','q','final_p','final_q')]
    context += [('trace',trace), ('same',same_code('p','q')), ('stable',stability())]
    return telescope(context, same_code('final_p','final_q'))

def expected_triangle_report():
    def measured(x,y):
        return app('change',app('read',x),app('read',y))
    def calibrated(c,x,y):
        return ('id','report',app('code',c),measured(x,y))
    world = [(name,UNIVERSE) for name in ('site','answer','colour','report')]
    world += [('read',arrow('site','answer')),
              ('change',arrow('answer',arrow('answer','report'))),
              ('combine',arrow('report',arrow('report','report'))),
              ('code',arrow('colour','report'))]
    world += [(x,'site') for x in 'xyz'] + [(c,'colour') for c in 'abc']
    world += [('first',calibrated('a','x','y')), ('second',calibrated('b','y','z')),
              ('closing',calibrated('c','x','z')),
              ('telescope',('id','report',measured('x','z'),
                            app('combine',measured('x','y'),measured('y','z'))))]
    return telescope(world,('id','report',app('code','c'),
                            app('combine',app('code','a'),app('code','b'))))

def expected_transport_report():
    return telescope([('report',UNIVERSE),('lhs','report'),('prop',arrow('report',UNIVERSE)),
                      ('input',app('prop','lhs')),('rhs','report'),
                      ('path',('id','report','lhs','rhs'))],app('prop','rhs'))

def expected_unique_completion():
    def read(c):
        return app('code','i',c)
    def substitutes(left,right):
        return quantify([('i','probe'),('P',arrow('report',UNIVERSE))],
                        arrow(app('P',left),app('P',right)))
    worlds = [(name,UNIVERSE) for name in ('probe','colour','report')]
    worlds += [('code',arrow('probe',arrow('colour','report'))),
               ('combine',arrow('report',arrow('report','report')))]
    worlds += [(c,'colour') for c in 'abcd']
    composite = app('combine',read('a'),read('b'))
    separate = quantify([('x','colour'),('y','colour')],
                        arrow(substitutes(read('x'),read('y')),('id','colour','x','y')))
    return telescope(worlds + [('left',substitutes(read('c'),composite)),
                               ('right',substitutes(read('d'),composite)),
                               ('separate',separate)], ('id','colour','c','d'))

def column_world():
    return [('panel',UNIVERSE),('cut',UNIVERSE),
            ('append',arrow('panel',arrow('cut','panel'))),('start','panel')]

def column_rules():
    step = quantify([('p','panel'),('c','cut')],
                    arrow(app('P','p'),app('P',app('append','p','c'))))
    return [('P',arrow('panel',UNIVERSE)), ('step',step), ('base',app('P','start'))]

def expected_cut_empty():
    return telescope(column_world()+column_rules(), app('P','start'))

def expected_cut_append():
    initial = [('last','panel'),('column','cut'),
               ('trace',quantify(column_rules(),app('P','last')))]
    return telescope(column_world()+initial+column_rules(),app('P',app('append','last','column')))

def expected_cut_closure():
    world = column_world()+[('last','panel'), ('trace',quantify(column_rules(),app('P','last')))]
    world += [('part',UNIVERSE), ('read',arrow('panel','part')),
              ('split',arrow('part',arrow('cut','part')))]
    commute = quantify([('p','panel'),('c','cut'),('M',arrow('part',UNIVERSE))],
                       arrow(app('M',app('split',app('read','p'),'c')),
                             app('M',app('read',app('append','p','c')))))
    closure = quantify([('s','part'),('c','cut')],
                       arrow(app('member','s'),app('member',app('split','s','c'))))
    world += [('commute',commute), ('member',arrow('part',UNIVERSE)),
              ('initial',app('member',app('read','start'))), ('closed',closure)]
    return telescope(world,app('member',app('read','last')))

def expected_excess():
    def plus(a,b):
        return app('add',a,b)
    def subst(x,y):
        return pi('P',arrow('count',UNIVERSE),arrow(app('P',x),app('P',y)))
    def eq(x,y):
        return ('id','count',x,y)
    diff = plus('u',plus('t','t'))
    size = plus('colours',diff)
    common = [('count',UNIVERSE),('add',arrow('count',arrow('count','count')))]
    common += [(k,'count') for k in ('labels','colours','collisions','u','t')]
    cancel = quantify([(k,'count') for k in 'xyz'],
                      arrow(eq(plus('x','z'),plus('y','z')),eq('x','y')))
    common += [('edges',eq(plus('labels','t'),plus('colours','collisions'))),
               ('pencils',subst('collisions',plus(diff,'t'))),
               ('assoc',subst(plus('colours',plus(diff,'t')),plus(size,'t'))),
               ('cancel',cancel)]
    return telescope(common,eq('labels',size))

POINT_TEST = arrow('point', UNIVERSE)

def at_point(source, target):
    """Substitution from source to target in arbitrary point predicates."""
    return pi('test', POINT_TEST, arrow(app('test', source), app('test', target)))

def orbit_world():
    return [('point', UNIVERSE)] + [(name, arrow('point', 'point')) for name in 'fg']

def expected_square_trace():
    def rule(f):
        return pi('z', 'point', arrow(app('M', 'z'), app('M', app(f, 'z'))))
    def square(f):
        return pi('z', 'point', at_point('z', app(f, app(f, 'z'))))
    def pair(f, g, x):
        return app(f, app(g, x))
    commute = pi('z', 'point', at_point(pair('f','g','z'), pair('g','f','z')))
    trace = pi('M', POINT_TEST,
               arrow(rule('f'), arrow(rule('g'), arrow(app('M','x'), app('M','y')))))
    corners = ['x', app('f','x'), app('g','x'), pair('f','g','x')]
    world = orbit_world() + [('x','point'), ('y','point'),
                            ('ff',square('f')), ('gg',square('g')), ('gf',commute),
                            ('walk',trace), ('P',POINT_TEST)]
    return telescope(world + [('_',app('P',c)) for c in corners], app('P','y'))

def expected_meeting_walk():
    ends = [('i','point'), ('j','point')]
    edge = app('edge','i','j')
    reverse = quantify(ends, arrow(edge, app('edge','j','i')))
    def step(p):
        return quantify(ends, arrow(edge, arrow(app(p,'i'), app(p,'j'))))
    def walk(x):
        return pi('M', POINT_TEST, arrow(step('M'), arrow(app('M',x), app('M','meeting'))))
    world = [('point',UNIVERSE), ('edge',arrow('point',POINT_TEST)),
             ('x','point'), ('y','point'), ('meeting','point'), ('reverse',reverse),
             ('left',walk('x')), ('right',walk('y')), ('P',POINT_TEST),
             ('step',step('P')), ('start',app('P','x'))]
    return telescope(world,app('P','y'))

def expected_refusal_triplet():
    def blocked(f, x):
        return pi('R',UNIVERSE,arrow(app('legal_'+f,x),'R'))
    def step(f):
        return pi('z','point',arrow(app('legal_'+f,'z'),
                                   arrow(app('M','z'),app('M',app(f,'z')))))
    # The fold may construct an eliminator into any small point predicate.
    family = arrow('point', {'Universe':{'Concrete':1}})
    trace = pi('M',family,arrow(step('f'),arrow(step('g'),
               arrow(app('M','a'),arrow(app('M','b'),app('M','x'))))))
    middle = app('f','b')
    world = orbit_world() + [('legal_f',POINT_TEST), ('legal_g',POINT_TEST),
             ('a','point'), ('b','point'), ('x','point'),
             ('bf',blocked('f','a')), ('bg',blocked('g','b')),
             ('ff',at_point('b',app('f',middle))),
             ('gg',at_point('a',app('g',app('g','a')))),
             ('cross',at_point(middle,app('g','a'))), ('trace',trace),
             ('P',POINT_TEST), ('first',app('P','a')), ('second',app('P','b')),
             ('third',app('P',middle))]
    return telescope(world,app('P','x'))

def flag_world():
    return [('point',UNIVERSE), ('turn',arrow('point','point')),
            ('allowed',POINT_TEST), ('safe',POINT_TEST), ('vulnerable',POINT_TEST),
            ('omitted','point')]

def domain_test(x):
    return pi('R',UNIVERSE,arrow(arrow(app('allowed',x),'R'),
              arrow(arrow(at_point('omitted',x),'R'),'R')))

def partial_rule(source, target):
    return pi('z','point',arrow(app('allowed','z'),arrow(app(source,'z'),
              app(target,app('turn','z')))))

def expected_safe_cover():
    image = app('turn','z')
    repeat = pi('z','point',arrow(app('allowed','z'),app('allowed',image)))
    undo = quantify([('z','point'), ('pred',POINT_TEST)],
                    arrow(app('allowed','z'),arrow(app('pred',app('turn',image)),app('pred','z'))))
    world = flag_world() + [('x','point'), ('domain',domain_test('x')),
            ('repeat',repeat), ('flip',partial_rule('safe','vulnerable')), ('undo',undo),
            ('input',app('safe','x')), ('P',POINT_TEST), ('absent',app('P','omitted')),
            ('image',partial_rule('vulnerable','P'))]
    return telescope(world,app('P','x'))

def expected_safe_witness():
    different = pi('R',UNIVERSE,arrow(at_point('a','b'),'R'))
    accept = pi('z','point',arrow(app('safe','z'),'answer'))
    world = flag_world() + [('a','point'), ('b','point'),
            ('ha',app('vulnerable','a')), ('hb',app('vulnerable','b')),
            ('different',different), ('domain',pi('z','point',domain_test('z'))),
            ('flip',partial_rule('vulnerable','safe')), ('answer',UNIVERSE),
            ('accept',accept)]
    return telescope(world,'answer')

def arity(*types):
    """Curried nondependent function. The last argument is the codomain."""
    return quantify([('_',t) for t in types[:-1]],types[-1])

def substitution(carrier, source, target):
    return pi('test',arrow(carrier,UNIVERSE),arrow(app('test',source),app('test',target)))

def expected_cut_return():
    def read(i):
        return app('read',i)
    def same(a,b):
        return substitution('bit',a,b)
    def implication(i,k,j,l):
        return quantify([(z,'point') for z in 'ijkl']+[('p',arrow('bit',UNIVERSE))],
            arity(app('edge','i','j'),app('edge','k','l'),same(read(i),read(k)),
                  app('p',read(j)),app('p',read(l))))
    binary = quantify([(z,'bit') for z in 'abc']+[('R',UNIVERSE)],
        arity(arrow(same('a','b'),'R'),arrow(same('b','c'),'R'),arrow(same('a','c'),'R'),'R'))
    world = [('point',UNIVERSE), ('bit',UNIVERSE), ('edge',arity('point','point',UNIVERSE)),
             ('read',arrow('point','bit'))] + [(z,'point') for z in 'xyz']
    return telescope(world + [('first',app('edge','x','y')), ('second',app('edge','y','z')),
        ('binary',binary), ('preserve',implication('i','k','j','l')),
        ('reflect',implication('j','l','i','k'))],same(read('x'),read('z')))

def cut_world():
    return [(z,UNIVERSE) for z in ('site','label','chain','bit')] + [
        ('edge',arity('site','label','site',UNIVERSE))]

def expected_cut_path():
    def read(i):
        return app('read',i)
    def grade(c):
        return app('grade',c)
    def add(u,v):
        return app('add',u,v)
    def same(a,b):
        return substitution('bit',a,b)
    link = [('i','site'),('a','label'),('j','site')]
    visit = app('edge','i','a','j')
    family = arity('site','chain',{'Universe':{'Concrete':1}})
    step = quantify(link+[('c','chain')],arity(visit,app('M','i','c'),
                    app('M','j',app('append','c','a'))))
    walk = pi('M',family,arity(step,app('M','x','empty'),app('M','y','total')))
    base = same(grade('empty'),add(read('x'),read('x')))
    advance = quantify([('c','chain'),('a','label')],
        same(grade(app('append','c','a')),add(grade('c'),app('mark','a'))))
    observed = quantify(link+[('p',arrow('bit',UNIVERSE))],
        arity(visit,app('p',app('mark','a')),app('p',add(read('i'),read('j')))))
    cancel = quantify([(z,'bit') for z in 'uvw'],
        same(add(add('u','v'),add('v','w')),add('u','w')))
    return telescope(cut_world() + [
        ('append',arity('chain','label','chain')), ('read',arrow('site','bit')),
        ('mark',arrow('label','bit')), ('grade',arrow('chain','bit')),
        ('add',arity('bit','bit','bit')), ('empty','chain'), ('x','site'), ('y','site'),
        ('total','chain'), ('walk',walk), ('base',base), ('advance',advance),
        ('observed',observed), ('cancel',cancel)], ('id','bit',grade('total'),add(read('x'),read('y'))))

def expected_cut_from_cycles():
    def eq(a,b):
        return ('id','bit',a,b)
    def add(a,b):
        return app('add',a,b)
    def grade(c):
        return app('grade',c)
    def root(x):
        return app('root_path',x)
    close = quantify([('i','site'),('b','label'),('j','site')],
        arrow(app('edge','i','b','j'),app('cycle',app('join',
              app('join',root('i'),app('unit','b')),root('j')))))
    null = pi('c','chain',arrow(app('cycle','c'),eq(grade('c'),'zero')))
    additive = quantify([('c','chain'),('d','chain')],substitution('bit',
        grade(app('join','c','d')),add(grade('c'),grade('d'))))
    cancel = quantify([(z,'bit') for z in 'uvw'],
        arrow(eq(add(add('u','v'),'w'),'zero'),eq(add('u','w'),'v')))
    return telescope(cut_world() + [
        ('root_path',arrow('site','chain')), ('unit',arrow('label','chain')),
        ('join',arity('chain','chain','chain')), ('cycle',arrow('chain',UNIVERSE)),
        ('grade',arrow('chain','bit')), ('add',arity('bit','bit','bit')), ('zero','bit'),
        ('x','site'), ('a','label'), ('y','site'), ('link',app('edge','x','a','y')),
        ('close',close), ('null',null), ('additive',additive), ('cancel',cancel)],
        eq(add(grade(root('x')),grade(root('y'))),grade(app('unit','a'))))

def expected_cut_block():
    go = lambda x: app('go','a',x)
    shift = lambda x: app('shift',x)
    prop = arrow('site',UNIVERSE)
    bind = [('a','key'),('x','site')]
    step = lambda f: quantify(bind,arrow(app(f,'x'),app(f,go('x'))))
    generate = pi('Q',prop,arity(app('Q','origin'),step('Q'),app('Q','end')))
    commute = quantify(bind,substitution('site',go(shift('x')),shift(go('x'))))
    return telescope([('site',UNIVERSE),('key',UNIVERSE),
        ('go',arity('key','site','site')),('shift',arrow('site','site')),
        ('origin','site'),('end','site'),('inside',prop),('generate',generate),
        ('commute',commute),('seed',app('inside',shift('origin'))),
        ('closed',step('inside'))],app('inside',shift('end')))

def expected_cut_idle():
    a = lambda x: app('go','a',x)
    b = lambda x: app('go','b',x)
    return telescope([('site',UNIVERSE),('key',UNIVERSE),
        ('go',arity('key','site','site')),('x','site'),('a','key'),('b','key'),
        ('fixed',substitution('site','x',a('x'))),
        ('swap',substitution('site',b(a('x')),a(b('x'))))],
        ('id','site',b('x'),a(b('x'))))

def expected_cut_edge(name):
    """One signature for edge lemmas and their use as premises downstream."""
    def ids(sites, labels):
        return [(z,'site') for z in sites] + [(z,'label') for z in labels]
    def e(i,a,j):
        return app('e',i,a,j)
    def test(t):
        return arrow(t,UNIVERSE)
    def miss(i,a):
        return quantify([('z','site'),('R',UNIVERSE)],arrow(e(i,a,'z'),'R'))
    def clause(variables,*body):
        return quantify(variables,arity(*body))
    def prove(inputs,statement):
        return telescope([('site',UNIVERSE),('label',UNIVERSE),
                          ('e',arity('site','label','site',UNIVERSE))]+inputs,statement)
    reach = ('reach',clause(ids('ij','')+[('R',UNIVERSE)],
        arrow(substitution('site','i','j'),'R'),pi('a','label',arrow(e('i','a','j'),'R')),'R'))
    two = ('two',clause(ids('ij','ab')+[('p',test('label'))],
        e('i','a','j'),e('j','b','i'),app('p','b'),app('p','a')))
    reverse = ('reverse',clause([('i','site'),('a','label'),('j','site')],
        e('i','a','j'),e('j','a','i')))
    unique = ('unique',clause([('i','site'),('a','label'),('j','site'),('k','site'),('p',test('site'))],
        e('i','a','j'),e('i','a','k'),app('p','j'),app('p','k')))
    moves = ('moves',clause(ids('i','a')+[('R',UNIVERSE)],e('i','a','i'),'R'))
    four = ('four',clause(ids('ijkl','abc')+[('p',test('label'))],
        e('i','a','j'),e('j','b','k'),e('k','a','l'),e('l','c','i'),app('p','c'),app('p','b')))
    sandwich = ('sandwich',clause(ids('ijkl','ab'),
        e('i','a','j'),e('j','b','k'),e('k','a','l'),e('i','b','l')))
    transfer = ('transfer',clause(ids('ijk','ab'),
        e('i','a','k'),e('i','b','j'),miss('k','b'),miss('j','a')))
    row = ('row',clause(ids('i','ab')+[('p',test('label'))],
        miss('i','a'),miss('i','b'),app('p','a'),app('p','b')))
    if name=='reverse':
        return prove([reach,two,('x','site'),('r','label'),('y','site'),
            ('xy',e('x','r','y'))],e('y','r','x'))
    if name=='sandwich':
        return prove([reach,reverse,unique,moves,four]+ids('uxyv','rq')+[
            ('ux',e('u','r','x')), ('xy',e('x','q','y')), ('yv',e('y','r','v'))],e('u','q','v'))
    if name=='square':
        return prove([reverse,sandwich]+ids('xywu','rq')+[
            ('xy',e('x','r','y')), ('yu',e('y','q','u')), ('xw',e('x','q','w'))],e('w','r','u'))
    if name=='refusal':
        return prove([reverse,sandwich]+ids('xyu','rq')+[
            ('xu',e('x','r','u')), ('xy',e('x','q','y')), ('blocked',miss('u','q'))],miss('y','r'))
    if name=='internal':
        inside = lambda x: app('inside',x)
        closed = ('closed',clause(ids('ijk','a'),
            inside('i'),inside('j'),miss('j','a'),e('i','a','k'),inside('k')))
        return prove([reach,transfer,('inside',test('site')),closed]+ids('xyu','q')+[
            ('start',inside('x')),('finish',inside('y')),('xy',e('x','q','y')),
            ('blocked',miss('u','q'))],inside('u'))
    if name=='single':
        return prove([reach,unique,transfer,row]+ids('xy','q')+[
            ('xy',e('x','q','y')), ('u','site'), ('v','site'),
            ('miss_u',miss('u','q')), ('miss_v',miss('v','q'))],('id','site','u','v'))
    raise ValueError(name)

def expected_cut_meeting():
    def hit(x):
        return app('hit',x)
    def miss(x):
        return pi('R',UNIVERSE,arrow(hit(x),'R'))
    last = app('go','k','l')
    three = pi('p',arrow('site',UNIVERSE),
               arity(app('p','k'),app('p','l'),app('p',last),app('p','w')))
    meet = pi('R',UNIVERSE,arrow(pi('w','site',arity(hit('w'),three,'R')),'R'))
    return telescope([('site',UNIVERSE), ('go',arity('site','site','site')),
        ('hit',arrow('site',UNIVERSE)), ('k','site'), ('l','site'),
        ('miss_k',miss('k')), ('miss_l',miss('l')), ('meet',meet)],hit(last))

def expected_growth(name):
    def var(names, carrier='site'):
        return [(x,carrier) for x in names]
    def mul(x,y):
        return app('go',x,y)
    def old(x):
        return app('W',x)
    def new(x):
        return app('V',x)
    def edge(x,a,y):
        return app('e',x,a,y)
    def negate(claim):
        return pi('R',UNIVERSE,arrow(claim,'R'))
    def equal(x,y):
        return substitution('site',x,y)
    def square(label):
        return ('square',quantify(var('ijkl') + var('ab',label),arity(
            edge('i','a','j'),edge('j','b','l'),edge('i','b','k'),edge('k','a','l'))))
    if name == 'carry':
        pair = arity('site','site',UNIVERSE)
        step = quantify(var('ijkl') + var('b','label'),arity(app('Q','i','j'),
            edge('i','b','k'),edge('j','b','l'),app('Q','k','l')))
        path = pi('Q',pair,arity(app('Q','x','y'),step,app('Q','z','w')))
        return telescope([('site',UNIVERSE),('label',UNIVERSE),
            ('e',arity('site','label','site',UNIVERSE)),square('label')]
            + var('xyzw') + [('r','label'),('initial',edge('x','r','y')),('path',path)],
            edge('z','r','w'))
    world = [('site',UNIVERSE),('go',arity('site','site','site'))]
    pred = arrow('site',UNIVERSE)
    undo = ('undo',quantify(var('ab'),equal(mul('a',mul('a','b')),'b')))
    fresh = ('fresh',negate(old('u')))
    W = ('W',pred)
    closed = ('closed',quantify(var('ij'),arity(old('i'),old('j'),old(mul('i','j')))))
    shifted = mul('u','x')
    if name == 'disjoint':
        swap = ('swap',quantify(var('ab'),equal(mul('a','b'),mul('b','a'))))
        return telescope(world+[undo,swap,W,closed]+var('ux')+[fresh,('old',old('x'))],
                         negate(old(shifted)))
    if name == 'avoids':
        fixed = ('fixed',pi('a','site',equal(mul('a','a'),'a')))
        return telescope(world+[undo,fixed,W]+var('ux')+[fresh,('old',old('x'))],
                         negate(equal(shifted,'u')))
    if name == 'injective':
        return telescope(world+[undo]+var('uxy')+[('same',equal(shifted,mul('u','y')))],
                         ('id','site','x','y'))
    if name in ('least','exchange'):
        member = pi('p',pred,arity(pi('i','site',arrow(old('i'),app('p','i'))),
            app('p','u'),pi('j','site',arrow(old('j'),app('p',mul('u','j')))),app('p','z')))
        extension = ('extend',pi('i','site',arrow(old('i'),new('i'))))
        close_v = ('closed',quantify(var('ij'),arity(new('i'),new('j'),new(mul('i','j')))))
        if name == 'exchange':
            swap = ('swap',quantify(var('ab'),equal(mul('a','b'),mul('b','a'))))
            return telescope(world+[undo,swap,W]+var('uz')+[('member',member),
                ('outside',negate(old('z'))),('V',pred),extension,('seed',new('z')),close_v],new('u'))
        return telescope(world+[W]+var('uz')+[('member',member),('V',pred),
            extension,('seed',new('u')),close_v],new('z'))
    step = quantify(var('ij'),arrow(negate(equal('i','j')),edge('i','j',mul('j','i'))))
    world += [('e',arity('site','site','site',UNIVERSE)),W,closed,('step',step),square('site')]
    inputs = var('uxy') + [fresh,('hx',old('x')),('hy',old('y'))]
    if name == 'mixed':
        value = quantify(var('ija'),arrow(edge('i','a','j'),('id','site',mul('a','i'),'j')))
        return telescope(world+[('value',value)]+inputs+[('apart',negate(equal('y','x')))],
            ('id','site',mul('x',mul('u','y')),mul('u',mul('x','y'))))
    if name == 'pair':
        addr = quantify(var('ija')+[('p',pred)],arity(edge('i','a','j'),
            app('p','a'),app('p',mul('i','j'))))
        return telescope(world+[('address',addr)]+inputs+[('a','site'),('link',edge('x','a','y'))],
            old(mul(shifted,mul('u','y'))))
    raise ValueError(name)

def expected_innovation(name):
    # Independent Pi types. A slot is indexed by its operation, and a proof
    # of activity is always required before asking for the child at that slot.
    def neg(t):
        return pi('void',UNIVERSE,arrow(t,'void'))
    def W(x):
        return app('W',x)
    def go(i,j):
        return app('go',i,j)
    pred = arrow('site',UNIVERSE)
    ordinary = [('go',arity('site','site','site'))]
    slots = app('slots','o')
    inputs = arrow(slots,'site')
    op = [('o','op'),('b',inputs)]
    ok = app('allow','o','b')
    live = app('used','o','k')
    arg = app('b','k')
    out = app('emit','o','b')
    signature = [('op',UNIVERSE),('slots',arrow('op',UNIVERSE)),
        ('used',pi('o','op',arrow(slots,UNIVERSE))),
        ('allow',pi('o','op',arrow(inputs,UNIVERSE))),
        ('emit',pi('o','op',arrow(inputs,'site')))]
    def children(p):
        return pi('k',slots,arrow(live,app(p,arg)))
    def primitive(p):
        return quantify(op,arity(ok,children(p),app(p,out)))
    pair = [('i','site'),('j','site')]
    def action(p):
        return quantify(pair,arity(app(p,'i'),app(p,'j'),app(p,go('i','j'))))
    if name in ('closed','first','escape'):
        world = [('site',UNIVERSE)] + ordinary + signature + [('W',pred),('closed',action('W'))]
        if name == 'first':
            by_action = quantify(pair,arity(W('i'),W('j'),substitution('site',go('i','j'),'z'),'T'))
            def by_primitive(t):
                return quantify(op,arity(ok,children('W'),substitution('site',out,'z'),t))
            step = pi('T',UNIVERSE,arity(arrow(W('z'),'T'),by_action,by_primitive('T'),'T'))
            return telescope(world+[('z','site'),('step',step),('outside',neg(W('z'))),
                ('R',UNIVERSE),('witness',by_primitive('R'))],'R')
        leaf = pi('i','site',arrow(W('i'),app('P','i')))
        fold = pi('P',pred,arity(leaf,action('P'),primitive('P'),app('P','z')))
        term = [('z','site'),('term',fold)]
        if name == 'closed':
            return telescope(world+[('preserve',primitive('W'))]+term,W('z'))
        child = pi('k',slots,arity(live,arrow(W(arg),'T'),'T'))
        visit = quantify(op+[('T',UNIVERSE)],arity(ok,child,arrow(children('W'),'T'),'T'))
        decide = quantify(op+[('T',UNIVERSE)],arity(ok,arrow(W(out),'T'),arrow(neg(W(out)),'T'),'T'))
        witness = quantify(op,arity(ok,children('W'),neg(W(out)),'R'))
        return telescope(world+term+[('outside',neg(W('z'))),('visit',visit),('decide',decide),
            ('R',UNIVERSE),('witness',witness)],'R')
    def moved(x):
        return app('shift','g',x)
    def fixed(x):
        return pi('g','sym',substitution('site',moved(x),x))
    def same(c):
        return quantify([('k',slots),('q',pred)],arity(live,app('q',moved(arg)),app('q',app(c,'k'))))
    equiv = quantify([('g','sym')]+op+[('c',inputs),('p',pred)],
        arity(ok,app('allow','o','c'),same('c'),app('p',moved(out)),app('p',app('emit','o','c'))))
    world = [('site',UNIVERSE)] + signature + [('sym',UNIVERSE),
        ('shift',arity('sym','site','site')),('equiv',equiv)]
    allowed = op+[('ok',ok)]
    if name == 'fixed':
        return telescope(world+[('g','sym')]+allowed+[('stable',same('b'))],
            substitution('site',moved(out),out))
    world += [('W',pred)]
    if name == 'obstruction':
        excluded = quantify([('x','site'),('T',UNIVERSE)],arity(neg(W('x')),fixed('x'),'T'))
        return telescope(world+[('excluded',excluded)]+allowed+
            [('fixed',pi('g','sym',same('b'))),('R',UNIVERSE),('outside',neg(W(out)))],'R')
    if name == 'barrier':
        stable = quantify([('g','sym'),('x','site'),('q',pred)],
            arity(W('x'),app('q',moved('x')),app('q','x')))
        detect = pi('x','site',arrow(fixed('x'),W('x')))
        return telescope(world+[('stable',stable),('detect',detect)]+allowed+
            [('old',children('W'))],W(out))
    raise ValueError(name)

def expected_demand(name):
    # All displacements in a test refer to a single applied object. Raw
    # responses and equality of indices are deliberately different types.
    def neg(t):
        return pi('T',UNIVERSE,arrow(t,'T'))
    def W(x):
        return app('W',x)
    def rep(x):
        return app('rep',x)
    def same(a,b):
        return app('same',a,b)
    def run(a,b):
        return app('run',a,b)
    def still(a,x):
        return same(run(a,rep(x)),rep(x))
    def success(i):
        return quantify([('k','site'),('T',UNIVERSE)],arity(W('k'),still(rep(i),'k'),'T'))
    def equal(x,y):
        return substitution('site',x,y)
    world = [('site',UNIVERSE),('obj',UNIVERSE),('rep',arrow('site','obj')),
        ('run',arity('obj','obj','obj')),('same',arity('obj','obj',UNIVERSE)),
        ('W',arrow('site',UNIVERSE)),('cal',pi('x','site',arrow(W('x'),still(rep('x'),'x'))))]
    if name == 'outside':
        return telescope(world+[('u','site'),('pass',success('u'))],neg(W('u')))
    objects = [(s,'obj') for s in 'abc']
    if name == 'issue':
        compose = quantify(objects,arity(same('a','b'),same('b','c'),same('a','c')))
        cong = quantify(objects,arrow(same('a','b'),same(run('a','c'),run('b','c'))))
        # A-9 and the two laws of the particular question are separate.
        rich = quantify([('c','conf'),('T',UNIVERSE)],arity(app('adm','c'),
            pi('a','obj',arrow(app('sat','a','c'),'T')),'T'))
        sat = app('sat','a','q')
        represents = same('a',rep('u'))
        locate = quantify([('a','obj'),('T',UNIVERSE)],arity(sat,
            pi('u','site',arrow(represents,'T')),'T'))
        shift = quantify([('a','obj'),('x','site'),('T',UNIVERSE)],
            arity(sat,W('x'),still('a','x'),'T'))
        answer = quantify([('a','obj'),('u','site')],
            arity(sat,represents,success('u'),neg(W('u')),'R'))
        return telescope(world+[('compose',compose),('congruent',cong),('conf',UNIVERSE),
            ('adm',arrow('conf',UNIVERSE)),('sat',arity('obj','conf',UNIVERSE)),
            ('rich',rich),('q','conf'),('admitted',app('adm','q')),('locate',locate),
            ('shift',shift),('R',UNIVERSE),('answer',answer)],'R')
    if name in ('pass','more'):
        join = quantify(objects,arity(same('a','c'),same('b','c'),same('a','b')))
        reflect = quantify([(s,'site') for s in 'ijk'],arrow(
            same(run(rep('i'),rep('k')),run(rep('j'),rep('k'))),same(rep('i'),rep('j'))))
        distinct = quantify([('i','site'),('j','site'),('p',arrow('site',UNIVERSE))],
            arity(same(rep('i'),rep('j')),app('p','i'),app('p','j')))
        world += [('join',join),('reflect',reflect),('distinct',distinct)]
        if name == 'pass':
            return telescope(world+[('u','site'),('outside',neg(W('u')))],success('u'))
    def go(i,j):
        return app('go',i,j)
    undo = quantify([('i','site'),('j','site')],equal(go('i',go('i','j')),'j'))
    world += [('go',arity('site','site','site')),('x','site'),('y','site'),('undo',undo)]
    # y lies in W, equals x or equals x*j for some j in W.
    member = pi('s',UNIVERSE,arity(arrow(W('y'),'s'),arrow(equal('x','y'),'s'),
        pi('j','site',arity(W('j'),equal(go('x','j'),'y'),'s')),'s'))
    triple = [('apart',neg(equal('x','y'))),('px',success('x')),('py',success('y')),
              ('pxy',success(go('x','y')))]
    extra = [('fresh',neg(W('x'))),('extra',neg(member))]
    if name == 'triple':
        return telescope(world+triple+[('R',UNIVERSE),('finish',quantify(extra,'R'))],'R')
    if name == 'more':
        return telescope(world+extra+[('R',UNIVERSE),('finish',quantify(triple,'R'))],'R')
    raise ValueError(name)

def expected_trace(name):
    # Exact outcomes are classes. A row is equality under substitution
    # in arbitrary predicates. An anchor is an actual member of idx.
    def go(u,x):
        return app('go',u,x)
    def eq(x,y):
        return substitution('site',x,y)
    def W(z):
        return app('W',z)
    def row(actor,index):
        return eq(go(actor,app('x',index)),app('y',index))
    world = [('site',UNIVERSE),('go',arity('site','site','site'))]
    ab = [('a','site'),('b','site')]
    laws = [('undo',quantify(ab,eq(go('a',go('a','b')),'b'))),
            ('swap',quantify(ab,eq(go('a','b'),go('b','a'))))]
    if name in ('actor','returns','glue','admit'):
        world += laws
    if name in ('returns','stays'):
        world += [('W',arrow('site',UNIVERSE)),
                  ('closed',quantify(ab,arity(W('a'),W('b'),W(go('a','b')))))]
    if name in ('actor','returns','stays'):
        world += [('x','site'),('y','site'),('u','site'),('row',eq(go('u','x'),'y'))]
        if name == 'actor':
            return telescope(world,('id','site',go('x','y'),'u'))
        observed,conclude = ('u','y') if name == 'stays' else ('y','u')
        return telescope(world+[('inside',W('x')),('known',W(observed))],W(conclude))

    def pair(i,j,t):
        return pi('v','site',arity(row('v',i),row('v',j),t))
    def every(u):
        return pi('k','idx',row(u,'k'))
    inputs = [('idx',UNIVERSE),('x',arrow('idx','site'))]
    records = inputs + [('y',arrow('idx','site'))]
    if name in ('glue','admit'):
        anchored = quantify([('i','idx'),('T',UNIVERSE)],arrow(pair('a','i','T'),'T'))
        world += records + [('a','idx'),('pairs',anchored)]
        if name == 'glue':
            witness = go(app('x','a'),app('y','a'))
            return telescope(world,every(witness))
        return telescope(world+[('conf',UNIVERSE),('adm',arrow('conf',UNIVERSE)),('q','conf'),
            ('complete',pi('u','site',arrow(every('u'),app('adm','q'))))],app('adm','q'))
    two = [('i','idx'),('j','idx'),('R',UNIVERSE),('pair',pair('i','j','R'))]
    if name == 'restrict':
        return telescope(world+records+[('u','site'),('allRows',every('u'))]+two,'R')

    # The raw realization of q and its observed actor are separate witnesses.
    rich = quantify([('c','conf'),('T',UNIVERSE)],arity(app('adm','c'),
        pi('b','obj',arrow(app('sat','b','c'),'T')),'T'))
    sat = app('sat','b','q')
    names = app('names','b','u')
    locate = quantify([('b','obj'),('T',UNIVERSE)],arity(sat,
        pi('u','site',arrow(names,'T')),'T'))
    source = [('obj',UNIVERSE),('conf',UNIVERSE),('adm',arrow('conf',UNIVERSE)),
              ('sat',arity('obj','conf',UNIVERSE)),('rich',rich),('q','conf'),
              ('admitted',app('adm','q')),('names',arity('obj','site',UNIVERSE)),
              ('locate',locate)]
    bu = [('b','obj'),('u','site')]
    if name == 'pairs':
        sound = quantify(bu+[('k','idx'),('p',arrow('site',UNIVERSE))],arity(sat,names,
            app('p',go('u',app('x','k'))),app('p',app('y','k'))))
        return telescope(world+records+source+[('sound',sound)]+two,'R')
    if name == 'lift':
        def image(z):
            return app('embed',z)
        def observable(u,x):
            return app('act',image(u),image(x))
        preserve = quantify([('u','site'),('x','site')],
            substitution('big',image(go('u','x')),observable('u','x')))
        models = [('big',UNIVERSE),('act',arity('big','big','big')),('embed',arrow('site','big')),
                  ('preserve',preserve)]
        carry = quantify([('i','idx'),('z','site')],arrow(app('good','i','z'),
            app('accept','i',image('z'))))
        tests = [('good',arity('idx','site',UNIVERSE)),('accept',arity('idx','big',UNIVERSE)),
                 ('carry',carry)]
        sound = quantify(bu+[('i','idx')],arity(sat,names,app('good','i',go('u',app('x','i')))))
        valid = quantify([('i','idx'),('z','big')],arrow(
            substitution('big',observable('u',app('x','i')),'z'),app('accept','i','z')))
        answer = pi('u','site',arrow(valid,'R'))
        return telescope(world+models+inputs+tests+source+
            [('sound',sound),('R',UNIVERSE),('answer',answer)],'R')
    raise ValueError(name)

def expected_symbolic(name):
    # R in the term eliminator relates paired evaluations, not syntax.
    def ids(seq,t):
        return [(u,t) for u in seq]
    def pred(t):
        return arrow(t,UNIVERSE)
    def result(t):
        return arity(t,t,UNIVERSE)
    def e(a):
        return app('e',a)
    def pair(A,B):
        return pi('T',UNIVERSE,arrow(arity(A,B,'T'),'T'))
    if name == 'neg':
        return telescope(ids('AB',UNIVERSE)+[('rev',arrow('B','A')),
            ('no',pi('R',UNIVERSE,arrow('A','R'))),('T',UNIVERSE),('b','B')],'T')
    if name == 'both':
        return telescope(ids('ABCD',UNIVERSE)+[('l',arrow('A','C')),('r',arrow('B','D')),
            ('pair',pair('A','B')),('R',UNIVERSE),('emit',arity('C','D','R'))],'R')
    types = ids('XY',UNIVERSE)
    embedding = [('e',arrow('X','Y'))]
    if name == 'run':
        def q(a,b):
            return app('q',a,b)
        def same(a,b):
            return app('same',a,b)
        m = app('m','a','b')
        v = app('v','i')
        allowed = app('allowed','i')
        congr = quantify(ids('abcd','Y'),arity(same('a','c'),same('b','d'),same(q('a','b'),q('c','d'))))
        keep = quantify(ids('ab','X'),substitution('Y',q(e('a'),e('b')),e(m)))
        seed = pi('i','leaf',arrow(allowed,same(e(v),e(v))))
        base = pi('i','leaf',arrow(allowed,app('R',v,e(v))))
        step = quantify(ids('ab','X')+ids('cd','Y'),arity(app('R','a','c'),app('R','b','d'),
            app('R',m,q('c','d'))))
        fold = pi('R',arity('X','Y',UNIVERSE),arity(base,step,app('R','x','y')))
        return telescope(types+[('m',arity('X','X','X')),('q',arity('Y','Y','Y'))]+embedding+
            [('same',result('Y')),('congr',congr),('keep',keep),('leaf',UNIVERSE),
             ('v',arrow('leaf','X')),('allowed',pred('leaf')),('seed',seed),
             ('x','X'),('y','Y'),('fold',fold)],same(e('x'),'y'))
    if name in ('forward','reflect'):
        def t(a,b):
            return app('t',a,b)
        def direction(a,b):
            return (a,b) if name == 'forward' else (b,a)
        left,right = direction(t('a','b'),t('c','d'))
        transport = quantify(ids('abcd','Y'),arity(left,t('a','c'),t('b','d'),right))
        move = quantify(ids('ab','X'),arrow(*direction(app('s','a','b'),t(e('a'),e('b')))))
        source,target = direction(app('s','x','y'),t('u','v'))
        return telescope(types+embedding+[('s',result('X')),('t',result('Y')),('transport',transport),
            ('move',move)]+ids('xy','X')+ids('uv','Y')+[('left',t(e('x'),'u')),
            ('right',t(e('y'),'v')),('test',source)],target)
    world = types+embedding+[('extra',pred('Y')),('room',UNIVERSE),('old',pred('X')),
        ('tip',UNIVERSE),('actual',pred('Y'))]
    old,actual,out = app('old','a'),app('actual','z'),app('extra','z')
    def inside(r):
        return pi('a','X',arrow(old,r))
    if name == 'sound':
        known = pi('a','X',arrow(old,app('actual',e('a'))))
        extend = pi('z','Y',arity(out,'tip',actual))
        space = pi('T',UNIVERSE,arity('room',pi('z','Y',arrow(out,'T')),'T'))
        branch = pi('T',UNIVERSE,arity(inside('T'),arity('room','tip','T'),'T'))
        emit = pi('z','Y',arrow(actual,'R'))
        return telescope(world+[('known',known),('extend',extend),('space',space),
            ('branch',branch),('R',UNIVERSE),('emit',emit)],'R')
    if name == 'complete':
        known = pi('a','X',arrow(app('actual',e('a')),old))
        extend = pi('z','Y',arity(out,actual,'tip'))
        space = pi('z','Y',arrow(out,'room'))
        split = pi('T',UNIVERSE,arity(pi('a','X',arrow(substitution('Y','z',e('a')),'T')),
            arrow(out,'T'),'T'))
        return telescope(world+[('known',known),('extend',extend),('space',space),('z','Y'),
            ('split',split),('witness',actual),('R',UNIVERSE),('inside',inside('R')),
            ('outside',arity('room','tip','R'))],'R')
    raise ValueError(name)

def expected_memory(name):
    # Build shared conclusions once. The transport proved by step and the
    # uniformity proved by outside and return reappear as exact hypotheses.
    def points(names):
        return [(n,'X') for n in names]
    def neg(t):
        return pi('void',UNIVERSE,arrow(t,'void'))
    def ne(i,j):
        return neg(substitution('X',i,j))
    def m(i,j):
        return app('m',i,j)
    def W(i):
        return app('W',i)
    def e(i):
        return app('e',i)
    def same(i,j):
        return substitution('A',e(i),e(j))
    def test(i):
        return app('p',e(i))
    def split(i):
        return pi('T',UNIVERSE,arity(arrow(W(i),'T'),arrow(neg(W(i)),'T'),'T'))
    def closed(stage):
        return quantify(points('ij'),arity(app(stage,'i'),app(stage,'j'),app(stage,m('i','j'))))
    base = [('X',UNIVERSE)]
    action = base+[('m',arity('X','X','X'))]
    stage = [('W',arrow('X',UNIVERSE))]
    reading = [('A',UNIVERSE),('e',arrow('X','A'))]
    pred = [('p',arrow('A',UNIVERSE))]
    carry = quantify(points('uij')+pred,arity(ne('u','i'),ne('u','j'),same('i','j'),
        test(m('u','i')),test(m('u','j'))))
    if name == 'step':
        update = quantify(points('ui')+pred,arity(ne('u','i'),test(m('u','i')),
            app('p',app('next','u',e('i')))))
        return telescope(action+reading+[('next',arity('X','A','A')),('update',update)],carry)

    def uniform(side):
        return quantify(points('ij')+pred,arity(side('i'),side('j'),test('i'),test('j')))
    inside = uniform(W)
    outside = uniform(lambda i: neg(W(i)))
    if name == 'outside':
        image = app('g','k','i')
        send = pi('k','G',arrow(substitution('X',image,'j'),'T'))
        transit = quantify(points('ij')+[('T',UNIVERSE)],arity(neg(W('i')),neg(W('j')),send,'T'))
        invariant = quantify([('k','G'),('i','X')],same('i',image))
        return telescope(base+stage+reading+[('G',UNIVERSE),('g',arity('G','X','X')),
            ('transit',transit),('invariant',invariant)],outside)
    if name == 'split':
        return telescope(base+stage+reading+[('inside',inside),('outside',outside),
            ('decide',pi('i','X',split('i')))]+points('bc')+[('diff',neg(same('b','c')))]+
            points('ax')+[('old',W('a')),('fresh',neg(W('x')))],neg(same('a','x')))

    twice = m('i',m('i','j'))
    inverse = ('j',twice) if name in ('separate','collapse') else (twice,'j')
    laws = [('involution',quantify(points('ij'),substitution('X',*inverse))),
            ('swap',quantify(points('ij'),substitution('X',m('i','j'),m('j','i')))),
            ('fixed',pi('i','X',substitution('X',m('i','i'),'i')))]
    readout = [('read',arrow('A',UNIVERSE)),
               ('encode',pi('i','X',arrow(W('i'),app('read',e('i'))))),
               ('decode',pi('i','X',arrow(app('read',e('i')),W('i'))))]
    if name == 'stop':
        # The candidate u is fixed. The only predictor obligations concern
        # successful returns from m(u,i) where i belongs to the current S.
        current = [('S',arrow('X',UNIVERSE)),('closed',closed('S'))]+stage+[
            ('subset',pi('i','X',arrow(W('i'),app('S','i'))))]
        new = m('u','i')
        update = quantify(points('i')+pred,arity(app('S','i'),ne('u',new),
            test(m('u',new)),app('p',app('next',e(new)))))
        return telescope(action+laws+current+reading+readout+[('outside',outside)]+points('ab')+[
            ('old',W('a')),('current',app('S','b')),('other',neg(W('b'))),('u','X'),
            ('fresh',neg(app('S','u'))),('next',arrow('A','A')),('update',update),('R',UNIVERSE)],'R')
    machine = stage+[('closed',closed('W'))]+reading+[('carry',carry)]
    if name == 'return':
        return telescope(action+laws+machine+[('outside',outside),('u','X'),('fresh',neg(W('u')))],inside)

    # Parallel applies only to three pairwise distinct points.
    parallel = quantify(points('uij')+[('p',arrow('X',UNIVERSE))],arity(ne('u','i'),ne('u','j'),
        ne('i','j'),app('p',m(m('u','i'),m('u','j'))),app('p',m('i','j'))))
    world = action+laws+[('parallel',parallel)]+machine
    independent = [('diff',ne('x','y')),('apart',neg(W(m('x','y'))))]
    if name == 'separate':
        return telescope(world+readout+points('axy')+[('old',W('a')),('fresh',neg(W('x')))]+
            independent,neg(same('x','y')))
    if name == 'collapse':
        return telescope(world+[('outside',outside)]+points('xy')+[('fx',neg(W('x'))),
            ('fy',neg(W('y')))]+independent+[('z','X'),('split',split('z'))],same('z','x'))
    raise ValueError(name)

def expected_private(name):
    # Shared formulas link the conclusions to the exact premises used
    # downstream. Witnesses are continuation-encoded existentials.
    def vars_of(names, carrier='X'):
        return [(z,carrier) for z in names]
    def neg(t):
        return pi('void',UNIVERSE,arrow(t,'void'))
    def decision(carrier):
        eq = substitution(carrier,'i','j')
        return quantify(vars_of('ij',carrier)+[('T',UNIVERSE)],
            arity(arrow(eq,'T'),arrow(neg(eq),'T'),'T'))
    def m(i,j):
        return app('m',i,j)
    def run(w,i):
        return app('run',w,i)
    def h(i):
        return app('h',i)
    def eq(i,j):
        return substitution('X',i,j)
    def different(i,j):
        return neg(substitution('B',h(i),h(j)))
    def outside(i):
        return neg(app('S',i))
    base = [('X',UNIVERSE)]
    action = base+[('m',arity('X','X','X'))]
    reading = [('B',UNIVERSE),('h',arrow('X','B'))]
    run_function = ('run',arity('W','X','X'))
    runs = [('W',UNIVERSE),run_function]
    undo = quantify(vars_of('ui'),eq(m('u',m('u','i')),'i'))
    cancel = quantify(vars_of('uij'),arrow(eq(m('u','i'),m('u','j')),eq('i','j')))
    reversible = action+[('undo',undo)]
    if name == 'cancel':
        return telescope(reversible,cancel)
    if name == 'restore':
        last = m('u',m('v',m('v',m('u','x'))))
        return telescope(reversible+vars_of('uvx'),eq(last,'x'))

    big = {'Universe':{'Concrete':1}}
    injective = quantify([('w','W')]+vars_of('ij'),
        arrow(eq(run('w','i'),run('w','j')),eq('i','j')))
    if name == 'injective':
        extend = app('snoc','w','u')
        step = quantify([('w','W')]+vars_of('ui'),eq(run(extend,'i'),m('u',run('w','i'))))
        induction = quantify([('v','W'),('M',arrow('W',big))],arity(app('M','empty'),
            quantify([('w','W'),('u','X')],arrow(app('M','w'),app('M',extend))),app('M','v')))
        return telescope(action+[('cancel',cancel),('W',UNIVERSE),('empty','W'),
            ('snoc',arity('W','X','W')),run_function,('base',pi('i','X',eq(run('empty','i'),'i'))),
            ('step',step),('words',induction)],injective)

    # For a varying reading obtain a contrast with any specified point,
    # steer to that pair of reports, and package a single separating word.
    contrast = quantify([('i','X'),('T',UNIVERSE)],
        arrow(pi('z','X',arrow(different('z','i'),'T')),'T'))
    if name == 'contrast':
        return telescope(base+reading+vars_of('ab')+[('varies',different('a','b')),
            ('decide',decision('B'))],contrast)
    fixed = pi('i','X',eq(m('i','i'),'i'))
    def apart(i,j):
        return neg(eq(i,j))
    def twice(u,v,i):
        return m(v,m(u,i))
    hit = pi('u','X',arity(eq(twice('u','z','i'),'z'),
        eq(twice('u','z','j'),m('i','j')),'R'))
    slide = quantify(vars_of('ijz'),arity(apart('i','j'),apart('z','i'),apart('z',m('i','j')),
        pi('R',UNIVERSE,arrow(hit,'R'))))
    if name == 'slide':
        swap = quantify(vars_of('ij'),eq(m('i','j'),m('j','i')))
        parallel = quantify(vars_of('uij')+[('p',arrow('X',UNIVERSE))],
            arity(apart('u','i'),apart('u','j'),apart('i','j'),
                app('p',m(m('u','i'),m('u','j'))),app('p',m('i','j'))))
        return telescope(reversible+[('swap',swap),('fixed',fixed),('parallel',parallel)],slide)
    local = quantify(vars_of('ij')+[('R',UNIVERSE)],arity(apart('i','j'),
        pi('v','W',arrow(different(run('v','i'),run('v','j')),'R')),'R'))
    if name == 'local':
        first = quantify(vars_of('ui'),eq(run(app('one','u'),'i'),m('u','i')))
        second = quantify(vars_of('uvi'),eq(run(app('two','u','v'),'i'),twice('u','v','i')))
        return telescope(action+[('fixed',fixed),('decide',decision('X')),('slide',slide)]+runs+[
            ('one',arrow('X','W')),('two',arity('X','X','W')),('first',first),('second',second)]+
            reading+[('contrast',contrast)],local)

    # The observation transcript has one reading per prefix. The word in
    # scan is quantified outside the two starts, exactly as in recover.
    def pre(k,w):
        return app('pre',k,w)
    def matching(a,b):
        return quantify([('k','W'),('p',arrow('B',UNIVERSE))],
            arity(pre('k','w'),app('p',a),app('p',b)))
    def at(i):
        return h(run('k',i))
    def mem(l,x,y):
        return app('mem',l,x,y)
    prefixes = [('pre',arity('W','W',UNIVERSE))]
    membership = [('mem',arity('A','X','X',UNIVERSE))]
    separate = quantify(vars_of('xy')+[('T',UNIVERSE)],
        arity(mem('pairs','x','y'),matching(at('x'),at('y')),'T'))
    if name == 'scan':
        joined = app('join','w','v')
        whole = quantify([('w','W'),('T',UNIVERSE)],arrow(arrow(pre('w','w'),'T'),'T'))
        keep = quantify(vars_of('kwv','W'),arrow(pre('k','w'),pre('k',joined)))
        compose = quantify(vars_of('wv','W')+[('i','X')],
            eq(run(joined,'i'),run('v',run('w','i'))))
        prefix_laws = [('whole',whole),('keep',keep),('compose',compose)]
        empty = quantify(vars_of('ij')+[('T',UNIVERSE)],arrow(mem('nil','i','j'),'T'))
        entry = [('l','A')]+vars_of('ij')
        new = app('add','l','i','j')
        cases = quantify(entry+vars_of('xy')+[('Q',arity('X','X',big))],
            arity(mem(new,'x','y'),
                quantify(vars_of('ab'),arrow(mem('l','a','b'),app('Q','a','b'))),
                app('Q','i','j'),app('Q','x','y')))
        step = quantify(entry,arity(apart('i','j'),app('M','l'),app('M',new)))
        build = pi('M',arrow('A',big),arity(app('M','nil'),step,app('M','pairs')))
        return telescope(base+runs+reading+[('empty','W'),('join',arity('W','W','W'))]+
            prefixes+prefix_laws+[('injective',injective),('local',local),('A',UNIVERSE),
                ('nil','A'),('add',arity('A','X','X','A'))]+membership+[
                ('emptyCases',empty),('cases',cases),('pairs','A'),('build',build),
                ('R',UNIVERSE),('finish',pi('w','W',arrow(separate,'R')))],'R')
    if name == 'recover':
        cover = quantify(vars_of('ij')+[('T',UNIVERSE)],arity(arrow(eq('i','j'),'T'),
            arrow(mem('pairs','i','j'),'T'),'T'))
        def result(i):
            return app('report',i,run('w',i))
        return telescope(base+runs+reading+prefixes+[('A',UNIVERSE)]+membership+[
            ('pairs','A'),('cover',cover),('w','W'),('separate',separate),
            ('bits',arrow('W','B'))]+vars_of('xy')+[
            (i+'Valid',matching(at(i),app('bits','k'))) for i in 'xy']+[
            ('Y',UNIVERSE),('report',arity('X','X','Y'))],
            substitution('Y',result('x'),result('y')))

    stage = [('S',arrow('X',UNIVERSE))]
    stays = quantify(vars_of('ui'),arity(app('S','u'),outside('i'),outside(m('u','i'))))
    if name == 'stays':
        closed = quantify(vars_of('ij'),arity(app('S','i'),app('S','j'),app('S',m('i','j'))))
        return telescope(reversible+stage+[('closed',closed)],stays)
    if name == 'adaptive':
        uniform = quantify(vars_of('ij')+[('p',arrow('B',UNIVERSE))],
            arity(outside('i'),outside('j'),app('p',h('i')),app('p',h('j'))))
        allowed = quantify([('a','D'),('b','B'),('T',UNIVERSE)],
            arrow(arrow(app('S',app('act','a','b')),'T'),'T'))
        def moved(a,i):
            return m(app('act',a,h(i)),i)
        def updated(a,i):
            return app('next',a,h(i))
        advance = quantify(vars_of('ij')+vars_of('ab','D'),arrow(app('M','i','j','a','b'),
            app('M',moved('a','i'),moved('b','j'),updated('a','i'),updated('b','j'))))
        path = pi('M',arity('X','X','D','D',big),arity(app('M','x','y','start','start'),
            advance,app('M','z','w','c','d')))
        return telescope(action+stage+[('stays',stays)]+reading+[('uniform',uniform),
            ('D',UNIVERSE),('act',arity('D','B','X')),('next',arity('D','B','D')),
            ('allowed',allowed)]+vars_of('xy')+[('left',outside('x')),('right',outside('y')),
            ('start','D')]+vars_of('zw')+vars_of('cd','D')+[('path',path),
            ('p',arity('D','B',UNIVERSE))],arrow(app('p','c',h('z')),app('p','d',h('w'))))
    # Sparse row. The guard removes U from the first queried line.
    # The target conflict is the disjoint union of A and B.
    def union_elim(result,parts):
        return pi('Y',UNIVERSE,arity(result,*(arrow(i,'Y') for i in parts),'Y'))
    def exclusions(pairs):
        return [(a+b,pi('Y',UNIVERSE,arity(a,b,'Y'))) for a,b in pairs]
    regions = vars_of('CUABLRF',UNIVERSE)
    masks = [('right',union_elim('R','CB')),('target',union_elim('F','AB'))]
    if name == 'row':
        maps = [(a+b,arrow(a,b)) for a,b in ('CL','AL','CR','BR','AF','BF')]
        split = pi('Y',UNIVERSE,arity(arrow('F','Y'),arrow(neg('F'),'Y'),'Y'))
        directions = [arrow('L','R'),arrow('R','L')]
        disagree = pi('Y',UNIVERSE,arity(*directions,'Y'))
        return telescope(regions+[('left',union_elim('L','CUA'))]+masks+maps+
            exclusions(('AC','BC','AB'))+[('moved',neg('U')),('split',split),('T',UNIVERSE),
            ('conflict',arity('F',disagree,'T')),('agreement',arity(neg('F'),*directions,'T'))],'T')
    if name == 'refusal':
        return telescope(regions+[('lu',arrow('U','L'))]+masks+exclusions(('UC','UA','UB'))+[
            ('stop','U'),('T',UNIVERSE),('witness',arity('L',neg('R'),neg('F'),'T'))],'T')
    raise ValueError(name)

def expected_safe_learning(name):
    # The full translated orbit is indexed by output y. Its inverse
    # image m(u,y) must belong to the original candidate set B.
    big = {'Universe':{'Concrete':1}}
    pred = arrow('X',UNIVERSE)
    def xs(names,carrier='X'):
        return [(v,carrier) for v in names]
    def neg(t):
        return pi('F',UNIVERSE,arrow(t,'F'))
    def eq(i,j):
        return substitution('X',i,j)
    def ne(i,j):
        return neg(eq(i,j))
    def m(i,j):
        return app('m',i,j)
    def old(i):
        return app('S',i)
    def out(i):
        return neg(old(i))
    def orbit(i,j):
        return app('O',i,j)
    def full(i,possible):
        return pi('k','X',arrow(orbit(i,'k'),possible('k')))
    def possible(i):
        return app('B',i)
    def success(i):
        return ne('u',i)
    def moved(i):
        return m('u',i)
    def both(i,j):
        return [success(i),success(j)]
    def displace(i,j):
        return orbit(moved(i),moved(j))
    action = [('X',UNIVERSE),('m',arity('X','X','X'))]
    world = action+[('S',pred),('O',arity('X','X',UNIVERSE))]
    twice = moved(moved('i'))
    undo = quantify(xs('ui'),eq(twice,'i'))
    fixed = pi('i','X',eq(m('i','i'),'i'))
    again = quantify(xs('ui'),arrow(success('i'),success(moved('i'))))
    if name == 'return':
        return telescope(action+[('undo',undo),('fixed',fixed)],again)
    if name in ('signal','flat'):
        def same(i,j):
            return app('G',i,j)
        def still(i):
            return same(i,moved(i))
        compare = ('G',arity('X','X',UNIVERSE))
        carry = ('transfer',quantify(xs('uij'),arity(*both('i','j'),still('i'),still('j'))))
        if name == 'signal':
            connect = quantify(xs('ui'),arrow(old('u'),orbit('i',moved('i'))))
            return telescope(world+[compare,carry,('connect',connect)]+xs('uix')+[
                ('old',old('u')),('outside',out('x')),('ok',success('i')),('flip',neg(still('i'))),
                ('B',pred),('colour',pi('j','X',arrow(possible('j'),same('x','j')))),
                ('full',full('x',possible)),('R',UNIVERSE)],'R')
        closed = quantify(xs('ui'),arity(old('u'),old('i'),old(moved('i'))))
        edge = quantify([('u','X'),('T',UNIVERSE)],arity(old('u'),
            pi('i','X',arity(old('i'),success('i'),'T')),'T'))
        flat = quantify(xs('ij'),arity(old('i'),old('j'),same('i','j')))
        return telescope(action+[('S',pred),compare,carry,('closed',closed),('edge',edge),
            ('flat',flat)]+xs('ux')+[('old',old('u')),('outside',out('x'))],still('x'))
    tag = quantify(xs('ui'),arrow(old(moved('i')),orbit('i','u')))
    cases = quantify(xs('ui')+[('T',UNIVERSE)],arity(orbit('i','u'),
        arrow(eq('u','i'),'T'),arrow(old(moved('i')),'T'),'T'))
    tests = world+[('undo',undo),('again',again),('tag',tag),('cases',cases)]
    if name == 'test':
        hit = old(moved('x'))
        same = orbit('x','u')
        witness = arity(success('x'),success(moved('x')),eq(moved(moved('x')),'x'),
            arrow(hit,same),arrow(same,hit),'R')
        return telescope(tests+[('B',pred)]+xs('ux')+[('missing',neg(possible('u'))),
            ('possible',possible('x')),('R',UNIVERSE),('witness',witness)],'R')
    refl = quantify([('i','X'),('T',UNIVERSE)],arrow(arrow(orbit('i','i'),'T'),'T'))
    shift = quantify(xs('uij'),arity(*both('i','j'),orbit('i','j'),displace('i','j')))
    reflect = quantify(xs('uij'),arity(*both('i','j'),displace('i','j'),orbit('i','j')))
    safe = pi('j','X',arrow(possible('j'),success('j')))
    translated = full(moved('i'),lambda j: possible(moved(j)))
    persistence = quantify([('B',pred)]+xs('ui'),arity(out('i'),full('i',possible),safe,
        pi('R',UNIVERSE,arrow(arity(out(moved('i')),translated,'R'),'R'))))
    if name == 'persists':
        return telescope(tests+[('refl',refl),('shift',shift)],persistence)
    parallel = quantify(xs('uij')+[('p',pred)],arity(*both('i','j'),ne('i','j'),
        app('p',m(moved('i'),moved('j'))),app('p',m('i','j'))))
    if name == 'shift':
        classify = quantify(xs('ij')+[('T',UNIVERSE)],arity(orbit('i','j'),
            arrow(eq('j','i'),'T'),arity(ne('j','i'),old(m('j','i')),'T'),'T'))
        return telescope(world+[('refl',refl),('tag',tag),('classify',classify),
            ('parallel',parallel)],shift)
    if name == 'reflect':
        return telescope(action+[('O',arity('X','X',UNIVERSE)),('undo',undo),
            ('again',again),('shift',shift)],reflect)

    # A single answer function must give the same answer on every
    # common success. Only one direction is needed for the old bit.
    common_read = pi('u','X',arity(*both('i','j'),old(moved('i')),old(moved('j'))))
    terminal = quantify(xs('ij'),arity(out('i'),common_read,orbit('i','j')))
    if name == 'terminal':
        redo = quantify(xs('ui'),eq('i',twice))
        swap = quantify(xs('ij'),eq(m('i','j'),m('j','i')))
        closed = quantify(xs('ij'),arity(old('i'),old('j'),old(m('i','j'))))
        apart = arity(ne('i','j'),out(m('i','j')),'T')
        split = quantify(xs('ij')+[('T',UNIVERSE)],arity(arrow(orbit('i','j'),'T'),apart,'T'))
        return telescope(world+[('redo',redo),('swap',swap),('fixed',fixed),
            ('parallel',parallel),('closed',closed),('a','X'),('old',old('a')),('split',split)],terminal)

    plans = [('P',UNIVERSE),('node',arity('X','P','P','P')),('win',arity('P','X',UNIVERSE))]
    node = app('node','u','a','b')
    step = [('u','X')]+xs('ab','P')
    def won(v,i):
        return app('win',v,i)
    def covered(v,i):
        return full(i,lambda j: won(v,j))
    probe = step+[('i','X')]
    keep = arity(success('i'),out(moved('i')),covered('b',moved('i')),'R')
    branch = quantify(probe,arity(out('i'),covered(node,'i'),
        pi('R',UNIVERSE,arrow(keep,'R'))))
    if name == 'branch':
        side = quantify(xs('ij'),arity(orbit('i','j'),out('i'),out('j')))
        succeeds = quantify(probe,arrow(won(node,'i'),success('i')))
        forward = quantify(probe,arity(won(node,'i'),out(moved('i')),won('b',moved('i'))))
        return telescope(world+[('undo',undo),('refl',refl),('side',side),
            ('persists',persistence)]+plans+[('succeeds',succeeds),('forward',forward)],branch)
    if name == 'necessary':
        leaf = app('leaf','d')
        common = quantify([('d','D')]+xs('ij'),arity(won(leaf,'i'),won(leaf,'j'),common_read))
        base = quantify([('d','D'),('T',big)],arrow(arrow(app('M',leaf),'T'),'T'))
        advance = quantify(step,arity(app('M','a'),app('M','b'),app('M',node)))
        build = pi('M',arrow('P',big),arity(base,advance,app('M','plan')))
        return telescope(world+[('refl',refl),('reflect',reflect),('terminal',terminal)]+
            plans+[('branch',branch),('D',UNIVERSE),('leaf',arrow('D','P')),
            ('common',common),('plan','P'),('build',build)]+xs('xy')+[
            ('ox',out('x')),('oy',out('y')),('left',covered('plan','x')),
            ('right',covered('plan','y'))],orbit('x','y'))
    raise ValueError(name)

def expected_access(name):
    big = {'Universe':{'Concrete':1}}
    def xs(names):
        return [(z,'X') for z in names]
    def eq(i,j):
        return substitution('X',i,j)
    def g(i):
        return app('g',i)
    def m(i,j):
        return app('m',i,j)
    def old(i):
        return app('S',i)
    def out(i):
        return pi('F',UNIVERSE,arrow(old(i),'F'))
    def paired(i,j):
        return app('P',i,j)

    if name in ('pulse','layer'):
        pred = arrow('X',UNIVERSE)
        world = [('X',UNIVERSE),('m',arity('X','X','X')),('S',pred)]
        def neg(t):
            return pi('F',UNIVERSE,arrow(t,'F'))
        def cases(a,b):
            return pi('T',UNIVERSE,arity(arrow(a,'T'),arrow(b,'T'),'T'))
        def returns(u,i):
            return eq(m(u,m(u,i)),i)
        if name == 'pulse':
            pulse = app('R','u')
            same = substitution('Y',app('read',m('u','i')),app('read','i'))
            live = pi('i','X',arrow(out('i'),cases(pulse,neg(same))))
            return telescope(world+[('R',pred),('Y',UNIVERSE),('read',arrow('X','Y')),
                ('sub',pi('i','X',arrow(app('R','i'),old('i')))),
                ('closed',quantify(xs('ij'),arity(old('i'),old('j'),old(m('i','j'))))),
                ('fix',pi('i','X',eq(m('i','i'),'i'))),
                ('undo',quantify(xs('ij'),returns('i','j')))]+xs('ux')+[
                ('test',cases(old('u'),out('u'))),('pulse',live),('ox',out('x')),
                ('T',UNIVERSE),('k',arity(old('u'),out(m('u','x')),returns('u','x'),'T'))],'T')
        mixed = pi('i','X',arity(old('i'),eq(m('u','i'),'x'),'T'))
        hit = pi('T',UNIVERSE,arity(arrow(old('x'),'T'),arrow(eq('u','x'),'T'),mixed,'T'))
        return telescope(world+xs('ux')+[('undo',pi('i','X',returns('u','i'))),
            ('ox',out('x')),('ne',neg(eq('u','x'))),('oy',out(m('u','x'))),
            ('hit',hit),('F',UNIVERSE)],'F')

    named = pi('i','X',arrow(old('i'),paired('i','i')))
    combine = quantify(xs('abcd'),arity(paired('a','c'),paired('b','d'),
        paired(m('a','b'),m('c','d'))))
    def term(i,j):
        return pi('P',arity('X','X',big),arity(paired('x','y'),named,combine,paired(i,j)))
    base = [('X',UNIVERSE),('m',arity('X','X','X')),('S',arrow('X',UNIVERSE))]+xs('xy')
    law = quantify(xs('ab'),eq(g(m('a','b')),m(g('a'),g('b'))))
    fixed = pi('a','X',arrow(old('a'),eq(g('a'),'a')))
    rename = ('g',arrow('X','X'))
    carry = quantify([rename],arity(law,fixed,eq(g('x'),'y'),
        quantify(xs('ij'),arrow(term('i','j'),eq(g('i'),'j')))))
    if name == 'term':
        return telescope(base,carry)
    if name == 'blind':
        inj = quantify(xs('ab'),arrow(eq(g('a'),g('b')),eq('a','b')))
        witness = quantify([rename],arity(law,fixed,eq(g('i'),'j'),inj,'T'))
        transit = quantify(xs('ij')+[('T',UNIVERSE)],arity(out('i'),out('j'),witness,'T'))
        before, after = eq('l','s'), eq('r','t')
        agree = arity(arrow(before,after),arrow(after,before),'R')
        return telescope(base+[('transit',transit),('carry',carry),('ox',out('x')),
            ('oy',out('y'))]+xs('lrst')+[('first',term('l','r')),('second',term('s','t')),
            ('R',UNIVERSE),('agree',agree)],'R')
    raise ValueError(name)

def expected_risk(name):
    pred = arrow('X',UNIVERSE)
    def xs(names):
        return [(z,'X') for z in names]
    def neg(t):
        return pi('F',UNIVERSE,arrow(t,'F'))
    def eq(i,j):
        return substitution('X',i,j)
    def ne(i,j):
        return neg(eq(i,j))
    def m(i,j):
        return app('m',i,j)
    def old(i):
        return app('S',i)
    def out(i):
        return neg(old(i))
    def orbit(i,j):
        return app('O',i,j)
    def give(*facts):
        return pi('R',UNIVERSE,arrow(arity(*facts,'R'),'R'))
    action = [('X',UNIVERSE),('m',arity('X','X','X')),('S',pred)]
    world = action+[('O',arity('X','X',UNIVERSE))]
    undo = ('undo',quantify(xs('ui'),eq(m('u',m('u','i')),'i')))
    swap = ('swap',quantify(xs('ij'),eq(m('i','j'),m('j','i'))))
    fixed = ('fixed',pi('i','X',eq(m('i','i'),'i')))
    closed = ('closed',quantify(xs('ij'),arity(old('i'),old('j'),old(m('i','j')))))
    geometry = action+[undo,swap,fixed,closed]
    if name == 'partner':
        v = m('u','a')
        return telescope(geometry+xs('ua')+[('ou',out('u')),('old',old('a'))],
            give(out(v),ne(v,'u'),old(m('u',v))))

    y = m('u','x')
    z = m('v',y)
    match = orbit('x','u')
    first = quantify(xs('ux'),arrow(out('u'),give(arrow(old(y),ne('u','x')),
        arrow(old(y),match),arity(ne('u','x'),match,old(y)))))
    if name == 'first':
        tag = quantify(xs('ui'),arrow(old(m('u','i')),orbit('i','u')))
        cases = quantify(xs('ui')+[('T',UNIVERSE)],arity(orbit('i','u'),
            arrow(eq('u','i'),'T'),arrow(old(m('u','i')),'T'),'T'))
        return telescope(world+[fixed,('tag',tag),('cases',cases)],first)

    again = ('again',quantify(xs('ui'),arrow(ne('u','i'),ne('u',m('u','i')))))
    inputs = [('vu',ne('v','u')),('pair',old(m('u','v'))),('ox',out('x'))]
    second = quantify(xs('uvx')+inputs,give(ne('v',y),arrow(old(z),eq('u','x')),
        arrow(eq('u','x'),old(z))))
    if name == 'second':
        parallel = quantify(xs('uij')+[('p',pred)],arity(ne('u','i'),ne('u','j'),ne('i','j'),
            app('p',m(m('u','i'),m('u','j'))),app('p',m('i','j'))))
        decide = quantify(xs('ij')+[('T',UNIVERSE)],
            arity(arrow(eq('i','j'),'T'),arrow(ne('i','j'),'T'),'T'))
        return telescope(geometry+[('parallel',parallel),again,('decide',decide)],second)
    if name == 'test':
        refl = quantify([('i','X'),('T',UNIVERSE)],arrow(arrow(orbit('i','i'),'T'),'T'))
        read = quantify([('i','X'),('T',UNIVERSE)],
            arity(arrow(old('i'),'T'),arrow(out('i'),'T'),'T'))
        # Run each word from x, checking success at the actual position
        # before every attempt, including each return. Only the initial
        # command of the stopped branch may refuse.
        def branch(word,readings,answer,stopped=False):
            state = 'x'
            attempts = []
            for index,command in enumerate(word):
                check = eq if stopped and index == 0 else ne
                attempts.append(check(command,state))
                state = m(command,state)
            return arity(*readings,answer,*attempts,eq(state,'x'),'R')
        return telescope(world+[undo,fixed,again,('refl',refl),('first',first),('second',second),
            ('read',read)]+xs('uvx')+[('ou',out('u'))]+inputs+[('R',UNIVERSE),
            ('direct',branch('uu',[old(y)],match)),
            ('stopped',branch('uvv',[out(y),old(z)],match,stopped=True)),
            ('miss',branch('uvvu',[out(y),out(z)],neg(match)))],'R')
    raise ValueError(name)

def expected_origin_path(name):
    big = {'Universe':{'Concrete':1}}
    world = [(s,UNIVERSE) for s in 'XAYD']+[
        ('go',arity('A','X','X')),('read',arrow('X','Y')),
        ('change',arity('Y','Y','D')),('add',arity('D','D','D'))]
    action = [('a','A'),('i','X')]
    target = app('go','a','i')
    def weight(i,j):
        return app('change',app('read',i),app('read',j))
    def plus(i,j):
        return app('add',i,j)
    def le(i,j):
        return app('le',i,j)
    def history(start,end,cost):
        next_cost = plus('t',weight('i',target))
        step = quantify(action+[('t','D')],arrow(app('m','i','t'),app('m',target,next_cost)))
        return pi('m',arity('X','D',big),arity(app('m',start,'zero'),step,app('m',end,cost)))
    clock = ('clock',arrow('X','D'))
    unit = ('zero','D')
    order = ('le',arity('D','D',UNIVERSE))
    base = substitution('D','zero',app('clock','root'))
    advance = quantify(action,substitution('D',plus(app('clock','i'),weight('i',target)),
        app('clock',target)))
    paths = [('y','X'),('u','D'),('v','D'),('left',history('root','y','u')),
             ('right',history('root','y','v'))]
    if name == 'clock':
        reach = pi('y','X',history('root','y',app('chosen','y')))
        agree = quantify(paths,substitution('D','u','v'))
        show = quantify([clock],arity(base,advance,'R'))
        return telescope(world+[unit,('root','X'),('chosen',arrow('X','D')),
            ('reach',reach),('agree',agree),('R',UNIVERSE),('show',show)],'R')
    if name == 'rejoin':
        return telescope(world+[unit,('root','X'),clock,('base',base),('advance',advance)]+paths,
            substitution('D','u','v'))
    if name == 'return':
        def apart(i,j):
            return pi('R',UNIVERSE,arrow(substitution('Y',i,j),'R'))
        grow = quantify([('t','D'),('d','D'),('R',UNIVERSE)],
            arrow(arrow(le('t',plus('t','d')),'R'),'R'))
        strict = quantify([('t','D'),('u','Y'),('v','Y'),('F',UNIVERSE)],
            arity(apart('u','v'),le(plus('t',app('change','u','v')),'t'),'F'))
        y = app('go','a','x')
        return telescope(world+[clock,order,('advance',advance),('grow',grow),('strict',strict),
            ('x','X'),('a','A'),('b','A'),('visible',apart(app('read','x'),app('read',y))),
            ('back',substitution('X',app('go','b',y),'x')),('F',UNIVERSE)],'F')

    def rewrite(source,target):
        level = big if name == 'triangle' else UNIVERSE
        return pi('p',arrow('D',level),arrow(app('p',source),app('p',target)))
    ds = [(x,'D') for x in 'uvw']
    assoc = quantify(ds,rewrite(plus(plus('u','v'),'w'),plus('u',plus('v','w'))))
    if name == 'triangle':
        identity = pi('u','D',rewrite('u',plus('u','zero')))
        bound = pi('t','D',arrow(history('x','z','t'),le('d','t')))
        return telescope(world+[unit,order,('unit',identity),('assoc',assoc)]+
            [(s,'X') for s in 'xyz']+[(s,'D') for s in 'lrd']+[
            ('left',history('x','y','l')),('right',history('y','z','r')),('bound',bound)],
            le('d',plus('l','r')))
    if name == 'influence':
        def bound(i,j,cost):
            return le(app('f',j),plus(app('f',i),cost))
        trans = quantify(ds,arity(le('u','v'),le('v','w'),le('u','w')))
        mono = quantify(ds,arrow(le('u','v'),le(plus('u','w'),plus('v','w'))))
        local = quantify(action+[('R',UNIVERSE)],
            arrow(arrow(bound('i',target,weight('i',target)),'R'),'R'))
        return telescope(world+[unit,order,('assoc',assoc),('trans',trans),('mono',mono),
            ('f',arrow('X','D')),('x','X'),('y','X'),('d','D'),('seed',bound('x','x','zero')),
            ('local',local),('history',history('x','y','d'))],bound('x','y','d'))
    raise ValueError(name)

def expected_origin_returns(short,long):
    """Enumerate actual steps in both closed walks from x. Only the
    conclusion asserts a fixed point of the reading update."""
    def edge(i,j):
        return app('edge',i,j)
    def read(i):
        return app('read',i)
    def next_read(i):
        return app('tick',read(i))
    advance = quantify([('i','X'),('j','X'),('p',arrow('D',UNIVERSE))],
        arity(edge('i','j'),app('p',next_read('i')),app('p',read('j'))))
    world = [('X',UNIVERSE),('D',UNIVERSE),('edge',arity('X','X',UNIVERSE)),
        ('read',arrow('X','D')),('tick',arrow('D','D')),('advance',advance)]
    sites = [(i,'X') for i in 'x'+short+long]
    steps = [(i+j,edge(i,j)) for via in (short,long) for i,j in zip('x'+via,via+'x')]
    return telescope(world+sites+steps,('id','D',next_read('x'),read('x')))

def expected_origin_quadratic():
    """Fold a triangular table of empty-background coefficients over a menu."""
    big = {'Universe':{'Concrete':1}}
    def menu(prefix,tail='t'):
        for item in reversed(prefix):
            tail = app('cons',item,tail)
        return tail
    def ok(prefix):
        return app('ok',menu(prefix))
    def indices(prefix):
        return [(a,'A') for a in prefix]+[('t','W')]
    def sub(i,j):
        return substitution('G',i,j)
    def rewrite(prefix,i,j):
        return quantify(indices(prefix),sub(i,j))
    def add(i,j):
        return app('add',i,j)
    def delta(s):
        return app('delta','a',s)
    def pair(s):
        return app('pair','a','b',s)
    def row(s):
        return app('row','a',s)
    step = quantify(indices('a'),arrow(app('m','t'),app('m',menu('a'))))
    words = quantify([('w','W'),('m',arrow('W',big))],arity(app('m','empty'),step,app('m','w')))
    drops = [('drop'+s,quantify(indices(s),arrow(ok(s),ok(s[:-1])))) for s in ('a','ab','abc')]
    split = rewrite('a',app('read',menu('a')),add(app('read','t'),delta('t')))
    split_delta = rewrite('ab',delta(menu('b')),add(delta('t'),pair('t')))
    no_third = quantify(indices('abc')+[('p',arrow('G',UNIVERSE))],
        arity(ok('abc'),app('p',pair(menu('c'))),app('p',pair('t'))))
    single = pi('a','A',sub(delta('empty'),row('empty')))
    extend = rewrite('ab',add(row('t'),pair('empty')),row(menu('b')))
    base = sub(app('read','empty'),app('model','empty'))
    join = rewrite('a',add(app('model','t'),row('t')),app('model',menu('a')))
    return telescope([(s,UNIVERSE) for s in 'AWG']+[
        ('empty','W'),('cons',arity('A','W','W')),('ok',arrow('W',UNIVERSE)),('words',words)]+
        drops+[('add',arity('G','G','G')),('read',arrow('W','G')),('delta',arity('A','W','G')),
        ('pair',arity('A','A','W','G')),('split',split),('splitDelta',split_delta),
        ('noThird',no_third),('row',arity('A','W','G')),('model',arrow('W','G')),
        ('single',single),('extend',extend),('base',base),('join',join),
        ('w','W'),('available',app('ok','w'))],('id','G',app('read','w'),app('model','w')))

def expected_origin_inverse():
    def product(x,y):
        return app('op',x,y)
    def q(x):
        return app('q',x)
    def plus(x,y):
        return app('add',x,y)
    def eq(x,y):
        return substitution('G',x,y)
    def shifted(x,y,t):
        return plus(q(product(x,t)),q(product(y,t)))
    xs = [(i,'X') for i in 'xyz']
    gs = [(i,'G') for i in 'uvw']
    zero = quantify(gs[:1],eq('u',plus(q('e'),'u')))
    swap = quantify(gs[:2],eq(plus('u','v'),plus('v','u')))
    assoc = quantify(gs,eq(plus(plus('u','v'),'w'),plus('u',plus('v','w'))))
    pairs = plus(q(product('x','y')),shifted('x','y','z'))
    triple = q(product(product('x','y'),'z'))
    singles = plus(q('x'),q('y'))
    third = quantify(xs,eq(pairs,plus(plus(triple,singles),q('z'))))
    world = [('X',UNIVERSE),('G',UNIVERSE),('op',arity('X','X','X')),
        ('add',arity('G','G','G')),('q',arrow('X','G')),('e','X'),
        ('zero',zero),('swap',swap),('assoc',assoc),('third',third)]
    actions = [(i,'X') for i in 'abt']+[
        ('undo',substitution('X',product('b','a'),'e')),
        ('unit',substitution('X',product('e','t'),'t'))]
    result = plus(plus(q('b'),q('a')),plus(q('t'),q('t')))
    return telescope(world+actions,('id','G',shifted('b','a','t'),result))

def expected_origin_charge(name):
    def q(i):
        return app('q',i)
    def total(i):
        return app('total',i)
    def frame(a,b):
        return app('frame','l',a,b,'r')
    def plus(i,j):
        return app('add',i,j)
    def eq(i,j):
        return substitution('G',i,j)
    def context(s):
        return [('l','W')]+[(i,'X') for i in s]+[('r','W')]
    triple = [(i,'G') for i in 'xyz']
    before,after = frame('a','b'),frame('c','d')
    unpack = quantify(context('ab'),eq(total(before),
        plus(plus(total('l'),total('r')),plus(q('a'),q('b')))))
    shuffle = quantify(triple,eq(plus(plus('x','y'),'z'),plus('x',plus('z','y'))))
    world = [(s,UNIVERSE) for s in 'XWG']+[
        ('frame',arity('W','X','X','W','W')),('q',arrow('X','G')),('total',arrow('W','G')),
        ('add',arity('G','G','G')),('unpack',unpack),('shuffle',shuffle)]
    current = pi('j','G',arity(eq(q('a'),plus(q('c'),'j')),eq(q('d'),plus(q('b'),'j')),'R'))
    if name == 'current':
        cancel = quantify(triple,arrow(eq(plus('x','y'),plus('x','z')),eq('y','z')))
        take = quantify(triple[:2],eq('x',plus('y',app('sub','x','y'))))
        return telescope(world+[('cancel',cancel),('sub',arity('G','G','G')),('take',take)]+
            context('abcd')+[('conserved',eq(total(before),total(after))),
            ('R',UNIVERSE),('emit',current)],'R')
    if name == 'charge':
        edge = app('edge','a','b','c','d')
        flow = quantify([(i,'X') for i in 'abcd']+[('R',UNIVERSE)],arity(edge,current,'R'))
        step = quantify(context('abcd'),arity(edge,app('m',before),app('m',after)))
        history = pi('m',arrow('W',UNIVERSE),arity(app('m','start'),step,app('m','end')))
        return telescope(world+[('edge',arity('X','X','X','X',UNIVERSE)),('flow',flow),
            ('start','W'),('end','W'),('history',history)],('id','G',total('start'),total('end')))
    raise ValueError(name)

def expected_composition_local():
    state = arrow('I','V')
    def out(a,x,j):
        return app('run',a,x,j)
    def uses(a,i,j):
        return app('depends',a,i,j)
    def equal(x,y,i):
        return ('id','V',app(x,i),app(y,i))
    required = pi('i','I',arrow(uses('c','i','j'),equal('u','v','i')))
    local = quantify([('c','A'),('u',state),('v',state),('j','I')],
        arrow(required,equal(app('run','c','u'),app('run','c','v'),'j')))
    agree = quantify([('i','I'),('j','I')],
        arity(uses('a','i','j'),uses('b','j','k'),equal('x','y','i')))
    def twice(x):
        return out('b',app('run','a',x),'k')
    return telescope([(i,UNIVERSE) for i in 'IAV']+[
        ('run',arity('A',state,'I','V')),('depends',arity('A','I','I',UNIVERSE)),
        ('local',local),('a','A'),('b','A'),('x',state),('y',state),('k','I'),('agree',agree)],
        ('id','V',twice('x'),twice('y')))

def expected_composition_scale():
    def mul(x,y):
        return app('mul',x,y)
    def scale(i):
        return app('scale',i)
    link = [('i','X'),('d','G'),('j','X')]
    edge = app('edge','i','d','j')
    assoc = quantify([(s,'G') for s in 'uvw'],
        substitution('G',mul(mul('u','v'),'w'),mul('u',mul('v','w'))))
    local = quantify(link+[('p',arrow('G',UNIVERSE))],
        arity(edge,app('p',mul(scale('i'),'d')),app('p',scale('j'))))
    inverse = substitution('G',mul('recip',scale('start')),'one')
    step = quantify(link+[('u','G')],arity(edge,app('m','i','u'),app('m','j',mul('u','d'))))
    family = arity('X','G',{'Universe':{'Concrete':1}})
    walk = pi('m',family,arity(app('m','start','one'),step,app('m','end','product')))
    transfer = ('id','G','product',mul('recip',scale('end')))
    cycle = arrow(substitution('X','end','start'),('id','G','product','one'))
    return telescope([('X',UNIVERSE),('G',UNIVERSE),('edge',arity('X','G','X',UNIVERSE)),
        ('mul',arity('G','G','G')),('one','G'),('scale',arrow('X','G')),
        ('assoc',assoc),('calibrate',local),('start','X'),('end','X'),('recip','G'),
        ('product','G'),('inverse',inverse),('walk',walk),('R',UNIVERSE),
        ('emit',arity(transfer,cycle,'R'))],'R')

def expected_composition_response(name):
    def q(x):
        return app('q',x)
    def op(x,y):
        return app('op',x,y)
    def plus(x,y):
        return app('add',x,y)
    def eq(x,y):
        return substitution('G',x,y)
    def undo(x,y):
        return substitution('X',op(x,y),'e')
    world = [('X',UNIVERSE),('G',UNIVERSE),('op',arity('X','X','X')),('add',arity('G','G','G'))]
    readings = [('q',arrow('X','G')),('e','X')]
    if name == 'positive':
        def nn(t):
            return app('le',q('e'),t)
        def sub(x,y):
            return app('sub',x,y)
        zero = pi('u','G',eq('u',plus(q('e'),'u')))
        values = [('u','G'),('v','G')]
        cancel = quantify(values,eq(sub(plus('u','v'),'v'),'u'))
        pairs = plus(q(op('x','y')),plus(q(op('x','z')),q(op('y','z'))))
        triple = q(op(op('x','y'),'z'))
        third = quantify([(s,'X') for s in 'xyz'],
            eq(pairs,plus(plus(triple,q('x')),plus(q('y'),q('z')))))
        closed = quantify(values,arity(nn('u'),nn('v'),nn(plus('u','v'))))
        diagonal = sub(q(op('a','a')),plus(q('a'),q('a')))
        emit = arity(('id','G',diagonal,plus(q('a'),q('b'))),nn(diagonal),'R')
        return telescope(world+[('sub',arity('G','G','G'))]+readings+[
            ('zero',zero),('cancel',cancel),('third',third),('a','X'),('b','X'),
            ('undo',undo('b','a')),('unit',substitution('X',op('e','a'),'a')),
            ('le',arity('G','G',UNIVERSE)),('closed',closed),('forward',nn(q('a'))),
            ('backward',nn(q('b'))),('R',UNIVERSE),('emit',emit)],'R')
    if name == 'minimum':
        def le(a,b):
            return app('le',a,b)
        unit = pi('t','G',eq('t',plus('zero','t')))
        mono = quantify([(s,'G') for s in 'abcd'],
            arity(le('a','b'),le('c','d'),le(plus('a','c'),plus('b','d'))))
        cancel = quantify([(s,'G') for s in 'abt'],
            arrow(le(plus('a','t'),plus('b','t')),le('a','b')))
        diagonal = app('diag','x')
        paired = eq(plus(q(op('x','z')),q(op('u','z'))),plus(diagonal,plus(q('z'),q('z'))))
        least = quantify([('w','X'),('s','G')],arrow(('id','G',q('w'),'s'),le(q('z'),'s')))
        return telescope(world+[('q',arrow('X','G')),('diag',arrow('X','G')),
            ('zero','G'),('le',arity('G','G',UNIVERSE)),('unit',unit),('mono',mono),
            ('cancel',cancel),('x','X'),('u','X'),('z','X'),('paired',paired),('least',least)],
            le('zero',diagonal))
    if name == 'erase':
        readings.insert(1,('c',arity('X','X','G')))
        values = [(s,'G') for s in 'vwr']
        zero = pi('v','G',eq(plus('v',q('e')),'v'))
        swap = quantify(values[:2],eq(plus('v','w'),plus('w','v')))
        assoc = quantify(values,eq(plus(plus('v','w'),'r'),plus('v',plus('w','r'))))
        split = quantify([('a','X'),('b','X')],eq(q(op('a','b')),
            plus(q('a'),plus(q('b'),app('c','a','b')))))
        agree = pi('z','X',eq(app('c','x','z'),app('c','y','z')))
        return telescope(world+readings+[('zero',zero),('swap',swap),('assoc',assoc),('split',split),
            ('x','X'),('y','X'),('u','X'),('agree',agree),('undo',undo('y','u'))],
            ('id','G',plus(q(op('x','u')),q('y')),q('x')))
    raise ValueError(name)

def expected_necessity_increment():
    def increment(i):
        return app('sub',app('q',app('go','b',i)),app('q',i))
    def change(i):
        return app('sub',increment(app('go','a',i)),increment(i))
    edge = app('edge','c','i')
    target = app('go','c','i')
    inputs = [('c','A'),('i','X')]
    stable = quantify(inputs+[('p',arrow('G',UNIVERSE))],
        arity(edge,app('p',change('i')),app('p',change(target))))
    step = quantify(inputs,arity(edge,app('m','i'),app('m',target)))
    def path(endpoint):
        return pi('m',arrow('X',UNIVERSE),arity(app('m','root'),step,app('m',endpoint)))
    world = [(t,UNIVERSE) for t in 'XAG']+[
        ('go',arity('A','X','X')),('edge',arity('A','X',UNIVERSE)),
        ('q',arrow('X','G')),('sub',arity('G','G','G')),('a','A'),('b','A'),
        ('stable',stable),('root','X'),('x','X'),('y','X'),
        ('left',path('x')),('right',path('y'))]
    return telescope(world,substitution('G',change('x'),change('y')))

def expected_necessity_word():
    def diff(last,first):
        return app('sub',app('d',last),app('d',first))
    def step(i):
        return app('go','a',i)
    def change(i):
        return diff(step(i),i)
    values = [(i,'G') for i in 'uvw']
    idle = quantify(values[:2],substitution('G',app('sub','u','u'),app('sub','v','v')))
    split = quantify(values,substitution('G',app('sub','u','w'),
        app('add',app('sub','u','v'),app('sub','v','w'))))
    pair = [('a','A'),('i','X'),('j','X')]
    ready = [app('ok',i) for i in 'ij']
    same = quantify(pair+[('p',arrow('G',UNIVERSE))],
        arity(*ready,app('p',change('i')),app('p',change('j'))))
    advance = quantify(pair,arity(*ready,app('m','i','j'),app('m',step('i'),step('j'))))
    run = pi('m',arity('X','X',{'Universe':{'Concrete':1}}),
        arity(app('m','x','y'),advance,app('m','u','v')))
    return telescope([(t,UNIVERSE) for t in 'XAG']+[
        ('go',arity('A','X','X')),('ok',arrow('X',UNIVERSE)),('d',arrow('X','G')),
        ('sub',arity('G','G','G')),('add',arity('G','G','G')),('idle',idle),
        ('split',split),('same',same)]+[(i,'X') for i in 'xyuv']+[('run',run)],
        ('id','G',diff('u','x'),diff('v','y')))

def delivered(claim):
    return pi('result',UNIVERSE,arrow(arrow(claim,'result'),'result'))

def le_d(a,b):
    return app('le',a,b)

def trans_d():
    return quantify([(i,'D') for i in 'abc'],
        arity(le_d('a','b'),le_d('b','c'),le_d('a','c')))

def monotone_d(op):
    return quantify([(i,'D') for i in 'abcd'],arity(le_d('a','b'),le_d('c','d'),
        le_d(app(op,'a','c'),app(op,'b','d'))))

def expected_necessity_cone():
    state = arrow('I','V')
    def equal(x,y,j):
        return ('id','V',app(x,j),app(y,j))
    def run(x):
        return app('run','a',x)
    def dist(i,j):
        return app('dist',i,j)
    link = app('depends','a','i','j')
    cost = app('cost','a')
    pair = [('a','A'),('s',state),('t',state)]
    local = quantify(pair+[('j','I')],arrow(pi('i','I',arrow(link,equal('s','t','i'))),
        equal(run('s'),run('t'),'j')))
    base = pi('i','I',delivered(le_d(dist('i','i'),'zero')))
    triangle = quantify([(i,'I') for i in 'ijk'],delivered(le_d(dist('i','k'),
        app('add',dist('i','j'),dist('j','k')))))
    bound = quantify([('a','A'),('i','I'),('j','I')],arrow(link,le_d(dist('i','j'),cost)))
    advance = quantify(pair+[('r','D')],arrow(app('m','s','t','r'),
        app('m',run('s'),run('t'),app('add','r',cost))))
    history = pi('m',arity(state,state,'D',UNIVERSE),
        arity(app('m','x','y','zero'),advance,app('m','u','v','total')))
    agree = pi('i','I',arrow(le_d(dist('i','k'),'total'),equal('x','y','i')))
    return telescope([(t,UNIVERSE) for t in 'IAVD']+[
        ('run',arity('A',state,state)),('depends',arity('A','I','I',UNIVERSE)),
        ('local',local),('dist',arity('I','I','D')),('cost',arrow('A','D')),('zero','D'),
        ('add',arity('D','D','D')),('le',arity('D','D',UNIVERSE)),('trans',trans_d()),
        ('mono',monotone_d('add')),('base',base),('triangle',triangle),('bound',bound)]+
        [(i,state) for i in 'xyuv']+[('total','D'),('history',history),('k','I'),('agree',agree)],
        equal('u','v','k'))

def expected_necessity_balls():
    def injective(f,x,y):
        image = ('id',y,app(f,'i'),app(f,'j'))
        return quantify([('i',x),('j',x)],arrow(image,('id',x,'i','j')))
    def radial(x,i):
        return app('d'+x.lower(),x.lower(),i)
    def size(x,r):
        ball = ('lam','i',x,le_d(radial(x,'i'),r))
        return app('count',x,ball)
    def mono(x):
        return quantify([('a','D'),('b','D')],arrow(le_d('a','b'),
            le_d(app('grow'+x,'a'),app('grow'+x,'b'))))
    def distortion(x,y,f):
        return pi('i',x,delivered(le_d(radial(y,app(f,'i')),app('grow'+x,radial(x,'i')))))
    def conclusion(x,y):
        return app('atMost',size(x,'r'),size(y,app('grow'+x,'r')))
    count = pi('M',UNIVERSE,arrow(arrow('M',UNIVERSE),'C'))
    carries = pi('i','M',arrow(app('p','i'),app('q',app('h','i'))))
    compare = quantify([('M',UNIVERSE),('N',UNIVERSE),('h',arrow('M','N')),
        ('p',arrow('M',UNIVERSE)),('q',arrow('N',UNIVERSE))],arity(injective('h','M','N'),
        carries,app('atMost',app('count','M','p'),app('count','N','q'))))
    return telescope([(t,UNIVERSE) for t in 'XYDC']+[
        ('dx',arity('X','X','D')),('dy',arity('Y','Y','D')),('x','X'),('y','Y'),
        ('le',arity('D','D',UNIVERSE)),('trans',trans_d()),('f',arrow('X','Y')),
        ('g',arrow('Y','X')),('injectF',injective('f','X','Y')),('injectG',injective('g','Y','X')),
        ('growX',arrow('D','D')),('growY',arrow('D','D')),('monoF',mono('X')),('monoG',mono('Y')),
        ('forward',distortion('X','Y','f')),('backward',distortion('Y','X','g')),
        ('count',count),('atMost',arity('C','C',UNIVERSE)),('compare',compare),('r','D'),
        ('R',UNIVERSE),('emit',arity(conclusion('X','Y'),conclusion('Y','X'),'R'))],'R')

def expected_necessity_growth():
    def mul(a,b):
        return app('mul',a,b)
    def power(x):
        return app('power',x)
    def values(names):
        return [(x,'D') for x in names]
    unit = substitution('D','one',mul('one','one'))
    exchange = quantify(values('abcd'),substitution('D',mul(mul('a','b'),mul('c','d')),
        mul(mul('a','c'),mul('b','d'))))
    assoc = quantify(values('abc'),substitution('D',mul('a',mul('b','c')),mul(mul('a','b'),'c')))
    advance = quantify(values('abt'),arrow(app('m','a','b','t'),
        app('m',mul('a','x'),mul('b','y'),mul('t','z'))))
    family = arity('D','D','D',{'Universe':{'Concrete':1}})
    powers = quantify(values('xyz')+[('m',family)],arity(app('m','one','one','one'),
        advance,app('m',power('x'),power('y'),power('z'))))
    expand = quantify(values('ab'),arrow(le_d('a','b'),le_d(app('v','a'),app('v','b'))))
    at_s = app('u','s')
    at_hr = app('u',mul('h','r'))
    at_r = app('v','r')
    result = arity(le_d(power('r'),mul(mul(power('j'),'c'),at_r)),
        le_d(at_r,mul(mul('d',power('h')),power('r'))),'R')
    return telescope([('D',UNIVERSE),('one','D'),('mul',arity('D','D','D')),
        ('le',arity('D','D',UNIVERSE)),('refl',pi('a','D',delivered(le_d('a','a')))),
        ('trans',trans_d()),('mono',monotone_d('mul')),('unit',unit),('exchange',exchange),
        ('assoc',assoc),('power',arrow('D','D')),('powers',powers),
        ('u',arrow('D','D')),('v',arrow('D','D')),('expand',expand)]+values('khjcdrs')+[
        ('fit',le_d(mul('k','s'),'r')),('cover',le_d('r',mul('j','s'))),
        ('forward',le_d(at_s,app('v',mul('k','s')))),('backward',le_d(at_r,at_hr)),
        ('lower',le_d(power('s'),mul('c',at_s))),('upper',le_d(at_hr,mul('d',power(mul('h','r'))))),
        ('R',UNIVERSE),('emit',result)],'R')

def expected_selection_cycle(name):
    def add(a,b):
        return app('add',a,b)
    def eq(a,b):
        return substitution('D',a,b)
    values = [(i,'D') for i in 'abc']
    unit = pi('a','D',eq(add('a','zero'),'a'))
    assoc = quantify(values,eq(add('a',add('b','c')),add(add('a','b'),'c')))
    world = [('X',UNIVERSE),('D',UNIVERSE),('edge',arity('X','X','D',UNIVERSE)),
        ('add',arity('D','D','D')),('zero','D'),('unit',unit),('assoc',assoc)]
    indices = [('i','X'),('j','X'),('c','D')]
    link = app('edge','i','j','c')
    prepend = quantify(indices+[('t','D')],arity(link,app('m','j','t'),
        app('m','i',add('c','t'))))
    def path(start,cost):
        family = arity('X','D',{'Universe':{'Concrete':1}})
        return pi('m',family,arity(app('m','x','zero'),prepend,app('m',start,cost)))
    if name == 'balance':
        cancel = quantify(values,arrow(eq(add('a','b'),add('a','c')),eq('b','c')))
        advance = quantify(indices+[('p',arrow('D',UNIVERSE))],
            arity(link,app('p',add(app('read','i'),'c')),app('p',app('read','j'))))
        return telescope(world+[('cancel',cancel),('read',arrow('X','D')),('advance',advance),
            ('x','X'),('w','D'),('cycle',path('x','w'))],eq('w','zero'))
    if name == 'reserve':
        def v(x):
            return app('v',x)
        small = le_d('a','b')
        large = le_d(add('a','c'),add('b','c'))
        antisym = quantify(values[:2],arity(small,le_d('b','a'),('id','D','a','b')))
        local = quantify(indices,arrow(link,le_d(v('j'),add(v('i'),'c'))))
        balance = pi('w','D',arrow(path('x','w'),eq('w','zero')))
        return telescope(world+[('le',arity('D','D',UNIVERSE)),('trans',trans_d()),
            ('mono',quantify(values,arrow(small,large))),('cancel',quantify(values,arrow(large,small))),
            ('antisym',antisym),('v',arrow('X','D')),('local',local),('x','X'),('y','X'),
            ('d','D'),('r','D'),('link',app('edge','x','y','d')),
            ('base',le_d(v('x'),add(v('x'),'zero'))),('back',path('y','r')),('balance',balance)],
            ('id','D',v('y'),add(v('x'),'d')))
    raise ValueError(name)

def expected_selection_action():
    def code(x):
        return app('code',x)
    def read(x,t='t'):
        return app('read',t,x)
    def same(a,b):
        return ('id','C',a,b)
    def scale(a):
        return app('scale',a)
    states = [('x','X'),('y','X')]
    section = pi('c','C',substitution('C',code(app('rep','c')),'c'))
    equal = same(code('x'),code('y'))
    sound = quantify(states+[('t','P'),('p',arrow('V',UNIVERSE))],
        arity(equal,app('p',read('x')),app('p',read('y'))))
    all_tests = pi('t','P',substitution('V',read('x'),read('y')))
    complete = quantify(states,arrow(all_tests,equal))
    inverse = pi('t','P',substitution('P',app('route',app('preimage','t')),'t'))
    cancel = quantify([('a','V'),('b','V')],arrow(
        substitution('V',scale('a'),scale('b')),substitution('V','a','b')))
    observe = quantify([('x','X'),('t','P')],substitution('V',
        read(app('turn','x')),scale(read('x',app('route','t')))))
    descend = quantify([('x','X'),('c','C')],arrow(same(code('x'),'c'),
        same(code(app('turn','x')),app('update','c'))))
    inject = quantify([('c','C'),('d','C')],arrow(
        same(app('update','c'),app('update','d')),same('c','d')))
    emit = pi('update',arrow('C','C'),arity(descend,inject,'R'))
    return telescope([(t,UNIVERSE) for t in 'XPVC']+[('read',arity('P','X','V')),
        ('code',arrow('X','C')),('rep',arrow('C','X')),('section',section),('sound',sound),
        ('complete',complete),('turn',arrow('X','X')),('route',arrow('P','P')),
        ('preimage',arrow('P','P')),('scale',arrow('V','V')),('inverse',inverse),
        ('cancel',cancel),('observe',observe),('R',UNIVERSE),('emit',emit)],'R')

def expected_selection_calibration(name):
    def mul(a,b):
        return app('mul',a,b)
    world = [('X',UNIVERSE),('D',UNIVERSE),('u',arrow('X','D')),('v',arrow('X','D'))]
    operation = arity('D','D','D')
    if name == 'anchor':
        values = [('a','D'),('b','D')]
        swap = quantify(values,substitution('D',mul('a','b'),mul('b','a')))
        refl = pi('a','D',delivered(le_d('a','a')))
        antisym = quantify(values+[('p',arrow('D',UNIVERSE))],
            arity(le_d('a','b'),le_d('b','a'),app('p','a'),app('p','b')))
        def transfer(reverse):
            def comparison(f):
                block = mul('i',app(f,'x'))
                reference = mul('j',app(f,'e'))
                return le_d(reference,block) if reverse else le_d(block,reference)
            return quantify([('x','X'),('i','D'),('j','D')],arrow(comparison('u'),comparison('v')))
        return telescope(world+[('e','X'),('mul',operation),('le',arity('D','D',UNIVERSE)),
            ('swap',swap),('refl',refl),('antisym',antisym),('below',transfer(False)),
            ('above',transfer(True)),('x','X')],substitution('D',
            mul(app('v','e'),app('u','x')),mul(app('u','e'),app('v','x'))))
    if name == 'polar':
        def distribute(op):
            return quantify([(i,'D') for i in 'krs'],substitution('D',
                mul('k',app(op,'r','s')),app(op,mul('k','r'),mul('k','s'))))
        def together(a,b):
            return substitution('D',mul('a',a),mul('b',b))
        def singles(f):
            return app('add',app(f,'x'),app(f,'y'))
        def mixed(f):
            return app('sub',app(f,app('join','x','y')),singles(f))
        def distance(f):
            return app('sub',singles(f),mixed(f))
        agree = pi('z','X',together(app('u','z'),app('v','z')))
        emit = arity(together(mixed('u'),mixed('v')),together(distance('u'),distance('v')),'R')
        return telescope(world+[('join',arity('X','X','X')),('mul',operation),('add',operation),
            ('sub',operation),('a','D'),('b','D'),('plus',distribute('add')),('minus',distribute('sub')),
            ('agree',agree),('x','X'),('y','X'),('R',UNIVERSE),('emit',emit)],'R')
    raise ValueError(name)

def expected_selection_axes(name):
    def dot(x,t):
        return app('dot',x,t)
    def axis(i):
        return app('axis',i)
    def add(a,b):
        return app('add',a,b)
    def mul(a,b):
        return app('mul',a,b)
    def eq(a,b):
        return substitution('D',a,b)
    def zero(a):
        return ('id','D',a,'zero')
    def term(b):
        return app('join','x',app('scale','a',b))
    extend = quantify([('x','X'),('a','D'),('b','X'),('t','X')],
        eq(dot(term('b'),'t'),add(dot('x','t'),mul('a',dot('b','t')))))
    world = [(t,UNIVERSE) for t in 'XID']+[('axis',arrow('I','X')),('origin','X'),
        ('join',arity('X','X','X')),('scale',arity('D','X','X')),('dot',arity('X','X','D')),
        ('zero','D'),('add',arity('D','D','D')),('mul',arity('D','D','D')),
        ('unit',pi('a','D',eq(add('a','zero'),'a'))),('vanish',pi('a','D',eq(mul('a','zero'),'zero'))),
        ('base',pi('t','X',eq(dot('origin','t'),'zero'))),('extend',extend)]
    big = {'Universe':{'Concrete':1}}
    if name == 'axis':
        start = pi('a','D',eq('zero',mul('zero','a')))
        collect = quantify([(i,'D') for i in 'abc'],eq(add(mul('a','c'),mul('b','c')),
            mul(add('a','b'),'c')))
        orth = quantify([('j','I'),('p',arrow('D',UNIVERSE))],
            arity(app('other','j'),app('p',dot(axis('j'),axis('i'))),app('p','zero')))
        detect = pi('a','D',arrow(eq(mul('a',dot(axis('i'),axis('i'))),'zero'),zero('a')))
        indices = [('x','X'),('r','D'),('a','D')]
        selected = quantify(indices,arrow(app('m','x','r'),app('m',term(axis('i')),add('r','a'))))
        other = quantify(indices+[('j','I')],arity(app('other','j'),app('m','x','r'),
            app('m',term(axis('j')),'r')))
        combination = pi('m',arity('X','D',big),arity(app('m','origin','zero'),selected,other,
            app('m','w','c')))
        return telescope(world+[('start',start),('collect',collect),('i','I'),('other',arrow('I',UNIVERSE)),
            ('orth',orth),('detect',detect),('w','X'),('c','D'),('combination',combination),
            ('silent',eq(dot('w',axis('i')),'zero'))],zero('c'))
    if name == 'complete':
        detect = pi('a','D',arrow(eq(mul('k','a'),'zero'),zero('a')))
        orth = pi('j','I',eq(dot(axis('j'),'y'),'zero'))
        represents = pi('t','X',eq(mul('k',dot('y','t')),dot('w','t')))
        step = quantify([('x','X'),('a','D'),('j','I')],arrow(app('m','x'),app('m',term(axis('j')))))
        combination = pi('m',arrow('X',big),arity(app('m','origin'),step,app('m','w')))
        return telescope(world+[('y','X'),('w','X'),('k','D'),('detect',detect),('orth',orth),
            ('represents',represents),('combination',combination)],zero(dot('y','y')))
    raise ValueError(name)

def expected_selection_four():
    def turn(a,b):
        return app('f',a,b)
    def pair(a,b):
        return app('k',a,b)
    def mixed(a,b,c,t):
        return pair(turn(a,b),turn(c,t))
    def perp(a,b):
        return app('perp',a,b)
    def add(a,b):
        return app('add',a,b)
    def eq(a,b):
        return substitution('D',a,b)
    def inputs(names):
        return [(i,'X') for i in names]
    joined = app('join','a','c')
    mirror = quantify(inputs('ab'),arrow(perp('a','b'),perp('b','a')))
    together = quantify(inputs('acb'),arity(perp('a','b'),perp('c','b'),perp(joined,'b')))
    def expand(first):
        def field(x):
            value = turn(x,'b')
            return pair(value,'d') if first else pair('d',value)
        return quantify(inputs('acbd'),eq(add(field('a'),field('c')),field(joined)))
    skew = quantify(inputs('abd'),eq('zero',add(pair(turn('a','b'),'d'),pair(turn('b','a'),'d'))))
    preserve = quantify(inputs('abd'),arity(perp('a','b'),perp('a','d'),perp('b','d'),
        eq(mixed('a','b','a','d'),'zero')))
    cancel = quantify([(i,'D') for i in 'uvw'],arrow(eq(add('u','v'),add('w','v')),eq('u','w')))
    three = pi('u','D',arrow(eq(add(add('u','u'),'u'),'zero'),('id','D','u','zero')))
    orthogonal = [(ij,perp(*ij)) for ij in ('xy','xz','yz','xt','yt','zt')]
    a,b,c = [mixed(*quad) for quad in ('xyzt','yzxt','zxyt')]
    return telescope([('X',UNIVERSE),('D',UNIVERSE),('k',arity('X','X','D')),
        ('f',arity('X','X','X')),('join',arity('X','X','X')),('perp',arity('X','X',UNIVERSE)),
        ('zero','D'),('add',arity('D','D','D')),('mirror',mirror),('together',together),
        ('left',expand(True)),('right',expand(False)),('skew',skew),('preserve',preserve),
        ('unitL',pi('a','D',eq('a',add('zero','a')))),('unitR',pi('a','D',eq('a',add('a','zero')))),
        ('cancel',cancel),('three',three)]+inputs('xyzt')+orthogonal+[
        ('jacobi',eq(add(add(a,b),c),'zero'))],('id','D',a,'zero'))

def expected_action_interaction(name):
    """Pointwise signal laws. Products of generators are nested applications."""
    def f(a,v):
        return app('f',a,v)
    def g(d,v):
        return app('g',d,v)
    def plus(u,v):
        return app('add',u,v)
    def sub(u,v):
        return app('sub',u,v)
    def neg(u):
        return app('neg',u)
    def eq(u,v):
        return substitution('V',u,v)
    def bind(names,types):
        return list(zip(names,types))
    def law(names,types,u,v):
        return quantify(bind(names,types),eq(u,v))
    def square(a,u):
        return neg(g(app('q',a),u))
    def comm(x,y,s):
        return sub(f(x,f(y,s)),f(y,f(x,s)))
    action = ('f',arity('A','V','V'))
    scaling = ('g',arity('D','V','V'))
    binary = arity('V','V','V')
    negative = law('au','AV',f('a',neg('u')),neg(f('a','u')))
    twice = law('u','V',neg(neg('u')),'u')
    echo = law('au','AV',f('a',f('a','u')),square('a','u'))
    inputs = bind('xys','AAV')
    if name == 'wiring':
        def run(a,u):
            return app('run',a,u)
        def cascade(a,b):
            return app('cascade',a,b)
        def back(a):
            return app('back',a)
        def device(a):
            return app('input',a)
        wire = law('abu','RRV',run(cascade('a','b'),'u'),run('a',run('b','u')))
        reverse = quantify(bind('ab','RR'),substitution('R',back(cascade('a','b')),
            cascade(back('b'),back('a'))))
        forward = law('au','AV',run(device('a'),'u'),f('a','u'))
        odd = law('au','AV',run(back(device('a')),'u'),neg(f('a','u')))
        replay = law('au','RV',f(app('emit','a'),'u'),sub(run('a','u'),run(back('a'),'u')))
        output = app('emit',cascade(device('x'),device('y')))
        return telescope([(i,UNIVERSE) for i in 'AVR']+[action,('run',arity('R','V','V')),
            ('cascade',arity('R','R','R')),('back',arrow('R','R')),('input',arrow('A','R')),
            ('emit',arrow('R','A')),('neg',arrow('V','V')),('sub',binary),('wire',wire),
            ('reverse',reverse),('forward',forward),('odd',odd),('negative',negative),
            ('twice',twice),('replay',replay)]+inputs,eq(f(output,'s'),comm('x','y','s')))
    world = [(i,UNIVERSE) for i in 'AVD']+[action]
    on_sum = f('a',plus('u','v'))
    sum_of_actions = plus(f('a','u'),f('a','v'))
    arithmetic = [('add',binary),('sub',binary),('neg',arrow('V','V'))]
    if name == 'orthogonal':
        def mul(a,b):
            return app('mul',a,b)
        split = law('auv','AVV',on_sum,sum_of_actions)
        minus = law('uv','VV',sub('u',neg('v')),plus('u','v'))
        sign = law('au','DV',g('a',neg('u')),neg(g('a','u')))
        product = law('abu','DDV',g('a',g('b','u')),g(mul('a','b'),'u'))
        anti = law('u','V',f('y',f('x','u')),neg(f('x',f('y','u'))))
        each = neg(g(mul(app('q','x'),app('q','y')),'s'))
        return telescope(world+[('q',arrow('A','D')),scaling]+arithmetic+[
            ('mul',arity('D','D','D')),('split',split),('negative',negative),('twice',twice),
            ('minus',minus),('sign',sign),('product',product),('square',echo)]+inputs+[('anti',anti)],
            eq(comm('x','y',comm('x','y','s')),plus(plus(each,each),plus(each,each))))
    world += [('k',arity('A','A','D')),scaling]
    merge = law('auv','AVV',sum_of_actions,on_sum)
    def cross(a,b,u):
        return plus(f(a,f(b,u)),f(b,f(a,u)))
    def mixed(a,b,u):
        return g(app('k',a,b),u)
    if name == 'polar':
        def join(a,b):
            return app('join',a,b)
        def total(a,b):
            return app('plus',a,b)
        combine = law('abu','AAV',plus(f('a','u'),f('b','u')),f(join('a','b'),'u'))
        scalar = law('abu','DDV',g(total('a','b'),'u'),plus(g('a','u'),g('b','u')))
        invert = law('uv','VV',neg(plus('u','v')),plus(neg('u'),neg('v')))
        shuffle = law('uvwr','VVVV',plus(plus('u','v'),plus('w','r')),
            plus(plus('u','w'),plus('r','v')))
        cancel = quantify(bind('uvwr','VVVV'),arity(eq('u','v'),
            eq(plus('u','w'),plus('v','r')),eq('w','r')))
        polar = quantify(bind('ab','AA'),substitution('D',app('q',join('a','b')),
            total(total(app('q','a'),app('q','b')),app('k','a','b'))))
        return telescope(world+[('add',binary),('neg',arrow('V','V')),('join',arity('A','A','A')),
            ('q',arrow('A','D')),('plus',arity('D','D','D')),('merge',merge),('combine',combine),
            ('scalar',scalar),('invert',invert),('shuffle',shuffle),('cancel',cancel),
            ('polar',polar),('square',echo)]+inputs,eq(cross('x','y','s'),neg(mixed('x','y','s'))))
    if name == 'commutator':
        split = law('auv','AVV',f('a',sub('u','v')),sub(f('a','u'),f('a','v')))
        central = law('adu','ADV',f('a',g('d','u')),g('d',f('a','u')))
        anti = law('abu','AAV',cross('a','b','u'),neg(mixed('a','b','u')))
        insert = law('uvw','VVV',sub('u','w'),sub(plus('u','v'),plus('v','w')))
        grid = law('uvwr','VVVV',sub(sub('u','v'),sub('w','r')),sub(sub('u','w'),sub('v','r')))
        signs = law('uv','VV',sub(neg('u'),neg('v')),sub('v','u'))
        minus = law('uv','VV',sub('u','v'),plus('u',neg('v')))
        reverse = law('uv','VV',neg(sub('u','v')),sub('v','u'))
        lhs = sub(comm('x','y',f('z','s')),f('z',comm('x','y','s')))
        part = sub(mixed('x','z',f('y','s')),mixed('y','z',f('x','s')))
        return telescope(world+arithmetic+[('merge',merge),('split',split),('negative',negative),
            ('central',central),('anti',anti),('insert',insert),('grid',grid),('signs',signs),
            ('minus',minus),('reverse',reverse)]+bind('xyzs','AAAV'),('id','V',lhs,plus(part,part)))
    raise ValueError(name)

def expected_interaction_reading(name):
    signal = arrow('I','D')
    def mul(a,b):
        return app('mul',a,b)
    def neg(u):
        return app('neg',u)
    def eq(a,b):
        return substitution('D',a,b)
    def drive(a,u,i):
        return app('f',a,u,i)
    def response(a,u,i):
        return drive(a,app('f',a,u),i)
    def reading(a,u,i):
        return neg(response(a,u,i))
    def constant(d):
        return ('lam','j','I',d)
    world = [(i,UNIVERSE) for i in 'AID']+[('f',arity('A',signal,signal))]
    algebra = [('mul',arity('D','D','D')),('neg',arrow('D','D'))]
    if name == 'echo':
        unit = pi('d','D',eq('d',mul('d','one')))
        sign = quantify([('d','D'),('r','D')],eq(neg(mul('d','r')),mul('d',neg('r'))))
        agree = pi('j','I',eq(app('u','j'),app('v','j')))
        respect = quantify([('a','A'),('u',signal),('v',signal),('i','I')],
            arrow(agree,eq(drive('a','u','i'),drive('a','v','i'))))
        scaled = ('lam','j','I',mul('d',app('u','j')))
        scale = quantify([('a','A'),('d','D'),('u',signal),('i','I')],
            eq(drive('a',scaled,'i'),mul('d',drive('a','u','i'))))
        copy = quantify([('a','A'),('u',signal),('i','I')],eq(response('a','u','i'),
            response('a',constant(app('u','i')),'port')))
        reference = pi('a','A',eq(reading('a',constant('one'),'port'),app('q','a')))
        return telescope(world+[('one','D'),('port','I')]+algebra+[('unit',unit),('sign',sign),
            ('respect',respect),('scale',scale),('copy',copy),('q',arrow('A','D')),
            ('reference',reference),('x','A'),('v',signal),('i','I')],
            eq(reading('x','v','i'),mul(app('v','i'),app('q','x'))))
    if name == 'scale':
        echo = quantify([('a','A'),('u',signal),('l','I')],eq(reading('a','u','l'),
            mul(app('u','l'),app('q','a'))))
        values = [(i,'D') for i in 'abc']
        source = mul('a',mul('b','c'))
        exchange = quantify(values,eq(source,mul('b',mul('a','c'))))
        assoc = quantify(values,eq(source,mul(mul('a','b'),'c')))
        vi,wj = app('v','i'),app('w','j')
        ratio = ('id','D',mul(wj,reading('x','v','i')),mul(vi,reading('x','w','j')))
        match = eq(mul('m',reading('e','v','i')),mul('n',reading('e','w','j')))
        cancel = quantify(values[:2],arrow(eq(mul('a',app('q','e')),mul('b',app('q','e'))),
            ('id','D','a','b')))
        unique = arity(match,cancel,('id','D',mul('m',vi),mul('n',wj)))
        return telescope(world+algebra+[('q',arrow('A','D')),('echo',echo),('exchange',exchange),
            ('assoc',assoc),('v',signal),('i','I'),('w',signal),('j','I'),('x','A'),('e','A'),
            ('m','D'),('n','D'),('R',UNIVERSE),('emit',arity(ratio,unique,'R'))],'R')
    raise ValueError(name)

def expected_interaction_transport():
    def eq(l,r):
        return substitution('D',l,r)
    def edge(e,a,b):
        return app(e,app('link',a,b))
    def pair(e):
        return app('plus',edge(e,'a','b'),edge(e,app('back','a'),'b'))
    def gain(d,e):
        return app('mul',app(d,'a'),app(e,'b'))
    def weight(u):
        return app('mul',u,app('f','y'))
    binary = [('a','A'),('b','A')]
    terms = [('A',UNIVERSE),('D',UNIVERSE),('f',arrow('A','D')),('g',arrow('A','D')),
        ('back',arrow('A','A')),('link',arity('A','A','A')),('plus',arity('D','D','D')),
        ('mul',arity('D','D','D')),('outward',arrow('A','D')),('inward',arrow('A','D')),
        ('localEdge',pi('c','A',eq(app('f','c'),app('g','c')))),
        ('row',quantify(binary,eq(gain('outward','f'),pair('f')))),
        ('column',quantify(binary,eq(pair('g'),gain('inward','g')))),
        ('x','A'),('y','A'),('cancel',quantify([('u','D'),('v','D')],
            arrow(eq(weight('u'),weight('v')),('id','D','u','v'))))]
    return telescope(terms,('id','D',app('outward','x'),app('inward','x')))


SIGN_TYPES, SIGN_SPECS = sign_contracts(app,arity,pi,arrow,quantify,telescope,substitution,UNIVERSE)

BELL_TYPES, BELL_SPECS = bell_contracts(app,arity,pi,arrow,quantify,telescope,substitution,UNIVERSE)

INQUIRY_TYPES, INQUIRY_SPECS = inquiry_contracts(app,arity,pi,arrow,quantify,telescope,substitution,UNIVERSE)

BIRTH_TYPES, BIRTH_SPECS = birth_contracts(app,arity,pi,arrow,quantify,telescope,substitution,UNIVERSE)

EXCHANGE_TYPES, EXCHANGE_SPECS = exchange_contracts(app,arity,pi,arrow,quantify,telescope,substitution,UNIVERSE)

GATE_TYPES, GATE_SPECS = gate_contracts(app,arity,pi,arrow,quantify,telescope,substitution,UNIVERSE)

SUBSTRATE_TYPES, SUBSTRATE_SPECS = substrate_contracts(app,arity,pi,arrow,quantify,telescope,substitution,UNIVERSE)

ACTIVATION_TYPES, ACTIVATION_SPECS = activation_contracts(app,arity,pi,arrow,quantify,telescope,substitution,UNIVERSE)

FIRST_TYPES, FIRST_SPECS = first_contracts(app,arity,pi,arrow,quantify,telescope,substitution,UNIVERSE)

WAITING_TYPES, WAITING_SPECS = waiting_contracts(app,arity,pi,arrow,quantify,telescope,substitution,UNIVERSE)

RETENTION_TYPES, RETENTION_SPECS = retention_contracts(app,arity,pi,arrow,quantify,telescope,substitution,UNIVERSE)

SELECTION_LAW_TYPES, SELECTION_LAW_SPECS = selection_law_contracts(
    app,arity,pi,arrow,quantify,telescope,substitution,UNIVERSE)
LAW_SELECTION_TYPES, LAW_SELECTION_SPECS = law_selection_contracts(
    app,arity,pi,arrow,quantify,telescope,UNIVERSE)
SOURCE_SELECTION_TYPES, SOURCE_SELECTION_SPECS = source_selection_contracts(
    app,arity,pi,arrow,quantify,telescope,UNIVERSE)
RENEWAL_FEEDBACK_TYPES, RENEWAL_FEEDBACK_SPECS = renewal_feedback_contracts(
    app,arity,pi,arrow,quantify,telescope,UNIVERSE)
JOINT_CONTACT_TYPES, JOINT_CONTACT_SPECS = joint_contact_contracts(
    app,arity,pi,arrow,quantify,telescope,UNIVERSE)
CAUSAL_POOL_TYPES, CAUSAL_POOL_SPECS = causal_pool_contracts(
    app,arity,pi,arrow,quantify,telescope,UNIVERSE)
TRANSMISSION_TYPES, TRANSMISSION_SPECS = transmission_contracts(
    app,arity,arrow,quantify,telescope,UNIVERSE)
DEVELOPMENT_TYPES, DEVELOPMENT_SPECS = development_contracts(
    app,arity,quantify,telescope,UNIVERSE)
WORK_TYPES, WORK_SPECS = work_contracts(app,arity,quantify,telescope,UNIVERSE)
TRIPLE_TYPES, TRIPLE_SPECS = triple_contracts(app,arity,pi,arrow,telescope,UNIVERSE)
LIFT_TYPES, LIFT_SPECS = lift_contracts(app,arity,pi,arrow,quantify,telescope,UNIVERSE)
INTERVAL_TYPES, INTERVAL_SPECS = interval_contracts(app,arity,pi,arrow,quantify,telescope,UNIVERSE)
MIXTURE_TYPES, MIXTURE_SPECS = mixture_contracts(app,arity,arrow,quantify,telescope,UNIVERSE)

LOGICAL_TYPES = {
    **TRIPLE_TYPES,
    **LIFT_TYPES,
    **INTERVAL_TYPES,
    **MIXTURE_TYPES,
    **noise_types(app,arity,pi,arrow,quantify,telescope,UNIVERSE),
    **SELECTION_LAW_TYPES,
    **LAW_SELECTION_TYPES,
    **SOURCE_SELECTION_TYPES,
    **RENEWAL_FEEDBACK_TYPES,
    **JOINT_CONTACT_TYPES,
    **CAUSAL_POOL_TYPES,
    **TRANSMISSION_TYPES,
    **DEVELOPMENT_TYPES,
    **WORK_TYPES,
    **RETENTION_TYPES,
    **WAITING_TYPES,
    **FIRST_TYPES,
    **ACTIVATION_TYPES,
    **SUBSTRATE_TYPES,
    **GATE_TYPES,
    **EXCHANGE_TYPES,
    **BIRTH_TYPES,
    **INQUIRY_TYPES,
    **BELL_TYPES,
    **SIGN_TYPES,
    'interaction_transport': expected_interaction_transport,
    **{'interaction_'+name: (lambda lemma=name: expected_action_interaction(lemma))
       for name in ('commutator','polar','wiring','orthogonal')},
    **{'interaction_'+name: (lambda lemma=name: expected_interaction_reading(lemma))
       for name in ('echo','scale')},
    'selection_four': expected_selection_four,
    **{'selection_'+name: (lambda lemma=name: expected_selection_cycle(lemma))
       for name in ('balance','reserve')},
    'selection_action': expected_selection_action,
    **{'selection_'+name: (lambda lemma=name: expected_selection_calibration(lemma))
       for name in ('anchor','polar')},
    **{'selection_'+name: (lambda lemma=name: expected_selection_axes(lemma))
       for name in ('axis','complete')},
    'necessity_increment': expected_necessity_increment,
    'necessity_word': expected_necessity_word,
    'necessity_cone': expected_necessity_cone,
    'necessity_balls': expected_necessity_balls,
    'necessity_growth': expected_necessity_growth,
    'composition_local': expected_composition_local,
    'composition_scale': expected_composition_scale,
    **{'composition_'+name: (lambda lemma=name: expected_composition_response(lemma))
       for name in ('positive','minimum','erase')},
    **{'origin_'+name: (lambda lemma=name: expected_origin_path(lemma))
       for name in ('clock','rejoin','return','triangle','influence')},
    'origin_three_four': lambda: expected_origin_returns('ab','uvw'),
    'origin_two_three': lambda: expected_origin_returns('a','uv'),
    'origin_quadratic': expected_origin_quadratic,
    'origin_inverse': expected_origin_inverse,
    **{'origin_'+name: (lambda lemma=name: expected_origin_charge(lemma))
       for name in ('current','charge')},
    **{'access_'+name: (lambda lemma=name: expected_access(lemma))
       for name in ('term','blind','pulse','layer')},
    **{'risk_'+name: (lambda lemma=name: expected_risk(lemma))
       for name in ('partner','first','second','test')},
    **{'safe_'+name: (lambda lemma=name: expected_safe_learning(lemma))
       for name in ('return','test','persists','terminal','branch','necessary','shift','reflect','signal','flat')},
    **{'private_'+name: (lambda lemma=name: expected_private(lemma))
       for name in ('cancel','injective','restore','scan','recover','stays','adaptive',
                    'contrast','slide','local','row','refusal')},
    **{'memory_'+name: (lambda lemma=name: expected_memory(lemma))
       for name in ('step','separate','outside','collapse','return','split','stop')},
    **{'symbolic_'+name: (lambda lemma=name: expected_symbolic(lemma))
       for name in ('run','forward','reflect','neg','both','sound','complete')},
    **{'trace_'+name: (lambda lemma=name: expected_trace(lemma))
       for name in ('actor','stays','returns','glue','restrict','pairs','admit','lift')},
    **{'demand_'+name: (lambda lemma=name: expected_demand(lemma))
       for name in ('outside','pass','issue','triple','more')},
    **{'innovation_'+name: (lambda lemma=name: expected_innovation(lemma))
       for name in ('closed','first','escape','fixed','obstruction','barrier')},
    **{'growth_'+name: (lambda lemma=name: expected_growth(lemma))
       for name in ('disjoint','avoids','injective','least','carry','mixed','pair','exchange')},
    'cut_return': expected_cut_return,
    'cut_block': expected_cut_block,
    'cut_idle': expected_cut_idle,
    'cut_path': expected_cut_path,
    'cut_from_cycles': expected_cut_from_cycles,
    **{'cut_'+name: (lambda lemma=name: expected_cut_edge(lemma))
       for name in ('reverse','sandwich','square','refusal','single','internal')},
    'cut_meeting': expected_cut_meeting,
    'square_trace': expected_square_trace,
    'meeting_walk': expected_meeting_walk,
    'refusal_triplet': expected_refusal_triplet,
    'safe_cover': expected_safe_cover,
    'safe_witness': expected_safe_witness,
    'cut_empty': expected_cut_empty,
    'cut_append': expected_cut_append,
    'cut_closure': expected_cut_closure,
    'excess_accounting': expected_excess,
    'triangle_report': expected_triangle_report,
    'transport_report': expected_transport_report,
    'unique_completion': expected_unique_completion,
    'compute_type_update': expected_compute_type,
    'type_update_necessary': expected_type_necessary,
    'common_word_types': expected_common_word,
    'aggregate_capacity': expected_capacity,
    'pooled_nondisturbance': expected_pooled_probe,
    'prefix_weights': expected_prefix_weights,
    'coupled_hit_bound': expected_hit_bound,
    'overlap_budget': expected_overlap_budget,
    'middle_frame_cancels': expected_corner,
    'relay_triangle': expected_relay,
    'scale_minimum': expected_scale,
    'walk_empty': expected_empty,
    'walk_append': expected_append,
    'lift_priced_walk': expected_lift,
    'based_loop_composition': expected_loop,
    'ruler_on_walk': expected_ruler,
    'shared_limit_modulus': expected_limit,
    'exclude_zero_tail': expected_gap,
    'dyadic_surplus': expected_surplus,
    'reciprocal_round_trip': expected_round_trip,
    'trace_projection': expected_trace_projection,
    'faithful_decoder_fibre': expected_decoder_fibre,
    'interaction_interval': expected_interaction,
}

PORTS = ('Hole','A','B','C','D','E','F','G')

def compact(text):
    return ''.join(''.join(line.split('//')[0] for line in text.splitlines()).split())

def check_pairing_tables(source):
    """Bind every explicit finite table cell and disjoint walk slice to its formula."""
    def cyclic(i, j, combine):
        if not i or not j:
            return i + j
        return 0 if i == j else 1 + combine(i-1, j-1) % 7
    def expected_table(name, operation):
        rows = ['Label.Hole=>x']
        for i, row in enumerate(PORTS[1:], 1):
            cells = ','.join(f'Label.{column}=>Label.{PORTS[operation(i,j)]}'
                             for j, column in enumerate(PORTS))
            rows.append(f'Label.{row}=>match x {{{cells}}}')
        return f'fn {name}(a:Label,x:Label)->Label {{ match a {{' + ','.join(rows) + '}}'
    tables = {'binary': lambda i,j: i ^ j,
              'reflect': lambda i,j: cyclic(i,j,lambda a,x: 2*a-x),
              'recover': lambda i,j: cyclic(i,j,lambda x,y: 4*(x+y))}
    body = compact(source)
    for name, operation in tables.items():
        expect(body.count(compact(expected_table(name,operation))) == 1,
               'table disagrees with the address law: '+name)
    for colour in PORTS:
        fibre = (f'fn walk_{colour}(b:Label,x:Label)->Bool ensures result '
                 f'{{ binary_walk(Label.{colour},b,x) }}')
        expect(body.count(compact(fibre)) == 1, 'missing walk fibre: '+colour)

PICKS = ('Empty','Low','High')

def check_cube_tables(source):
    """Link the finite profile to the XOR cube, not just to eight boolean gates."""
    body = compact(source)
    expect(body.count('typePickisEmpty|Low|High;') == 1,'unexpected cube domain')
    for i in range(8):
        first = min(i, i ^ 7)
        choice = 'low' if first == i else 'high'
        cell = f'let p{i} = {choice}({"abcd"[first]});'
        expect(body.count(compact(cell)) == 1,'incorrect antipode: '+str(i))
        hits = ' || '.join(f'p{i ^ bit}' for bit in (0,1,2,4))
        expect(body.count(compact(f'let q{i} = {hits};')) == 1,'incorrect translated cell: '+str(i))
    for choice in PICKS:
        fibre = (f'fn cube_{choice}(b:Pick,c:Pick,d:Pick)->Bool ensures result '
                 f'{{ cube_sumset(Pick.{choice},b,c,d) }}')
        expect(body.count(compact(fibre)) == 1,'missing cube fibre: '+choice)

def check_incidence_words(source, audit):
    """Bind the finite contract's five bit patterns to the partition census."""
    body = compact(source)
    names = {8:'eight', 14:'fourteen', 16:'sixteen', 19:'nineteen', 22:'twentytwo'}
    for item in audit['partitions']:
        n = item['changes']
        bits = ' && '.join(('' if n >> i & 1 else '!')+f'd{i}' for i in reversed(range(5)))
        expect(body.count(compact(f'let {names[n]} = {bits};')) == 1, 'wrong difference word')
    expect(body.count(compact('incidence == (!underflow && spectrum)')) == 1,
           'missing converse in incidence classification')
    # Each native declaration must forward all five free bits unchanged.
    # The sixth bit is the only specialization. Verify both disjoint slices.
    for bit in (0, 1):
        wrapper = (f'fn seven_spectrum_{bit}(u0:Bool,u1:Bool,u2:Bool,t0:Bool,t1:Bool)->Bool '
                   f'ensures result {{ seven_spectrum(u0,u1,u2,t0,t1,{str(bool(bit)).lower()}) }}')
        expect(body.count(compact(wrapper)) == 1, 'incorrect incidence slice')
    slices = [(name, cases) for filename, profile, name, cases, _, _ in SPECS
              if filename == 'SevenIncidence.vr' and profile == 'finite' and name.startswith('seven_spectrum')]
    expect(sorted(slices) == [('seven_spectrum_0', 32), ('seven_spectrum_1', 32)],
           'incomplete incidence proof coverage')

def check_context_lines(source):
    # Derive every surviving four-set test from addition on addresses.
    from itertools import combinations
    addresses = range(1, 8)
    lines = {c for c in combinations(addresses, 3) if c[0] ^ c[1] ^ c[2] == 0}
    expected = set()
    for line in lines:
        label = ''.join(map(str, line))
        outside = ' || '.join('abcdefg'[i-1] for i in addresses if i not in line)
        expected.add(f'let l{label} = !({outside});')
    actual = {s.strip() for s in source.splitlines() if s.strip().startswith('let l')
              and s.strip()[5:6].isdigit()}
    expect(actual == expected and len(lines) == 7, 'incorrect zero-sum complements')
    for i in range(4):
        args = ','.join(str(bool(i & bit)).lower() for bit in (2, 1))
        body = (f'fn survivors_{i:02b}(a:Bool,b:Bool,c:Bool,d:Bool,e:Bool)->Bool '
                f'ensures result {{ survivors(a,b,c,d,e,{args}) }}')
        expect(source.count(body) == 1, 'incomplete context mask cover')


def observed_noise_checks():
    """Bind every row to geometric disjointness before the native finite check."""
    from itertools import combinations
    pairs = [''.join(p) for p in combinations('ABCDE', 2)]
    code = compact((ROOT/'ObservedNoise.vr').read_text())
    expect('typePairis'+'|'.join(pairs)+';' in code, 'unexpected omitted pairs')
    for pair in pairs:
        neighbours = [p for p in pairs if set(pair).isdisjoint(p)]
        choices = ','.join('Pair.'+p+'=>true' for p in neighbours)
        adjacency = 'fnadj_'+pair+'(y:Pair)->Bool{matchy{'+choices+',_=>false}}'
        expect(adjacency in code, 'wrong disjointness row '+pair)
        name = 'square_'+pair
        row = 'fn'+name+'(y:Pair)->Boolensuresresult{letsame=matchy{Pair.'+pair+'=>true,_=>false};'
        calls = ['adj_'+p+'(y)' for p in [pair, *neighbours]]
        test = 'check(same,'+','.join(calls)+')'
        expect(row+test+'}' in code, 'wrong intermediate pairs '+pair)
        duplicate = 'check(same,'+','.join(calls[:-1]+[calls[-2]])+')'
        yield ('ObservedNoise.vr','finite',name,len(pairs),test,duplicate)

SPECS = [
    *BELL_SPECS,
    *SIGN_SPECS,
    # Dropping the second ordered contribution halves the double commutator.
    # The reversed order in the second pass cannot be dropped.
    ('ActionInteraction.vr','pi-id','interaction_transport',None,
     'p(plus(g(link(a,b)),g(link(back(a),b))))','p(plus(g(link(a,b)),g(link(a,b))))'),
    ('ActionInteraction.vr','pi-id','interaction_commutator',None,
     'add(sub(g(k(x,z),f(y,s)),g(k(y,z),f(x,s))),sub(g(k(x,z),f(y,s)),g(k(y,z),f(x,s))))',
     'sub(g(k(x,z),f(y,s)),g(k(y,z),f(x,s)))'),
    # Diagonal calibrations do not constrain the mixed pair.
    ('ActionInteraction.vr','pi-id','interaction_polar',None,
     'p(q(join(a,b))))->p(plus(plus(q(a),q(b)),k(a,b)))',
     'p(q(join(a,a))))->p(plus(plus(q(a),q(a)),k(a,a)))'),
    # Restrict the copy test to the normalizing port.
    ('ActionInteraction.vr','pi-id','interaction_echo',None,
     'p(f(a,f(a,u),i)))->p(f(a,f(a,|j:I| u(i)),port))',
     'p(f(a,f(a,u),port)))->p(f(a,f(a,|j:I| u(port)),port))'),
    # Cancellation at x cannot rescue calibration at a silent e.
    ('ActionInteraction.vr','pi-id','interaction_scale',None,
     'p(mul(a,q(e))))->p(mul(b,q(e))))->Path<D>(a,b))->Path',
     'p(mul(a,q(x))))->p(mul(b,q(x))))->Path<D>(a,b))->Path'),
    ('ActionInteraction.vr','pi-id','interaction_wiring',None,
     'p(cascade(back(b),back(a)))','p(cascade(back(a),back(b)))'),
    ('ActionInteraction.vr','pi-id','interaction_orthogonal',None,
     'p(f(y,f(x,u))))->p(neg(f(x,f(y,u))))','p(f(y,f(x,u))))->p(f(x,f(y,u)))'),
    # Testing only self loops misses longer cycles. A return x -> x
    # need not place the tested edge x -> y on any cycle.
    ('SourceSelection.vr','pi-id','selection_balance',None,
     'edge(i,j,c),p(add(read(i),c)))->p(read(j))','edge(i,i,c),p(add(read(i),c)))->p(read(i))'),
    ('SourceSelection.vr','pi-id','selection_reserve',None,
     'm(i,add(c,t)))->m(y,r)','m(i,add(c,t)))->m(x,r)'),
    # A constant rerouting can meet the weakened equation.
    ('SourceSelection.vr','pi-id','selection_action',None,
     'p(route(preimage(t))))->p(t)','p(route(preimage(t))))->p(route(t))'),
    # Equal block lengths miss a change from 3 to 2 against the unit reference.
    ('SourceSelection.vr','pi-id','selection_anchor',None,
     'le(mul(j,u(e)),mul(i,u(x))))->le(mul(j,v(e)),mul(i,v(x)))',
     'le(mul(i,u(e)),mul(i,u(x))))->le(mul(i,v(e)),mul(i,v(x)))'),
    ('SourceSelection.vr','pi-id','selection_polar',None,
     'p(mul(a,u(z))))->p(mul(b,v(z)))','p(mul(a,u(join(z,z)))))->p(mul(b,v(join(z,z))))'),
    # Remove off-axis orthogonality or check representation only at the origin.
    ('SourceSelection.vr','pi-id','selection_axis',None,
     'other(j),p(dot(axis(j),axis(i)))','other(j),p(dot(origin,axis(i)))'),
    ('SourceSelection.vr','pi-id','selection_complete',None,
     'p(mul(k,dot(y,t))))->p(dot(w,t))','p(mul(k,dot(y,origin))))->p(dot(w,origin))'),
    # A Jacobi test repeating x in place of t cannot constrain four distinct probes.
    ('SourceSelection.vr','pi-id','selection_four',None,
     'p(add(add(k(f(x,y),f(z,t)),k(f(y,z),f(x,t))),k(f(z,x),f(y,t)))))->p(zero)',
     'p(add(add(k(f(x,y),f(z,x)),k(f(y,z),f(x,x))),k(f(z,x),f(y,x)))))->p(zero)'),
    # Drop the path to x, leave the second run idle, or forget the prefix cost.
    ('Necessity.vr','pi-id','necessity_increment',None,
     'm(go(c,i)))->m(x)','m(go(c,i)))->m(root)'),
    ('Necessity.vr','pi-id','necessity_word',None,
     'm(i,j))->m(go(a,i),go(a,j))','m(i,j))->m(go(a,i),j)'),
    ('Necessity.vr','pi-id','necessity_cone',None,
     'm(run(a,s),run(a,t),add(r,cost(a)))','m(run(a,s),run(a,t),cost(a))'),
    # A constant return map satisfies this weakened reflection condition.
    ('Necessity.vr','pi-id','necessity_balls',None,
     'Path<X>(g(i),g(j)))->Path<Y>(i,j)','Path<X>(g(i),g(j)))->Path<X>(g(i),g(j))'),
    # Removing j^n fails already for u(t) = t, v(t) = ceil(t/2), s = 1, r = 2.
    ('Necessity.vr','pi-id','necessity_growth',None,
     'emit:fn(le(power(r),mul(mul(power(j),c),v(r)))','emit:fn(le(power(r),mul(c,v(r)))'),
    ('CompositionTests.vr','pi-id','composition_local',None,
     'depends(a,i,j),depends(b,j,k)','depends(a,i,j),depends(b,k,j)'),
    ('CompositionTests.vr','pi-id','composition_scale',None,
     'm(i,u))->m(j,mul(u,d))','m(i,u))->m(j,d)'),
    ('CompositionTests.vr','pi-id','composition_positive',None,
     'backward:le(q(e),q(b))','backward:le(q(e),q(a))'),
    # Testing only x z fails even for q(n) = -n^2, x = 1, u = z = -1.
    ('CompositionTests.vr','pi-id','composition_minimum',None,
     'Path<G>(q(w),s))->le(q(z),s)','Path<G>(q(op(x,z)),s))->le(q(z),s)'),
    ('CompositionTests.vr','pi-id','composition_erase',None,
     'undo:fn<p:meta fn(X)->Type>(p(op(y,u)))->p(e)','undo:fn<p:meta fn(X)->Type>(p(op(x,u)))->p(e)'),
    ('ActionOrigins.vr','pi-id','origin_clock',None,
     'step(a,i,chosen(i),reach(i,m,seed,step))','step(a,i,chosen(i),reach(go(a,i),m,seed,step))'),
    ('ActionOrigins.vr','pi-id','origin_rejoin',None,
     'prev(|s:D| q(add(s,change(read(i),read(go(a,i))))),k)','prev(|s:D| q(add(s,change(read(i),read(i)))),k)'),
    ('ActionOrigins.vr','pi-id','origin_return',None,
     'advance(b,go(a,x),|s:D| le(clock(go(a,x)),s),ret)','advance(b,x,|s:D| le(clock(go(a,x)),s),ret)'),
    # Redirect the last step of the longer walk to u. Both cycles now
    # have the shorter length, and a rotating dial need not be fixed.
    ('ActionOrigins.vr','pi-id','origin_three_four',None,
     'wx:edge(w,x)','wx:edge(w,u)'),
    ('ActionOrigins.vr','pi-id','origin_two_three',None,
     'vx:edge(v,x)','vx:edge(v,u)'),
    ('ActionOrigins.vr','pi-id','origin_triangle',None,
     'step(a,i,add(l,t),prev)','step(a,i,t,prev)'),
    ('ActionOrigins.vr','pi-id','origin_influence',None,
     'mono(f(i),add(f(x),t),w,ih)','mono(f(i),add(f(x),t),zero,ih)'),
    ('ActionOrigins.vr','pi-id','origin_quadratic',None,
     'noThird(a,b,c,t,p,seen,h)','noThird(a,b,c,empty,p,seen,h)'),
    # A self-inverse b need not undo a. On the integers take b = 0,
    # a = t = 1 and q(n) = n squared.
    ('ActionOrigins.vr','pi-id','origin_inverse',None,
     'undo:fn<p:meta fn(X)->Type>(p(op(b,a)))->p(e)','undo:fn<p:meta fn(X)->Type>(p(op(b,b)))->p(e)'),
    ('ActionOrigins.vr','pi-id','origin_current',None,
     'emit(sub(q(a),q(c)),take(q(a),q(c))','emit(sub(q(a),q(d)),take(q(a),q(c))'),
    ('ActionOrigins.vr','pi-id','origin_charge',None,
     'shuffle(q(c),j,q(b),p,send','shuffle(q(c),j,q(a),p,send'),
    ('AccessRisk.vr','pi-id','access_pulse',None,
     'closed(u,m(u,x),inside,h)','closed(m(u,x),u,h,inside)'),
    ('AccessRisk.vr','pi-id','access_layer',None,
     'eq(|a:X| S(m(u,a)),undo(i','eq(|a:X| S(m(a,u)),undo(i'),
    ('AccessRisk.vr','pi-id','access_term',None,
     'right(|s:X| q(m(c,s))','right(|s:X| q(m(s,c))'),
    ('AccessRisk.vr','pi-id','access_blind',None,
     'inj(l,s,|p:fn(X)->Type|','inj(s,l,|p:fn(X)->Type|'),
    ('AccessRisk.vr','pi-id','risk_partner',None,
     'swap(u,m(u,a),S,hit)','swap(m(u,a),u,S,hit)'),
    ('AccessRisk.vr','pi-id','risk_first',None,
     'pair,ok(S(m(u,x)))','pair,ok(S(m(x,u)))'),
    ('AccessRisk.vr','pi-id','risk_second',None,
     'parallel(v,u,m(u,x),S,vu,vy,again(u,x,ux)','parallel(v,u,m(u,x),S,vu,vy,ux'),
    ('AccessRisk.vr','pi-id','risk_test',None,
     'undo(u,x,p,undo(v,m(u,x),|s:X| p(m(u,s)),k))','undo(u,x,p,k)'),
    ('PrivateObservation.vr','pi-id','safe_signal',None,
     'connect(u,x,old)','connect(u,i,old)'),
    ('PrivateObservation.vr','pi-id','safe_flat',None,
     'closed(u,i,old,a)','closed(i,u,a,old)'),
    ('PrivateObservation.vr','pi-id','safe_return',None,
     'undo(u,x,p,hit(|s:X| p(m(u,s))','undo(u,x,p,hit(|s:X| p(m(x,s))'),
    ('PrivateObservation.vr','pi-id','safe_test',None,
     'witness(ux,again(u,x,ux),undo(u,x)','witness(ux,ux,undo(u,x)'),
    ('PrivateObservation.vr','pi-id','safe_persists',None,
     'shift(u,m(u,x),y,back','shift(u,m(u,x),m(u,y),back'),
    ('PrivateObservation.vr','pi-id','safe_terminal',None,
     'matchRead(m(x,a),ux,uy,hit)','matchRead(m(y,a),ux,uy,hit)'),
    ('PrivateObservation.vr','pi-id','safe_branch',None,
     'forward(u,a,b,m(u,j),all(j,pair)','forward(u,a,b,j,all(j,pair)'),
    ('PrivateObservation.vr','pi-id','safe_necessary',None,
     'on(m(u,i),m(u,j),fi,fj,si,sj)','off(m(u,i),m(u,j),fi,fj,si,sj)'),
    ('PrivateObservation.vr','pi-id','safe_shift',None,
     'tag(m(u,y),m(u,x),parallel','tag(m(u,x),m(u,y),parallel'),
    ('PrivateObservation.vr','pi-id','safe_reflect',None,
     'again(u,x,ux),again(u,y,uy),pair','ux,uy,pair'),
    ('PrivateObservation.vr','pi-id','private_cancel',None,
     'same(|s:X| p(m(u,s))','same(|s:X| p(m(x,s))'),
    ('PrivateObservation.vr','pi-id','private_injective',None,
     'ih(cancel(u,run(v,x),run(v,y),','ih(cancel(u,run(v,y),run(v,x),'),
    ('PrivateObservation.vr','pi-id','private_restore',None,
     'undo(v,m(u,x),|s:X| p(m(u,s)),h)','undo(v,m(v,x),|s:X| p(m(u,s)),h)'),
    ('PrivateObservation.vr','pi-id','private_scan',None,
     'local(run(w,i),run(w,j),R','local(i,j,R'),
    ('PrivateObservation.vr','pi-id','private_recover',None,
     'actual(k,q,prefix,a)','valid(k,q,prefix,a)'),
    ('PrivateObservation.vr','pi-id','private_stays',None,
     'closed(u,m(u,x),inside,hit)','closed(u,u,inside,inside)'),
    ('PrivateObservation.vr','pi-id','private_adaptive',None,
     'same(|f:D| q(next(f,h(i))),s)','same(|f:D| q(next(f,h(j))),s)'),
    ('PrivateObservation.vr','pi-id','private_contrast',None,
     'differ(b,|t:Type|','differ(a,|t:Type|'),
    ('PrivateObservation.vr','pi-id','private_slide',None,
     'parallel(m(x,z),x,y,q','parallel(m(y,z),x,y,q'),
    ('PrivateObservation.vr','pi-id','private_local',None,
     'hit(two(u,z),','hit(two(z,u),'),
    ('PrivateObservation.vr','pi-id','private_row',None,
     'left(R,l,rc,|u:U| moved(R,u)','left(R,l,rc,|u:U| rc(u)'),
    ('PrivateObservation.vr','pi-id','private_refusal',None,
     'target(t,f,ua(t,stop),ub(t,stop))','target(t,f,ub(t,stop),ua(t,stop))'),
    ('SuccessfulMemory.vr','pi-id','memory_step',None,
     'same(|s:A| p(next(u,s))','same(|s:A| p(next(x,s))'),
    ('SuccessfulMemory.vr','pi-id','memory_separate',None,
     'parallel(m(x,a),x,y,W,left,right,diff','parallel(m(y,a),x,y,W,left,right,diff'),
    ('SuccessfulMemory.vr','pi-id','memory_outside',None,
     'invariant(k,x,p,h)','invariant(k,y,p,h)'),
    ('SuccessfulMemory.vr','pi-id','memory_collapse',None,
     'outside(x,y,q,fx,fy,v)','outside(x,x,q,fx,fx,v)'),
    ('SuccessfulMemory.vr','pi-id','memory_return',None,
     'carry(u,m(u,a),m(u,b),p','carry(u,m(u,b),m(u,a),p'),
    ('SuccessfulMemory.vr','pi-id','memory_split',None,
     'outside(x,i,p,fresh,no,same(p,h))','outside(x,i,p,fresh,no,h)'),
    ('SuccessfulMemory.vr','pi-id','memory_stop',None,
     'update(a,read,subset(a,old)','update(b,read,current'),
    ('SymbolicAdmission.vr','pi-id','symbolic_run',None,
     'congr(e(a),e(b),c,d,l,r)','congr(e(b),e(a),d,c,r,l)'),
    ('SymbolicAdmission.vr','pi-id','symbolic_forward',None,
     'push(x,y,test)','push(y,x,test)'),
    ('SymbolicAdmission.vr','pi-id','symbolic_reflect',None,
     'inj(x,y,back','inj(y,x,back'),
    ('SymbolicAdmission.vr','pi-id','symbolic_neg',None,
     'no(T,rev(b))','no(T,b)'),
    ('SymbolicAdmission.vr','pi-id','symbolic_both',None,
     'emit(l(a),r(b))','emit(r(b),l(a))'),
    ('SymbolicAdmission.vr','pi-id','symbolic_sound',None,
     'extend(z,out,yes)','extend(z,out,openSlot)'),
    ('SymbolicAdmission.vr','pi-id','symbolic_complete',None,
     'outside(space(z,out),extend(z,out,witness))','outside(space(z,out),witness)'),
    ('TraceAdmission.vr','pi-id','trace_actor',None,
     'row(|z:site| go(x,z)==u','row(|z:site| go(z,x)==u'),
    ('TraceAdmission.vr','pi-id','trace_stays',None,
     'closed(u,x,old,inside)','closed(x,u,inside,old)'),
    ('TraceAdmission.vr','pi-id','trace_returns',None,
     'swap(u,x,W,back)','swap(x,u,W,back)'),
    ('TraceAdmission.vr','pi-id','trace_glue',None,
     'observed(p,undo(x(a),u,','observed(p,undo(x(i),u,'),
    ('TraceAdmission.vr','pi-id','trace_restrict',None,
     'allRows(j,p,h)','allRows(i,p,h)'),
    ('TraceAdmission.vr','pi-id','trace_pairs',None,
     'sound(b,u,j,p,ok,rep,h)','sound(b,u,i,p,ok,rep,h)'),
    ('TraceAdmission.vr','pi-id','trace_admit',None,
     'complete(go(x(a),y(a)),','complete(go(y(a),x(a)),'),
    ('TraceAdmission.vr','pi-id','trace_lift',None,
     'preserve(u,x(i),|t:big|','preserve(x(i),u,|t:big|'),
    ('JointDemand.vr','pi-id','demand_outside',None,
     'pass(u,R,old,cal(u,old))','pass(u,R,old,old)'),
    ('JointDemand.vr','pi-id','demand_pass',None,
     'reflect(x,u,x,join','reflect(x,u,u,join'),
    ('JointDemand.vr','pi-id','demand_issue',None,
     'congruent(a,rep(u),rep(x),matchU)','congruent(a,rep(u),rep(u),matchU)'),
    ('JointDemand.vr','pi-id','demand_triple',None,
     'pxy(go(x,y),t,eq','py(go(x,y),t,eq'),
    ('JointDemand.vr','pi-id','demand_more',None,
     'undo(x,y,p,h)','undo(y,x,p,h)'),
    ('Innovation.vr','pi-id','innovation_closed',None,
     'closed(i,j,a,d),preserve','closed(j,i,d,a),preserve'),
    ('Innovation.vr','pi-id','innovation_first',None,
     'eq(W,closed(i,j,a,d))','eq(W,closed(j,i,d,a))'),
    ('Innovation.vr','pi-id','innovation_escape',None,
     'witness(o,b,ok,all,no)','witness(o,b,ok,all,outside)'),
    ('Innovation.vr','pi-id','innovation_fixed',None,
     'equiv(g,o,b,b,p,ok,ok,stable,h)','equiv(g,o,b,b,|x:site| p(shift(g,x)),ok,ok,stable,h)'),
    ('Innovation.vr','pi-id','innovation_obstruction',None,
     'equiv(g,o,b,b,p,ok,ok,fixed(g),h)','h'),
    ('Innovation.vr','pi-id','innovation_barrier',None,
     'stable(g,b(k),q,old(k,live),v)','stable(g,shift(g,b(k)),q,old(k,live),v)'),
    ('Growth.vr','pi-id','growth_disjoint',None,
     'undo(x,u,W,swap','undo(u,x,W,swap'),
    ('Growth.vr','pi-id','growth_avoids',None,
     'fixed(u,W,same','fixed(x,W,same'),
    ('Growth.vr','pi-id','growth_injective',None,
     'z==y,undo(u,y,','z==y,undo(u,x,'),
    ('Growth.vr','pi-id','growth_least',None,
     'closed(u,j,seed,extend(j,h))','closed(j,u,extend(j,h),seed)'),
    ('Growth.vr','pi-id','growth_carry',None,
     'square(i,j,k,l,r,b,link,right,left)','square(i,j,k,l,b,r,link,right,left)'),
    ('Growth.vr','pi-id','growth_mixed',None,
     'step(y,x,apart)','step(x,y,apart)'),
    ('Growth.vr','pi-id','growth_pair',None,
     'address(x,y,a,|b:site|','address(y,x,a,|b:site|'),
    ('Growth.vr','pi-id','growth_exchange',None,
     'undo(j,u,V,swap','undo(u,j,V,swap'),
    ('CutPaths.vr','pi-id','cut_return',None,
     'yz(pred,reflect(x,y,y,z,pred,first,second,yz,start))','yz(pred,start)'),
    ('CutPaths.vr','pi-id','cut_block',None,
     'closed(a,shift(x),h)','closed(a,x,h)'),
    ('CutPaths.vr','pi-id','cut_idle',None,
     'go(b,x)==go(b,w),@builtin_refl','go(b,x)==go(a,w),@builtin_refl'),
    ('CutPaths.vr','pi-id','cut_path',None,
     'observed(i,a,j,|b:bit|','observed(j,a,i,|b:bit|'),
    ('CutPaths.vr','pi-id','cut_from_cycles',None,
     'close(x,a,y,link)','close(y,a,x,link)'),
    ('CutEdges.vr','pi-id','cut_reverse',None,
     'two(x,y,r,t,|b:label|','two(x,y,t,r,|b:label|'),
    ('CutEdges.vr','pi-id','cut_sandwich',None,
     'four(u,x,y,v,r,q,t,','four(u,x,y,v,r,t,q,'),
    ('CutEdges.vr','pi-id','cut_square',None,
     'reverse(y,q,u,yu),reverse(x,r,y,xy),xw','reverse(y,q,u,yu),xy,xw'),
    ('CutEdges.vr','pi-id','cut_refusal',None,
     'sandwich(u,x,y,v,r,q,','sandwich(u,x,y,v,q,r,'),
    ('CutEdges.vr','pi-id','cut_single',None,
     'row(y,r,s,|a:label|','row(x,r,s,|a:label|'),
    ('CutEdges.vr','pi-id','cut_internal',None,
     'closed(x,y,u,r,start,finish,','closed(x,y,u,r,finish,start,'),
    ('CutEdges.vr','pi-id','cut_meeting',None,
     'miss_l(hit(go(k,l)),b)','miss_k(hit(go(k,l)),b)'),
    ('CutControls.vr','finite','cut_mask',16,
     'let delta = x!=y','let delta = x!=z'),
    ('CutControls.vr','finite','cut_bits',8,
     'let cancel = (((u!=v)!=w)==false)','let cancel = (((u!=w)!=w)==false)'),
    ('CutControls.vr','finite','cut_four',16,
     'let fourth = d!=a','let fourth = d!=b'),
    ('CutControls.vr','finite','star_domain',25,
     'let l = lo(x)!=(hi(k) || lo(k))','let l = lo(x)!=lo(k)'),
    ('CutControls.vr','finite','star_meeting',25,
     'let ba = step(b,step(a,Node.Hub))','let ba = step(a,step(b,Node.Hub))'),
    ('CutControls.vr','finite','star_limits',5,
     'let missing = !same(step(k,Node.A),Node.C)','let missing = !same(step(k,Node.A),Node.B)'),
    ('PhaseControls.vr','finite','phase_rectangle',16,
     'plus && minus','plus || minus'),
    ('PhaseControls.vr','finite','phase_edge',32,
     'let right = (c!=d)!=common','let right = c!=d'),
    ('PhaseControls.vr','finite','phase_pentagon',32,
     'let ea = e!=a','let ea = e!=b'),
    ('OrbitFold.vr','pi-id','square_trace',None,
     'ff(g(z),P,c)','ff(g(z),P,b)'),
    ('OrbitFold.vr','pi-id','meeting_walk',None,
     'step(b,a,reverse(a,b,link),at_b)','step(b,a,link,at_b)'),
    ('OrbitFold.vr','pi-id','refusal_triplet',None,
     'cross(pred,w)','cross(pred,v)'),
    ('OrbitFold.vr','pi-id','safe_cover',None,
     'image(turn(x),repeatable(x,ok)','image(turn(x),ok'),
    ('OrbitFold.vr','pi-id','safe_witness',None,
     'flip(b,right,hb)','flip(b,right,ha)'),
    ('OrbitControls.vr','finite','orbit_bit',8,
     'let w = u!=s','let w = u!=r'),
    ('OrbitControls.vr','finite','refusal_radius',8,
     'blocked(punctured,x,y) || f || g','blocked(punctured,x,y) && (f || g)'),
    ('OrbitControls.vr','finite','orbit_reach',32,
     'direct || fg || gf','direct || (fg && gf)'),
    ('OrbitControls.vr','finite','repeated_image',81,
     'equal_image(a,b) || equal_image(a,c) || equal_image(a,d)','equal_image(a,c) || equal_image(a,d)'),
    ('OrbitControls.vr','finite','orbit_sum',32,
     'y!=(t && second)','y!=(t && first)'),
    ('OrbitControls.vr','finite','visible_difference',8,
     'let use_second = a && !b && !c','let use_second = !a && b && !c'),
    ('OrbitControls.vr','finite','uniform_flip',27,
     'let low_constant = (!low(a)==low(b))','let low_constant = (low(a)==low(b))'),
    ('ContextChecks.vr','finite','one_exception',32,
     '((x!=d)!=bad)','(x!=d)'),
    ('ContextChecks.vr','finite','image_step',16,
     '(u!=ax) || (v!=ay)','(u!=ax) && (v!=ay)'),
    *(('ContextChecks.vr','finite',f'survivors_{i:02b}',32,
       'let r1 = (p1!=q1)!=carry','let r1 = (p1!=q1)==carry') for i in range(4)),
    ('SevenRefinement.vr','pi-id','cut_empty',None,'proof = base;','proof = step;'),
    ('SevenRefinement.vr','pi-id','cut_append',None,
     'step(last,new_column,trace(P,step,base))','step(last,new_column,base)'),
    ('SevenRefinement.vr','pi-id','cut_closure',None,
     'intertwine(p,c,member,closed(labels(p),c,ih))','closed(labels(p),c,ih)'),
    ('SevenRefinement.vr','pi-id','excess_accounting',None,
     'plus(colours,x),edge_total','plus(labels,x),edge_total'),
    ('SevenIncidence.vr','finite','refine_cut',32,
     'if old { left==right }','if !old { left==right }'),
    ('SevenIncidence.vr','finite','opposite',16,
     'let third = (a!=d)==(b!=c)','let third = (a!=d)==(b!=d)'),
    ('SevenIncidence.vr','finite','no_shared_triple',32,
     'let right = (a!=b)==(c!=y)','let right = (a!=b)==(c!=x)'),
    ('SevenIncidence.vr','finite','pencil',8,'let c = u==v','let c = u!=v'),
    ('SevenIncidence.vr','finite','fibre_mass',8,
     'let triple = x && y && z','let triple = x && y'),
    *(('SevenIncidence.vr','finite',f'seven_spectrum_{bit}',32,
       'let a1 = u1!=t0','let a1 = u1==t0') for bit in (0, 1)),
    ('ProbeTransport.vr','pi-id','triangle_report',None,
     'rewrite(telescope); rewrite(first)','rewrite(first)'),
    ('ProbeTransport.vr','pi-id','transport_report',None,'induction path; exact(input)','exact(input)'),
    ('ProbeTransport.vr','pi-id','unique_completion',None,'left(i,prop,input)','right(i,prop,input)'),
    ('ProbeControls.vr','finite','telescope_cut',8,'before!=after','before==after'),
    ('ProbeControls.vr','finite','path_substitution',64,'!(first && second)','!(first || second)'),
    *observed_noise_checks(),
    *(('CubeControls.vr','finite','cube_'+choice,27,
       'let q7 = p7 || p6 || p5 || p3', 'let q7 = p7 || p6 || p5 || p7')
      for choice in ('Empty','Low')),
    ('CubeControls.vr','finite','cube_High',27,
     'let q0 = p0 || p1 || p2 || p4','let q0 = p0 || p1 || p2 || p0'),
    ('AccessControls.vr','finite','resolves',16,'if probe { latent }','if probe { visible }'),
    ('AccessControls.vr','finite','triangle_witness',64,'|| (direct!=c)','|| (direct!=direct)'),
    ('ReferenceControls.vr','finite','compare_sources',8,'mask!=second','mask==second'),
    ('ReferenceControls.vr','finite','triangle_closes',8,'fits_triangle(a,b,c,true,true);','fits_triangle(a,b,c,true,false);'),
    ('ProcessControls.vr','finite','marginal_support',8,'else { true };','else { false };'),
    ('ProcessControls.vr','finite','joint_equal',4,'seed==right','!seed==right'),
    ('CapacityBudget.vr','pi-id','aggregate_capacity',None,
     'add_le(x,y,hit(i),trace(i),ih,local(i,entry))','add_le(x,y,hit(i),trace(i),local(i,entry),ih)'),
    ('CapacityControls.vr','finite','seven_slot_triplet',8,
     'let s = pack7(x,y,z)','let s = pack7(z,y,x)'),
    ('CapacityControls.vr','finite','three_bit_triplet',8,
     'let third_read = second_read!=third_cell','let third_read = first_read!=third_cell'),
    ('CapacityControls.vr','finite','three_correct_bound',8,
     'let joint = a && b && c','let joint = a && !b && c'),
    ('PracticeComparison.vr','pi-id','pooled_nondisturbance',None,
     'rewrite(conserve_a); rewrite(conserve_b)','rewrite(conserve_b)'),
    ('PracticeComparison.vr','pi-id','prefix_weights',None,
     'same_row(h,choose(h),o,|z:weight| property(mul(x,z)),input)','input'),
    ('PracticeComparison.vr','pi-id','coupled_hit_bound',None,
     'flagged(i),ih,local(i,witness)','flagged(i),local(i,witness),ih'),
    ('PracticeComparison.vr','pi-id','overlap_budget',None,
     'mono(overlap,remainder,cap,cauchy_cap)','mono(parallel,remainder,cap,cauchy_cap)'),
    ('PracticeRivals.vr','finite','classically_masked',6,
     'if ask && mark { true }','if ask && mark { memory }'),
    ('PracticeRivals.vr','finite','context_register',180,
     'Axis.C=>first(u)},','Axis.C=>!last(u)},'),
    ('PracticeRivals.vr','finite','direct_turn',300,
     'high(s,reverse(v))','high(s,v)'),
    ('PracticeRivals.vr','finite','serial_turn',300,
     '(a && b) || (!a && !b)','(a && b) || (!a && b)'),
    ('PracticeRivals.vr','finite','classical_projective_row',162,
     'Axis.C=>far_gate(sign,u,v)},','Axis.C=>near_gate(sign,u)},'),
    ('Relay.vr','pi-id','relay_triangle',None,'right,left_run,right_run','right,right_run,left_run'),
    ('Reporting.vr','finite','indistinguishable',4,'else { next(report) }','else { report }'),
    ('Corners.vr','pi-id','middle_frame_cancels',None,'rewrite(cancel); reflexivity','reflexivity'),
    ('Arrival.vr','finite','paired_first_response',8,'|| bright(d,u,v,true)','&& bright(d,u,v,true)'),
    ('Arrival.vr','finite','middle_frame',32,'parity(v,turn),flip','v,flip'),
    ('Arrival.vr','finite','first_on_chain',9,'let c1 = w || e','let c1 = w && e'),
    ('Arrival.vr','finite','clock_minor',16,'delay_product(a,d),delay_product(b,c)','delay_product(a,c),delay_product(b,d)'),
    ('Arrival.vr','finite','center_readout',4,'bright(doublet,false,false,external_flip)','bright(false,false,false,external_flip)'),
    ('Coarsening.vr','pi-id','scale_minimum',None,'realize(c,coarse_run)','realize(f,fine_run)'),
    ('Coarsening.vr','pi-id','based_loop_composition',None,'rewrite(hu); reflexivity','reflexivity'),
    ('CycleControls.vr','finite','separate_conjugacies',3,'intertwines_at(Gauge.R,c,true)','intertwines_at(Gauge.R2,c,true)'),
    ('CycleControls.vr','finite','no_common_gauge',6,'Red,false) && intertwines_at','Red,false) || intertwines_at'),
    ('CycleControls.vr','finite','observe',4,'let p1 = a || (merged && c)','let p1 = a || c'),
    ('CycleControls.vr','finite','four_route_readout',8,'let bit = u && !lose_bit','let bit = u'),
    ('PortFold.vr','pi-id','walk_empty',None,'proof = initial;','proof = zero;'),
    ('PortFold.vr','pi-id','walk_append',None,'passage,walk(M,step,initial)','passage,initial'),
    ('PortFold.vr','pi-id','lift_priced_walk',None,'supply(i,j,d,y,answer,link','supply(i,j,d,x,answer,link'),
    ('CycleControls.vr','finite','boundary_needs_history',2,'let f2 = next_far(b1,n1,f1)','let f2 = f1'),
    ('CycleControls.vr','finite','refinement_read',48,'Port.B=>delay_a || delay_c','Port.B=>delay_a'),
    ('Continuum.vr','pi-id','ruler_on_walk',None,'link_bound(i,j,d,link),prefix','prefix,link_bound(i,j,d,link)'),
    ('Continuum.vr','pi-id','shared_limit_modulus',None,'y,right(ready_probes','y,left(ready_probes'),
    ('Continuum.vr','pi-id','exclude_zero_tail',None,'zero_tail(common,later_right)','zero_tail(common,later_left)'),
    ('Continuum.vr','pi-id','dyadic_surplus',None,'twice(reserve(i)),pay(i,cert)','twice(reserve(i)),extend(i,cert)'),
    ('PeriodicControls.vr','finite','periodic_arrival',16,'let d1 = c0 || e0 || (bypass && a0)','let d1 = c0 || e0'),
    ('PeriodicControls.vr','finite','dyadic_threshold',32,'let d3 = c2 != (!a2 && !b2)','let d3 = !c2'),
    ('Continuum.vr','pi-id','reciprocal_round_trip',None,'induction symmetric_p; exact(half_cancel','exact(half_cancel'),
    ('PeriodicControls.vr','finite','reserve_arithmetic',64,'let paid = r || (!r_next && !e)','let paid = r || !e'),
    ('PeriodicControls.vr','finite','square_read',8,'let d1 = b0 || c0 || (diagonal && a0)','let d1 = b0 || c0'),
    ('BreathTrace.vr','pi-id','trace_projection',None,'pred(update(e,w)),local(e,x,pred,h)','pred(w),local(e,x,pred,h)'),
    ('BreathTrace.vr','pi-id','faithful_decoder_fibre',None,'rewrite(indistinguishable); reflexivity','reflexivity'),
    ('BreathPractice.vr','finite','count_step',40,'Ordinal.Nine=>Ordinal.Z','Ordinal.Nine=>Ordinal.Nine'),
    ('BreathPractice.vr','finite','paired_items',80,'track(n,true,false)','track(n,true,true)'),
    ('BreathPractice.vr','finite','missed_updates',40,'if miss_second { first }','if miss_first { first }'),
    ('BreathPractice.vr','finite','reset_alignment',20,'next_count(Ordinal.Z) } else { Ordinal.Z','Ordinal.Z } else { Ordinal.Z'),
    ('BreathPractice.vr','finite','nuisance_leak',8,'if leak { !first_cue }','if leak { first_cue }'),
    ('BreathPractice.vr','finite','cue_increases_ceiling',81,'let second = greater_mass(e1,o1)','let second = greater_mass(e0,o0)'),
    ('BreathTrace.vr','pi-id','interaction_interval',None,'history_floor,phase_ceiling)','history_floor,phase_floor)'),
    ('PracticeDecision.vr','finite','completion_range',12,'proposed == finish_record(r,true)','proposed == finish_record(r,false)'),
    ('PracticeDecision.vr','finite','joint_gate',243,'Position.Above=>higher(floor_follow)','Position.Above=>!lower(floor_follow)'),
    ('TypeTransport.vr','pi-id','compute_type_update',None,
     'stable(e,p,rep(tag(p)),section)','stable(e,p,p,section)'),
    ('TypeTransport.vr','pi-id','type_update_necessary',None,
     'rewrite(same); reflexivity','reflexivity'),
    ('TypeTransport.vr','pi-id','common_word_types',None,
     'tag(u)==tag(v),stable,same','tag(u)==tag(u),stable,same'),
    ('TypeControls.vr','finite','reversible_addresses',49,
     'Point.Two=>Point.One','Point.Two=>Point.Two'),
    ('TypeControls.vr','finite','swap_breaks_type',8,
     '!(fits_left && fits_right)','!(fits_left || fits_right)'),
    ('TypeControls.vr','finite','exchange_transports_type',49,
     'Point.Five=>Point.Six,Point.Six=>Point.Five','Point.Five=>Point.Five,Point.Six=>Point.Six'),
    ('VisibleControls.vr','finite','binary_pairing',64,
     'same(binary(y,x),a)','same(binary(y,x),x)'),
    *(('VisibleControls.vr','finite','walk_'+colour,64,
       'same(z,binary(close,x))','same(z,binary(close,b))') for colour in PORTS),
    ('VisibleControls.vr','finite','cyclic_pairing',64,
     'same(recover(x,y),a)','same(recover(x,y),x)'),
    ('VisibleControls.vr','finite','cyclic_walk',8,
     'let w = reflect(Label.A,Label.C)','let w = reflect(Label.A,Label.B)'),
    *INQUIRY_SPECS,
    *BIRTH_SPECS,
    *EXCHANGE_SPECS,
    *GATE_SPECS,
    *SUBSTRATE_SPECS,
    *ACTIVATION_SPECS,
    *FIRST_SPECS,
    *WAITING_SPECS,
    *RETENTION_SPECS,
    *SELECTION_LAW_SPECS,
    *LAW_SELECTION_SPECS,
    *SOURCE_SELECTION_SPECS,
    *RENEWAL_FEEDBACK_SPECS,
    *JOINT_CONTACT_SPECS,
    *CAUSAL_POOL_SPECS,
    *TRANSMISSION_SPECS,
    *DEVELOPMENT_SPECS,
    *WORK_SPECS,
    ('CarrierLaw.vr','finite','returns',8,'let fourth = b!=third','let fourth = a!=third'),
    ('CarrierLaw.vr','finite','early_stop',128,'(j==k)','(j==i)'),
    ('CarrierLaw.vr','finite','swapped',16,'let q = a!=d','let q = a!=c'),
    ('CarrierLaw.vr','finite','revisit',16,'paid5||v','paid5||u'),
    ('CarrierLaw.vr','finite','associator',64,'l!=r','l==r'),
    ('ReportCode.vr','finite','fault_position',128,'(a!=d)','(b!=d)'),
    ('ReportCode.vr','finite','arbitrary_report',128,'z6!=z1','z6!=z2'),
    ('SignObstruction.vr','finite','gauge_rectangle',64,'(j!=v)!=h','(j!=v)!=k'),
    ('SignObstruction.vr','finite','four_readings',16,'x16!=x24','x16!=x14'),
    ('SignObstruction.vr','finite','column_change',8,'(b!=c)','(b==c)'),
    ('SignObstruction.vr','finite','sign_exchange',64,'(u!=c)','(u==c)'),
    ('SignObstruction.vr','finite','triangle_shift',512,'(c!=p)','(c==p)'),
    ('SignObstruction.vr','finite','triangle_return',8,'c!=a','c==a'),
    ('DecisionMargin.vr','finite','split_cover',8,'(vote==one)','(vote==zero)'),
    ('DecisionMargin.vr','finite','remaining_cost',16,'if paid','if !paid'),
    ('DecisionMargin.vr','finite','mixed_pair',8,'(reply==a)','(reply!=a)'),
    ('DecisionMargin.vr','finite','common_reply',8,'!(x&&y&&z)','!(x&&y)'),
    *TRIPLE_SPECS,
    *noise_specs(),
    *LIFT_SPECS,
    *INTERVAL_SPECS,
    *MIXTURE_SPECS,
]

def replay(checker, profile, source, theorem):
    request = dict(profile='verum-source-'+profile+'/1', source=source, declaration=theorem)
    cmd = subprocess.run([checker,'--worker'],input=json.dumps(request),text=True,
                         capture_output=True,check=True,timeout=90)
    report = json.loads(cmd.stdout)
    expect(report['source']['sha256']==digest(source.encode()),'source digest mismatch')
    expect(report['source']['declaration']==theorem,'wrong declaration')
    return report


def verify(checker, profile, source, name, cases, mutant):
    """One acceptance and mutation gate for static and generated source."""
    actual=replay(checker,profile,source,name)
    expect(actual['status']=='verified' and actual['native']['accepted'],str(actual.get('diagnostic')))
    j=actual['judgment']
    expect(j['statement']==j['certificate']['claimed_type'],'certificate binds another type')
    if cases is None:
        expect(j['statement']==LOGICAL_TYPES[name](),'unexpected named logical theorem: '+name)
    else:
        imp=actual['implementation']
        expect(imp['input_cases']==cases and imp['requires_count']==0 and imp['ensures_count']==1,
               'incomplete finite contract')
    expect(source!=mutant,'unchanged mutation')
    bad=replay(checker,profile,mutant,name)
    reason=bad['diagnostic']['code']
    expect(bad['status']=='rejected' and not bad.get('judgment') and
           reason==('type_mismatch' if cases else 'ill_typed_source'),'negative control accepted or skipped')
    if cases:
        expect(bad.get('native') and not bad['native']['accepted'],'negative bypassed native adjudication')
    print(name,'verified;',cases or 'parametric','; altered obligation rejected')
    return dict(name=name,profile=profile,cases=cases,
                source_sha256=actual['source']['sha256'],checker=actual['native']['checker'],
                statement_sha256=digest(json.dumps(j['statement'],sort_keys=True,separators=(',',':')).encode()),
                mutation_rejected=reason)


def check_registry(specs, logical_types):
    """Every receipt name denotes one declaration and one checking mode."""
    owners = {}
    parametric = set()
    for filename, _, name, cases, _, _ in specs:
        if name in owners:
            raise ValueError(f'duplicate declaration {name} in {owners[name]} and {filename}')
        owners[name] = filename
        if cases is None:
            parametric.add(name)
    diff = parametric.symmetric_difference(logical_types)
    expect(not diff, f'logical contract mismatch for {sorted(diff)}')


def main():
    from seven_partition_audit import check_seven_partitions
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('checker',type=Path,help='verum-source-replay binary')
    p.add_argument('--report',type=Path)
    args=p.parse_args()
    checker=args.checker.resolve(strict=True)
    check_registry(SPECS, LOGICAL_TYPES)
    check_bell_controls((ROOT/'BellControls.vr').read_text(),
                        (ROOT/'BellReplayControls.vr').read_text(), compact, expect)
    check_flow_controls((ROOT/'BellFlowControls.vr').read_text(), compact, expect)
    check_registration_controls((ROOT/'BellRegistrationControls.vr').read_text(), compact, expect)
    check_inquiry_controls((ROOT/'InquiryControls.vr').read_text(), compact, expect)
    check_birth_controls((ROOT/'InquiryBirthControls.vr').read_text(), compact, expect)
    check_exchange_controls((ROOT/'InquiryExchangeControls.vr').read_text(), compact, expect)
    check_gate_controls((ROOT/'InquiryAssemblyGateControls.vr').read_text(), compact, expect)
    check_substrate_controls((ROOT/'InquirySubstrateControls.vr').read_text(), compact, expect)
    check_activation_controls((ROOT/'InquiryActivationControls.vr').read_text(), compact, expect)
    check_first_controls((ROOT/'InquiryFirstControls.vr').read_text(), compact, expect)
    check_waiting_controls((ROOT/'InquiryWaitingControls.vr').read_text(), compact, expect)
    retention = check_retention_controls((ROOT/'InquiryRetentionControls.vr').read_text(), compact, expect)
    retention['source_sha256'] = digest((ROOT/'inquiry_retention_contracts.py').read_bytes())
    selection = check_selection_law_controls((ROOT/'InquirySelectionLawControls.vr').read_text(), compact, expect)
    selection['source_sha256'] = digest((ROOT/'inquiry_selection_law_contracts.py').read_bytes())
    noise = check_noise_counts(ROOT, expect)
    noise['source_sha256'] = digest((ROOT/'triple_noise_contracts.py').read_bytes())
    lift = check_lift(expect)
    lift['source_sha256'] = digest((ROOT/'triple_lift_contracts.py').read_bytes())
    lift['polynomial_source_sha256'] = digest((ROOT/'triple_ceiling.py').read_bytes())
    interval = check_interval(expect)
    grid, numerators, outputs = grid_rounding(ROOT, expect)
    interval['grid'] = grid
    interval['sources'] = {name:digest((ROOT/name).read_bytes()) for name in (
        'triple_interval_contracts.py', 'triple_pair_local.py', 'triple_free_pair.py',
        'triple_pair_design.py', 'check_observed_noise.py', 'triple_pair_grid.py', 'TripleWitness.lean')}
    check_minor((ROOT/'TripleMinor.vr').read_text(), expect)
    check_moments((ROOT/'TripleMoments.vr').read_text(), expect)
    expect((ROOT/'TripleOrientation.vr').read_text() == orientation_source(), 'wrong cofactor signs')
    check_context_lines((ROOT/'ContextChecks.vr').read_text())
    check_pairing_tables((ROOT/'VisibleControls.vr').read_text())
    check_cube_tables((ROOT/'CubeControls.vr').read_text())
    # External finite premise check, kept out of the native declaration list.
    audit = check_seven_partitions()
    check_incidence_words((ROOT/'SevenIncidence.vr').read_text(),audit)
    audit['source_sha256'] = digest((ROOT/'seven_partition_audit.py').read_bytes())
    receipt={'binary_sha256':digest(checker.read_bytes()), 'external_python_seven':audit,
             'external_python_retention':retention,
             'external_python_selection_law':selection,
             'external_python_noise':noise,
             'external_python_lift':lift,
             'external_python_interval':interval,
             'native_grid_rounding':[],
             'law_selection_contracts_sha256':digest((ROOT/'law_selection_contracts.py').read_bytes()),
             'source_selection_contracts_sha256':digest((ROOT/'source_selection_contracts.py').read_bytes()),
             'renewal_feedback_contracts_sha256':digest((ROOT/'renewal_feedback_contracts.py').read_bytes()),
             'joint_contact_contracts_sha256':digest((ROOT/'joint_contact_contracts.py').read_bytes()),
             'causal_pool_contracts_sha256':digest((ROOT/'causal_pool_contracts.py').read_bytes()),
             'transmission_contracts_sha256':digest((ROOT/'transmission_contracts.py').read_bytes()),
             'development_contracts_sha256':digest((ROOT/'development_contracts.py').read_bytes()),
             'work_contracts_sha256':digest((ROOT/'work_contracts.py').read_bytes()),
             'triple_contracts_sha256':digest((ROOT/'triple_contracts.py').read_bytes()),
             'triple_mixture_contracts_sha256':digest((ROOT/'triple_mixture_contracts.py').read_bytes()),
             'declarations':[]}
    for name,source,mutant,kind in rounding_instances(numerators,outputs,grid['denominator_bits']):
        result = verify(checker,'finite',source,name,4*54,mutant)
        receipt['native_grid_rounding'].append(dict(result,mutation=kind))
    expect(len(receipt['native_grid_rounding'])==7,'incomplete signed strip coverage')
    for filename,profile,name,cases,old,new in SPECS:
        source=(ROOT/filename).read_text()
        expect(source.count(old)==1,'ambiguous mutation')
        receipt['declarations'].append(verify(checker,profile,source,name,cases,source.replace(old,new)))
    if args.report:
        args.report.write_text(json.dumps(receipt,indent=2)+'\n')

if __name__=='__main__':
    main()
