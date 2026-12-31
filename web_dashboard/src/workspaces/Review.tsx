import { DndContext, DragOverlay, PointerSensor, useDraggable, useDroppable, useSensor, useSensors } from '@dnd-kit/core';
import { keepPreviousData, useQuery } from '@tanstack/react-query';
import { ChevronLeft, ChevronRight, EyeOff, Trophy } from 'lucide-react';
import { useState } from 'react';
import { get, type Insights } from '../api/client';
import { run, useApp, useList, useOnline, useTable, useToday } from '../api/store';
import type { Task } from '../api/types.gen';
import { msg, tr } from '../i18n';
import { addDays, dayMini, dayShort, diffDays, duration, range, weekdayName, weekStart } from '../lib/day';
import { isOpen, minutesOf } from '../lib/plan';
import { setUi } from '../shell/nav';
import { Card, cx, Empty, Seg, TextInput } from '../ui';
import { show, ticks } from './Insights';
import { useDays } from './Planner';

interface Period { from: string; to: string; sums: Record<string, number>; before: Record<string, number> | null; sleepHours: number | null; areas: Record<string, number>; reclaimedMin: number; wins: string[] }
const lastDay = (first: string) => addDays(new Date(Date.UTC(Number(first.slice(0, 4)), Number(first.slice(5, 7)), 1)).toISOString().slice(0, 10), -1);
const monthOf = (d: string) => `${d.slice(0, 7)}-01`;

export function ReviewWorkshop() {
  const today = useToday();
  // Until Wednesday the week that just ended is the one worth looking at.
  const [mode, setMode] = useState<'week' | 'month'>('week'), [at, setAt] = useState(() => addDays(today, -3));
  const from = mode === 'week' ? weekStart(at) : monthOf(at), to = mode === 'week' ? addDays(from, 6) : lastDay(from);
  const step = (n: number) => setAt(mode === 'week' ? addDays(from, 7 * n) : n > 0 ? addDays(to, 1) : addDays(from, -1));
  const p = useQuery({ queryKey: ['review', from, to], queryFn: () => get<Period>(`review?from=${from}&to=${to}`), placeholderData: keepPreviousData });
  const s = useQuery({ queryKey: ['insights', from, to], queryFn: () => get<Insights>(`insights?from=${from}&to=${to}`), placeholderData: keepPreviousData }).data;
  const name = mode === 'week' ? `${dayMini(from)} – ${dayMini(to)}` : new Intl.DateTimeFormat(undefined, { month: 'long', year: 'numeric', timeZone: 'UTC' }).format(new Date(`${from}T00:00:00Z`));
  const wins = [...new Set(p.data?.wins ?? [])];
  return (
    <div className="workshop">
      <div className="col" style={{ gap: 14 }}>
        <div className="row wrap">
          <Seg label={tr('Period')} value={mode} onChange={(m) => { setMode(m); setAt(addDays(today, -3)); }} options={[['week', tr('Week')], ['month', tr('Month')]]} />
          <button type="button" className="btn quiet icon" aria-label={tr('Earlier')} onClick={() => step(-1)}><ChevronLeft size={17} /></button><span className="strong num" data-testid="period">{name}</span><button type="button" className="btn quiet icon" aria-label={tr('Later')} disabled={to >= today} onClick={() => step(1)}><ChevronRight size={17} /></button>
        </div>
        {!p.data ? <Card><Empty title={p.isError ? tr('The phone has these numbers') : tr('Loading')} text={p.isError ? tr('Open Apogee to see them.') : undefined} /></Card> : <Numbers p={p.data} s={s} from={from} to={to} today={today} />}
      </div>
      <div className="col" style={{ gap: 14 }}>{mode === 'week' ? <Reflect key={from} week={from} wins={wins} /> : <Month from={from} to={to} wins={wins} />}</div>
      <NextWeek first={mode === 'week' ? [addDays(from, 7), weekStart(today)].sort().at(-1)! : weekStart(addDays(today, 6))} />
    </div>
  );
}

