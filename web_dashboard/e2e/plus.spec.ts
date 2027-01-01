import type { Page } from '@playwright/test';
import { expect, pair, test, type Phone } from './phone';

const day = (n: number) => { const d = new Date(); d.setDate(d.getDate() + n); return d.toLocaleDateString('sv'); };
const list = async (page: Page, type: string) => (await page.evaluate(async (t) => (await fetch(`/api/v1/entities/${t}`)).json(), type)).items as Record<string, unknown>[];
const drag = async (page: Page, from: { x: number; y: number }, to: { x: number; y: number }) => {
  await page.mouse.move(from.x, from.y);
  await page.mouse.down();
  await page.mouse.move(from.x + 8, from.y + 4, { steps: 3 });
  await page.mouse.move(to.x, to.y, { steps: 8 });
  await page.mouse.up();
};
const mid = async (l: ReturnType<Page['locator']>) => { const b = (await l.boundingBox())!; return { x: b.x + b.width / 2, y: b.y + b.height / 2 }; };
const milestone = async (phone: Phone, goalId: unknown, title: string, dueDay: string) => (await phone.run('entity.create', { type: 'milestone', data: { goalId, title, dueDay } })).id as string;

test('goal map: move a milestone by hand and key, connect it, and move a project', async ({ page, phone }) => {
  const g = await phone.run('goal.create', { data: { title: 'Garden', mode: 'milestones', deadline: day(60) } });
  await milestone(phone, g.id, 'Dig', day(10));
  await milestone(phone, g.id, 'Plant', day(30));
  await phone.run('entity.create', { type: 'project', data: { title: 'Tools' } });
  await pair(page, phone);
  await page.keyboard.press('6');
  const dig = page.getByRole('button', { name: /^Milestone Dig/ }), due = async (t: string) => (await list(page, 'milestone')).find((m) => m.title === t)!;
  const b = (await dig.boundingBox())!;
  await drag(page, { x: b.x + 10, y: b.y + 13 }, { x: b.x + 10 + 35, y: b.y + 13 });
  await expect.poll(async () => (await due('Dig')).dueDay).not.toBe(day(10));
  const moved = (await due('Dig')).dueDay as string;
  await dig.focus();
  await page.keyboard.press('ArrowRight');
  await expect.poll(async () => (await due('Dig')).dueDay as string > moved).toBe(true);
  // Plant waits for Dig, then Dig is planned after it: the map warns.
  await page.getByRole('button', { name: /^Milestone Plant/ }).click();
  const panel = page.getByTestId('milestone');
  await panel.getByRole('checkbox', { name: /Dig/ }).check();
  await expect.poll(async () => ((await due('Plant')).dependsOn as string[]).length).toBe(1);
  await panel.getByLabel('Date').fill(day(3));
  await expect(panel.getByText(/Planned before "Dig"/)).toBeVisible();
  // The other way round would be a circle, so it is not even offered.
  await page.getByRole('button', { name: /^Milestone Dig/ }).click();
  await expect(panel.getByRole('checkbox', { name: /Plant/ })).toHaveCount(0);
  await page.getByRole('button', { name: 'Tree', exact: true }).click();
  await drag(page, await mid(page.getByText('Tools')), await mid(page.getByText('Garden')));
  await expect.poll(async () => (await list(page, 'project'))[0]!.goalId).toBe(g.id);
});

test('rule builder: trial run, saving, a real run and its log', async ({ page, phone }) => {
  const h = await phone.run('habit.create', { data: { title: 'Read' } });
  await phone.run('habit.log', { id: h.id });
  await pair(page, phone);
  await page.keyboard.press('0');
  await page.getByRole('button', { name: 'New rule' }).click();
  const e = page.getByTestId('rule-editor');
  await e.getByLabel('When', { exact: true }).selectOption('habitKept');
  await e.getByLabel('Which habit').selectOption({ label: 'Read' });
  await expect(e.getByTestId('dry')).toContainText('this would have happened once');
  // A rule that sets itself off cannot be saved.
  await e.getByLabel('Then', { exact: true }).selectOption('logHabit');
  await e.getByLabel('Habit to keep').selectOption({ label: 'Read' });
  await expect(e.getByText(/set itself off/)).toBeVisible();
  await expect(e.getByRole('button', { name: 'Save rule' })).toBeDisabled();
  await e.getByLabel('Then', { exact: true }).selectOption('createTask');
  await e.getByLabel('Task', { exact: true }).fill('Write two lines about it');
  await e.getByRole('button', { name: 'Save rule' }).click();
  await expect(page.getByTestId('rules')).toContainText('When I keep "Read", add the task "Write two lines about it".');
  expect(await list(page, 'task')).toHaveLength(0);
  await phone.run('habit.clear', { id: h.id });
  await phone.run('habit.log', { id: h.id });
  await expect(page.getByTestId('runs')).toContainText('Added the task Write two lines about it');
  expect((await list(page, 'task')).map((t) => t.title)).toEqual(['Write two lines about it']);
  await page.getByRole('switch').uncheck();
  await expect.poll(async () => (await list(page, 'rule'))[0]!.enabled).toBe(false);
});

