import type { FocusSession } from './types.gen';

/** A focus session this laptop runs by itself while the phone is away. All times are in the clock of the phone. */
export interface WallRecord {
  session: FocusSession;
  /** The revision this laptop took over, or null when the session began here. */
  revision: number | null;
  changedAt: number;
  completeTask: boolean;
  /** The phone may know this session, so even cancelling it has to be told. */
  known: boolean;
  /** Sessions of the phone that make way, as decided by the person. */
  replace: string[];
  /** Why it waits for a decision. */
  held?: { other: string } | { refused: string };
}
export interface Break { from: number; min: number }
export type FocusAction = 'start' | 'pause' | 'resume' | 'extend' | 'finish' | 'cancel';

export const isOpen = (s: Pick<FocusSession, 'status'>) => s.status === 'running' || s.status === 'paused';
export const elapsedMs = (s: Pick<FocusSession, 'pausedAt' | 'endedAt' | 'startedAt' | 'pausedMs'>, now: number) => Math.max(0, (s.pausedAt ?? s.endedAt ?? now) - s.startedAt - s.pausedMs);
/** Same limits as on the phone: never more than planned, and four hours when counting up. */
export const focusedMin = (s: FocusSession, now: number) => Math.min(Math.floor(elapsedMs(s, now) / 60000), s.countUp ? 240 : s.plannedMin);
export const isOver = (s: FocusSession, now: number) => isOpen(s) && !s.countUp && elapsedMs(s, now) >= s.plannedMin * 60000;

/** The logical day of an instant, for a phone that is this far from UTC and starts its day at this minute. */
export const dayAt = (ms: number, p: { utcOffsetMin: number; dayStartMin: number }) => new Date(ms + (p.utcOffsetMin - p.dayStartMin) * 60000).toISOString().slice(0, 10);

export function begin(id: string, a: Record<string, unknown>, now: number, day: string): FocusSession {
  return {
    id, createdAt: now, updatedAt: now, revision: 0, deletedAt: null, logicalDay: day,
    taskId: (a.taskId as string) || null, bookId: null, projectId: null, countUp: a.countUp === true,
    plannedMin: (a.plannedMin as number) ?? 25, breakMin: (a.breakMin as number) ?? 5, intention: (a.intention as string) ?? '', deep: true,
    status: 'running', startedAt: now, endedAt: null, pausedAt: null, pausedMs: 0, focusedMin: 0, outcome: null, distractions: 0,
  };
}

/** What a button does to a running session. */
export function step(s: FocusSession, action: Exclude<FocusAction, 'start'>, a: Record<string, unknown>, now: number): FocusSession {
  const pausedMs = s.pausedMs + (s.pausedAt === null ? 0 : Math.max(0, now - s.pausedAt));
  switch (action) {
    case 'pause': return s.pausedAt === null ? { ...s, status: 'paused', pausedAt: now } : s;
    case 'resume': return s.pausedAt === null ? s : { ...s, status: 'running', pausedAt: null, pausedMs };
    case 'extend': return { ...s, plannedMin: Math.min(240, s.plannedMin + ((a.min as number) ?? 5)) };
    case 'cancel': return { ...s, status: 'abandoned', endedAt: now, pausedAt: null, pausedMs };
    case 'finish': {
      const end = s.countUp ? now : Math.min(now, s.startedAt + s.plannedMin * 60000 + pausedMs);
      return { ...s, status: 'done', endedAt: end, pausedAt: null, pausedMs, focusedMin: focusedMin(s, now), outcome: (a.outcome as FocusSession['outcome']) ?? null };
    }
  }
}

/** A break belongs to a real stretch of focus, not to a session stopped after a minute. */
export const earnsBreak = (s: FocusSession) => !s.countUp && s.breakMin > 0 && s.status === 'done' && s.focusedMin * 2 >= s.plannedMin;

export const syncArgs = (r: WallRecord) => {
  const { id, status, startedAt, endedAt, pausedAt, pausedMs, plannedMin, breakMin, countUp, deep, intention, taskId, bookId, projectId, outcome } = r.session;
  return {
    session: { id, status, startedAt, endedAt, pausedAt, pausedMs, plannedMin, breakMin, countUp, deep, intention, taskId, bookId, projectId, outcome },
    revision: r.revision, changedAt: r.changedAt, completeTask: r.completeTask, replace: r.replace,
  };
};
/** The same state always has the same number, so a retry is recognised by the phone. */
export const syncId = (r: WallRecord) => `focus-${r.session.id}-${r.changedAt}-${r.replace.length}`;

/** Reads records from a file or the browser and leaves out whatever is not one. */
export function readRecords(v: unknown): WallRecord[] {
  if (!Array.isArray(v)) return [];
  return v.filter((r: WallRecord) => {
    const s = r?.session;
    return !!s && typeof s.id === 'string' && Number.isFinite(s.startedAt) && Number.isFinite(s.pausedMs) && Number.isFinite(s.plannedMin) && Number.isFinite(r.changedAt)
      && ['running', 'paused', 'done', 'abandoned'].includes(s.status);
  }).map((r: WallRecord) => ({ session: r.session, revision: r.revision ?? null, changedAt: r.changedAt, completeTask: r.completeTask === true, known: r.known === true, replace: Array.isArray(r.replace) ? r.replace : [] }));
}
