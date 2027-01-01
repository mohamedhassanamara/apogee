import { keepPreviousData, useQuery } from '@tanstack/react-query';
import { useMemo, useState } from 'react';
import { Bar as RBar, BarChart, CartesianGrid, Line, LineChart, ResponsiveContainer, Scatter, ScatterChart, Tooltip, XAxis, YAxis } from 'recharts';
import { get, type Insights, type LinkReply } from '../api/client';
import { useTable, useToday } from '../api/store';
import { msg, tr } from '../i18n';
import { addDays, dayMini, dayShort, diffDays, duration, isoWeekday, range, weekStart } from '../lib/day';
import { Card, cx, Empty, Seg } from '../ui';

const MINUTES = new Set(['focus', 'reading', 'movement', 'social', 'reclaimed']), HOURS = new Set(['sleep', 'work']), GUESS = new Set(['social', 'reclaimed']);
export function show(measure: string, v: number): string {
  const t = MINUTES.has(measure) ? duration(v) : HOURS.has(measure) ? duration(v * 60) : v.toLocaleString(undefined, { maximumFractionDigits: 1 });
  return GUESS.has(measure) ? `≈ ${t}` : t;
}
/** Round steps, also for minutes, where 200 would be an odd "3h 20m". */
export function ticks(max: number, minutes: boolean): number[] {
  const steps = minutes ? [5, 10, 15, 30, 60, 120, 180, 240, 360, 600, 900, 1200, 1800, 3000, 6000] : [1, 2, 5, 10, 20, 25, 50, 100, 200, 500, 1000, 2000, 5000, 10000, 20000];
  const step = steps.find((s) => max / s <= 4) ?? Math.ceil(max / 4);
  return Array.from({ length: Math.max(1, Math.ceil(max / step)) + 1 }, (_, i) => i * step);
}
const axis = { stroke: 'var(--line)', tick: { fill: 'var(--text-muted)', fontSize: 12 }, tickLine: false, axisLine: false } as const;

export function InsightsLab() {
  const today = useToday();
  const [span, setSpan] = useState<'30' | '90' | '365'>('90');
  const [measure, setMeasure] = useState('tasks');
  const from = addDays(today, 1 - Number(span));
  const q = useQuery({ queryKey: ['insights', from, today], queryFn: () => get<Insights>(`insights?from=${from}&to=${today}`), placeholderData: keepPreviousData });
  const yearFrom = addDays(weekStart(today), -52 * 7);
  const year = useQuery({ queryKey: ['insights', yearFrom, today], queryFn: () => get<Insights>(`insights?from=${yearFrom}&to=${today}`), placeholderData: keepPreviousData }).data;
  const d = q.data;
  if (!d) return <Empty mid title={q.isError ? tr('The phone has these numbers') : tr('Loading')} text={q.isError ? tr('Open Apogee to see them.') : undefined} />;
  const names = Object.entries(d.measures).map(([k, m]) => [k, msg(m)] as const), title = names.find(([k]) => k === measure)?.[1] ?? '';
  return (
    <div className="col" style={{ gap: 14 }}>
      <div className="row wrap">
        <Seg label={tr('Range')} value={span} onChange={setSpan} options={[['30', tr('30 days')], ['90', tr('90 days')], ['365', tr('One year')]]} />
        <select className="field auto" data-tour="insights.measure" aria-label={tr('Measure')} value={measure} onChange={(e) => setMeasure(e.target.value)}>{names.map(([k, l]) => <option key={k} value={k}>{l}</option>)}</select>
      </div>
      <Heatmap from={yearFrom} today={today} measure={measure} title={title} values={year?.series[measure] ?? {}} />
      <div className="grid cols2">
        <Trend title={title} measure={measure} values={d.series[measure] ?? {}} from={from} today={today} />
        <Areas data={d.timeByArea} />
        <Planned data={d.plannedVsActual} />
        <Explorer names={names} from={from} today={today} />
      </div>
    </div>
  );
}

function Tip({ active, payload, label, lines }: { active?: boolean; payload?: readonly { payload: Record<string, unknown> }[]; label?: string; lines: (p: Record<string, unknown>) => string[] }) {
  if (!active || !payload?.length) return null;
  const p = payload[0]!.payload;
  return <div className="tip"><b>{dayShort((p.day as string) ?? label)}</b>{lines(p).map((l) => <div key={l} className="num">{l}</div>)}</div>;
}

