import { useQuery } from '@tanstack/react-query';
import { ArrowRight, CircleAlert, CircleCheck, Plus, Trash2, Zap } from 'lucide-react';
import { useEffect, useState } from 'react';
import { post } from '../api/client';
import { run, useList, useOnline, useTable, useToday } from '../api/store';
import type { Rule } from '../api/types.gen';
import { msg, tr, type Msg } from '../i18n';
import { addDays, dayMini, dayShort, diffDays, range } from '../lib/day';
import { Card, cx, Empty } from '../ui';

type Args = Record<string, string | number | boolean | undefined>;
interface Draft { id?: string; name: string; trigger: string; triggerArgs: Args; action: string; actionArgs: Args }
const triggers = () => [['routineDone', tr('I finish a routine')], ['habitKept', tr('I keep a habit')], ['taskDone', tr('I complete a task')], ['focusDone', tr('a focus session ends')], ['launch', tr('I finish the morning launch')], ['landing', tr('I finish the evening landing')]] as const;
const actions = () => [['startFocus', tr('start a focus session')], ['startRoutine', tr('start a routine')], ['createTask', tr('add a task')], ['logHabit', tr('keep a habit')]] as const;
const blank = (): Draft => ({ name: '', trigger: 'routineDone', triggerArgs: {}, action: 'startFocus', actionArgs: { plannedMin: 50 } });

export function RuleBuilder() {
  const rules = useList('rule'), online = useOnline(), runs = Object.values(useTable('ruleRun')).sort((a, b) => b.at - a.at), names = useNames();
  const [draft, setDraft] = useState<Draft | null>(null);
  const edit = (r: Rule) => setDraft({ id: r.id, name: r.name, trigger: r.trigger, triggerArgs: (r.triggerArgs ?? {}) as Args, action: r.action, actionArgs: (r.actionArgs ?? {}) as Args });
  const routines = useList('routine'), habits = useList('habit', (h) => h.archivedAt === null);
  const morning = routines.find((r) => r.kind === 'morning');
  const ideas: [string, Draft][] = [
    [tr('Deep work right after the morning'), { ...blank(), name: tr('Deep work right after the morning'), triggerArgs: morning ? { routineId: morning.id } : {} }],
    [tr('Tidy the desk after the last session'), { ...blank(), name: tr('Tidy the desk after the last session'), trigger: 'landing', action: 'createTask', actionArgs: { title: tr('Clear the desk'), inDays: 1 } }],
    ...(habits.length ? [[tr('A task that counts as a habit'), { ...blank(), name: tr('A task that counts as a habit'), trigger: 'taskDone', action: 'logHabit', actionArgs: { habitId: habits[0]!.id, minimum: false } }] as [string, Draft]] : []),
  ];
  return (
    <div className="rules">
      <div className="col" style={{ gap: 14 }}>
        <Card title={tr('Rules')} action={<button type="button" className="btn small" disabled={!online} onClick={() => setDraft(blank())}><Plus size={14} />{tr('New rule')}</button>} testId="rules">
          {!rules.length && <Empty title={tr('Let one thing lead to the next')} text={tr('A rule waits for something you do and then does one small step for you.')} />}
          {rules.map((r) => (
            <div key={r.id} className={cx('li rule', draft?.id === r.id && 'here', !r.enabled && 'off')}>
              <input type="checkbox" role="switch" aria-label={tr('{name} is on', { name: r.name })} checked={r.enabled} onChange={(e) => void run('entity.update', { type: 'rule', id: r.id, patch: { enabled: e.target.checked } }, { toast: false })} />
              <button type="button" className="linkish grow" onClick={() => edit(r)}><span className="strong">{r.name}</span><span className="muted small sentence">{sentence(r, names)}</span></button>
            </div>
          ))}
        </Card>
        {rules.length < 2 && <Card title={tr('Ideas')}>{ideas.map(([t, d]) => <button type="button" key={t} className="li" disabled={!online} onClick={() => setDraft(d)}><Zap size={15} className="hot" /><span className="grow">{t}</span><ArrowRight size={14} className="faint" /></button>)}</Card>}
        <p className="faint small">{tr('Rules run on the phone, at the moment something happens in Apogee. The phone wakes no app for a clock time, so there are no timed rules. For fixed times use routines and their reminders.')}</p>
      </div>
      <div className="col" style={{ gap: 14 }}>
        {draft ? <Editor key={draft.id ?? draft.name} draft={draft} onClose={() => setDraft(null)} /> : rules.length > 0 && <Card><Empty title={tr('Choose a rule to change it')} /></Card>}
        <Card title={tr('What rules did')} testId="runs">
          {!runs.length && <Empty title={tr('Nothing yet')} text={tr('Every run appears here, also the ones that were skipped.')} />}
          {runs.slice(0, 40).map((x) => <div key={x.id} className="li">{x.ok ? <CircleCheck size={15} style={{ color: 'var(--success-text)' }} /> : <CircleAlert size={15} className="warntext" />}<span className="grow"><span>{said(x.message)}</span><span className="faint small sentence">{rules.find((r) => r.id === x.ruleId)?.name ?? tr('A deleted rule')}</span></span><span className="faint small num">{new Date(x.at).toLocaleString(undefined, { day: 'numeric', month: 'short', hour: '2-digit', minute: '2-digit' })}</span></div>)}
        </Card>
      </div>
    </div>
  );
}
const said = (m: string) => { try { return msg(JSON.parse(m) as Msg); } catch { return m; } };

