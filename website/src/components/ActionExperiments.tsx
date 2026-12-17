import {useState} from 'react';
import Link from '@docusaurus/Link';
import Heading from '@theme/Heading';
import styles from './ActionExperiments.module.css';

type Props = {locale: string};

// Each column shows a state available to a later reader. Only the curved
// connectors depict the history. The optional latch records any transition.
export function TraceExperiment({locale}: Props) {
  const ru = locale === 'ru';
  const [record, setRecord] = useState(false);
  const [step, setStep] = useState(2);
  const on = step % 2 !== 0;
  const trace = record && step > 0;
  const phases = ru ? ['Начало', 'Щелчок', 'Возврат'] : ['Start', 'Flip', 'Return'];
  const explanation = step === 0
    ? (ru ? 'Свет выключен. Начнём с чистой записи.' : 'The light is off. The record starts empty.')
    : on
      ? (ru ? 'Свет включён. Одного взгляда достаточно, чтобы заметить перемену.' : 'The light is on. A glance is enough to detect the change.')
      : trace
        ? (ru ? 'Свет снова погас. Метка помнит, что переключение было, но не скажет, сколько раз.' : 'The light is off again. The mark reveals that a flip occurred, but cannot tell you how many.')
        : (ru ? 'Свет снова погас. По одному выключателю уже нельзя узнать, был ли кто-то в комнате.' : 'The light is off again. The switch alone cannot tell you whether anyone used it.');
  return <section className={styles.trace} aria-labelledby="experiment" data-testid="trace">
    <Heading as="h2" id="experiment">{ru ? 'Что увидит опоздавший?' : 'What can a late arrival see?'}</Heading>
    <div className={styles.options} role="group" aria-label={ru ? 'Повторить опыт' : 'Replay experiment'}>
      {[false, true].map(enabled => <button key={String(enabled)} type="button" data-testid={enabled ? 'with-mark' : 'without-mark'}
        aria-pressed={enabled === record} onClick={() => setRecord(enabled)}>
        {enabled ? (ru ? 'С памятью' : 'With memory') : (ru ? 'Без памяти' : 'Without memory')}
      </button>)}
    </div>
    <svg className={styles.figure} viewBox="0 0 504 210" aria-hidden="true">
      <defs>
        <radialGradient id="lamp"><stop stopColor="#fff6c5"/><stop offset=".35" stopColor="#ffbd54"/><stop offset="1" stopColor="#de7042" stopOpacity="0"/></radialGradient>
      </defs>
      {[0, 1].map(i => <g key={i} transform={`translate(${84 + i * 168} 105) scale(1 ${i ? -1 : 1})`} opacity={step > i ? 1 : .22}>
        {Array.from({length: 13}, (_, j) =>
          <path key={j} d={`M0 0 C66 ${-108 + j * 6} 102 ${-108 + j * 6} 168 0`} fill="none" stroke="currentColor" strokeWidth=".9" opacity={.2 + .04 * j}/>)}
      </g>)}
      {phases.map((label, i) => <g key={label} transform={`translate(${84 + i * 168} 105)`} opacity={i <= step ? 1 : .22}>
        <circle r="53" className={styles.disc} strokeWidth={i === step ? 2 : .75}/>
        {Array.from({length: 48}, (_, j) => <path key={j} transform={`rotate(${j * 7.5})`} d={j%4 ? 'M0 -49V-46' : 'M0 -49V-42'} stroke="currentColor" opacity=".65"/>)}
        {i === 1 ? <circle r="42" fill="url(#lamp)"/> : <circle r="17" fill="none" stroke="currentColor" strokeWidth="2"/>}
        {record && <circle cy="33" r="5.5" fill={i > 0 ? 'var(--home-teal)' : 'none'} stroke="var(--home-teal)" strokeWidth="2"/>}
      </g>)}
    </svg>
    <div className={styles.stages} role="group" aria-label={ru ? 'Остановиться на этапе' : 'Inspect step'}>
      {phases.map((phase, i) => <button key={phase} type="button" aria-pressed={step === i} onClick={() => setStep(i)}>{phase}</button>)}
    </div>
    <output aria-live="polite" aria-atomic="true" data-testid="trace-result" data-on={on} data-mark={trace}>
      <strong>{on ? (ru ? 'Свет включён' : 'Light on') : (ru ? 'Свет выключен' : 'Light off')}
        {record && (trace ? (ru ? ' · есть метка' : ' · marked') : (ru ? ' · метки нет' : ' · unmarked'))}</strong>
      {explanation}
    </output>
  </section>;
}

