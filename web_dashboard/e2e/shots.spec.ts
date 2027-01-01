import { pair, test } from './phone';

/** Pictures of every workspace: SHOTS=folder npx playwright test shots */
const places = ['bridge', 'planner', 'tasks', 'routines', 'insights', 'goals', 'review', 'wall', 'station', 'rules', 'import', 'print', 'data'];
test.skip(!process.env.SHOTS, 'only on request');
test.use({ options: ['--demo'] });
test.setTimeout(120000);
for (const [w, h] of [[1280, 800], [1920, 1080]] as const) {
  for (const theme of ['dark', 'light'] as const) {
    test(`${w} ${theme}`, async ({ page, phone }) => {
      await page.setViewportSize({ width: w, height: h });
      await page.emulateMedia({ colorScheme: theme });
      await pair(page, phone);
      const shot = async (n: string) => { await page.waitForTimeout(350); await page.screenshot({ path: `${process.env.SHOTS}/desktop-${w}-${theme}/${n}.png` }); };
      for (const p of places) {
        await page.goto(`http://localhost:${phone.port}/#/${p}`);
        await page.waitForTimeout(p === 'insights' ? 700 : 200);
        await shot(p);
      }
      await page.goto(`http://localhost:${phone.port}/#/goals`);
      await page.getByRole('button', { name: /^Milestone / }).last().focus();
      await page.keyboard.press('Enter');
      await shot('milestone');
      await page.getByRole('button', { name: 'Tree', exact: true }).click();
      await shot('goal-tree');
      await page.goto(`http://localhost:${phone.port}/#/rules`);
      await page.getByTestId('rules').getByRole('button', { name: /Deep work/ }).click();
      await page.waitForTimeout(400);
      await shot('rule-edit');
      await phone.run('focus.start', { plannedMin: 50, intention: 'First draft of the outline' });
      await page.goto(`http://localhost:${phone.port}/#/wall`);
      await shot('wall-running');
      await phone.run('focus.cancel');
      await page.goto(`http://localhost:${phone.port}/#/planner`);
      await page.getByRole('button', { name: 'Week after' }).click();
      await page.getByRole('button', { name: 'Auto-plan' }).click();
      await shot('planner-auto');
      if (w === 1280 && theme === 'dark') console.log(await page.locator('.gridwrap').evaluate((e) => [e.scrollTop, e.scrollHeight, e.clientHeight]));
      await page.goto(`http://localhost:${phone.port}/#/tasks`);
      await page.getByRole('button', { name: 'Board', exact: true }).click();
      await shot('board');
      await page.getByRole('button', { name: 'Table', exact: true }).click();
      for (const n of [1, 2, 3]) await page.getByTestId('rows').getByRole('checkbox', { name: /^Select/ }).nth(n).click();
      await shot('bulk');
      await page.getByTestId('rows').locator('.linkish').first().click();
      await shot('drawer');
      await page.keyboard.press('Escape');
      await page.keyboard.press('ControlOrMeta+k');
      await shot('palette');
      await page.keyboard.press('Escape');
      await page.keyboard.press('?');
      await shot('keys');
    });
  }
}
