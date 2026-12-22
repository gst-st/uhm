import type {Bilingual} from './coherences';

export const homeCopy = {
  name: {en: 'Unitary Holonomic Monism', ru: 'Унитарный Голономный Монизм'},
  title: {en: 'From relations', ru: 'От отношений'},
  titleAccent: {en: 'to action', ru: 'к действию'},
  intro: {
    en: 'A switch flips twice. Everything looks as it did before. What would have to change for the world to remember?',
    ru: 'Выключатель щёлкнул дважды. Всё выглядит как прежде. Что должно измениться, чтобы мир запомнил это событие?',
  },
  description: {
    en: 'UHM asks how actions leave traces, how a system can use those traces to study itself, and when different observers can agree on a common geometry.',
    ru: 'УГМ исследует, как действия оставляют след, как по этим следам система изучает себя и при каких условиях разные наблюдатели восстанавливают общую геометрию.',
  },
  explore: {en: 'Follow the trace', ru: 'Исследовать след'},
  experiment: {en: 'Try an experiment', ru: 'Провести опыт'},
  kernel: {en: 'Mathematical kernel', ru: 'Математическое ядро'},
  premises: {en: 'Premises', ru: 'Предпосылки'},
  registry: {en: 'Status registry', ru: 'Реестр статусов'},
  interactive: {en: 'Explore one family of states', ru: 'Одно семейство состояний'},
  interactiveHint: {en: 'Move the slider, then change the measurement. Which differences do you see?', ru: 'Передвиньте ползунок и смените способ измерения. Какие различия стали видны?'},
  frameworkLabel: {en: '01 / Foundations', ru: '01 / Основания'},
  frameworkTitle: {en: 'What survives an act?', ru: 'Что остаётся после действия?'},
  frameworkLead: {
    en: 'Two histories can end with the same reading. To tell them apart, specify what you can do next and which replies you can record.',
    ru: 'У двух разных историй может быть один и тот же финал на шкале прибора. Чтобы различить их, нужно указать, что ещё можно сделать и какой ответ удастся записать.',
  },
  matrixLabel: {en: '02 / A particular model', ru: '02 / Конкретная модель'},
  matrixTitle: {en: 'Seeing a relation', ru: 'Как увидеть связь'},
  matrixText: {
    en: 'Here we choose seven roles. Their weights lie on the diagonal. A pair of opposite cells records one connection. Change the strength of the connections and watch what a measurement can reveal even when the weights stay equal.',
    ru: 'Для этого примера выберем семь ролей. На диагонали стоят их веса. Две зеркальные ячейки описывают одну связь. Измените силу связей и посмотрите, что можно обнаружить измерением, пока все веса остаются равными.',
  },
  matrixHelp: {en: 'Select a pair here or in the Matrix tab. Both views follow your selection.', ru: 'Выберите пару здесь или на вкладке «Матрица». Выделение общее.'},
  matrixTable: {en: 'Select a cell of the coherence matrix', ru: 'Выберите ячейку матрицы когерентности'},
  interpretation: {en: 'Reading the model', ru: 'Прочтение модели'},
  diagonal: {en: 'Diagonal weight', ru: 'Вес на диагонали'},
  coherence: {en: 'Complex coherence', ru: 'Комплексная когерентность'},
  fanoRuleLabel: {en: 'Fano triple', ru: 'Тройка Фано'},
  matrixNote: {
    en: 'The names are interpretations. The Fano plane supplies a rule for combining pairs. Neither fixes how many roles a physical system must have.',
    ru: 'Названия ролей задают интерпретацию. Плоскость Фано даёт правило для пар. Из них не следует, сколько ролей обязано быть у физической системы.',
  },
  matrixLink: {en: 'Read the matrix definition', ru: 'Как устроена матрица'},
  bridgesLabel: {en: '03 / Self-observation', ru: '03 / Самонаблюдение'},
  bridgesTitle: {en: 'What can a system learn about itself?', ru: 'Что система может узнать о себе?'},
  bridgesLead: {en: 'A record has several uses. It can guide an action, support a report, or let two observers compare their measurements.', ru: 'Одну и ту же запись можно использовать для выбора действия, рассказа о пережитом или сверки показаний разных наблюдателей.'},
  statusLabel: {en: '04 / Evidence', ru: '04 / Обоснование'},
  statusTitle: {en: 'How far does the argument go?', ru: 'Где проходит граница доказанного?'},
  statusLead: {en: 'Start with a claim. Inspect the assumptions, try a counterexample, then look for a test that could change the conclusion.', ru: 'Выберите утверждение. Проверьте его условия, попробуйте построить контрпример и найдите опыт, который мог бы изменить вывод.'},
  verificationTitle: {en: 'Check a result yourself', ru: 'Самостоятельная проверка'},
  verificationText: {
    en: 'Lean checks the proofs and their dependencies. Verum checks selected laws and finite cases. Both establish consequences of explicit premises. A claim about nature also needs observations.',
    ru: 'Lean проверяет доказательства и их зависимости. Verum проверяет отдельные законы и конечные случаи. Так можно установить следствия заданных предпосылок. Чтобы судить о природе, нужны ещё и наблюдения.',
  },
  verificationLink: {en: 'Proofs and bounds', ru: 'Доказательства и границы'},
  falsifiability: {en: 'Experiments', ru: 'Опыты'},
  corpusLabel: {en: '05 / Reading room', ru: '05 / Библиотека'},
  corpusTitle: {en: 'Where to begin', ru: 'С чего начать'},
  corpusLead: {en: 'Follow a question from its definition to the limits of the result.', ru: 'Проследите один вопрос от определения до границ применимости результата.'},
  filters: {en: 'Browse by subject', ru: 'Выбор темы'},
  all: {en: 'All', ru: 'Все'},
  foundations: {en: 'Foundations', ru: 'Основания'},
  dynamics: {en: 'Dynamics', ru: 'Динамика'},
  mind: {en: 'Consciousness', ru: 'Сознание'},
  physics: {en: 'Physics', ru: 'Физика'},
  methods: {en: 'Methods', ru: 'Методы'},
  readingStart: {en: 'Introduction', ru: 'Введение'},
  readingTitle: {en: 'What makes a whole?', ru: 'Что делает целое целым?'},
  readingText: {en: 'Meet the holon, a system that is itself part of a larger system.', ru: 'Познакомьтесь с холоном — системой, которая сама входит в состав другой системы.'},
  introduction: {en: 'Read the introduction', ru: 'Читать введение'},
  metadataTitle: {en: 'Action, memory and the observer', ru: 'Действие, память и наблюдатель'},
  metadataDescription: {
    en: 'Explore Unitary Holonomic Monism through an interactive experiment, formal proofs and open questions about memory, consciousness, feedback and geometry.',
    ru: 'Унитарный Голономный Монизм через интерактивный опыт, доказательства и открытые вопросы о памяти, сознании, управлении и геометрии.',
  },
} satisfies Record<string, Bilingual>;

