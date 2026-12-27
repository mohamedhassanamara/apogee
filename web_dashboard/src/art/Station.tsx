import { memo } from 'react';
import { useList } from '../api/store';
import type { StationState } from '../api/client';
import art from './art.gen.json';

interface Opt { l?: number; u?: number; o?: number; a?: string; ax?: number; ay?: number; st?: string[]; no?: string }
export type Shape = [string, unknown, string, Opt?];
const kebab = (s: string) => s.replace(/([A-Z])/g, '-$1').toLowerCase();
const ink = (c: string, dim: boolean) => (c === 'visor' ? '#0F1422' : dim ? (c === 'windowLit' ? 'var(--window-dim)' : `color-mix(in srgb, var(--${kebab(c)}), var(--hull-dark))`) : `var(--${kebab(c)})`);
export const drawings = art as unknown as { modules: Record<string, Shape[]>; core: Shape[]; solar: Shape[]; juno: Shape[]; decor: Record<string, Shape[]>; scene: { scale: number; core: number[]; solar: number[]; slots: number[][]; decor: Record<string, number[]> } };

/** The same drawings as on the phone, from the same source. */
export const Shapes = memo(function Shapes({ list, level = 9, dim = false, states = [] }: { list: Shape[]; level?: number; dim?: boolean; states?: string[] }) {
  return (
    <>
      {list.map(([kind, v, color, o = {}], i) => {
        if (level < (o.l ?? 1) || level > (o.u ?? 99) || (o.st && !o.st.some((s) => states.includes(s))) || (o.no && states.includes(o.no))) return null;
        const p = { fill: ink(color, dim), opacity: o.o, className: o.a && ['blink', 'pulse'].includes(o.a) ? `a-${o.a}` : undefined };
        const n = v as number[];
        switch (kind) {
          case 'r': return <rect key={i} {...p} x={n[0]} y={n[1]} width={n[2]} height={n[3]} rx={Math.min(n[4]!, n[2]! / 2, n[3]! / 2)} />;
          case 'c': return <circle key={i} {...p} cx={n[0]} cy={n[1]} r={n[2]} />;
          case 'e': return <ellipse key={i} {...p} cx={n[0]} cy={n[1]} rx={n[2]} ry={n[3]} />;
          case 'p': return <path key={i} {...p} d={v as string} />;
          default: { const [d, w] = v as [string, number]; return <path key={i} {...p} d={d} fill="none" stroke={p.fill} strokeWidth={w} strokeLinecap="round" strokeLinejoin="round" />; }
        }
      })}
    </>
  );
});

const stars = Array.from({ length: 48 }, (_, i) => [(i * 97.3) % 390, ((i * 61.7) % 330) + 4, 0.6 + ((i * 7) % 10) / 9] as const);
export const slotOf = (i: number) => drawings.scene.slots[i] ?? [0, 0];

export function StationArt({ s, className, children }: { s: StationState; className?: string; children?: React.ReactNode }) {
  const decor = useList('shopItem', (i) => i.kind === 'decoration' && i.equipped), sc = drawings.scene;
  const high = Math.sqrt(Math.max(0, Math.min(1, (s.altitude - 100) / 2700))), r = 520 - 220 * high, top = 326 + 58 * high;
  const placed = new Set(s.modules.flatMap((m) => m.decorations));
  const name = (k: string) => k.split('.').at(-1)!;
  return (
    <svg viewBox="0 0 390 440" preserveAspectRatio="xMidYMid slice" className={className} role="img" aria-label={s.modules.map((m) => `${m.title} ${m.level}`).join(', ')}>
      <defs><linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stopColor="var(--sky-top)" /><stop offset="1" stopColor="var(--sky-bottom)" /></linearGradient><clipPath id="globe"><circle cx="195" cy={top + r} r={r} /></clipPath></defs>
      <rect width="390" height="440" fill="url(#sky)" />
      {stars.map(([x, y, q], i) => <circle key={i} cx={x} cy={y} r={q} fill="var(--star)" opacity={0.35 + (i % 5) / 9} />)}
      <circle cx="195" cy={top + r} r={r + 26} fill="var(--planet)" opacity="0.16" /><circle cx="195" cy={top + r} r={r + 11} fill="var(--planet)" opacity="0.16" />
      <g clipPath="url(#globe)">
        <rect y="280" width="390" height="160" fill="var(--planet)" />
        {[[70, 46, 96], [214, 26, 120], [330, 62, 84], [130, 88, 110]].map(([x, y, w]) => <g key={x} fill="var(--planet-land)"><rect x={x! - w! / 2} y={top + y!} width={w} height={w! * 0.24} rx="16" /><rect x={x! - w! / 5} y={top + y! + 13} width={w! * 0.6} height={w! * 0.2} rx="12" /></g>)}
      </g>
      <g className="hover-station">
        <g transform={`translate(${sc.solar.join(' ')})`}><Shapes list={drawings.solar} /></g>
        <g transform={`translate(${sc.core.join(' ')})`}><Shapes list={drawings.core} /></g>
        {s.modules.filter((m) => m.slot > 0).map((m) => { const [x, y] = slotOf(m.slot) as [number, number], left = x < 195, a = left ? x + 78 : 205, b = left ? 185 : x + 18, cy = y + 60; return <g key={m.key}><rect x={a} y={cy - 7} width={b - a} height="14" fill="var(--hull)" /><rect x={a} y={cy + 1} width={b - a} height="6" fill="var(--hull-shade)" /><rect x={left ? 170 : 212} y={cy - 10} width="8" height="20" rx="3" fill="var(--hull-dark)" /></g>; })}
        {s.modules.map((m) => (
          <g key={m.key} transform={`translate(${slotOf(m.slot).join(' ')}) scale(${sc.scale})`}>
            <Shapes list={drawings.modules[m.key]!} level={m.level} dim={m.dim} />
            {m.decorations.slice(0, 3).map((d, i) => <g key={d} transform={`translate(${[66, 4, 38][i]} ${[-2, 2, 62][i]}) scale(0.72)`}><Shapes list={drawings.decor[name(d)] ?? []} /></g>)}
          </g>
        ))}
        {decor.filter((d) => !placed.has(d.key)).map((d) => { const at = sc.decor[name(d.key)]; return at && <g key={d.id} transform={`translate(${at.join(' ')}) scale(0.85)`}><Shapes list={drawings.decor[name(d.key)]!} /></g>; })}
      </g>
      {children}
    </svg>
  );
}
