import type { Page } from '@playwright/test';
import { expect, pair, test } from './phone';

const list = async (page: Page, type: string) => (await page.evaluate(async (t) => (await fetch(`/api/v1/entities/${t}`)).json(), type)).items as Record<string, unknown>[];
const today = new Date().toLocaleDateString('sv');
const monday = () => { const d = new Date(); d.setDate(d.getDate() - ((d.getDay() + 6) % 7)); return d.toLocaleDateString('sv'); };

test('frog: marked in the details, first on the Bridge, with its moment', async ({ page, phone }) => {
  await phone.run('task.create', { data: { title: 'Call Sam', status: 'todo', scheduledDay: today, scheduledMin: 540 } });
  await phone.run('task.create', { data: { title: 'Write the offer', status: 'todo', scheduledDay: today } });
  await pair(page, phone);
  const box = page.getByTestId('today');
  await box.getByRole('button', { name: 'Write the offer', exact: true }).click();
  await page.getByRole('button', { name: 'Frog of the day' }).click();
  await expect(page.getByRole('button', { name: 'Frog of the day' })).toHaveAttribute('aria-pressed', 'true');
  await page.getByLabel('If-then plan').fill('After breakfast');
  await page.getByLabel('If-then plan').press('Tab');
  await page.keyboard.press('Escape');
  await expect(box.locator('.li').first()).toContainText('Write the offer');
  await expect(box.locator('.li').first()).toContainText('After breakfast');
  await expect(box.locator('.li').first()).toContainText('Frog');
  expect((await list(page, 'task')).find((t) => t.title === 'Write the offer')).toMatchObject({ frogDay: today, focusDay: today, cue: 'After breakfast' });
});

test('a topic asks for its first action, once', async ({ page, phone }) => {
  await phone.run('task.create', { data: { title: 'Website', status: 'todo', scheduledDay: today } });
  await pair(page, phone);
  await page.getByRole('button', { name: 'Start Website' }).click();
  const ask = page.getByRole('dialog', { name: 'What is the first action?' });
  await ask.getByRole('textbox').fill('Write three words');
  await ask.getByRole('button', { name: 'Start with this' }).click();
  await expect(page).toHaveURL(/#\/wall/);
  await expect.poll(async () => (await list(page, 'focusSession')).length).toBe(1);
  expect((await list(page, 'subtask'))[0]).toMatchObject({ title: 'Write three words' });
  await phone.run('focus.cancel', {});
  await page.goto(page.url().replace('#/wall', '#/bridge'));
  await page.getByRole('button', { name: 'Start Website' }).click();
  await expect(page).toHaveURL(/#\/wall/);
  await expect(ask).toBeHidden();
});

test('big rocks stand first and count what has a place', async ({ page, phone }) => {
  const g = await phone.run('goal.create', { data: { title: 'Run 10 km', mode: 'tasks' } });
  await phone.run('task.create', { data: { title: 'Buy shoes', status: 'todo', goalId: g.id } });
  await phone.run('task.create', { data: { title: 'Sort photos', status: 'todo' } });
  await pair(page, phone);
  await page.keyboard.press('2');
  const rocks = page.getByTestId('rocks');
  await expect(rocks).toContainText('0 of 1 placed');
  await expect(rocks).toContainText('Run 10 km');
  await expect(rocks).not.toContainText('Sort photos');
  await rocks.getByRole('button', { name: /Buy shoes/ }).press('t');
  await expect(rocks).toContainText('1 of 1 placed');
  await expect(rocks).toContainText('All placed');
  await expect(page.getByTestId('backlog')).toContainText('Sort photos');
});

test('a season: start it on the Goal Map, see it on the Bridge, end it early', async ({ page, phone }) => {
  await phone.run('goal.create', { data: { title: 'Run 10 km', mode: 'tasks' } });
  await pair(page, phone);
  await page.keyboard.press('6');
  await page.getByRole('button', { name: 'Choose the goals' }).click();
  const form = page.getByRole('dialog');
  await expect(form.getByRole('button', { name: 'Start the season' })).toBeDisabled();
  await form.getByRole('checkbox', { name: 'Run 10 km' }).check();
  await form.getByLabel('Name of the season').fill('Spring of running');
  await form.getByRole('button', { name: 'Start the season' }).click();
  await expect(page.getByTestId('season')).toContainText('Week 1 of 12');
  expect((await list(page, 'season'))[0]).toMatchObject({ title: 'Spring of running', startDay: monday(), status: 'active' });
  await page.keyboard.press('1');
  await expect(page.getByTestId('season')).toContainText('Spring of running');
  await page.getByTestId('season').getByRole('button', { name: 'Week 1 of 12' }).click();
  await page.getByRole('button', { name: 'End it early' }).click();
  await page.getByRole('dialog').getByRole('button', { name: 'End it early' }).click();
  await expect(page.getByRole('button', { name: 'Choose the goals' })).toBeVisible();
});

test('votes are shown, answers of the urge check never leave the phone', async ({ page, phone }) => {
  const h = await phone.run('habit.create', { data: { title: 'Read', identity: 'I am a reader' } });
  await phone.run('habit.log', { id: h.id });
  await pair(page, phone);
  await expect(page.getByTestId('identity')).toContainText('1 vote this week');
  const r = await page.evaluate(async () => {
    const c = await fetch('/api/v1/commands', { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ name: 'screen.urge', args: { feeling: 'bored' }, opId: crypto.randomUUID() }) });
    return { status: c.status, boot: await (await fetch('/api/v1/bootstrap')).text() };
  });
  expect(r.status).toBeGreaterThanOrEqual(400);
  expect(JSON.parse(r.boot).entities.urge ?? []).toEqual([]);
});
