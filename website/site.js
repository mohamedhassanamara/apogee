/* One scroll loop drives every scene. No libraries, no requests to anybody. */
const $ = (q, el = document) => el.querySelector(q), $$ = (q, el = document) => [...el.querySelectorAll(q)];
const root = document.documentElement, calm = matchMedia('(prefers-reduced-motion: reduce)');
const clamp = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v)), mix = (a, b, t) => a + (b - a) * t;
const out = (t) => 1 - (1 - t) ** 4;
const NS = 'http://www.w3.org/2000/svg';
const make = (name, attrs, parent) => { const e = document.createElementNS(NS, name); for (const k in attrs) e.setAttribute(k, attrs[k]); parent.append(e); return e; };

// ---- the station is put together from the same parts as in the app -------------------------
const slots = { sleepPod: [147, 14], gymBay: [34, 96], library: [260, 96], workDeck: [34, 196], focusDome: [260, 196], commsTower: [34, 292], greenhouse: [260, 292] };
const climb = $('.climb'), panels = $$('.panels article'), rig = $('#rig'), phone = $('#climb-phone');
const parts = panels.filter((p) => p.dataset.module).map((p) => {
  const [x, y] = slots[p.dataset.module], side = x === 147 ? 0 : x < 195 ? -1 : 1;
  const arm = side && make('path', { class: 'arm', d: side < 0 ? `M185 ${y + 60}H112` : `M205 ${y + 60}H278`, pathLength: 1, 'stroke-dasharray': '0 1' }, rig);
  const g = make('g', { class: 'dim', opacity: 0 }, rig);
  make('use', { href: `#a-${p.dataset.module}`, transform: `translate(${x} ${y}) scale(.96)` }, g);
  const img = Object.assign(new Image(), { src: `img/phone-${p.dataset.shot}.webp`, alt: '' });
  phone.append(img);
  return { g, arm, side, img, cx: x + 48, cy: y + 48 };
});

let step = -1;
function climbTo(p) {
  // The first stretch belongs to the bare mast, then every module gets its own.
  const at = p * (parts.length + 1), now = clamp(Math.floor(at), 0, parts.length);
  parts.forEach((m, i) => {
    const t = clamp((at - i - .72) / .42), e = calm.matches ? +(t > .5) : out(t);
    if (m.arm) m.arm.setAttribute('stroke-dasharray', `${clamp(e * 2)} 1`);
    m.g.setAttribute('opacity', clamp(e * 3));
    const far = 1 - e;
    m.g.setAttribute('transform', `translate(${m.side * 190 * far} ${(m.side ? 46 : -190) * far}) rotate(${m.side * 24 * far} ${m.cx} ${m.cy})`);
    m.g.classList.toggle('dim', t < .97);
  });
  // The camera starts close to the mast and steps back while the station grows.
  const s = mix(1.32, 1, out(clamp(at / 3.5)));
  rig.setAttribute('transform', `translate(195 ${230 - at * 1.5}) scale(${s}) rotate(${calm.matches ? 0 : Math.sin(at * 1.1) * 1.6}) translate(-195 -230)`);
  if (now === step) return;
  step = now;
  panels.forEach((a, i) => { a.classList.toggle('on', i === now); a.classList.toggle('past', i < now); });
  parts.forEach((m, i) => m.img.classList.toggle('on', i === now - 1));
  phone.classList.toggle('away', now === 0);
}

// ---- stars -----------------------------------------------------------------------------------
const canvas = $('#stars'), ink = canvas.getContext('2d');
let seed = 7;
const any = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
const stars = Array.from({ length: 170 }, (_, i) => ({ x: any(), y: any(), r: .4 + any() ** 3 * 1.3, z: .03 + any() * .13, k: i }));
let w = 0, h = 0;
function drawStars(y, time) {
  if (root.dataset.theme !== 'dark') return;
  ink.clearRect(0, 0, canvas.width, canvas.height);
  ink.fillStyle = '#DCE4F5';
  const q = canvas.width / w, move = calm.matches ? 0 : y;
  for (const s of stars.slice(0, w < 760 ? 70 : 170)) {
    const top = (((s.y * h - move * s.z) % h) + h) % h;
    ink.globalAlpha = .12 + .3 * s.r * Math.abs(Math.sin(s.k + (calm.matches ? 0 : time / 2600)));
    ink.beginPath(); ink.arc(s.x * w * q, top * q, s.r * q, 0, 7); ink.fill();
  }
}

