import en from './en.json';

/** Same idea as on the phone: the English source text is the key. Supports `{name}` and `{n, plural, one{# x} other{# y}}`. */
let catalog: Record<string, string> = en;
let locale = 'en';
export type Msg = { t: string; a?: Record<string, unknown> };
export function setCatalog(l: string, c: Record<string, string>) {
  locale = l;
  catalog = c;
}
export const getLocale = () => locale;

function closing(s: string, open: number): number {
  let depth = 0;
  for (let i = open; i < s.length; i++) {
    if (s[i] === '{') depth++;
    else if (s[i] === '}' && --depth === 0) return i;
  }
  return s.length;
}

export function format(pattern: string, args: Record<string, unknown> = {}): string {
  let out = '';
  for (let i = 0; i < pattern.length; i++) {
    if (pattern[i] !== '{') {
      out += pattern[i];
      continue;
    }
    const end = closing(pattern, i);
    const inner = pattern.slice(i + 1, end);
    const m = /^\s*(\w+)\s*,\s*plural\s*,/.exec(inner);
    if (m) {
      const n = Number(args[m[1]!]);
      const cases: Record<string, string> = {};
      const re = /(=\d+|\w+)\s*\{/g;
      re.lastIndex = m[0].length;
      for (let c = re.exec(inner); c; c = re.exec(inner)) {
        const e = closing(inner, re.lastIndex - 1);
        cases[c[1]!] = inner.slice(re.lastIndex, e);
        re.lastIndex = e + 1;
      }
      const pick = cases[`=${n}`] ?? cases[new Intl.PluralRules(locale).select(n)] ?? cases.other ?? '';
      out += format(pick, args).replaceAll('#', n.toLocaleString(locale));
    } else {
      const v = args[inner.trim()];
      out += typeof v === 'number' ? v.toLocaleString(locale) : String(v ?? '');
    }
    i = end;
  }
  return out;
}

export const tr = (source: string, args?: Record<string, unknown>) => {
  const p = catalog[source] ?? source;
  return args || p.includes('{') ? format(p, args) : p;
};
export const msg = (m: Msg | null | undefined) => (m ? tr(m.t, m.a) : '');