export type HomeCopyKey = keyof typeof homeCopy;
export type Subject = 'foundations' | 'dynamics' | 'mind' | 'physics' | 'methods';
type Entry = {id: string; symbol: string; title: Bilingual; text: Bilingual; link: string};
type FrontierEntry = Entry & {stratum: Bilingual; highlight: Bilingual};

export const framework: Entry[] = [
  {
    id: 'act', symbol: '↦', link: '/docs/core/foundations/first-event',
    title: {en: 'Action', ru: 'Действие'},
    text: {en: 'An operation is available. What would show that it happened?', ru: 'Операция возможна. Как установить, что она состоялась?'},
  },
  {
    id: 'memory', symbol: 'τ', link: '/docs/core/foundations/retention#event',
    title: {en: 'Trace', ru: 'След'},
    text: {en: 'A witness leaves. Can someone arriving later recover the event?', ru: 'Свидетель ушёл. Сможет ли пришедший позже восстановить событие?'},
  },
  {
    id: 'self', symbol: 'D(x)', link: '/docs/core/foundations/selective-symmetry#family',
    title: {en: 'Self-application', ru: 'Самоприменение'},
    text: {en: 'What does a rule reveal when it acts on its own address?', ru: 'Что покажет правило, если направить действие на его собственный адрес?'},
  },
  {
    id: 'observation', symbol: '↺', link: '/docs/applied/coherence-cybernetics/introduction#feedback',
    title: {en: 'Feedback', ru: 'Обратная связь'},
    text: {en: 'Can a controller act safely on what is still visible?', ru: 'Хватит ли сохранившихся различий, чтобы выбрать безопасное действие?'},
  },
];

