import { FlaskConical, X } from 'lucide-react';
import { useCallback, useEffect, useRef, useState } from 'react';
import { ApiError, pretendPhone, post } from '../api/client';
import { practise, resetPractice, setLink } from '../api/store';
import { tr } from '../i18n';
import { uuid } from '../lib/id';
import { App } from '../shell/App';
import { go, setUi, type Place } from '../shell/nav';
import { samplePhone } from './practice';
import { tutorials, type Doing, type Step, type Tutorial } from './tutorials';

const el = (key: string) => document.querySelector<HTMLElement>(`[data-tour="${key}"]`);
const pause = (ms: number) => new Promise((r) => setTimeout(r, ms));
/** React only notices a value that was set the way a person sets it. */
function write(target: HTMLInputElement | HTMLTextAreaElement, text: string) {
  const proto = target instanceof HTMLTextAreaElement ? HTMLTextAreaElement.prototype : HTMLInputElement.prototype;
  Object.getOwnPropertyDescriptor(proto, 'value')!.set!.call(target, text);
  target.dispatchEvent(new Event('input', { bubbles: true }));
}
const fill = (s: Step) => { const f = s.fill && el(s.fill.ring); if (f) write(f as HTMLTextAreaElement, s.fill!.text); };
async function perform(s: Step) {
  for (const d of (s.skip ?? []) as Doing[]) {
    if ('fill' in d) fill(s);
    else if ('type' in d) { const i = el(d.type)?.querySelectorAll<HTMLInputElement>('input:not([type])')[d.nth]; if (i) write(i, d.text); }
    else { const box = el(d.click); (d.of ? box?.querySelectorAll<HTMLElement>(d.of)[d.nth ?? 0] : box)?.click(); }
    await pause(350);
  }
}

const phone = samplePhone();
let report: (name: string) => void = () => {};
/** From here on this tab only talks to the sample data. */
export async function startPractice() {
  pretendPhone(phone.answer);
  await practise((name) => report(name));
}

/** The real dashboard with sample data. The coach sits below it and never covers anything. */
export function Practice({ id }: { id: string }) {
  const t = tutorials.find((x) => x.id === id);
  if (!t) { location.replace('./#/learn'); return null; }
  return <Guided t={t} />;
}

