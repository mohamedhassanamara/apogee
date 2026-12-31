import { ArrowDown, ArrowUp, GripVertical, Plus, Trash2 } from 'lucide-react';
import { useEffect, useMemo, useState } from 'react';
import { run, useList, useOnline, useTable } from '../api/store';
import type { Routine, RoutineKind, RoutineStep, RoutineTrigger } from '../api/types.gen';
import { tr } from '../i18n';
import { duration, hhmm, isoWeekday, parseHhmm } from '../lib/day';
import { routineSeconds } from '../lib/plan';
import { Card, cx, Empty, Seg } from '../ui';

type Step = Pick<RoutineStep, 'title' | 'durationSec' | 'shortSec' | 'hasTimer' | 'optional' | 'habitId'> & { id?: string; key: string };
type Draft = Pick<Routine, 'title' | 'kind' | 'trigger' | 'triggerMin' | 'days' | 'enabled' | 'remind'> & { steps: Step[] };

let n = 0;
const key = () => `s${++n}`;
const draftOf = (r: Routine, steps: RoutineStep[]): Draft => ({
  title: r.title, kind: r.kind, trigger: r.trigger, triggerMin: r.triggerMin, days: r.days, enabled: r.enabled, remind: r.remind,
  steps: steps.map((s) => ({ id: s.id, key: s.id, title: s.title, durationSec: s.durationSec, shortSec: s.shortSec, hasTimer: s.hasTimer, optional: s.optional, habitId: s.habitId })),
});
const fresh = (): Draft => ({ title: '', kind: 'morning', trigger: 'afterWake', triggerMin: 0, days: [1, 2, 3, 4, 5, 6, 7], enabled: true, remind: true, steps: [{ key: key(), title: '', durationSec: 300, shortSec: null, hasTimer: true, optional: false, habitId: null }] });
const same = (a: Draft, b: Draft) => JSON.stringify({ ...a, steps: a.steps.map(({ key: _, ...s }) => s) }) === JSON.stringify({ ...b, steps: b.steps.map(({ key: _, ...s }) => s) });
/** "20s" matters for steps, unlike anywhere else. */
const len = (sec: number) => (sec % 60 && sec < 600 ? `${sec >= 60 ? `${Math.floor(sec / 60)}m ` : ''}${sec % 60}s` : duration(sec / 60));

export function Routines() {
  const routines = useList('routine'), steps = useList('routineStep');
  const [open, setOpen] = useState<string | null>(null);
  const [dirty, setDirty] = useState(false);
  const id = open ?? routines[0]?.id ?? 'new';
  const choose = (x: string) => { if (!dirty || window.confirm(tr('Leave without saving your changes?'))) { setOpen(x); setDirty(false); } };
  const r = routines.find((x) => x.id === id);
  return (
    <div className="split">
      <Card title={tr('Routines')} action={<button type="button" className="btn small" data-tour="routine.new" onClick={() => choose('new')}><Plus size={15} />{tr('New')}</button>}>
        {routines.map((x) => {
          const s = steps.filter((y) => y.routineId === x.id);
          return <button type="button" key={x.id} className={cx('li', x.id === id && 'here')} aria-current={x.id === id} onClick={() => choose(x.id)}><span className="grow"><span className={x.enabled ? 'strong' : 'faint'}>{x.title}</span><br /><span className="faint small num">{duration(routineSeconds(s, 'full') / 60)} · {tr('{n, plural, one{# step} other{# steps}}', { n: s.length })}</span></span></button>;
        })}
        {!routines.length && <Empty title={tr('No routine yet')} text={tr('Build your morning on the right.')} />}
      </Card>
      {(r || id === 'new') && <Editor key={id} id={r?.id ?? null} start={r ? draftOf(r, steps.filter((s) => s.routineId === r.id)) : fresh()} onDirty={setDirty} onSaved={(x) => { setDirty(false); setOpen(x); }} onGone={() => { setDirty(false); setOpen(null); }} />}
    </div>
  );
}

