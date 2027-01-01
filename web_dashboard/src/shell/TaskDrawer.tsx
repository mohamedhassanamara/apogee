import { CalendarPlus, Copy, Crown, Feather, LifeBuoy, Lock, LockOpen, Play, Plus, Star, Trash2, X } from 'lucide-react';
import { useState } from 'react';
import { run, useApp, useList, useTable, useToday } from '../api/store';
import type { Energy, Task, TaskStatus } from '../api/types.gen';
import { tr } from '../i18n';
import { duration, hhmm, parseHhmm, weekday } from '../lib/day';
import { isFrog } from '../lib/plan';
import { begin } from './Begin';
import { CheckButton, cx, TextInput, useLayer } from '../ui';
import { setUi } from './nav';

export const priorityName = (n: number) => [tr('None'), tr('Low'), tr('Medium'), tr('High')][n] ?? tr('None');
export const statusName = (s: TaskStatus) => ({ inbox: tr('Inbox'), todo: tr('To do'), someday: tr('Someday'), done: tr('Done'), dropped: tr('Dropped') })[s];

const repeats = (day: string) => [
  ['', tr('Does not repeat'), null],
  ['daily', tr('Every day'), { kind: 'daily' }],
  ['work', tr('Weekdays'), { kind: 'weekdays', days: [1, 2, 3, 4, 5] }],
  ['week', tr('Every week on this weekday'), { kind: 'weekdays', days: [weekday(day)] }],
  ['two', tr('Every two weeks'), { kind: 'everyN', interval: 14 }],
  ['month', tr('Every month'), { kind: 'monthly', monthDay: Number(day.slice(8)) }],
] as const;

/** Everything about one task, beside whatever the user is working in. */
export function TaskDrawer({ id }: { id: string }) {
  const t = useTable('task')[id];
  useLayer(() => setUi({ task: null }));
  if (!t) return null;
  return <Body key={id} t={t} />;
}