function Numbers({ p, s, from, to, today }: { p: Period; s?: Insights; from: string; to: string; today: string }) {
  const areas = useTable('area'), top = Object.entries(p.areas).filter(([, v]) => v > 0).sort((a, b) => b[1] - a[1]).slice(0, 6), max = top[0]?.[1] ?? 1;
  const tiles = (['priorities', 'tasks', 'focus', 'habits', 'reading', 'movement'] as const).filter((k) => p.sums[k] || p.before?.[k]);
  const label = (k: string) => msg(s?.measures[k]) || k;
  return (
    <>
      <Card title={tr('Numbers')} testId="numbers">
        {!tiles.length && <Empty title={tr('Nothing recorded in this time')} />}
        <div className="tiles">
          {tiles.map((k) => { const v = p.sums[k] ?? 0, b = p.before?.[k]; return <div key={k} className="stat"><b className="num">{show(k, v)}</b><span>{label(k)}</span>{b !== undefined && <span className="faint">{tr('before: {v}', { v: show(k, b) })}</span>}</div>; })}
          {p.sleepHours !== null && <div className="stat"><b className="num">{duration(p.sleepHours * 60)}</b><span>{tr('Sleep per night')}</span></div>}
          {p.reclaimedMin > 0 && <div className="stat"><b className="num">≈ {duration(p.reclaimedMin)}</b><span>{tr('Won back')}</span></div>}
        </div>
      </Card>
      {s && <Card title={tr('Day by day')}><Columns title={label('tasks')} measure="tasks" values={s.series.tasks ?? {}} from={from} to={to} today={today} /><Columns title={label('focus')} measure="focus" values={s.series.focus ?? {}} from={from} to={to} today={today} />{Object.keys(s.series.sleep ?? {}).length > 0 && <Columns title={label('sleep')} measure="sleep" values={s.series.sleep ?? {}} from={from} to={to} today={today} />}</Card>}
      {top.length > 0 && <Card title={tr('Where your time went')}><div className="areas">{top.map(([id, v]) => <div key={id}><span className="cut">{areas[id]?.name ?? tr('Without area')}</span><span className="track"><i style={{ width: `${(v / max) * 100}%` }} /></span><span className="num muted">{duration(v)}</span></div>)}</div></Card>}
    </>
  );
}

/** Small columns, one per day, each with its value on hover and for screen readers. */
function Columns({ title, measure, values, from, to, today }: { title: string; measure: string; values: Record<string, number>; from: string; to: string; today: string }) {
  const days = range(from, diffDays(from, to) + 1), top = ticks(Math.max(1, ...days.map((d) => values[d] ?? 0)), measure === 'focus').at(-1)!, [over, setOver] = useState<string | null>(null), week = days.length <= 7;
  const text = (d: string) => (values[d] === undefined ? tr('not measured') : show(measure, values[d]!));
  return (
    <figure className="columns">
      <figcaption className="row"><span className="small strong grow">{title}</span><span className="small muted num">{over ? `${dayShort(over)}: ${text(over)}` : ''}</span></figcaption>
      <div className="plot" onMouseLeave={() => setOver(null)}>{days.map((d) => <span key={d} className={cx(d > today && 'later')} onMouseEnter={() => setOver(d)} role="img" aria-label={`${dayShort(d)}: ${text(d)}`}><i style={{ height: `${((values[d] ?? 0) / top) * 100}%` }} />{week && <em className="num">{values[d] ? (measure === 'tasks' ? values[d] : show(measure, values[d]!)) : ''}</em>}</span>)}</div>
      <div className="names faint">{days.map((d, i) => <span key={d}>{week ? weekdayName(d) : i % 7 === 0 ? Number(d.slice(8)) : ''}</span>)}</div>
    </figure>
  );
}

function Reflect({ week, wins }: { week: string; wins: string[] }) {
  const online = useOnline(), open = useApp((s) => s.phone?.notesVisible), r = Object.values(useTable('review')).find((x) => x.weekStart === week);
  const save = (patch: Record<string, unknown>) => void run('review.save', { weekStart: week, complete: false, ...patch }, { toast: false });
  const area = (k: 'wins' | 'misses' | 'change', label: string, hint: string) => <label className="lab">{label}<TextInput multiline label={label} value={r?.[k] ?? ''} placeholder={hint} onSave={(v) => save({ [k]: v })} /></label>;
  const add = (w: string) => save({ wins: [r?.wins, w].filter(Boolean).join('\n') });
  return (
    <Card title={tr('Look back')} testId="reflect" action={r?.completedAt ? <span className="chip good">{tr('Finished')}</span> : undefined}>
      <fieldset disabled={!online} className="col" style={{ gap: 14 }}>
        {open ? (
          <>
            {wins.length > 0 && <div><div className="row wrap" style={{ gap: 6 }}>{wins.filter((w) => !r?.wins?.includes(w)).map((w) => <button type="button" key={w} className="chip good" onClick={() => add(w)} title={tr('Add to your wins')}>+ <span className="cut" style={{ maxWidth: 220 }}>{w}</span></button>)}</div></div>}
            {area('wins', tr('Wins'), tr('Small things count.'))}{area('misses', tr('Misses'), tr('This is information, not a verdict.'))}{area('change', tr('One thing to change'), tr('Small enough to start on Monday.'))}
          </>
        ) : (
          <>
            {wins.length > 0 && <Wins wins={wins} />}
            <div className="problem hidden"><EyeOff size={16} /><span>{tr('Your notes stay on the phone. To write them here, allow Notes and journal on the phone, in Mission Control.')}</span></div>
          </>
        )}
        <label className="lab">{tr('Next week is about')}<TextInput label={tr('Next week is about')} value={r?.nextFocus ?? ''} placeholder={tr('One sentence is enough')} onSave={(v) => save({ nextFocus: v })} /></label>
        <button type="button" className="btn primary" disabled={!!r?.completedAt || !(r?.nextFocus || r?.wins || r?.change)} onClick={() => save({ complete: true, nextFocus: r?.nextFocus, ...(open ? { wins: r?.wins, misses: r?.misses, change: r?.change } : {}) })}>{r?.completedAt ? tr('Review finished') : tr('Finish the Reset')}</button>
      </fieldset>
    </Card>
  );
}
const Wins = ({ wins }: { wins: string[] }) => <div>{wins.map((w) => <div key={w} className="li"><Trophy size={15} style={{ color: 'var(--success-text)' }} /><span>{w}</span></div>)}</div>;

