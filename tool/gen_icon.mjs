// Draws the app icon and the dashboard icon from design/icon.svg. Run: node tool/gen_icon.mjs
// Set CHROME to a browser when Playwright has none of its own.
import { createRequire } from 'node:module';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
const root = new URL('..', import.meta.url).pathname;
const { chromium } = createRequire(`${root}web_dashboard/package.json`)('@playwright/test');
const svg = readFileSync(`${root}design/icon.svg`, 'utf8'), set = `${root}ios/Runner/Assets.xcassets/AppIcon.appiconset`;
const browser = await chromium.launch(process.env.CHROME ? { executablePath: process.env.CHROME } : {});
const shot = async (size, path, art = svg, omitBackground = false) => {
  const page = await browser.newPage({ viewport: { width: size, height: size } });
  await page.setContent(`<style>body{margin:0}svg{display:block;width:100vw;height:100vh}</style>${art}`);
  await page.screenshot({ path, omitBackground });
  await page.close();
};
await shot(1024, `${set}/AppIcon.png`);
// Android cuts its own shape out of two layers, and only the middle 72 of 108 parts are sure to be seen.
const draw = `${root}android/app/src/main/res/drawable-xxxhdpi`, sky = /<rect width="1024" height="1024" fill="url\(#sky\)"\/>/;
const layer = (s) => s.replace('viewBox="0 0 1024 1024"', 'viewBox="-256 -256 1536 1536"');
mkdirSync(draw, { recursive: true });
await shot(432, `${draw}/icon_sky.png`, layer(svg.replace(/<\/defs>[\s\S]*/, '</defs><rect x="-256" y="-256" width="1536" height="1536" fill="url(#sky)"/></svg>')));
await shot(432, `${draw}/icon_station.png`, layer(svg.replace(sky, '')), true);
if (process.argv[2]) await Promise.all([40, 60, 120, 180].map((n) => shot(n, `${process.argv[2]}/icon-${n}.png`)));
await browser.close();
writeFileSync(`${set}/Contents.json`, `${JSON.stringify({ images: [{ filename: 'AppIcon.png', idiom: 'universal', platform: 'ios', size: '1024x1024' }], info: { author: 'xcode', version: 1 } }, null, 2)}\n`);
// The browser tab shows the same picture with round corners.
writeFileSync(`${root}web_dashboard/public/icon.svg`, svg.replace('<defs>', '<defs><clipPath id="tile"><rect width="1024" height="1024" rx="230"/></clipPath>').replace('</defs>', '</defs><g clip-path="url(#tile)">').replace('</svg>', '</g></svg>'));