// ---- scroll ----------------------------------------------------------------------------------
const planet = $('.planet'), day = $('.day'), arc = $('.arc'), sun = $('#sun'), arcPath = $('.arc path'), shots = $$('.shots li');
const desk = $('#desk'), words = $$('.private h2 span'), get = $('.get'), orbit = $('.path'), craft = $('#craft'), needle = $('.gauge i'), km = $('#km');
let box = {}, wide = true;
function measure() {
  w = innerWidth; h = innerHeight; wide = w > 1080;
  const q = Math.min(2, devicePixelRatio || 1);
  canvas.width = w * q; canvas.height = h * q;
  const top = (e) => { let y = 0; for (let n = e; n; n = n.offsetParent) y += n.offsetTop; return { y, h: e.offsetHeight }; };
  box = { climb: top(climb), arc: top(arc), shots: top(shots[0]), desk: top(desk), words: words.map(top), orbit: top($('.orbit')), end: root.scrollHeight - h };
}
/** 0 when the element's top is at [from] of the window, 1 at [to]. */
const seen = (b, y, from, to) => clamp((from * h - (b.y - y)) / ((from - to) * h));

let shown = scrollY, last = -1;
function paint(y) {
  root.dataset.theme = y > h * .62 ? 'dark' : 'light';
  const p = clamp(y / box.end);
  needle.style.bottom = `${p * 100}%`;
  km.textContent = `${Math.round(100 + 2700 * p).toLocaleString('en')} km`;

  const inClimb = clamp((y - box.climb.y) / (box.climb.h - h));
  climbTo(inClimb);
  planet.style.transform = calm.matches ? `translateY(${y > h * .62 ? 60 : 0}vh)` : `translateY(${clamp(y / h, 0, 1) * 9 + inClimb * 34}vh) scale(${mix(1, .72, clamp(y / (box.climb.y + box.climb.h)))})`;

  const a = seen(box.arc, y, .95, .05), l = arcPath.getTotalLength(), pt = arcPath.getPointAtLength(l * a);
  sun.style.transform = `translate(${(pt.x / 1000) * arc.offsetWidth}px, ${(pt.y / 170) * arc.offsetHeight}px)`;
  arc.style.setProperty('--moon', clamp((a - .72) / .2));
  if (wide && !calm.matches) shots.forEach((s, i) => { s.style.transform = `translateY(${(1 - out(seen(box.shots, y, 1.05 + i * .02, .32 - i * .02))) * (90 + i * 75)}px)`; });

  const d = calm.matches ? 1 : seen(box.desk, y, 1, .22);
  desk.style.setProperty('--tilt', `${mix(48, 0, out(d))}deg`);
  desk.style.setProperty('--grow', mix(.8, 1, out(d)));
  desk.style.setProperty('--late', 1 - d);

  words.forEach((s, i) => s.style.setProperty('--lit', calm.matches ? 1 : out(seen(box.words[i], y, .95, .5))));

  const o = calm.matches ? 1 : seen(box.orbit, y, .85, .12), turn = Math.PI * o; // from the nearest point to the farthest one
  orbit.style.setProperty('--drawn', o / 2);
  craft.setAttribute('transform', `translate(${450 + 410 * Math.cos(turn)} ${230 + 190 * Math.sin(turn)})`);
}
function frame(time) {
  const goal = scrollY;
  shown = calm.matches || Math.abs(goal - shown) < .4 || Math.abs(goal - shown) > h * 3 ? goal : mix(shown, goal, .16);
  if (shown !== last) { paint(shown); last = shown; }
  drawStars(shown, time);
  if (!document.hidden) requestAnimationFrame(frame);
}
document.addEventListener('visibilitychange', () => { if (!document.hidden) requestAnimationFrame(frame); });
new ResizeObserver(() => { measure(); last = -1; }).observe(document.body);
calm.addEventListener('change', () => { last = -1; });
measure();
requestAnimationFrame(frame);

const once = (el, run, amount) => new IntersectionObserver((e, me) => { if (e.some((x) => x.isIntersecting)) { me.disconnect(); run(); } }, { threshold: amount }).observe(el);
const wait = (ms) => new Promise((r) => setTimeout(r, calm.matches ? 0 : ms));