function Heatmap(p: { from: string; today: string; measure: string; title: string; values: Record<string, number> }) {
  const [over, setOver] = useState<string | null>(null);
  const days = range(p.from, diffDays(p.from, p.today) + 1), weeks = Math.ceil(days.length / 7);
  // Five steps from the user's own spread, so one extreme day does not wash out the rest.
  const cuts = useMemo(() => { const v = Object.values(p.values).filter((x) => x > 0).sort((a, b) => a - b); return [0.2, 0.4, 0.6, 0.8].map((q) => v[Math.floor(v.length * q)] ?? 0); }, [p.values]);
  const level = (v: number | undefined) => (v === undefined ? -1 : v <= 0 ? 0 : 1 + cuts.filter((c) => v > c).length);
  const months = Array.from({ length: weeks }, (_, w) => days[w * 7]!).map((d, i, l) => (i === 0 || d.slice(5, 7) !== l[i - 1]!.slice(5, 7) ? new Intl.DateTimeFormat(undefined, { month: 'short', timeZone: 'UTC' }).format(new Date(`${d}T00:00:00Z`)) : ''));
  const v = over ? p.values[over] : undefined;
  return (
    <Card title={tr('{measure}, one year', { measure: p.title })} action={<span className="muted small num" aria-live="off">{over ? `${dayShort(over)}: ${v === undefined ? tr('not measured') : show(p.measure, v)}` : ''}</span>} testId="heatmap">
      <div className="heat" role="img" aria-label={tr('{measure} for each day of the last year', { measure: p.title })} style={{ gridTemplateColumns: `28px repeat(${weeks}, minmax(0, 1fr))` }} onMouseLeave={() => setOver(null)}>
        <span />{months.map((m, i) => <span key={i} className="faint mon">{i < weeks - 1 && m}</span>)}
        {[1, 2, 3, 4, 5, 6, 7].map((wd) => [
          <span key={`n${wd}`} className="faint mon">{wd % 2 ? isoWeekday(wd) : ''}</span>,
          ...Array.from({ length: weeks }, (_, w) => { const d = days[w * 7 + wd - 1]; return <i key={`${wd}-${w}`} className={d ? `h${level(p.values[d])}` : 'hx'} onMouseEnter={() => d && setOver(d)} />; }),
        ])}
      </div>
      <div className="row faint small" style={{ marginTop: 10, gap: 5 }}><span className="grow" />{tr('Less')}{[0, 1, 2, 3, 4, 5].map((n) => <i key={n} className={`key h${n}`} />)}{tr('More')}</div>
    </Card>
  );
}

