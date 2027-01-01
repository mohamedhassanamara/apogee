import type { RoutineStep, Task } from '../api/types.gen';

export const DEFAULT_ESTIMATE = 30;
export const minutesOf = (t: Pick<Task, 'estimateMin'>) => t.estimateMin ?? DEFAULT_ESTIMATE;
/** The frog keeps its place until it is done or another one is chosen. */
export const isFrog = (t: Pick<Task, 'frogDay'>, today: string) => t.frogDay !== null && t.frogDay <= today;
/** What moves a goal, or matters most. These get their place in the week before the small things. */
export const isRock = (t: Pick<Task, 'frogDay' | 'priority' | 'goalId' | 'projectId'>, active: Set<string>, goalOf: (project: string) => string | null | undefined) =>
  t.frogDay !== null || t.priority === 3 || active.has(t.goalId ?? (t.projectId ? goalOf(t.projectId) : null) ?? '');
export const isOpen = (t: Pick<Task, 'status'>) => t.status !== 'done' && t.status !== 'dropped';

export interface Placed<T> { item: T; lane: number; lanes: number }
/** Things at the same time stand side by side, each group only as narrow as it must be. */
export function lanes<T extends { start: number; end: number }>(items: T[]): Placed<T>[] {
  const out: Placed<T>[] = [];
  let group: Placed<T>[] = [], ends: number[] = [], until = -1;
  const close = () => { for (const g of group) g.lanes = ends.length; group = []; ends = []; };
  for (const item of [...items].sort((a, b) => a.start - b.start || b.end - a.end)) {
    if (item.start >= until) close();
    let lane = ends.findIndex((e) => e <= item.start);
    if (lane < 0) lane = ends.length;
    // Very short items still need room for their title.
    ends[lane] = Math.max(item.end, item.start + 20);
    until = Math.max(group.length ? until : -1, ends[lane]!);
    const p = { item, lane, lanes: 1 };
    group.push(p);
    out.push(p);
  }
  close();
  return out;
}

export const snap = (min: number, step = 15) => Math.round(min / step) * step;

/** The short version leaves optional steps out and uses the short time where one is given, as on the phone. */
export function routineSeconds(steps: Pick<RoutineStep, 'durationSec' | 'shortSec' | 'optional'>[], version: 'full' | 'short'): number {
  return steps.filter((s) => version === 'full' || !s.optional).reduce((n, s) => n + (version === 'short' ? s.shortSec ?? s.durationSec : s.durationSec), 0);
}

export type SortKey = 'title' | 'priority' | 'estimateMin' | 'dueDay' | 'scheduledDay' | 'project' | 'area' | 'status' | 'sortOrder';
export interface TaskFilter { status: 'open' | 'inbox' | 'someday' | 'done' | 'all'; text: string; project: string; area: string; tag: string; priority: string; when: 'any' | 'overdue' | 'today' | 'week' | 'none' }
export const noFilter: TaskFilter = { status: 'open', text: '', project: '', area: '', tag: '', priority: '', when: 'any' };

export function matches(t: Task, f: TaskFilter, today: string, weekEnd: string, areaOf: (t: Task) => string | null): boolean {
  if (f.status === 'open' ? !isOpen(t) : f.status !== 'all' && t.status !== f.status) return false;
  if (f.project && (f.project === '-' ? t.projectId !== null : t.projectId !== f.project)) return false;
  if (f.area && (f.area === '-' ? areaOf(t) !== null : areaOf(t) !== f.area)) return false;
  if (f.tag && !t.tags.includes(f.tag)) return false;
  if (f.priority && t.priority !== Number(f.priority)) return false;
  const next = [t.scheduledDay, t.dueDay].filter((d): d is string => d !== null).sort()[0];
  if (f.when === 'none' && next) return false;
  if (f.when === 'overdue' && !(next && next < today && isOpen(t))) return false;
  if (f.when === 'today' && !(next && next <= today)) return false;
  if (f.when === 'week' && !(next && next <= weekEnd)) return false;
  const q = f.text.trim().toLowerCase();
  return !q || q.split(/\s+/).every((w) => t.title.toLowerCase().includes(w) || t.notes.toLowerCase().includes(w) || t.tags.some((x) => `#${x}`.toLowerCase().includes(w)));
}
