import type { Page } from '@playwright/test';
import { expect, lan, pair, test, type Phone } from './phone';

const today = () => new Date().toLocaleDateString('sv');
const go = (page: Page, key: string) => page.keyboard.press(key);
const item = async (page: Page, type: string, title: string) => (await page.evaluate(async (t) => (await fetch(`/api/v1/entities/${t}`)).json(), type)).items.filter((x: { title: string }) => x.title === title) as Record<string, unknown>[];
const add = (phone: Phone, data: Record<string, unknown>) => phone.run('task.create', { data });

/** Where a time sits on screen in today's column. */
async function at(page: Page, min: number) {
  // A workspace slides in by 8 px. Measured during that, a drop lands a quarter of an hour off.
  await page.evaluate(() => Promise.all(document.getAnimations().filter((a) => a.effect?.getComputedTiming().iterations !== Infinity).map((a) => a.finished.catch(() => undefined))));
  await page.locator('.gridwrap').evaluate((e) => { e.scrollTop = 500; });
  const b = (await page.getByTestId(`day-${today()}`).boundingBox())!;
  return { x: b.x + b.width / 2, y: b.y + min * 0.85 + 2 };
}

for (const host of ['localhost', lan]) {
  test(`planner: drag, resize, move by key and undo on ${host === 'localhost' ? 'localhost' : 'the network address'}`, async ({ page, phone }) => {
    test.skip(!host, 'no network address on this Mac');
    await add(phone, { title: 'Paint the door', estimateMin: 60 });
    await pair(page, phone, host!);
    await go(page, '2');
    const card = page.getByTestId('backlog').getByText('Paint the door');
    const to = await at(page, 14 * 60), c = (await card.boundingBox())!;
    await page.mouse.move(c.x + 10, c.y + 6);
    await page.mouse.down();
    await page.mouse.move(c.x + 60, c.y + 30, { steps: 3 });
    await page.mouse.move(to.x, to.y + 12, { steps: 6 });
    await page.mouse.up();
    const slot = page.getByTestId(`day-${today()}`).locator('.slot', { hasText: 'Paint the door' });
    await expect(slot).toContainText('14:00');
    await expect(card).toHaveCount(0);
    // The lower edge changes the length.
    const g = (await slot.getByTestId('resize').boundingBox())!;
    await page.mouse.move(g.x + g.width / 2, g.y + 3);
    await page.mouse.down();
    await page.mouse.move(g.x + g.width / 2, g.y + 3 + 30 * 0.85, { steps: 4 });
    await page.mouse.up();
    await expect(slot).toContainText('1h 30m');
    await slot.focus();
    await page.keyboard.press('ArrowDown');
    await expect(slot).toContainText('14:15');
    await expect.poll(async () => (await item(page, 'task', 'Paint the door'))[0]).toMatchObject({ scheduledDay: today(), scheduledMin: 855, estimateMin: 90 });
    for (let i = 0; i < 3; i++) await page.keyboard.press('ControlOrMeta+z');
    await expect(card).toBeVisible();
    await expect.poll(async () => (await item(page, 'task', 'Paint the door'))[0]).toMatchObject({ scheduledDay: null, estimateMin: 60 });
  });
}

test('auto-plan shows a preview and changes nothing before it is accepted', async ({ page, phone }) => {
  for (const t of ['One', 'Two', 'Three']) await add(phone, { title: t, estimateMin: 30, status: 'todo' });
  await pair(page, phone);
  await go(page, '2');
  await page.getByRole('button', { name: 'Week after' }).click();
  await page.getByRole('button', { name: 'Auto-plan' }).click();
  await expect(page.locator('.slot.new')).toHaveCount(3);
  expect((await item(page, 'task', 'One'))[0]!.scheduledMin).toBeNull();
  await page.getByTestId('preview').getByRole('checkbox').first().click();
  await expect(page.locator('.slot.new')).toHaveCount(2);
  await page.getByTestId('preview').getByRole('button', { name: /Accept/ }).click();
  await expect(page.locator('.slot.new')).toHaveCount(0);
  await expect(page.locator('.slot.task')).toHaveCount(2);
  await page.keyboard.press('ControlOrMeta+z');
  await expect(page.locator('.slot.task')).toHaveCount(0);
});