function Editor({ id, start, onDirty, onSaved, onGone }: { id: string | null; start: Draft; onDirty: (d: boolean) => void; onSaved: (id: string) => void; onGone: () => void }) {
  const [d, setD] = useState(start), [from, setFrom] = useState(start);
  const [version, setVersion] = useState<'full' | 'short'>('full');
  const [ready, setReady] = useState<string | null>(null);
  const [drag, setDrag] = useState<number | null>(null);
  const online = useOnline(), plan = Object.values(useTable('sleepPlan'))[0], habits = useList('habit', (h) => h.archivedAt === null);
  const dirty = !same(d, from);
  useEffect(() => onDirty(dirty), [dirty, onDirty]);
  // Changed on the phone meanwhile: follow it, unless there are edits here.
  const incoming = JSON.stringify(start);
  useEffect(() => { if (!dirty) { setD(start); setFrom(start); } /* eslint-disable-next-line react-hooks/exhaustive-deps */ }, [incoming]);

  const total = Math.ceil(routineSeconds(d.steps, version) / 60), wake = plan?.wakeMin ?? 420, bed = (wake - (plan?.targetMin ?? 480) + 1440) % 1440;
  const begin = d.trigger === 'afterWake' ? wake + d.triggerMin : d.trigger === 'beforeBed' ? bed - total - d.triggerMin : d.trigger === 'clock' ? d.triggerMin : null;
  const set = (p: Partial<Draft>) => setD({ ...d, ...p });
  const step = (i: number, p: Partial<Step>) => set({ steps: d.steps.map((s, k) => (k === i ? { ...s, ...p } : s)) });
  const shift = (a: number, b: number) => { if (b < 0 || b >= d.steps.length || a === b) return; const l = [...d.steps]; l.splice(b, 0, ...l.splice(a, 1)); set({ steps: l }); };
  const times = useMemo(() => { let t = 0; return d.steps.map((s) => { const at = t; if (version === 'full' || !s.optional) t += version === 'short' ? s.shortSec ?? s.durationSec : s.durationSec; return at; }); }, [d.steps, version]);
  const ok = d.title.trim() && d.steps.length > 0 && d.steps.every((s) => s.title.trim());
  const save = async () => {
    const { steps, ...data } = d;
    const r = await run('routine.save', { ...(id ? { id } : {}), data, steps: steps.map(({ key: _, ...s }) => s) });
    if (r) { setFrom(d); onSaved((r.value as { id: string }).id); }
  };
  const goal = ready ? parseHhmm(ready) : null;

  return (
    <div className="col" style={{ gap: 14, minWidth: 0 }} data-tour="routine.editor">
      <Card>
        <div className="row" style={{ marginBottom: 14 }}>
          <input className="field big grow" aria-label={tr('Name')} placeholder={tr('Name, for example Calm morning')} value={d.title} onChange={(e) => set({ title: e.target.value })} />
          {id && <button type="button" className="btn quiet icon" aria-label={tr('Delete routine')} title={tr('Delete routine')} onClick={() => { void run('entity.delete', { type: 'routine', id }); onGone(); }}><Trash2 size={16} /></button>}
          {dirty && id && <button type="button" className="btn" onClick={() => setD(from)}>{tr('Discard')}</button>}
          <span data-tour="routine.save"><button type="button" className="btn primary" data-tour={ok && dirty ? 'routine.ready' : undefined} disabled={!ok || !dirty || !online} onClick={() => void save()}>{tr('Save')}</button></span>
        </div>
        <div className="four">
          <label className="lab">{tr('Kind')}<select className="field" value={d.kind} onChange={(e) => set({ kind: e.target.value as RoutineKind })}>{([['morning', tr('Morning')], ['evening', tr('Evening')], ['workStart', tr('Start of work')], ['workShutdown', tr('End of work')], ['custom', tr('Other')]] as const).map(([v, l]) => <option key={v} value={v}>{l}</option>)}</select></label>
          <label className="lab">{tr('Starts')}<select className="field" value={d.trigger} onChange={(e) => { const t = e.target.value as RoutineTrigger; set({ trigger: t, triggerMin: t === 'clock' ? 480 : 0 }); }}>{([['afterWake', tr('After waking up')], ['beforeBed', tr('Before bed')], ['clock', tr('At a fixed time')], ['manual', tr('When I start it')]] as const).map(([v, l]) => <option key={v} value={v}>{l}</option>)}</select></label>
          {d.trigger === 'clock' ? <label className="lab">{tr('Time')}<input type="time" className="field" value={hhmm(d.triggerMin)} onChange={(e) => { const v = parseHhmm(e.target.value); if (v !== null) set({ triggerMin: v }); }} /></label>
            : d.trigger !== 'manual' && <label className="lab">{d.trigger === 'afterWake' ? tr('Minutes after waking up') : tr('Minutes left before bed')}<input type="number" min={0} max={600} step={5} className="field" value={d.triggerMin} onChange={(e) => set({ triggerMin: Math.max(0, Math.min(600, Math.round(Number(e.target.value)))) })} /></label>}
          <div className="lab"><span style={{ fontWeight: 600, fontSize: 12.5, color: 'var(--text-muted)' }}>{tr('Days')}</span><div className="days">{[1, 2, 3, 4, 5, 6, 7].map((x) => <button type="button" key={x} aria-pressed={d.days.includes(x)} aria-label={isoWeekday(x)} onClick={() => set({ days: d.days.includes(x) ? d.days.filter((y) => y !== x) : [...d.days, x].sort() })}>{isoWeekday(x).slice(0, 2)}</button>)}</div></div>
        </div>
        <div className="row wrap" style={{ marginTop: 12, gap: 18 }}>
          <label className="row"><input type="checkbox" checked={d.enabled} onChange={(e) => set({ enabled: e.target.checked })} />{tr('In use')}</label>
          <label className="row"><input type="checkbox" checked={d.remind} onChange={(e) => set({ remind: e.target.checked })} />{tr('Remind me on the phone')}</label>
        </div>
      </Card>
      <Card>
        <div className="row wrap" style={{ gap: 14 }}>
          <p className="calc grow num" data-testid="calc" aria-live="polite">
            {begin === null ? tr('{time} from start to finish', { time: duration(total) })
              : d.trigger === 'afterWake' ? tr('Wake at {wake}, ready by {ready}', { wake: hhmm(wake), ready: hhmm(begin + total) })
              : d.trigger === 'beforeBed' ? tr('Start at {start}, in bed at {bed}', { start: hhmm(begin), bed: hhmm(bed) })
              : tr('Start at {start}, done by {ready}', { start: hhmm(begin), ready: hhmm(begin + total) })}
          </p>
          <Seg label={tr('Version')} value={version} onChange={setVersion} options={[['full', tr('Full')], ['short', tr('Short')]]} />
        </div>
        <div className="strip" role="img" aria-label={tr('{time} from start to finish', { time: duration(total) })}>
          {d.steps.map((s, i) => { const sec = version === 'short' ? (s.optional ? 0 : s.shortSec ?? s.durationSec) : s.durationSec; return <i key={s.key} className={cx(i % 2 ? 'b' : 'a', drag === i && 'over')} style={{ flexGrow: sec, display: sec ? undefined : 'none' }} title={`${s.title} ${len(sec)}`}><span className="cut">{s.title}</span></i>; })}
        </div>
        {d.trigger === 'afterWake' && (
          <div className="row wrap muted small" style={{ marginTop: 10 }}>
            <label className="row" data-tour="routine.until">{tr('Be ready by')}<input type="time" className="field auto inline" value={ready ?? hhmm(wake + d.triggerMin + total)} onChange={(e) => setReady(e.target.value)} /></label>
            {goal !== null && <span className="num" data-testid="needed">{tr('means waking up at {time}.', { time: hhmm((goal - total - d.triggerMin + 1440) % 1440) })} {tr('Bedtime would be {time}.', { time: hhmm((goal - total - d.triggerMin - (plan?.targetMin ?? 480) + 2880) % 1440) })}</span>}
          </div>
        )}
        <div className="steps">
          <div className="step head2 faint small"><span /><span>{tr('At')}</span><span>{tr('Step')}</span><span>{tr('Minutes')}</span><span>{tr('Short')}</span><span>{tr('Timer')}</span><span title={tr('Optional steps are left out of the short version')}>{tr('Optional')}</span><span>{tr('Counts for habit')}</span><span /></div>
          {d.steps.map((s, i) => (
            <div key={s.key} className={cx('step', drag === i && 'gone', version === 'short' && s.optional && 'out')} data-testid="step" onDragOver={(e) => { if (drag !== null) { e.preventDefault(); if (drag !== i) { shift(drag, i); setDrag(i); } } }} onDrop={(e) => e.preventDefault()}>
              <span className="handle" draggable aria-hidden onDragStart={(e) => { e.dataTransfer.effectAllowed = 'move'; e.dataTransfer.setData('text/plain', s.title); setDrag(i); }} onDragEnd={() => setDrag(null)}><GripVertical size={15} /></span>
              <span className="faint small num">{begin === null ? `+${duration(times[i]! / 60)}` : hhmm(begin + Math.floor(times[i]! / 60))}</span>
              <input className="field" aria-label={tr('Step {n}', { n: i + 1 })} placeholder={tr('What do you do?')} value={s.title} onChange={(e) => step(i, { title: e.target.value })} onKeyDown={(e) => { if (e.altKey && (e.key === 'ArrowUp' || e.key === 'ArrowDown')) { e.preventDefault(); shift(i, i + (e.key === 'ArrowUp' ? -1 : 1)); } }} />
              <Minutes label={tr('Minutes for {title}', { title: s.title })} sec={s.durationSec} on={(v) => step(i, { durationSec: v ?? 60 })} />
              <Minutes label={tr('Short minutes for {title}', { title: s.title })} sec={s.shortSec} empty on={(v) => step(i, { shortSec: v })} />
              <input type="checkbox" aria-label={tr('Timer for {title}', { title: s.title })} checked={s.hasTimer} onChange={(e) => step(i, { hasTimer: e.target.checked })} />
              <input type="checkbox" aria-label={tr('{title} is optional', { title: s.title })} checked={s.optional} onChange={(e) => step(i, { optional: e.target.checked })} />
              <select className="field" aria-label={tr('Habit for {title}', { title: s.title })} value={s.habitId ?? ''} onChange={(e) => step(i, { habitId: e.target.value || null })}><option value="">–</option>{habits.map((h) => <option key={h.id} value={h.id}>{h.title}</option>)}</select>
              <span className="row" style={{ gap: 0 }}>
                <button type="button" className="btn quiet icon small" aria-label={tr('Move {title} up', { title: s.title })} disabled={i === 0} onClick={() => shift(i, i - 1)}><ArrowUp size={14} /></button>
                <button type="button" className="btn quiet icon small" aria-label={tr('Move {title} down', { title: s.title })} disabled={i === d.steps.length - 1} onClick={() => shift(i, i + 1)}><ArrowDown size={14} /></button>
                <button type="button" className="btn quiet icon small" aria-label={tr('Remove {title}', { title: s.title })} onClick={() => set({ steps: d.steps.filter((_, k) => k !== i) })}><Trash2 size={14} /></button>
              </span>
            </div>
          ))}
        </div>
        <button type="button" className="btn" style={{ marginTop: 10 }} onClick={() => set({ steps: [...d.steps, { key: key(), title: '', durationSec: 300, shortSec: null, hasTimer: true, optional: false, habitId: null }] })}><Plus size={16} />{tr('Add a step')}</button>
      </Card>
    </div>
  );
}

function Minutes({ label, sec, empty, on }: { label: string; sec: number | null; empty?: boolean; on: (sec: number | null) => void }) {
  const shown = sec === null ? '' : String(Math.round((sec / 60) * 10) / 10);
  const [v, setV] = useState(shown);
  useEffect(() => { setV((x) => (x !== '' && Number(x) === Number(shown) && shown !== '' ? x : shown)); }, [shown]);
  return <input type="number" min={0} max={240} step={1} className="field num" aria-label={label} placeholder={empty ? tr('same') : undefined} value={v}
    onChange={(e) => { setV(e.target.value); const m = Number(e.target.value); if (e.target.value === '') { if (empty) on(null); } else if (m > 0 || (empty && m === 0)) on(Math.min(14400, Math.max(empty && m === 0 ? 0 : 5, Math.round(m * 60)))); }} onBlur={() => setV(shown)} />;
}