function Month({ from, to, wins }: { from: string; to: string; wins: string[] }) {
  const reviews = Object.values(useTable('review')).filter((r) => r.weekStart >= from && r.weekStart <= to).sort((a, b) => a.weekStart.localeCompare(b.weekStart));
  return (
    <>
      <Card title={tr('Reached this month')}>{wins.length ? <Wins wins={wins} /> : <Empty title={tr('Nothing finished yet that you had chosen')} />}</Card>
      <Card title={tr('What the weeks were about')}>
        {!reviews.length && <Empty title={tr('No Weekly Reset in this month')} />}
        {reviews.map((r) => <div key={r.id} style={{ marginBottom: 12 }}><div className="faint small num">{tr('Week of {day}', { day: dayMini(r.weekStart) })}</div><div>{r.nextFocus || tr('Nothing written down')}</div>{r.change && <div className="muted small">{tr('Changed: {what}', { what: r.change })}</div>}</div>)}
      </Card>
    </>
  );
}

function NextWeek({ first }: { first: string }) {
  const today = useToday(), days = range(first, 7), plans = useDays(first, days[6]!).data, [drag, setDrag] = useState<string | null>(null);
  const tasks = useList('task', isOpen), goals = useList('goal', (g) => g.status === 'active'), projects = useTable('project');
  const sensors = useSensors(useSensor(PointerSensor, { activationConstraint: { distance: 4 } }));
  const waiting = tasks.filter((t) => t.status !== 'someday' && (!t.scheduledDay || t.scheduledDay < (first > today ? first : today))).sort((a, b) => b.priority - a.priority || (a.dueDay ?? '9').localeCompare(b.dueDay ?? '9'));
  const quiet = goals.filter((g) => !tasks.some((t) => t.scheduledDay && t.scheduledDay >= first && t.scheduledDay <= days[6]! && (t.goalId === g.id || projects[t.projectId ?? '']?.goalId === g.id)));
  return (
    <DndContext sensors={sensors} onDragStart={(e) => setDrag(String(e.active.id))} onDragCancel={() => setDrag(null)} onDragEnd={(e) => { setDrag(null); if (e.over) void run('task.schedule', { id: String(e.active.id), day: e.over.id === 'wait' ? null : String(e.over.id), keepTime: true }, { toast: false }); }}>
      <Card title={tr('Week of {day}', { day: dayMini(first) })} testId="next-week">
        {days.map((d) => { const c = plans?.find((x) => x.day === d)?.capacity; return <Slot key={d} id={d} off={d < today} title={dayShort(d)} side={c && d >= today ? (c.overMin > 0 ? <span className="warntext small num">{tr('{time} too much', { time: duration(c.overMin) })}</span> : <span className="faint small num">{tr('{time} free', { time: duration(Math.max(0, c.freeMin - c.plannedMin)) })}</span>) : null} tasks={tasks.filter((t) => t.scheduledDay === d)} />; })}
        {quiet.length > 0 && <p className="muted small" style={{ marginTop: 10 }}>{tr('Nothing planned yet for: {goals}', { goals: quiet.map((g) => g.title).join(', ') })}</p>}
      </Card>
      <Card title={tr('Still open')} action={<span className="faint small num">{waiting.length}</span>}><Slot id="wait" title="" tasks={waiting.slice(0, 40)} empty={tr('Everything has a day.')} /></Card>
      <DragOverlay dropAnimation={null}>{drag && <div className="chipdrag cut">{tasks.find((t) => t.id === drag)?.title}</div>}</DragOverlay>
    </DndContext>
  );
}
function Slot({ id, title, side, tasks, empty, off }: { id: string; title: string; side?: React.ReactNode; tasks: Task[]; empty?: string; off?: boolean }) {
  const { setNodeRef, isOver } = useDroppable({ id, disabled: off });
  return <div ref={setNodeRef} className={cx('dayslot', isOver && 'over', off && 'gone')} data-testid={`plan-${id}`}>{title && <div className="row between"><span className="strong small">{title}</span>{side}</div>}{tasks.map((t) => <Chip key={t.id} t={t} />)}{!tasks.length && empty && <p className="faint small">{empty}</p>}</div>;
}
function Chip({ t }: { t: Task }) {
  const { setNodeRef, listeners, attributes, isDragging } = useDraggable({ id: t.id });
  return <button type="button" ref={setNodeRef} {...listeners} {...attributes} className={cx('ut row', isDragging && 'gone')} onClick={() => setUi({ task: t.id })}><span className="grow cut">{t.title}</span><span className="faint small num">{duration(minutesOf(t))}</span></button>;
}