test('all tasks: paste a list, select, change many, undo, board', async ({ page, phone }) => {
  await pair(page, phone);
  await go(page, '4');
  await page.getByRole('button', { name: 'Paste a list' }).click();
  await page.getByRole('textbox', { name: 'List' }).fill('Alpha 30m\nBeta !high\n  First step\nGamma\nDelta');
  await page.getByRole('button', { name: 'Add 4 tasks' }).click();
  const rows = page.getByTestId('rows').getByRole('row');
  await expect(rows).toHaveCount(4);
  await page.getByRole('checkbox', { name: 'Select Alpha' }).click();
  await page.getByRole('checkbox', { name: 'Select Gamma' }).click({ modifiers: ['Shift'] });
  await expect(page.getByTestId('bulk')).toContainText('3 selected');
  await page.getByTestId('bulk').getByRole('combobox', { name: 'Estimate' }).selectOption('45');
  await expect.poll(async () => (await Promise.all(['Alpha', 'Beta', 'Gamma', 'Delta'].map(async (t) => (await item(page, 'task', t))[0]!.estimateMin)))).toEqual([45, 45, 45, null]);
  await page.keyboard.press('ControlOrMeta+z');
  await expect.poll(async () => (await item(page, 'task', 'Alpha'))[0]!.estimateMin).toBe(30);
  await page.keyboard.press('Escape');
  await expect(page.getByTestId('bulk')).toHaveCount(0);
  // Everything by key: down, rename, complete.
  await page.getByRole('row', { name: /Alpha/ }).click({ position: { x: 5, y: 5 } });
  await page.keyboard.press('j');
  await page.keyboard.press('e');
  await page.getByRole('textbox', { name: 'Title' }).fill('Beta two');
  await page.keyboard.press('Enter');
  await expect(page.getByRole('row', { name: /Beta two/ })).toBeVisible();
  await page.keyboard.press('x');
  await expect(rows).toHaveCount(3);
  await page.getByRole('button', { name: 'Board', exact: true }).click();
  await expect(page.getByTestId('col-done')).toContainText('Beta two');
  const card = page.getByRole('button', { name: /Delta/ });
  await card.focus();
  const from = (await item(page, 'task', 'Delta'))[0]!.status;
  await page.keyboard.press('ArrowRight');
  await expect.poll(async () => (await item(page, 'task', 'Delta'))[0]!.status).not.toBe(from);
});

test('a filter can be saved and used again', async ({ page, phone }) => {
  await add(phone, { title: 'Loud', priority: 3 });
  await add(phone, { title: 'Quiet' });
  await pair(page, phone);
  await go(page, '4');
  await expect(page.getByTestId('filters')).toHaveCount(0);
  await page.getByRole('button', { name: 'Filter', exact: true }).click();
  await page.getByRole('combobox', { name: 'Priority' }).first().selectOption('3');
  const rows = page.getByTestId('rows').getByRole('row');
  await expect(rows).toHaveCount(1);
  await page.getByRole('button', { name: 'Save this view' }).click();
  await page.getByRole('textbox', { name: 'Name of the view' }).fill('Loud ones');
  await page.keyboard.press('Enter');
  await page.getByRole('button', { name: 'Clear', exact: true }).click();
  await expect(rows).toHaveCount(2);
  await page.getByRole('button', { name: 'Loud ones', exact: true }).click();
  await expect(rows).toHaveCount(1);
});

test('a routine computes when to be ready, and saves in one step', async ({ page, phone }) => {
  await phone.run('tool.set', { tool: 'routines', on: true });
  await pair(page, phone);
  await go(page, '9');
  await page.getByRole('button', { name: 'New', exact: true }).click();
  await page.getByRole('textbox', { name: 'Name' }).fill('Bright start');
  await page.getByRole('combobox', { name: 'Starts' }).selectOption('clock');
  await page.getByLabel('Time', { exact: true }).fill('06:30');
  await page.getByRole('textbox', { name: 'Step 1' }).fill('Shower');
  await page.getByRole('spinbutton', { name: 'Minutes for Shower', exact: true }).fill('15');
  await page.getByRole('button', { name: 'Add a step' }).click();
  await page.getByRole('textbox', { name: 'Step 2' }).fill('Breakfast');
  await page.getByRole('spinbutton', { name: 'Minutes for Breakfast', exact: true }).fill('40');
  await expect(page.getByTestId('calc')).toHaveText('Start at 06:30, done by 07:25');
  await page.getByRole('button', { name: 'Save', exact: true }).click();
  await expect(page.getByRole('button', { name: /Bright start/ })).toContainText('55m');
  expect(await item(page, 'routineStep', 'Breakfast')).toHaveLength(1);
});