function Guided({ t }: { t: Tutorial }) {
  const [n, setN] = useState(0), [run, setRun] = useState(0), [done, setDone] = useState(false);
  const moving = useRef(true), keyAt = useRef(0), step = t.steps[n]!;

  /** Fresh sample data, with every step before [at] already done. */
  const open = useCallback(async (at: number) => {
    moving.current = true;
    setDone(false);
    phone.reset();
    await resetPractice();
    setUi({ task: null, stuck: null, dialog: null });
    setRun((x) => x + 1);
    for (const s of t.steps.slice(0, at)) { go(s.at as Place); await pause(300); await perform(s); }
    if (at) setUi({ task: null, stuck: null, dialog: null });
    enter(t.steps[at]!);
    setN(at);
    moving.current = false;
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [t]);
  const enter = (s: Step) => {
    if (location.hash !== `#/${s.at}`) { setUi({ task: null, stuck: null, dialog: null }); go(s.at as Place); }
    setLink(s.link ?? 'online');
  };
  useEffect(() => { void open(0); }, [open]);

  const next = useCallback(async (wait: boolean) => {
    if (moving.current) return;
    moving.current = true;
    if (wait) await pause(700); // a moment to see what happened
    if (n + 1 === t.steps.length) {
      setDone(true);
      setUi({ task: null, stuck: null, dialog: null });
      pretendPhone(null);
      await post('commands', { name: 'learn.done', args: { id: t.id }, opId: uuid() }).catch((e: ApiError) => e);
      pretendPhone(phone.answer);
      return;
    }
    enter(t.steps[n + 1]!);
    setN(n + 1);
    moving.current = false;
  }, [n, t]);
  const skip = async () => {
    if (moving.current) return;
    moving.current = true;
    await perform(step);
    moving.current = false;
    await next(false);
  };

  // What the person has to do before it goes on.
  useEffect(() => {
    const until = step.until ?? [], is = (x: string) => until.includes(x);
    if (done || !until.length) return;
    report = (name) => { if (is(name)) void next(true); };
    const place = () => { if (is(`path:${location.hash.replace(/^#\/?/, '')}`)) void next(true); };
    const used = (e: Event) => {
      const box = (e.target as HTMLElement).closest?.<HTMLElement>('[data-tour]');
      const field = !!box?.matches('input,select,textarea,label') || !!box?.querySelector('input,select,textarea');
      if (box && is(`use:${box.dataset.tour}`) && field === (e.type === 'change')) void next(true);
    };
    const key = () => { keyAt.current = Date.now(); };
    const seen = setInterval(() => { if (Date.now() - keyAt.current > 1100 && until.some((u) => u.startsWith('see:') && el(u.slice(4)))) void next(true); }, 200);
    window.addEventListener('hashchange', place);
    window.addEventListener('keydown', key, true);
    for (const x of ['click', 'change'] as const) document.addEventListener(x, used, true);
    return () => {
      report = () => {};
      clearInterval(seen);
      window.removeEventListener('hashchange', place);
      window.removeEventListener('keydown', key, true);
      for (const x of ['click', 'change'] as const) document.removeEventListener(x, used, true);
    };
  }, [step, next, done]);

  const exit = () => { location.href = './#/learn'; };
  const last = n + 1 === t.steps.length;
  return (
    <div className="practice">
      <div className="practiceapp"><App key={run} /></div>
      {!done && <Rings keys={step.ring} />}
      <section className="coach" aria-label={tr('Practice')} data-testid="coach">
        <div className="grow" aria-live="polite">
          <p className="calmtext small row"><FlaskConical size={14} />{tr('Practice. Nothing here is real.')}{!done && <span className="faint num">{tr('Step {a} of {b}', { a: n + 1, b: t.steps.length })}</span>}</p>
          {done ? <><h2>{tr('That is all there is to it')}</h2><p className="muted">{tr('One common mistake')}: {tr(t.mistake)}</p></> : <p className="strong say">{tr(step.text)}</p>}
        </div>
        {done ? <>
          <button type="button" className="btn quiet" onClick={() => void open(0)}>{tr('Try it again')}</button>
          <button type="button" className="btn" onClick={exit}>{tr('Close')}</button>
          <button type="button" className="btn primary" onClick={() => { location.href = `./#/${t.setup}`; }}>{tr('Do it for real')}</button>
        </> : <>
          {step.fill && <button type="button" className="btn" onClick={() => fill(step)}>{tr(step.fill.label)}</button>}
          {n > 0 && <button type="button" className="btn quiet" onClick={() => void open(n - 1)}>{tr('Back')}</button>}
          {step.until?.length ? <button type="button" className="btn quiet" onClick={() => void skip()}>{tr('Skip this step')}</button> : <button type="button" className="btn primary" onClick={() => void next(false)}>{last ? tr('Finish') : tr('Next')}</button>}
          <button type="button" className="btn quiet icon" aria-label={tr('Leave the practice')} title={tr('Leave the practice')} onClick={exit}><X size={17} /></button>
        </>}
      </section>
    </div>
  );
}

/** Follows the elements of the step, wherever they move. Never catches a click. */
function Rings({ keys }: { keys: string[] }) {
  const box = useRef<HTMLDivElement>(null);
  useEffect(() => {
    let frame = 0, shown = '';
    const draw = () => {
      const there = keys.map(el).filter((e): e is HTMLElement => !!e);
      const now = there.map((e) => e.dataset.tour).join(' ');
      if (now !== shown) { shown = now; there[0]?.scrollIntoView({ block: 'nearest' }); }
      const rings = [...(box.current?.children ?? [])] as HTMLElement[];
      rings.forEach((r, i) => {
        const b = there[i]?.getBoundingClientRect();
        r.hidden = !b?.width;
        if (b) Object.assign(r.style, { left: `${b.left - 4}px`, top: `${b.top - 4}px`, width: `${b.width + 8}px`, height: `${b.height + 8}px` });
      });
      frame = requestAnimationFrame(draw);
    };
    draw();
    return () => cancelAnimationFrame(frame);
  }, [keys]);
  return <div ref={box} aria-hidden>{keys.map((k) => <i key={k} className="tourring" hidden />)}</div>;
}
