// The picture that link previews show: the top of website/index.html, 1200 x 630.
//   node tool/gen_og.mjs        (CHROME=path of a Chromium when Playwright has not downloaded its own)
import { fileURLToPath, pathToFileURL } from 'node:url';
import { chromium } from '../web_dashboard/node_modules/@playwright/test/index.mjs';

const root = fileURLToPath(new URL('..', import.meta.url));
const browser = await chromium.launch({ executablePath: process.env.CHROME });
const page = await browser.newPage({ viewport: { width: 1200, height: 630 }, colorScheme: 'light' });
await page.goto(pathToFileURL(`${root}website/index.html`).href);
await page.addStyleTag({ content: '.top nav, .hero .actions { display: none !important } .hero { min-height: 630px; padding-top: 70px }' });
await page.evaluate(() => document.fonts.ready);
await page.waitForTimeout(400);
await page.screenshot({ path: `${root}website/og.png` });
await browser.close();
