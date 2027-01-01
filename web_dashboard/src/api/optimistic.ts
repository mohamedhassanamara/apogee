import type { Change } from './client';
import type { EntityMap, EntityName, Task } from './types.gen';

export type Tables = { [K in EntityName]?: Record<string, EntityMap[K]> };
type Args = Record<string, unknown>;

const merge = (t: Tables, type: EntityName, id: string, patch: Args): Change[] => {
  const e = t[type]?.[id];
  return e ? [{ type, id, data: { ...e, ...patch } as Record<string, unknown> }] : [];
};
const idsOf = (a: Args) => (a.ids as string[] | undefined) ?? [a.id as string];

export const newTask = (id: string, d: Partial<Task>): Task => ({
  id, createdAt: Date.now(), updatedAt: Date.now(), revision: 0, deletedAt: null,
  title: '', notes: '', areaId: null, projectId: null, goalId: null, status: d.scheduledDay || d.projectId ? 'todo' : 'inbox', priority: 0,
  estimateMin: null, actualMin: 0, energy: null, dueDay: null, scheduledDay: null, scheduledMin: null, locked: false, recurrence: null, seriesId: null,
  tags: [], blockedBy: [], focusDay: null, frogDay: null, cue: null, postponeCount: 0, stuckHandledAt: 0, completedAt: null, completedDay: null, sortOrder: Date.now() / 1000, ...d,
});

/**
 * What a task or plan edit will look like once the phone has it. Commands listed here can also be made while the phone sleeps;
 * null means the command needs the phone. The phone's answer always replaces this guess.
 */
export function optimistic(name: string, a: Args, t: Tables, today: string): Change[] | null {
  switch (name) {
    case 'entity.update':
      if (!['task', 'timeBlock', 'subtask', 'goal', 'project', 'milestone', 'rule'].includes(a.type as string)) return null;
      return merge(t, a.type as EntityName, a.id as string, a.patch as Args);
    case 'entity.updateMany':
      return (a.ids as string[]).flatMap((id) => merge(t, a.type as EntityName, id, a.patch as Args));
    case 'entity.delete':
      return idsOf(a).map((id) => ({ type: a.type as EntityName, id, data: null }));
    case 'entity.create':
      if (a.type !== 'timeBlock' && a.type !== 'subtask') return null;
      return [{ type: a.type, id: a.id as string, data: { id: a.id, createdAt: Date.now(), updatedAt: Date.now(), revision: 0, deletedAt: null, kind: 'event', locked: false, taskId: null, externalId: null, color: null, done: false, sortOrder: Date.now() / 1000, ...(a.data as Args) } }];
    case 'task.create':
      return [{ type: 'task', id: a.id as string, data: newTask(a.id as string, a.data as Partial<Task>) as unknown as Args }];
    case 'task.capture':
      return [{ type: 'task', id: a.id as string, data: newTask(a.id as string, { title: a.text as string, ...(a.data as Args) }) as unknown as Args }];
    case 'task.duplicate': {
      const src = t.task?.[a.id as string];
      if (!src) return [];
      return [{ type: 'task', id: a.newId as string, data: { ...src, id: a.newId, status: 'todo', completedAt: null, completedDay: null, scheduledDay: (a.day as string) ?? src.scheduledDay, scheduledMin: (a.min as number) ?? src.scheduledMin } }];
    }
    case 'task.complete':
      return idsOf(a).flatMap((id) => merge(t, 'task', id, { status: 'done', completedAt: Date.now(), completedDay: today }));
    case 'task.drop':
      return merge(t, 'task', a.id as string, { status: 'dropped', completedAt: Date.now(), completedDay: today });
    case 'task.reopen':
      return merge(t, 'task', a.id as string, { status: 'todo', completedAt: null, completedDay: null });
    case 'task.status':
      return idsOf(a).flatMap((id) => merge(t, 'task', id, a.status === 'todo' ? { status: 'todo' } : { status: a.status, scheduledDay: null, scheduledMin: null, focusDay: null }));
    case 'task.schedule':
      return idsOf(a).flatMap((id) => {
        const s = t.task?.[id]?.status;
        return merge(t, 'task', id, {
          scheduledDay: a.day ?? null,
          ...(a.keepTime ? {} : { scheduledMin: a.min ?? null }),
          ...(a.estimateMin ? { estimateMin: a.estimateMin } : {}),
          ...(a.day && (s === 'inbox' || s === 'someday') ? { status: 'todo' } : {}),
        });
      });
    case 'plan.apply':
      return (a.placements as { taskId: string; day: string; start: number }[]).flatMap((p) => merge(t, 'task', p.taskId, { status: 'todo', scheduledDay: p.day, scheduledMin: p.start }));
    default:
      return null;
  }
}

/** Commands that may wait in the queue. */
export const canQueue = (name: string, a: Args) => optimistic(name, a, {}, '') !== null;

export function applyChanges(t: Tables, changes: Change[]): Tables {
  if (!changes.length) return t;
  const out: Record<string, Record<string, unknown>> = { ...(t as Record<string, Record<string, unknown>>) };
  const copied = new Set<string>();
  for (const c of changes) {
    if (!copied.has(c.type)) {
      out[c.type] = { ...out[c.type] };
      copied.add(c.type);
    }
    if (!c.data || c.data.deletedAt) delete out[c.type]![c.id];
    else out[c.type]![c.id] = c.data;
  }
  return out as Tables;
}
