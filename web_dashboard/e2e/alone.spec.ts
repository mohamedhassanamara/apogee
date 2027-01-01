import type { Page } from '@playwright/test';
import { expect, pair, test, type Phone } from './phone';

/** The Focus Wall while the phone is away, and the hand-over afterwards. */
test.beforeEach(({ page }) => page.addInitScript(() => {
  const real = Date.now.bind(Date), w = window as unknown as { ahead: number; rung: number };
  w.ahead = location.protocol === 'http:' ? Number(sessionStorage.getItem('ahead') ?? 0) : 0;
  Date.now = () => real() + w.ahead;
  w.rung = 0;
  const start = OscillatorNode.prototype.start;
  OscillatorNode.prototype.start = function (at) { w.rung++; start.call(this, at); };
}));
async function pass(page: Page, phone: Phone, min: number) {
  await phone.forward(min);
  await page.evaluate((m) => { const w = window as unknown as { ahead: number }; w.ahead += m * 60000; sessionStorage.setItem('ahead', String(w.ahead)); }, min);
}
const rung = (page: Page) => page.evaluate(() => (window as unknown as { rung: number }).rung);
type Focus = { id: string; status: string; focusedMin: number; startedAt: number; endedAt: number; outcome: string; logicalDay: string };
const sessions = (page: Page) => page.evaluate(async () => (await (await fetch('/api/v1/entities/focusSession')).json()).items) as Promise<Focus[]>;
const online = (page: Page) => expect(page.getByTestId('status')).toHaveText('Phone connected', { timeout: 9000 });
const open = async (page: Page) => { await page.evaluate(() => { location.hash = '/wall'; }); return page.getByTestId('wall'); };

test('continue without the phone: timer, sound, break, a second session, then everything arrives', async ({ page, phone }) => {
  await pair(page, phone);
  const day = await page.evaluate(async () => (await (await fetch('/api/v1/state')).json()).today as string);
  const t = await phone.run('task.create', { data: { title: 'Write the essay', scheduledDay: day } });
  const wall = await open(page);
  await wall.getByLabel('Task').selectOption({ label: 'Write the essay' });
  await wall.getByRole('button', { name: /^25/ }).click();
  await expect(wall.getByRole('timer')).toHaveText(/^(25:00|24:5\d)$/);
  await wall.getByRole('button', { name: 'Continue without phone' }).click();
  await expect(page.getByTestId('status')).toHaveText('Closed on the phone');
  await expect(wall.getByTestId('alone')).toContainText('Saved here, syncs later');

  await pass(page, phone, 10);
  await wall.getByRole('button', { name: 'Pause' }).click();
  await expect(wall).toContainText('Paused');
  await pass(page, phone, 30);
  await wall.getByRole('button', { name: 'Continue', exact: true }).click();
  await wall.getByRole('button', { name: '5 minutes' }).click();
  await expect(wall.getByRole('timer')).toHaveText(/^(20:00|19:5\d)$/);
  expect(await rung(page)).toBe(0);
  await pass(page, phone, 21);
  await expect(wall.getByRole('timer')).toHaveText('Done');
  await expect.poll(() => rung(page)).toBe(3);
  await wall.getByRole('button', { name: 'Yes, task done' }).click();

  await expect(wall).toContainText('Time for a break');
  await expect(wall.getByTestId('alone')).toContainText('1 session saved here, syncs later');
  await pass(page, phone, 6);
  await expect(wall).toContainText('Break is over');
  await expect.poll(() => rung(page)).toBe(6);
  await wall.getByRole('button', { name: 'Next session' }).click();

  // A whole session the phone never saw, counting up.
  await wall.getByLabel('What will be finished at the end?').fill('Read');
  await wall.getByRole('button', { name: /count up/ }).click();
  await pass(page, phone, 12);
  await wall.getByRole('button', { name: 'Finish now' }).click();
  await wall.getByRole('button', { name: 'Partly' }).click();
  await expect(wall.getByTestId('alone')).toContainText('2 sessions saved here, sync later');

  await phone.start();
  await online(page);
  await expect.poll(async () => (await sessions(page)).map((s) => [s.status, s.focusedMin, s.outcome]).sort((a, b) => Number(b[1]) - Number(a[1]))).toEqual([['done', 30, 'done'], ['done', 12, 'partly']]);
  await expect.poll(() => page.evaluate(() => localStorage.getItem('apogee.wall'))).toBeNull();
  const task = await page.evaluate(async (id) => (await fetch(`/api/v1/entities/task/${id}`)).json(), t.id as string);
  expect([task.status, task.actualMin]).toEqual(['done', 30]);
});