type Names = { routine: Record<string, { title: string }>; habit: Record<string, { title: string }>; area: Record<string, { name: string }> };
const useNames = (): Names => ({ routine: useTable('routine'), habit: useTable('habit'), area: useTable('area') });
function sentence(r: Pick<Rule, 'trigger' | 'triggerArgs' | 'action' | 'actionArgs'>, n: Names): string {
  const t = (r.triggerArgs ?? {}) as Args, a = (r.actionArgs ?? {}) as Args, gone = tr('something deleted');
  const when = r.trigger === 'routineDone' && t.routineId ? tr('I finish "{title}"', { title: n.routine[t.routineId as string]?.title ?? gone })
    : r.trigger === 'habitKept' && t.habitId ? tr('I keep "{title}"', { title: n.habit[t.habitId as string]?.title ?? gone })
      : r.trigger === 'taskDone' && t.areaId ? tr('I complete a task in {area}', { area: n.area[t.areaId as string]?.name ?? gone })
        : triggers().find(([k]) => k === r.trigger)?.[1] ?? r.trigger;
  const then = r.action === 'startFocus' ? tr('start {n} minutes of focus', { n: a.plannedMin })
    : r.action === 'startRoutine' ? tr('start "{title}"', { title: n.routine[a.routineId as string]?.title ?? gone })
      : r.action === 'createTask' ? tr('add the task "{title}"', { title: a.title })
        : tr('keep "{title}"', { title: n.habit[a.habitId as string]?.title ?? gone });
  return tr('When {when}, {then}.', { when, then });
}