export const bridges: FrontierEntry[] = [
  {
    id: 'access', symbol: '01', link: '/docs/consciousness/foundations/phenomenal-distinction#panel',
    stratum: {en: 'Consciousness', ru: 'Сознание'},
    title: {en: 'Can a better question reveal a difference?', ru: 'Можно ли точнее поставить вопрос?'},
    text: {en: 'Compare two preparations. Let each new question depend on the previous answer. In a deterministic model any distinction found this way also has a fixed sequence of probes that reveals it.', ru: 'Сравним два приготовления. Каждый новый вопрос зависит от предыдущего ответа. В детерминированной модели для любого обнаруженного так различия найдётся и заранее заданная последовательность проб.'},
    highlight: {en: 'Try changing the order of two questions.', ru: 'Попробуйте поменять местами два вопроса.'},
  },
  {
    id: 'control', symbol: '02', link: '/docs/core/foundations/common-history#return',
    stratum: {en: 'Coherence cybernetics', ru: 'Когерентная кибернетика'},
    title: {en: 'How long do you need to watch?', ru: 'Сколько нужно наблюдать?'},
    text: {en: 'A wheel has four positions. You can see only a lamp. To stop at zero, two readings suffice if the lamp stays on for two ticks per turn. A single flash may take three readings.', ru: 'У колеса четыре положения. Видна только лампочка. Чтобы остановиться на нуле, хватит двух наблюдений, если свет горит два такта подряд за оборот. При одной вспышке может понадобиться три.'},
    highlight: {en: 'Allow one wrong bit. The limits rise to six and seven.', ru: 'Допустим одну ошибку. Понадобится шесть и семь отсчётов.'},
  },
  {
    id: 'geometry', symbol: '03', link: '/docs/geometry/common-limit',
    stratum: {en: 'Geometry', ru: 'Геометрия'},
    title: {en: 'Do two probes see the same space?', ru: 'Видят ли два зонда одно пространство?'},
    text: {en: 'Clocks can run at different rates. Compare ratios of travel times and check whether a single change of units reconciles all the paths.', ru: 'Часы могут идти с разной скоростью. Сравните отношения времён прохождения и проверьте, согласует ли одна смена единиц все пути.'},
    highlight: {en: 'Agreement on one path leaves the others open.', ru: 'Совпадения на одном пути недостаточно.'},
  },
  {
    id: 'choice', symbol: '04', link: '/docs/core/foundations/selective-symmetry#selection',
    stratum: {en: 'Autogeny', ru: 'Аутогения'},
    title: {en: 'Can a symmetric source choose a side?', ru: 'Может ли симметричный источник выбрать сторону?'},
    text: {en: 'A mirror leaves a blank input unchanged and exchanges the two possible outputs. Every deterministic answer must then break the symmetry.', ru: 'Отражение оставляет пустую метку на месте и меняет местами два возможных ответа. Тогда любой детерминированный ответ нарушает симметрию.'},
    highlight: {en: 'Try changing the resource while keeping the input fixed.', ru: 'Смените ресурс, сохранив вход прежним.'},
  },
];

export const statusGroups = [
  {
    id: 'mathematics', badge: '[T]', title: {en: 'Proved', ru: 'Доказано'},
    items: [
      {text: {en: 'Every pair of requests can succeed while some triples fail on the same cycle.', ru: 'На одном цикле выполнимы все пары запросов, но лишь часть троек.'}, link: '/docs/core/foundations/common-history#experiment'},
      {text: {en: 'One bit can test transport with two allowed replies and an injective step.', ru: 'Для двух допустимых ответов и инъективного шага перенос проверяется по одному биту.'}, link: '/docs/core/foundations/selective-symmetry#test'},
    ],
  },
  {
    id: 'falsified', badge: '×', title: {en: 'Refuted by example', ru: 'Есть контрпример'},
    items: [
      {text: {en: 'Passing the numerical L2 tests guarantees memory of the input.', ru: 'Выполнение численных условий L2 гарантирует память о входе.'}, link: '/docs/consciousness/hierarchy/interiority-hierarchy#constant-encoder'},
      {text: {en: 'Keeping an organization intact guarantees a record of each act.', ru: 'При сохранении организации остаётся след каждого действия.'}, link: '/docs/core/foundations/retention#organization'},
    ],
  },
  {
    id: 'bridges', badge: '+', title: {en: 'Added premises', ru: 'Допущения'},
    items: [
      {text: {en: 'The choice of a seven-dimensional state space.', ru: 'Выбор семимерного пространства состояний.'}, link: '/docs/reference/premises'},
      {text: {en: 'The interpretation of internal states as experience.', ru: 'Интерпретация внутренних состояний как переживаний.'}, link: '/docs/consciousness/foundations/two-aspect-monism'},
    ],
  },
  {
    id: 'open', badge: '?', title: {en: 'Open', ru: 'Открытые вопросы'},
    items: [
      {text: {en: 'How does a source acquire a command that can change it?', ru: 'Как источник приобретает команду, способную его изменить?'}, link: '/docs/core/foundations/common-history#outcome'},
      {text: {en: 'Which physical sources keep producing new distinctions?', ru: 'Какие физические источники продолжают создавать новые различия?'}, link: '/docs/reference/falsifiability#inquiry-selection'},
    ],
  },
];

