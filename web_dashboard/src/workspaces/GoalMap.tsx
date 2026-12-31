import { DndContext, DragOverlay, PointerSensor, useDraggable, useDroppable, useSensor, useSensors } from '@dnd-kit/core';
import { useQuery } from '@tanstack/react-query';
import { Check, Flag, FolderOpen, Plus, Trash2, TriangleAlert } from 'lucide-react';
import { useLayoutEffect, useMemo, useRef, useState } from 'react';
import { get, type Pace } from '../api/client';
import { run, useList, useOnline, useTable, useToday } from '../api/store';
import type { Area, Goal, Milestone, Project } from '../api/types.gen';
import { msg, tr } from '../i18n';
import { addDays, dayMini, dayShort, diffDays, weekStart } from '../lib/day';
import { isOpen } from '../lib/plan';
import { SeasonPanel } from './Season';
import { Bar, CheckButton, cx, Dialog, Empty, Seg, TextInput } from '../ui';

const isPlanned = (g: Goal) => g.status === 'active' || g.status === 'paused';
type Paces = Record<string, Pace> | undefined;
const usePaces = (): Paces => useQuery({ queryKey: ['goals'], queryFn: () => get<{ goals: { id: string; pace: Pace }[] }>('goals').then((r) => Object.fromEntries(r.goals.map((g) => [g.id, g.pace]))) }).data;

export function GoalMap() {
  const [view, setView] = useState<'time' | 'tree'>('time'), [add, setAdd] = useState(false);
  const online = useOnline(), goals = useList('goal', isPlanned), paces = usePaces();
  return (
    <div className="col" style={{ gap: 14 }}>
      <SeasonPanel />
      <div className="row wrap">
        <span data-tour="goals.view"><Seg label={tr('View')} value={view} onChange={setView} options={[['time', tr('Timeline')], ['tree', tr('Tree')]]} /></span>
        <span className="muted small grow">{view === 'time' ? tr('Drag a milestone or the end of a goal to change its date.') : tr('Drag a goal to another area, or a project to another goal.')}</span>
        <button type="button" className="btn" disabled={!online} onClick={() => setAdd(true)}><Plus size={16} />{tr('New goal')}</button>
      </div>
      {!goals.length ? <Empty mid title={tr('No goals yet')} text={tr('A goal gives your tasks a direction. Two or three at a time are plenty.')} action={<button type="button" className="btn primary" disabled={!online} onClick={() => setAdd(true)}>{tr('Set a goal')}</button>} />
        : view === 'time' ? <Timeline goals={goals} paces={paces} /> : <Tree goals={goals} paces={paces} />}
      {add && <NewGoal onClose={() => setAdd(false)} />}
    </div>
  );
}

// ---- timeline ----------------------------------------------------------------------------------

/** Labels share as few lines as possible without touching. `at` and `width` are in pixels. */
export function rowsFor(items: { at: number; width: number }[]): number[] {
  const ends: number[] = [];
  return items.map((i) => {
    let r = ends.findIndex((e) => e <= i.at);
    if (r < 0) r = ends.length;
    ends[r] = i.at + i.width;
    return r;
  });
}
/** Milestones planned before something they wait for. */
export const tooEarly = (m: Milestone, all: Record<string, Milestone>) => m.dependsOn.map((id) => all[id]).filter((d): d is Milestone => !!d && d.doneAt === null && !!d.dueDay && !!m.dueDay && d.dueDay > m.dueDay);

/** Runs under the labels: along the same line as a shallow bracket, otherwise down or up and then across. */
export function route(a: { x: number; y: number }, b: { x: number; y: number }): string {
  const side = b.x >= a.x ? 1 : -1;
  if (a.y === b.y) return `M${a.x} ${a.y + 10} v2 q0 4 ${4 * side} 4 H${b.x - 4 * side} q${4 * side} 0 ${4 * side} -4 v-2`;
  const down = b.y > a.y ? 1 : -1;
  return `M${a.x} ${a.y + 10 * down} V${b.y - 6 * down} q0 ${6 * down} ${6 * side} ${6 * down} H${b.x - 11 * side}`;
}

