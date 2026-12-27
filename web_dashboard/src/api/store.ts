import { QueryClient } from '@tanstack/react-query';
import { useMemo } from 'react';
import { create } from 'zustand';
import { tr, type Msg } from '../i18n';
import { uuid } from '../lib/id';
import { api, ApiError, get, post, type Bootstrap, type Change, type CommandReply, type GameEvent, type PhoneState } from './client';
import { applyChanges, canQueue, optimistic, type Tables } from './optimistic';
import type { EntityMap, EntityName } from './types.gen';

export type Connection = 'starting' | 'unpaired' | 'online' | 'asleep' | 'lost' | 'stopped' | 'revoked';
export interface PendingOp { opId: string; name: string; args: Record<string, unknown>; at: number; sent?: boolean }
export interface ConflictInfo { op: PendingOp; type: EntityName; id: string; revision: number; fields: Record<string, { current: unknown; wanted: unknown }> }
export interface Toast { id: number; text: string; tone: 'info' | 'error'; undo?: string }
export interface Celebration { id: number; event: GameEvent }

interface State {
  connection: Connection;
  browser: { name: string; trusted: boolean } | null;
  phone: PhoneState | null;
  /** What the phone last said. */
  base: Tables;
  /** Base plus the edits still on their way. This is what every screen shows. */
  tables: Tables;
  pending: PendingOp[];
  conflicts: ConflictInfo[];
  undo: string[];
  toasts: Toast[];
  celebrations: Celebration[];
  phoneAsk: { id: string; state: string } | null;
  clockSkew: number;
}

export const queryClient = new QueryClient({ defaultOptions: { queries: { staleTime: Infinity, retry: false, networkMode: 'always', refetchOnWindowFocus: false, gcTime: 600000 } } });
export const useApp = create<State>(() => ({
  connection: 'starting', browser: null, phone: null, base: {}, tables: {}, pending: [], conflicts: [], undo: [], toasts: [], celebrations: [], phoneAsk: null, clockSkew: 0,
}));
const set = useApp.setState, state = useApp.getState;

let toastId = 0;
export function toast(text: string, o: { tone?: 'info' | 'error'; undo?: string } = {}) {
  const t: Toast = { id: ++toastId, text, tone: o.tone ?? 'info', undo: o.undo };
  set((s) => ({ toasts: [...s.toasts.slice(-2), t] }));
  setTimeout(() => dismissToast(t.id), t.tone === 'error' ? 7000 : 5000);
}
export const dismissToast = (id: number) => set((s) => ({ toasts: s.toasts.filter((t) => t.id !== id) }));
export const nextCelebration = () => set((s) => ({ celebrations: s.celebrations.slice(1) }));

// ---- queue ------------------------------------------------------------------------------------

const KEY = 'apogee.unsent';
/** Only a trusted browser may keep anything after the tab closes. */
function persist() {
  const s = state();
  try {
    if (s.browser?.trusted && s.pending.length) localStorage.setItem(KEY, JSON.stringify(s.pending));
    else localStorage.removeItem(KEY);
  } catch {
    /* private window */
  }
}
function rebuild(base: Tables, pending: PendingOp[]): Tables {
  const today = state().phone?.today ?? '';
  return pending.reduce((t, op) => applyChanges(t, optimistic(op.name, op.args, t, today) ?? []), base);
}
function setQueue(pending: PendingOp[], base = state().base) {
  set({ pending, base, tables: rebuild(base, pending) });
  persist();
}
export const exportQueue = () => JSON.stringify({ format: 'apogee-unsent', version: 1, ops: state().pending.map(({ sent: _, ...o }) => o) }, null, 2);
export function importQueue(text: string): number {
  const j = JSON.parse(text) as { format?: string; ops?: PendingOp[] };
  if (j.format !== 'apogee-unsent' || !Array.isArray(j.ops)) throw new Error('format');
  const known = new Set(state().pending.map((o) => o.opId));
  const ops = j.ops.filter((o) => typeof o.opId === 'string' && canQueue(o.name, o.args) && !known.has(o.opId));
  setQueue([...state().pending, ...ops]);
  void flush();
  return ops.length;
}

