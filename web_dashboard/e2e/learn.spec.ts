import { readFileSync } from 'node:fs';
import type { Page } from '@playwright/test';
import { expect, pair, test, type Phone } from './phone';

interface Step { text: string; ring: string[]; until?: string[] }
const all = JSON.parse(readFileSync('src/learn/tutorials.gen.json', 'utf8')) as { id: string; title: string; steps: Step[] }[];
const coach = (p: Page) => p.getByTestId('coach');
const by = (id: string) => all.find((t) => t.id === id)!;
const at = (p: Page, id: string, n: number) => expect(coach(p)).toContainText(by(id).steps[n]!.text, { timeout: 6000 });
const done = (p: Page) => expect(coach(p)).toContainText('That is all there is to it', { timeout: 6000 });
const key = (p: Page, k: string) => p.locator(`[data-tour="${k}"]`);


async function open(page: Page, phone: Phone, id: string) {
  await phone.run('settings.set', { key: 'onboarded', value: true });
  await phone.run('settings.set', { key: 'tipDay', value: new Date().toLocaleDateString('sv') });
  await phone.run('task.create', { data: { title: 'A real task' } });
  await pair(page, phone);
  await page.goto(`${page.url().split('#')[0]}#/learn`);
  await page.getByTestId('practices').getByRole('button', { name: by(id).title }).click();
  await at(page, id, 0);
}
async function untouched(page: Page, id: string) {
  await coach(page).getByRole('button', { name: 'Close' }).click();
  await expect(page.getByTestId('practices').getByRole('button', { name: by(id).title })).toContainText('Done');
  const r = await page.evaluate(async () => (await fetch('/api/v1/bootstrap')).json()) as { entities: Record<string, { title: string }[]> };
  expect(r.entities.task!.map((t) => t.title)).toEqual(['A real task']);
  for (const k of ['goal', 'project', 'milestone', 'routine', 'timeBlock']) expect(r.entities[k] ?? [], k).toEqual([]);
  expect(await page.evaluate(() => localStorage.length)).toBe(0);
}

for (const t of all) {
  test(`${t.id}: skipping leads to the end and nothing real changes`, async ({ page, phone }) => {
    const sent: string[] = [];
    await open(page, phone, t.id);
    page.on('request', (r) => { if (r.url().includes('/api/')) sent.push(`${r.method()} ${r.postData() ?? ''}`); });
    for (const [n, s] of t.steps.entries()) {
      await at(page, t.id, n);
      if (s.ring.length) await expect(page.locator('.tourring:visible').first(), `step ${n + 1} points at ${s.ring.join(', ')}`).toBeVisible();
      if (process.env.SHOTS) await page.screenshot({ path: `${process.env.SHOTS}/${t.id}-${n + 1}.png` });
      await coach(page).getByRole('button', { name: s.until ? 'Skip this step' : n + 1 === t.steps.length ? 'Finish' : 'Next' }).click();
    }
    await done(page);
    expect(sent.length).toBe(1);
    expect(sent[0]).toContain('learn.done');
    await untouched(page, t.id);
  });
}

test('by hand: tour, search and disconnect', async ({ page, phone }) => {
  await open(page, phone, 'mc-tour');
  await key(page, 'bridge.today').getByRole('checkbox', { checked: false }).first().click();
  await at(page, 'mc-tour', 1);
  await page.keyboard.press('2');
  await at(page, 'mc-tour', 2);
  await page.keyboard.press('n');
  await page.keyboard.type('Water the plants');
  await page.keyboard.press('Enter');
  await at(page, 'mc-tour', 3);
  await coach(page).getByRole('button', { name: 'Finish' }).click();
  await done(page);
  await untouched(page, 'mc-tour');
  await page.getByTestId('practices').getByRole('button', { name: by('mc-palette').title }).click();
  await at(page, 'mc-palette', 0);
  await page.keyboard.press('Control+k');
  await at(page, 'mc-palette', 1);
  await page.keyboard.type('goal map');
  await page.keyboard.press('Enter');
  await at(page, 'mc-palette', 2);
  await page.keyboard.press('?');
  await done(page);
});

test('by hand: plan the week with mouse and keyboard, then auto-plan', async ({ page, phone }) => {
  await open(page, phone, 'mc-week');
  const card = page.getByTestId('backlog').locator('.pcard').first(), title = await card.locator('.strong').textContent();
  const a = (await card.boundingBox())!, c = (await page.getByTestId('day-2026-07-15').boundingBox())!;
  await page.mouse.move(a.x + 30, a.y + 12);
  await page.mouse.down();
  await page.mouse.move(c.x + 40, 420, { steps: 8 });
  await page.mouse.up();
  await at(page, 'mc-week', 1);
  const slot = page.getByTestId('day-2026-07-15').getByRole('button', { name: title! });
  await slot.hover();
  const g = (await slot.getByTestId('resize').boundingBox())!;
  await page.mouse.move(g.x + g.width / 2, g.y + g.height / 2);
  await page.mouse.down();
  await page.mouse.move(g.x + g.width / 2, g.y + 40, { steps: 5 });
  await page.mouse.up();
  await at(page, 'mc-week', 2);
  await slot.focus();
  await page.keyboard.press('ArrowRight');
  await done(page);
  await untouched(page, 'mc-week');
  await page.getByTestId('practices').getByRole('button', { name: by('mc-auto').title }).click();
  await at(page, 'mc-auto', 0);
  await key(page, 'plan.auto').click();
  await at(page, 'mc-auto', 1);
  await key(page, 'plan.preview').getByRole('checkbox').first().uncheck();
  await at(page, 'mc-auto', 2);
  await key(page, 'plan.accept').click();
  await done(page);
});

