import { DndContext, DragOverlay, PointerSensor, useDraggable, useSensor, useSensors, type DragEndEvent, type DragStartEvent } from '@dnd-kit/core';
import { keepPreviousData, useQuery } from '@tanstack/react-query';
import { ChevronLeft, ChevronRight, Crown, Lock, Mountain, Repeat, Search, Wand2 } from 'lucide-react';
import { memo, useEffect, useLayoutEffect, useMemo, useRef, useState } from 'react';
import { get, post, type DayPlan, type PlanPreview } from '../api/client';
import { run, toast, useApp, useList, useOnline, useTable, useToday } from '../api/store';
import type { BlockKind, Task, TimeBlock } from '../api/types.gen';
import { msg, tr } from '../i18n';
import { addDays, dayMini, dayNumber, dayShort, duration, hhmm, parseHhmm, range, weekdayName, weekStart } from '../lib/day';
import { isFrog, isOpen, isRock, lanes, minutesOf, snap } from '../lib/plan';
import { setUi, useIntent } from '../shell/nav';
import { Bar, cx, Dialog, Empty, Seg } from '../ui';

/** Pixels per minute. */
const PX = 0.85;
type Item = { key: string; kind: 'task' | 'block' | 'routine' | 'new'; id: string; title: string; start: number; end: number; color: number; done: boolean; locked: boolean; note?: string };
type Drag = { kind: 'task' | 'block'; id: string; title: string; minutes: number; locked: boolean };
type Ghost = { day: string; start: number | null; minutes: number } | null;
type Edit = { day: string; start: number; end: number; block?: TimeBlock };

export const useDays = (from: string, to: string) => useQuery({ queryKey: ['days', from, to], queryFn: () => get<{ days: DayPlan[] }>(`days?from=${from}&to=${to}`).then((r) => r.days), placeholderData: keepPreviousData });