const LINE = 30, NAMES = 236;
function Timeline({ goals, paces }: { goals: Goal[]; paces: Paces }) {
  const today = useToday(), online = useOnline(), areas = useTable('area'), table = useTable('milestone');
  const [open, setOpen] = useState<string | null>(null), [drag, setDrag] = useState<{ id: string; day: string } | null>(null);
  const box = useRef<HTMLDivElement>(null);
  const milestones = useMemo(() => Object.values(table).filter((m) => goals.some((g) => g.id === m.goalId)), [table, goals]);
  const ends = [...goals.flatMap((g) => [g.deadline, g.startDay]), ...milestones.map((m) => m.dueDay)].filter((d): d is string => !!d).sort();
  const from = weekStart([ends[0] ?? today, addDays(today, -14)].sort()[0]! < addDays(today, -120) ? addDays(today, -120) : [ends[0] ?? today, addDays(today, -14)].sort()[0]!);
  const until = [ends.at(-1) ?? today, addDays(today, 90)].sort().at(-1)!, days = diffDays(from, until) + 21;
  const width = Math.max(760, Math.min(days * 7, 5200)), px = width / days;
  const x = (d: string) => diffDays(from, d) * px;
  const months = Array.from({ length: days }, (_, i) => addDays(from, i)).filter((d) => d.endsWith('-01'));

  /** Dragging counts from where the pointer went down, so the item never jumps. */
  const grab = (e: React.PointerEvent, id: string, day: string, save: (d: string) => void, click?: () => void) => {
    if (e.button !== 0) return;
    e.preventDefault();
    const start = e.clientX, el = e.currentTarget as HTMLElement;
    let to = day, moved = false;
    el.setPointerCapture(e.pointerId);
    const move = (m: PointerEvent) => { if (Math.abs(m.clientX - start) > 3) moved = true; if (moved) { to = addDays(day, Math.round((m.clientX - start) / px)); setDrag({ id, day: to }); } };
    const stop = (save_: boolean) => { el.removeEventListener('pointermove', move); el.removeEventListener('pointerup', up); el.removeEventListener('pointercancel', cancel); setDrag(null); if (save_ && moved && to !== day) save(to); else if (save_ && !moved) click?.(); };
    const up = () => stop(true), cancel = () => stop(false);
    el.addEventListener('pointermove', move); el.addEventListener('pointerup', up); el.addEventListener('pointercancel', cancel);
  };
  const keys = (e: React.KeyboardEvent, day: string, save: (d: string) => void, click?: () => void) => {
    const n = e.key === 'ArrowRight' ? 1 : e.key === 'ArrowLeft' ? -1 : 0;
    if (n) save(addDays(day, n * (e.shiftKey ? 7 : 1)));
    else if (e.key === 'Enter' && click) click();
    else return;
    e.preventDefault(); e.stopPropagation();
  };
  const due = (m: Milestone) => (drag?.id === m.id ? drag.day : m.dueDay!);
  const setDue = (m: Milestone) => (d: string) => void run('entity.update', { type: 'milestone', id: m.id, patch: { dueDay: d } }, { toast: false });
  const setEnd = (g: Goal) => (d: string) => { if (d > g.startDay) void run('entity.update', { type: 'goal', id: g.id, patch: { deadline: d } }, { toast: false }); };

  let top = 0;
  const place: Record<string, { x: number; y: number }> = {};
  const lines = goals.map((g) => {
    const mine = milestones.filter((m) => m.goalId === g.id), dated = mine.filter((m) => m.dueDay).sort((a, b) => due(a).localeCompare(due(b)));
    const rows = rowsFor(dated.map((m) => ({ at: x(due(m)), width: 34 + m.title.length * 7 })));
    const height = 46 + Math.max(1, ...rows.map((r) => r + 1)) * LINE + 10;
    dated.forEach((m, i) => { place[m.id] = { x: x(due(m)), y: top + 46 + rows[i]! * LINE + 13 }; });
    const l = { g, dated, rows, free: mine.filter((m) => !m.dueDay), top, height };
    top += height;
    return l;
  });
  const links = milestones.flatMap((m) => m.dependsOn.filter((d) => place[d] && place[m.id]).map((d) => ({ id: `${d}-${m.id}`, a: place[d]!, b: place[m.id]!, bad: tooEarly({ ...m, dueDay: m.dueDay && due(m) }, { ...table, ...(drag && table[drag.id] ? { [drag.id]: { ...table[drag.id]!, dueDay: drag.day } } : {}) }).some((x_) => x_.id === d) })));
  const m = open ? table[open] : undefined, target = m?.dueDay ? x(m.dueDay) : null;
  // Starts around today, and brings an opened milestone into view when the panel takes its room.
  useLayoutEffect(() => { if (box.current) box.current.scrollLeft = x(today) - 260; /* eslint-disable-next-line react-hooks/exhaustive-deps */ }, []);
  useLayoutEffect(() => {
    const b = box.current;
    if (!b || target === null) return;
    const room = b.clientWidth - NAMES;
    if (target < b.scrollLeft + 20 || target > b.scrollLeft + room - 150) b.scrollLeft = target - room / 2;
    /* eslint-disable-next-line react-hooks/exhaustive-deps */
  }, [open]);
  return (
    <div className={cx('mapwrap', m && 'withside')}>
      <div className="map" ref={box} data-testid="timeline" data-tour="goals.map" tabIndex={0} aria-label={tr('Timeline of goals')}>
        <div className="mapin" style={{ width: NAMES + width }}>
          <div className="maphead"><span className="corner" style={{ width: NAMES }} />{months.map((d) => <span key={d} style={{ insetInlineStart: NAMES + x(d) }}>{new Intl.DateTimeFormat(undefined, { month: 'short', year: d.slice(5, 7) === '01' ? 'numeric' : undefined, timeZone: 'UTC' }).format(new Date(`${d}T00:00:00Z`))}</span>)}</div>
          <div style={{ position: 'relative', height: top }}>
            {months.map((d) => <i key={d} className="mline" style={{ insetInlineStart: NAMES + x(d) }} />)}
            <i className="mline now" style={{ insetInlineStart: NAMES + x(today) }}><span>{tr('Today')}</span></i>
            {lines.map(({ g, dated, rows, free, top: t, height }) => {
              const end = drag?.id === g.id ? drag.day : g.deadline, p = paces?.[g.id], color = areas[g.areaId ?? '']?.color ?? 2;
              return (
                <section key={g.id} className={cx('gline', `c${color}`)} style={{ top: t, height }} aria-label={g.title}>
                  <div className="gname" style={{ width: NAMES }}>
                    <span className="strong" title={g.title}>{g.title}</span>
                    {p && <span className={cx('small', p.status === 'behind' ? 'warntext' : 'muted')}>{p.status === 'behind' ? tr('Behind') : p.status === 'ahead' ? tr('Ahead') : p.status === 'onPace' ? tr('On pace') : p.status === 'reached' ? tr('Reached') : tr('No deadline')}</span>}
                    {free.map((f) => <button type="button" key={f.id} className="chip" onClick={() => setOpen(f.id)} title={tr('No date yet')}>◇ <span className="cut">{f.title}</span></button>)}
                    <AddMilestone goal={g} disabled={!online} onAdded={setOpen} />
                  </div>
                  <div className="gbar" style={{ insetInlineStart: NAMES + Math.max(0, x(g.startDay)), width: Math.max(12, x(end ?? until) - Math.max(0, x(g.startDay))) }}>
                    <i style={{ width: `${(p?.progress ?? 0) * 100}%` }} />
                    {end && <button type="button" className="gend" aria-label={tr('Deadline of {title}: {day}', { title: g.title, day: dayShort(end) })} onPointerDown={(e) => grab(e, g.id, g.deadline!, setEnd(g))} onKeyDown={(e) => keys(e, g.deadline!, setEnd(g))}><Flag size={13} /></button>}
                    {end && <span className="small muted num gdate">{dayMini(end)}</span>}
                  </div>
                  {dated.map((d, i) => {
                    const early = tooEarly({ ...d, dueDay: due(d) }, table).length > 0;
                    return (
                      <button type="button" key={d.id} className={cx('mstone', d.doneAt !== null && 'done', early && 'early', open === d.id && 'sel')} style={{ insetInlineStart: NAMES + x(due(d)) - 9, top: 46 + rows[i]! * LINE }}
                        aria-label={tr('Milestone {title}, {day}', { title: d.title, day: dayShort(due(d)) })} onPointerDown={(e) => grab(e, d.id, d.dueDay!, setDue(d), () => setOpen(d.id))} onKeyDown={(e) => keys(e, d.dueDay!, setDue(d), () => setOpen(d.id))}>
                        <i>{d.doneAt !== null && <Check size={10} strokeWidth={4} />}</i><span>{drag?.id === d.id ? dayMini(drag.day) : d.title}</span>{early && <TriangleAlert size={13} />}
                      </button>
                    );
                  })}
                </section>
              );
            })}
            <svg className="mlinks" width={width} height={top} style={{ insetInlineStart: NAMES }} aria-hidden>
              {links.map((l) => <path key={l.id} className={l.bad ? 'bad' : undefined} d={route(l.a, l.b)} />)}
            </svg>
          </div>
        </div>
      </div>
      {m && <MilestonePanel m={m} all={table} onClose={() => setOpen(null)} />}
    </div>
  );
}

