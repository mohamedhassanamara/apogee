// Draws the app icon and the dashboard icon from design/icon.svg. Run: node tool/gen_icon.mjs
// Set CHROME to a browser when Playwright has none of its own.
import { createRequire } from 'node:module';
import { readFileSync, writeFileSync } from 'node:fs';
const root = new URL('..', import.meta.url).pathname;
const { chromium } = createRequire(`${root}web_dashboard/package.json`)('@playwright/test');
const svg = readFileSync(`${root}design/icon.svg`, 'utf8'), set = `${root}ios/Runner/Assets.xcassets/AppIcon.appiconset`;
const browser = await chromium.launch(process.env.CHROME ? { executablePath: process.env.CHROME } : {});
const shot = async (size, path) => {
  const page = await browser.newPage({ viewport: { width: size, height: size } });
  await page.setContent(`<style>body{margin:0}svg{display:block;width:100vw;height:100vh}</style>${svg}`);
  await page.screenshot({ path });
  await page.close();
};
await shot(1024, `${set}/AppIcon.png`);
if (process.argv[2]) await Promise.all([40, 60, 120, 180].map((n) => shot(n, `${process.argv[2]}/icon-${n}.png`)));
await browser.close();
writeFileSync(`${set}/Contents.json`, `${JSON.stringify({ images: [{ filename: 'AppIcon.png', idiom: 'universal', platform: 'ios', size: '1024x1024' }], info: { author: 'xcode', version: 1 } }, null, 2)}\n`);
// The browser tab shows the same picture with round corners.
writeFileSync(`${root}web_dashboard/public/icon.svg`, svg.replace('<defs>', '<defs><clipPath id="tile"><rect width="1024" height="1024" rx="230"/></clipPath>').replace('</defs>', '</defs><g clip-path="url(#tile)">').replace('</svg>', '</g></svg>'));