export function Planner() {
  const today = useToday(), online = useOnline();
  const [from, setFrom] = useState(() => weekStart(today));
  const days = useMemo(() => range(from, 7), [from]);
  const plans = useDays(from, days[6]!).data;
  const planOf = useMemo(() => Object.fromEntries((plans ?? []).map((d) => [d.day, d])), [plans]);
  const tasks = useTable('task'), projects = useTable('project'), areas = useTable('area');
  const blocks = useList('timeBlock', (b) => b.day >= from && b.day <= days[6]!, [from]);
  const [preview, setPreview] = useState<PlanPreview | null>(null);
  const [skip, setSkip] = useState<Set<string>>(new Set());
  const [sel, setSel] = useState<string | null>(null);
  const [drag, setDrag] = useState<Drag | null>(null);
  const [ghost, setGhost] = useState<Ghost>(null);
  const [edit, setEdit] = useState<Edit | null>(null);
  const [busy, setBusy] = useState(false);
  const grid = useRef<HTMLDivElement>(null), at = useRef({ x: 0, y: 0, grab: 0, alt: false });

  const colorOf = (t: Task) => areas[t.areaId ?? projects[t.projectId ?? '']?.areaId ?? '']?.color ?? 0;
  const items = useMemo(() => {
    const by: Record<string, Item[]> = Object.fromEntries(days.map((d) => [d, []]));
    for (const t of Object.values(tasks)) {
      if (t.scheduledDay && by[t.scheduledDay] && t.scheduledMin !== null && t.status !== 'dropped') by[t.scheduledDay]!.push({ key: `task:${t.id}`, kind: 'task', id: t.id, title: t.title, start: t.scheduledMin, end: t.scheduledMin + minutesOf(t), color: colorOf(t), done: t.status === 'done', locked: t.locked });
    }
    for (const b of blocks) by[b.day]?.push({ key: `block:${b.id}`, kind: 'block', id: b.id, title: b.title, start: b.startMin, end: b.endMin, color: b.color ?? 0, done: false, locked: b.locked });
    for (const p of plans ?? []) {
      for (const s of p.slots.filter((x) => x.kind === 'routine')) {
        // What runs past midnight belongs to the next column.
        if (s.start < 1440) by[p.day]?.push({ key: `routine:${s.id}:${p.day}`, kind: 'routine', id: s.id, title: s.title, start: s.start, end: Math.min(1440, s.end), color: 0, done: false, locked: true });
        else by[addDays(p.day, 1)]?.push({ key: `routine:${s.id}:${p.day}`, kind: 'routine', id: s.id, title: s.title, start: s.start - 1440, end: s.end - 1440, color: 0, done: false, locked: true });
      }
    }
    return by;
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [tasks, blocks, plans, days, areas, projects]);

  // Open where the day begins.
  const loaded = !!plans;
  useLayoutEffect(() => {
    const wake = Math.min(...(plans ?? []).map((p) => p.window.start));
    if (loaded && Number.isFinite(wake)) grid.current?.scrollTo({ top: Math.max(0, wake - 45) * PX });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [loaded]);

  // ---- moving things ----
  const locate = (minutes: number): Ghost => {
    const zone = document.elementsFromPoint(at.current.x, at.current.y).map((e) => (e as HTMLElement).closest<HTMLElement>('[data-drop]')).find(Boolean);
    if (!zone) return null;
    const day = zone.dataset.day ?? '';
    if (zone.dataset.drop !== 'time') return { day, start: null, minutes };
    const start = snap((at.current.y - at.current.grab - zone.getBoundingClientRect().top) / PX);
    return { day, start: Math.max(0, Math.min(1440 - 15, start)), minutes };
  };
  useEffect(() => {
    if (!drag) return;
    const move = (e: PointerEvent) => {
      at.current = { ...at.current, x: e.clientX, y: e.clientY, alt: e.altKey };
      setGhost(locate(drag.minutes));
    };
    window.addEventListener('pointermove', move);
    return () => window.removeEventListener('pointermove', move);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [drag]);
  const began = (e: DragStartEvent) => {
    const p = e.activatorEvent as PointerEvent, box = (p.target as HTMLElement).closest<HTMLElement>('.slot')?.getBoundingClientRect();
    at.current = { x: p.clientX, y: p.clientY, grab: box ? p.clientY - box.top : 12, alt: p.altKey };
    setDrag(e.active.data.current as Drag);
  };
  const ended = (_: DragEndEvent) => {
    const d = drag, g = d && locate(d.minutes);
    setDrag(null);
    setGhost(null);
    if (d && g) move(d, g, at.current.alt);
  };
  const move = (d: Drag, g: NonNullable<Ghost>, copy: boolean) => {
    if (d.kind === 'task') {
      if (copy) return void run('task.duplicate', { id: d.id, day: g.day || null, min: g.start });
      if (d.locked) return toast(tr('This task is locked. Press L to unlock it.'));
      const t = tasks[d.id];
      if (t && (t.scheduledDay ?? '') === g.day && t.scheduledMin === g.start) return;
      return void run('task.schedule', { id: d.id, day: g.day || null, min: g.start });
    }
    if (!g.day || g.start === null) return;
    const b = blocks.find((x) => x.id === d.id);
    if (!b) return;
    const end = Math.min(1440, g.start + d.minutes);
    if (copy) return void run('entity.create', { type: 'timeBlock', data: { day: g.day, startMin: g.start, endMin: end, title: b.title, kind: b.kind, color: b.color } });
    if (d.locked) return toast(tr('This block is locked. Press L to unlock it.'));
    void run('entity.update', { type: 'timeBlock', id: d.id, patch: { day: g.day, startMin: g.start, endMin: end } });
  };
  const resize = (i: Item, minutes: number) => {
    if (i.kind === 'task') void run('entity.update', { type: 'task', id: i.id, patch: { estimateMin: minutes } });
    else void run('entity.update', { type: 'timeBlock', id: i.id, patch: { endMin: Math.min(1440, i.start + minutes) } });
  };

  // ---- keyboard: everything the mouse can do ----
  const keys = (e: React.KeyboardEvent, i: Item, day: string) => {
    if (i.kind === 'routine' || e.metaKey || e.ctrlKey) return;
    const d: Drag = { kind: i.kind as 'task' | 'block', id: i.id, title: i.title, minutes: i.end - i.start, locked: i.locked };
    const go = (dd: number, start: number, copy = false) => move(d, { day: addDays(day, dd), start: Math.max(0, Math.min(1425, start)), minutes: d.minutes }, copy);
    const k = e.key;
    if (e.shiftKey && k === 'ArrowDown') resize(i, d.minutes + 15);
    else if (e.shiftKey && k === 'ArrowUp') resize(i, Math.max(15, d.minutes - 15));
    else if (k === 'ArrowDown') go(0, i.start + 15);
    else if (k === 'ArrowUp') go(0, i.start - 15);
    else if (k === 'ArrowRight') go(1, i.start);
    else if (k === 'ArrowLeft') go(-1, i.start);
    else if (k === 'd') go(0, i.end, true);
    else if (k === 'l') void run('entity.update', { type: i.kind === 'task' ? 'task' : 'timeBlock', id: i.id, patch: { locked: !i.locked } });
    else if (k === 'x' && i.kind === 'task') void run(i.done ? 'task.reopen' : 'task.complete', { id: i.id });
    else if (k === 'Enter') open(i, day);
    else if (k === 'Backspace' || k === 'Delete') void (i.kind === 'task' ? run('task.schedule', { id: i.id, day: null, min: null }) : run('entity.delete', { type: 'timeBlock', id: i.id }));
    else return;
    e.preventDefault();
    e.stopPropagation();
  };
  const open = (i: Item, day: string) => {
    if (i.kind === 'task') setUi({ task: i.id });
    else if (i.kind === 'block') { const b = blocks.find((x) => x.id === i.id); if (b) setEdit({ day, start: b.startMin, end: b.endMin, block: b }); }
  };

  // ---- automatic plan ----
  const auto = async () => {
    setBusy(true);
    try {
      const start = from < today ? today : from;
      if (days[6]! < today) return toast(tr('This week is over. Choose the current week or a later one.'));
      const p = await post<PlanPreview>('autoplan', { from: start, to: days[6] });
      if (!p.placed.length && !Object.keys(p.unplaced).length) return toast(tr('Nothing to place. Every sorted task has a time, and the inbox waits until you sort it.'));
      setSkip(new Set());
      setPreview(p);
    } catch (e) {
      toast(tr((e as Error).message), { tone: 'error' });
    } finally {
      setBusy(false);
    }
  };
  useIntent('autoplan', () => void auto());
  const chosen = preview?.placed.filter((p) => !skip.has(p.taskId)) ?? [];
  const apply = async () => {
    const r = await run('plan.apply', { placements: chosen });
    if (r || !online) setPreview(null);
  };
  const shift = (n: number) => { setFrom(addDays(from, 7 * n)); setPreview(null); };

  return (
    <DndContext sensors={useSensors(useSensor(PointerSensor, { activationConstraint: { distance: 5 } }))} onDragStart={began} onDragEnd={ended} onDragCancel={() => { setDrag(null); setGhost(null); }}>
      <div className="planner">
        {preview ? (
          <aside className="side" aria-label={tr('Suggested plan')} data-testid="preview" data-tour="plan.preview">
            <h2>{tr('Suggested plan')}</h2>
            <p className="muted small">{tr('Your plan is on the left of each day, the suggestion on the right. Nothing changes until you apply it.')}</p>
            <div className="scroll">
              {preview.placed.map((p) => (
                <label key={p.taskId} className="li first">
                  <input type="checkbox" checked={!skip.has(p.taskId)} onChange={() => { const s = new Set(skip); if (!s.delete(p.taskId)) s.add(p.taskId); setSkip(s); }} />
                  <span className="grow"><span className="strong">{tasks[p.taskId]?.title}</span><br /><span className="muted small num">{dayShort(p.day)}, {hhmm(p.start)}</span><br /><span className="faint small">{msg(p.reason)}</span></span>
                </label>
              ))}
              {Object.keys(preview.unplaced).length > 0 && <h3 className="muted" style={{ margin: '14px 0 4px' }}>{tr('No room for')}</h3>}
              {Object.entries(preview.unplaced).map(([id, why]) => <div key={id} className="li first"><span className="grow">{tasks[id]?.title}<br /><span className="faint small">{msg(why)}</span></span></div>)}
            </div>
            <div className="row"><button type="button" className="btn grow" onClick={() => setPreview(null)}>{tr('Cancel')}</button><button type="button" className="btn primary grow" disabled={!chosen.length} onClick={() => void apply()} data-tour="plan.accept">{tr('Apply {n}', { n: chosen.length })}</button></div>
          </aside>
        ) : <Backlog over={ghost?.day === '' && drag !== null} from={from} to={days[6]!} />}
        <div className="week" data-tour="plan.week">
          <div className="row weekbar">
            <button type="button" className="btn quiet icon" aria-label={tr('Week before')} onClick={() => shift(-1)}><ChevronLeft size={18} /></button>
            <button type="button" className="btn" onClick={() => { setFrom(weekStart(today)); setPreview(null); }}>{tr('This week')}</button>
            <button type="button" className="btn quiet icon" aria-label={tr('Week after')} onClick={() => shift(1)}><ChevronRight size={18} /></button>
            <h2 className="grow">{dayMini(from)} – {dayMini(days[6]!)}</h2>
            <span className="faint small">{tr('Hold Alt while dragging to copy')}</span>
            <button type="button" className="btn" data-tour="plan.auto" disabled={!online || busy} onClick={() => void auto()}><Wand2 size={16} />{tr('Auto-plan')}</button>
          </div>
          <div className="heads">
            <span />
            {days.map((d) => <Head key={d} day={d} today={today} plan={planOf[d]} extra={ghost?.day === d && drag && tasks[drag.id]?.scheduledDay !== d && drag.kind === 'task' ? drag.minutes : 0} over={ghost?.day === d && ghost.start === null} />)}
          </div>
          <div className="gridwrap" ref={grid}>
            <div className="hours" style={{ height: 1440 * PX }}>{Array.from({ length: 23 }, (_, h) => <span key={h} style={{ top: (h + 1) * 60 * PX }}>{hhmm((h + 1) * 60)}</span>)}</div>
            {days.map((d) => (
              <Column key={d} day={d} today={today} plan={planOf[d]} before={planOf[addDays(d, -1)]} items={items[d]!} sel={sel} dragging={drag?.id} ghost={ghost?.day === d ? ghost : null}
                proposals={preview ? chosen.filter((p) => p.day === d).map((p) => ({ key: `new:${p.taskId}`, kind: 'new', id: p.taskId, title: tasks[p.taskId]?.title ?? '', start: p.start, end: p.end, color: tasks[p.taskId] ? colorOf(tasks[p.taskId]!) : 0, done: false, locked: true, note: msg(p.reason) })) : null}
                onSelect={setSel} onKey={keys} onOpen={open} onResize={resize} onCreate={(start) => setEdit({ day: d, start, end: Math.min(1440, start + 30) })} />
            ))}
          </div>
        </div>
      </div>
      <DragOverlay dropAnimation={null}>{drag && <div className="chipdrag">{drag.title}<span className="faint small num"> {ghost?.start != null ? hhmm(ghost.start) : duration(drag.minutes)}</span></div>}</DragOverlay>
      {edit && <EditSlot e={edit} onClose={() => setEdit(null)} />}
    </DndContext>
  );
}

/** Weeks are planned from here. Search and sort stay simple, the workbench has the rest. */
function Backlog({ over, from, to }: { over: boolean; from: string; to: string }) {
  const today = useToday();
  const [q, setQ] = useState('');
  const [sort, setSort] = useState<'due' | 'priority'>('due');
  const list = useList('task', (t) => isOpen(t) && t.status !== 'someday' && (t.scheduledDay === null || (t.scheduledDay < today)), [today]);
  const shown = list.filter((t) => t.title.toLowerCase().includes(q.trim().toLowerCase()));
  shown.sort((a, b) => sort === 'priority' ? b.priority - a.priority || (a.dueDay ?? '9').localeCompare(b.dueDay ?? '9') : (a.dueDay ?? '9').localeCompare(b.dueDay ?? '9') || b.priority - a.priority);
  // Big rocks first: what moves a goal gets its place before the small things fill the week.
  const goals = useTable('goal'), projects = useTable('project'), active = new Set(Object.values(goals).filter((g) => g.status === 'active').map((g) => g.id));
  const rock = (t: Task) => isRock(t, active, (p) => projects[p]?.goalId), rocks = shown.filter(rock), rest = shown.filter((t) => !rock(t));
  const placed = useList('task', (t) => t.scheduledDay !== null && t.scheduledDay >= from && t.scheduledDay <= to && (t.status === 'done' || t.scheduledDay >= today) && t.status !== 'dropped', [from, to, today]).filter(rock).length;
  const total = placed + list.filter(rock).length;
  return (
    <aside className={cx('side', over && 'over')} data-drop="backlog" data-day="" aria-label={tr('Backlog')} data-testid="backlog" data-tour="plan.list">
      <div className="row between"><h2>{tr('Backlog')}</h2><span className="faint small num">{list.length}</span></div>
      <div className="searchbox"><Search size={15} /><input className="field" aria-label={tr('Search the backlog')} placeholder={tr('Search')} value={q} onChange={(e) => setQ(e.target.value)} /></div>
      <Seg label={tr('Sort by')} value={sort} onChange={setSort} options={[['due', tr('Due')], ['priority', tr('Priority')]]} />
      <div className="scroll">
        {total > 0 && <section className="rocks" data-tour="plan.rocks" data-testid="rocks" aria-label={tr('Big rocks')}>
          <div className="row"><Mountain size={16} /><h3 className="grow">{tr('Big rocks')}</h3><span className="faint small num">{tr('{a} of {b} placed', { a: placed, b: total })}</span></div>
          <Bar value={placed / total} label={tr('Big rocks')} tone="primary" />
          <p className="faint small">{rocks.length ? tr('Place these first. The small things find room around them.') : tr('All placed. Now the small things.')}</p>
          {rocks.slice(0, 50).map((t) => <BacklogCard key={t.id} t={t} today={today} goal={goals[t.goalId ?? projects[t.projectId ?? '']?.goalId ?? '']?.title} />)}
        </section>}
        {total > 0 && rest.length > 0 && <h3 className="muted" style={{ margin: '14px 0 7px' }}>{tr('Everything else')}</h3>}
        {rest.slice(0, 200).map((t) => <BacklogCard key={t.id} t={t} today={today} />)}
        {!shown.length && <Empty title={q ? tr('Nothing found') : tr('Everything has a day')} text={q ? undefined : tr('Press N to add a task, or drag one here to unplan it.')} />}
        {(rest.length > 200 || rocks.length > 50) && <p className="faint small">{tr('{n} more. Search to find them.', { n: Math.max(0, rest.length - 200) + Math.max(0, rocks.length - 50) })}</p>}
      </div>
    </aside>
  );
}

function useTaskDrag(t: Task) {
  return useDraggable({ id: `task:${t.id}`, data: { kind: 'task', id: t.id, title: t.title, minutes: minutesOf(t), locked: t.locked } satisfies Drag });
}
function BacklogCard({ t, today, goal }: { t: Task; today: string; goal?: string }) {
  const { setNodeRef, listeners, isDragging } = useTaskDrag(t);
  const late = t.dueDay !== null && t.dueDay < today;
  return (
    <button type="button" ref={setNodeRef} {...listeners} className={cx('pcard', isDragging && 'gone')} onClick={() => setUi({ task: t.id })} onKeyDown={(e) => { if (e.key === 't') { e.preventDefault(); void run('task.schedule', { id: t.id, day: today, min: null }); } }}>
      <span className="strong">{isFrog(t, today) && <Crown size={13} className="hot" aria-label={tr('Frog')} />}{t.title}</span>
      {goal && <span className="faint small cut">{goal}</span>}
      <span className="row faint small num">{duration(minutesOf(t))}{t.priority > 0 && <span className={t.priority === 3 ? 'chip hot' : 'chip'}>{'!'.repeat(t.priority)}</span>}{t.dueDay && <span className={late ? 'chip bad' : undefined}>{tr('Due {day}', { day: dayMini(t.dueDay) })}</span>}{t.scheduledDay && <span className="chip warn">{tr('From {day}', { day: dayMini(t.scheduledDay) })}</span>}</span>
    </button>
  );
}

/** Day name, how full it is, and what has a day but no time yet. */
function Head(p: { day: string; today: string; plan?: DayPlan; extra: number; over: boolean }) {
  const pending = useApp((s) => s.pending.length), online = useOnline();
  const untimed = useList('task', (t) => t.scheduledDay === p.day && t.scheduledMin === null && t.status !== 'dropped', [p.day]);
  const all = useList('task', (t) => t.scheduledDay === p.day && isOpen(t), [p.day]);
  // The phone knows how long things really take. While it is away, plain estimates have to do.
  const planned = (online && !pending && p.plan ? p.plan.capacity.plannedMin : all.reduce((n, t) => n + minutesOf(t), 0)) + p.extra;
  const free = p.plan?.capacity.freeMin ?? 0, over = planned > free;
  const label = p.day < p.today ? (all.length ? tr('{n, plural, one{# open} other{# open}}', { n: all.length }) : '') : over ? tr('{time} over', { time: duration(planned - free) }) : tr('{time} free', { time: duration(free - planned) });
  return (
    <div className={cx('head', p.day === p.today && 'now')} data-testid={`head-${p.day}`}>
      <div className="row between"><span className="strong">{weekdayName(p.day)} <span className="num">{dayNumber(p.day)}</span></span><span className={cx('small num', over && p.day >= p.today ? 'warntext' : 'faint')}>{p.plan ? label : ''}</span></div>
      <div className={cx('cap', over && 'over')} role="img" aria-label={`${dayShort(p.day)}: ${tr('{planned} planned, {free} free time', { planned: duration(planned), free: duration(free) })}`}><i style={{ width: `${free ? Math.min(100, (planned / free) * 100) : planned ? 100 : 0}%` }} /></div>
      <div className={cx('untimed', p.over && 'over')} data-drop="day" data-day={p.day}>
        {untimed.map((t) => <Untimed key={t.id} t={t} />)}
        {!untimed.length && <span className="faint small">{p.over ? tr('Any time') : ''}</span>}
      </div>
    </div>
  );
}
function Untimed({ t }: { t: Task }) {
  const { setNodeRef, listeners, isDragging } = useTaskDrag(t);
  return <button type="button" ref={setNodeRef} {...listeners} className={cx('ut cut', t.status === 'done' && 'done', isDragging && 'gone')} title={t.title} onClick={() => setUi({ task: t.id })}>{t.title}</button>;
}

const Column = memo(function Column(p: {
  day: string; today: string; plan?: DayPlan; before?: DayPlan; items: Item[]; proposals: Item[] | null; sel: string | null; dragging?: string; ghost: Ghost;
  onSelect: (k: string | null) => void; onKey: (e: React.KeyboardEvent, i: Item, day: string) => void; onOpen: (i: Item, day: string) => void; onResize: (i: Item, minutes: number) => void; onCreate: (start: number) => void;
}) {
  const skew = useApp((s) => s.clockSkew), offset = useApp((s) => s.phone?.utcOffsetMin ?? 0);
  const [now, setNow] = useState(() => Date.now());
  const isToday = p.day === p.today;
  useEffect(() => { if (!isToday) return; const t = setInterval(() => setNow(Date.now()), 30000); return () => clearInterval(t); }, [isToday]);
  const nowMin = Math.floor((now + skew) / 60000 + offset) % 1440;
  const half = !!p.proposals?.length;
  const band = (cls: string, a: number, b: number, label?: string) => {
    const x = Math.max(0, a), y = Math.min(1440, b);
    return y > x ? <div key={cls + a} className={`band ${cls}`} style={{ top: x * PX, height: (y - x) * PX }}>{label && <span>{label}</span>}</div> : null;
  };
  const n = p.plan?.night, w = p.plan?.window, lastBed = (p.before?.night ?? n)?.bedOffset ?? 0;
  return (
    <div className={cx('column', isToday && 'now')} data-drop="time" data-day={p.day} data-testid={`day-${p.day}`} style={{ height: 1440 * PX }}
      onDoubleClick={(e) => { if (e.target === e.currentTarget || (e.target as HTMLElement).classList.contains('band')) p.onCreate(snap((e.clientY - e.currentTarget.getBoundingClientRect().top) / PX - 7)); }}>
      {p.plan?.work && band('work', p.plan.work.start, p.plan.work.end)}
      {w && band('sleep', Math.max(0, lastBed), w.start, tr('Sleep'))}
      {n && band('wind', 1440 + n.windDownOffset, 1440 + Math.min(0, n.bedOffset), tr('Wind-down'))}
      {n && n.bedOffset < 0 && band('sleep', 1440 + n.bedOffset, 1440, tr('Sleep'))}
      {lanes(p.items).map(({ item, lane, lanes: k }) => <Block key={item.key} i={item} day={p.day} lane={lane} of={k} half={half ? 'l' : ''} selected={p.sel === item.key} gone={p.dragging === item.id} onSelect={p.onSelect} onKey={p.onKey} onOpen={p.onOpen} onResize={p.onResize} />)}
      {p.proposals && lanes(p.proposals).map(({ item, lane, lanes: k }) => <Block key={item.key} i={item} day={p.day} lane={lane} of={k} half="r" selected={false} onSelect={() => {}} onKey={() => {}} onOpen={p.onOpen} onResize={() => {}} />)}
      {p.ghost?.start != null && <div className="ghost" style={{ top: p.ghost.start * PX, height: Math.max(18, p.ghost.minutes * PX) }}><span className="num">{hhmm(p.ghost.start)}</span></div>}
      {isToday && <div className="nowline" style={{ top: nowMin * PX }} />}
    </div>
  );
});

function Block(p: { i: Item; day: string; lane: number; of: number; half: '' | 'l' | 'r'; selected: boolean; gone?: boolean; onSelect: (k: string | null) => void; onKey: (e: React.KeyboardEvent, i: Item, day: string) => void; onOpen: (i: Item, day: string) => void; onResize: (i: Item, minutes: number) => void }) {
  const { i } = p, fixed = i.kind === 'routine' || i.kind === 'new';
  const { setNodeRef, listeners } = useDraggable({ id: i.key + (i.kind === 'new' ? 'p' : ''), disabled: fixed, data: { kind: i.kind, id: i.id, title: i.title, minutes: i.end - i.start, locked: i.locked } });
  const [grow, setGrow] = useState<number | null>(null);
  const minutes = grow ?? i.end - i.start, h = Math.max(18, minutes * PX);
  const width = (p.half ? 50 : 100) / p.of, left = (p.half === 'r' ? 50 : 0) + p.lane * width;
  const stretch = (e: React.PointerEvent) => {
    e.stopPropagation();
    const y = e.clientY, el = e.currentTarget as HTMLElement;
    el.setPointerCapture(e.pointerId);
    let v = minutes;
    const mv = (x: PointerEvent) => { v = Math.max(15, Math.min(1440 - i.start, snap(i.end - i.start + (x.clientY - y) / PX))); setGrow(v); };
    const up = () => { el.removeEventListener('pointermove', mv); el.removeEventListener('pointerup', up); setGrow(null); if (v !== i.end - i.start) p.onResize(i, v); };
    el.addEventListener('pointermove', mv);
    el.addEventListener('pointerup', up);
  };
  return (
    <div ref={setNodeRef} {...listeners} role="button" tabIndex={i.kind === 'new' ? -1 : 0} title={i.note ?? i.title}
      aria-label={`${i.title}, ${dayShort(p.day)} ${hhmm(i.start)} – ${hhmm(i.end)}${i.locked && !fixed ? `, ${tr('locked')}` : ''}`}
      className={cx('slot', i.kind, i.color ? `c${i.color}` : null, i.done && 'done', p.selected && 'sel', p.gone && 'gone', h < 34 && 'tiny')}
      style={{ top: i.start * PX, height: h - 1, insetInlineStart: `${left}%`, width: `calc(${width}% - 3px)` }}
      onFocus={() => p.onSelect(i.key)} onKeyDown={(e) => p.onKey(e, i, p.day)} onDoubleClick={(e) => { e.stopPropagation(); p.onOpen(i, p.day); }}>
      <span className="t">{i.kind === 'routine' && <Repeat size={11} />}{i.locked && !fixed && <Lock size={11} />}{i.title}</span>
      <span className="faint num when">{hhmm(i.start)} · {duration(minutes)}</span>
      {!fixed && !i.locked && <span className="grip" data-testid="resize" onPointerDown={stretch} />}
    </div>
  );
}

const kinds = (): readonly (readonly [BlockKind | 'task', string])[] => [['task', tr('Task')], ['event', tr('Event')], ['work', tr('Work')], ['focus', tr('Focus')], ['personal', tr('Personal')]];

/** New item from a double click, or an existing block. */
function EditSlot({ e, onClose }: { e: Edit; onClose: () => void }) {
  const [title, setTitle] = useState(e.block?.title ?? '');
  const [kind, setKind] = useState<BlockKind | 'task'>(e.block?.kind ?? 'task');
  const [day, setDay] = useState(e.day), [a, setA] = useState(hhmm(e.start)), [b, setB] = useState(e.end >= 1440 ? '23:59' : hhmm(e.end));
  const s = parseHhmm(a), f = parseHhmm(b), ok = title.trim() && s !== null && f !== null && f > s && day;
  const save = () => {
    if (!ok) return;
    if (kind === 'task') void run('task.create', { data: { title: title.trim(), scheduledDay: day, scheduledMin: s, estimateMin: f - s } });
    else if (e.block) void run('entity.update', { type: 'timeBlock', id: e.block.id, patch: { title: title.trim(), kind, day, startMin: s, endMin: f } });
    else void run('entity.create', { type: 'timeBlock', data: { title: title.trim(), kind, day, startMin: s, endMin: f } });
    onClose();
  };
  return (
    <Dialog title={e.block ? tr('Edit block') : tr('New at {time}', { time: hhmm(e.start) })} onClose={onClose}>
      <form className="col" style={{ gap: 14 }} onSubmit={(x) => { x.preventDefault(); save(); }}>
        <input className="field big" autoFocus aria-label={tr('Title')} placeholder={tr('What is it?')} value={title} onChange={(x) => setTitle(x.target.value)} />
        <Seg label={tr('Kind')} value={kind} onChange={setKind} options={kinds().filter(([k]) => !e.block || k !== 'task')} />
        <div className="three">
          <label className="lab">{tr('Day')}<input type="date" className="field" value={day} onChange={(x) => setDay(x.target.value)} /></label>
          <label className="lab">{tr('From')}<input type="time" className="field" value={a} onChange={(x) => setA(x.target.value)} /></label>
          <label className="lab">{tr('Until')}<input type="time" className="field" value={b} onChange={(x) => setB(x.target.value)} /></label>
        </div>
        {s !== null && f !== null && f <= s && <span className="warntext small">{tr('The end must come after the start.')}</span>}
        <div className="row">
          {e.block && <button type="button" className="btn danger" onClick={() => { void run('entity.delete', { type: 'timeBlock', id: e.block!.id }); onClose(); }}>{tr('Delete')}</button>}
          <span className="grow" /><button className="btn primary" disabled={!ok}>{tr('Save')}</button>
        </div>
      </form>
    </Dialog>
  );
}
