import { useState } from 'react';
import { run, startSession, useApp, useList, useTable } from '../api/store';
import type { Task } from '../api/types.gen';
import { tr } from '../i18n';
import { isVague } from '../lib/clarity';
import { Dialog } from '../ui';
import { go, setUi, type Asking } from './nav';

const begun = (t: Task) => t.status === 'todo' && t.actualMin > 0;

/** The two rare questions before a start, the same as on the phone. Without the phone there is no question, only the start. */
export function mayBegin(id: string, then: () => void, skipLimit = false) {
  const s = useApp.getState(), t = s.tables.task?.[id], set = s.phone?.settings;
  if (!t || !set || s.connection !== 'online') return then();
  if (!skipLimit && set.openLimit > 0 && t.actualMin === 0 && Object.values(s.tables.task ?? {}).filter(begun).length >= set.openLimit) return setUi({ ask: { task: id, why: 'limit', then } });
  const steps = Object.values(s.tables.subtask ?? {}).some((x) => x.taskId === id && !x.done);
  if (!set.stepAsked.includes(id) && isVague(t, steps)) return setUi({ ask: { task: id, why: 'step', then } });
  then();
}
export const begin = (id: string, min: number) => mayBegin(id, () => { setUi({ task: null }); void startSession(id, min).then((ok) => { if (ok) go('wall'); }); });

export function Ask({ a }: { a: Asking }) {
  const t = useTable('task')[a.task], limit = useApp((s) => s.phone!.settings.openLimit), list = useList('task', begun), [step, setStep] = useState('');
  const close = () => setUi({ ask: null });
  if (!t) return null;
  const on = (text: string) => void run('task.prepare', { id: t.id, step: text }, { toast: false }).then((r) => { if (r) { close(); a.then(); } });
  if (a.why === 'step') {
    return (
      <Dialog title={tr('What is the first action?')} onClose={close} tour="ask.step">
        <form className="col" style={{ gap: 14 }} onSubmit={(e) => { e.preventDefault(); if (step.trim()) on(step.trim()); }}>
          <p className="muted">{tr('"{title}" is a topic. Something you can see yourself doing is easier to start.', { title: t.title })}</p>
          <input className="field big" autoFocus maxLength={300} aria-label={tr('What is the first action?')} placeholder={tr('Write three words for the headline')} value={step} onChange={(e) => setStep(e.target.value)} />
          <div className="row"><button type="button" className="btn quiet" onClick={() => on('')}>{tr('It is clear to me')}</button><span className="grow" /><button className="btn primary" disabled={!step.trim()}>{tr('Start with this')}</button></div>
        </form>
      </Dialog>
    );
  }
  const room = list.length < limit;
  return (
    <Dialog title={tr('{n, plural, one{# task is begun already} other{# tasks are begun already}}', { n: list.length })} onClose={close}>
      <div className="col" style={{ gap: 14 }}>
        <p className="muted">{tr('Your limit is {n}. Finish one or let one wait, and there is room for the next.', { n: limit })}</p>
        {list.map((x) => (
          <div key={x.id} className="li"><span className="grow cut">{x.title}</span>
            <button type="button" className="btn small" onClick={() => void run('task.complete', { id: x.id }, { toast: false })}>{tr('Done already')}</button>
            <button type="button" className="btn small" onClick={() => void run('task.status', { id: x.id, status: 'someday' }, { toast: false })}>{tr('Someday')}</button></div>
        ))}
        <div className="row"><span className="grow" /><button type="button" className={room ? 'btn primary' : 'btn'} onClick={() => { close(); mayBegin(t.id, a.then, true); }}>{room ? tr('Start') : tr('Start anyway')}</button></div>
      </div>
    </Dialog>
  );
}
