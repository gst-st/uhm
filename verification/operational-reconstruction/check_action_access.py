"""Compile the actual action-observation bridge against an independently built Math Foundations."""
import argparse
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parent
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('kernel', type=Path, help='math-foundations/lean4-mf-kernel checkout (built)')
parser.add_argument('--diakrisis', type=Path,
                    help='also check the cross-corpus selector using a diakrisis checkout')
parser.add_argument('--replay-kernels', action='store_true',
                    help='replay the public theorems and their dependencies in three additional kernels')
parser.add_argument('--selection-sweep', action='store_true',
                    help='exercise comparison updates, learning, information access and event clocks on finite tables')
parser.add_argument('--origins-sweep', action='store_true',
                    help='check clocks, distance, influence and composition against independent finite controls')
args = parser.parse_args()
network = ROOT / 'network'
scale_modules = ('ScaleTail', 'ScaleDepth', 'ScaleBlocks', 'ScaleImage', 'ScaleLimit', 'ScaleWitness')
order_modules = ('OrderFeedback', 'OrderBands', 'OrderReach', 'OrderQuotient',
                 'OrderDynamics', 'OrderLab', 'OrderPhase', 'OrderRotor')
endogenous_modules = ('EndogenousPhase', 'EndogenousClock', 'EndogenousFeedback',
                      'EndogenousCarrier', 'EndogenousPath', 'EndogenousCells',
                      'EndogenousTour', 'EndogenousCount', 'EndogenousStock', 'EndogenousTurn', 'EndogenousLedger')
pulse_modules = ('PulseOrigin', 'PulseCounter', 'PulseMetric', 'PulseCube',
                 'PulseContact', 'PulseSwitch', 'PulseMechanism', 'PulseReturn')
contact_modules = ('OpenContact', 'ContactTransport', 'ContactOrbit', 'ContactChoice',
                   'ContactFormation', 'ContactRealization', 'ContactLimits', 'ContactDecision',
                   'EncounterMemory', 'EncounterOrbit', 'JunctionAccess', 'EncounterRecurrence',
                   'EncounterSocket', 'JunctionSwitch', 'EncounterLatch', 'EncounterScan',
                   'EncounterGeneration',
                   'OrbitSupport', 'OrbitImage', 'OrbitReturn', 'OrbitRigidity',
                   'OrbitReach', 'OrbitConverse', 'OrbitCriterion', 'OrbitSeparation',
                   'ContactScale', 'ContactPhase', 'ContactDegree', 'ContactBlocks')
