import { useEffect, useRef, useSyncExternalStore } from 'react';

/** Hash routes: the phone serves one page and never needs to know them. */
export type Place = 'bridge' | 'planner' | 'tasks' | 'routines' | 'insights' | 'import' | 'goals' | 'rules' | 'review' | 'station' | 'wall' | 'print' | 'data' | 'learn';
/** Addresses an earlier version used still lead somewhere sensible. */
const moved: Record<string, Place> = { today: 'bridge', plan: 'planner', progress: 'station', reset: 'review', timer: 'wall' };
const read = () => { const p = location.hash.replace(/^#\/?/, '') || 'bridge'; return moved[p] ?? (p as Place); };
export const go = (p: Place) => { location.hash = `/${p}`; };
export const usePlace = () => useSyncExternalStore((f) => { window.addEventListener('hashchange', f); return () => window.removeEventListener('hashchange', f); }, read);

/** Small shared view state: which task is open, which dialog is up. */
export interface Asking { task: string; why: 'step' | 'limit'; then: () => void }
type Ui = { task: string | null; stuck: string | null; ask: Asking | null; dialog: null | 'palette' | 'keys' | 'capture' | 'data' };
let ui: Ui = { task: null, stuck: null, ask: null, dialog: null };
const subs = new Set<() => void>();
export const setUi = (p: Partial<Ui>) => { ui = { ...ui, ...p }; subs.forEach((f) => f()); };
export const useUi = () => useSyncExternalStore((f) => { subs.add(f); return () => subs.delete(f); }, () => ui);

/** A command from the palette that the target workspace carries out once it is on screen. */
let intent: string | null = null;
const wishes = new Set<() => void>();
export const wish = (p: Place, name: string) => { intent = name; go(p); wishes.forEach((f) => f()); };
export function useIntent(name: string, f: () => void) {
  const ref = useRef(f);
  ref.current = f;
  useEffect(() => {
    const look = () => { if (intent === name) { intent = null; ref.current(); } };
    look();
    wishes.add(look);
    return () => { wishes.delete(look); };
  }, [name]);
}

export type Theme = 'dark' | 'light';
const mq = globalThis.matchMedia?.('(prefers-color-scheme: light)');
let chosen: Theme | null = null;
export const applyTheme = (t?: Theme) => { if (t) chosen = t; document.documentElement.dataset.theme = chosen ?? (mq?.matches ? 'light' : 'dark'); };
export const toggleTheme = () => applyTheme(document.documentElement.dataset.theme === 'light' ? 'dark' : 'light');
mq?.addEventListener('change', () => applyTheme());
