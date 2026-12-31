import { mkdirSync, writeFileSync } from 'node:fs';
import type { Page } from '@playwright/test';
import { expect, pair, test } from './phone';

/** Pictures for the website, taken while the practice "Plan your week" is done by hand: SHOTS=folder npx playwright test film */
test.skip(!process.env.SHOTS, 'only on request');
for (const theme of ['light', 'dark'] as const) {
  test(`film ${theme}`, async ({ page, phone }) => {
    const dir = `${process.env.SHOTS}/film-${theme}`, frames: { x?: number; y?: number }[] = [], w = 1280, h = 800;
    mkdirSync(dir, { recursive: true });
    const frame = async (p: Page, at?: { x: number; y: number }) => {
      await p.waitForTimeout(450);
      frames.push(at ? { x: Math.round((at.x / w) * 100), y: Math.round((at.y / h) * 100) } : {});
      await p.screenshot({ path: `${dir}/week-${frames.length}.png` });
    };
    await page.setViewportSize({ width: w, height: h });
    await page.emulateMedia({ colorScheme: theme });
    await phone.run('settings.set', { key: 'onboarded', value: true });
    await phone.run('settings.set', { key: 'tipDay', value: new Date().toLocaleDateString('sv') });
    await pair(page, phone);
    await page.goto(`${page.url().split('#')[0]}#/learn`);
    await page.getByTestId('practices').getByRole('button', { name: 'Plan your week' }).click();
    const card = page.getByTestId('backlog').locator('.pcard').first(), title = await card.locator('.strong').textContent();
    await expect(card).toBeVisible();
    const a = (await card.boundingBox())!, day = (await page.getByTestId('day-2026-07-16').boundingBox())!;
    const from = { x: a.x + 60, y: a.y + 14 }, to = { x: day.x + day.width / 2, y: 470 };
    await frame(page, from);
    await page.mouse.move(from.x, from.y);
    await page.mouse.down();
    await page.mouse.move(to.x, to.y, { steps: 8 });
    await frame(page, to);
    await page.mouse.up();
    const slot = page.getByTestId('day-2026-07-16').getByRole('button', { name: title! });
    await expect(slot).toBeVisible();
    await page.mouse.move(5, 5);
    await frame(page);
    await slot.hover();
    const g = (await slot.getByTestId('resize').boundingBox())!, edge = { x: g.x + g.width / 2, y: g.y + g.height / 2 };
    await page.mouse.move(edge.x, edge.y);
    await page.mouse.down();
    await page.mouse.move(edge.x, edge.y + 38, { steps: 5 });
    await page.mouse.up();
    await frame(page, { x: edge.x, y: edge.y + 38 });
    writeFileSync(`${dir}/week.json`, JSON.stringify(frames));
  });
}
