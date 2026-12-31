import raw from './tutorials.gen.json';

/** What the coach does itself when somebody skips a step. */
export type Doing = { click: string; of?: string; nth?: number } | { type: string; nth: number; text: string } | { fill: true };
export interface Step { text: string; ring: string[]; at: string; until?: string[]; skip?: Doing[]; link?: 'online' | 'asleep'; fill?: { ring: string; label: string; text: string } }
export interface Tutorial { id: string; method: string; icon: string; sec: number; title: string; what: string; when: string; how: string; mistake: string; setup: string; offer?: string; tool?: string; steps: Step[] }
/** Written once for both screens in `design/tutorials.json`. */
export const tutorials = raw as unknown as Tutorial[];
export const practiceId = new URLSearchParams(location.search).get('practice');
export const openPractice = (id: string) => { location.href = `./?practice=${id}`; };
