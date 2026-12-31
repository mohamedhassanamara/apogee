/* No libraries, no requests to anybody. Without this file the page still tells the whole story. */
const $ = (q, el = document) => el.querySelector(q), $$ = (q, el = document) => [...el.querySelectorAll(q)];
const root = document.documentElement, calm = matchMedia('(prefers-reduced-motion: reduce)'), dark = matchMedia('(prefers-color-scheme: dark)');
const theme = () => { root.dataset.theme = dark.matches ? 'dark' : 'light'; };
theme();
dark.addEventListener('change', theme);
const once = (el, run, amount) => new IntersectionObserver((e, me) => { if (e.some((x) => x.isIntersecting)) { me.disconnect(); run(); } }, { threshold: amount }).observe(el);
const wait = (ms) => new Promise((r) => setTimeout(r, calm.matches ? 0 : ms));

// ---- the four steps: the phone shows the step in the middle of the window -----------------------
const steps = $$('.walk li'), screens = $$('#follow picture');
const show = (i) => { steps.forEach((s, n) => s.classList.toggle('on', n === i)); screens.forEach((s, n) => s.classList.toggle('on', n === i)); };
show(0);
const middle = new IntersectionObserver((list) => { for (const e of list) if (e.isIntersecting) show(steps.indexOf(e.target)); }, { rootMargin: '-50% 0px -50% 0px' });
steps.forEach((s) => middle.observe(s));

// ---- demos: the pictures of a practice, played while visible, with a pause button ---------------
for (const demo of $$('.demo')) {
  const { demo: name, frames, taps } = demo.dataset, n = +frames, spots = taps.split(' ');
  const img = $('img', demo), source = $('source', demo), tap = $('.tap', demo), caps = $$('.caps p', demo), button = $('.play', demo);
  let i = 0, playing = !calm.matches, visible = false, timer, ready = false;
  const url = (k, t) => `img/demo-${name}-${k + 1}-${t}.webp`;
  const label = () => { button.textContent = calm.matches ? 'Next picture' : playing ? 'Pause' : 'Play'; button.setAttribute('aria-label', `${button.textContent}: ${$('h3', demo).textContent}`); };
  function draw() {
    source.srcset = url(i, 'dark'); img.src = url(i, 'light'); img.alt = `${$('h3', demo).textContent}: ${caps[i].textContent}`;
    caps.forEach((c, k) => c.classList.toggle('on', k === i));
    tap.classList.remove('on');
    if (spots[i] === '-') return;
    const [x, y] = spots[i].split(',');
    tap.style.left = `${x}%`; tap.style.top = `${y}%`;
    void tap.offsetWidth;
    tap.classList.add('on');
  }
  const step = () => { i = (i + 1) % n; draw(); };
  function run() {
    clearInterval(timer);
    if (visible && !ready) { ready = true; for (let k = 1; k < n; k++) new Image().src = url(k, dark.matches ? 'dark' : 'light'); }
    if (visible && playing && !calm.matches && !document.hidden) timer = setInterval(step, 2400);
  }
  button.hidden = false;
  button.addEventListener('click', () => { if (calm.matches) step(); else { playing = !playing; label(); run(); } });
  calm.addEventListener('change', () => { label(); run(); });
  document.addEventListener('visibilitychange', run);
  new IntersectionObserver(([e]) => { visible = e.isIntersecting; run(); }, { threshold: .4 }).observe(demo);
  caps[0].classList.add('on');
  tap.style.left = `${spots[0].split(',')[0]}%`; tap.style.top = `${spots[0].split(',')[1]}%`; tap.classList.add('on');
  label();
}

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
  say.textContent = b.dataset.text; say.setAttribute('aria-labelledby', b.id);
  const url = (t) => `img/desk-${b.dataset.shot}-${t}.webp`;
  const next = Object.assign(new Image(), { src: url(dark.matches ? 'dark' : 'light') });
  shot.classList.add('swap');
  await Promise.all([next.decode().catch(() => {}), wait(260)]);
  if (b.getAttribute('aria-selected') !== 'true') return;
  $('#desk-dark').srcset = url('dark'); shot.src = url('light'); shot.alt = `${b.textContent} in Mission Control`;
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