type Rule = 'shift' | 'bend' | 'hidden';
const rules: Record<Rule, (address: number) => number> = {
  shift: i => i + 1,
  bend: i => i + Math.max(0, i),
  hidden: i => i + Math.max(1, i),
};

export function TransportExperiment({locale}: Props) {
  const ru = locale === 'ru';
  const [rule, setRule] = useState<Rule>('hidden');
  const [pair, setPair] = useState(false);
  const [i, j] = pair ? [1, 2] : [0, 0];
  const threshold = rules[rule];
  const apply = (x: number, y: number) => y < threshold(x) ? y + 1 : y;
  const before = apply(i, j);
  const after = apply(i + 1, j + 1);
  const equal = before + 1 === after;
  const labels = ru
    ? {shift: 'Ровный шаг', bend: 'Излом у нуля', hidden: 'Скрытый излом'}
    : {shift: 'Uniform step', bend: 'Bend at zero', hidden: 'Hidden bend'};
  return <section className={styles.test} aria-labelledby="transport">
    <div>
      <Heading as="h3" id="transport">{ru ? 'Что упускает самопроверка?' : 'What can a self-test miss?'}</Heading>
      <p>{ru ? 'Адрес задаёт порог. Сигнал ниже порога поднимается на один шаг, остальные остаются на месте. Сравните два порядка действий. В первом сдвинем результат на единицу. Во втором сначала сдвинем на единицу и адрес, и сигнал.' :
        'An address sets a threshold. A signal below it goes up one step. Other signals stay put. Compare two orders. First, shift the result up by one. Then try shifting both address and signal up by one before applying the rule.'}</p>
      <Link to="/docs/core/foundations/selective-symmetry#family">{ru ? 'Формулы и доказательство' : 'Equations and proof'} →</Link>
    </div>
    <div>
      <div className={styles.options} role="group" aria-label={ru ? 'Закон порога' : 'Threshold rule'}>
        {(Object.keys(rules) as Rule[]).map(key => <button key={key} data-testid={'rule-' + key} type="button" aria-pressed={rule === key} onClick={() => setRule(key)}>{labels[key]}</button>)}
      </div>
      <div className={styles.options} role="group" aria-label={ru ? 'Адрес и сигнал' : 'Address and signal'}>
        <button type="button" data-testid="self" aria-pressed={!pair} onClick={() => setPair(false)}>{ru ? 'На себе' : 'Self'} (0, 0)</button>
        <button type="button" data-testid="other" aria-pressed={pair} onClick={() => setPair(true)}>{ru ? 'На другом входе' : 'Other input'} (1, 2)</button>
      </div>
      <output aria-live="polite" aria-atomic="true" data-testid="transport-result" data-first={before + 1} data-second={after}>
        <span>{ru ? 'Порог' : 'Threshold'} {threshold(i)} · {ru ? 'сигнал' : 'signal'} {j} → {before} → <b>{before + 1}</b></span>
        <span>{ru ? 'Новый порог' : 'Shifted threshold'} {threshold(i + 1)} · {ru ? 'сигнал' : 'signal'} {j + 1} → <b>{after}</b></span>
        <strong className={equal ? styles.equal : styles.different}>{equal
          ? (ru ? 'Совпали на этой паре. Проверьте другую.' : 'This pair agrees. Try the other pair.')
          : (ru ? 'Порядок изменил ответ. Одной пары достаточно для опровержения.' : 'Order changed the answer. One pair refutes the general law.')}</strong>
      </output>
    </div>
  </section>;
}
