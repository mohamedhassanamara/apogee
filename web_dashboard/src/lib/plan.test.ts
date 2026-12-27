import { expect, test } from 'vitest';
import { newTask } from '../api/optimistic';
import { lanes, matches, noFilter, routineSeconds } from './plan';

test('overlapping items share the width, later ones get it back', () => {
  const p = lanes([{ id: 'a', start: 540, end: 600 }, { id: 'b', start: 570, end: 630 }, { id: 'c', start: 600, end: 640 }, { id: 'd', start: 700, end: 730 }]);
  const by = Object.fromEntries(p.map((x) => [x.item.id, [x.lane, x.lanes]]));
  expect(by).toEqual({ a: [0, 2], b: [1, 2], c: [0, 2], d: [0, 1] });
});
test('a short routine skips optional steps and uses short times', () => {
  const s = [{ durationSec: 600, shortSec: 120, optional: false }, { durationSec: 300, shortSec: null, optional: true }, { durationSec: 60, shortSec: null, optional: false }];
  expect(routineSeconds(s, 'full')).toBe(960);
  expect(routineSeconds(s, 'short')).toBe(180);
});
test('filters combine', () => {
  const t = newTask('a', { title: 'Call the bank', tags: ['home'], scheduledDay: '2026-01-04', priority: 2 });
  const ok = (f: Partial<typeof noFilter>) => matches(t, { ...noFilter, ...f }, '2026-01-05', '2026-01-11', () => null);
  expect([ok({}), ok({ when: 'overdue' }), ok({ text: 'bank #home' }), ok({ priority: '2', area: '-' })]).toEqual([true, true, true, true]);
  expect([ok({ status: 'done' }), ok({ when: 'none' }), ok({ text: 'bank xyz' }), ok({ tag: 'work' })]).toEqual([false, false, false, false]);
});