test('focus wall shows the timer of the phone and controls it', async ({ page, phone }) => {
  await phone.run('task.create', { data: { title: 'Write the essay', scheduledDay: day(0) } });
  await pair(page, phone);
  await page.keyboard.press('8');
  const wall = page.getByTestId('wall');
  await wall.getByLabel('What will be finished at the end?').fill('Two pages');
  await wall.getByLabel('Task').selectOption({ label: 'Write the essay' });
  await wall.getByRole('button', { name: /25/ }).click();
  await expect(wall.getByRole('timer')).toHaveText(/^(25:00|24:5\d)$/);
  await expect(wall).toContainText('Two pages');
  await phone.run('focus.pause');
  await expect(wall).toContainText('Paused');
  const t = await wall.getByRole('timer').textContent();
  await page.waitForTimeout(1200);
  expect(await wall.getByRole('timer').textContent()).toBe(t);
  await wall.getByRole('button', { name: 'Continue', exact: true }).click();
  await wall.getByRole('button', { name: '5 minutes' }).click();
  await expect(wall.getByRole('timer')).toHaveText(/^(30:00|29:5\d)$/);
  await wall.getByRole('button', { name: 'Finish now' }).click();
  await wall.getByRole('button', { name: 'Yes, task done' }).click();
  await expect(wall.getByRole('button', { name: /25/ })).toBeVisible();
  expect((await list(page, 'task'))[0]!.status).toBe('done');
});

test('review workshop: notes stay hidden, next week is planned by hand', async ({ page, phone }) => {
  await phone.run('task.create', { data: { title: 'Call the bank', status: 'todo' } });
  await phone.run('review.save', { weekStart: await monday(-7), wins: 'secret joy', complete: false });
  await pair(page, phone);
  await page.keyboard.press('7');
  await expect(page.getByTestId('reflect')).toContainText('Your notes stay on the phone');
  await expect(page.getByText('secret joy')).toHaveCount(0);
  await page.getByLabel('Next week is about').fill('Paperwork');
  await page.keyboard.press('Enter');
  await expect.poll(async () => (await list(page, 'review')).some((r) => r.nextFocus === 'Paperwork')).toBe(true);
  const slots = page.getByTestId('next-week').locator('.dayslot:not(.gone)');
  await drag(page, await mid(page.getByRole('button', { name: /Call the bank/ })), await mid(slots.last()));
  await expect(slots.last()).toContainText('Call the bank');
  await expect.poll(async () => (await list(page, 'task'))[0]!.scheduledDay).not.toBeNull();
  // For 50 ms after a drag the library swallows clicks, faster than any hand.
  await page.waitForTimeout(80);
  await page.getByRole('button', { name: 'Month', exact: true }).click();
  await expect(page.getByText('Reached this month')).toBeVisible();
});
const monday = async (n: number) => { const d = new Date(); d.setDate(d.getDate() - ((d.getDay() + 6) % 7) + n); return d.toLocaleDateString('sv'); };