// ---- quick capture: a small version of what the app understands ------------------------------
const line = $('#line'), chips = $('#chips'), title = $('#title');
const two = (n) => String(n).padStart(2, '0');
const rules = [
  [/\b(today|tomorrow|(?:mon|tues|wednes|thurs|fri|satur|sun)day)\b/i, (m) => m[1][0].toUpperCase() + m[1].slice(1).toLowerCase()],
  [/\b(1[0-2]|[1-9])(?::([0-5]\d))?\s?(am|pm)\b/i, (m) => `${two((m[1] % 12) + (m[3].toLowerCase() === 'pm' ? 12 : 0))}:${m[2] ?? '00'}`],
  [/\b([01]?\d|2[0-3]):([0-5]\d)\b/, (m) => `${two(m[1])}:${m[2]}`],
  [/\b(\d{1,2}h(?:\s?\d{1,2}m)?|\d{1,3}\s?m(?:in)?)\b/i, (m) => m[1].toLowerCase().replace(/\s?min/, 'm')],
  [/(^|\s)(#[\p{L}\d-]+)/u, (m) => m[2]],
  [/(^|\s)!(high|low)\b/i, (m) => `${m[2][0].toUpperCase()}${m[2].slice(1).toLowerCase()} priority`],
];
function read() {
  let text = line.value;
  const found = [];
  for (const [r, say] of rules) { const m = text.match(r); if (m) { const label = say(m); if (r.source.includes('[01]?') && found.some((f) => /^\d\d:/.test(f))) continue; found.push(label); text = text.replace(m[0], ' '); } }
  // Only what is new pops in.
  const old = new Map([...chips.children].map((c) => [c.textContent, c]));
  chips.replaceChildren(...found.map((f) => old.get(f) ?? Object.assign(document.createElement('span'), { textContent: f })));
  title.textContent = text.replace(/\s+/g, ' ').trim() || 'What is on your mind?';
}
let mine = false;
line.addEventListener('focus', () => { mine = true; });
line.addEventListener('input', read);
read();
if (!calm.matches) once(line, async () => {
  if (mine) return;
  const text = line.value;
  for (let i = 0; i <= text.length && !mine; i++) { line.value = text.slice(0, i); read(); await wait(text[i - 1] === ' ' ? 130 : 48); }
  if (mine && text.startsWith(line.value)) { line.value = text; read(); }
}, .9);

// ---- mission control ---------------------------------------------------------------------------
once($('.screen'), async () => { await wait(250); desk.classList.add('ask'); await wait(1900); desk.classList.add('open'); }, .55);
const tabs = $$('.tabs button'), shot = $('#desk-shot'), say = $('#tabtext');
async function choose(b) {
  tabs.forEach((t) => { t.setAttribute('aria-selected', t === b); t.tabIndex = t === b ? 0 : -1; });
  desk.classList.add('ask', 'open');
  say.textContent = b.dataset.text;
  const next = Object.assign(new Image(), { src: `img/desk-${b.dataset.shot}.webp` });
  shot.classList.add('swap');
  await Promise.all([next.decode().catch(() => {}), wait(260)]);
  if (b.getAttribute('aria-selected') !== 'true') return;
  shot.src = next.src; shot.alt = `${b.textContent} in Mission Control`;
  shot.classList.remove('swap');
}
tabs.forEach((b, i) => {
  b.addEventListener('click', () => choose(b));
  b.addEventListener('keydown', (e) => {
    const to = { ArrowRight: i + 1, ArrowLeft: i - 1, Home: 0, End: tabs.length - 1 }[e.key];
    if (to === undefined) return;
    e.preventDefault();
    const t = tabs[(to + tabs.length) % tabs.length];
    t.focus(); void choose(t);
  });
});

// ---- the widget ----------------------------------------------------------------------------------
const habits = $$('#widget button'), juno = $('.juno');
habits.forEach((b) => b.addEventListener('click', () => {
  const on = b.getAttribute('aria-pressed') !== 'true';
  b.setAttribute('aria-pressed', on);
  $('#kept').textContent = `${habits.filter((x) => x.getAttribute('aria-pressed') === 'true').length}/${habits.length}`;
  juno.classList.remove('cheer');
  if (on) { void juno.getBoundingClientRect(); juno.classList.add('cheer'); }
}));
juno.addEventListener('animationend', () => juno.classList.remove('cheer'));
