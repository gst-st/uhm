"""Compile the actual action-observation bridge against an independently built Math Foundations."""
import argparse
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parent
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('kernel', type=Path, help='math-foundations/lean4-mf-kernel checkout (built)')
parser.add_argument('--replay-kernels', action='store_true',
                    help='replay the public theorems and their dependencies in three additional kernels')
parser.add_argument('--selection-sweep', action='store_true',
                    help='exercise comparison updates, learning, information access and event clocks on finite tables')
parser.add_argument('--origins-sweep', action='store_true',
                    help='check clocks, distance, influence and composition against independent finite controls')
args = parser.parse_args()
network = ROOT / 'network'
subprocess.run(['lake', 'build', '+PhenomenalAccess', '+SevenClassification', '+ScaleOfActions', '+JointMotion',
                '+ActionCharge', '+ActionTime', '+ResponseOrder', '+ActionMeter', '+ResponseOrigin', '+CausalGrowth', '+SourceDescent', '+CommonTurn', '+EchoOrigin',
                '+ActicaSelectionTest', '+ActicaExperiment', '+ActicaBasis', '+ActicaChains', '+ActicaRegister',
                '+ActicaOrigin', '+ActicaAlarm', '+ActicaWireExperiment', '+ActicaOrientation',
                '+ActicaPhase', '+ActicaRepeat', '+ActicaEpochSensor', '+ActicaRetentionMemory', '+BellReadback',
                '+BellBlindSpot', '+BellCycles', '+BellDrift', '+BellNormalize', '+BellAmplifier',
                '+BellOrdinal', '+BellPhase', '+BellExposure', '+BellRotor', '+BellRecovery',
                '+BellEcho', '+BellSupport', '+BellBirthRoute', '+InquiryTransport', '+InquiryStream', '+InquiryWorkshop', '+InquiryRotor',
                '+InquiryDiscovery', '+InquiryInteraction', '+InquiryLift', '+InquiryResolution', '+InquiryOrderTest', '+InquiryPhaseSpace',
                '+InquiryTurnover', '+InquirySurvey', '+InquiryBus', '+InquiryAlphabet',
                '+InquiryPort', '+InquiryNucleation', '+InquiryRack', '+InquiryCircuit', '+InquiryMixing',
                '+InquiryCofinal', '+InquiryEventBoundary', '+InquiryThreshold', '+InquiryCompression',
                '+InquiryOccurrence', '+InquiryWaiting', '+InquiryWaitingTime', '+InquiryCarry', '+InquiryProvision', '+InquirySymmetry',
                '+LawRescaling', '+LawEmergence', '+SourceOrigin', '+SourceSurvey', '+InquiryInheritance',
                '+InquiryBranching', '+InquiryReserve', '+InquiryCarrierLoop',
                *(['+InquirySeed', '+InquirySynchrony', '+InquiryDuality', '+BellForkSharp', '+ObserverCalibration', '+InteractionBound', '+DimensionMeter', '+TurnModel', '+FiniteEcho',
                   '+ActicaSearch', '+ActicaSeparation', '+ActicaResolutionCases', '+ActicaDepth'] if args.origins_sweep else [])],
               cwd=network, check=True)