function Trend(p: { title: string; measure: string; values: Record<string, number>; from: string; today: string }) {
  const [table, setTable] = useState(false);
  const rows = useMemo(() => {
    const days = range(p.from, diffDays(p.from, p.today) + 1);
    return days.map((day, i) => {
      const w = days.slice(Math.max(0, i - 6), i + 1).map((d) => p.values[d]).filter((x): x is number => x !== undefined);
      return { day, v: p.values[day] ?? null, avg: w.length >= 3 ? w.reduce((a, b) => a + b, 0) / w.length : null };
    });
  }, [p.values, p.from, p.today]);
  const known = rows.filter((r) => r.v !== null), scale = ticks(Math.max(1, ...known.map((r) => r.v!)), MINUTES.has(p.measure));
  return (
    <Card title={tr('{measure}, trend', { measure: p.title })} action={<button type="button" className="btn quiet small" aria-pressed={table} onClick={() => setTable(!table)}>{table ? tr('Show chart') : tr('Show table')}</button>}>
      {known.length < 3 ? <Empty title={tr('Not enough days yet')} text={tr('Three measured days are needed for a line.')} /> : table ? (
        <div className="scroll" style={{ maxHeight: 220 }}><table className="data"><thead><tr><th>{tr('Day')}</th><th>{p.title}</th><th>{tr('Average of 7 days')}</th></tr></thead><tbody>{[...known].reverse().map((r) => <tr key={r.day}><td>{dayShort(r.day)}</td><td>{show(p.measure, r.v!)}</td><td>{r.avg === null ? '–' : show(p.measure, r.avg)}</td></tr>)}</tbody></table></div>
      ) : (
        <>
          <ResponsiveContainer width="100%" height={196}>
            <LineChart data={rows} margin={{ top: 6, right: 8, bottom: 0, left: 0 }}>
              <CartesianGrid vertical={false} stroke="var(--line)" />
              <XAxis dataKey="day" {...axis} tickFormatter={dayMini} minTickGap={44} />
              <YAxis {...axis} width={48} ticks={scale} domain={[0, scale.at(-1)!]} tickFormatter={(v: number) => (MINUTES.has(p.measure) ? duration(v) : String(Math.round(v * 10) / 10))} />
              <Tooltip cursor={{ stroke: 'var(--line-strong)' }} content={<Tip lines={(x) => [x.v === null ? tr('not measured') : show(p.measure, x.v as number), ...(x.avg === null ? [] : [tr('7-day average {v}', { v: show(p.measure, x.avg as number) })])]} />} />
              <Line dataKey="v" stroke="var(--chart2)" strokeOpacity={0.45} strokeWidth={1.5} dot={false} isAnimationActive={false} connectNulls={false} />
              <Line dataKey="avg" stroke="var(--chart1)" strokeWidth={2.5} dot={false} isAnimationActive={false} connectNulls />
            </LineChart>
          </ResponsiveContainer>
          <Legend a={tr('Average of 7 days')} b={tr('Each day')} />
        </>
      )}
    </Card>
  );
}
const Legend = ({ a, b }: { a: string; b: string }) => <div className="row muted small" style={{ gap: 16, marginTop: 6 }}><span className="row"><i className="key" style={{ background: 'var(--chart1)' }} />{a}</span><span className="row"><i className="key" style={{ background: 'var(--chart2)' }} />{b}</span></div>;

function Areas({ data }: { data: Record<string, number> }) {
  const areas = useTable('area'), rows = Object.entries(data).filter(([, v]) => v > 0).sort((a, b) => b[1] - a[1]), max = rows[0]?.[1] ?? 1;
  return (
    <Card title={tr('Time by area')}>
      {!rows.length && <Empty title={tr('No recorded time yet')} text={tr('Focus sessions, work, reading and workouts add up here.')} />}
      <div className="areas">
        {rows.slice(0, 9).map(([id, v]) => <div key={id} title={`${areas[id]?.name ?? tr('Without area')}: ${duration(v)}`}><span className="cut">{areas[id]?.name ?? tr('Without area')}</span><span className="track"><i style={{ width: `${(v / max) * 100}%` }} /></span><span className="num muted">{duration(v)}</span></div>)}
      </div>
    </Card>
  );
}

function Planned({ data }: { data: Insights['plannedVsActual'] }) {
  // Weeks read better than days once there are many.
  const weekly = data.length > 14;
  const rows = useMemo(() => {
    if (!weekly) return data;
    const by = new Map<string, { day: string; planned: number; actual: number; n: number }>();
    for (const r of data) { const k = weekStart(r.day), x = by.get(k) ?? { day: k, planned: 0, actual: 0, n: 0 }; x.planned += r.planned; x.actual += r.actual; x.n += r.n; by.set(k, x); }
    return [...by.values()];
  }, [data, weekly]);
  const sum = data.reduce((s, r) => ({ p: s.p + r.planned, a: s.a + r.actual, n: s.n + r.n }), { p: 0, a: 0, n: 0 }), k = sum.p ? sum.a / sum.p : 1, scale = ticks(Math.max(1, ...rows.flatMap((r) => [r.planned, r.actual])), true);
  return (
    <Card title={tr('Planned and real time')}>
      {sum.n < 3 ? <Empty title={tr('Not enough finished tasks')} text={tr('Tasks with an estimate and a focus session are compared here.')} /> : (
        <>
          <ResponsiveContainer width="100%" height={172}>
            <BarChart data={rows} barGap={2} barCategoryGap="24%" margin={{ top: 6, right: 8, bottom: 0, left: 0 }}>
              <CartesianGrid vertical={false} stroke="var(--line)" />
              <XAxis dataKey="day" {...axis} tickFormatter={dayMini} minTickGap={24} />
              <YAxis {...axis} width={48} ticks={scale} domain={[0, scale.at(-1)!]} tickFormatter={(v: number) => duration(v)} />
              <Tooltip cursor={{ fill: 'var(--line)', opacity: 0.4 }} content={<Tip lines={(x) => [`${tr('Planned')}: ${duration(x.planned as number)}`, `${tr('Real')}: ${duration(x.actual as number)}`, tr('{n, plural, one{# task} other{# tasks}}', { n: x.n })]} />} />
              <RBar dataKey="planned" fill="var(--chart1)" maxBarSize={22} radius={[4, 4, 0, 0]} isAnimationActive={false} /><RBar dataKey="actual" fill="var(--chart2)" maxBarSize={22} radius={[4, 4, 0, 0]} isAnimationActive={false} />
            </BarChart>
          </ResponsiveContainer>
          <Legend a={tr('Planned')} b={tr('Real')} />
          <p className="muted small" style={{ marginTop: 6 }}>{Math.abs(k - 1) < 0.1 ? tr('Your estimates fit well, over {n} tasks.', { n: sum.n }) : k > 1 ? tr('Things took {p}% longer than planned, over {n} tasks.', { p: Math.round((k - 1) * 100), n: sum.n }) : tr('Things took {p}% less time than planned, over {n} tasks.', { p: Math.round((1 - k) * 100), n: sum.n })}</p>
        </>
      )}
    </Card>
  );
}

