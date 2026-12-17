import {useState} from 'react';
import Link from '@docusaurus/Link';
import clsx from 'clsx';
import RichText from '@site/src/components/RichText';
import {tr} from '@site/src/data/coherences';
import type {Bilingual} from '@site/src/data/coherences';
import styles from './styles.module.css';

export type StratumId = 'A' | 'B' | 'C';

type StratumSpec = {
  id: StratumId;
  code: Bilingual;
  shortTitle: Bilingual;
  formula: string;
  tag: Bilingual;
  premises: Bilingual;
  verified: Bilingual;
  boundary: Bilingual;
  link: string;
  linkLabel: Bilingual;
};

const STRATA: readonly StratumSpec[] = [
  {
    id: 'A',
    code: {en: 'Stratum A', ru: 'Страта A'},
    shortTitle: {en: 'Seven-level states', ru: 'Состояния семиуровневой системы'},
    formula: '𝒟(ℂ⁷) · P = Tr(ρ²)',
    tag: {en: 'Mathematical model', ru: 'Математическая модель'},
    premises: {
      en: 'A 7 × 7 density matrix ρ represents a state. Its purity is P = Tr(ρ²).',
      ru: 'Состояние задаёт матрица плотности ρ размером 7 × 7. Её чистота равна P = Tr(ρ²).',
    },
    verified: {
      en: 'Sum the squared magnitudes of the entries off the diagonal, then divide by the corresponding sum on the diagonal. The resulting ratio Φ satisfies Φ ≤ 7P − 1.',
      ru: 'Сумму квадратов модулей элементов вне диагонали делят на такую же сумму для элементов на диагонали. Для полученного отношения Φ верно неравенство Φ ≤ 7P − 1.',
    },
    boundary: {
      en: 'Using Φ to draw conclusions about conscious experience would require independent evidence.',
      ru: 'Чтобы судить о сознательном опыте по значению Φ, нужны независимые данные.',
    },
    link: '/docs/reference/mathematical-kernel#thresholds',
    linkLabel: {en: 'Purity and the bound on Φ', ru: 'Чистота и граница для Φ'},
  },
  {
    id: 'B',
    code: {en: 'Stratum B', ru: 'Страта B'},
    shortTitle: {en: 'Pati–Salam model', ru: 'Модель Пати–Салама'},
    formula: 'ℂ³² · SU(4) × SU(2) × SU(2)',
    tag: {en: 'Particle physics hypothesis', ru: 'Гипотеза физики частиц'},
    premises: {
      en: 'To model matter, the authors choose Pati–Salam symmetries and represent them on a 32-dimensional complex space.',
      ru: 'Для описания материи авторы выбирают симметрии Пати–Салама и задают их действие на 32-мерном комплексном пространстве.',
    },
    verified: {
      en: 'One antisymmetric component of the Dirac matrix stays zero under all gauge transformations. Theorem F-42 gives an internal perturbation that makes it nonzero.',
      ru: 'Одна из антисимметричных компонент матрицы Дирака остаётся нулевой при всех калибровочных преобразованиях. В теореме F-42 построено внутреннее возмущение, при котором эта компонента отлична от нуля.',
    },
    boundary: {
      en: 'Whether the corresponding particle exists in nature is an experimental question.',
      ru: 'Существует ли соответствующая частица в природе, можно выяснить только экспериментально.',
    },
    link: '/docs/physics/gauge-symmetry/rg-flow#ccvs-pati-salam-rge',
    linkLabel: {en: 'Theorem F-42 and particle masses', ru: 'Теорема F-42 и массы частиц'},
  },
  {
    id: 'C',
    code: {en: 'Stratum C', ru: 'Страта C'},
    shortTitle: {en: 'Regge gravity', ru: 'Гравитация Редже'},
    formula: 'S⁴ · ∂β₅ · 40 × 40',
    tag: {en: 'Discrete model of gravity', ru: 'Дискретная модель гравитации'},
    premises: {
      en: 'In this example, 32 flat pieces called simplices form a four-dimensional sphere. The lengths of 40 edges determine the Regge action S_{R}.',
      ru: 'В этом примере четырёхмерную сферу собирают из 32 плоских симплексов. Длины 40 рёбер определяют действие Редже S_{R}.',
    },
    verified: {
      en: 'For the regular mesh and one deformation, the matrix of second derivatives of −S_{R} has 10 negative and 30 positive eigenvalues.',
      ru: 'Для регулярной сетки и одной её деформации у матрицы вторых производных −S_{R} есть 10 отрицательных и 30 положительных собственных значений.',
    },
    boundary: {
      en: 'It remains open whether refining the mesh leads to a continuum theory of gravity.',
      ru: 'Остаётся открытым вопрос, даёт ли измельчение сетки непрерывную теорию гравитации.',
    },
    link: '/docs/physics/gravity/quantum-gravity#microscopic-area-law',
    linkLabel: {en: 'Regge calculations on a finite mesh', ru: 'Расчёты Редже на конечной сетке'},
  },
];