test('a trusted browser keeps a running session over a reload, the phone takes it over', async ({ page, phone }) => {
  await pair(page, phone);
  const wall = await open(page);
  await phone.suspend();
  await expect(page.getByTestId('status')).toHaveText('Phone asleep');
  await wall.getByRole('button', { name: /^50/ }).click();
  await pass(page, phone, 10);
  await wall.getByRole('button', { name: 'Pause' }).click();
  expect(await page.evaluate(() => JSON.parse(localStorage.getItem('apogee.wall')!).records.length)).toBe(1);
  // The tab is gone before the phone is back.
  const url = page.url();
  await page.goto('about:blank');
  await phone.resume();
  await page.goto(url);
  await online(page);
  await expect(wall.getByRole('timer')).toHaveText(/^(40:00|39:5\d)$/);
  await expect.poll(async () => (await sessions(page))[0]?.status).toBe('paused');
  await wall.getByRole('button', { name: 'Continue', exact: true }).click();
  await expect.poll(async () => (await sessions(page))[0]?.status).toBe('running');
});

test('allow once: the timer stays in reach until the phone allows this browser again', async ({ page, phone }) => {
  await pair(page, phone, 'localhost', 'once');
  const wall = await open(page);
  await wall.getByRole('button', { name: /^25/ }).click();
  await expect(wall.getByRole('timer')).toBeVisible();
  await wall.getByRole('button', { name: 'Continue without phone' }).click();
  await expect(page.getByTestId('status')).toHaveText('Closed on the phone');
  await wall.getByRole('button', { name: 'Pause' }).click();
  expect(await page.evaluate(() => localStorage.length)).toBe(0);
  await phone.start();
  await expect(page.getByText('It has to allow this browser again.')).toBeVisible({ timeout: 9000 });
  await expect(wall).toContainText('Paused');
  await page.getByRole('button', { name: 'Connect', exact: true }).click();
  await page.getByRole('button', { name: 'Back to the timer' }).click();
  await expect(wall).toContainText('Paused');
  await page.getByRole('button', { name: 'Connect', exact: true }).click();
  await page.getByRole('button', { name: 'Connect to the phone' }).click();
  await expect(page.getByTestId('code')).toBeVisible();
  await phone.answer('once');
  await online(page);
  await expect.poll(async () => (await sessions(page))[0]?.status).toBe('paused');
});

for (const keep of ['laptop', 'phone'] as const) {
  test(`two sessions at the same time: keep the one on the ${keep}`, async ({ page, phone }) => {
    await pair(page, phone);
    const wall = await open(page);
    await phone.suspend();
    await expect(page.getByTestId('status')).toHaveText('Phone asleep');
    await wall.getByRole('button', { name: /^25/ }).click();
    await phone.run('focus.start', { id: 'on-phone', plannedMin: 50 });
    await pass(page, phone, 26);
    await wall.getByRole('button', { name: 'Yes', exact: true }).click();
    await phone.run('focus.finish');
    await phone.resume();
    const ask = page.getByRole('dialog', { name: 'Two sessions at the same time' });
    await expect(ask).toBeVisible({ timeout: 9000 });
    await expect(ask.getByTestId('session-phone')).toContainText('26m of focus');
    await expect(ask.getByTestId('session-here')).toContainText('25m of focus');
    // Later is fine too: nothing is lost.
    await page.keyboard.press('Escape');
    await wall.getByRole('button', { name: 'A session waits for your decision' }).click();
    await ask.getByRole('button', { name: `Keep the ${keep} session` }).click();
    await expect(ask).toHaveCount(0);
    await expect.poll(async () => (await sessions(page)).filter((s) => s.status === 'done').map((s) => s.focusedMin)).toEqual([keep === 'laptop' ? 25 : 26]);
    await expect.poll(() => page.evaluate(() => localStorage.getItem('apogee.wall')?.includes('"session"') ?? false)).toBe(false);
  });
}

test('a file carries sessions to another address', async ({ page, phone }) => {
  await pair(page, phone);
  const wall = await open(page);
  await phone.suspend();
  await expect(page.getByTestId('status')).toHaveText('Phone asleep');
  await wall.getByRole('button', { name: /^25/ }).click();
  await pass(page, phone, 25);
  await wall.getByRole('button', { name: 'Not yet' }).click();
  const download = page.waitForEvent('download');
  await page.getByRole('button', { name: 'Save as file' }).click();
  const file = await (await download).path();
  await page.evaluate(() => localStorage.clear());
  await page.goto('about:blank');
  await phone.resume();
  await page.goto(`http://localhost:${phone.port}/#/data`);
  await online(page);
  expect(await sessions(page)).toHaveLength(0);
  for (let i = 0; i < 2; i++) {
    await page.getByLabel('File with unsent changes').setInputFiles(file);
    await expect.poll(async () => (await sessions(page)).map((s) => [s.focusedMin, s.outcome])).toEqual([[25, 'notDone']]);
  }
});
