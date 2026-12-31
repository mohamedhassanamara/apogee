import { DndContext, DragOverlay, PointerSensor, useDraggable, useDroppable, useSensor, useSensors } from '@dnd-kit/core';
import { useVirtualizer } from '@tanstack/react-virtual';
import { ArrowDown, ArrowUp, Bookmark, CalendarDays, Check, ClipboardList, ListFilter, Search, Star, Trash2, X } from 'lucide-react';
import { useEffect, useMemo, useRef, useState } from 'react';
import { run, toast, useList, useTable, useToday } from '../api/store';
import type { Task, TaskStatus } from '../api/types.gen';
import { tr } from '../i18n';
import { addDays, dayMini, duration, hhmm, weekStart } from '../lib/day';
import { isOpen, matches, noFilter, type SortKey, type TaskFilter } from '../lib/plan';
import { setUi, useIntent, useUi } from '../shell/nav';
import { priorityName, statusName } from '../shell/TaskDrawer';
import { CheckButton, cx, Dialog, Empty, layerOpen, Seg, typing } from '../ui';

const ROW = 40;
type View = 'table' | 'board';
interface Sort { key: SortKey; down: boolean }

export function Tasks() {
  const today = useToday();
  const tasks = useTable('task'), projects = useTable('project'), areas = useTable('area');
  const [view, setView] = useState<View>('table');
  const [f, setF] = useState<TaskFilter>(noFilter);
  const [sort, setSort] = useState<Sort>({ key: 'sortOrder', down: false });
  const [picked, setPicked] = useState<Set<string>>(new Set());
  const [cursor, setCursor] = useState(0), [filters, setFilters] = useState(false);
  const [renaming, setRenaming] = useState<string | null>(null);
  const [paste, setPaste] = useState<string | null>(null);
  const drawer = useUi().task;
  const anchor = useRef(0), box = useRef<HTMLDivElement>(null), search = useRef<HTMLInputElement>(null);
  useIntent('paste', () => setPaste(''));

  const areaOf = (t: Task) => t.areaId ?? projects[t.projectId ?? '']?.areaId ?? null;
  const rows = useMemo(() => {
    const end = addDays(weekStart(today), 6);
    const l = Object.values(tasks).filter((t) => matches(t, view === 'board' ? { ...f, status: 'all' } : f, today, end, areaOf) && (view === 'table' || t.status !== 'dropped'));
    const val = (t: Task): string | number | null => {
      switch (sort.key) {
        case 'project': return t.projectId ? projects[t.projectId]?.title.toLowerCase() ?? null : null;
        case 'area': return areas[areaOf(t) ?? '']?.name.toLowerCase() ?? null;
        case 'title': return t.title.toLowerCase();
        case 'scheduledDay': return t.scheduledDay && `${t.scheduledDay}${String(t.scheduledMin ?? 1440).padStart(4, '0')}`;
        case 'status': return ['inbox', 'todo', 'someday', 'done', 'dropped'].indexOf(t.status);
        default: return t[sort.key];
      }
    };
    const cache = new Map(l.map((t) => [t.id, val(t)]));
    return l.sort((a, b) => {
      const x = cache.get(a.id)!, y = cache.get(b.id)!;
      // Empty cells stay at the end whichever way the column is sorted.
      if (x === null || y === null) return x === y ? a.sortOrder - b.sortOrder : x === null ? 1 : -1;
      return (x < y ? -1 : x > y ? 1 : 0) * (sort.down ? -1 : 1) || a.sortOrder - b.sortOrder;
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [tasks, projects, areas, f, sort, today, view]);
  const tags = useMemo(() => [...new Set(Object.values(tasks).flatMap((t) => t.tags))].sort(), [tasks]);
  const sel = rows.filter((t) => picked.has(t.id));
  const virtual = useVirtualizer({ count: rows.length, getScrollElement: () => box.current, estimateSize: () => ROW, overscan: 12 });
  const cur = Math.min(cursor, Math.max(0, rows.length - 1));

  const toggle = (i: number, extend: boolean) => {
    const s = new Set(picked);
    if (extend) for (let k = Math.min(anchor.current, i); k <= Math.max(anchor.current, i); k++) s.add(rows[k]!.id);
    else if (!s.delete(rows[i]!.id)) s.add(rows[i]!.id);
    if (!extend) anchor.current = i;
    setPicked(s);
    setCursor(i);
  };
  const target = () => (sel.length ? sel : rows[cur] ? [rows[cur]!] : []).map((t) => t.id);
  const after = () => setPicked(new Set());

  useEffect(() => {
    const key = (e: KeyboardEvent) => {
      const el = e.target as HTMLElement;
      if (typing(e)) return;
      if (layerOpen(drawer ? 1 : 0)) return;
      if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === 'a' && view === 'table') { e.preventDefault(); setPicked(new Set(rows.map((t) => t.id))); return; }
      if (e.metaKey || e.ctrlKey || e.altKey) return;
      if (e.key === '/') { e.preventDefault(); search.current?.focus(); return; }
      if (view !== 'table' || !rows.length) return;
      const step = (n: number) => { const i = Math.max(0, Math.min(rows.length - 1, cur + n)); setCursor(i); virtual.scrollToIndex(i); if (e.shiftKey) { const s = new Set(picked); s.add(rows[cur]!.id); s.add(rows[i]!.id); setPicked(s); } if (drawer) setUi({ task: rows[i]!.id }); };
      switch (e.key) {
        case 'j': case 'J': case 'ArrowDown': step(1); break;
        case 'k': case 'K': case 'ArrowUp': step(-1); break;
        case ' ': if (el.tagName === 'INPUT' || el.tagName === 'BUTTON') return; toggle(cur, false); break;
        case 'Enter': if (el.tagName === 'BUTTON') return; setUi({ task: rows[cur]!.id }); break;
        case 'e': setRenaming(rows[cur]!.id); break;
        case 'x': void run('task.complete', { ids: target() }); after(); break;
        case 't': void run('task.schedule', { ids: target(), day: today, min: null }); after(); break;
        case 'Backspace': case 'Delete': void run('entity.delete', { type: 'task', ids: target() }); after(); break;
        case 'Escape': after(); return;
        default: return;
      }
      e.preventDefault();
    };
    const pasted = (e: ClipboardEvent) => {
      if (typing(e) || layerOpen()) return;
      const text = e.clipboardData?.getData('text/plain') ?? '';
      if (text.trim()) setPaste(text);
    };
    window.addEventListener('keydown', key);
    window.addEventListener('paste', pasted);
    return () => { window.removeEventListener('keydown', key); window.removeEventListener('paste', pasted); };
  });

  const head = (key: SortKey, label: string, cls?: string) => (
    <button type="button" role="columnheader" aria-sort={sort.key === key ? (sort.down ? 'descending' : 'ascending') : 'none'} className={cls} onClick={() => setSort(sort.key === key ? (sort.down ? { key: 'sortOrder', down: false } : { key, down: true }) : { key, down: false })}>
      {label}{sort.key === key && (sort.down ? <ArrowDown size={12} /> : <ArrowUp size={12} />)}
    </button>
  );
  const pick = (k: keyof TaskFilter, label: string, list: readonly (readonly [string, string])[]) => (
    <select className={cx('field auto', f[k] !== noFilter[k] && 'set')} aria-label={label} value={f[k]} onChange={(e) => setF({ ...f, [k]: e.target.value })}>{list.map(([v, l]) => <option key={v} value={v}>{l}</option>)}</select>
  );
  const filtered = JSON.stringify(f) !== JSON.stringify(noFilter);

  return (
    <div className="bench">
      <div className="row wrap">
        <Seg label={tr('View')} value={view} onChange={setView} options={[['table', tr('Table')], ['board', tr('Board')]]} />
        <div className="searchbox" style={{ width: 210 }}><Search size={15} /><input ref={search} className="field" aria-label={tr('Search tasks')} placeholder={tr('Search, press /')} value={f.text} onChange={(e) => setF({ ...f, text: e.target.value })} onKeyDown={(e) => { if (e.key === 'Escape' || e.key === 'Enter') e.currentTarget.blur(); }} /></div>
        <button type="button" className={cx('btn', filtered && 'on')} aria-expanded={filters} onClick={() => setFilters(!filters)}><ListFilter size={16} />{tr('Filter')}</button>
        {!filters && filtered && <button type="button" className="btn quiet small" onClick={() => setF(noFilter)}><X size={14} />{tr('Clear')}</button>}
        <button type="button" className="btn end" onClick={() => setPaste('')}><ClipboardList size={16} />{tr('Paste a list')}</button>
      </div>
      {filters && <div className="row wrap" data-testid="filters">
        {view === 'table' && pick('status', tr('Status'), [['open', tr('Open')], ['inbox', tr('Inbox')], ['someday', tr('Later')], ['done', tr('Done')], ['all', tr('All')]])}
        {pick('when', tr('When'), [['any', tr('Any day')], ['overdue', tr('Overdue')], ['today', tr('Up to today')], ['week', tr('This week')], ['none', tr('No date')]])}
        {pick('project', tr('Project'), [['', tr('All projects')], ['-', tr('No project')], ...Object.values(projects).map((p) => [p.id, p.title] as const)])}
        {pick('area', tr('Area'), [['', tr('All areas')], ['-', tr('No area')], ...Object.values(areas).map((a) => [a.id, a.name] as const)])}
        {pick('priority', tr('Priority'), [['', tr('Any priority')], ['3', tr('High')], ['2', tr('Medium')], ['1', tr('Low')], ['0', tr('None')]])}
        {tags.length > 0 && pick('tag', tr('Tag'), [['', tr('All tags')], ...tags.map((t) => [t, `#${t}`] as const)])}
        {filtered && <button type="button" className="btn quiet small" onClick={() => setF(noFilter)}><X size={14} />{tr('Clear')}</button>}
      </div>}
      <Views f={f} view={view} sort={sort} dirty={filtered || sort.key !== 'sortOrder'} apply={(c) => { setF({ ...noFilter, ...c.filter }); setView(c.view ?? 'table'); setSort(c.sort ?? { key: 'sortOrder', down: false }); setPicked(new Set()); }} />
      {view === 'board' ? <Board rows={rows} /> : (
        <div className="table" role="table" aria-label={tr('Tasks')} aria-rowcount={rows.length}>
          <div className="tr th" role="row">
            <input type="checkbox" aria-label={tr('Select all')} checked={rows.length > 0 && sel.length === rows.length} ref={(el) => { if (el) el.indeterminate = sel.length > 0 && sel.length < rows.length; }} onChange={() => setPicked(sel.length === rows.length ? new Set() : new Set(rows.map((t) => t.id)))} />
            <span />{head('title', tr('Task'))}{head('project', tr('Project'))}{head('area', tr('Area'), 'opt')}{head('priority', tr('Priority'))}{head('estimateMin', tr('Estimate'))}{head('scheduledDay', tr('Planned'))}{head('dueDay', tr('Due'))}
          </div>
          <div className="tbody" ref={box} data-testid="rows" data-tour="tasks.rows">
            {!rows.length && <Empty mid title={filtered ? tr('No task matches') : tr('No open tasks')} text={filtered ? tr('Change or clear the filters.') : tr('Press N to add one, or paste a whole list.')} />}
            <div style={{ height: virtual.getTotalSize(), position: 'relative' }}>
              {virtual.getVirtualItems().map((v) => {
                const t = rows[v.index]!, area = areas[areaOf(t) ?? ''], late = isOpen(t) && t.dueDay !== null && t.dueDay < today;
                return (
                  <div key={t.id} role="row" aria-selected={picked.has(t.id)} className={cx('tr', v.index === cur && 'cur', picked.has(t.id) && 'picked', t.status === 'done' && 'done')} style={{ transform: `translateY(${v.start}px)` }}
                    onClick={(e) => { if (e.shiftKey || e.metaKey || e.ctrlKey) toggle(v.index, e.shiftKey); else { setCursor(v.index); anchor.current = v.index; if (drawer) setUi({ task: t.id }); } }}>
                    <input type="checkbox" aria-label={tr('Select {title}', { title: t.title })} checked={picked.has(t.id)} onClick={(e) => { e.stopPropagation(); toggle(v.index, e.shiftKey); }} onChange={() => {}} />
                    <CheckButton done={t.status === 'done'} label={t.title} onChange={() => void run(t.status === 'done' ? 'task.reopen' : 'task.complete', { id: t.id })} />
                    {renaming === t.id ? <Rename t={t} done={() => setRenaming(null)} /> : (
                      <span className="cut title" role="cell" onDoubleClick={() => setRenaming(t.id)}>
                        <button type="button" className="linkish" onClick={(e) => { if (e.shiftKey || e.metaKey || e.ctrlKey) return; e.stopPropagation(); setCursor(v.index); setUi({ task: t.id }); }}>{t.title}</button>
                        {t.focusDay === today && <Star size={12} className="hot" />}{t.tags.map((x) => <span key={x} className="faint small"> #{x}</span>)}
                      </span>
                    )}
                    <Cell label={tr('Project')} value={t.projectId ?? ''} text={projects[t.projectId ?? '']?.title ?? ''} list={[['', tr('None')], ...Object.values(projects).map((p) => [p.id, p.title] as const)]} on={(x) => patch(t, { projectId: x || null })} />
                    <span className="row cut opt" role="cell">{area && <><i className={`dot c${area.color}`} /><span className="cut muted">{area.name}</span></>}</span>
                    <Cell label={tr('Priority')} value={String(t.priority)} text={t.priority ? priorityName(t.priority) : ''} cls={t.priority === 3 ? 'hot' : undefined} list={[0, 1, 2, 3].map((n) => [String(n), priorityName(n)] as const)} on={(x) => patch(t, { priority: Number(x) })} />
                    <Cell label={tr('Estimate')} value={String(t.estimateMin ?? '')} text={t.estimateMin ? duration(t.estimateMin) : ''} list={[['', tr('None')], ...[...new Set([5, 10, 15, 25, 30, 45, 60, 90, 120, 180, 240, ...(t.estimateMin ? [t.estimateMin] : [])])].sort((a, b) => a - b).map((n) => [String(n), duration(n)] as const)]} on={(x) => patch(t, { estimateMin: x ? Number(x) : null })} />
                    <DateCell label={tr('Planned')} value={t.scheduledDay} text={t.scheduledDay ? `${dayMini(t.scheduledDay)}${t.scheduledMin !== null ? ` ${hhmm(t.scheduledMin)}` : ''}` : ''} on={(d) => void run('task.schedule', { id: t.id, day: d, min: d ? t.scheduledMin : null }, { toast: false })} />
                    <DateCell label={tr('Due')} value={t.dueDay} text={t.dueDay ? dayMini(t.dueDay) : ''} cls={late ? 'badtext' : undefined} on={(d) => patch(t, { dueDay: d })} />
                  </div>
                );
              })}
            </div>
          </div>
          <div className="row tfoot faint small"><span className="num">{tr('{n, plural, one{# task} other{# tasks}}', { n: rows.length })}</span><span className="grow" /><span>{tr('J and K move, Space selects, E renames, X completes')}</span></div>
        </div>
      )}
      {sel.length > 0 && view === 'table' && <Bulk ids={sel.map((t) => t.id)} done={after} />}
      {paste !== null && <PasteList text={paste} onClose={() => setPaste(null)} />}
    </div>
  );
}

const patch = (t: Task, p: Partial<Task>) => void run('entity.update', { type: 'task', id: t.id, patch: p }, { toast: false });

function Rename({ t, done }: { t: Task; done: () => void }) {
  const closed = useRef(false);
  const save = (v: string) => { if (closed.current) return; closed.current = true; if (v.trim() && v.trim() !== t.title) patch(t, { title: v.trim() }); done(); };
  return <input className="field inline" autoFocus aria-label={tr('Title')} defaultValue={t.title} onFocus={(e) => e.target.select()} onBlur={(e) => save(e.target.value)} onClick={(e) => e.stopPropagation()} onKeyDown={(e) => { if (e.key === 'Enter') save(e.currentTarget.value); if (e.key === 'Escape') { closed.current = true; done(); } e.stopPropagation(); }} />;
}
/** Looks like text, behaves like a menu. */
function Cell(p: { label: string; value: string; text: string; cls?: string; list: readonly (readonly [string, string])[]; on: (v: string) => void }) {
  return <span className={cx('cell cut', p.cls, !p.text && 'none')} role="cell"><span className="cut">{p.text || '–'}</span><select aria-label={p.label} value={p.value} onChange={(e) => p.on(e.target.value)}>{p.list.map(([v, l]) => <option key={v} value={v}>{l}</option>)}</select></span>;
}
function DateCell(p: { label: string; value: string | null; text: string; cls?: string; on: (v: string | null) => void }) {
  const ref = useRef<HTMLInputElement>(null);
  return (
    <span className={cx('cell cut num', p.cls, !p.text && 'none')} role="cell">
      <span className="cut">{p.text || '–'}</span>
      <button type="button" className="cover" aria-label={`${p.label}: ${p.text || tr('none')}`} onClick={() => { try { ref.current?.showPicker(); } catch { ref.current?.focus(); } }} />
      <input ref={ref} type="date" tabIndex={-1} aria-label={p.label} value={p.value ?? ''} onChange={(e) => p.on(e.target.value || null)} />
    </span>
  );
}

function Bulk({ ids, done }: { ids: string[]; done: () => void }) {
  const today = useToday(), projects = useList('project'), areas = useList('area');
  const many = (p: Partial<Task>) => { void run('entity.updateMany', { type: 'task', ids, patch: p }); };
  const menu = (label: string, list: readonly (readonly [string, string])[], on: (v: string) => void) => (
    <select className="field auto" aria-label={label} value="" onChange={(e) => { if (e.target.value) on(e.target.value === '-' ? '' : e.target.value); }}><option value="">{label}</option>{list.map(([v, l]) => <option key={v} value={v}>{l}</option>)}</select>
  );
  return (
    <div className="bulk" role="toolbar" aria-label={tr('Change selected tasks')} data-testid="bulk" data-tour="tasks.bulk">{ids.length > 1 && <i data-tour="tasks.two" hidden />}
      <span className="strong num">{tr('{n} selected', { n: ids.length })}</span>
      <button type="button" className="btn" onClick={() => { void run('task.complete', { ids }); done(); }}><Check size={16} />{tr('Complete')}</button>
      <button type="button" className="btn" onClick={() => void run('task.schedule', { ids, day: today, min: null })}><CalendarDays size={16} />{tr('Today')}</button>
      <label className="btn datebtn">{tr('Plan for')}<input type="date" aria-label={tr('Plan for')} value="" onChange={(e) => e.target.value && void run('task.schedule', { ids, day: e.target.value, min: null })} /></label>
      {menu(tr('Priority'), [['3', tr('High')], ['2', tr('Medium')], ['1', tr('Low')], ['0', tr('None')]], (v) => many({ priority: Number(v) }))}
      {menu(tr('Project'), [['-', tr('None')], ...projects.map((p) => [p.id, p.title] as const)], (v) => many({ projectId: v || null }))}
      {menu(tr('Area'), [['-', tr('None')], ...areas.map((a) => [a.id, a.name] as const)], (v) => many({ areaId: v || null }))}
      {menu(tr('Estimate'), [5, 15, 30, 45, 60, 90, 120].map((n) => [String(n), duration(n)] as const), (v) => many({ estimateMin: Number(v) }))}
      {menu(tr('Status'), (['inbox', 'todo', 'someday'] as const).map((s) => [s, statusName(s)] as const), (v) => void run('task.status', { ids, status: v }))}
      <button type="button" className="btn quiet icon" aria-label={tr('Delete')} title={tr('Delete')} onClick={() => { void run('entity.delete', { type: 'task', ids }); done(); }}><Trash2 size={16} /></button>
      <button type="button" className="btn quiet icon" aria-label={tr('Clear selection')} onClick={done}><X size={16} /></button>
    </div>
  );
}

interface Config { filter?: Partial<TaskFilter>; view?: View; sort?: Sort }
function Views(p: { f: TaskFilter; view: View; sort: Sort; dirty: boolean; apply: (c: Config) => void }) {
  const saved = useList('savedView');
  const [name, setName] = useState<string | null>(null);
  const now = JSON.stringify({ filter: p.f, view: p.view, sort: p.sort });
  const same = (c: Config) => JSON.stringify({ filter: { ...noFilter, ...c.filter }, view: c.view ?? 'table', sort: c.sort ?? { key: 'sortOrder', down: false } }) === now;
  if (!saved.length && !p.dirty) return null;
  return (
    <div className="row wrap" aria-label={tr('Saved views')} role="group">
      <Bookmark size={15} className="faint" />
      {saved.map((v) => {
        const c = (v.config ?? {}) as Config, on = same(c);
        return <span key={v.id} className={cx('chip view', on && 'calm')}><button type="button" aria-pressed={on} onClick={() => p.apply(c)}>{v.name}</button><button type="button" aria-label={tr('Remove view {name}', { name: v.name })} onClick={() => void run('entity.delete', { type: 'savedView', id: v.id })}><X size={12} /></button></span>;
      })}
      {name === null ? p.dirty && !saved.some((v) => same((v.config ?? {}) as Config)) && <button type="button" className="btn quiet small" onClick={() => setName('')}>{tr('Save this view')}</button> : (
        <form className="row" onSubmit={(e) => { e.preventDefault(); if (name.trim()) void run('entity.create', { type: 'savedView', data: { name: name.trim(), config: JSON.parse(now) as Config, sortOrder: saved.length } }, { toast: false }); setName(null); }}>
          <input className="field auto inline" autoFocus aria-label={tr('Name of the view')} placeholder={tr('Name')} value={name} onChange={(e) => setName(e.target.value)} onKeyDown={(e) => { if (e.key === 'Escape') setName(null); }} />
          <button className="btn small primary" disabled={!name.trim()}>{tr('Save')}</button>
        </form>
      )}
    </div>
  );
}

function Board({ rows }: { rows: Task[] }) {
  const today = useToday(), week = addDays(today, -7);
  const [drag, setDrag] = useState<Task | null>(null);
  const cols: TaskStatus[] = ['inbox', 'todo', 'someday', 'done'];
  const drop = (id: string, to: TaskStatus) => {
    const t = rows.find((x) => x.id === id);
    if (!t || t.status === to) return;
    if (to === 'done') void run('task.complete', { id });
    else if (t.status === 'done') void run('task.reopen', { id }).then(() => { if (to !== 'todo') void run('task.status', { ids: [id], status: to }, { toast: false }); });
    else void run('task.status', { ids: [id], status: to });
  };
  return (
    <DndContext sensors={useSensors(useSensor(PointerSensor, { activationConstraint: { distance: 5 } }))} onDragStart={(e) => setDrag(rows.find((t) => t.id === e.active.id) ?? null)} onDragCancel={() => setDrag(null)} onDragEnd={(e) => { setDrag(null); if (e.over) drop(String(e.active.id), e.over.id as TaskStatus); }}>
      <div className="board">
        {cols.map((c) => <BoardColumn key={c} status={c} list={rows.filter((t) => t.status === c && (c !== 'done' || (t.completedDay ?? '') >= week))} drop={drop} />)}
      </div>
      <DragOverlay dropAnimation={null}>{drag && <div className="chipdrag">{drag.title}</div>}</DragOverlay>
    </DndContext>
  );
}
function BoardColumn({ status, list, drop }: { status: TaskStatus; list: Task[]; drop: (id: string, to: TaskStatus) => void }) {
  const { setNodeRef, isOver } = useDroppable({ id: status });
  const [all, setAll] = useState(false), shown = all ? list : list.slice(0, 100);
  return (
    <section ref={setNodeRef} className={cx('bcol', isOver && 'over')} data-testid={`col-${status}`} aria-label={statusName(status)}>
      <header className="row between"><h2>{statusName(status)}</h2><span className="faint small num">{list.length}</span></header>
      <div className="scroll">
        {shown.map((t) => <BoardCard key={t.id} t={t} drop={drop} />)}
        {!list.length && <p className="faint small">{status === 'done' ? tr('Done in the last week') : tr('Drop a task here')}</p>}
        {!all && list.length > 100 && <button type="button" className="btn small" onClick={() => setAll(true)}>{tr('Show all {n}', { n: list.length })}</button>}
      </div>
    </section>
  );
}
function BoardCard({ t, drop }: { t: Task; drop: (id: string, to: TaskStatus) => void }) {
  const { setNodeRef, listeners, isDragging } = useDraggable({ id: t.id });
  const project = useTable('project')[t.projectId ?? ''];
  const order: TaskStatus[] = ['inbox', 'todo', 'someday', 'done'];
  return (
    <button type="button" ref={setNodeRef} {...listeners} className={cx('pcard', isDragging && 'gone')} onClick={() => setUi({ task: t.id })}
      onKeyDown={(e) => { const n = order.indexOf(t.status) + (e.key === 'ArrowRight' ? 1 : e.key === 'ArrowLeft' ? -1 : 9); if (order[n]) { e.preventDefault(); drop(t.id, order[n]!); } }}>
      <span className="strong">{t.title}</span>
      <span className="row faint small num wrap">{project && <span className="cut">{project.title}</span>}{t.estimateMin && <span>{duration(t.estimateMin)}</span>}{t.priority === 3 && <span className="chip hot">{tr('High')}</span>}{t.scheduledDay && <span>{dayMini(t.scheduledDay)}</span>}</span>
    </button>
  );
}

/** One line, one task. Indented lines become steps of the task above. */
function PasteList({ text, onClose }: { text: string; onClose: () => void }) {
  const [v, setV] = useState(text), [project, setProject] = useState('');
  const projects = useList('project', (p) => p.status === 'active');
  const lines = v.split('\n').filter((l) => l.trim()), n = lines.filter((l, i) => i === 0 || !/^(\s{2,}|\t)/.test(l)).length;
  const save = async () => {
    if (!n) return;
    if (await run('task.paste', { text: v, data: project ? { projectId: project } : {} })) onClose();
    else toast(tr('The list is still here. Nothing was added.'), { tone: 'error' });
  };
  return (
    <Dialog title={tr('Paste a list')} onClose={onClose}>
      <div className="col" style={{ gap: 12 }}>
        <p className="muted">{tr('One task per line. Dates, times, #tags and !priority are recognised. Indented lines become steps.')}</p>
        <textarea className="field" rows={11} autoFocus aria-label={tr('List')} placeholder={tr('Call the dentist tomorrow 9am\nWrite the report 90m !high\n  Collect the numbers\n  Draft the summary')} value={v} onChange={(e) => setV(e.target.value)} onKeyDown={(e) => { if (e.key === 'Enter' && (e.metaKey || e.ctrlKey)) void save(); }} />
        <div className="row">
          <select className="field auto" aria-label={tr('Project')} value={project} onChange={(e) => setProject(e.target.value)}><option value="">{tr('No project')}</option>{projects.map((p) => <option key={p.id} value={p.id}>{p.title}</option>)}</select>
          <span className="grow" />
          <button type="button" className="btn primary" disabled={!n} onClick={() => void save()}>{tr('{n, plural, =0{Add tasks} one{Add # task} other{Add # tasks}}', { n })}</button>
        </div>
      </div>
    </Dialog>
  );
}
