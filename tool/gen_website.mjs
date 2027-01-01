// Fills website/ from the sources of the app, so page and app never look different.
//   node tool/gen_website.mjs                       drawings, colours, fonts, icon
//   node tool/gen_website.mjs APP WEB LEARN          also the pictures (needs cwebp). The folders come from:
//     SHOTS=APP flutter test test/ui/screens/
//     cd web_dashboard && SHOTS=WEB npx playwright test shots
//     SHOTS=LEARN flutter test test/ui/tutorial_skip1_test.dart test/ui/tutorial_skip2_test.dart test/ui/tutorial_skip3_test.dart
import { execFileSync } from 'node:child_process';
import { copyFileSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';

const art = JSON.parse(readFileSync('web_dashboard/src/art/art.gen.json', 'utf8'));
const kebab = (s) => s.replace(/([A-Z])/g, '-$1').toLowerCase();
const ink = (c) => (c === 'visor' ? '#0F1422' : `var(--${kebab(c)})`);
const motions = ['blink', 'pulse', 'flame', 'sway', 'orbit', 'drift', 'eye'];

function shape([kind, v, color, o = {}], states) {
  if ((o.l ?? 1) > 5 || (o.u ?? 99) < 5) return '';
  if (o.st && !o.st.some((s) => states.includes(s))) return '';
  if (o.no && states.includes(o.no)) return '';
  const cls = [color === 'windowLit' && 'lit', motions.includes(o.a) && `a-${o.a}`].filter(Boolean).join(' ');
  const a = (cls ? ` class="${cls}"` : '') + (o.o ? ` opacity="${o.o}"` : '') + (o.ax !== undefined ? ` style="transform-origin:${o.ax}px ${o.ay}px"` : '');
  const f = ` fill="${ink(color)}"`;
  if (kind === 'r') return `<rect x="${v[0]}" y="${v[1]}" width="${v[2]}" height="${v[3]}" rx="${Math.min(v[4], v[2] / 2, v[3] / 2)}"${f}${a}/>`;
  if (kind === 'c') return `<circle cx="${v[0]}" cy="${v[1]}" r="${v[2]}"${f}${a}/>`;
  if (kind === 'e') return `<ellipse cx="${v[0]}" cy="${v[1]}" rx="${v[2]}" ry="${v[3]}"${f}${a}/>`;
  if (kind === 'p') return `<path d="${v}"${f}${a}/>`;
  return `<path d="${v[0]}" fill="none" stroke="${ink(color)}" stroke-width="${v[1]}" stroke-linecap="round" stroke-linejoin="round"${a}/>`;
}
const group = (id, list, states = []) => `<g id="${id}">${list.map((s) => shape(s, states)).join('')}</g>`;
const drawings = [
  group('a-core', art.core), group('a-solar', art.solar),
  ...Object.entries(art.modules).map(([k, list]) => group(`a-${k}`, list)),
  group('a-juno', art.juno, ['idle', 'happy']),
].join('\n');
const page = 'website/index.html';
const html = readFileSync(page, 'utf8');
const filled = html.replace(/(<!-- drawings -->)[\s\S]*?(<!-- \/drawings -->)/, (_, a, b) => `${a}\n${drawings}\n${b}`);
if (!html.includes('<!-- /drawings -->')) throw new Error('The place for the drawings is missing in website/index.html');
writeFileSync(page, filled);

mkdirSync('website/fonts', { recursive: true });
copyFileSync('web_dashboard/src/theme/tokens.css', 'website/tokens.css');
copyFileSync('design/icon.svg', 'website/icon.svg');
for (const f of ['bricolage-grotesque-latin-wght-normal', 'figtree-latin-wght-normal']) copyFileSync(`web_dashboard/public/fonts/${f}.woff2`, `website/fonts/${f}.woff2`);
for (const f of ['BricolageGrotesque-OFL', 'Figtree-OFL']) copyFileSync(`docs/licenses/${f}.txt`, `website/fonts/${f}.txt`);

const [app, web, learn] = process.argv.slice(2);
if (app && web) {
  mkdirSync('website/img', { recursive: true });
  const webp = (from, to, w, q) => execFileSync('cwebp', ['-quiet', '-q', String(q), '-resize', String(w), '0', from, '-o', `website/img/${to}.webp`]);
  for (const n of ['plan-day', 'focus-running', 'plan-habits', 'sleep', 'sport', 'books', 'screentime', 'capture', 'landing']) webp(`${app}/large-dark/${n}.png`, `phone-${n}`, 600, 84);
  for (const n of ['player', 'today']) webp(`${app}/large-light/${n}.png`, `phone-${n}-light`, 600, 84); // the morning of the day scene
  webp(`${app}/entry-large-dark/m2-pair.png`, 'phone-pair', 600, 84);
  for (const n of ['planner', 'insights', 'goals', 'routines', 'station', 'wall-running', 'board']) webp(`${web}/desktop-1920-dark/${n}.png`, `desk-${n}`, 1600, 80);
}
if (learn) for (const [i, n] of ['flight-2', 'flight-3', 'station-1'].entries()) execFileSync('cwebp', ['-quiet', '-q', '84', '-resize', '600', '0', `${learn}/${n}.png`, '-o', `website/img/phone-learn-${i + 1}.webp`]);
