import { expect, test } from 'vitest';
import type { Milestone } from '../api/types.gen';
import { rowsFor, tooEarly } from '../workspaces/GoalMap';
import { elapsedMs } from '../api/wall';
import { clock } from '../workspaces/Wall';

test('labels share a line only when they do not touch', () => {
  expect(rowsFor([{ at: 0, width: 100 }, { at: 50, width: 100 }, { at: 100, width: 20 }, { at: 160, width: 10 }])).toEqual([0, 1, 0, 0]);
});
test('a milestone is too early only against open ones it waits for', () => {
  const m = (id: string, dueDay: string | null, o: Partial<Milestone> = {}) => ({ id, dueDay, dependsOn: [], doneAt: null, ...o }) as unknown as Milestone;
  const a = m('a', '2026-02-01'), b = m('b', '2026-01-10', { dependsOn: ['a'] }), all = { a, b };
  expect(tooEarly(b, all)).toEqual([a]);
  expect(tooEarly(b, { a: m('a', '2026-02-01', { doneAt: 1 }), b })).toEqual([]);
  expect(tooEarly(m('b', null, { dependsOn: ['a'] }), all)).toEqual([]);
});
test('the wall counts like the phone', () => {
  const s = { startedAt: 1000, pausedMs: 5000, pausedAt: null as number | null, endedAt: null };
  expect(elapsedMs(s, 66000)).toBe(60000);
  expect(elapsedMs({ ...s, pausedAt: 36000 }, 99000)).toBe(30000);
  expect([clock(0), clock(1499), clock(3661), clock(-4)]).toEqual(['00:00', '24:59', '1:01:01', '00:00']);
});