function AddMilestone({ goal, disabled, onAdded }: { goal: Goal; disabled: boolean; onAdded: (id: string) => void }) {
  const add = async () => {
    const r = await run('entity.create', { type: 'milestone', data: { goalId: goal.id, title: tr('New milestone'), sortOrder: Date.now() / 1000 } }, { toast: false });
    if (r) onAdded((r.value as { id: string }).id);
  };
  return <button type="button" className="btn quiet small" disabled={disabled} onClick={() => void add()} aria-label={tr('Add a milestone to {title}', { title: goal.title })}><Plus size={13} />{tr('Milestone')}</button>;
}

function MilestonePanel({ m, all, onClose }: { m: Milestone; all: Record<string, Milestone>; onClose: () => void }) {
  const online = useOnline(), set = (patch: Partial<Milestone>) => void run('entity.update', { type: 'milestone', id: m.id, patch }, { toast: false });
  /** Everything that already waits for this one, directly or not, would close a circle. */
  const behind = useMemo(() => {
    const s = new Set<string>(), todo = [m.id];
    while (todo.length) { const id = todo.pop()!; for (const o of Object.values(all)) if (o.dependsOn.includes(id) && !s.has(o.id)) { s.add(o.id); todo.push(o.id); } }
    return s;
  }, [all, m.id]);
  const others = Object.values(all).filter((o) => o.goalId === m.goalId && o.id !== m.id && !behind.has(o.id)), early = tooEarly(m, all);
  return (
    <aside className="card mside" data-testid="milestone" key={m.id}>
      <header><CheckButton done={m.doneAt !== null} label={tr('Reached')} onChange={() => void run('milestone.set', { id: m.id, done: m.doneAt === null })} /><h2>{m.doneAt !== null ? tr('Reached') : tr('Milestone')}</h2><button type="button" className="btn quiet small" onClick={onClose}>{tr('Close')}</button></header>
      <div className="col" style={{ gap: 14 }}>
        <TextInput label={tr('Title')} value={m.title} required onSave={(v) => set({ title: v.trim() })} />
        <label className="lab">{tr('Date')}<input className="field" type="date" value={m.dueDay ?? ''} onChange={(e) => set({ dueDay: e.target.value || null })} /></label>
        {early.length > 0 && <div className="problem warn"><TriangleAlert size={16} /><span>{tr('Planned before "{title}", which has to come first.', { title: early[0]!.title })}</span></div>}
        <div><h3 style={{ marginBottom: 6 }}>{tr('Has to wait for')}</h3>
          {!others.length && <p className="muted small">{tr('Add a second milestone to connect them.')}</p>}
          {others.map((o) => <label key={o.id} className="li"><input type="checkbox" checked={m.dependsOn.includes(o.id)} onChange={(e) => set({ dependsOn: e.target.checked ? [...m.dependsOn, o.id] : m.dependsOn.filter((d) => d !== o.id) })} /><span className="grow cut">{o.title}</span>{o.dueDay && <span className="faint small num">{dayMini(o.dueDay)}</span>}</label>)}
        </div>
        <button type="button" className="btn danger" disabled={!online} onClick={() => { void run('entity.delete', { type: 'milestone', id: m.id }); onClose(); }}><Trash2 size={15} />{tr('Delete milestone')}</button>
      </div>
    </aside>
  );
}