test('palette finds tasks and runs commands from the keyboard', async ({ page, phone }) => {
  await add(phone, { title: 'Repair the bicycle' });
  await pair(page, phone);
  await page.keyboard.press('ControlOrMeta+k');
  await page.keyboard.type('bicy');
  await page.keyboard.press('Enter');
  await expect(page.getByTestId('drawer')).toBeVisible();
  await page.keyboard.press('ControlOrMeta+k');
  await page.keyboard.type('complete');
  await page.keyboard.press('Enter');
  await expect.poll(async () => (await item(page, 'task', 'Repair the bicycle'))[0]!.status).toBe('done');
  await page.keyboard.press('Escape');
  await page.keyboard.press('?');
  await expect(page.getByRole('heading', { name: 'Keyboard shortcuts' })).toBeVisible();
});

test('an AI plan is checked, trimmed and imported as one undoable step', async ({ page, phone }) => {
  await pair(page, phone);
  await page.getByRole('button', { name: 'Tools', exact: true }).click();
  await page.getByRole('button', { name: 'Import a plan' }).click();
  const box = page.getByRole('textbox', { name: 'Answer of the assistant' });
  await box.fill('Here you go: {"tasks": [');
  await expect(page.locator('.problem')).toBeVisible();
  await box.fill('Sure!\n```json\n{"version":1,"goals":[{"title":"Learn to swim"}],"tasks":[{"title":"Buy goggles","estimateMin":20},{"title":"Skip me"}],"habits":[{"title":"Stretch"}]}\n```\nGood luck');
  const view = page.getByTestId('ai-preview');
  await expect(view).toContainText('Learn to swim');
  expect(await item(page, 'task', 'Buy goggles')).toHaveLength(0);
  await view.getByRole('checkbox', { name: /Skip me/ }).click();
  await view.getByRole('button', { name: 'Import 3 items' }).click();
  await expect.poll(async () => [(await item(page, 'task', 'Buy goggles')).length, (await item(page, 'task', 'Skip me')).length, (await item(page, 'habit', 'Stretch')).length]).toEqual([1, 0, 1]);
  await page.locator('h1').click();
  await page.keyboard.press('ControlOrMeta+z');
  await expect.poll(async () => [(await item(page, 'task', 'Buy goggles')).length, (await item(page, 'habit', 'Stretch')).length, (await item(page, 'goal', 'Learn to swim')).length]).toEqual([0, 0, 0]);
});

test('edited in both places: the person decides', async ({ page, phone }) => {
  const t = await add(phone, { title: 'Old name', scheduledDay: today() });
  await pair(page, phone);
  await go(page, '4');
  await expect(page.getByRole('row', { name: /Old name/ })).toBeVisible();
  await phone.suspend();
  await expect(page.getByTestId('status')).not.toHaveText('Phone connected');
  await page.getByRole('row', { name: /Old name/ }).click({ position: { x: 5, y: 5 } });
  await page.keyboard.press('e');
  await page.getByRole('textbox', { name: 'Title' }).fill('Name from the laptop');
  await page.keyboard.press('Enter');
  await phone.run('entity.update', { type: 'task', id: t.id, patch: { title: 'Name from the phone' } });
  await phone.resume();
  const ask = page.getByRole('dialog');
  await expect(ask).toContainText('Name from the phone', { timeout: 10000 });
  await expect(ask).toContainText('Name from the laptop');
  await ask.getByRole('button', { name: 'Use my edit' }).first().click();
  await expect.poll(async () => (await item(page, 'task', 'Name from the laptop')).length).toBe(1);
});
