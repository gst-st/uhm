import type {SidebarsConfig} from '@docusaurus/plugin-content-docs';

const sidebars: SidebarsConfig = {
  theory: [
    'intro',
    'networks/three-node-transport',
    'networks/cycle-observations',
    'networks/reference-comparison',
    'geometry/response-metric',
    'geometry/network-scales',
    'geometry/common-limit',
    {
      type: 'category',
      label: 'Foundations',
      collapsed: false,
      items: [
        'core/foundations/operational-processes',
        'core/foundations/from-action-to-physics',
        'core/foundations/composition-and-geometry',
        'core/foundations/dimension-and-causality',
        'core/foundations/selection-and-observers',
        'core/foundations/context-and-order',
        'core/foundations/order-and-memory',
        'core/foundations/feedback-and-identification',
        'core/foundations/continued-inquiry',
        'core/foundations/autonomous-inquiry',
        'core/foundations/formation-of-links',
        'core/foundations/origin-of-choice',
        'core/foundations/common-start',
        'core/foundations/bell-limit',
        'core/foundations/routing-and-replay',
        'core/foundations/source-and-sampling',
        'core/foundations/registration-and-growth',
        'core/foundations/selection-and-inquiry',
        'core/foundations/sign-and-reciprocity',
        'core/foundations/interaction-and-orientation',
        'core/foundations/two-interventions',
        'core/foundations/stable-distinctions',
        'core/foundations/action-origin',
        'core/foundations/generation-of-seven',
        'core/foundations/independent-distinctions',
        'core/foundations/admission-of-actions',
        'core/foundations/internal-selection',
        'core/foundations/private-observation',
        'core/foundations/access-and-risk',
        'core/foundations/why-seven',
        'core/foundations/dynamics-of-distinctions',
        'core/foundations/mathematical-foundations',
        'core/foundations/hypermathematics',
        'core/foundations/axiom-omega',
        'core/foundations/axiom-septicity',
        'core/foundations/consequences',
        'core/foundations/spacetime',
        'core/foundations/universe-as-holonom',
      ],
    },
    {
      type: 'category',
      label: 'Structure of Reality',
      items: [
        'core/structure/holon',
        {
          type: 'category',
          label: 'Seven Dimensions',
          items: [
            'core/structure/dimensions',
            'core/structure/dimension-a',
            'core/structure/dimension-s',
            'core/structure/dimension-d',
            'core/structure/dimension-l',
            'core/structure/dimension-e',
            'core/structure/dimension-o',
            'core/structure/dimension-u',
          ],
        },
      ],
    },
    {
      type: 'category',
      label: 'Dynamics',
      items: [
        'core/dynamics/coherence-matrix',
        'core/dynamics/evolution',
        'core/dynamics/viability',
        'core/dynamics/gap-operator',
        'core/dynamics/gap-dynamics',
        'core/dynamics/gap-thermodynamics',
        'core/dynamics/gap-phase-diagram',
        'core/dynamics/composite-systems',
      ],
    },
    {
      type: 'category',
      label: 'Operators',
      items: [
        'core/operators/phi-operator',
        'core/operators/lindblad-operators',
        'core/operators/emergent-time',
      ],
    },
    {
      type: 'category',
      label: 'Categorical Formalism',
      items: [
        'core/categories/functor-f',
        'core/categories/category-exp',
        'core/categories/category-hol',
      ],
    },
  ],

  consciousness: [
    'consciousness/overview',
    {
      type: 'category',
      label: 'Mathematical Foundations',
      collapsed: false,
      items: [
        'consciousness/foundations/two-aspect-monism',
        'consciousness/foundations/phenomenal-distinction',
        'consciousness/foundations/interiority-theory',
        'consciousness/foundations/self-observation',
      ],
    },
    {
      type: 'category',
      label: 'Hierarchy L0→L4',
      items: [
        'consciousness/hierarchy/interiority-hierarchy',
        'consciousness/hierarchy/depth-tower',
        'consciousness/hierarchy/gap-characterization',
        'consciousness/hierarchy/swallowtail-transitions',
      ],
    },
    {
      type: 'category',
      label: 'Structure of Experience',
      items: [
        'consciousness/phenomenology/qualia-structure',
        'consciousness/phenomenology/emotional-taxonomy',
        'consciousness/phenomenology/temporal-consciousness',
        'consciousness/phenomenology/intentionality',
      ],
    },
    {
      type: 'category',
      label: 'States of Consciousness',
      items: [
        'consciousness/states/altered-states',
        'consciousness/states/unconscious',
        'consciousness/states/attention-memory',
        'consciousness/states/pathological',
      ],
    },
    {
      type: 'category',
      label: 'Theory Comparison',
      items: [
        'consciousness/comparative/consciousness-theories',
        'consciousness/comparative/panpsychism-analysis',
        'consciousness/comparative/cognitive-hierarchy',
        'consciousness/comparative/cognitome-anokhin',
        'consciousness/comparative/general-systems-theory',
        'consciousness/comparative/soul-decomposition',
      ],
    },
    {
      type: 'category',
      label: 'Subjects of Consciousness',
      items: [
        'consciousness/subjects/pre-linguistic',
        'consciousness/subjects/animal-consciousness',
        'consciousness/subjects/ai-consciousness',
        'consciousness/subjects/collective-consciousness',
      ],
    },
    {
      type: 'category',
      label: 'Empirical Programme',
      items: [
        'consciousness/empirical/overview',
        'consciousness/empirical/practice-and-report',
        'consciousness/empirical/breath-observers',
        'consciousness/empirical/practice-models',
        'consciousness/empirical/calibration',
        'consciousness/empirical/structure',
        'consciousness/empirical/engineering',
      ],
    },
    {
      type: 'category',
      label: 'Ethics & Meaning',
      items: [
        'consciousness/ethics-meaning/value-consciousness',
        'consciousness/ethics-meaning/meaning',
        'consciousness/ethics-meaning/freedom',
        'consciousness/ethics-meaning/death-continuity',
        'consciousness/ethics-meaning/spiritual-synthesis',
      ],
    },
  ],

  proofs: [
    {
      type: 'category',
      label: 'Minimality',
      collapsed: false,
      items: [
        'proofs/minimality/theorem-minimality-7',
        'proofs/minimality/theorem-octonionic-derivation',
      ],
    },
    {
      type: 'category',
      label: 'Dynamics',
      items: [
        'proofs/dynamics/theorem-purity-critical',
        'proofs/dynamics/emergent-time',
        'proofs/dynamics/fep-derivation',
      ],
    },
    {
      type: 'category',
      label: 'Categorical Proofs',
      items: [
        'proofs/categorical/categorical-formalism',
        'proofs/categorical/formalization-phi',
        'proofs/categorical/uniqueness-theorem',
        'proofs/categorical/cohesive-closure',
        'proofs/categorical/fundamental-closures',
      ],
    },
    {
      type: 'category',
      label: 'Consciousness',
      items: [
        'proofs/consciousness/interiority-hierarchy',
        'proofs/consciousness/conscious-window',
        'proofs/consciousness/operationalization',
        'proofs/consciousness/operational-closure',
        'proofs/consciousness/substrate-closure',
      ],
    },
    {
      type: 'category',
      label: 'Physics',
      items: [
        'proofs/physics/physics-correspondence',
        'proofs/physics/emergent-manifold',
        'proofs/physics/bimodule-construction',
        'proofs/physics/toe-embeddings',
      ],
    },
    {
      type: 'category',
      label: 'Gap',
      items: [
        'proofs/gap/fano-channel',
        'proofs/gap/lambda-budget',
      ],
    },
  ],

  physics: [
    'physics/overview',
    {
      type: 'category',
      label: 'Quantum Mechanics',
      items: [
        'physics/quantum-mechanics/qm-reduction',
        'physics/quantum-mechanics/measurement',
        'physics/quantum-mechanics/many-worlds',
      ],
    },
    {
      type: 'category',
      label: 'Gauge Symmetries',
      items: [
        'physics/gauge-symmetry/g2-structure',
        'physics/gauge-symmetry/standard-model',
        'physics/gauge-symmetry/fano-selection-rules',
        'physics/gauge-symmetry/confinement',
        'physics/gauge-symmetry/noether-charges',
        'physics/gauge-symmetry/rg-flow',
      ],
    },
    {
      type: 'category',
      label: 'Particle Physics',
      items: [
        'physics/particle-physics/fermion-generations',
        'physics/particle-physics/ckm-matrix',
        'physics/particle-physics/yukawa-hierarchy',
        'physics/particle-physics/higgs-sector',
        'physics/particle-physics/neutrino-masses',
        'physics/particle-physics/susy',
        'physics/particle-physics/proton-decay',
      ],
    },
    {
      type: 'category',
      label: 'Gravity',
      items: [
        'physics/gravity/emergent-geometry',
        'physics/gravity/einstein-equations',
        'physics/gravity/cosmological-constant',
        'physics/gravity/quantum-gravity',
      ],
    },
    {
      type: 'category',
      label: 'Cosmology',
      items: [
        'physics/cosmology-phys/origin',
        'physics/cosmology-phys/dark-matter',
        'physics/cosmology-phys/berry-phase',
      ],
    },
    {
      type: 'category',
      label: 'Dual Aspect',
      items: [
        'physics/dual-aspect/gap-semantics',
        'physics/dual-aspect/zeta-regularization',
      ],
    },
  ],

  cybernetics: [
    'applied/coherence-cybernetics/introduction',
    {
      type: 'category',
      label: 'Formal Foundations',
      collapsed: false,
      items: [
        'applied/coherence-cybernetics/axiomatics',
        'applied/coherence-cybernetics/definitions',
        'applied/coherence-cybernetics/theorems',
        'applied/coherence-cybernetics/model-theory',
      ],
    },
    {
      type: 'category',
      label: 'Gap Operator Algebra',
      items: [
        'applied/coherence-cybernetics/gap-algebra',
        'applied/coherence-cybernetics/bifurcation',
        'applied/coherence-cybernetics/non-markovian',
        'applied/coherence-cybernetics/model-systems',
      ],
    },
    {
      type: 'category',
      label: 'Variational Structure',
      items: [
        'applied/coherence-cybernetics/lagrangian',
        'applied/coherence-cybernetics/variational',
        'applied/coherence-cybernetics/effective-temperature',
      ],
    },
    {
      type: 'category',
      label: 'Topological Protection',
      items: [
        'applied/coherence-cybernetics/topological-protection',
        'applied/coherence-cybernetics/phase-diagram-cc',
        'applied/coherence-cybernetics/goldstone-modes',
        'applied/coherence-cybernetics/g2-noether-cc',
      ],
    },
    {
      type: 'category',
      label: 'Context & Comparison',
      items: [
        'applied/coherence-cybernetics/cybernetics-history',
        {
          type: 'link',
          label: '→ Consciousness Theories',
          href: '/docs/consciousness/comparative/consciousness-theories',
        },
        {
          type: 'link',
          label: '→ Panpsychism',
          href: '/docs/consciousness/comparative/panpsychism-analysis',
        },
      ],
    },
    {
      type: 'category',
      label: 'Sensorimotor Theory & Stability',
      items: [
        'applied/coherence-cybernetics/sensorimotor',
        'applied/coherence-cybernetics/stability',
        'applied/coherence-cybernetics/diagnostics',
        'applied/coherence-cybernetics/learning-bounds',
      ],
    },
    {
      type: 'category',
      label: 'Predictions & Programs',
      items: [
        'applied/coherence-cybernetics/predictions',
        'applied/coherence-cybernetics/philosophy',
        'applied/coherence-cybernetics/comparison',
        {
          type: 'link',
          label: '→ Cognitive Hierarchy',
          href: '/docs/consciousness/comparative/cognitive-hierarchy',
        },
        'applied/coherence-cybernetics/research-programs',
      ],
    },
    {
      type: 'category',
      label: 'Applications & Implementation',
      items: [
        'applied/coherence-cybernetics/applications',
        'applied/coherence-cybernetics/interdisciplinary',
        'applied/coherence-cybernetics/measurement',
        'applied/coherence-cybernetics/exercises',
        'applied/coherence-cybernetics/implementation',
      ],
    },
  ],

  research: [
    'applied/research/measurement-protocol',
    'applied/research/engineering-insights',
    'applied/research/poincare-perelman',
    'applied/research/vanchurin-bridge',
    'applied/research/gap-diagnostics',
    'applied/research/syndrome-calculus',
    'applied/research/fano-fingerprint',
    'applied/research/experimental-protocol',
    'applied/research/prime-radiant',
    'applied/research/holarch',
    'applied/research/domain-transfer',
  ],

  reference: [
    'reference/glossary',
    'reference/notation',
    'reference/falsifiability',
    'reference/specification',
    'reference/computational',
    'reference/status-registry',
    'reference/network-results',
    'reference/premises',
    'reference/articulation-hygiene',
    'reference/epistemic-vertical',
  ],
};

export default sidebars;
