// Checks website/ before it is published: every file it names exists, nothing is loaded from elsewhere, links have a target.
//   node tool/check_website.mjs [folder]
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { join } from 'node:path';

const dir = process.argv[2] ?? 'website', bad = [];
const [html, css, js] = ['index.html', 'site.css', 'site.js'].map((f) => readFileSync(join(dir, f), 'utf8'));
const ids = [...html.matchAll(/\sid="([^"]+)"/g)].map((m) => m[1]), known = new Set(ids);
for (const i of ids) if (ids.indexOf(i) !== ids.lastIndexOf(i)) bad.push(`id used twice: ${i}`);
const used = new Set();
const need = (f, where) => { used.add(f); if (!existsSync(join(dir, f))) bad.push(`${where}: ${f} is missing`); };
for (const [, v] of html.matchAll(/\s(?:src|href)="([^"]*)"/g)) {
  if (v.startsWith('#')) { if (!known.has(v.slice(1))) bad.push(`link without a target: ${v}`); }
  else if (/^(?:[a-z]+:|\/)/i.test(v)) bad.push(`must be a relative address: ${v}`); // a project page lives below /<repository>/
  else need(v, 'index.html');
}
for (const [, v] of css.matchAll(/url\(([^)]+)\)/g)) need(v, 'site.css');
for (const [, v] of html.matchAll(/<article[^>]*data-shot="([^"]+)"/g)) need(`img/phone-${v}.webp`, 'climb');
for (const [, v] of html.matchAll(/<button[^>]*data-shot="([^"]+)"/g)) need(`img/desk-${v}.webp`, 'tabs');
need('og.png', 'og:image');
for (const f of readdirSync(join(dir, 'img'))) if (!used.has(`img/${f}`)) bad.push(`never shown: img/${f}`);
if (/\bhttps?:\/\//.test((css + js).replaceAll('http://www.w3.org/2000/svg', ''))) bad.push('site.css or site.js names another server');
for (const [tag] of html.matchAll(/<img[^>]*>/g)) if (!/\salt="/.test(tag)) bad.push(`picture without alt: ${tag}`);
if (bad.length) { console.error(bad.join('\n')); process.exit(1); }
console.log(`ok    website  ${used.size} files, ${known.size} ids`);