// ---- tree --------------------------------------------------------------------------------------

function Tree({ goals, paces }: { goals: Goal[]; paces: Paces }) {
  const areas = useList('area'), projects = useList('project', (p) => p.status !== 'done');
  const [drag, setDrag] = useState<string | null>(null);
  const sensors = useSensors(useSensor(PointerSensor, { activationConstraint: { distance: 4 } }));
  const loose = projects.filter((p) => !goals.some((g) => g.id === p.goalId)), lone = goals.filter((g) => !areas.some((a) => a.id === g.areaId));
  const used = areas.filter((a) => goals.some((g) => g.areaId === a.id)), empty = areas.filter((a) => !used.includes(a));
  const title = drag ? (goals.find((g) => `goal:${g.id}` === drag) ?? projects.find((p) => `project:${p.id}` === drag))?.title : null;
  return (
    <DndContext sensors={sensors} onDragStart={(e) => setDrag(String(e.active.id))} onDragCancel={() => setDrag(null)} onDragEnd={(e) => {
      setDrag(null);
      const [kind, id] = String(e.active.id).split(':') as [string, string], [on, to] = String(e.over?.id ?? '').split(':') as [string, string];
      if (kind === 'goal' && on === 'area') { if ((goals.find((g) => g.id === id)?.areaId ?? '') !== to) void run('entity.update', { type: 'goal', id, patch: { areaId: to || null } }); }
      if (kind === 'project' && on === 'goal') { if ((projects.find((p) => p.id === id)?.goalId ?? '') !== to) void run('entity.update', { type: 'project', id, patch: { goalId: to || null } }); }
    }}>
      <div className="tree" data-testid="tree">
        {used.map((a) => <Branch key={a.id} area={a} goals={goals.filter((g) => g.areaId === a.id)} projects={projects} paces={paces} drag={drag} />)}
        {(lone.length > 0 || drag?.startsWith('goal:')) && <Branch area={null} goals={lone} projects={projects} paces={paces} drag={drag} />}
        {drag?.startsWith('goal:') && empty.map((a) => <Branch key={a.id} area={a} goals={[]} projects={[]} paces={paces} drag={drag} />)}
        {(loose.length > 0 || drag?.startsWith('project:')) && <Loose projects={loose} drag={drag} />}
      </div>
      <DragOverlay dropAnimation={null}>{title && <div className="chipdrag cut">{title}</div>}</DragOverlay>
    </DndContext>
  );
}

