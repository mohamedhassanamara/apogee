import { Check, CheckSquare, ClipboardList, Copy, Flag, FolderOpen, Focus, HardDriveDownload, Pause, Play, Plus, Repeat, Sun, Undo2, Wand2, type LucideIcon } from 'lucide-react';
import { useEffect, useMemo, useRef, useState } from 'react';
import { run, undoLast, useList, useTable, useToday } from '../api/store';
import { tr } from '../i18n';
import { isOpen } from '../lib/plan';
import { Dialog } from '../ui';
import { habitDue } from '../workspaces/Bridge';
import type { PlaceInfo } from './App';
import { go, setUi, toggleTheme, useUi, wish } from './nav';

interface Entry { id: string; group: string; title: string; icon: LucideIcon; hint?: string; run: () => void }

/** Words in any order, each at the start of a word if possible. Lower is better, null means no match. */
export function score(title: string, query: string): number | null {
  const t = title.toLowerCase(), words = query.toLowerCase().trim().split(/\s+/).filter(Boolean);
  let s = 0;
  for (const w of words) {
    const i = t.indexOf(w);
    if (i < 0) return null;
    s += i === 0 ? 0 : /\W/.test(t[i - 1]!) ? 1 : 3;
  }
  return s + t.length / 200;
}

export function Palette({ places }: { places: PlaceInfo[] }) {
  const today = useToday(), [q, setQ] = useState(''), [at, setAt] = useState(0), list = useRef<HTMLUListElement>(null);
  const tasks = useList('task', isOpen), projects = useList('project'), goals = useList('goal', (g) => g.status === 'active');
  const habits = useList('habit', (h) => habitDue(h, today), [today]), logs = useTable('habitLog'), focus = useList('focusSession', (f) => f.status === 'running' || f.status === 'paused')[0], routines = useList('routine', (r) => r.enabled);
  const open = useUi().task, current = useTable('task')[open ?? ''];
  const close = () => setUi({ dialog: null });
  const entries = useMemo<Entry[]>(() => {
    const act = tr('Actions'), l: Entry[] = [];
    const add = (id: string, title: string, icon: LucideIcon, f: () => void, hint?: string, group = act) => l.push({ id, group, title, icon, hint, run: f });
    if (current) {
      const g = tr('This task');
      add('t-done', tr('Complete "{title}"', { title: current.title }), Check, () => void run('task.complete', { id: current.id }), undefined, g);
      add('t-today', tr('Plan for today'), CheckSquare, () => void run('task.schedule', { id: current.id, day: today, min: null }), undefined, g);
      add('t-copy', tr('Duplicate'), Copy, () => void run('task.duplicate', { id: current.id }), undefined, g);
      if (!focus) add('t-focus', tr('Focus on it for 25 minutes'), Focus, () => void run('focus.start', { taskId: current.id, plannedMin: 25 }), undefined, g);
    }
    add('new', tr('New task'), Plus, () => setTimeout(() => setUi({ dialog: 'capture' })), 'N');
    add('undo', tr('Undo'), Undo2, () => void undoLast(), '⌘Z');
    add('auto', tr('Auto-plan this week'), Wand2, () => wish('planner', 'autoplan'));
    add('paste', tr('Paste a list of tasks'), ClipboardList, () => wish('tasks', 'paste'));
    if (focus) {
      add('f-pause', focus.status === 'paused' ? tr('Continue the focus session') : tr('Pause the focus session'), focus.status === 'paused' ? Play : Pause, () => void run(focus.status === 'paused' ? 'focus.resume' : 'focus.pause'));
      add('f-end', tr('Finish the focus session'), Check, () => void run('focus.finish', {}));
    } else for (const m of [25, 50]) add(`f${m}`, tr('Focus for {n} minutes', { n: m }), Focus, () => void run('focus.start', { plannedMin: m }));
    for (const h of habits) if (!Object.values(logs).some((x) => x.habitId === h.id && x.logicalDay === today && x.level !== 'partial')) add(`h${h.id}`, tr('Keep habit: {title}', { title: h.title }), Repeat, () => void run('habit.log', { id: h.id }));
    add('theme', tr('Change theme'), Sun, toggleTheme);
    add('data', tr('Export, backup and this browser'), HardDriveDownload, () => go('data'));
    for (const p of places) add(`p-${p.id}`, p.title, p.icon, () => go(p.id), p.key, tr('Go to'));
    for (const t of tasks) add(t.id, t.title, CheckSquare, () => setUi({ task: t.id }), projects.find((p) => p.id === t.projectId)?.title, tr('Tasks'));
    for (const g of goals) add(g.id, g.title, Flag, () => go('goals'), undefined, tr('Goals'));
    for (const r of routines) add(r.id, r.title, FolderOpen, () => go('routines'), undefined, tr('Routines'));
    return l;
  }, [tasks, projects, goals, habits, logs, focus, routines, current, places, today]);
  const shown = useMemo(() => {
    if (!q.trim()) return entries.filter((e) => e.group !== tr('Tasks') && e.group !== tr('Goals') && e.group !== tr('Routines'));
    const hits = entries.flatMap((e) => { const s = score(e.title, q); return s === null ? [] : [{ e, s }]; }).sort((a, b) => a.s - b.s).slice(0, 40);
    // Groups stay together, the best hit decides which comes first.
    const order = [...new Set(hits.map((h) => h.e.group))];
    return order.flatMap((g) => hits.filter((h) => h.e.group === g).map((h) => h.e));
  }, [entries, q]);
  const i = Math.min(at, shown.length - 1);
  useEffect(() => { list.current?.querySelector('[aria-selected=true]')?.scrollIntoView({ block: 'nearest' }); }, [i, shown]);
  const pick = (e: Entry | undefined) => { if (!e) return; close(); e.run(); };
  return (
    <Dialog className="pal" onClose={close}>
      <input autoFocus role="combobox" aria-expanded aria-controls="pal" aria-activedescendant={shown[i] && `pal-${shown[i].id}`} aria-label={tr('Search and commands')} placeholder={tr('Search tasks or type a command')} value={q} onChange={(e) => { setQ(e.target.value); setAt(0); }}
        onKeyDown={(e) => { if (e.key === 'ArrowDown' || e.key === 'ArrowUp') { e.preventDefault(); setAt((i + (e.key === 'ArrowDown' ? 1 : -1) + shown.length) % Math.max(1, shown.length)); } if (e.key === 'Enter') { e.preventDefault(); pick(shown[i]); } }} />
      <ul id="pal" role="listbox" ref={list} aria-label={tr('Results')}>
        {shown.map((e, k) => [
          (k === 0 || shown[k - 1]!.group !== e.group) && <li key={`g${e.group}`} className="group" role="presentation">{e.group}</li>,
          <li key={e.id} id={`pal-${e.id}`} role="option" aria-selected={k === i} onMouseMove={() => k !== i && setAt(k)} onClick={() => pick(e)}><e.icon size={16} className="muted" /><span className="grow cut">{e.title}</span>{e.hint && <span className="faint small cut" style={{ maxWidth: 180 }}>{e.hint}</span>}</li>,
        ])}
        {!shown.length && <li className="group" role="presentation">{tr('Nothing found')}</li>}
      </ul>
    </Dialog>
  );
}

