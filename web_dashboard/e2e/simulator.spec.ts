import type { Page } from '@playwright/test';
import { test, expect } from '@playwright/test';
import { lan } from './phone';

/**
 * Against the real app: start Mission Control in the simulator, then
 *   SIM=8090 npx playwright test simulator --workers 1
 * Somebody (or a simulator tool) allows the browser and sends the app to the background when the log says so.
 */
const port = process.env.SIM;
test.skip(!port, 'needs the running app, see above');
test.setTimeout(240000);

const today = () => new Date().toLocaleDateString('sv');
const say = (s: string) => console.log(`>>> ${s}`);
async function connect(page: Page, host: string) {
  await page.emulateMedia({ reducedMotion: 'reduce' });
  await page.goto(`http://${host}:${port}/`);
  await page.getByRole('button', { name: 'Connect to the phone' }).click();
  say(`allow ${await page.getByTestId('code').textContent()} for ${host}`);
  await expect(page.getByTestId('status')).toHaveText('Phone connected', { timeout: 58000 });
}

for (const host of ['localhost', lan!]) {
  test(`the real app through ${host === 'localhost' ? 'localhost' : 'the network address'}`, async ({ page }) => {
    const errors: string[] = [], name = `Sim ${Date.now() % 100000}`;
    page.on('pageerror', (e) => errors.push(e.message));
    await connect(page, host);
    const find = async () => ((await page.evaluate(async () => (await fetch('/api/v1/entities/task')).json())).items as { title: string; scheduledMin: number | null; status: string; estimateMin: number }[]).filter((t) => t.title.startsWith(name));

    await page.keyboard.press('4');
    await page.getByRole('button', { name: 'Paste a list' }).click();
    await page.getByRole('textbox', { name: 'List' }).fill(`${name} A 60m\n${name} B 60m`);
    await page.getByRole('button', { name: 'Add 2 tasks' }).click();
    await page.getByRole('checkbox', { name: `Select ${name} A` }).click();
    await page.getByRole('checkbox', { name: `Select ${name} B` }).click();
    await page.getByTestId('bulk').getByRole('combobox', { name: 'Estimate' }).selectOption('45');
    await expect.poll(async () => (await find()).map((t) => t.estimateMin)).toEqual([45, 45]);
    say('bulk edit ok');
    await page.keyboard.press('Escape');

    await page.keyboard.press('2');
    const card = page.getByTestId('backlog').getByText(`${name} A`);
    await card.scrollIntoViewIfNeeded();
    await page.locator('.gridwrap').evaluate((e) => { e.scrollTop = 900; });
    const b = (await page.getByTestId(`day-${today()}`).boundingBox())!, c = (await card.boundingBox())!;
    await page.mouse.move(c.x + 10, c.y + 6);
    await page.mouse.down();
    await page.mouse.move(c.x + 60, c.y + 30, { steps: 3 });
    await page.mouse.move(b.x + b.width / 2, b.y + 20 * 60 * 0.85 + 14, { steps: 6 });
    await page.mouse.up();
    await expect.poll(async () => (await find()).find((t) => t.title.endsWith('A'))?.scheduledMin).toBe(1200);
    say('drag ok');

    say('send the app to the background');
    await expect(page.getByText('Phone is asleep, open Apogee to reconnect.')).toBeVisible({ timeout: 60000 });
    await page.keyboard.press('n');
    await page.getByRole('textbox', { name: 'Task' }).fill(`${name} offline`);
    await page.keyboard.press('Enter');
    await expect(page.getByTestId('unsent')).toHaveText('1 change waits here.');
    say('open the app again');
    await expect(page.getByTestId('status')).toHaveText('Phone connected', { timeout: 60000 });
    await expect(page.getByTestId('unsent')).toHaveCount(0);
    expect((await find()).filter((t) => t.title.endsWith('offline'))).toHaveLength(1);
    say('replay ok');
    expect(errors).toEqual([]);
  });
}
