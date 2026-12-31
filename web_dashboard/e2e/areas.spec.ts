import { expect, pair, test } from './phone';

const day = (n: number) => { const d = new Date(); d.setDate(d.getDate() + n); return d.toLocaleDateString('sv'); };

test('opens on Plan, three areas in front, tools one click away', async ({ page, phone }) => {
  await pair(page, phone);
  await expect(page.getByRole('heading', { level: 1 })).toHaveText('Plan');
  const nav = page.getByRole('navigation');
  await expect(nav.locator('.nav.big')).toHaveText([/Today/, /Plan/, /Progress/]);
  await expect(nav.getByRole('button', { name: 'Weekly Reset' })).toHaveCount(0);
  await nav.getByRole('button', { name: 'Tools' }).click();
  await expect(nav.getByRole('button', { name: 'Weekly Reset' })).toBeVisible();
  // An old bookmark still works.
  await page.goto(`http://localhost:${phone.port}/#/review`);
  await expect(page.getByRole('heading', { level: 1 })).toHaveText('Weekly Reset');
});

test('a tool that is off on the phone is not offered here, and comes when it is added', async ({ page, phone }) => {
  await phone.run('tool.set', { tool: 'routines', on: false });
  await pair(page, phone);
  const nav = page.getByRole('navigation');
  await nav.getByRole('button', { name: 'Tools' }).click();
  await expect(nav.getByRole('button', { name: 'Routines' })).toHaveCount(0);
  await phone.run('tool.set', { tool: 'routines', on: true });
  await expect(nav.getByRole('button', { name: 'Routines' })).toBeVisible();
  await phone.run('settings.set', { key: 'gameMode', value: 'quiet' });
  await expect(nav.getByRole('button', { name: 'Your station' })).toHaveCount(0);
});

test('choose, start, stuck and close, as on the phone', async ({ page, phone }) => {
  for (const title of ['Send the form', 'Clean the bike', 'Old idea']) await phone.run('task.create', { data: { title, status: 'todo', scheduledDay: day(0) } });
  await pair(page, phone);
  await page.keyboard.press('1');
  const now = page.getByTestId('now');
  const evening = now.getByRole('button', { name: 'Keep working' });
  await expect(now).toBeVisible();
  if (await evening.count()) await evening.click();
  await now.getByRole('button', { name: 'Choose' }).click();
  const choose = page.getByTestId('choose');
  for (const t of ['Send the form', 'Clean the bike', 'Old idea']) await choose.getByRole('checkbox', { name: new RegExp(t) }).click();
  await choose.getByRole('button', { name: 'These 3 are my day' }).click();
  if (await evening.count()) await evening.click();
  await expect(now.getByRole('heading')).toHaveText('Send the form');
  await now.getByRole('button', { name: 'Start' }).click();
  await expect(page.getByRole('timer')).toBeVisible();
  await page.getByRole('button', { name: 'Cancel', exact: true }).click();
  await page.keyboard.press('1');
  if (await evening.count()) await evening.click();
  await now.getByRole('button', { name: 'I\'m stuck' }).click();
  await page.getByRole('dialog').getByRole('button', { name: /too big/ }).click();
  await page.getByRole('textbox', { name: 'Smaller tasks' }).fill('Find the form\nFill it in');
  await page.getByRole('button', { name: 'Split it' }).click();
  await expect(page.getByRole('dialog')).toHaveCount(0);
  const titles = async () => (await page.evaluate(async () => (await fetch('/api/v1/entities/task')).json())).items.map((t: { title: string }) => t.title) as string[];
  await expect.poll(titles).toContain('Find the form');
  expect(await titles()).not.toContain('Send the form');
});