subprocess.run(['lake', 'build', '+DynamicRefinement', '+CommonGeometry', '+PhenomenalAccess', '+SevenClassification', '+SevenReadout', '+ScaleOfActions', '+JointMotion',
                '+ActionCharge', '+ActionTime', '+ResponseOrder', '+ActionMeter', '+ResponseOrigin', '+CausalGrowth', '+SourceDescent', '+CommonTurn', '+EchoOrigin',
                '+ActicaSelectionTest', '+ActicaExperiment', '+ActicaBasis', '+ActicaChains', '+ActicaRegister',
                '+ActicaOrigin', '+ActicaAlarm', '+ActicaWireExperiment', '+ActicaOrientation', '+BellLimit',
                '+ActicaPhase', '+ActicaRepeat', '+ActicaEpochSensor', '+ActicaRetentionMemory', '+BellReadback',
                '+BellBlindSpot', '+BellCycles', '+BellDrift', '+BellNormalize', '+BellAmplifier',
                '+BellOrdinal', '+BellPhase', '+BellExposure', '+BellRotor', '+BellRecovery',
                '+BellEcho', '+BellSupport', '+BellBirthRoute', '+InquiryTransport', '+InquiryStream', '+InquiryWorkshop', '+InquiryRotor',
                '+InquiryDiscovery', '+InquiryInteraction', '+InquiryLift', '+InquiryResolution', '+InquiryOrderTest', '+InquiryPhaseSpace',
                '+InquiryTurnover', '+InquirySurvey', '+InquiryBus', '+InquiryAlphabet',
                '+InquiryPort', '+InquiryNucleation', '+InquiryRack', '+InquiryCircuit', '+InquiryMixing',
                '+InquiryCofinal', '+InquiryEventBoundary', '+InquiryThreshold', '+InquiryCompression',
                '+InquiryOccurrence', '+InquiryWaiting', '+InquiryWaitingTime', '+InquiryCarry', '+InquiryProvision', '+InquirySymmetry',
                '+LawRescaling', '+LawEmergence', '+SourceOrigin', '+SourceSurvey', '+InquiryInheritance', '+InquiryFixed', '+InquiryLineage',
                '+InquiryBranching', '+InquiryReserve', '+InquiryCarrierLoop', '+CarrierWidth', '+EffectSchedule', '+PairAmbiguity',
                '+LayerRenewal', '+PortChart', '+TraceBoundary', '+TraceSimple',
                *('+' + name for name in scale_modules + order_modules + endogenous_modules + pulse_modules + contact_modules),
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
           'ActicaOrientationShare', 'ActicaRecordBirth',
           'ActicaEntropyLedger', 'ActicaParityCycle', 'ActicaReadyOrder',
           'ActicaPairRenewal', 'ActicaReadinessEntropy', 'ActicaRenewalTape',
           'ActicaRenewalLaw', 'ActicaRenewalFrequency', 'ActicaPhaseEntropy',
           'ActicaRecordLift', 'ActicaDisplayEntropy', 'ActicaPersistentCuts',
           'ActicaAccessibleGrowth', 'ActicaProductMixer', 'ActicaCorrelationFront',
           'ActicaRecordLaw', 'ActicaRecordStream', 'ActicaInverseContact',
           'ActicaDepthKernel', 'ActicaReturnQueue', 'ActicaReachableMemory',
           'ActicaReturnOrbit', 'ActicaReturnPairs', 'ActicaReturnCriterion',
           'ActicaReturnTest', 'ActicaReturnWindow', 'ActicaReturnBinary',
           'ActicaReturnBridge', 'ActicaReturnEvidence', 'ActicaReturnStock',
           'ActicaReturnSelection', 'ActicaReturnReseed', 'ActicaCarrierContact',
           'ActicaPathAddress', 'ActicaReturnLocal', 'ActicaCarrierBank',
           'ActicaCarrierSupply', 'ActicaCarrierWindow', 'ActicaCarrierLaw',
           'ActicaBondCell', 'ActicaBondPulse', 'ActicaBondCapacity',
           'ActicaBondPress', 'ActicaBondCapture', 'ActicaBondTree',
           'ActicaBondActivation', 'ActicaBondWork', 'ActicaBondMachine',
           'ActicaBondOrbit', 'ActicaBondOrigin',
           'ActicaPassAmbiguity', 'ActicaContactRow', 'ActicaContactField',
           'ActicaContactCut', 'ActicaContactOrder', 'ActicaContactSupply',
           'ActicaContactHosts', 'ActicaHostAlternation', 'ActicaContactCarrier',
           'ActicaMoveFlow', 'ActicaSingleContact', 'ActicaContactIndependence',
           'ActicaDirectDemand', 'ActicaDemandSaving', 'ActicaFlowSchedule',
           'ActicaMotionPath', 'ActicaMotionPair', 'ActicaMoveEffect',
           'ActicaMotionLaw', 'ActicaMotionPolicy', 'ActicaMotionHorizon',
           'ActicaMotionSource', 'ActicaJointActivation', 'ActicaLocalActivation',
           'ActicaControlBit', 'ActicaControlOrder', 'ActicaControlNetwork',
           'ActicaControlCycle', 'ActicaControlStock', 'ActicaRetainedCopy',
           'ActicaControlCopy', 'ActicaControlSource', 'ActicaControlBirth',
           'ActicaControlWitness', 'ActicaControlSurvey',
           'ActicaOutcomeConflict', 'ActicaTraceComparison', 'ActicaTraceCount',
           'ActicaPhaseRequests', 'ActicaPhaseCriterion', 'ActicaPhaseOrigin',
           'ActicaPhaseControl', 'ActicaReturnControl',
           'ActicaMovingGoal', 'ActicaReciprocalChoice',
           'ActicaLearningLoop', 'ActicaLearningSchedule',
           'ActicaLearningTrials', 'ActicaLearningSupply',
           'ActicaLearningTransfer',
           'ActicaCarrierNeed',
           'ActicaCarrierCost',
           'ActicaCarrierCycle',
           'ActicaCarrierFrontier',
           'ActicaRecontact',
           'ActicaRecontactTime',
           'ActicaRecontactCapacity',
           'ActicaRecontactBridge', 'ActicaCarrierGap',
           'ActicaContactCuts', 'ActicaMeetingLaw', 'ActicaContactFactor',
           'ActicaNeedOrder', 'ActicaNeedEpisode', 'ActicaNeedAccess', 'ActicaNeedOrbit',
           'ActicaNeedRace', 'ActicaValueStep', 'ActicaValueTrace',
           'ActicaValueCalibration', 'ActicaValueBody', 'ActicaValueBlind',
           'ActicaValueReplay', 'ActicaValueSign',
           'ActicaPriorityClosure', 'ActicaPriorityTransfer',
           'ActicaPriorityPair', 'ActicaPriorityChoice',
           'ActicaPriorityCycle', 'ActicaPriorityTest',
           'ActicaPriorityWindow', 'ActicaPriorityFeedback',
           'ActicaPriorityLimit', 'ActicaPriorityIntervention',
           'ActicaPriorityCapacity',
           'ActicaCriterionGate', 'ActicaCriterionOrder',
           'ActicaCriterionCost', 'ActicaCriterionGeometry',
           'ActicaCriterionEpisode', 'ActicaCriterionRule',
           'ActicaCriterionOrbit', 'ActicaCriterionClock',
           'ActicaCriterionMemory', 'ActicaCriterionTest',
           'ActicaCriterionRevision', 'ActicaCriterionSource', 'ActicaCriterionRepair',
           'ActicaPrincipleLaw', 'ActicaPrincipleProbe', 'ActicaPrincipleIdentity',
           'ActicaPrincipleScan', 'ActicaPrincipleLoop', 'ActicaPrinciplePrice',
           'ActicaPrincipleSource', 'ActicaPrincipleForce', 'ActicaPrinciplePair',
           'ActicaPrincipleContact',
           'ActicaAimTrace', 'ActicaAimMachine', 'ActicaAimRun', 'ActicaAimFork',
           'ActicaAimThreshold', 'ActicaAimTiming', 'ActicaAimSignal',
           'ActicaAimReserve', 'ActicaAimGoal', 'ActicaAimSource', 'ActicaCarrier',
           'ActicaEffect', 'ActicaEffectSource', 'ActicaEffectBoundary', 'ActicaEffectPair',
           'ActicaEffectChannels', 'ActicaRenewalLift', 'ActicaRepertoire',
           'ActicaRepertoireRank', 'ActicaRepertoireCost', 'ActicaRepertoireTape',
           'ActicaRepertoireExamples', 'ActicaTraceDelay', 'ActicaTraceShield',
           'ActicaTraceWindow', 'ActicaTraceWheel', 'ActicaTracePort', 'ActicaTraceCost',
           'ActicaScaleLaw', 'ActicaScaleExamples', 'ActicaOrderLoop', 'ActicaEndogenous', 'ActicaPulseSource',
           'ActicaContactFormation', 'ActicaEncounter', 'ActicaOrbit', 'ActicaOrbitExamples',
           'ActicaBranchExamples', 'ActicaContactClock', 'ActicaContactScale',
           'ActicaReturnControls', 'ActicaReturnFamily', 'ActicaReturnInvariant',
           'ActicaReturnLineage', 'ActicaReturnRepair', 'ActicaReturnSource', 'ActicaReturnGate',
           'ActicaReturnPace', 'ActicaMixedClock', 'ActicaControlCut', 'ActicaPhaseRecord',
           'ActicaSharedContact', 'ActicaPhaseWeights', 'ActicaPhaseSchedule',
           'ActicaArrivalGeometry', 'ActicaArrivalDecision', 'ActicaArrivalTrial',
           'ActicaArrivalScale', 'ActicaArrivalMemory',
           'ActicaContactTrace', 'ActicaContactRewire', 'ActicaContactLoop',
           'ActicaContactSearch', 'ActicaContactTransfer', 'ActicaContactSweep',
           'ActicaContactTriangle', 'ActicaContactPanel',
           'ActicaContactCapacity', 'ActicaContactTour', 'ActicaContactRelay',
           'ActicaContactRack', 'ActicaContactMonitor', 'ActicaContactExchange',
           'ActicaContactParity', 'ActicaContactBench', 'ActicaContactHidden',
           'ActicaContactReverse', 'ActicaContactWitness', 'ActicaContactDecoder',
           'ActicaContactEcho', 'ActicaContactFrontier', 'ActicaContactExhaustion',
           'ActicaContactDiscovery', 'ActicaContactApprentice', 'ActicaContactRepertoire',
           'ActicaContactSubstitution', 'ActicaContactContrast', 'ActicaContactDiversity',
           'ActicaContactAperture',
           'ActicaExperimentOrigin', 'ActicaExperimentReturn', 'ActicaExperimentScan',
           'ActicaExperimentInstrument', 'ActicaExperimentSource', 'ActicaExperimentOrder',
           'ActicaExperimentOrders', 'ActicaExperimentBoundary', 'ActicaExperimentControls',
           'ActicaInductionPath', 'ActicaInductionCriterion', 'ActicaInductionStrategy',
           'ActicaInductionLimits', 'ActicaInductionMemory', 'ActicaInductionSource',
           'ActicaInductionCorrection', 'ActicaInductionRevision', 'ActicaInductionArrival',
           'ActicaAccumulationRack', 'ActicaAccumulationAccess', 'ActicaAccumulationGrowth',
           'ActicaAccumulationPair', 'ActicaAccumulationRevision', 'ActicaAccumulationOdd',
           'ActicaAccumulationSize', 'ActicaAccumulationSweep', 'ActicaAccumulationPace',
           'ActicaAccumulationEntry', 'ActicaAccumulationStride', 'ActicaAccumulationCompact',
           'ActicaAccumulationBudget',
           'ActicaOrganizationClock', 'ActicaOrganizationReturn', 'ActicaOrganizationShelf',
           'ActicaOrganizationSearch', 'ActicaOrganizationRepresentation', 'ActicaOrganizationPressure',
           'ActicaOrganizationPilot', 'ActicaOrganizationMinimum', 'ActicaOrganizationFeasible',
           'ActicaOrganizationService', 'ActicaOrganizationRhythm', 'ActicaOrganizationCapacity',
           'ActicaOrganizationLimit', 'ActicaTourMotion', 'ActicaTourCycle',
           'ActicaTourCover', 'ActicaTourLamp', 'ActicaOrganizationContact',
           'ActicaOrganizationSource', 'ActicaOrganizationReserve',
           'ActicaSwitchCalibration', 'ActicaSwitchOrder', 'ActicaSwitchBound',
           'ActicaSwitchGeometry', 'ActicaSwitchAccess', 'ActicaSwitchControl',
           'ActicaSwitchSource', 'ActicaSwitchWitness', 'ActicaSwitchPhase',
           'ActicaSwitchCompletion', 'ActicaSwitchDouble', 'ActicaSwitchFour',
           'ActicaSwitchSphere', 'ActicaSwitchSplitter', 'ActicaSwitchDetection',
           'ActicaFreeLaw', 'ActicaRouting', 'ActicaSelfContext', 'ActicaExtension',
           'ActicaFutureLaw', 'ActicaCommonLaw', 'ActicaRecordOrder', 'ActicaRecordWeights',
           'ActicaUniformRule', 'ActicaRuleLimits', 'ActicaFiniteRule', 'ActicaRegionLaw',
           'ActicaRuleMass', 'ActicaRuleBell', 'ActicaSelectionView', 'ActicaSelectionCost',
           'ActicaRecordRule', 'ActicaRecordObserver', 'ActicaRecordTrial', 'ActicaResponseChoice',
           'ActicaGeometryFloor', 'ActicaGeometryWords', 'ActicaGeometryGap',
           'ActicaGeometrySymmetry', 'ActicaGeometrySelection', 'ActicaRouteGrid',
           'ActicaContactBalance', 'ActicaContactMeter', 'ActicaContactCalibration',
           'ActicaContactSelection', 'ActicaContactSource', 'ActicaContactSpectrum',
           'ActicaContactSymmetry', 'ActicaBranchDriver', 'ActicaBranchExecution',
           'ActicaBranchCounts', 'ActicaBranchLaw', 'ActicaBranchSampling',
           'ActicaBranchFlux', 'ActicaBranchClass', 'ActicaBornChannel', 'ActicaBornTransfer',
           'ActicaBornReadout', 'ActicaBornSource', 'ActicaBornLimit',
           'ActicaContactAlgebra', 'ActicaContactObservation', 'ActicaOneContact',
           'ActicaPhaseFreedom', 'ActicaPhaseMeter', 'ActicaPhaseWord', 'ActicaPhaseFrame',
           'ActicaPhaseEcho', 'ActicaPhaseExperiment', 'ActicaDelayPair',
           'ActicaDelayScale', 'ActicaOrderTest', 'ActicaResetCapacity', 'ActicaResetBound',
           'ActicaResetCircuit', 'ActicaResetBoundary', 'ActicaSharedClock', 'ActicaResetCounts',
           'ActicaResetWitness', 'ActicaPersistentFrame', 'ActicaFrameWitness',
           'ActicaCellBath', 'ActicaShellCost', 'ActicaShellControl', 'ActicaShellProgram',
           'ActicaControlBoundary', 'ActicaHiddenHistory',
           'ActicaStockOrder', 'ActicaStockWord', 'ActicaStockCircuit', 'ActicaExistenceLaw',
           'ActicaSelfSupply', 'ActicaRegeneration', 'ActicaSurvivor', 'ActicaRebuilt', 'ActicaSeedTest',
           'ActicaSeedBoundary', 'ActicaFormation', 'ActicaStockScale', 'ActicaStockFraction',
           'ActicaStockPool', 'ActicaStockReturn', 'ActicaStockBasis', 'ActicaStockCapacity',
           'ActicaTransferForest', 'ActicaTransferCycle', 'ActicaStockEncoding',
           'ActicaStockDescent', 'ActicaStockReconstruction', 'ActicaStockWitness',
           'ActicaReachReturn', 'ActicaReturnWitness', 'ActicaAccessProfile', 'ActicaAccessLoop',
           'ActicaAccessReserve', 'ActicaAccessMinimum', 'ActicaAccessTour', 'ActicaAccessProbe',
           'ActicaAccessWitness', 'ActicaAccessLaw', 'ActicaAccessReconstruction', 'ActicaAccessDecision',
           'ActicaPredictClosure', 'ActicaPredictCover', 'ActicaPredictContact',
           'ActicaPredictWire', 'ActicaPredictPlan',
           'ActicaPredictScope', 'ActicaPredictCount', 'ActicaPredictReplay', 'ActicaPredictSource',
           'ActicaPredictDepth', 'ActicaPredictGate', 'ActicaPredictRenewal', 'ActicaPredictEntry',
           'ActicaPredictPair', 'ActicaPredictFusion', 'ActicaPredictTrial',
           'ActicaNecessityRelay', 'ActicaNecessityScale', 'ActicaNecessityTwin',
           'ActicaNecessityBirth', 'ActicaNecessitySplit', 'ActicaNecessityMeeting',
           'ActicaNecessityRelative', 'ActicaNecessityReturn', 'ActicaNecessitySelection',
           'ActicaDivisionRule', 'ActicaDivisionAccess', 'ActicaDivisionSource',
           'ActicaDivisionCycle', 'ActicaDivisionBatch', 'ActicaDivisionService',
           'ActicaDivisionContact', 'ActicaDivisionProbe', 'ActicaDivisionDevice',
           'ActicaReceiverSmall', 'ActicaReceiverOverlap', 'ActicaReceiverBound',
           'ActicaReceiverTable', 'ActicaReceiverBuild', 'ActicaReceiverMenu',
           'ActicaReceiverEdge', 'ActicaReceiverRights', 'ActicaReceiverLedger',
           'ActicaReceiverBirth', 'ActicaReceiverFactors', 'ActicaReceiverControl',
           'ActicaReceiverPrice', 'ActicaReceiverLaw', 'ActicaReceiverCarrier',
           'ActicaAutonomyClock', 'ActicaAutonomySlip', 'ActicaAutonomyDock',
           'ActicaAutonomyPeriod', 'ActicaAutonomyMod', 'ActicaAutonomyControl',
           'ActicaAutonomyStock', 'ActicaAutonomyLine', 'ActicaAutonomyEncounter',
           'ActicaAutonomyRace', 'ActicaAutonomyBirth', 'ActicaAutonomyBlind',
           'ActicaAutonomySelection', 'ActicaAutonomySource', 'ActicaAutonomyFilter',
           'ActicaAutonomyDeadline', 'ActicaAutonomyOrder',
           'ActicaIndividuationTree', 'ActicaIndividuationLinear', 'ActicaIndividuationCoincidence',
           'ActicaIndividuationLocal', 'ActicaIndividuationBus', 'ActicaIndividuationRepair',
           'ActicaIndividuationOrigin', 'ActicaIndividuationAgent', 'ActicaIndividuationLimit',
           'ActicaIndividuationScale', 'ActicaIndividuationWorld', 'ActicaIndividuationOutcome',
           'ActicaIndividuationDecision', 'ActicaIndividuationRole',
           'ActicaOwnGoalValue', 'ActicaOwnGoalPort', 'ActicaOwnGoalSeparation',
           'ActicaOwnGoalOrbit', 'ActicaOwnGoalWindow', 'ActicaOwnGoalSource',
           'ActicaOwnGoalClaims', 'ActicaOwnGoalClock', 'ActicaOwnGoalConflict',
           'ActicaOwnGoalSynthesis', 'ActicaMotiveFork', 'ActicaMotiveAnchor',
           'ActicaMotiveExposure', 'ActicaMotiveRelay', 'ActicaMotiveDemand',
           'ActicaMotiveSelection', 'ActicaMotiveTransfer', 'ActicaMotiveAccess',
           'ActicaMotiveBridge', 'ActicaMotivePrediction', 'ActicaYardstickOrder',
           'ActicaYardstickBound', 'ActicaYardstickPort', 'ActicaYardstickLoop',
           'ActicaYardstickChange', 'ActicaYardstickFormation', 'ActicaYardstickGrowth',
           'ActicaYardstickUse', 'ActicaYardstickPeriod', 'ActicaYardstickOutcome')
audit_modules = modules + scale_modules + order_modules + endogenous_modules + pulse_modules + contact_modules
audit_modules += ('MathFoundations.Autogeny.ActionFrequency', 'MathFoundations.Autogeny.ActionTransfer',
                  'MathFoundations.Autogeny.ActionReflection',
                  'SevenReadout')
if args.diakrisis:
    audit_modules += ('ActicaSymmetry', 'BranchInterface')
if len(audit_modules) != len(set(audit_modules)):
    raise RuntimeError('duplicate module in action bridge inventory')
with TemporaryDirectory(prefix='uhm-action-') as output:
    launch = ['lake', 'env', 'sh', '-c',
              'export LEAN_PATH="$1:$2:$LEAN_PATH"; shift 2; exec "$@"',
              'check-access', output, str(network / '.lake/build/lib/lean')]
    for source in modules:
        subprocess.run([*launch, 'lean',
                        '-DwarningAsError=true', '-R', str(ROOT),
                        '-o', str(Path(output) / f'{source}.olean'), str(ROOT / f'{source}.lean')],
                       cwd=args.kernel.resolve(), check=True)
    if args.diakrisis:
        for folder, name in ((args.diakrisis.resolve() / 'verification', 'ActicaSymmetry'),
                             (network / 'checks', 'BranchInterface')):
            subprocess.run([*launch, 'lean', '-DwarningAsError=true', '-R', str(folder),
                            '-o', str(Path(output) / f'{name}.olean'), str(folder / f'{name}.lean')],
                           cwd=args.kernel.resolve(), check=True)
    if args.origins_sweep:
        for census, control in (('OrderCensus', 'check_feedback_order.py'),
                                ('EndogenousCensus', 'check_endogenous.py'),
                                ('PulseCensus', 'check_pulse.py'),
                                ('ContactCensus', 'check_contact.py'),
                                ('EncounterCensus', 'check_encounter.py')):
            tables = subprocess.run([*launch, 'lean', '-DwarningAsError=true', '--run',
                                     str(network / f'checks/{census}.lean')],
                                    cwd=args.kernel.resolve(), check=True, stdout=subprocess.PIPE)
            flags = ['--lean'] if census == 'EncounterCensus' else []
            subprocess.run(['python3', '-B', str(network / control), *flags], check=True, input=tables.stdout)
        subprocess.run(['python3', '-B', str(network / 'check_contact_scale.py')], check=True)
        subprocess.run(['python3', '-B', str(network / 'check_response_return.py')], check=True)
        subprocess.run(['python3', '-B', str(network / 'check_shared_contact.py')], check=True)
        subprocess.run(['python3', '-B', str(network / 'check_arrival.py')], check=True)
        subprocess.run(['python3', '-B', str(network / 'check_moving_record.py')], check=True)
        subprocess.run(['python3', '-B', str(network / 'check_retention_limit.py')], check=True)
        subprocess.run([*launch, 'python3', '-B', str(network / 'check_contact_echo.py'), '--check-lean'],
                       cwd=args.kernel.resolve(), check=True)
        subprocess.run([*launch, 'python3', '-B', str(network / 'check_experimenter.py')],
                       cwd=args.kernel.resolve(), check=True)
        subprocess.run([*launch, 'python3', '-B', str(network / 'check_learning.py')],
                       cwd=args.kernel.resolve(), check=True)
        subprocess.run([*launch, 'python3', '-B', str(network / 'check_accumulation.py')],
                       cwd=args.kernel.resolve(), check=True)
        subprocess.run([*launch, 'python3', '-B', str(network / 'check_organization.py')],
                       cwd=args.kernel.resolve(), check=True)
        subprocess.run([*launch, 'lean', '-DwarningAsError=true', '--run',
                        str(network / 'checks/RecordChoice.lean')], cwd=args.kernel.resolve(), check=True)
        subprocess.run([*launch, 'lean', '-DwarningAsError=true', '--run',
                        str(network / 'checks/GeometryChoice.lean')], cwd=args.kernel.resolve(), check=True)
        subprocess.run([*launch, 'lean', '-DwarningAsError=true', '--run',
                        str(network / 'checks/ContactDynamics.lean')], cwd=args.kernel.resolve(), check=True)
        subprocess.run([*launch, 'lean', '-DwarningAsError=true', '--run',
                        str(network / 'checks/BranchDynamics.lean')], cwd=args.kernel.resolve(), check=True)
        subprocess.run([*launch, 'lean', '-DwarningAsError=true', '--run',
                        str(network / 'checks/BornDynamics.lean')], cwd=args.kernel.resolve(), check=True)
        subprocess.run([*launch, 'lean', '-DwarningAsError=true', '--run',
                        str(network / 'checks/PhaseDynamics.lean')], cwd=args.kernel.resolve(), check=True)
        subprocess.run([*launch, 'lean', '-DwarningAsError=true', '--run',
                        str(network / 'checks/DelayDynamics.lean')], cwd=args.kernel.resolve(), check=True)
        subprocess.run([*launch, 'lean', '-DwarningAsError=true', '--run',
                        str(network / 'checks/ShellDynamics.lean')], cwd=args.kernel.resolve(), check=True)
        subprocess.run([*launch, 'lean', '-DwarningAsError=true', '--run',
                        str(network / 'checks/ReproductionDynamics.lean')], cwd=args.kernel.resolve(), check=True)
        subprocess.run([*launch, 'lean', '-DwarningAsError=true', '--run',
                        str(network / 'checks/StockNecessity.lean')], cwd=args.kernel.resolve(), check=True)
        subprocess.run([*launch, 'lean', '-DwarningAsError=true', '--run',
                        str(network / 'checks/ActionAccessBasis.lean')], cwd=args.kernel.resolve(), check=True)
        subprocess.run([*launch, 'lean', '-DwarningAsError=true', '--run',
                        str(network / 'checks/Predictive.lean')], cwd=args.kernel.resolve(), check=True)
        subprocess.run([*launch, 'lean', '-DwarningAsError=true', '--run',
                        str(network / 'checks/Necessity.lean')], cwd=args.kernel.resolve(), check=True)
        subprocess.run([*launch, 'lean', '-DwarningAsError=true', '--run',
                        str(network / 'checks/Division.lean')], cwd=args.kernel.resolve(), check=True)
        subprocess.run([*launch, 'lean', '-DwarningAsError=true', '--run',
                        str(network / 'checks/Receiver.lean')], cwd=args.kernel.resolve(), check=True)
        subprocess.run([*launch, 'lean', '-DwarningAsError=true', '--run',
                        str(network / 'checks/Autonomy.lean')], cwd=args.kernel.resolve(), check=True)
        subprocess.run([*launch, 'lean', '-DwarningAsError=true', '--run',
                        str(network / 'checks/Individuation.lean')], cwd=args.kernel.resolve(), check=True)
        subprocess.run([*launch, 'lean', '-DwarningAsError=true', '--run',
                        str(network / 'checks/OwnGoal.lean')], cwd=args.kernel.resolve(), check=True)
        for suite in ('Motive', 'MotiveAnchor', 'Yardstick', 'YardstickOrder'):
            subprocess.run([*launch, 'lean', '-DwarningAsError=true', '--run',
                            str(network / f'checks/{suite}.lean')], cwd=args.kernel.resolve(), check=True)
        for control in ('check_switch.py', 'check_future_law.py'):
            subprocess.run([*launch, 'python3', '-B', str(network / control)],
                           cwd=args.kernel.resolve(), check=True)
        for mode, flags in (('--lean', []), ('--motion', ['motion'])):
            stream = subprocess.run([*launch, 'lean', '-DwarningAsError=true', '--run',
                                     str(network / 'checks/OrbitCensus.lean'), *flags],
                                    cwd=args.kernel.resolve(), check=True, stdout=subprocess.PIPE)
            subprocess.run(['python3', '-B', str(network / 'check_orbit_support.py'), mode],
                           input=stream.stdout, check=True)
        for control in ('test_return_memory.py', 'test_carrier_choice.py',
                        'test_bond_genesis.py', 'test_contact_field.py', 'test_motion_pair.py',
                        'test_first_bit.py', 'test_trace_constraint.py',
                        'test_acquired_observation.py', 'test_carrier_need.py',
                        'test_need_origin.py', 'test_internal_value.py', 'test_priority.py',
                        'test_criterion.py', 'test_principle.py', 'test_aim.py'):
            subprocess.run([*launch, 'python3', '-B', str(network / control), '--check-lean'],
                           cwd=args.kernel.resolve(), check=True)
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
    audit.write_text('import Lean\n' + ''.join(f'import {name}\n' for name in audit_modules)
                     + INSPECT.replace('MODULE_NAMES', ', '.join('`' + name for name in audit_modules)))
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
    if set(summary) != set(audit_modules) or not public:
        raise RuntimeError('incomplete action bridge inventory')
    print(f'{sum(summary.values())} theorem closures in {len(modules)} bridge, {len(scale_modules)} scale, {len(order_modules)} order '
          f'{len(endogenous_modules)} endogenous, {len(pulse_modules)} pulse and {len(contact_modules)} contact modules, '
          f'{len(public)} public theorems. Allowed axioms: propext, Quot.sound', flush=True)
    if args.replay_kernels:
        # Include the constructive realizations as well as the theorem inventory.
        public.update(('UHM.OpenContact.recover', 'UHM.OpenContact.fill', 'UHM.ContactTransport.Recipe.make',
                       'UHM.ContactTransport.adjacent', 'UHM.ContactTransport.Operator.conjugate',
                       'UHM.ContactTransport.line', 'UHM.ActicaContactFormation.plant',
                       'UHM.ActicaContactFormation.certify', 'UHM.ActicaContactFormation.outcome',
                       'UHM.ContactTransport.Decision.step', 'UHM.ContactTransport.Decision.read'))
        public.update(('UHM.EncounterMemory.drift', 'UHM.EncounterMemory.residual',
                       'UHM.EncounterRecurrence.mixed', 'UHM.JunctionAccess.touch',
                       'UHM.JunctionAccess.gate', 'UHM.ActicaEncounter.probes',
                       'UHM.ActicaEncounter.marked', 'UHM.ActicaEncounter.witness',
                       'UHM.EncounterSocket.send', 'UHM.EncounterSocket.double',
                       'UHM.EncounterSocket.Receiver.input', 'UHM.EncounterLatch.tick',
                       'UHM.EncounterLatch.drive', 'UHM.EncounterLatch.machine',
                       'UHM.EncounterLatch.report', 'UHM.EncounterScan.step',
                       'UHM.EncounterScan.turn', 'UHM.EncounterGeneration.Trial',
                       'UHM.EncounterGeneration.Tests'))
        public.update(('UHM.OrbitImage.joint', 'UHM.OrbitImage.Seen',
                       'UHM.OrbitImage.Closed', 'UHM.OrbitImage.Repeats',
                       'UHM.OrbitSupport.Chain.pair', 'UHM.OrbitSupport.point',
                       'UHM.OrbitSupport.Generates', 'UHM.ActicaOrbit.present',
                       'UHM.ActicaOrbit.record', 'UHM.ActicaOrbit.reproduce',
                       'UHM.ActicaOrbit.Observable', 'UHM.ActicaOrbitExamples.rotate'))
        public.update(('UHM.ContactScale.Origin', 'UHM.ContactScale.Swap',
                       'UHM.ContactScale.Erasable', 'UHM.ContactScale.Uniform',
                       'UHM.ContactScale.Meet', 'UHM.ContactScale.Align',
                       'UHM.ContactScale.NoClock', 'UHM.ContactScale.Frame',
                       'UHM.ContactScale.Ring', 'UHM.ContactScale.TwoAt',
                       'UHM.ContactScale.Block', 'UHM.ContactScale.Comm',
                       'UHM.ContactScale.Free', 'UHM.ActicaContactScale.archive',
                       'UHM.ActicaContactScale.Test', 'UHM.ActicaContactScale.Scale',
                       'UHM.ActicaContactScale.sample', 'UHM.ActicaContactScale.result'))
        public.update(('UHM.ActicaReturnControls.First', 'UHM.ActicaReturnControls.Control',
                       'UHM.ActicaReturnFamily.mark', 'UHM.ActicaReturnFamily.reflect',
                       'UHM.ActicaReturnFamily.expand', 'UHM.ActicaReturnLineage.matchAt',
                       'UHM.ActicaReturnLineage.slots', 'UHM.ActicaReturnLineage.history',
                       'UHM.ActicaReturnLineage.Fades', 'UHM.ActicaReturnLineage.Cycle',
                       'UHM.ActicaReturnLineage.delay', 'UHM.ActicaReturnRepair.play',
                       'UHM.ActicaReturnRepair.Hits', 'UHM.ActicaReturnRepair.Repair',
                       'UHM.ActicaReturnRepair.checkpoints', 'UHM.ActicaReturnRepair.scan',
                       'UHM.ActicaReturnSource.pulse',
                       'UHM.ActicaReturnSource.initial', 'UHM.ActicaReturnGate.Blind',
                       'UHM.ActicaReturnGate.Resistant',
                       'UHM.ActicaReturnPace.matchesBy', 'UHM.ActicaReturnPace.Ahead',
                       'UHM.ActicaReturnPace.Dwindles'))
        public.update(('UHM.ContactTrace.imprint', 'UHM.ContactTrace.wait',
                       'UHM.ContactTrace.view', 'UHM.ContactTrace.Reverses',
                       'UHM.ContactTrace.Aligned', 'UHM.ContactTrace.feedback',
                       'UHM.ContactTrace.Device', 'UHM.ContactTrace.Pause',
                       'UHM.ContactTrace.start', 'UHM.ContactTrace.idle',
                       'UHM.ContactTrace.ports', 'UHM.ContactTrace.hit',
                       'UHM.ContactTrace.round', 'UHM.ContactTrace.run',
                       'UHM.ContactTrace.test', 'UHM.ContactTrace.Frame',
                       'UHM.ContactTrace.taps', 'UHM.ContactTrace.fires',
                       'UHM.ContactTrace.Covers', 'UHM.ContactTrace.Single',
                       'UHM.ContactTrace.Ring.sensor', 'UHM.ContactTrace.Ring.shift',
                       'UHM.ContactTrace.Ring.packet',
                       'UHM.ContactTrace.Panel.lit', 'UHM.ContactTrace.Panel.report',
                       'UHM.ContactTrace.Panel.Trial', 'UHM.ContactTrace.Panel.add',
                       'UHM.ContactTrace.Panel.train', 'UHM.ContactTrace.Panel.Covered'))
        public.update(('UHM.ContactTrace.Panel.visible', 'UHM.ContactTrace.Panel.Keeps',
                       'UHM.ContactTrace.Panel.tally', 'UHM.ContactTrace.Panel.Tour',
                       'UHM.ContactTrace.Panel.walk', 'UHM.ContactTrace.Panel.Spans',
                       'UHM.ContactTrace.Panel.send', 'UHM.ContactTrace.Panel.emit',
                       'UHM.ContactTrace.Panel.pairTime', 'UHM.ContactTrace.Panel.pilot',
                       'UHM.ContactTrace.Panel.store', 'UHM.ContactTrace.Panel.Block',
                       'UHM.ContactTrace.Panel.need', 'UHM.ContactTrace.Panel.prepare',
                       'UHM.ContactTrace.Panel.Flags', 'UHM.ContactTrace.Panel.note',
                       'UHM.ContactTrace.Panel.accept', 'UHM.ContactTrace.Panel.Cursor',
                       'UHM.ContactTrace.Panel.tick', 'UHM.ContactTrace.Panel.initial',
                       'UHM.ContactTrace.Panel.judge', 'UHM.ContactTrace.Panel.summary',
                       'UHM.ContactTrace.Panel.census',
                       'UHM.ContactTrace.Panel.Hidden.act', 'UHM.ContactTrace.Panel.Hidden.source',
                       'UHM.ContactTrace.Panel.Hidden.detector', 'UHM.ContactTrace.Panel.Hidden.liftPair',
                       'UHM.ContactTrace.Panel.Hidden.liftRoute', 'UHM.ContactTrace.Panel.Hidden.extend',
                       'UHM.ContactTrace.Panel.Mirror', 'UHM.ContactTrace.Panel.Reversible',
                       'UHM.ContactTrace.Panel.Ready', 'UHM.ContactTrace.Panel.leftProbe',
                       'UHM.ContactTrace.Panel.rightProbe', 'UHM.ContactTrace.Panel.challenge',
                       'UHM.ContactTrace.Panel.audit',
                       'UHM.ContactTrace.Panel.Decoder.Code',
                       'UHM.ContactTrace.Panel.Decoder.lookup',
                       'UHM.ContactTrace.Panel.Decoder.valid',
                       'UHM.ContactTrace.Panel.Decoder.probes',
                       'UHM.ContactTrace.Panel.Decoder.silence',
                       'UHM.ContactTrace.Panel.Decoder.table',
                       'UHM.ContactTrace.Panel.Decoder.observe',
                       'UHM.ContactTrace.Panel.Decoder.gain'))
        public.update('UHM.RouteGrid.' + name for name in (
            'Routes', 'Positive', 'Grid', 'Shape'))
        public.update('UHM.ContactBalance.' + name for name in (
            'Plan', 'flip', 'grant', 'step', 'start'))
        public.update('UHM.ContactMeter.' + name for name in (
            'Cell', 'initial', 'turn', 'advance', 'load', 'meter', 'device', 'raw',
            'cross', 'leftPulse', 'rightPulse', 'Measured', 'Fit', 'Whole', 'Universal', 'Possible'))
        public.update('UHM.ContactSource.' + name for name in (
            'Node', 'action', 'reflect', 'seen', 'engine', 'instrument'))
        public.update('UHM.BranchDriver.' + name for name in (
            'Stock', 'mirror', 'mass', 'floor', 'width', 'allowed', 'pick', 'debit', 'tick', 'advance', 'port'))
        public.update('UHM.BranchExecution.' + name for name in (
            'Chamber', 'resolve', 'source', 'self', 'terminal', 'read', 'observe', 'outcome', 'Scale', 'mixed'))
        public.update('UHM.BranchCounts.' + name for name in ('weight', 'Realizes', 'total'))
        public.update('UHM.BranchLaw.' + name for name in ('event', 'pairEvent', 'portEvent', 'Independent'))
        public.update('UHM.BranchFlux.' + name for name in ('Transfer', 'NoDrift', 'credit', 'right'))
        public.update(('UHM.BranchSampling.stride', 'UHM.BranchClass.word'))
        public.update('MathFoundations.Autogeny.ActionFrequency.' + name for name in (
            'hits', 'Limit', 'Stationary', 'copies', 'tally'))
        public.update('MathFoundations.Autogeny.ActionTransfer.' + name for name in (
            'Realizes', 'capacity', 'Walk', 'Routes', 'Closed', 'Bounded', 'Potential',
            'reserve', 'LocalTest', 'splitEdge'))
        public.update('UHM.BornChannel.' + name for name in (
            'Buffered', 'turn', 'unit', 'plus', 'minus', 'Sweep', 'Tests', 'diagonal', 'fourth'))
        public.update('UHM.BornTransfer.' + name for name in (
            'Recorder', 'bit', 'count', 'edge', 'Repeatable', 'Ports'))
        public.update('UHM.BornReadout.' + name for name in ('amplitude', 'raw', 'Complete'))
        public.update('UHM.BornSource.' + name for name in ('drum', 'fee', 'meter', 'pulse'))
        public.update('UHM.BornLimit.' + name for name in ('Above', 'reports', 'norm'))
        public.add('UHM.ContactAlgebra.Contact')
        public.update('UHM.ContactAlgebra.Contact.' + name for name in ('inv', 'spin', 'mix', 'ofGroup'))
        public.update('UHM.ContactObservation.' + name for name in (
            'Gate', 'Lab', 'Cmd', 'device', 'transition', 'put', 'control', 'listen', 'physical',
            'same', 'Signal', 'prepare', 'port', 'Tested', 'contact'))
        public.update('UHM.PhaseFreedom.' + name for name in (
            'Mode', 'Key', 'Signal', 'Cell', 'Address', 'origin', 'opposite', 'reflect', 'both',
            'drive', 'step', 'key', 'place', 'localLab', 'lab', 'total', 'single', 'solitary',
            'split', 'turned'))
        public.update('UHM.PhaseMeter.' + name for name in (
            'transverse', 'axis', 'pair', 'form', 'excess', 'Lines', 'Passive', 'Checks',
            'size', 'deficit', 'Matched', 'omitRoute'))
        public.update('UHM.PhaseWord.' + name for name in ('copies', 'multiples', 'send', 'parallel'))
        public.update('UHM.PhaseFrame.' + name for name in (
            'reading', 'load', 'Balance', 'Address', 'Calibrated'))
        public.update('UHM.OneContact.' + name for name in (
            'Test', 'inv', 'op', 'Test.contact', 'Source', 'Source.primitive', 'Source.lab',
            'Source.expand', 'Source.actual', 'Source.Tested', 'Source.contact'))
        public.update('UHM.PhaseEcho.' + name for name in (
            'residual', 'direct', 'twin', 'reverse', 'Echo', 'leg', 'control', 'flip', 'Cycle', 'Protocol'))
        public.update('UHM.PhaseExperiment.' + name for name in ('source', 'value', 'sample'))
        public.update('UHM.DelayPair.' + name for name in (
            'Pair', 'cross', 'atTick', 'Match', 'Cancel', 'Later', 'lab', 'start', 'Meters', 'scale', 'norm'))
        public.update('UHM.OrderTest.' + name for name in ('Drift', 'Schedule', 'cut', 'Move', 'divide'))
        public.update('UHM.ResetBound.' + name for name in ('Pack', 'Batch', 'Supply', 'Both'))
        public.update('UHM.ResetCircuit.' + name for name in ('Gate', 'hide', 'step', 'run', 'Local', 'Trial'))
        public.update('UHM.ResetBoundary.' + name for name in ('Bank', 'Fits', 'Service', 'dual', 'move'))
        public.update('UHM.ResetWitness.' + name for name in ('clock', 'origin', 'action'))
        public.update('UHM.PersistentFrame.' + name for name in (
            'same', 'Frame', 'label', 'Stable', 'send', 'localStep', 'Roster', 'pairs', 'equal',
            'detector', 'joinWord', 'scan', 'prepare'))
        public.update('UHM.FrameWitness.' + name for name in ('overwrite', 'copy', 'S', 'clear'))
        public.update('UHM.CellBath.' + name for name in ('g', 'states'))
        public.update('UHM.ShellCost.' + name for name in ('Reset', 'rescale', 'Fits'))
        public.update('UHM.ShellControl.' + name for name in ('run', 'Edge', 'Path', 'Connected'))
        public.update('UHM.ShellProgram.' + name for name in (
            'Service', 'Square', 'turn', 'edge', 'diagonal', 'parity'))
        public.update('UHM.ControlBoundary.' + name for name in ('Safe', 'Mobile', 'Readable', 'Faithful'))
        public.update('UHM.HiddenHistory.' + name for name in ('Simulates', 'tape', 'reduced'))
        public.update('UHM.StockOrder.' + name for name in ('BadStep', 'search'))
        public.update('UHM.StockWord.' + name for name in (
            'Contact', 'Runs', 'Contact.compose', 'summary', 'Exhausts'))
        public.update('UHM.StockCircuit.' + name for name in ('sum', 'Balance'))
        public.update('UHM.ExistenceLaw.' + name for name in (
            'Stock', 'Source', 'tick', 'state', 'stock', 'instrument', 'Complete', 'Account',
            'NoGain', 'start', 'stop', 'span', 'Changes', 'Persists', 'selects'))
        public.update('UHM.SelfSupply.' + name for name in (
            'Meter', 'entry', 'Checked', 'total', 'waste', 'routes', 'lost', 'Later', 'word',
            'cycleWord', 'need'))
        public.update('UHM.Regeneration.' + name for name in ('Same', 'Matches'))
        public.update('UHM.Survivor.' + name for name in ('recurrent', 'source', 'running', 'deadline'))
        public.add('UHM.Rebuilt.Regenerates')
        public.update('UHM.Formation.' + name for name in ('test', 'admits'))
        public.update('UHM.SeedTest.' + name for name in ('Body', 'display', 'switch', 'wiring', 'full', 'reduced'))
        public.update('UHM.StockScale.' + name for name in (
            'Fits', 'copies', 'Scale', 'Generates', 'Discrete', 'FiniteWindow', 'PackingBound',
            'Splits', 'SplitTest', 'ArbitrarilyFine', 'Fraction', 'fractionZero', 'fractionOne', 'fractionAdd'))
        public.update('UHM.StockPool.' + name for name in ('total', 'Trial', 'debit', 'credit', 'lab', 'applied'))
        public.update('UHM.StockReturn.' + name for name in ('tally', 'spent', 'made', 'Solvent', 'Closed'))
        public.update('UHM.StockBasis.' + name for name in ('Returnable', 'At', 'Local'))
        public.update('UHM.StockCapacity.' + name for name in ('Records', 'Bounded'))
        public.update('UHM.TransferForest.' + name for name in (
            'Flow', 'Mask', 'out', 'into', 'Net', 'Seen', 'other', 'link', 'bypass', 'forest',
            'diff', 'oriented', 'pulse', 'bump', 'Paid'))
        public.update('UHM.StockEncoding.' + name for name in ('count', 'Code', 'encode', 'level'))
        public.update('UHM.StockDescent.' + name for name in ('source', 'Factors', 'Observable', 'Realizes'))
        public.update('UHM.StockReconstruction.' + name for name in ('Tests', 'merger'))
        public.update('UHM.StockWitness.' + name for name in (
            'signal', 'Active', 'idle', 'gauge', 'oneWay', 'position', 'shuttle', 'Exchange',
            'circulation', 'inventory', 'material', 'Preparation', 'variableShuttle', 'contents'))
        public.update('UHM.ReachReturn.' + name for name in (
            'Reach', 'Returns', 'Closed', 'Trap', 'Sync', 'Reset', 'classes', 'toggle',
            'route', 'Moves', 'obstruction'))
        public.add('UHM.AccessProfile.Covers')
        public.update('UHM.AccessLoop.' + name for name in ('panel', 'Same', 'Circuits', 'Short'))
        public.add('UHM.AccessReserve.BoundedDraw')
        public.update('UHM.AccessMinimum.' + name for name in ('peak', 'need', 'remainder'))
        public.update('UHM.AccessTour.' + name for name in ('Visits', 'Tour', 'Recovery', 'RootChecks'))
        public.update('UHM.AccessProbe.' + name for name in ('Live', 'Separates', 'Paid'))
        public.update('UHM.AccessWitness.' + name for name in ('deposit', 'latch', 'detour', 'unitAt'))
        public.update('UHM.AccessLaw.' + name for name in ('instrument', 'Stock', 'Law'))
        public.add('UHM.AccessReconstruction.Calibration')
        public.update('UHM.AccessDecision.' + name for name in ('words', 'equality', 'failure'))
        public.update('UHM.PredictClosure.' + name for name in ('Row', 'Width', 'Stops', 'Finite'))
        public.update('UHM.PredictContact.' + name for name in (
            'joint', 'feedback', 'Visited', 'Tied', 'Predicts', 'Stable', 'LocalAccess', 'traces',
            'code', 'oscillator', 'register', 'tap', 'latch', 'idle', 'switched'))
        public.update('UHM.PredictWire.' + name for name in (
            'Edge', 'Core', 'State', 'blank', 'Cmd', 'target', 'Near', 'put', 'step', 'lab', 'fire',
            'key', 'Classes', 'Plan', 'Bounded', 'Complete', 'Restores', 'active', 'sweep',
            'Body', 'pack', 'Valid', 'act', 'source', 'instrument', 'start'))
        public.update('UHM.PredictRenewal.' + name for name in ('LoopsRecover', 'Forced', 'Changes'))
        public.add('UHM.PredictEntry.ClosedList')
        public.update('UHM.PredictPair.' + name for name in (
            'reflect', 'localStep', 'move', 'together', 'read', 'lab', 'act', 'source', 'Aligned',
            'Simple', 'sender', 'shift'))
        public.update('UHM.PredictGate.' + name for name in ('line', 'hub'))
        public.update('UHM.Necessity.' + name for name in (
            'Device', 'Reliable', 'Touch', 'Hits', 'Size', 'label', 'row', 'Band', 'Limit',
            'Admits', 'Both'))
        public.update('UHM.NecessityTwin.' + name for name in (
            'phase', 'port', 'fold', 'limit', 'inward', 'step', 'act', 'source', 'lab',
            'instrument', 'Near'))
        public.update('UHM.NecessityBirth.' + name for name in (
            'Slots', 'initial', 'filled', 'contents', 'produce', 'device', 'child'))
        public.update('UHM.NecessityMeeting.' + name for name in ('debt', 'peak'))
        public.update('UHM.NecessityReturn.' + name for name in (
            'tier', 'Levels', 'route', 'signal', 'Restores'))
        public.update('UHM.DivisionRule.' + name for name in (
            'Verdict', 'Pools', 'Unopposed', 'Strict', 'Recorded'))
        public.update('UHM.DivisionAccess.' + name for name in (
            'Reach', 'Saturated', 'Generated', 'twoThree', 'act', 'execute', 'Allowed'))
        public.update('UHM.DivisionSource.' + name for name in ('wins', 'rule', 'act', 'source'))
        public.update('UHM.DivisionCycle.' + name for name in (
            'Pair', 'shift', 'pair', 'phase', 'base', 'lane', 'clamp', 'act', 'source',
            'lab', 'start', 'low', 'code', 'device'))
        public.update('UHM.DivisionBatch.' + name for name in (
            'Paid', 'Batch', 'Service', 'Sustained', 'Uniform'))
        public.update('UHM.DivisionContact.' + name for name in (
            'Record', 'Erasing', 'Available', 'Transfer'))
        public.update('UHM.DivisionProbe.' + name for name in (
            'Move', 'Runs', 'Outcome', 'Probe', 'Replicates'))
        public.update('UHM.DivisionDevice.' + name for name in (
            'Debit', 'test', 'release', 'Output', 'natural'))
        public.update('UHM.ReceiverCarrier.' + name for name in ('Plan', 'Cell', 'create', 'carrier', 'Born'))
        public.update('UHM.ReceiverSmall.' + name for name in ('SendsSmaller', 'Both'))
        public.update('UHM.Receiver.' + name for name in (
            'Thin', 'Extra', 'Slot', 'Boundary', 'Pledged'))
        public.update('UHM.ReceiverEdge.' + name for name in (
            'one', 'two', 'four', 'G', 'S', 'o', 'center', 'code', 'device'))
        public.update('UHM.ReceiverBirth.' + name for name in (
            'Cmd', 'pair', 'sender', 'move', 'act', 'read', 'instrument', 'full', 'project', 'Autonomous'))
        public.update('UHM.ReceiverFactors.' + name for name in (
            'view', 'key', 'Isolates', 'Local', 'Separate', 'parts'))
        public.update('UHM.ReceiverRights.' + name for name in (
            'Vault', 'Pays', 'Honors', 'Keeps', 'Functional', 'Protected', 'pool', 'forecast'))
        public.update('UHM.ReceiverLedger.' + name for name in ('Series', 'Deferred'))
        public.update('UHM.AutonomyClock.' + name for name in (
            'clock', 'sensor'))
        public.update('UHM.Autonomy.' + name for name in (
            'pulses', 'orbit', 'Returns', 'Dock', 'Detects', 'Loop', 'seek', 'stamp',
            'contact', 'Active', 'code', 'policy'))
        public.update('UHM.AutonomyStock.' + name for name in (
            'G', 'units', 'fast', 'slow'))
        public.update('UHM.AutonomyLine.' + name for name in (
            'Report', 'run', 'count', 'offers', 'issued', 'hits', 'Heritable', 'history',
            'Prevails'))
        public.update('UHM.AutonomyEncounter.' + name for name in (
            'Reply', 'Scene', 'born', 'age', 'request', 'panel', 'attempt', 'opens',
            'Hits'))
        public.update('UHM.AutonomyRace.' + name for name in (
            'Event', 'copy', 'birth', 'population', 'singles', 'doubles', 'quiet'))
        public.update('UHM.AutonomyBirth.' + name for name in (
            'Lot', 'lag', 'slot', 'spawn'))
        public.update('UHM.AutonomyBlind.' + name for name in (
            'blind', 'sensor', 'fast', 'slow'))
        public.update('UHM.AutonomySource.' + name for name in (
            'number', 'quick', 'single', 'step', 'turns', 'sequence', 'family', 'factor',
            'copies'))
        public.update('UHM.IndividuationTree.' + name for name in (
            'size', 'Context', 'plug', 'extra', 'before', 'after', 'Path',
            'comb', 'val', 'Reach', 'Associative', 'Variety', 'Change', 'sensor'))
        public.update('UHM.IndividuationLinear.' + name for name in (
            'act', 'older', 'younger'))
        public.update('UHM.IndividuationLocal.' + name for name in (
            'Channel', 'left', 'right', 'Frames', 'Own', 'Autonomous', 'Commutes',
            'drive', 'project', 'run', 'Complete'))
        public.update('UHM.IndividuationLocal.Hidden.' + name for name in (
            'Cell', 'first', 'second'))
        public.update('UHM.IndividuationLocal.Exposed.' + name for name in (
            'first', 'second'))
        public.update('UHM.IndividuationLocal.Coupled.' + name for name in (
            'change', 'first', 'second'))
        public.update('UHM.IndividuationBus.' + name for name in (
            'Cell', 'Pair', 'Phases', 'hear', 'response', 'packet', 'Private',
            'tune', 'cycle', 'iterate', 'divisor', 'request', 'correct', 'valid',
            'regulate', 'horizon', 'Full', 'Quiet', 'deliver'))
        public.update('UHM.IndividuationOrigin.' + name for name in (
            'remember', 'record', 'exchange', 'mature', 'first', 'second'))
        public.update('UHM.IndividuationScale.' + name for name in (
            'cell', 'pair', 'phases', 'Aligned'))
        public.update('UHM.IndividuationWorld.' + name for name in (
            'State', 'interact', 'generate', 'coupling', 'pairAt', 'reading', 'Intrinsic',
            'differ'))
        public.add('UHM.IndividuationRole.senior')
        public.update('UHM.OwnGoal.' + name for name in (
            'window', 'Realizes', 'pursue', 'choose', 'play', 'Veto', 'Compatible',
            'issue', 'pulse', 'ready', 'back', 'span', 'budgets', 'seek', 'track',
            'signal', 'interactWithPort', 'unfoldSource', 'phasesAt', 'release',
            'writeAt', 'funded', 'together', 'togetherStep', 'success', 'synchronous', 'Oppose'))
        public.update('UHM.MotiveFork.' + name for name in (
            'profile', 'Separates', 'Image', 'point', 'Fork', 'observed', 'Organization',
            'toggle', 'silent', 'frozen', 'shift', 'mask'))
        public.update('UHM.Motive.' + name for name in (
            'Event', 'balance', 'pass', 'gain', 'loss', 'options', 'decisive', 'probe',
            'produceAt', 'retrieve', 'relay', 'answer', 'covers', 'possibleReply', 'pressure',
            'transmit', 'contact', 'screen', 'arm', 'Body', 'action', 'run', 'tag', 'retained',
            'Episode', 'sign', 'traceAt', 'drive', 'Transfers', 'outlet', 'ports', 'comparisons'))
        public.update('UHM.MotiveAnchor.' + name for name in (
            'Graph', 'Path', 'Linked', 'Predict', 'Reached', 'relative', 'Fits', 'Known',
            'Mask', 'change', 'Conflict', 'label', 'finitePath', 'finitePredict', 'finiteConflict',
            'Determined'))
        public.update('UHM.YardstickOrder.' + name for name in (
            'Keeps', 'Loss', 'Now', 'revise', 'Stage', 'monitor', 'Covers', 'depth',
            'search', 'toggle', 'timer'))
        public.update('UHM.Yardstick.' + name for name in (
            'separates', 'opening', 'witness', 'recognize', 'cell', 'join', 'attempt',
            'State', 'record', 'action', 'step', 'execute', 'Reversal', 'learned',
            'nextLine', 'elapsed', 'lineAt', 'time', 'useTrace', 'lab', 'group',
            'dominates', 'service', 'answered', 'ranks'))
        public.update('UHM.SharedClock.' + name for name in (
            'Checks', 'Carrier', 'contactOf', 'seed', 'meter', 'Calibrate'))
        if args.diakrisis:
            public.update('UHM.FirstDistinction.' + name for name in ('gate', 'probe'))
            public.update('Diakrisis.ActicaSymmetry.Genesis.' + name for name in (
                'Term', 'height', 'eval', 'sensor', 'plug', 'Separates', 'Placement', 'Stage', 'gate', 'lamp'))
            public.update('UHM.BranchInterface.' + name for name in ('sense', 'query', 'signal'))
            public.update('Diakrisis.ActicaSymmetry.Branch.' + name for name in ('log', 'first', 'Selects'))
        public.update('UHM.GeometryFloor.' + name for name in ('energy',))
        public.update('UHM.GeometryWords.' + name for name in (
            'Reachable', 'Profile', 'panel', 'polarity', 'Gap', 'Paired',
            'Trial', 'Trial.ref', 'Trial.test', 'Trial.Hit'))
        public.update('UHM.GeometrySymmetry.' + name for name in (
            'Key', 'mirror', 'Lab', 'Lab.side', 'Lab.word', 'Lab.Valid', 'add',
            'source', 'system', 'start', 'Observable', 'counter'))
        public.update('UHM.Uniform.' + name for name in (
            'Op', 'Rule', 'parallel', 'zip', 'GeneratedHere', 'Internal', 'Coherent', 'program',
            'code'))
        public.update('UHM.FiniteRule.' + name for name in (
            'step', 'travel', 'Point', 'search', 'parallel', 'program', 'chain', 'depth'))
        public.update('UHM.RegionLaw.' + name for name in (
            'Laws', 'Stable', 'Coordinates', 'splice', 'full'))
        public.update('UHM.RuleMass.' + name for name in (
            'Batch', 'Inside', 'Margins', 'freeBatch', 'Represents', 'run', 'outcome', 'inputs',
            'Measured'))
        public.update('UHM.SelectionView.' + name for name in (
            'Single', 'Forced', 'core', 'Law', 'View', 'advance', 'Path'))
        public.update('UHM.SelectionCost.' + name for name in (
            'Below', 'LocalPortion', 'Strategy', 'strategy', 'block', 'tickets', 'hits',
            'Realizes'))
        public.update('UHM.RecordRule.' + name for name in (
            'label', 'key', 'turn', 'change', 'Preserves', 'bit', 'decoder', 'coupled'))
        public.update('UHM.RecordObserver.' + name for name in (
            'Resource', 'source', 'V', 'valid', 'act', 'supply', 'same', 'visible'))
        public.update('UHM.RecordTrial.' + name for name in (
            'Trial', 'play', 'Composes', 'clean', 'depend', 'crossRead', 'result', 'cells',
            'extra', 'table'))
        public.update('UHM.ResponseChoice.' + name for name in (
            'Command', 'plus', 'pos', 'square', 'energy', 'cost', 'q', 'Interval', 'axis', 'row',
            'Admits', 'Minimum', 'Reading'))
        public.update('UHM.FreeLaw.' + name for name in (
            'Tree', 'eval', 'Congruence', 'Common', 'Joint', 'lift', 'embed',
            'Congruence.relation', 'Congruence.op', 'Congruence.input', 'Generated'))
        public.update('UHM.Routing.' + name for name in ('Lift', 'Good', 'select'))
        public.update('UHM.SelfContext.' + name for name in (
            'fixed', 'system', 'stable', 'indist', 'Part', 'Part.view', 'Cell',
            'Extension.Node', 'Extension.Point', 'Extension.op', 'Extension.world',
            'Extension.part', 'Extension.shadow', 'Extension.key', 'Extension.same',
            'walk', 'reaches', 'Realized', 'sharp', 'blind'))
        public.update('UHM.RecordOrder.' + name for name in (
            'Entry', 'Slot', 'State', 'write', 'join', 'extendsSlot', 'before',
            'left', 'right', 'done', 'blank', 'W', 'point', 'flipSlot', 'flip',
            'perm', 'rename', 'reverseAll'))
        public.update('UHM.RecordWeights.' + name for name in ('count', 'Fits', 'weights'))
        public.update('UHM.Switch.' + name for name in (
            'wire', 'SwitchTest', 'Independent', 'Opposite', 'Quarter', 'observe', 'Disk',
            'pair', 'reader', 'Antipodes', 'Blind', 'Steer', 'bit', 'loop', 'chain', 'Phase',
            'Shares', 'Flips', 'Split', 'mirror', 'swap', 'thin', 'line', 'other',
            'Double.board₂', 'Double.read', 'Double.lab', 'Double.s₁', 'Double.s₂',
            'Double.turn', 'Double.s₃'))
        public.update('UHM.Organization.' + name for name in (
            'Period', 'bell', 'offers', 'shelf', 'choices', 'seek', 'Load', 'pulse', 'windows',
            'Timely', 'serves', 'pilot', 'test', 'Meets', 'arrange', 'Fit', 'unionLine', 'plan',
            'answer', 'Register', 'empty', 'tick', 'close', 'room', 'ReadyForAny', 'orbit',
            'JointTour.move', 'JointTour.step', 'JointTour.atStep', 'JointTour.site',
            'JointTour.samples', 'JointTour.relay', 'JointTour.observe'))
        public.update('UHM.Accumulation.' + name for name in (
            'Flat', 'cross', 'thread', 'roll', 'advance', 'Includes', 'Simulates', 'Joint', 'twice',
            'stride', 'earliest', 'compact', 'WithinSteps', 'Immediate',
            'policy', 'Fits', 'Knows', 'Odd', 'History', 'lookup', 'admitPair',
            'panel', 'survey', 'acquire'))
        public.update('UHM.ContactLearning.' + name for name in (
            'Preserves', 'run', 'Sends', 'Visits', 'store', 'read', 'trial',
            'residual', 'corrected', 'Within'))
        public.update('UHM.SelfExperiment.' + name for name in (
            'Quiet', 'Insulated', 'Rigid', 'Three', 'left', 'right', 'sweep', 'whole', 'Gain',
            'Trigger', 'sample', 'Chart', 'setting', 'pulse', 'Scan', 'Tied', 'edge', 'actual',
            'Order.touch', 'Order.play', 'Order.Starts', 'Order.Rich', 'Order.pass',
            'Consequence', 'Controls.seed', 'Controls.alternating'))
        public.update('UHM.ContactTrace.Panel.Echo.' + name for name in (
            'Path', 'Bench', 'capture', 'bank', 'play', 'undo',
            'back', 'point', 'echo', 'knows', 'insert', 'extend',
            'expand', 'layer', 'closed', 'Legal', 'Has', 'Accessible',
            'Limit', 'Question', 'answer', 'read', 'ask', 'discover',
            'Split', 'Memory', 'initial', 'propose', 'step', 'tick', 'Rest',
            'learner', 'collisions', 'forward', 'backward', 'Together', 'Related',
            'Term', 'eval', 'Contrast.Site', 'Contrast.act', 'Contrast.lampAt', 'Contrast.fixture',
            'Contrast.stream', 'Span', 'contained', 'reopen'))
        public.update(('UHM.Arrival.Fits', 'UHM.Arrival.detour', 'UHM.Arrival.contrast', 'UHM.Arrival.loop',
                       'UHM.Arrival.circuit', 'UHM.Arrival.complete', 'UHM.Arrival.Band', 'UHM.Arrival.accepts',
                       'UHM.Arrival.sample', 'UHM.Arrival.Confusable', 'UHM.Arrival.estimate',
                       'UHM.Arrival.CanAct', 'UHM.Arrival.CanStore', 'UHM.Arrival.pair', 'UHM.Arrival.late',
                       'UHM.Arrival.Triangle.travel', 'UHM.Arrival.Triangle.trial', 'UHM.Arrival.maxCost',
                       'UHM.Arrival.width', 'UHM.Arrival.stopError', 'UHM.Arrival.roundTrip',
                       'UHM.Arrival.distance', 'UHM.Arrival.geometryLimit', 'UHM.Arrival.Wait',
                       'UHM.Arrival.Survives', 'UHM.Arrival.Delayed'))
        public.update(('UHM.ActicaMixedClock.PositiveLegs', 'UHM.ActicaMixedClock.Within',
                       'UHM.ActicaControlCut.Circuit', 'UHM.ActicaControlCut.Reached',
                       'UHM.ActicaControlCut.output', 'UHM.ActicaControlCut.Emits',
                       'UHM.ActicaControlCut.Cut', 'UHM.ActicaControlCut.writer',
                       'UHM.ActicaControlCut.joint', 'UHM.ActicaControlCut.Covers',
                       'UHM.ActicaControlCut.Fits', 'UHM.ActicaControlCut.Possible',
                       'UHM.ActicaControlCut.feedback', 'UHM.ActicaPhaseRecord.Lossless',
                       'UHM.ActicaPhaseRecord.record', 'UHM.ActicaPhaseRecord.trials',
                       'UHM.ActicaPhaseRecord.archive', 'UHM.ActicaPhaseRecord.Affordable',
                       'UHM.ActicaPhaseRecord.exchange', 'UHM.ActicaSharedContact.Admissible',
                       'UHM.ActicaSharedContact.accept', 'UHM.ActicaSharedContact.count',
                       'UHM.ActicaSharedContact.demand', 'UHM.ActicaSharedContact.admitAt',
                       'UHM.ActicaSharedContact.Period', 'UHM.ActicaSharedContact.Site.useOne',
                       'UHM.ActicaSharedContact.Site.logbook', 'UHM.ActicaPhaseWeights.mass',
                       'UHM.ActicaPhaseWeights.select', 'UHM.ActicaPhaseWeights.score',
                       'UHM.ActicaPhaseWeights.Dial.phases',
                       'UHM.ActicaPhaseWeights.Dial.coin', 'UHM.ActicaPhaseWeights.Dial.pair',
                       'UHM.ActicaPhaseWeights.Dial.middle',
                       'UHM.ActicaPhaseWeights.Dial.counts',
                       'UHM.ActicaPhaseWeights.Dial.profile', 'UHM.ActicaPhaseWeights.support',
                       'UHM.ActicaPhaseSchedule.plan'))
        public.update(('UHM.PulseOrigin.modulus', 'UHM.PulseCounter.joint', 'UHM.PulseCube.bits',
                       'UHM.PulseContact.selector', 'UHM.PulseMetric.readProbe',
                       'UHM.PulseMechanism.Bench.load', 'UHM.PulseMechanism.Bench.action',
                       'UHM.PulseReturn.tick', 'UHM.ActicaPulseSource.program', 'UHM.ActicaPulseSource.cert'))
        public.update(('UHM.EndogenousLedger.count', 'UHM.EndogenousLedger.undo'))
        public.update(('UHM.EndogenousTurn.drive', 'UHM.ActicaEndogenous.respond'))
        public.update(('UHM.EndogenousFeedback.depth', 'UHM.EndogenousBit.correction',
                       'UHM.EndogenousCells.selector', 'UHM.EndogenousStock.move', 'UHM.ActicaEndogenous.pass'))
        public.update(('UHM.OrderFeedback.order', 'UHM.OrderFeedback.loop', 'UHM.OrderFeedback.Bands.select',
                       'UHM.OrderPhase.policy', 'UHM.OrderDynamics.law', 'UHM.ActicaOrderLoop.cert'))
        public.update(('UHM.ScaleTail.Menu.verdict', 'UHM.ScaleImage.backward',
                       'UHM.ActicaScale.Realization.cell', 'UHM.ActicaScale.extend'))
        public.update(('UHM.TraceShield.Control.erase', 'UHM.TraceDelay.common',
                       'UHM.TraceWheel.cell', 'UHM.TracePort.port'))
        public.update(('UHM.ActicaRenewalLift.Lawful.hom', 'UHM.ActicaRepertoire.Coherent.store',
                       'UHM.LayerRenewal.Tape.tape',
                       'UHM.ActicaEffectSource.Cell.cert', 'UHM.EffectRetention.wait',
                       'UHM.EffectRetention.Schedule.plan',
                       'UHM.PairAmbiguity.oneBit', 'UHM.ActicaCarrier.Law.cert', 'UHM.ActicaCarrier.Law.apparatus',
                       'UHM.RefusalObservation.Rank.canonical', 'UHM.EndogenousActions.exchange',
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
        public.update(('UHM.EntropyLedger.weight', 'UHM.EntropyLedger.grid',
                       'UHM.EntropyLedger.cells', 'UHM.EntropyLedger.row',
                       'UHM.EntropyLedger.col', 'UHM.EntropyLedger.rows',
                       'UHM.EntropyLedger.cols', 'UHM.EntropyLedger.marginal',
                       'UHM.EntropyLedger.joint', 'UHM.EntropyLedger.Independent',
                       'UHM.EntropyLedger.bits', 'UHM.ParityCycle.Site',
                       'UHM.ParityCycle.diff', 'UHM.ParityCycle.bit',
                       'UHM.ParityCycle.parity', 'UHM.ParityCycle.tick',
                       'UHM.ParityCycle.turn', 'UHM.ParityCycle.flip',
                       'UHM.ParityCycle.motion', 'UHM.ParityCycle.Table',
                       'UHM.ParityCycle.advance', 'UHM.ParityCycle.hidden',
                       'UHM.ParityCycle.paired', 'UHM.ParityCycle.ready',
                       'UHM.ParityCycle.Flat', 'UHM.ParityCycle.sites',
                       'UHM.ParityCycle.agreement', 'UHM.ParityCycle.reset',
                       'UHM.ParityCycle.detector', 'UHM.ReadyOrder.Sorted',
                       'UHM.PairRenewal.Pair', 'UHM.PairRenewal.Site',
                       'UHM.PairRenewal.Counts', 'UHM.PairRenewal.ports',
                       'UHM.PairRenewal.all', 'UHM.PairRenewal.ready',
                       'UHM.PairRenewal.gate', 'UHM.PairRenewal.update',
                       'UHM.PairRenewal.Pool', 'UHM.PairRenewal.Pool.weight',
                       'UHM.PairRenewal.Pool.total', 'UHM.PairRenewal.Pool.ordered',
                       'UHM.PairRenewal.joint', 'UHM.PairRenewal.advance',
                       'UHM.ReadinessEntropy.input', 'UHM.ReadinessEntropy.output',
                       'UHM.RenewalTape.Tape', 'UHM.RenewalTape.tick',
                       'UHM.RenewalTape.turn', 'UHM.RenewalTape.motion',
                       'UHM.RenewalTape.pass', 'UHM.RenewalTape.lap',
                       'UHM.RenewalTape.slots', 'UHM.RenewalTape.layout',
                       'UHM.RenewalTape.code', 'UHM.RenewalTape.rotate',
                       'UHM.RenewalTape.width', 'UHM.RenewalLaw.tapes',
                       'UHM.RenewalLaw.read', 'UHM.RenewalLaw.eval',
                       'UHM.RenewalLaw.total', 'UHM.RenewalFrequency.bit',
                       'UHM.RenewalFrequency.zeros', 'UHM.RenewalFrequency.sum',
                       'UHM.RenewalFrequency.agrees', 'UHM.RenewalFrequency.top',
                       'UHM.PhaseEntropy.agree', 'UHM.PhaseEntropy.table'))
        public.update(('UHM.RecordLift.Retains', 'UHM.RecordLift.Lifts',
                       'UHM.RecordLift.New', 'UHM.RecordLift.Fibre',
                       'UHM.RecordLift.Match', 'UHM.RecordLift.localMap',
                       'UHM.RecordLift.send', 'UHM.RecordLift.takeBack',
                       'UHM.RecordLift.assemble', 'UHM.DisplayEntropy.mass',
                       'UHM.DisplayEntropy.weight', 'UHM.DisplayEntropy.Split',
                       'UHM.PersistentCuts.now', 'UHM.PersistentCuts.Keeps',
                       'UHM.PersistentCuts.Repeats', 'UHM.AccessibleGrowth.Forks',
                       'UHM.AccessibleGrowth.Supply', 'UHM.ProductMixer.Aligned',
                       'UHM.ProductMixer.Separate', 'UHM.ProductMixer.Relabeling',
                       'UHM.ProductMixer.RankAtMostOne', 'UHM.ProductMixer.advance',
                       'UHM.ProductMixer.two', 'UHM.ProductMixer.search',
                       'UHM.ProductMixer.boost', 'UHM.ProductMixer.preparation',
                       'UHM.CorrelationFront.Bank', 'UHM.CorrelationFront.Source',
                       'UHM.CorrelationFront.lo', 'UHM.CorrelationFront.push',
                       'UHM.CorrelationFront.heads', 'UHM.CorrelationFront.tail',
                       'UHM.CorrelationFront.pack', 'UHM.CorrelationFront.step',
                       'UHM.CorrelationFront.back', 'UHM.CorrelationFront.motion',
                       'UHM.CorrelationFront.read', 'UHM.CorrelationFront.prev',
                       'UHM.RecordLaw.selected', 'UHM.RecordLaw.after',
                       'UHM.RecordLaw.roll', 'UHM.RecordLaw.showLast',
                       'UHM.RecordLaw.words', 'UHM.RecordLaw.histogram',
                       'UHM.RecordLaw.countBit', 'UHM.RecordLaw.likelihood',
                       'UHM.RecordStream.Feed', 'UHM.RecordStream.World',
                       'UHM.RecordStream.prepend', 'UHM.RecordStream.move',
                       'UHM.RecordStream.undo', 'UHM.RecordStream.motion',
                       'UHM.RecordStream.seen', 'UHM.RecordStream.atTime',
                       'UHM.ContactOrigin.pulled', 'UHM.ContactOrigin.Parallel'))
        public.update(('UHM.DepthKernel.Same', 'UHM.DepthKernel.same_decidable',
                       'UHM.DepthKernel.table', 'UHM.ReturnQueue.step',
                       'UHM.ReturnQueue.state', 'UHM.ReturnQueue.q',
                       'UHM.ReachableMemory.Dynamics', 'UHM.ReachableMemory.run',
                       'UHM.ReachableMemory.future', 'UHM.ReachableMemory.response',
                       'UHM.ReachableMemory.advance', 'UHM.ReachableMemory.Reach',
                       'UHM.ReachableMemory.Plateau', 'UHM.ReachableMemory.Exact',
                       'UHM.ReachableMemory.FiniteExact', 'UHM.ReachableMemory.canonical',
                       'UHM.ReachableMemory.Growth', 'UHM.ReachableMemory.orbit',
                       'UHM.ReturnOrbit.Repeats', 'UHM.ReturnOrbit.Follows',
                       'UHM.ReturnOrbit.Returns', 'UHM.ReturnPairs.children',
                       'UHM.ReturnPairs.catalogue', 'UHM.ReturnTest.plant',
                       'UHM.ReturnTest.closes', 'UHM.ReturnWindow.Covers',
                       'UHM.ReturnBinary.Changes', 'UHM.ReturnBinary.Recovers',
                       'UHM.ReturnBinary.bits', 'UHM.ReturnBinary.first',
                       'UHM.ReturnBinary.second', 'UHM.ReturnBridge.ready',
                       'UHM.ReturnBridge.attempt', 'UHM.ReturnBridge.progress',
                       'UHM.ReturnBridge.Continues', 'UHM.ReturnBridge.room',
                       'UHM.ReturnEvidence.detects',
                       'UHM.ReturnStock.Legal', 'UHM.ReturnStock.load',
                       'UHM.ReturnStock.supply', 'UHM.ReturnStock.ledger',
                       'UHM.ReturnStock.inventory'))
        public.update(('UHM.ReturnSelection.Rest', 'UHM.ReturnSelection.Meeting',
                       'UHM.CarrierContact.Cell', 'UHM.CarrierContact.idle',
                       'UHM.CarrierContact.digit', 'UHM.CarrierContact.charge',
                       'UHM.CarrierContact.Valid', 'UHM.CarrierContact.load',
                       'UHM.CarrierContact.flip', 'UHM.CarrierContact.recruit',
                       'UHM.CarrierContact.contact', 'UHM.CarrierContact.CanRecruit',
                       'UHM.PathAddress.code', 'UHM.PathAddress.next',
                       'UHM.PathAddress.readout', 'UHM.ReturnLocal.first',
                       'UHM.ReturnLocal.second', 'UHM.ReturnLocal.sockets',
                       'UHM.CarrierBank.advance', 'UHM.CarrierBank.pack',
                       'UHM.CarrierBank.word', 'UHM.CarrierBank.run',
                       'UHM.CarrierBank.read', 'UHM.CarrierSupply.connect',
                       'UHM.CarrierSupply.demand', 'UHM.CarrierSupply.stock',
                       'UHM.CarrierSupply.trace'))
        public.update(('UHM.BondCell.Patch', 'UHM.BondCell.charge',
                       'UHM.BondCell.mode', 'UHM.BondCell.assemble',
                       'UHM.BondCell.complement', 'UHM.BondCell.swapA',
                       'UHM.BondCell.swapB', 'UHM.BondCell.Swap',
                       'UHM.BondCell.run', 'UHM.BondCapacity.Word',
                       'UHM.BondCapacity.Prepares', 'UHM.BondPress.Paired',
                       'UHM.BondPress.Triple', 'UHM.BondPress.view',
                       'UHM.BondPress.Link', 'UHM.BondPress.Exchange',
                       'UHM.BondPress.patchTurn', 'UHM.BondPress.modeTurn',
                       'UHM.BondPress.Gate', 'UHM.BondPress.gate',
                       'UHM.BondPress.applyWord', 'UHM.BondPress.execute',
                       'UHM.BondPress.inventory', 'UHM.BondPress.press',
                       'UHM.BondPress.Fresh', 'UHM.BondCapture.forward',
                       'UHM.BondCapture.backward', 'UHM.BondCapture.turn',
                       'UHM.BondCapture.revertTurn', 'UHM.BondCapture.delay',
                       'UHM.BondCapture.arrival', 'UHM.BondTree.Edge',
                       'UHM.BondTree.Field', 'UHM.BondTree.Path',
                       'UHM.BondTree.Connected', 'UHM.BondTree.Uniform',
                       'UHM.BondTree.Along', 'UHM.BondTree.Acyclic',
                       'UHM.BondTree.AllBridges', 'UHM.BondTree.exchange',
                       'UHM.BondTree.sweep', 'UHM.BondTree.Covers',
                       'UHM.BondTree.mass', 'UHM.BondWork.energy',
                       'UHM.BondWork.gap', 'UHM.BondWork.Stable',
                       'UHM.BondWork.block', 'UHM.BondMachine.carry',
                       'UHM.BondMachine.cycle', 'UHM.BondMachine.output',
                       'UHM.BondMachine.port', 'UHM.BondMachine.residual',
                       'UHM.BondMachine.Equilibrated', 'UHM.BondOrbit.swap',
                       'UHM.BondOrbit.wire', 'UHM.BondOrbit.Transitive',
                       'UHM.BondOrigin.Realized'))
        public.update(('UHM.PassAmbiguity.Edge', 'UHM.PassAmbiguity.next',
                       'UHM.PassAmbiguity.Frame', 'UHM.PassAmbiguity.swap',
                       'UHM.PassAmbiguity.run', 'UHM.PassAmbiguity.Effect',
                       'UHM.PassAmbiguity.classify', 'UHM.PassAmbiguity.applyEffect',
                       'UHM.PassAmbiguity.marker', 'UHM.ContactRow.Raw',
                       'UHM.ContactRow.Row', 'UHM.ContactRow.Spare',
                       'UHM.ContactRow.reply', 'UHM.ContactRow.cost',
                       'UHM.ContactRow.reserve', 'UHM.ContactRow.extract',
                       'UHM.ContactRow.chain', 'UHM.ContactField.State',
                       'UHM.ContactField.Reading', 'UHM.ContactField.Table',
                       'UHM.ContactField.toggle', 'UHM.ContactField.fee',
                       'UHM.ContactField.Exact', 'UHM.ContactField.Closed',
                       'UHM.ContactField.erase', 'UHM.ContactField.paid',
                       'UHM.ContactField.potential', 'UHM.ContactField.difference',
                       'UHM.ContactCut.mix', 'UHM.ContactCut.Separate',
                       'UHM.ContactCut.Local', 'UHM.ContactOrder.run',
                       'UHM.ContactOrder.Travel', 'UHM.ContactOrder.rim',
                       'UHM.ContactOrder.ClosedAt', 'UHM.ContactOrder.Block',
                       'UHM.ContactOrder.Starts', 'UHM.ContactOrder.Reversible',
                       'UHM.ContactOrder.pair', 'UHM.ContactSupply.Packed',
                       'UHM.ContactSupply.load', 'UHM.ContactSupply.increment',
                       'UHM.ContactSupply.separate', 'UHM.ContactSupply.seats',
                       'UHM.ContactSupply.count', 'UHM.ContactSupply.device',
                       'UHM.ContactSupply.occupied', 'UHM.ContactSupply.vacant',
                       'UHM.ContactSupply.single', 'UHM.ContactHosts.Eligible',
                       'UHM.ContactHosts.Possible', 'UHM.ContactHosts.Least',
                       'UHM.ContactHosts.Contact', 'UHM.HostAlternation.Visible',
                       'UHM.HostAlternation.bits', 'UHM.HostAlternation.Allowed',
                       'UHM.HostAlternation.Next', 'UHM.HostAlternation.Covers',
                       'UHM.HostAlternation.mirror', 'UHM.HostAlternation.Marked',
                       'UHM.HostAlternation.observe', 'UHM.HostAlternation.move',
                       'UHM.HostAlternation.reflect', 'UHM.HostAlternation.stock',
                       'UHM.HostAlternation.Realized', 'UHM.HostAlternation.priority',
                       'UHM.ContactCarrier.sharedLoad', 'UHM.ContactCarrier.common',
                       'UHM.ContactCarrier.deposit', 'UHM.ContactCarrier.opposite'))
        public.update(('UHM.MoveFlow.Walk', 'UHM.SingleContact.Below',
                       'UHM.SingleContact.Monotone', 'UHM.SingleContact.OneLoss',
                       'UHM.SingleContact.Laws', 'UHM.SingleContact.atom',
                       'UHM.ContactIndependence.Preserves', 'UHM.ContactIndependence.Elementary',
                       'UHM.ContactIndependence.Three', 'UHM.ContactIndependence.triangle',
                       'UHM.ContactIndependence.gated', 'UHM.ContactIndependence.next',
                       'UHM.ContactIndependence.rotate', 'UHM.ContactIndependence.Four',
                       'UHM.ContactIndependence.square', 'UHM.ContactIndependence.twin',
                       'UHM.DirectDemand.size', 'UHM.DirectDemand.vacant',
                       'UHM.DirectDemand.Disjoint', 'UHM.DirectDemand.Meets',
                       'UHM.DirectDemand.Fits', 'UHM.DirectDemand.distance',
                       'UHM.DirectDemand.Attain', 'UHM.DemandSaving.join',
                       'UHM.DemandSaving.both', 'UHM.DemandSaving.slack',
                       'UHM.DemandSaving.gain', 'UHM.FlowSchedule.Links',
                       'UHM.FlowSchedule.flux', 'UHM.FlowSchedule.Balances',
                       'UHM.MotionPath.Route', 'UHM.MotionPair.Within',
                       'UHM.MotionPair.Cheapest', 'UHM.MotionPair.Fills',
                       'UHM.MotionPair.Clears', 'UHM.MotionPair.Change',
                       'UHM.MotionPair.Both', 'UHM.MotionPair.reverse',
                       'UHM.MoveEffect.Ready', 'UHM.MoveEffect.Enabled',
                       'UHM.MoveEffect.Separate', 'UHM.MoveEffect.openCount',
                       'UHM.MoveEffect.effect', 'UHM.MoveEffect.delta',
                       'UHM.MoveEffect.mixed', 'UHM.MoveEffect.links',
                       'UHM.MoveEffect.Fresh', 'UHM.MoveEffect.Lost',
                       'UHM.MotionLaw.play', 'UHM.MotionLaw.Trial',
                       'UHM.MotionLaw.Link', 'UHM.MotionPolicy.can',
                       'UHM.MotionPolicy.policy', 'UHM.MotionHorizon.states',
                       'UHM.MotionHorizon.Row', 'UHM.MotionHorizon.Layer',
                       'UHM.MotionHorizon.readRow', 'UHM.MotionHorizon.table',
                       'UHM.MotionHorizon.feedback',
                       'UHM.MotionSource.charge', 'UHM.JointActivation.Rectangle',
                       'UHM.JointActivation.Linear', 'UHM.JointActivation.control',
                       'UHM.LocalActivation.Faces'))
        public.update(('UHM.ControlBit.Down', 'UHM.ControlBit.Safe',
                       'UHM.ControlBit.Outside', 'UHM.ControlBit.Local',
                       'UHM.ControlBit.Starts', 'UHM.ControlBit.Barrier',
                       'UHM.ControlBit.Switch', 'UHM.ControlOrder.attempt',
                       'UHM.ControlOrder.act', 'UHM.ControlOrder.fill',
                       'UHM.ControlOrder.Fork', 'UHM.ControlNetwork.Unequal',
                       'UHM.ControlCycle.round', 'UHM.ControlCycle.Third',
                       'UHM.ControlCycle.Missing', 'UHM.ControlStock.visible',
                       'UHM.ControlStock.load', 'UHM.ControlStock.valid',
                       'UHM.ControlStock.pair', 'UHM.ControlStock.donor',
                       'UHM.ControlStock.tick', 'UHM.RetainedCopy.Partition',
                       'UHM.RetainedCopy.Code', 'UHM.RetainedCopy.Ready',
                       'UHM.RetainedCopy.Copies', 'UHM.RetainedCopy.distance',
                       'UHM.RetainedCopy.NoGrowth', 'UHM.RetainedCopy.FirstExpansion',
                       'UHM.RetainedCopy.FallingEdge', 'UHM.RetainedCopy.FallingEdgeOn',
                       'UHM.RetainedCopy.PreservesOn', 'UHM.ControlCopy.CanCopy',
                       'UHM.ControlSource.sites', 'UHM.ControlSource.source',
                       'UHM.ControlSource.certificate', 'UHM.ControlBirth.Slot',
                       'UHM.ControlBirth.Bits', 'UHM.ControlBirth.region',
                       'UHM.ControlBirth.mask', 'UHM.ControlBirth.content',
                       'UHM.ControlBirth.meaning', 'UHM.ControlBirth.demand',
                       'UHM.ControlBirth.allowed', 'UHM.ControlBirth.transfer',
                       'UHM.ControlBirth.initial', 'UHM.ControlBirth.produce',
                       'UHM.ControlBirth.device', 'UHM.ControlBirth.Birth',
                       'UHM.ControlWitness.e', 'UHM.ControlWitness.f',
                       'UHM.ControlWitness.prepared', 'UHM.ControlWitness.probe',
                       'UHM.ControlWitness.gated', 'UHM.ControlWitness.plain',
                       'UHM.ControlWitness.orbit', 'UHM.ControlWitness.Realized',
                       'UHM.ControlNetwork.Refusal', 'UHM.ControlSurvey.Covers',
                       'UHM.ControlSurvey.avoid', 'UHM.ControlSurvey.active',
                       'UHM.OutcomeConflict.hit', 'UHM.OutcomeConflict.Boundary.emptyTable',
                       'UHM.OutcomeConflict.Boundary.Point', 'UHM.OutcomeConflict.Boundary.atLevel',
                       'UHM.OutcomeConflict.Boundary.model', 'UHM.OutcomeConflict.Boundary.plant',
                       'UHM.TraceComparison.Pair', 'UHM.TraceComparison.Record',
                       'UHM.TraceComparison.Request', 'UHM.TraceComparison.changes',
                       'UHM.TraceComparison.Joint', 'UHM.TraceComparison.Waiting',
                       'UHM.TraceComparison.records', 'UHM.TraceComparison.replace',
                       'UHM.TraceComparison.base', 'UHM.TraceComparison.Split',
                       'UHM.PhaseRequests.Samples', 'UHM.PhaseRequests.sites',
                       'UHM.PhaseRequests.Period', 'UHM.PhaseRequests.row',
                       'UHM.PhaseRequests.table', 'UHM.PhaseRequests.meets',
                       'UHM.PhaseRequests.first', 'UHM.PhaseRequests.allowed',
                       'UHM.PhaseCriterion.weight', 'UHM.PhaseOrigin.Returns',
                       'UHM.PhaseOrigin.Least', 'UHM.PhaseOrigin.read',
                       'UHM.PhaseOrigin.window', 'UHM.PhaseControl.Realizes',
                       'UHM.PhaseControl.schedule', 'UHM.PhaseControl.Distinction',
                       'UHM.ReturnControl.tail',
                       'UHM.ReturnControl.dist',
                       'UHM.ReturnControl.signal',
                       'UHM.ReturnControl.width',
                       'UHM.ReturnControl.witness',
                       'UHM.ReturnControl.consensus',
                       'UHM.ReturnControl.readCommand',
                       'UHM.ReturnControl.Solves',
                       'UHM.ReturnControl.command',
                       'UHM.MovingGoal.Escapes',
                       'UHM.MovingGoal.Stops',
                       'UHM.ReciprocalChoice.Lower',
                       'UHM.ReciprocalChoice.Probe',
                       'UHM.ReciprocalChoice.Grow',
                       'UHM.ReciprocalChoice.Path',
                       'UHM.ReciprocalChoice.Determined',
                       'UHM.ReciprocalChoice.Fires',
                       'UHM.LearningLoop.hit',
                       'UHM.LearningLoop.refused',
                       'UHM.LearningLoop.State',
                       'UHM.LearningLoop.start',
                       'UHM.LearningLoop.tick',
                       'UHM.LearningLoop.after',
                       'UHM.LearningLoop.Move',
                       'UHM.LearningLoop.Often',
                       'UHM.LearningLoop.Run',
                       'UHM.LearningLoop.Trial',
                       'UHM.LearningLoop.replies',
                       'UHM.LearningLoop.frontier',
                       'UHM.LearningLoop.Serial',
                       'UHM.LearningLoop.Stage',
                       'UHM.LearningLoop.advance',
                       'UHM.LearningLoop.machine',
                       'UHM.LearningLoop.work',
                       'UHM.LearningLoop.output',
                       'UHM.LearningLoop.program',
                       'UHM.LearningLoop.save',
                       'UHM.LearningLoop.Correct',
                       'UHM.LearningLoop.Ready',
                       'UHM.CarrierNeed.Slot',
                       'UHM.CarrierNeed.Table',
                       'UHM.CarrierNeed.Contact',
                       'UHM.CarrierNeed.UnitLaw',
                       'UHM.CarrierNeed.Step',
                       'UHM.CarrierNeed.Walk',
                       'UHM.CarrierNeed.scale',
                       'UHM.CarrierNeed.weight',
                       'UHM.CarrierNeed.sum',
                       'UHM.CarrierNeed.CycleFree',
                       'UHM.CarrierNeed.Port',
                       'UHM.CarrierNeed.link',
                       'UHM.CarrierNeed.row',
                       'UHM.CarrierNeed.NoShuttle',
                       'UHM.CarrierNeed.late',
                       'UHM.CarrierNeed.Uniform',
                       'UHM.Recontact.Pair',
                       'UHM.Recontact.ready',
                       'UHM.Recontact.spent',
                       'UHM.Recontact.tick',
                       'UHM.Recontact.orbit',
                       'UHM.Recontact.Events',
                       'UHM.Recontact.reciprocal',
                       'UHM.Recontact.rearm',
                       'UHM.Recontact.coupled',
                       'UHM.Recontact.Restores',
                       'UHM.Recontact.Fits',
                       'UHM.Recontact.visible',
                       'UHM.Recontact.wire',
                       'UHM.Recontact.clip',
                       'UHM.CarrierNeed.gap',
                       'UHM.CarrierNeed.triple',
                       'UHM.ContactCuts.Path',
                       'UHM.ContactCuts.ClosedAt',
                       'UHM.ContactCuts.Forgets',
                       'UHM.ContactCuts.paired',
                       'UHM.ContactCuts.view',
                       'UHM.NeedOrder.Countdown',
                       'UHM.NeedOrder.Coherent',
                       'UHM.NeedOrder.Episode',
                       'UHM.NeedOrder.depth',
                       'UHM.NeedOrder.recover',
                       'UHM.NeedOrder.level',
                       'UHM.NeedOrder.binary',
                       'UHM.NeedOrder.Trial',
                       'UHM.NeedOrder.sameProbe',
                       'UHM.NeedOrder.Readable',
                       'UHM.NeedOrder.stretch',
                       'UHM.NeedOrder.reset',
                       'UHM.NeedOrder.visit',
                       'UHM.NeedOrder.race',
                       'UHM.InternalValue.drive',
                       'UHM.InternalValue.wired',
                       'UHM.InternalValue.Future',
                       'UHM.InternalValue.Normal',
                       'UHM.InternalValue.Policy',
                       'UHM.InternalValue.run',
                       'UHM.InternalValue.offset',
                       'UHM.InternalValue.Row',
                       'UHM.InternalValue.Productive',
                       'UHM.InternalValue.separates',
                       'UHM.InternalValue.policy',
                       'UHM.InternalValue.Robust',
                       'UHM.InternalValue.body',
                       'UHM.InternalValue.Stored',
                       'UHM.InternalValue.Moving',
                       'UHM.InternalValue.erased',
                       'UHM.InternalValue.tri',
                       'UHM.InternalValue.Pattern',
                       'UHM.InternalValue.BlindTrial',
                       'UHM.InternalValue.stream',
                       'UHM.InternalValue.wrap',
                       'UHM.InternalValue.index',
                       'UHM.InternalValue.emit',
                       'UHM.InternalValue.More',
                       'UHM.InternalValue.external',
                       'UHM.Priority.fire',
                       'UHM.Priority.quiet',
                       'UHM.Priority.Writes',
                       'UHM.Priority.fuel',
                       'UHM.Priority.scope',
                       'UHM.Priority.beats',
                       'UHM.Priority.first',
                       'UHM.Priority.peak',
                       'UHM.Priority.levels',
                       'UHM.Priority.routes',
                       'UHM.Priority.returned',
                       'UHM.Priority.settle',
                       'UHM.Priority.probe',
                       'UHM.Priority.pick',
                       'UHM.Priority.outcome',
                       'UHM.Priority.Frame',
                       'UHM.Priority.choice',
                       'UHM.Priority.turn',
                       'UHM.Priority.prepared',
                       'UHM.Priority.seed',
                       'UHM.Priority.neutral',
                       'UHM.Priority.transpose',
                       'UHM.Priority.windowStep',
                       'UHM.Priority.windowRun',
                       'UHM.Priority.orient',
                       'UHM.Priority.residue',
                       'UHM.Priority.readback',
                       'UHM.Priority.coupledTurn',
                       'UHM.Priority.crest',
                       'UHM.Priority.locked',
                       'UHM.Priority.answer',
                       'UHM.Criterion.Book',
                       'UHM.Criterion.gate',
                       'UHM.Criterion.trial',
                       'UHM.Criterion.can',
                       'UHM.Criterion.atLeast',
                       'UHM.Criterion.favors',
                       'UHM.Criterion.mirror',
                       'UHM.Criterion.leans',
                       'UHM.Criterion.valid',
                       'UHM.Criterion.wave',
                       'UHM.Criterion.finish',
                       'UHM.Criterion.plane',
                       'UHM.Criterion.listen',
                       'UHM.Criterion.beginAt',
                       'UHM.Criterion.observe',
                       'UHM.Criterion.record',
                       'UHM.Criterion.view',
                       'UHM.Criterion.up',
                       'UHM.Criterion.residue',
                       'UHM.Criterion.step',
                       'UHM.Criterion.directed',
                       'UHM.Criterion.orbit',
                       'UHM.Criterion.endpoint',
                       'UHM.Criterion.time',
                       'UHM.Criterion.total',
                       'UHM.Criterion.ceilingAt',
                       'UHM.Criterion.limit',
                       'UHM.Criterion.same',
                       'UHM.Criterion.bit',
                       'UHM.Criterion.predictivelySame',
                       'UHM.Criterion.producer',
                       'UHM.Criterion.dry',
                       'UHM.Criterion.covers',
                       'UHM.Criterion.repaired',
                       'UHM.Principle.law',
                       'UHM.Principle.ExactOn',
                       'UHM.Principle.move',
                       'UHM.Principle.stableUnder',
                       'UHM.Principle.Stable',
                       'UHM.Principle.agreesAfter',
                       'UHM.Principle.offers',
                       'UHM.Principle.works',
                       'UHM.Principle.judge',
                       'UHM.Principle.fault',
                       'UHM.Principle.breaks',
                       'UHM.Principle.fringe',
                       'UHM.Principle.inspect',
                       'UHM.Principle.State',
                       'UHM.Principle.tick',
                       'UHM.Principle.initial',
                       'UHM.Principle.run',
                       'UHM.Principle.pending',
                       'UHM.Principle.intact',
                       'UHM.Principle.frozen',
                       'UHM.Principle.sound',
                       'UHM.Principle.viable',
                       'UHM.Aim.tally',
                       'UHM.Aim.total',
                       'UHM.Aim.First',
                       'UHM.Aim.localPort',
                       'UHM.Aim.missed',
                       'UHM.Aim.micro',
                       'UHM.Aim.start',
                       'UHM.Aim.path',
                       'UHM.Aim.elapsed',
                       'UHM.Aim.clear',
                       'UHM.Aim.sustained',
                       'UHM.Aim.live',
                       'UHM.Aim.receiver',
                       'UHM.Aim.applyWord',
                       'UHM.Aim.CanSignal',
                       'UHM.Aim.credit',
                       'UHM.Aim.stock',
                       'UHM.Aim.observe',
                       'UHM.Aim.batch',
                       'UHM.Aim.answers',
                       'UHM.Aim.delimited',
                       'UHM.Aim.serves',
                       'UHM.Aim.sensors',
                       'UHM.Aim.testTime',
                       'UHM.Aim.exposed',
                       'UHM.Aim.delay',
                       'UHM.Aim.envelope'))
        replay([*launch, 'leanexport', *audit_modules, '--', *sorted(public)], output, args.kernel.resolve())
