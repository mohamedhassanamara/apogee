import { expect, lan, pair, test } from './phone';

for (const host of ['localhost', lan]) {
  test(`pairing and live sync both ways through ${host === 'localhost' ? 'localhost' : 'the network address'}`, async ({ page, phone }) => {
    test.skip(!host, 'no network address on this Mac');
    await pair(page, phone, host!);
    await page.keyboard.press('1');
    const today = page.getByTestId('rest');
    const open = () => today.getByRole('button', { name: /planned for today/ });
    const t = await phone.run('task.create', { data: { title: 'From the phone' } });
    const day = (await phone.run('task.schedule', { id: t.id, day: new Date().toLocaleDateString('sv') })) ?? null;
    expect(day).toBeNull();
    await open().click();
    await expect(today.getByText('From the phone')).toBeVisible();

    await page.keyboard.press('n');
    await page.getByRole('textbox', { name: 'Task' }).fill('Send report today 3pm 45m !high');
    await expect(page.getByRole('button', { name: '15:00' })).toBeVisible();
    await page.keyboard.press('Enter');
    await expect(today.getByText('Send report', { exact: true })).toBeVisible();
    await expect(today.getByText('15:00 45m')).toBeVisible();

    const w = Date.now();
    await phone.run('entity.update', { type: 'task', id: t.id, patch: { title: 'Renamed on the phone' } });
    await expect(today.getByText('Renamed on the phone')).toBeVisible();
    expect(Date.now() - w).toBeLessThan(300);
  });
}

test('a sleeping phone: edits wait, then arrive in order exactly once', async ({ page, phone }) => {
  await pair(page, phone);
  const today = new Date().toLocaleDateString('sv');
  const t = await phone.run('task.create', { data: { title: 'Water the plants', scheduledDay: today } });
  await page.keyboard.press('1');
  await page.getByRole('button', { name: /planned for today/ }).click();
  await expect(page.getByText('Water the plants')).toBeVisible();
  await phone.suspend();
  await expect(page.getByText('Phone is asleep, open Apogee to reconnect.')).toBeVisible();
  await page.getByRole('checkbox', { name: 'Water the plants' }).click();
  await page.keyboard.press('n');
  await page.getByRole('textbox', { name: 'Task' }).fill('Offline idea');
  await page.keyboard.press('Enter');
  await expect(page.getByTestId('unsent')).toHaveText('2 changes wait here.');
  // A trusted browser keeps them even over a reload of the tab.
  expect(await page.evaluate(() => JSON.parse(localStorage.getItem('apogee.unsent')!).length)).toBe(2);
  await phone.resume();
  await expect(page.getByTestId('status')).toHaveText('Phone connected', { timeout: 8000 });
  await expect(page.getByTestId('unsent')).toHaveCount(0);
  await phone.run('task.focus', { ids: [t.id] });
  const r = await page.evaluate(async () => (await fetch('/api/v1/entities/task')).json());
  const items = r.items as { title: string; status: string }[];
  expect(items.filter((x) => x.title === 'Offline idea')).toHaveLength(1);
  expect(items.find((x) => x.title === 'Water the plants')?.status).toBe('done');
});

test('allow once keeps nothing in the browser', async ({ page, phone }) => {
  await pair(page, phone, 'localhost', 'once');
  await phone.suspend();
  await page.keyboard.press('n');
  await page.getByRole('textbox', { name: 'Task' }).fill('Only in memory');
  await page.keyboard.press('Enter');
  await expect(page.getByTestId('unsent')).toHaveText('1 change waits here.');
  expect(await page.evaluate(() => localStorage.length)).toBe(0);
  const download = page.waitForEvent('download');
  await page.getByRole('button', { name: 'Save as file' }).click();
  expect((await download).suggestedFilename()).toBe('apogee-unsent.json');
});

test('the phone can refuse', async ({ page, phone }) => {
  await page.goto(`http://localhost:${phone.port}/`);
  await page.getByRole('button', { name: 'Connect to the phone' }).click();
  await expect(page.getByTestId('code')).toBeVisible();
  await phone.answer('deny');
  await expect(page.getByText('The phone said no to this browser.')).toBeVisible();
});