# lake supplies the external package's own dependencies. Pass local paths as
# positional arguments rather than interpolating paths into shell source.
# Build the bridges in dependency order, then inspect even private declarations.
# A fresh directory prevents a stale .olean from satisfying a dependency.
modules = ('ActionAccess', 'ActicaLimits', 'ObservationDepth', 'ContextLaw',
           'ContextSpectrum', 'RefusalObservation', 'ActicaCountermodels', 'ActicaRealization',
           'CompletedCycles', 'DefectSelection', 'EndogenousActions', 'EndogenousExamples',
           'SourceGuards', 'ActicaSelection', 'ObservableCuts', 'AllActions', 'ContrastSelection',
           'ActionAtoms', 'LocalChanges', 'OrderWitness', 'UniversalProbe', 'VariationLimits',
           'RawDiagonal', 'GeneratedClosure', 'FirstVariation', 'InformationLaws', 'InformationControls',
           'ObservationInnovation', 'DualNovelty', 'SymmetryAction', 'InvariantLayer',
           'Innovation', 'JointDemand', 'DemandModels', 'AutogenyAdmission',
           'FreeLayer', 'LayerEmbedding', 'ActionFormula', 'ActionTuples',
           'AdmissionThreshold', 'AdmissionBoundary', 'ProtocolClosure', 'AdmissionChecks',
           'OrbitCount', 'SuccessfulMemory', 'InternalSignal', 'ActionGate',
           'OrderOrganization', 'ComparisonAccess', 'SelectionControls',
           'PrivateObservation', 'PrivateSource', 'AccessCut', 'SparseComparison', 'ComparisonCost',
           'SafeLearning', 'SignalAccess', 'ExposureBound', 'LocalInterface', 'RestoredProbe',
           'RiskFrontier', 'SourceBoundary', 'WeightedExposure', 'ActionExposure',
           'ActionOrigins', 'InterferenceMemory', 'ObservableMetric',
           'ActicaTranslation', 'ActicaFibre', 'ActicaPolarity', 'ActicaContextTrial', 'ActicaFeedTrial',
           'ActicaContinuation', 'ActicaBoard', 'ActicaRoutes', 'ActicaAssembly', 'ActicaInitiation',
           'ActicaBell', 'ActicaBellControl', 'ActicaReadback', 'ActicaRoutesBell', 'ActicaRouteControls',
           'ActicaRouteMemory', 'ActicaFlow', 'ActicaBias',
           'ActicaRegistration', 'ActicaEcho', 'ActicaBirth', 'ActicaInquirySelection', 'ActicaOffspring', 'ActicaRenewal', 'ActicaLoom', 'ActicaMedium', 'ActicaStart', 'ActicaWheel',
           'ActicaThreshold', 'ActicaSupport', 'ActicaIteration', 'ActicaProduction', 'ActicaHeight',
           'ActicaWaiting', 'ActicaHorizon', 'ActicaWaitingCycle', 'ActicaWaitingTrial', 'ActicaActionRecord',
           'ActicaAbsorber', 'ActicaRetention', 'ActicaSelfTrace', 'ActicaTraceControls', 'ActicaRooted', 'ActicaCovariance',
           'ActicaShiftGroup', 'ActicaSelective', 'ActicaTransportLaw',
           'ActicaLawInterval', 'ActicaLawScale', 'ActicaLawDepth', 'ActicaLawPaths',
           'ActicaLawPhase', 'ActicaSourceFreedom', 'ActicaSourceInstrument', 'ActicaSourceBridge',
           'ActicaSourceResponse', 'ActicaSourceCases', 'ActicaSourceExperiment', 'ActicaSourceSelection',
           'ActicaRenewalFeedback', 'ActicaLastLoss', 'ActicaRenewalModes', 'ActicaRenewalLineage',
           'ActicaRenewalAccess', 'ActicaRenewalExamples', 'ActicaClosedRoute',
           'ActicaJointContact', 'ActicaRouteModels', 'ActicaContactWindow',
           'ActicaCausalContact', 'ActicaCausalSelection', 'ActicaCausalPool',
           'ActicaCausalHorizon', 'ActicaCausalControls', 'ActicaCausalShares',
           'ActicaTransmission', 'ActicaInheritance', 'ActicaTransmissionThreshold',
           'ActicaReciprocalRelay', 'ActicaCapacity', 'ActicaPaidRelay', 'ActicaInheritanceCases',
           'ActicaSelfDevelopment', 'ActicaInternalActivation', 'ActicaReturnPort',
           'ActicaPoweredGrowth', 'ActicaReturnCases', 'ActicaRecurrentSupply',
           'ActicaWork', 'ActicaWorkHorizon', 'ActicaWorkPort', 'ActicaWorkControl',
           'ActicaWorkMotion', 'ActicaWorkScale', 'ActicaWorkRecharge',
           'ActicaAnchorRest', 'ActicaFirstBoundary', 'ActicaFirstHistory',
           'ActicaFirstSource', 'ActicaJointStock', 'ActicaFirstLoad',
           'ActicaOccasion', 'ActicaPossibility', 'ActicaReport', 'ActicaMultiplet',
           'ActicaPairWord', 'ActicaNeutral', 'ActicaContactOrigin',
           'ActicaRendezvous', 'ActicaContactTest', 'ActicaCrossing',
           'ActicaIssuedContact', 'ActicaMovingSilence', 'ActicaFairContact',
           'ActicaReadiness',
           'ActicaPending', 'ActicaRequestCost', 'ActicaArrowCut',
           'ActicaStored', 'ActicaFibreCost', 'ActicaPendingSource',
           'ActicaRepeatCost',
           'ActicaLateService', 'ActicaVital', 'ActicaFluctuation',
           'ActicaWindowVolume', 'ActicaReturnBudget', 'ActicaThermalSource',
           'ActicaConcentration', 'ActicaEntropyScale',
           'ActicaOrientationBias', 'ActicaCorrelationAge', 'ActicaRecordBudget',
           'ActicaCorrelationRing', 'ActicaCorrelationLaw', 'ActicaHiddenParity',
           'ActicaMeetingMemory', 'ActicaEventOrder', 'ActicaMeetingPlan',
           'ActicaArrowTransport', 'ActicaArrowAssembly', 'ActicaArrowRelay',
           'ActicaArrowBoundary', 'ActicaArrowObstruction',
           'ActicaBinaryContact', 'ActicaSignLineage', 'ActicaAncestorCount',
           'ActicaSweepBlocks', 'ActicaAgreementCost', 'ActicaSelectionLimit',
           'ActicaOrientationShare', 'ActicaRecordBirth')
