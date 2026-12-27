import { expect, test } from 'vitest';
import { applyChanges, canQueue, newTask, optimistic, type Tables } from './optimistic';

const t: Tables = { task: { a: newTask('a', { title: 'A', status: 'inbox' }) } };
const after = (name: string, args: Record<string, unknown>) => applyChanges(t, optimistic(name, args, t, '2026-01-05')!);

test('planning, completing and deleting show at once', () => {
  expect(after('task.schedule', { id: 'a', day: '2026-01-06', min: 540 }).task!.a).toMatchObject({ scheduledDay: '2026-01-06', scheduledMin: 540, status: 'todo' });
  expect(after('task.complete', { id: 'a' }).task!.a).toMatchObject({ status: 'done', completedDay: '2026-01-05' });
  expect(after('entity.delete', { type: 'task', ids: ['a'] }).task!.a).toBeUndefined();
  expect(t.task!.a!.status).toBe('inbox');
});
test('only task and plan edits may wait for the phone', () => {
  expect(canQueue('task.complete', { id: 'a' })).toBe(true);
  expect(canQueue('entity.create', { type: 'timeBlock', id: 'x', data: {} })).toBe(true);
  for (const n of ['shop.buy', 'habit.log', 'undo', 'ai.import']) expect(canQueue(n, {})).toBe(false);
});
