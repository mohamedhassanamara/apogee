import { ApiError, type AiPreview, type Bootstrap, type Change, type CommandReply, type DayPlan, type Insights, type LinkReply, type PlanPreview } from '../api/client';
import { applyChanges, optimistic, type Tables } from '../api/optimistic';
import type { EntityName, Routine, RoutineStep, Task } from '../api/types.gen';
import { uuid } from '../lib/id';
import { isOpen, minutesOf } from '../lib/plan';
import raw from './practice.gen.json';

type Args = Record<string, unknown>;
interface Sample { bootstrap: Bootstrap; days: DayPlan[]; goals: unknown; review: unknown; insights: Insights; links: Record<string, LinkReply>; autoplan: PlanPreview; prompt: string }
const sample = raw as unknown as Sample;
const today = sample.bootstrap.today;

/** A phone that only exists in this tab. It answers from sample data and forgets everything when the tab closes. */
export function samplePhone() {
  let tables: Tables = {}, past = new Map<string, Change[]>();
  const reset = () => {
    past = new Map();
    tables = Object.fromEntries(Object.entries(sample.bootstrap.entities).map(([k, l]) => [k, Object.fromEntries((l as { id: string }[]).map((e) => [e.id, e]))])) as Tables;
  };
  reset();
  const of = (type: EntityName, id: string) => (tables[type] as Record<string, Args> | undefined)?.[id];
  const blank = (id: string) => ({ id, createdAt: Date.now(), updatedAt: Date.now(), revision: 0, deletedAt: null });

  function changesOf(name: string, a: Args): { changes: Change[]; value?: unknown } {
    if (name === 'undo') return { changes: past.get(a.opId as string) ?? [] };
    if (name === 'routine.save') {
      const id = (a.id as string) ?? uuid(), old = Object.values(tables.routineStep ?? {}).filter((s) => s.routineId === id);
      const routine = { ...blank(id), sortOrder: 99, ...of('routine', id), ...(a.data as Args) } as unknown as Routine;
      const steps = (a.steps as Args[]).map((s, i) => ({ ...blank((s.id as string) ?? uuid()), ...s, id: (s.id as string) ?? uuid(), routineId: id, sortOrder: i }) as unknown as RoutineStep);
      return { value: routine, changes: [{ type: 'routine', id, data: { ...routine } }, ...old.map((s): Change => ({ type: 'routineStep', id: s.id, data: null })), ...steps.map((s): Change => ({ type: 'routineStep', id: s.id, data: { ...s } }))] };
    }
    if (name === 'ai.import') {
      const p = read(a.text as string), skip = new Set(a.skip as string[]);
      return { changes: p.tasks.flatMap((t, i) => (skip.has(`tasks:${i}`) ? [] : optimistic('task.create', { id: uuid(), data: { title: t.title, estimateMin: t.estimateMin ?? null } as Partial<Task> }, tables, today)!)) };
    }
    if (name === 'focus.sync') return { changes: [] };
    const guess = optimistic(name, a, tables, today);
    if (!guess) throw new ApiError(400, 'practice', 'This is not part of the practice.');
    return { changes: guess };
  }

  function command(name: string, a: Args, opId: string): CommandReply {
    const { changes, value } = changesOf(name, a);
    const back = changes.map((c): Change => ({ type: c.type, id: c.id, data: of(c.type, c.id) ?? null }));
    const next = changes.map((c) => (c.data ? { ...c, data: { ...c.data, revision: ((c.data.revision as number) ?? 0) + 1 } } : c));
    tables = applyChanges(tables, next);
    if (name !== 'undo') past.set(opId, back);
    return { opId, value: value ?? null, label: { t: '' }, changes: next, events: [], undoable: name !== 'undo' && next.length > 0, replayed: false };
  }

  const days = (from: string, to: string) => sample.days.filter((d) => d.day >= from && d.day <= to).map((d) => {
    const plannedMin = Object.values(tables.task ?? {}).filter((t) => t.scheduledDay === d.day && isOpen(t)).reduce((n, t) => n + minutesOf(t), 0);
    return { ...d, capacity: { ...d.capacity, plannedMin, overMin: Math.max(0, plannedMin - d.capacity.freeMin) } };
  });

  async function answer(_: string, path: string, body: unknown): Promise<unknown> {
    const [route, query] = path.split('?'), q = new URLSearchParams(query), b = (body ?? {}) as Args;
    switch (route) {
      case 'bootstrap': {
        const phone = { ...sample.bootstrap, browser: { name: 'Practice', trusted: false } };
        return { ...phone, entities: Object.fromEntries(Object.entries(tables).map(([k, t]) => [k, Object.values(t as object)])) };
      }
      case 'state': return sample.bootstrap;
      case 'commands': return command(b.name as string, (b.args ?? {}) as Args, b.opId as string);
      case 'days': return { days: days(q.get('from')!, q.get('to')!) };
      case 'autoplan': return { ...sample.autoplan, placed: sample.autoplan.placed.filter((p) => tables.task?.[p.taskId]?.scheduledMin === null) };
      case 'goals': return sample.goals;
      case 'review': return sample.review;
      case 'insights': {
        const from = q.get('from')!;
        const cut = <T,>(o: Record<string, T>) => Object.fromEntries(Object.entries(o).filter(([d]) => d >= from));
        return { ...sample.insights, from, series: Object.fromEntries(Object.entries(sample.insights.series).map(([k, s]) => [k, cut(s)])), plannedVsActual: sample.insights.plannedVsActual.filter((x) => x.day >= from) };
      }
      case 'insights/link': {
        const a = q.get('a')!, c = q.get('b')!, one = sample.links[`${a}|${c}`], other = sample.links[`${c}|${a}`];
        return one ?? { ...other!, points: other!.points.map((p) => ({ day: p.day, a: p.b, b: p.a })) };
      }
      case 'ai/prompt': return { prompt: sample.prompt };
      case 'ai/preview': return read(b.text as string);
      case 'parse': return { title: b.text, parts: [] };
      default: throw new ApiError(400, 'practice', 'This is not part of the practice.');
    }
  }
  return { answer, reset };
}

function read(text: string): AiPreview {
  const none = { ok: false, goals: [], projects: [], tasks: [], habits: [], routines: [] };
  try {
    const j = JSON.parse(text.slice(text.indexOf('{'), text.lastIndexOf('}') + 1)) as Partial<AiPreview>;
    return { ...none, ok: true, goals: j.goals ?? [], projects: j.projects ?? [], tasks: j.tasks ?? [], habits: j.habits ?? [], routines: j.routines ?? [], problems: [] };
  } catch {
    return { ...none, problems: [{ blocking: true, message: { t: 'There is no plan in this text.' } }] };
  }
}