test.describe('station', () => {
  test.use({ options: ['--demo'] });
  test('designer: swap modules, place and store a decoration', async ({ page, phone }) => {
    await pair(page, phone);
    await phone.run('reward.save', { title: 'Tea', price: 5 });
    const item = (await list(page, 'shopItem')).filter((i) => i.kind === 'decoration' && (i.price as number) > 0).sort((a, b) => (a.price as number) - (b.price as number))[0]!;
    await phone.run('shop.buy', { id: item.id });
    await page.keyboard.press('9');
    const slot = async (k: string) => (await list(page, 'stationModule')).find((m) => m.key === k)!;
    const a = await slot('gymBay'), b = await slot('library');
    const scene = page.getByTestId('designer');
    await drag(page, await mid(scene.getByRole('button', { name: 'Gym Bay' })), await mid(scene.getByRole('button', { name: 'Library' })));
    await expect.poll(async () => [(await slot('gymBay')).slot, (await slot('library')).slot]).toEqual([b.slot, a.slot]);
    const piece = page.getByTestId('decor').locator('.piece').first();
    await drag(page, await mid(piece), await mid(scene.getByRole('button', { name: 'Library' })));
    await expect.poll(async () => (await slot('library')).decorations).toContain(item.key);
    await expect(piece).toContainText('Library');
    // The same without a mouse.
    await piece.focus();
    await page.keyboard.press('Enter');
    await scene.getByRole('button', { name: 'Gym Bay' }).focus();
    await page.keyboard.press('Enter');
    await expect.poll(async () => (await slot('gymBay')).decorations).toContain(item.key);
    await drag(page, await mid(piece), { x: (await mid(piece)).x + 90, y: (await mid(piece)).y });
    await expect.poll(async () => (await list(page, 'shopItem')).find((i) => i.id === item.id)!.equipped).toBe(false);
  });
});

test('calendar files: preview, import once, export; the printable week shows it', async ({ page, phone }) => {
  await pair(page, phone);
  const d = day(1).replaceAll('-', '');
  const ics = ['BEGIN:VCALENDAR', 'BEGIN:VEVENT', 'UID:1', 'SUMMARY:<b>Dentist</b>', `DTSTART:${d}T100000`, `DTEND:${d}T110000`, 'END:VEVENT', 'BEGIN:VEVENT', 'UID:2', 'SUMMARY:Holiday', `DTSTART;VALUE=DATE:${d}`, 'END:VEVENT', 'END:VCALENDAR'].join('\r\n');
  await page.goto(`http://localhost:${phone.port}/#/data`);
  const card = page.getByTestId('calendar'), file = { name: 'c.ics', mimeType: 'text/calendar', buffer: Buffer.from(ics) };
  await card.getByLabel('Calendar file').setInputFiles(file);
  await expect(page.getByTestId('ics-preview')).toContainText('all-day entry');
  expect(await list(page, 'timeBlock')).toHaveLength(0);
  await card.getByRole('button', { name: 'Import 1 appointment' }).click();
  await expect.poll(async () => (await list(page, 'timeBlock')).length).toBe(1);
  await card.getByLabel('Calendar file').setInputFiles(file);
  await expect(page.getByTestId('ics-preview')).toContainText('Already there');
  await card.getByRole('button', { name: 'Cancel' }).click();
  const [saved] = await Promise.all([page.waitForEvent('download'), card.getByRole('link', { name: /Save plan/ }).click()]);
  expect(saved.suggestedFilename()).toMatch(/\.ics$/);
  await page.goto(`http://localhost:${phone.port}/#/print`);
  const paper = page.getByTestId('paper');
  for (let i = 0; i < 2 && !(await paper.getByText('<b>Dentist</b>').count()); i++) { await page.getByRole('button', { name: 'Week before' }).click(); await page.waitForTimeout(200); }
  await expect(paper).toContainText('<b>Dentist</b>');
  await page.emulateMedia({ media: 'print' });
  await expect(page.getByRole('navigation')).toBeHidden();
});

test('a task starts in one click, in five minutes, or says what is in the way', async ({ page, phone }) => {
  await phone.run('task.create', { data: { title: 'Write the offer', estimateMin: 20, scheduledDay: day(0) } });
  await pair(page, phone);
  await page.getByTestId('today').getByRole('button', { name: 'Start Write the offer' }).click();
  await expect(page.getByRole('heading', { name: 'Focus Wall' })).toBeVisible();
  await expect(page.getByText(/^(20:00|19:5\d)$/)).toBeVisible();
  await phone.run('focus.cancel');
  await page.keyboard.press('1');
  await page.getByTestId('today').getByRole('button', { name: 'Write the offer', exact: true }).click();
  await page.getByTestId('drawer').getByRole('button', { name: 'I\'m stuck' }).click();
  await page.getByRole('button', { name: /It is too big/ }).click();
  await page.getByRole('textbox', { name: 'Smaller tasks' }).fill('Find the prices\nWrite one page');
  await page.getByRole('button', { name: 'Split it' }).click();
  await expect(page.getByTestId('today')).toContainText('Find the prices');
});
