import { expect, test } from 'vitest';
import { begin, dayAt, earnsBreak, focusedMin, isOver, readRecords, step, syncArgs, syncId, type WallRecord } from './wall';

const M = 60000, t0 = Date.UTC(2026, 6, 15, 8);
const s = begin('a', { plannedMin: 25, taskId: '' }, t0, '2026-07-15');
const rec = (x = s): WallRecord => ({ session: x, revision: null, changedAt: t0, completeTask: false, known: false, replace: [] });

test('pauses do not count, whatever ends the session', () => {
  const p = step(s, 'pause', {}, t0 + 10 * M), r = step(p, 'resume', {}, t0 + 30 * M);
  expect([r.pausedMs, focusedMin(r, t0 + 35 * M), isOver(r, t0 + 44 * M), isOver(r, t0 + 45 * M)]).toEqual([20 * M, 15, false, true]);
  expect(step(r, 'finish', { outcome: 'done' }, t0 + 300 * M)).toMatchObject({ status: 'done', endedAt: t0 + 45 * M, focusedMin: 25, outcome: 'done' });
  expect(step(p, 'finish', {}, t0 + 30 * M)).toMatchObject({ focusedMin: 10, pausedMs: 20 * M, pausedAt: null, endedAt: t0 + 30 * M });
  expect(step(p, 'pause', {}, t0 + 20 * M)).toBe(p);
});
test('limits', () => {
  expect(step({ ...s, plannedMin: 238 }, 'extend', { min: 5 }, t0).plannedMin).toBe(240);
  expect(step({ ...s, countUp: true }, 'finish', {}, t0 + 600 * M)).toMatchObject({ focusedMin: 240, endedAt: t0 + 600 * M });
});
test('a break follows real focus only', () => {
  expect([1, 12, 13, 25].map((m) => earnsBreak(step(s, 'finish', {}, t0 + m * M)))).toEqual([false, false, true, true]);
});
test('the evening after midnight still belongs to the day before', () => {
  const p = { utcOffsetMin: 120, dayStartMin: 240 };
  expect([dayAt(Date.UTC(2026, 6, 15, 1, 59), p), dayAt(Date.UTC(2026, 6, 15, 2), p)]).toEqual(['2026-07-14', '2026-07-15']);
});
test('one state, one number', () => {
  expect(syncId(rec())).toBe(syncId(rec()));
  expect(syncId({ ...rec(), changedAt: t0 + 1 })).not.toBe(syncId(rec()));
  expect(syncId({ ...rec(), session: { ...s, id: 'x'.repeat(36) }, changedAt: 1e13 }).length).toBeLessThanOrEqual(80);
  expect(syncArgs(rec()).session).not.toHaveProperty('logicalDay');
});
test('files with nonsense are harmless', () => {
  expect(readRecords('x')).toEqual([]);
  expect(readRecords([null, {}, { session: { id: 1 } }, JSON.parse(JSON.stringify(rec()))])).toHaveLength(1);
});