function Branch({ area, goals, projects, paces, drag }: { area: Area | null; goals: Goal[]; projects: Project[]; paces: Paces; drag: string | null }) {
  const { setNodeRef, isOver } = useDroppable({ id: `area:${area?.id ?? ''}`, disabled: !drag?.startsWith('goal:') });
  return (
    <section className={cx('branch', `c${area?.color ?? 0}`, isOver && 'over')} ref={setNodeRef}>
      <div className="trunk"><i className="dot" /><span className="strong">{area?.name ?? tr('Without area')}</span></div>
      <div className="col twigs" style={{ gap: 12 }}>{goals.map((g) => <GoalNode key={g.id} g={g} projects={projects.filter((p) => p.goalId === g.id)} pace={paces?.[g.id]} drag={drag} />)}{!goals.length && <p className="faint small" style={{ padding: 14 }}>{tr('Drop here')}</p>}</div>
    </section>
  );
}

function GoalNode({ g, projects, pace, drag }: { g: Goal; projects: Project[]; pace?: Pace; drag: string | null }) {
  const { setNodeRef: drop, isOver } = useDroppable({ id: `goal:${g.id}`, disabled: !drag?.startsWith('project:') });
  const { setNodeRef, listeners, attributes, isDragging } = useDraggable({ id: `goal:${g.id}` });
  const milestones = useList('milestone', (m) => m.goalId === g.id, [g.id]), done = milestones.filter((m) => m.doneAt !== null).length;
  const own = useList('task', (t) => t.goalId === g.id && isOpen(t), [g.id]).length;
  return (
    <div className={cx('gnode', isOver && 'over', isDragging && 'gone')} ref={drop}>
      <div className="pcard ghead" ref={setNodeRef} {...listeners} {...attributes} aria-roledescription={tr('Draggable goal')}>
        <span className="strong">{g.title}</span>
        {pace && <><Bar value={pace.progress} mark={pace.status === 'noDeadline' ? undefined : pace.expected} tone={pace.status === 'behind' ? 'warning' : 'success'} label={g.title} /><span className="muted small">{msg(pace.explanation)}</span></>}
      </div>
      <div className="leaves">
        {milestones.length > 0 && <div className="leaf"><Flag size={14} className="muted" /><span className="grow">{tr('{done} of {n} milestones', { done, n: milestones.length })}</span></div>}
        {projects.map((p) => <ProjectLeaf key={p.id} p={p} />)}
        {own > 0 && <div className="leaf"><Check size={14} className="muted" /><span className="grow">{tr('{n, plural, one{# task without project} other{# tasks without project}}', { n: own })}</span></div>}
        {!milestones.length && !projects.length && !own && <span className="faint small">{tr('Nothing works towards this yet.')}</span>}
      </div>
    </div>
  );
}