let flushing: Promise<void> | null = null;
export function flush(): Promise<void> {
  flushing ??= doFlush().finally(() => (flushing = null));
  return flushing;
}
async function doFlush() {
  while (state().connection === 'online' && state().pending.length) {
    const op = state().pending[0]!;
    try {
      const r = await post<CommandReply>('commands', { name: op.name, args: op.args, opId: op.opId });
      const s = state();
      setQueue(s.pending.filter((p) => p.opId !== op.opId), applyChanges(s.base, r.changes));
      settle(op.opId, { ok: r });
      after(r);
    } catch (e) {
      const err = e as ApiError;
      if (err.unreachable || err.status === 429 || err.status === 401) {
        if (err.status === 429) await new Promise((r) => setTimeout(r, 1500));
        else return;
        continue;
      }
      setQueue(state().pending.filter((p) => p.opId !== op.opId));
      if (err.status === 409) set((s) => ({ conflicts: [...s.conflicts, { op, ...(err.detail as unknown as Omit<ConflictInfo, 'op'>) }] }));
      else if (!waiting.has(op.opId)) toast(tr(err.message), { tone: 'error' });
      settle(op.opId, { error: err });
    }
  }
}

const waiting = new Map<string, { resolve: (r: CommandReply | null) => void; reject: (e: Error) => void }>();
function settle(opId: string, r: { ok?: CommandReply; error?: ApiError }) {
  const w = waiting.get(opId);
  waiting.delete(opId);
  if (!w) return;
  if (r.ok) w.resolve(r.ok);
  else if (r.error?.status === 409) w.resolve(null);
  else w.reject(r.error!);
}

function after(r: CommandReply) {
  if (r.undoable) set((s) => ({ undo: [...s.undo.filter((o) => o !== r.opId), r.opId].slice(-20) }));
  celebrate(r.events);
  refreshSoon();
}

const BIG = new Set(['levelUp', 'rankUp', 'divisionUp', 'moduleUp', 'bossDefeated', 'questDone', 'achievement', 'goalReached', 'dayComplete', 'streak', 'milestone']);
let celebrationId = 0;
function celebrate(events: GameEvent[]) {
  const e = events.filter((x) => BIG.has(x.kind)).map((event) => ({ id: ++celebrationId, event }));
  if (e.length) set((s) => ({ celebrations: [...s.celebrations, ...e].slice(-5) }));
}

/**
 * The one way the dashboard changes anything. Task and plan edits show at once and may wait for a sleeping phone;
 * everything else needs the phone awake.
 */
export async function run(name: string, args: Record<string, unknown> = {}, o: { toast?: boolean } = {}): Promise<CommandReply | null> {
  const s = state();
  const a = withBase(name, args, s.tables);
  if (!canQueue(name, a)) {
    if (s.connection !== 'online') {
      toast(tr('This needs the phone. Open Apogee and try again.'), { tone: 'error' });
      return null;
    }
    await flush();
    try {
      const r = await post<CommandReply>('commands', { name, args: a, opId: uuid() });
      set((x) => {
        const base = applyChanges(x.base, r.changes);
        return { base, tables: rebuild(base, x.pending) };
      });
      after(r);
      if (o.toast !== false && r.label.t) toast(tr(r.label.t, r.label.a), { undo: r.undoable ? r.opId : undefined });
      return r;
    } catch (e) {
      const err = e as ApiError;
      toast(tr(err.message), { tone: 'error' });
      return null;
    }
  }
  const op: PendingOp = { opId: uuid(), name, args: a, at: Date.now() };
  setQueue([...s.pending, op]);
  if (state().connection !== 'online') return null;
  const reply = new Promise<CommandReply | null>((resolve, reject) => waiting.set(op.opId, { resolve, reject }));
  void flush().then(() => {
    // The connection dropped half-way: the edit stays queued.
    if (waiting.has(op.opId) && state().connection !== 'online') settleQuietly(op.opId);
  });
  try {
    const r = await reply;
    if (r && o.toast !== false && r.label.t) toast(tr(r.label.t, r.label.a), { undo: r.undoable ? r.opId : undefined });
    return r;
  } catch (e) {
    toast(tr((e as Error).message), { tone: 'error' });
    return null;
  }
}
function settleQuietly(opId: string) {
  waiting.get(opId)?.resolve(null);
  waiting.delete(opId);
}