export function Keys() {
  const groups: [string, [string, string][]][] = [
    [tr('Everywhere'), [['⌘K / Ctrl K', tr('Search and commands')], ['N', tr('New task')], ['⌘Z / Ctrl Z', tr('Undo, up to 20 steps')], ['1 – 9, 0', tr('Switch workspace')], ['?', tr('This list')], ['Esc', tr('Close what is on top')]]],
    [tr('Task Workbench'), [['J / K', tr('Next and previous task')], ['Shift J / K', tr('Extend the selection')], ['Space', tr('Select')], ['⌘A / Ctrl A', tr('Select all')], ['Enter', tr('Open details')], ['E', tr('Rename')], ['X', tr('Complete')], ['T', tr('Plan for today')], ['/', tr('Search')], ['⌘V / Ctrl V', tr('Paste a list of tasks')], ['Delete', tr('Move to trash')]]],
    [tr('Week Planner, on a selected item'), [['↑ ↓', tr('Move by 15 minutes')], ['← →', tr('Move to another day')], ['Shift ↑ ↓', tr('Shorter or longer')], ['D', tr('Duplicate')], ['L', tr('Lock or unlock')], ['X', tr('Complete')], ['Enter', tr('Open details')], ['Delete', tr('Back to the backlog')], [tr('Alt and drag'), tr('Copy')], [tr('Double click'), tr('New at this time')]]],
    [tr('Goal Map, on a milestone'), [['← →', tr('Move by a day')], ['Shift ← →', tr('Move by a week')], ['Enter', tr('Open details')]]],
    [tr('Other'), [['Alt ↑ ↓', tr('Move a routine step')], ['← →', tr('Move a card on the board')]]],
  ];
  return (
    <Dialog title={tr('Keyboard shortcuts')} className="wide" onClose={() => setUi({ dialog: null })}>
      <div className="keys">{groups.map(([g, l]) => <section key={g}><h3 className="muted">{g}</h3>{l.map(([k, t]) => <div key={k + t} className="row between"><span>{t}</span><kbd>{k}</kbd></div>)}</section>)}</div>
    </Dialog>
  );
}