test('by hand: many tasks, a routine and an import', async ({ page, phone }) => {
  await open(page, phone, 'mc-bulk');
  await key(page, 'tasks.rows').getByLabel(/^Select/).nth(0).click();
  await key(page, 'tasks.rows').getByLabel(/^Select/).nth(1).click();
  await at(page, 'mc-bulk', 1);
  await key(page, 'tasks.bulk').getByLabel('Estimate').selectOption({ index: 1 });
  await at(page, 'mc-bulk', 2);
  await page.keyboard.press('Control+z');
  await done(page);
  await untouched(page, 'mc-bulk');
  await page.getByTestId('practices').getByRole('button', { name: by('mc-routine').title }).click();
  await at(page, 'mc-routine', 0);
  await key(page, 'routine.new').click();
  await page.getByLabel('Name').fill('Calm start');
  await page.getByLabel('Step 1').fill('Water');
  await at(page, 'mc-routine', 1);
  await key(page, 'routine.save').getByRole('button').click();
  await at(page, 'mc-routine', 2);
  await page.getByLabel('Be ready by').fill('08:15');
  await done(page);
  await untouched(page, 'mc-routine');
  await page.getByTestId('practices').getByRole('button', { name: by('mc-import').title }).click();
  await at(page, 'mc-import', 0);
  await key(page, 'import.copy').click();
  await at(page, 'mc-import', 1);
  await coach(page).getByRole('button', { name: 'Paste the example' }).click();
  await at(page, 'mc-import', 2);
  await key(page, 'import.save').click();
  await done(page);
});

test('by hand: big rocks and a season', async ({ page, phone }) => {
  await open(page, phone, 'mc-rocks');
  const card = key(page, 'plan.rocks').locator('.pcard').first();
  const a = (await card.boundingBox())!, c = (await page.getByTestId('day-2026-07-16').boundingBox())!;
  await page.mouse.move(a.x + 30, a.y + 12);
  await page.mouse.down();
  await page.mouse.move(a.x + 60, a.y + 20, { steps: 3 });
  await page.mouse.move(c.x + 40, 420, { steps: 8 });
  await page.mouse.up();
  await at(page, 'mc-rocks', 1);
  await coach(page).getByRole('button', { name: 'Finish' }).click();
  await done(page);
  await untouched(page, 'mc-rocks');
  await page.getByTestId('practices').getByRole('button', { name: by('mc-season').title }).click();
  await at(page, 'mc-season', 0);
  await key(page, 'season.new').click();
  await key(page, 'season.form').getByRole('checkbox').first().check();
  await key(page, 'season.form').getByLabel('Name of the season').fill('Spring');
  await key(page, 'season.form').getByRole('button', { name: 'Start the season' }).click();
  await at(page, 'mc-season', 1);
  await expect(page.getByTestId('season')).toContainText('Week 1 of 12');
  await coach(page).getByRole('button', { name: 'Next' }).click();
  await at(page, 'mc-season', 2);
  await expect(page.getByTestId('season')).toContainText('Spring');
  await coach(page).getByRole('button', { name: 'Finish' }).click();
  await done(page);
  await untouched(page, 'mc-season');
});

test('back repeats a step, and the way out leaves nothing behind', async ({ page, phone }) => {
  await open(page, phone, 'mc-offline');
  await coach(page).getByRole('button', { name: 'Skip this step' }).click();
  await at(page, 'mc-offline', 1);
  await coach(page).getByRole('button', { name: 'Back' }).click();
  await at(page, 'mc-offline', 0);
  await key(page, 'bridge.today').getByRole('checkbox', { checked: false }).first().click();
  await at(page, 'mc-offline', 1);
  await expect(page.getByTestId('unsent')).toHaveText('1 change waits here.');
  await coach(page).getByRole('button', { name: 'Leave the practice' }).click();
  await expect(page.getByTestId('practices')).toBeVisible();
  await expect(page.getByTestId('status')).toHaveText('Phone connected');
  await expect(page.getByTestId('practices').getByRole('button', { name: by('mc-offline').title })).not.toContainText('Done');
});

test('one offer a day, and only once', async ({ page, phone }) => {
  await phone.run('settings.set', { key: 'onboarded', value: true });
  await phone.run('settings.set', { key: 'firstDay', value: '2020-01-01' });
  await pair(page, phone);
  await expect(page.getByTestId('offer')).toContainText('Tour of Mission Control');
  await page.getByTestId('offer').getByRole('button', { name: 'Not now' }).click();
  await page.keyboard.press('3');
  await expect(page.getByRole('heading', { name: 'Task Workbench' })).toBeVisible();
  await expect(page.getByTestId('offer')).toBeHidden();
  await phone.run('settings.set', { key: 'tipDay', value: '2020-01-02' });
  await expect(page.getByTestId('offer')).toContainText('Task Workbench: many at once');
  await page.keyboard.press('2');
  await expect(page.getByTestId('offer')).toBeHidden();
});
