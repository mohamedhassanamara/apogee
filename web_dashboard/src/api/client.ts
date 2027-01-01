import type { Msg } from '../i18n';
import type { EntityMap, EntityName, Quest, Season, StationModule } from './types.gen';

export interface Change {
  type: EntityName;
  id: string;
  data: Record<string, unknown> | null;
}
export interface GameEvent {
  kind: string;
  [k: string]: unknown;
}
export interface StationState {
  xp: number; level: number; levelFrom: number; levelTo: number;
  rank: string; rankIndex: number; division: number; rankProgress: number;
  coins: number; altitude: number; highest: number; nextMilestone: number;
  streak: { current: number; longest: number; shields: number };
  modules: (StationModule & { level: number; dim: boolean; title: string; hint: string })[];
  quests: Quest[];
}
/** The running season. `week` is 0 before the start and 13 when the twelve weeks are over. */
export interface SeasonState { season: Season; week: number; endDay: string; strong: number; strongNeeded: number; scores: Record<string, { planned: number; done: number; strong: boolean }> }
export interface PhoneState {
  today: string; now: number; utcOffsetMin: number; dayStartMin: number;
  settings: { peak: string; workStart: number; workEnd: number; workDays: number[]; bufferMin: number; dayStartMin: number; accent: string; learned: string[]; offered: string[]; tipDay: string; firstDay: string; focusMin: number; openLimit: number; stepAsked: string[] };
  ageBand: string; notesVisible: boolean; healthVisible: boolean;
  season: SeasonState | null; identities: { name: string; week: number; total: number }[];
  station: StationState; reclaimedWeekMin: number;
  sleep: { nights: number; averageMin: number; consistency: number | null; shortfallMin: number } | null;
}
export interface Bootstrap extends PhoneState {
  browser: { name: string; trusted: boolean };
  entities: { [K in EntityName]?: EntityMap[K][] };
}
export interface CommandReply {
  opId: string; value: unknown; label: Msg; changes: Change[]; events: GameEvent[]; undoable: boolean; replayed: boolean;
}
export interface Slot { kind: 'task' | 'routine' | 'block'; id: string; title: string; start: number; end: number; fixed: boolean }
export interface DayPlan {
  day: string;
  window: { start: number; end: number };
  work: { start: number; end: number } | null;
  night: { wakeMin: number; bedOffset: number; windDownOffset: number; targetMin: number };
  slots: Slot[];
  capacity: { freeMin: number; plannedMin: number; overMin: number; moveIds: string[] };
}
export interface Placement { taskId: string; day: string; start: number; end: number; reason: Msg }
export interface PlanPreview { placed: Placement[]; unplaced: Record<string, Msg> }
export interface Pace { status: 'ahead' | 'onPace' | 'behind' | 'noDeadline' | 'reached'; progress: number; expected: number; explanation: Msg; perWeekNeeded: number | null }
export type Series = Record<string, Record<string, number>>;
export interface Insights {
  from: string; to: string; measures: Record<string, Msg>; series: Series; timeByArea: Record<string, number>;
  plannedVsActual: { day: string; planned: number; actual: number; n: number }[];
}
export interface LinkReply {
  days: number; minDays: number; enough: boolean; r: number | null; strength: string | null; text: Msg | null;
  points: { day: string; a: number; b: number }[];
}
export interface AiPreview {
  ok: boolean;
  goals: Record<string, unknown>[]; projects: Record<string, unknown>[]; tasks: Record<string, unknown>[]; habits: Record<string, unknown>[]; routines: Record<string, unknown>[];
  problems: { blocking: boolean; message: Msg }[];
}

export class ApiError extends Error {
  constructor(readonly status: number, readonly code: string, message: string, readonly detail: Record<string, unknown> = {}) {
    super(message);
  }
  /** The phone did not answer at all, as opposed to answering "no". */
  get unreachable() {
    return this.status === 0;
  }
}

/** Practices answer here themselves, so nothing they do can leave the browser. */
let pretend: ((method: string, path: string, body: unknown) => Promise<unknown>) | null = null;
export const pretendPhone = (f: typeof pretend) => { pretend = f; };

export async function api<T>(method: string, path: string, body?: unknown, patience = 15000): Promise<T> {
  if (pretend) return pretend(method, path, body) as Promise<T>;
  const stop = new AbortController();
  const timer = setTimeout(() => stop.abort(), patience);
  let r: Response;
  try {
    r = await fetch(`/api/v1/${path}`, {
      method,
      signal: stop.signal,
      credentials: 'same-origin',
      headers: method === 'GET' ? undefined : { 'content-type': 'application/json' },
      body: method === 'GET' ? undefined : JSON.stringify(body ?? {}),
    });
  } catch {
    throw new ApiError(0, 'offline', 'The phone does not answer.');
  } finally {
    clearTimeout(timer);
  }
  const j = (await r.json().catch(() => ({}))) as { error?: { code: string; message: string } };
  if (!r.ok) throw new ApiError(r.status, j.error?.code ?? 'error', j.error?.message ?? r.statusText, j.error);
  return j as T;
}
export const get = <T,>(path: string, patience?: number) => api<T>('GET', path, undefined, patience);
export const post = <T,>(path: string, body?: unknown, patience?: number) => api<T>('POST', path, body, patience);