function Body({ t }: { t: Task }) {
  const today = useToday();
  const projects = useList('project', (p) => p.status !== 'done' || p.id === t.projectId), areas = useList('area'), goals = useList('goal', (g) => g.status === 'active' || g.id === t.goalId);
  const subs = useList('subtask', (s) => s.taskId === t.id, [t.id]);
  const others = useList('task', (x) => x.id !== t.id && x.status !== 'done' && x.status !== 'dropped', [t.id]);
  const tasks = useTable('task');
  const [sub, setSub] = useState(''), usual = useApp((x) => x.phone!.settings.focusMin), length = Math.min(usual, Math.max(5, t.estimateMin ?? usual));
  const start = (min: number) => begin(t.id, min), frog = isFrog(t, today);
  const patch = (p: Partial<Task>) => void run('entity.update', { type: 'task', id: t.id, patch: p }, { toast: false });
  const plan = (day: string | null, min: number | null) => void run('task.schedule', { id: t.id, day, min }, { toast: false });
  const done = t.status === 'done';
  const base = t.scheduledDay ?? today, options = repeats(base);
  const current = t.recurrence ? options.find(([, , r]) => r && Object.entries(r).every(([k, v]) => JSON.stringify(t.recurrence?.[k]) === JSON.stringify(v)))?.[0] ?? 'own' : '';
  const pick = (label: string, value: string, on: (v: string) => void, list: readonly (readonly [string, string])[]) => (
    <label className="lab">{label}<select className="field" value={value} onChange={(e) => on(e.target.value)}>{list.map(([v, l]) => <option key={v} value={v}>{l}</option>)}</select></label>
  );
  return (
    <aside className="drawer" aria-label={tr('Task details')} data-testid="drawer">
      <div className="row" style={{ marginBottom: 14 }}>
        <CheckButton done={done} label={tr('Done')} onChange={() => void run(done ? 'task.reopen' : 'task.complete', { id: t.id })} />
        <span className="grow muted small">{statusName(t.status)}</span>
        {!done && <button type="button" className={cx('btn quiet icon small', frog && 'on')} data-tour="task.frog" title={frog ? tr('Not the frog any more') : tr('Make it the frog today')} aria-label={tr('Frog of the day')} aria-pressed={frog} onClick={() => void run('task.frog', { id: t.id, on: !frog })}><Crown size={16} /></button>}
        <button type="button" className={cx('btn quiet icon small', t.focusDay === today && 'on')} title={tr('Priority for today')} aria-label={tr('Priority for today')} aria-pressed={t.focusDay === today} onClick={() => void run('task.focus', { ids: Object.values(tasks).filter((x) => x.focusDay === today && (x.id !== t.id)).map((x) => x.id).concat(t.focusDay === today ? [] : [t.id]) })}><Star size={16} /></button>
        <button type="button" className={cx('btn quiet icon small', t.locked && 'on')} title={tr('Lock in the plan')} aria-label={tr('Lock in the plan')} aria-pressed={t.locked} onClick={() => patch({ locked: !t.locked })}>{t.locked ? <Lock size={16} /> : <LockOpen size={16} />}</button>
        <button type="button" className="btn quiet icon small" title={tr('Duplicate')} aria-label={tr('Duplicate')} onClick={() => void run('task.duplicate', { id: t.id })}><Copy size={16} /></button>
        <button type="button" className="btn quiet icon small" title={tr('Delete')} aria-label={tr('Delete')} onClick={() => { void run('entity.delete', { type: 'task', id: t.id }); setUi({ task: null }); }}><Trash2 size={16} /></button>
        <button type="button" className="btn quiet icon small" aria-label={tr('Close')} onClick={() => setUi({ task: null })}><X size={17} /></button>
      </div>
      <div className="col" style={{ gap: 14 }}>
        <TextInput className="field big" label={tr('Title')} value={t.title} required onSave={(title) => patch({ title })} />
        {!done && <div className="row wrap" data-tour="task.start"><button type="button" className="btn primary" onClick={() => start(length)}><Play size={16} />{tr('Start, {time}', { time: duration(length) })}</button><button type="button" className="btn" onClick={() => start(5)}><Feather size={16} />{tr('Just 5 minutes')}</button><button type="button" className="btn" onClick={() => setUi({ stuck: t.id })}><LifeBuoy size={16} />{tr('I\'m stuck')}</button></div>}
        <label className="lab">{tr('If-then plan')}<TextInput label={tr('If-then plan')} placeholder={tr('When it is 9:00 and I am at my desk')} value={t.cue ?? ''} onSave={(v) => patch({ cue: v.trim() || null })} /></label>
        <div className="two">
          <label className="lab">{tr('Day')}<input type="date" className="field" value={t.scheduledDay ?? ''} onChange={(e) => plan(e.target.value || null, e.target.value ? t.scheduledMin : null)} /></label>
          <label className="lab">{tr('Time')}<input type="time" className="field" value={t.scheduledMin === null ? '' : hhmm(t.scheduledMin)} onChange={(e) => plan(t.scheduledDay ?? today, parseHhmm(e.target.value))} /></label>
          <label className="lab">{tr('Due')}<input type="date" className="field" value={t.dueDay ?? ''} onChange={(e) => patch({ dueDay: e.target.value || null })} /></label>
          <label className="lab">{tr('Estimate in minutes')}<TextInput type="number" label={tr('Estimate in minutes')} value={t.estimateMin === null ? '' : String(t.estimateMin)} onSave={(v) => patch({ estimateMin: Number(v) >= 1 ? Math.min(1440, Math.round(Number(v))) : null })} /></label>
          {pick(tr('Priority'), String(t.priority), (v) => patch({ priority: Number(v) }), [0, 1, 2, 3].map((n) => [String(n), priorityName(n)] as const))}
          {pick(tr('Energy'), t.energy ?? '', (v) => patch({ energy: (v || null) as Energy | null }), [['', tr('Any')], ['low', tr('Low')], ['medium', tr('Medium')], ['high', tr('High')]])}
          {pick(tr('Project'), t.projectId ?? '', (v) => patch({ projectId: v || null }), [['', tr('None')], ...projects.map((p) => [p.id, p.title] as const)])}
          {pick(tr('Area'), t.areaId ?? '', (v) => patch({ areaId: v || null }), [['', t.projectId ? tr('From the project') : tr('None')], ...areas.map((a) => [a.id, a.name] as const)])}
          {pick(tr('Goal'), t.goalId ?? '', (v) => patch({ goalId: v || null }), [['', tr('None')], ...goals.map((g) => [g.id, g.title] as const)])}
          {pick(tr('Repeat'), current, (v) => patch({ recurrence: (options.find(([k]) => k === v)?.[2] ?? null) as Task['recurrence'] }), [...options.map(([k, l]) => [k, l] as const), ...(current === 'own' ? [['own', tr('As set on the phone')] as const] : [])])}
        </div>
        <label className="lab">{tr('Tags, separated by spaces')}<TextInput label={tr('Tags, separated by spaces')} value={t.tags.join(' ')} onSave={(v) => patch({ tags: [...new Set(v.split(/[\s,]+/).map((x) => x.replace(/^#/, '')).filter(Boolean))] })} /></label>
        <label className="lab">{tr('Notes')}<TextInput multiline label={tr('Notes')} value={t.notes} onSave={(notes) => patch({ notes })} /></label>
        <section className="col" style={{ gap: 4 }}>
          <h3 className="muted">{tr('Steps')}</h3>
          {subs.map((s) => (
            <div className={cx('li', s.done && 'done')} key={s.id}>
              <CheckButton done={s.done} label={s.title} onChange={() => void run('entity.update', { type: 'subtask', id: s.id, patch: { done: !s.done } }, { toast: false })} />
              <TextInput className="bare grow title" label={tr('Step')} value={s.title} required onSave={(title) => void run('entity.update', { type: 'subtask', id: s.id, patch: { title } }, { toast: false })} />
              <button type="button" className="btn quiet icon small" aria-label={tr('Remove {title}', { title: s.title })} onClick={() => void run('entity.delete', { type: 'subtask', id: s.id })}><X size={14} /></button>
            </div>
          ))}
          <form className="row" onSubmit={(e) => { e.preventDefault(); if (sub.trim()) void run('entity.create', { type: 'subtask', data: { taskId: t.id, title: sub.trim(), sortOrder: (subs.at(-1)?.sortOrder ?? 0) + 1 } }, { toast: false }); setSub(''); }}>
            <input className="field" aria-label={tr('New step')} placeholder={tr('Add a step')} value={sub} onChange={(e) => setSub(e.target.value)} />
            <button className="btn icon" aria-label={tr('Add step')} disabled={!sub.trim()}><Plus size={16} /></button>
          </form>
        </section>
        <section className="col" style={{ gap: 6 }}>
          <h3 className="muted">{tr('Waits for')}</h3>
          {t.blockedBy.length > 0 && <div className="row wrap">{t.blockedBy.map((b) => <button type="button" key={b} className="chip" onClick={() => patch({ blockedBy: t.blockedBy.filter((x) => x !== b) })} title={tr('Remove')}>{tasks[b]?.title ?? tr('Removed task')}<X size={12} /></button>)}</div>}
          <select className="field" aria-label={tr('Add a task this one waits for')} value="" onChange={(e) => e.target.value && patch({ blockedBy: [...t.blockedBy, e.target.value] })}>
            <option value="">{tr('Add a task this one waits for')}</option>
            {others.filter((o) => !t.blockedBy.includes(o.id)).slice(0, 300).map((o) => <option key={o.id} value={o.id}>{o.title}</option>)}
          </select>
        </section>
        {t.scheduledDay !== today && !done && <button type="button" className="btn" onClick={() => plan(today, null)}><CalendarPlus size={16} />{tr('Plan for today')}</button>}
      </div>
    </aside>
  );
}