const LABELS = {
  en: {
    eyebrow: 'Three strata of UHM',
    title: 'What follows from each set of assumptions?',
    selectLabel: 'Choose a stratum',
    premises: 'Assumptions',
    verified: 'Result within the model',
    boundary: 'Open question',
    gateAB: 'Matter symmetries',
    gateBC: 'Choice of geometry',
    sheafFootnote: 'The Bures distance compares states in stratum A. Knowing which sets of states are open does not determine the distances between states or how to mix them.',
    sheafLink: 'Bures distance and topology',
  },
  ru: {
    eyebrow: 'Три страты УГМ',
    title: 'Какие выводы следуют из допущений каждой страты?',
    selectLabel: 'Выберите страту',
    premises: 'Допущения',
    verified: 'Результат в рамках модели',
    boundary: 'Открытый вопрос',
    gateAB: 'Симметрии материи',
    gateBC: 'Выбор геометрии',
    sheafFootnote: 'В страте A состояния можно сравнивать с помощью расстояния Буреса. Зная только открытые множества, нельзя восстановить ни расстояния между состояниями, ни правило их смешивания.',
    sheafLink: 'Расстояние Буреса и топология',
  },
};

export default function StrataExplorer({locale}: {locale: string}) {
  const [active, setActive] = useState<StratumId>('A');
  const lang = locale === 'ru' ? 'ru' : 'en';
  const copy = LABELS[lang];
  const current = STRATA.find((s) => s.id === active) ?? STRATA[0];

  return (
    <div className={styles.wrapper} data-testid="strata-explorer">
      <div className={styles.header}>
        <div>
          <p className={styles.eyebrow}>{copy.eyebrow}</p>
          <h3 className={styles.title}>{copy.title}</h3>
        </div>
        <div className={styles.tabs} role="group" aria-label={copy.selectLabel}>
          {STRATA.map((s) => (
            <button
              key={s.id}
              type="button"
              aria-pressed={active === s.id}
              className={clsx(styles.tab, active === s.id && styles.tabActive)}
              onClick={() => setActive(s.id)}
              data-testid={`stratum-tab-${s.id}`}
            >
              <span>{tr(s.code, lang)}</span>
            </button>
          ))}
        </div>
      </div>

      <div className={styles.grid}>
        <svg viewBox="0 0 360 258" className={styles.diagram} role="img" aria-label={copy.title}>
          <g
            className={clsx(styles.layer, active === 'C' && styles.layerActive)}
            data-stratum="C"
            onClick={() => setActive('C')}
          >
            <rect x="16" y="14" width="328" height="58" rx="10" className={styles.layerBoxC} />
            <text x="32" y="36" className={styles.layerCode}>C</text>
            <text x="58" y="35" className={styles.layerName}>{tr(STRATA[2].shortTitle, lang)}</text>
            <text x="58" y="54" className={styles.layerFormula}>{STRATA[2].formula}</text>
          </g>

          <g className={styles.gate}>
            <line x1="180" y1="76" x2="180" y2="96" className={styles.gateLine} />
            <rect x="92" y="77" width="176" height="18" rx="9" className={styles.gatePill} />
            <text x="180" y="89" textAnchor="middle" className={styles.gateText}>{copy.gateBC}</text>
          </g>

          <g
            className={clsx(styles.layer, active === 'B' && styles.layerActive)}
            data-stratum="B"
            onClick={() => setActive('B')}
          >
            <rect x="16" y="100" width="328" height="58" rx="10" className={styles.layerBoxB} />
            <text x="32" y="122" className={styles.layerCode}>B</text>
            <text x="58" y="121" className={styles.layerName}>{tr(STRATA[1].shortTitle, lang)}</text>
            <text x="58" y="140" className={styles.layerFormula}>{STRATA[1].formula}</text>
          </g>

          <g className={styles.gate}>
            <line x1="180" y1="162" x2="180" y2="182" className={styles.gateLine} />
            <rect x="92" y="163" width="176" height="18" rx="9" className={styles.gatePill} />
            <text x="180" y="175" textAnchor="middle" className={styles.gateText}>{copy.gateAB}</text>
          </g>

          <g
            className={clsx(styles.layer, active === 'A' && styles.layerActive)}
            data-stratum="A"
            onClick={() => setActive('A')}
          >
            <rect x="16" y="186" width="328" height="58" rx="10" className={styles.layerBoxA} />
            <text x="32" y="208" className={styles.layerCode}>A</text>
            <text x="58" y="207" className={styles.layerName}>{tr(STRATA[0].shortTitle, lang)}</text>
            <text x="58" y="226" className={styles.layerFormula}>{STRATA[0].formula}</text>
          </g>
        </svg>

        <div className={styles.detail} data-testid="stratum-detail" aria-live="polite">
          <div className={styles.detailHead}>
            <span className={styles.detailBadge} data-stratum={current.id}>{tr(current.code, lang)}</span>
            <span className={styles.detailTag}>{tr(current.tag, lang)}</span>
          </div>
          <h4>{tr(current.shortTitle, lang)}</h4>
          <dl className={styles.detailList}>
            <div>
              <dt>{copy.premises}</dt>
              <dd><RichText text={tr(current.premises, lang)} /></dd>
            </div>
            <div>
              <dt>{copy.verified}</dt>
              <dd><RichText text={tr(current.verified, lang)} /></dd>
            </div>
            <div className={styles.boundaryRow}>
              <dt>{copy.boundary}</dt>
              <dd><RichText text={tr(current.boundary, lang)} /></dd>
            </div>
          </dl>
          <Link className={styles.detailLink} to={current.link}>
            {tr(current.linkLabel, lang)} →
          </Link>
        </div>
      </div>

      <div className={styles.footnote}>
        <p><RichText text={copy.sheafFootnote} /></p>
        <Link to="/docs/reference/mathematical-kernel#bures-site">{copy.sheafLink} →</Link>
      </div>
    </div>
  );
}