/** Remembers what the editor saw, so a change on both sides is noticed instead of overwritten. */
function withBase(name: string, args: Record<string, unknown>, t: Tables): Record<string, unknown> {
  if (name === 'entity.update') {
    const e = t[args.type as EntityName]?.[args.id as string] as unknown as Record<string, unknown> | undefined;
    if (!e || args.revision !== undefined) return args;
    return { ...args, revision: e.revision, base: Object.fromEntries(Object.keys(args.patch as object).map((k) => [k, e[k]])) };
  }
  if (name === 'task.schedule' && args.id && !args.force) {
    const e = t.task?.[args.id as string];
    return e ? { ...args, base: { scheduledDay: e.scheduledDay, scheduledMin: e.scheduledMin } } : args;
  }
  if ((name === 'task.create' || name === 'task.capture' || name === 'entity.create') && !args.id) return { ...args, id: uuid() };
  if (name === 'task.duplicate' && !args.newId) return { ...args, newId: uuid() };
  return args;
}

export function resolveConflict(c: ConflictInfo, keep: 'mine' | 'theirs') {
  set((s) => ({ conflicts: s.conflicts.filter((x) => x !== c) }));
  if (keep === 'theirs') return;
  if (c.op.name === 'task.schedule') void run('task.schedule', { ...c.op.args, base: undefined, force: true });
  else void run('entity.update', { type: c.type, id: c.id, patch: Object.fromEntries(Object.entries(c.fields).map(([k, v]) => [k, v.wanted])) });
}

/** One undo after the other. Sent side by side, two quick key presses could reach the phone in the wrong order. */
let undoing: Promise<void> = Promise.resolve();
export function undoLast(opId?: string): Promise<void> {
  const next = undoing.then(() => undoOne(opId));
  undoing = next.catch(() => undefined);
  return next;
}

async function undoOne(opId?: string) {
  await flush();
  const id = opId ?? state().undo.at(-1);
  if (!id) return toast(tr('Nothing to undo.'));
  set((s) => ({ undo: s.undo.filter((o) => o !== id) }));
  const r = await run('undo', { opId: id }, { toast: false });
  if (r) toast(tr('Undone'));
}

// ---- live connection --------------------------------------------------------------------------

export async function load(): Promise<void> {
  const b = await get<Bootstrap>('bootstrap');
  const { entities, browser, ...phone } = b;
  const base: Tables = {};
  for (const [type, list] of Object.entries(entities)) (base as Record<string, unknown>)[type] = Object.fromEntries((list as { id: string }[]).map((e) => [e.id, e]));
  let pending = state().pending;
  if (browser.trusted && !pending.length) {
    try {
      pending = (JSON.parse(localStorage.getItem(KEY) ?? '[]') as PendingOp[]).filter((o) => canQueue(o.name, o.args));
    } catch {
      pending = [];
    }
  }
  set({ phone, browser, base, pending, clockSkew: phone.now - Date.now() });
  set({ tables: rebuild(base, pending) });
  void queryClient.invalidateQueries();
}

let refreshTimer: ReturnType<typeof setTimeout> | undefined;
export function refreshSoon() {
  clearTimeout(refreshTimer);
  refreshTimer = setTimeout(() => {
    void queryClient.invalidateQueries();
    get<PhoneState>('state').then((phone) => set({ phone, clockSkew: phone.now - Date.now() }), () => {});
  }, 120);
}

