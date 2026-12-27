import { useSyncExternalStore } from 'react';

/** Hash routes: the phone serves one page and never needs to know them. */
export type Place = 'bridge' | 'planner' | 'tasks' | 'routines' | 'insights' | 'import' | 'goals' | 'rules' | 'review' | 'station' | 'wall' | 'print' | 'data';
const read = () => (location.hash.replace(/^#\/?/, '') || 'bridge') as Place;
export const go = (p: Place) => { location.hash = `/${p}`; };
export const usePlace = () => useSyncExternalStore((f) => { window.addEventListener('hashchange', f); return () => window.removeEventListener('hashchange', f); }, read);

/** Small shared view state: which task is open, which dialog is up. */
type Ui = { task: string | null; dialog: null | 'palette' | 'keys' | 'capture' | 'data' };
let ui: Ui = { task: null, dialog: null };
const subs = new Set<() => void>();
export const setUi = (p: Partial<Ui>) => { ui = { ...ui, ...p }; subs.forEach((f) => f()); };
export const useUi = () => useSyncExternalStore((f) => { subs.add(f); return () => subs.delete(f); }, () => ui);

export type Theme = 'dark' | 'light';
const mq = window.matchMedia('(prefers-color-scheme: light)');
let chosen: Theme | null = null;
export const applyTheme = (t?: Theme) => { if (t) chosen = t; document.documentElement.dataset.theme = chosen ?? (mq.matches ? 'light' : 'dark'); };
export const toggleTheme = () => applyTheme(document.documentElement.dataset.theme === 'light' ? 'dark' : 'light');
mq.addEventListener('change', () => applyTheme());