export const corpus: (Entry & {subject: Subject})[] = [
  {id: 'act', symbol: '↦', subject: 'foundations', title: {en: 'The first event', ru: 'Первое событие'},
    text: {en: 'The difference between an available action and an actual change.', ru: 'Разница между возможностью действия и совершившейся переменой.'}, link: '/docs/core/foundations/first-event'},
  {id: 'transfer', symbol: 'D', subject: 'foundations', title: {en: 'Symmetry and choice', ru: 'Симметрия и выбор'},
    text: {en: 'Which actions preserve the rule itself?', ru: 'Какие действия сохраняют сам закон?'}, link: '/docs/core/foundations/selective-symmetry'},
  {id: 'kernel', symbol: 'Γ', subject: 'foundations', title: {en: 'Mathematical kernel', ru: 'Математическое ядро'},
    text: {en: 'States, processes and their explicit assumptions.', ru: 'Состояния, процессы и явные допущения.'}, link: '/docs/reference/mathematical-kernel'},
  {id: 'memory', symbol: 'τ', subject: 'dynamics', title: {en: 'Memory', ru: 'Память'},
    text: {en: 'When can a trace outlive its cause?', ru: 'Когда след переживает свою причину?'}, link: '/docs/core/foundations/retention'},
  {id: 'choice', symbol: '↔', subject: 'dynamics', title: {en: 'Changing goals', ru: 'Смена цели'},
    text: {en: 'Swap two records. Which system continues?', ru: 'Обменяем две записи. Кто продолжит действовать?'}, link: '/docs/core/foundations/continuation-goal#experiment'},
  {id: 'evolution', symbol: '∂', subject: 'dynamics', title: {en: 'Evolution', ru: 'Эволюция'},
    text: {en: 'How a particular law changes the state.', ru: 'Как конкретный закон меняет состояние.'}, link: '/docs/core/dynamics/evolution'},
  {id: 'consciousness', symbol: 'E', subject: 'mind', title: {en: 'Experience and access', ru: 'Опыт и доступ'},
    text: {en: 'What can we learn from a report?', ru: 'Что можно узнать из отчёта о пережитом?'}, link: '/docs/consciousness/overview'},
  {id: 'practice', symbol: '≈', subject: 'mind', title: {en: 'Attention and memory', ru: 'Внимание и память'},
    text: {en: 'Comparing explanations of the same practice.', ru: 'Сравнение объяснений одной и той же практики.'}, link: '/docs/consciousness/empirical/practice-models'},
  {id: 'physics', symbol: 'Δ', subject: 'physics', title: {en: 'Physical predictions', ru: 'Физические предсказания'},
    text: {en: 'From measured responses to testable limits.', ru: 'От измеренных откликов к проверяемым границам.'}, link: '/docs/physics/overview'},
  {id: 'frontier', symbol: '∿', subject: 'physics', title: {en: 'Open problems', ru: 'Открытые проблемы'},
    text: {en: 'Where physical hypotheses need further tests.', ru: 'Где физическим гипотезам нужны новые проверки.'}, link: '/docs/reference/frontier-ledger'},
  {id: 'measurement', symbol: 'y', subject: 'methods', title: {en: 'Reconstruction', ru: 'Реконструкция'},
    text: {en: 'What can be recovered from measurements?', ru: 'Что можно восстановить по измерениям?'}, link: '/docs/applied/coherence-cybernetics/reconstruction-identifiability'},
  {id: 'stress', symbol: 'Φ', subject: 'methods', title: {en: 'Limits of measurement', ru: 'Пределы измерения'},
    text: {en: 'Seven identical readings, two different decisions.', ru: 'Семь одинаковых показаний, два разных решения.'}, link: '/docs/core/dynamics/viability#panel'},
  {id: 'control', symbol: '↺', subject: 'methods', title: {en: 'Coherence cybernetics', ru: 'Когерентная кибернетика'},
    text: {en: 'Safe decisions from incomplete observations.', ru: 'Безопасный выбор при неполных наблюдениях.'}, link: '/docs/applied/coherence-cybernetics/introduction'},
  {id: 'verification', symbol: '⊢', subject: 'methods', title: {en: 'Proofs and tests', ru: 'Доказательства и проверки'},
    text: {en: 'Results and the precise scope of each proof.', ru: 'Результаты и область действия каждого доказательства.'}, link: '/docs/reference/network-results'},
];