let socket: WebSocket | null = null;
let retry = 0;
let retryTimer: ReturnType<typeof setTimeout> | undefined;
export function connect() {
  clearTimeout(retryTimer);
  socket?.close();
  const ws = new WebSocket(`ws://${location.host}/api/v1/live`);
  socket = ws;
  ws.onmessage = (e) => {
    const m = JSON.parse(e.data as string) as { t: string; reason?: string; today?: string; changes?: Change[]; events?: GameEvent[]; opId?: string; origin?: string; label?: Msg; id?: string; state?: string };
    if (m.t === 'hello') {
      load().then(
        () => {
          retry = 0;
          set({ connection: 'online' });
          void flush();
        },
        () => ws.close(),
      );
    } else if (m.t === 'update') {
      const s = state();
      const base = applyChanges(s.base, m.changes ?? []);
      set({ base, tables: rebuild(base, s.pending) });
      if (m.today && s.phone && m.today !== s.phone.today) void load();
      if (m.events?.some((x) => x.kind === 'restored' || x.kind === 'settings')) void load();
      if (m.origin === 'phone') celebrate(m.events ?? []);
      refreshSoon();
    } else if (m.t === 'phoneRequest') {
      set({ phoneAsk: { id: m.id!, state: m.state! } });
    } else if (m.t === 'bye') {
      set({ connection: m.reason === 'revoked' ? 'revoked' : m.reason === 'stopped' ? 'stopped' : 'asleep' });
    }
  };
  ws.onclose = (e) => {
    if (socket !== ws) return;
    socket = null;
    const c = state().connection;
    if (c === 'revoked' || e.code === 4001) return set({ connection: 'revoked' });
    if (c === 'online') set({ connection: 'lost' });
    else if (c === 'starting') {
      // Never connected in this tab: find out whether this browser is still known.
      void start();
      return;
    }
    retryTimer = setTimeout(connect, Math.min(4000, 400 * 1.6 ** retry++));
  };
}
export const retryNow = () => {
  retry = 0;
  connect();
};

/** Tells the phone that somebody is here, so the automatic stop only happens when nobody is. */
let lastActive = 0;
function active() {
  if (Date.now() - lastActive < 30000 || socket?.readyState !== WebSocket.OPEN) return;
  lastActive = Date.now();
  socket.send('{"t":"active"}');
}

export async function start() {
  try {
    const h = await get<{ paired: boolean }>('hello');
    if (h.paired) connect();
    else set({ connection: 'unpaired' });
  } catch {
    retryTimer = setTimeout(() => void start(), 1500);
  }
}
export async function leave() {
  await api('DELETE', 'session').catch(() => {});
  setQueue([]);
  location.reload();
}

export function install() {
  for (const e of ['pointerdown', 'keydown']) window.addEventListener(e, active, { passive: true });
  window.addEventListener('online', retryNow);
  document.addEventListener('visibilitychange', () => {
    if (document.visibilityState === 'visible' && ['asleep', 'lost', 'stopped'].includes(state().connection)) retryNow();
  });
  // Closing now would lose edits the phone has not seen.
  window.addEventListener('beforeunload', (e) => {
    if (state().pending.length) e.preventDefault();
  });
  void start();
}

// ---- reading ----------------------------------------------------------------------------------

const EMPTY: Record<string, never> = {};
export function useTable<K extends EntityName>(type: K): Record<string, EntityMap[K]> {
  return useApp((s) => s.tables[type] ?? (EMPTY as Record<string, EntityMap[K]>)) as Record<string, EntityMap[K]>;
}
export function useList<K extends EntityName>(type: K, keep?: (e: EntityMap[K]) => boolean, deps: unknown[] = []): EntityMap[K][] {
  const t = useTable(type);
  return useMemo(() => {
    const l = Object.values(t) as EntityMap[K][];
    const f = keep ? l.filter(keep) : l;
    return f.sort((a, b) => ((a as { sortOrder?: number }).sortOrder ?? 0) - ((b as { sortOrder?: number }).sortOrder ?? 0));
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [t, ...deps]);
}
export const useToday = () => useApp((s) => s.phone?.today ?? '1970-01-01');
export const useOnline = () => useApp((s) => s.connection === 'online');