function Explorer({ names, from, today }: { names: (readonly [string, string])[]; from: string; today: string }) {
  const [a, setA] = useState('sleep'), [b, setB] = useState('priorities');
  const q = useQuery({ queryKey: ['link', a, b, from, today], enabled: a !== b, queryFn: () => get<LinkReply>(`insights/link?a=${a}&b=${b}&from=${from}&to=${today}`), placeholderData: keepPreviousData });
  const label = (k: string) => names.find(([x]) => x === k)?.[1] ?? k;
  const menu = (v: string, set: (x: string) => void, l: string) => <select className="field auto" aria-label={l} value={v} onChange={(e) => set(e.target.value)}>{names.map(([k, n]) => <option key={k} value={k}>{n}</option>)}</select>;
  const d = a === b ? undefined : q.data, up = ticks(Math.max(1, ...(d?.points ?? []).map((p) => p.b)), MINUTES.has(b));
  return (
    <Card title={tr('Compare two things')} testId="explorer" tour="insights.compare">
      <div className="row wrap" style={{ marginBottom: 8 }}>{menu(a, setA, tr('First measure'))}<span className="muted">{tr('and')}</span>{menu(b, setB, tr('Second measure'))}</div>
      {a === b ? <Empty title={tr('Choose two different measures')} /> : !d ? null : !d.enough ? <Empty title={tr('{n} of {min} days', { n: d.days, min: d.minDays })} text={tr('Fewer than two weeks with both measures would only show chance.')} /> : (
        <>
          <ResponsiveContainer width="100%" height={176}>
            <ScatterChart margin={{ top: 6, right: 8, bottom: 0, left: 0 }}>
              <CartesianGrid stroke="var(--line)" />
              <XAxis type="number" dataKey="a" name={label(a)} {...axis} domain={['auto', 'auto']} tickFormatter={(v: number) => String(Math.round(v * 10) / 10)} />
              <YAxis type="number" dataKey="b" name={label(b)} {...axis} width={44} ticks={up} domain={[0, up.at(-1)!]} />
              <Tooltip cursor={false} content={<Tip lines={(x) => [`${label(a)}: ${show(a, x.a as number)}`, `${label(b)}: ${show(b, x.b as number)}`]} />} />
              <Scatter data={d.points} fill="var(--chart1)" fillOpacity={0.6} isAnimationActive={false} />
            </ScatterChart>
          </ResponsiveContainer>
          <div className="row between faint small"><span>{tr('Up: {b}', { b: label(b) })}</span><span>{tr('Right: {a}', { a: label(a) })}</span></div>
          <p className={cx('strong')} style={{ marginTop: 8 }} data-testid="link">{msg(d.text)}</p>
          <p className="faint small">{tr('A link does not say which one leads to the other, or whether a third thing drives both.')}</p>
        </>
      )}
    </Card>
  );
}