function ProjectLeaf({ p }: { p: Project }) {
  const { setNodeRef, listeners, attributes, isDragging } = useDraggable({ id: `project:${p.id}` });
  const open = useList('task', (t) => t.projectId === p.id && isOpen(t), [p.id]).length;
  return <div className={cx('leaf drag', `c${p.color}`, isDragging && 'gone')} ref={setNodeRef} {...listeners} {...attributes} aria-roledescription={tr('Draggable project')}><FolderOpen size={14} className="muted" /><span className="grow cut">{p.title}</span><span className="faint small num">{tr('{n} open', { n: open })}</span></div>;
}

function Loose({ projects, drag }: { projects: Project[]; drag: string | null }) {
  const { setNodeRef, isOver } = useDroppable({ id: 'goal:', disabled: !drag?.startsWith('project:') });
  return <section className={cx('branch', isOver && 'over')} ref={setNodeRef}><div className="trunk"><span className="strong muted">{tr('Projects without a goal')}</span></div><div className="leaves wide">{projects.map((p) => <ProjectLeaf key={p.id} p={p} />)}</div></section>;
}

function NewGoal({ onClose }: { onClose: () => void }) {
  const today = useToday(), areas = useList('area');
  const [d, setD] = useState({ title: '', why: '', areaId: '', deadline: addDays(today, 90), mode: 'milestones', targetValue: '1', unit: '' });
  const field = (k: keyof typeof d) => ({ className: 'field', value: d[k], onChange: (e: React.ChangeEvent<HTMLInputElement | HTMLSelectElement>) => setD({ ...d, [k]: e.target.value }) });
  const target = Number(d.targetValue), ok = d.title.trim() && (!d.deadline || d.deadline > today) && (d.mode !== 'manual' || (Number.isFinite(target) && target !== 0));
  const save = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!ok) return;
    const r = await run('goal.create', { data: { title: d.title.trim(), why: d.why.trim(), areaId: d.areaId || null, deadline: d.deadline || null, mode: d.mode, ...(d.mode === 'manual' ? { startValue: 0, targetValue: target, unit: d.unit.trim() } : {}) } });
    if (r) onClose();
  };
  return (
    <Dialog title={tr('New goal')} onClose={onClose}>
      <form className="col" style={{ gap: 14 }} onSubmit={(e) => void save(e)}>
        <label className="lab">{tr('What do you want to reach?')}<input {...field('title')} autoFocus maxLength={200} /></label>
        <label className="lab">{tr('Why does it matter to you?')}<input {...field('why')} maxLength={500} /></label>
        <div className="two"><label className="lab">{tr('Area')}<select {...field('areaId')}><option value="">{tr('Without area')}</option>{areas.map((a) => <option key={a.id} value={a.id}>{a.name}</option>)}</select></label><label className="lab">{tr('Deadline')}<input {...field('deadline')} type="date" min={addDays(today, 1)} /></label></div>
        <label className="lab">{tr('How is progress measured?')}<select {...field('mode')}><option value="milestones">{tr('By milestones')}</option><option value="tasks">{tr('By finished tasks')}</option><option value="manual">{tr('By a number I enter')}</option></select></label>
        {d.mode === 'manual' && <div className="two"><label className="lab">{tr('Target')}<input {...field('targetValue')} type="number" step="any" /></label><label className="lab">{tr('Unit')}<input {...field('unit')} maxLength={20} placeholder={tr('km, pages, …')} /></label></div>}
        <div className="row"><span className="grow" /><button type="button" className="btn" onClick={onClose}>{tr('Cancel')}</button><button type="submit" className="btn primary" disabled={!ok}>{tr('Set goal')}</button></div>
      </form>
    </Dialog>
  );
}