with TemporaryDirectory(prefix='uhm-action-') as output:
    launch = ['lake', 'env', 'sh', '-c',
              'export LEAN_PATH="$1:$2:$LEAN_PATH"; shift 2; exec "$@"',
              'check-access', output, str(network / '.lake/build/lib/lean')]
    for source in modules:
        subprocess.run([*launch, 'lean',
                        '-DwarningAsError=true', '-R', str(ROOT),
                        '-o', str(Path(output) / f'{source}.olean'), str(ROOT / f'{source}.lean')],
                       cwd=args.kernel.resolve(), check=True)
    if args.origins_sweep:
        for sweep in ('OriginsSweep.lean', 'CompositionSweep.lean', 'DimensionSweep.lean', 'TurnSweep.lean',
                      'EchoSweep.lean', 'ActicaSweep.lean', 'ContextSweep.lean', 'ResolutionSweep.lean',
                      'InquirySweep.lean', 'AutonomySweep.lean', 'AssemblySweep.lean', 'InitiationSweep.lean',
                      'BellSweep.lean', 'EpochSweep.lean', 'RouteSweep.lean', 'FlowSweep.lean',
                      'RegistrationSweep.lean', 'InquiryLawSweep.lean', 'OffspringSweep.lean', 'RenewalSweep.lean', 'LoomSweep.lean', 'MediumSweep.lean', 'StartSweep.lean',
                      'FirstSweep.lean', 'WaitingSweep.lean'):
            subprocess.run([*launch, 'lean', '-DwarningAsError=true', str(ROOT / sweep)],
                           cwd=args.kernel.resolve(), check=True,
                           env={**os.environ, 'LEAN_ABORT_ON_PANIC': '1'})
    if args.selection_sweep:
        for sweep in ('SelectionSweep.lean', 'PrivateSweep.lean', 'RiskSweep.lean',
                      'CausalPoolSweep.lean', 'TransmissionSweep.lean', 'DevelopmentSweep.lean'):
            subprocess.run([*launch, 'lean', '-DwarningAsError=true', str(ROOT / sweep)],
                           cwd=args.kernel.resolve(), check=True)
    from network.audit_lean import INSPECT, replay
    audit = Path(output) / 'ActionAudit.lean'
    audit.write_text('import Lean\n' + ''.join(f'import {name}\n' for name in modules)
                     + INSPECT.replace('MODULE_NAMES', ', '.join('`' + name for name in modules)))
    proc = subprocess.run([*launch, 'lean', '-DwarningAsError=true', str(audit)],
                          cwd=args.kernel.resolve(), text=True, stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT)
    if proc.returncode:
        raise RuntimeError(proc.stdout)
    summary = {}
    public = set()
    for line in proc.stdout.splitlines():
        if line.startswith('CLOSURES '):
            _, name, count = line.split()
            summary[name] = int(count)
        elif line.startswith('EXPORT '):
            public.add(line.removeprefix('EXPORT '))
    if set(summary) != set(modules) or not public:
        raise RuntimeError('incomplete action bridge inventory')
    print(f'{sum(summary.values())} theorem closures in {len(modules)} bridge modules, '
          f'{len(public)} public theorems. Allowed axioms: propext, Quot.sound', flush=True)
    if args.replay_kernels:
        # Include the constructive realizations as well as the theorem inventory.
        public.update(('UHM.RefusalObservation.Rank.canonical', 'UHM.EndogenousActions.exchange',
                       'UHM.ActicaSelection.embed', 'UHM.ObservableCuts.cut', 'UHM.LocalChanges.restrict',
                       'UHM.GeneratedClosure.advance', 'UHM.GeneratedClosure.history',
                       'UHM.GeneratedClosure.rank', 'UHM.InformationLaws.mask',
                       'UHM.DualNovelty.test', 'UHM.SymmetryAction.shear',
                       'UHM.InvariantLayer.indicator', 'UHM.DemandModels.extend',
                       'UHM.DemandModels.untested', 'UHM.DemandModels.enrich',
                       'UHM.AutogenyAdmission.problem', 'UHM.FreeLayer.mul',
                       'UHM.LayerEmbedding.interpret', 'UHM.ActionFormula.admit',
                       'UHM.ActionTuples.solve', 'UHM.AdmissionThreshold.need',
                       'UHM.ProtocolClosure.escape', 'UHM.AdmissionChecks.report',
                       'UHM.OrbitCount.select', 'UHM.SuccessfulMemory.machine',
                       'UHM.ActionGate.testReturn', 'UHM.OrderOrganization.accept',
                       'UHM.ComparisonAccess.stepBoard', 'UHM.PrivateObservation.schedule',
                       'UHM.PrivateObservation.forecast', 'UHM.PrivateSource.forecastSuccess',
                       'UHM.SparseComparison.report', 'UHM.SafeLearning.learn',
                       'UHM.LocalInterface.observe', 'UHM.LocalInterface.replay',
                       'UHM.SourceBoundary.jointStep', 'UHM.SourceBoundary.marks',
                       'UHM.SourceBoundary.identify', 'UHM.RestoredProbe.finish',
                       'UHM.RestoredProbe.test', 'UHM.RestoredProbe.search',
                       'UHM.RiskFrontier.build', 'UHM.WeightedExposure.choose',
                       'UHM.ExposureBound.refusals', 'UHM.ExposureBound.exposed',
                       'UHM.ActionOrigins.events', 'UHM.ActionOrigins.compare',
                       'UHM.ActionOrigins.source', 'UHM.ActionOrigins.coincides',
                       'UHM.InterferenceMemory.apparatus', 'UHM.ObservableMetric.Lab.read',
                       'UHM.ObservableMetric.Lab.machine', 'UHM.ObservableMetric.Lab.attains',
                       'UHM.ObservableMetric.Devices.instrument', 'UHM.ActicaTranslation.add',
                       'UHM.ActicaFibre.full', 'UHM.ActicaPolarity.arena', 'UHM.ActicaPolarity.sector',
                       'UHM.ActicaPolarity.completed', 'UHM.ActicaPolarity.repeatRead',
                       'UHM.ActicaContextTrial.play', 'UHM.ActicaContextTrial.Carries',
                       'UHM.ActicaContextTrial.Returns', 'UHM.ActicaContextTrial.Matched',
                       'UHM.LawSource.machine', 'UHM.LawSource.certificate',
                       'UHM.Source.build', 'UHM.SourceFreedom.certificate', 'UHM.SourceCases.machine',
                       'UHM.SourceCases.certificate', 'UHM.Source.report', 'UHM.Source.floorAt',
                       'UHM.Source.Feedback.effective', 'UHM.Source.Feedback.result',
                       'UHM.Source.Feedback.population', 'UHM.Source.Feedback.countOnBench',
                       'UHM.Source.Feedback.onceModes', 'UHM.Source.Feedback.runRoute',
                       'UHM.Source.Feedback.callAt', 'UHM.Source.Feedback.meet',
                       'UHM.Source.Feedback.descendants', 'UHM.Source.Feedback.Realization.engine',
                       'UHM.Source.Feedback.Realization.cert', 'UHM.Source.Feedback.Realization.reserve',
                       'UHM.Source.Feedback.Realization.alternating',
                       'UHM.Source.Feedback.Pool.offer', 'UHM.Source.Feedback.Pool.slot',
                       'UHM.Source.Feedback.Pool.births', 'UHM.Source.Feedback.Pool.generation',
                       'UHM.Source.Feedback.Pool.closed', 'UHM.Source.Feedback.Pool.census',
                       'UHM.Source.Feedback.Pool.cutoffModes', 'UHM.Source.Feedback.Pool.dilute',
                       'UHM.Source.Feedback.Pool.routes',
                       'UHM.Source.Feedback.Transmission.carry', 'UHM.Source.Feedback.Transmission.litter',
                       'UHM.Source.Feedback.Transmission.population', 'UHM.Source.Feedback.Transmission.relay',
                       'UHM.Source.Feedback.Transmission.issue', 'UHM.Source.Feedback.Transmission.crowded',
                       'UHM.Source.Feedback.Capacity.mass'))
        public.update(('UHM.Development.Made', 'UHM.Development.Trap', 'UHM.Development.repeatAt',
                       'UHM.ReturnPort.contact', 'UHM.ReturnPort.pulse', 'UHM.ReturnPort.turn',
                       'UHM.ReturnPort.cycle', 'UHM.ReturnPort.quota', 'UHM.ReturnPort.available',
                       'UHM.Powered.tick', 'UHM.Powered.history', 'UHM.Powered.actual',
                       'UHM.Powered.drain', 'UHM.Powered.spent', 'UHM.Powered.Continues',
                       'UHM.Powered.issued'))
        public.update(('UHM.Work.best', 'UHM.Work.value', 'UHM.Work.store', 'UHM.Work.passive',
                       'UHM.Work.Port.table', 'UHM.Work.Port.capacity', 'UHM.Work.Port.receive',
                       'UHM.Work.Port.select', 'UHM.Work.Motion.read4', 'UHM.Work.Motion.conserved',
                       'UHM.Work.Scale.release', 'UHM.Work.Scale.pay', 'UHM.Work.Scale.ledger',
                       'UHM.Work.Port.deliver', 'UHM.Work.Port.reverse', 'UHM.Work.Port.amount'))
        public.update(('UHM.ActicaAnchorRest.model', 'UHM.ActicaAnchorRest.cert',
                       'UHM.ActicaAnchorRest.plant', 'UHM.Work.Origin.book',
                       'UHM.Work.Origin.first', 'UHM.Work.Origin.past',
                       'UHM.Work.Origin.returns', 'UHM.Work.Origin.reserve',
                       'UHM.Work.Origin.mark', 'UHM.Work.Origin.height',
                       'UHM.Work.Origin.Fork.advance', 'UHM.Work.Origin.Fork.out',
                       'UHM.Work.JointStock.table', 'UHM.Work.JointStock.charge',
                       'UHM.Work.JointStock.bridge', 'UHM.Work.JointStock.shifted',
                       'UHM.Work.JointStock.share', 'UHM.Work.JointStock.mirror',
                       'UHM.Work.JointStock.reserve', 'UHM.Work.JointStock.isolated',
                       'UHM.Work.exactReserve', 'UHM.Work.extendsMenu',
                       'UHM.Work.delayed'))
        public.update(('UHM.Occasion.Included', 'UHM.Occasion.Maximal', 'UHM.Occasion.Initial',
                       'UHM.Occasion.Conflict', 'UHM.Occasion.Possible', 'UHM.Occasion.Allowed',
                       'UHM.Occasion.Enabled', 'UHM.Occasion.polar', 'UHM.Occasion.read',
                       'UHM.Occasion.ban', 'UHM.Occasion.probe', 'UHM.Occasion.common',
                       'UHM.Occasion.compareMasks', 'UHM.PairWord.unit', 'UHM.PairWord.bal',
                       'UHM.Neutral.flip', 'UHM.Neutral.readout', 'UHM.Neutral.pair',
                       'UHM.Neutral.meter', 'UHM.Neutral.Sym', 'UHM.Neutral.Keeps',
                       'UHM.Neutral.Undo', 'UHM.Neutral.mate', 'UHM.Neutral.other',
                       'UHM.Neutral.turn', 'UHM.Neutral.edges',
                       'UHM.Multiplet.Anonymous', 'UHM.Multiplet.copies'))
        public.update(('UHM.Rendezvous.Period', 'UHM.Rendezvous.meets', 'UHM.ContactTest.run',
                       'UHM.ContactTest.First', 'UHM.ContactTest.differs', 'UHM.ContactTest.apart',
                       'UHM.ContactTest.free', 'UHM.ContactTest.site', 'UHM.Crossing.ray',
                       'UHM.Crossing.localStep', 'UHM.Crossing.Quiet', 'UHM.Crossing.Test',
                       'UHM.Crossing.latch', 'UHM.Crossing.Ring.lamp', 'UHM.Crossing.Ring.prev',
                       'UHM.Crossing.Ring.next', 'UHM.Crossing.Ring.swap', 'UHM.Crossing.Ring.gate',
                       'UHM.Crossing.Ring.undo', 'UHM.IssuedContact.paid', 'UHM.IssuedContact.reply',
                       'UHM.IssuedContact.trace', 'UHM.MovingSilence.localTick', 'UHM.MovingSilence.write',
                       'UHM.MovingSilence.tick', 'UHM.MovingSilence.back', 'UHM.MovingSilence.mark',
                       'UHM.MovingSilence.openTick', 'UHM.MovingSilence.issue', 'UHM.FairContact.Quiet',
                       'UHM.FairContact.Silent', 'UHM.FairContact.Reach', 'UHM.FairContact.Block',
                       'UHM.FairContact.Blocks', 'UHM.FairContact.Circuit', 'UHM.FairContact.counter',
                       'UHM.FairContact.pass', 'UHM.FairContact.check', 'UHM.FairContact.Schedule',
                       'UHM.FairContact.Necessary', 'UHM.FairContact.unmarked'))
        public.update(('UHM.Readiness.meetsAt', 'UHM.Readiness.Often', 'UHM.Readiness.Stable',
                       'UHM.Readiness.Covers', 'UHM.Readiness.Ready', 'UHM.Readiness.Gate.memory',
                       'UHM.Readiness.Gate.out', 'UHM.Readiness.Gate.Sound',
                       'UHM.Readiness.Gate.Reliable', 'UHM.Readiness.Gate.hold'))
        public.update(('UHM.Pending.Asked', 'UHM.Pending.Reached', 'UHM.Pending.quiet',
                       'UHM.Pending.Due', 'UHM.Pending.stop', 'UHM.Pending.scan', 'UHM.Pending.Available',
                       'UHM.RequestCost.writes', 'UHM.RequestCost.pulses', 'UHM.RequestCost.tally',
                       'UHM.RequestCost.undo', 'UHM.RequestCost.advance', 'UHM.RequestCost.rewind',
                       'UHM.RequestCost.ring', 'UHM.ArrowCut.Image', 'UHM.ArrowCut.Persistent',
                       'UHM.ArrowCut.Signal', 'UHM.ArrowCut.ladder', 'UHM.ArrowCut.chain',
                       'UHM.ArrowCut.lamp', 'UHM.ArrowCut.via', 'UHM.ArrowCut.Exact',
                       'UHM.ArrowCut.closure', 'UHM.ArrowCut.returns', 'UHM.ArrowCut.Cover',
                       'UHM.ArrowCut.rank', 'UHM.ArrowCut.rises', 'UHM.ArrowCut.climb',
                       'UHM.Stored.Past', 'UHM.Stored.Access', 'UHM.Stored.Stored',
                       'UHM.Stored.Apart', 'UHM.Stored.input', 'UHM.Stored.record',
                       'UHM.FibreCost.Shuffle', 'UHM.FibreCost.exchange', 'UHM.FibreCost.insert',
                       'UHM.FibreCost.complete', 'UHM.FibreCost.fibre', 'UHM.FibreCost.code',
                       'UHM.FibreCost.realize', 'UHM.FibreCost.grid', 'UHM.FibreCost.width',
                       'UHM.FibreCost.feed', 'UHM.FibreCost.Supports', 'UHM.PendingSource.Keeps',
                       'UHM.PendingSource.Once', 'UHM.PendingSource.drive', 'UHM.PendingSource.pulsesFrom',
                       'UHM.PendingSource.base', 'UHM.PendingSource.FirstPulse', 'UHM.PendingSource.tag',
                       'UHM.PendingSource.Driver', 'UHM.PendingSource.flip', 'UHM.PendingSource.start',
                       'UHM.PendingSource.silent', 'UHM.PendingSource.undoDrive'))
        public.update(('UHM.RepeatCost.Cell', 'UHM.RepeatCost.Index', 'UHM.RepeatCost.Writes',
                       'UHM.RepeatCost.wave', 'UHM.RepeatCost.source', 'UHM.RepeatCost.target'))
        public.update(('UHM.Continuation.Possible', 'UHM.Continuation.Retains', 'UHM.Continuation.Late',
                       'UHM.Continuation.Safe', 'UHM.Continuation.Enabled', 'UHM.Continuation.Serve',
                       'UHM.Continuation.Terminal', 'UHM.Continuation.Fork.edge', 'UHM.Continuation.Fork.perform',
                       'UHM.Vital.Lives', 'UHM.Vital.CycleAhead', 'UHM.Vital.probe',
                       'UHM.Vital.policy', 'UHM.Vital.Survives', 'UHM.Vital.Rescue',
                       'UHM.Vital.usable', 'UHM.Vital.Robust', 'UHM.Fluctuation.cell',
                       'UHM.Fluctuation.volume', 'UHM.Fluctuation.transitions', 'UHM.Fluctuation.paths',
                       'UHM.Fluctuation.arrivals', 'UHM.Fluctuation.smallCells', 'UHM.Fluctuation.drops',
                       'UHM.WindowVolume.Holds', 'UHM.WindowVolume.Index', 'UHM.WindowVolume.slots',
                       'UHM.WindowVolume.sample', 'UHM.WindowVolume.prior', 'UHM.ReturnBudget.Window',
                       'UHM.ReturnBudget.remains', 'UHM.ReturnBudget.survivors', 'UHM.ReturnBudget.wave',
                       'UHM.ReturnBudget.budget', 'UHM.ThermalSource.Guarantee', 'UHM.Concentration.Table',
                       'UHM.Concentration.micro', 'UHM.Concentration.shortage', 'UHM.Concentration.row',
                       'UHM.Concentration.visible', 'UHM.Concentration.hidden', 'UHM.Concentration.Flat',
                       'UHM.Concentration.Spreads', 'UHM.Concentration.sorted', 'UHM.Concentration.mixed',
                       'UHM.Concentration.faces', 'UHM.Concentration.exchange', 'UHM.EntropyScale.Scale',
                       'UHM.EntropyScale.size', 'UHM.EntropyScale.copies', 'UHM.EntropyScale.Gain',
                       'UHM.EntropyScale.bits', 'UHM.EntropyScale.weight'))
        public.update(('UHM.OrientationBias.Motion', 'UHM.OrientationBias.trace',
                       'UHM.OrientationBias.Closed', 'UHM.OrientationBias.restrict',
                       'UHM.OrientationBias.mass', 'UHM.OrientationBias.surplus',
                       'UHM.OrientationBias.gap', 'UHM.OrientationBias.circle',
                       'UHM.OrientationBias.mark', 'UHM.CorrelationAge.aged',
                       'UHM.CorrelationAge.loss', 'UHM.RecordBudget.record',
                       'UHM.RecordBudget.mult', 'UHM.RecordBudget.Fresh',
                       'UHM.RecordBudget.tapes', 'UHM.RecordBudget.spin',
                       'UHM.RecordBudget.undo', 'UHM.RecordBudget.tap',
                       'UHM.CorrelationRing.Site', 'UHM.CorrelationRing.tick',
                       'UHM.CorrelationRing.turn', 'UHM.CorrelationRing.ring',
                       'UHM.CorrelationRing.width', 'UHM.CorrelationRing.parity',
                       'UHM.CorrelationRing.words', 'UHM.CorrelationRing.sites',
                       'UHM.CorrelationLaw.weight', 'UHM.CorrelationLaw.ambient',
                       'UHM.CorrelationLaw.mark', 'UHM.CorrelationLaw.start',
                       'UHM.CorrelationLaw.tally', 'UHM.CorrelationLaw.hits',
                       'UHM.CorrelationLaw.on', 'UHM.CorrelationLaw.first',
                       'UHM.HiddenParity.memory'))
        public.update(('UHM.MeetingMemory.Cell', 'UHM.MeetingMemory.blank', 'UHM.MeetingMemory.gate',
                       'UHM.MeetingMemory.Port', 'UHM.MeetingMemory.step', 'UHM.MeetingMemory.setting',
                       'UHM.MeetingMemory.relevant', 'UHM.MeetingMemory.fire', 'UHM.MeetingMemory.run',
                       'UHM.MeetingMemory.Pair', 'UHM.EventOrder.Walk', 'UHM.EventOrder.Before',
                       'UHM.EventOrder.Acyclic', 'UHM.EventOrder.Strict', 'UHM.EventOrder.Ranking',
                       'UHM.EventOrder.Predecessors', 'UHM.EventOrder.Bounded', 'UHM.EventOrder.explore',
                       'UHM.EventOrder.depth', 'UHM.EventOrder.checkOrder', 'UHM.MeetingPlan.Plays',
                       'UHM.ArrowTransport.Fits', 'UHM.ArrowTransport.Walk', 'UHM.ArrowTransport.NoOdd',
                       'UHM.ArrowTransport.gauge', 'UHM.ArrowAssembly.overlap', 'UHM.ArrowAssembly.link',
                       'UHM.ArrowAssembly.Valid', 'UHM.ArrowAssembly.flip', 'UHM.ArrowAssembly.Reached',
                       'UHM.ArrowRelay.Hop', 'UHM.ArrowRelay.Run', 'UHM.ArrowRelay.From',
                       'UHM.ArrowRelay.Sub', 'UHM.ArrowRelay.Closed', 'UHM.ArrowRelay.Fair',
                       'UHM.ArrowRelay.Accepts', 'UHM.ArrowBoundary.Lead', 'UHM.ArrowBoundary.ends',
                       'UHM.ArrowBoundary.Local', 'UHM.ArrowBoundary.Admitted', 'UHM.ArrowObstruction.Point',
                       'UHM.ArrowObstruction.next', 'UHM.ArrowObstruction.line'))
        public.update(('UHM.BinaryContact.Rule', 'UHM.BinaryContact.Neutral', 'UHM.BinaryContact.right',
                       'UHM.BinaryContact.majority', 'UHM.BinaryContact.Pair', 'UHM.BinaryContact.step',
                       'UHM.BinaryContact.exchange', 'UHM.SignLineage.Field', 'UHM.SignLineage.Layer',
                       'UHM.SignLineage.applyLayer', 'UHM.SignLineage.Route', 'UHM.SignLineage.act',
                       'UHM.SignLineage.compile', 'UHM.SignLineage.chain', 'UHM.SignLineage.paths',
                       'UHM.SignLineage.Consistent', 'UHM.SignLineage.lookup', 'UHM.SignLineage.Stable',
                       'UHM.AncestorCount.assignments', 'UHM.AncestorCount.count', 'UHM.AncestorCount.support',
                       'UHM.AncestorCount.k', 'UHM.AncestorCount.sign', 'UHM.AncestorCount.agreement',
                       'UHM.SweepBlocks.words', 'UHM.SweepBlocks.misses', 'UHM.AgreementCost.fieldEq',
                       'UHM.AgreementCost.factor', 'UHM.SelectionLimit.Almost', 'UHM.SelectionLimit.Mergeable',
                       'UHM.OrientationShare.Balanced', 'UHM.OrientationShare.share', 'UHM.OrientationShare.wins',
                       'UHM.RecordBirth.seed', 'UHM.RecordBirth.Trace', 'UHM.RecordBirth.mark',
                       'UHM.RecordBirth.transfer', 'UHM.RecordBirth.Recorded'))
        replay([*launch, 'leanexport', *modules, '--', *sorted(public)], output, args.kernel.resolve())