function Editor({ draft, onClose }: { draft: Draft; onClose: () => void }) {
  const [d, setD] = useState(draft), online = useOnline(), today = useToday(), names = useNames();
  const routines = useList('routine'), habits = useList('habit', (h) => h.archivedAt === null), areas = useList('area');
  const set = (p: Partial<Draft>) => setD({ ...d, ...p }), t = d.triggerArgs, a = d.actionArgs;
  const then = (k: string): Args => (k === 'startFocus' ? { plannedMin: 50 } : k === 'startRoutine' ? { routineId: routines[0]?.id } : k === 'logHabit' ? { habitId: habits[0]?.id, minimum: false } : { title: '', inDays: 0 });
  const ready = d.action === 'startFocus' ? Number(a.plannedMin) >= 5 && Number(a.plannedMin) <= 240 : d.action === 'createTask' ? !!String(a.title ?? '').trim() : !!(a.routineId ?? a.habitId);
  const body = { id: d.id, trigger: d.trigger, triggerArgs: t, action: d.action, actionArgs: a }, key = JSON.stringify(body), [settled, setSettled] = useState(key);
  useEffect(() => { const x = setTimeout(() => setSettled(key), 200); return () => clearTimeout(x); }, [key]);
  const q = useQuery({ queryKey: ['rule', settled], enabled: ready && online, queryFn: () => post<{ back: number; days: string[]; loops: boolean; maxPerDay: number }>('rules/preview', JSON.parse(settled)) }).data;
  const pick = (label: string, value: string, options: readonly (readonly [string, string])[], change: (v: string) => void) => <select className="field auto" aria-label={label} value={value} onChange={(e) => change(e.target.value)}>{options.map(([k, l]) => <option key={k} value={k}>{l}</option>)}</select>;
  const save = async () => {
    const r = await run('rule.save', { ...body, name: d.name.trim() || sentence(d as unknown as Rule, names).slice(0, 118) });
    if (r) onClose();
  };
  const from = addDays(today, -(q?.back ?? 28) + 1), per = (day: string) => q?.days.filter((x) => x === day).length ?? 0, capped = q ? range(from, q.back).reduce((s, x) => s + Math.min(q.maxPerDay, per(x)), 0) : 0;
  return (
    <Card title={d.id ? tr('Edit rule') : tr('New rule')} testId="rule-editor">
      <div className="col" style={{ gap: 16 }}>
        <div className="say"><b>{tr('When')}</b>
          {pick(tr('When'), d.trigger, triggers(), (v) => set({ trigger: v, triggerArgs: {} }))}
          {d.trigger === 'routineDone' && pick(tr('Which routine'), String(t.routineId ?? ''), [['', tr('any routine')], ...routines.map((r) => [r.id, r.title] as const)], (v) => set({ triggerArgs: v ? { routineId: v } : {} }))}
          {d.trigger === 'habitKept' && pick(tr('Which habit'), String(t.habitId ?? ''), [['', tr('any habit')], ...habits.map((h) => [h.id, h.title] as const)], (v) => set({ triggerArgs: v ? { habitId: v } : {} }))}
          {d.trigger === 'taskDone' && pick(tr('Which area'), String(t.areaId ?? ''), [['', tr('in any area')], ...areas.map((x) => [x.id, x.name] as const)], (v) => set({ triggerArgs: v ? { areaId: v } : {} }))}
        </div>
        <div className="say"><b>{tr('Then')}</b>
          {pick(tr('Then'), d.action, actions(), (v) => set({ action: v, actionArgs: then(v) }))}
          {d.action === 'startFocus' && <><input className="field auto num" style={{ width: 78 }} type="number" min={5} max={240} step={5} aria-label={tr('Minutes')} value={String(a.plannedMin ?? '')} onChange={(e) => set({ actionArgs: { plannedMin: Number(e.target.value) } })} /><span className="muted">{tr('minutes')}</span></>}
          {d.action === 'startRoutine' && (routines.length ? pick(tr('Routine to start'), String(a.routineId ?? ''), routines.map((r) => [r.id, r.title] as const), (v) => set({ actionArgs: { routineId: v } })) : <span className="warntext">{tr('Create a routine first.')}</span>)}
          {d.action === 'logHabit' && (habits.length ? <>{pick(tr('Habit to keep'), String(a.habitId ?? ''), habits.map((h) => [h.id, h.title] as const), (v) => set({ actionArgs: { ...a, habitId: v } }))}<label className="row"><input type="checkbox" checked={a.minimum === true} onChange={(e) => set({ actionArgs: { ...a, minimum: e.target.checked } })} />{tr('only the minimum')}</label></> : <span className="warntext">{tr('Create a habit on the phone first.')}</span>)}
          {d.action === 'createTask' && <><input className="field" style={{ width: 260 }} aria-label={tr('Task')} placeholder={tr('What should be done?')} value={String(a.title ?? '')} maxLength={300} onChange={(e) => set({ actionArgs: { ...a, title: e.target.value } })} />{pick(tr('For which day'), String(a.inDays ?? 0), [['0', tr('for today')], ['1', tr('for tomorrow')], ['7', tr('in a week')]], (v) => set({ actionArgs: { ...a, inDays: Number(v) } }))}</>}
        </div>
        <label className="lab">{tr('Name')}<input className="field" maxLength={120} value={d.name} placeholder={tr('Optional')} onChange={(e) => set({ name: e.target.value })} /></label>
        <section className="dry" data-testid="dry">
          <h3>{tr('Trial run')}</h3>
          {!ready ? <p className="muted">{tr('Complete the sentence to see what it would do.')}</p> : !online ? <p className="muted">{tr('The phone calculates this. Open Apogee to continue.')}</p> : !q ? <p className="muted">{tr('Checking')}</p> : q.loops ? <div className="problem bad"><CircleAlert size={16} /><span>{tr('This rule would set itself off again and again, so it cannot be saved.')}</span></div> : (
            <>
              <p className="strong">{sentence(d as unknown as Rule, names)}</p>
              <p className="muted">{q.days.length ? tr('In the last {back} days this would have happened {n, plural, one{once} other{# times}}.', { back: q.back, n: capped }) : tr('In the last {back} days nothing would have set it off.', { back: q.back })}</p>
              <div className="dots" role="img" aria-label={tr('{n, plural, one{# day with a run} other{# days with runs}}', { n: new Set(q.days).size })}>{range(from, q.back).map((day) => <i key={day} className={per(day) ? 'hit' : undefined} title={`${dayShort(day)}: ${per(day)}`} />)}</div>
              <div className="row between faint small" style={{ maxWidth: q.back * 15 }}><span>{dayMini(from)}</span><span>{diffDays(from, today) ? tr('Today') : ''}</span></div>
              <p className="faint small">{tr('At most {n} times a day. Nothing was changed by this trial.', { n: q.maxPerDay })}</p>
            </>
          )}
        </section>
        <div className="row">
          {d.id && <button type="button" className="btn danger" disabled={!online} onClick={() => { void run('entity.delete', { type: 'rule', id: d.id }); onClose(); }}><Trash2 size={15} />{tr('Delete')}</button>}
          <span className="grow" /><button type="button" className="btn" onClick={onClose}>{tr('Cancel')}</button>
          <button type="button" className="btn primary" disabled={!ready || !online || q?.loops} onClick={() => void save()}>{tr('Save rule')}</button>
        </div>
      </div>
    </Card>
  );
}
