import { useQuery } from '@tanstack/react-query';
import { ArrowRight, Coins, Crown, Flame, Minus, Play, Shield } from 'lucide-react';
import { get, type Pace } from '../api/client';
import { run, useApp, useList, useTable, useToday } from '../api/store';
import type { Habit, Quest } from '../api/types.gen';
import { StationArt } from '../art/Station';
import { msg, tr } from '../i18n';
import { dayLong, duration, hhmm, range, weekday, weekdayName, weekStart } from '../lib/day';
import { isFrog, isOpen } from '../lib/plan';
import { begin } from '../shell/Begin';
import { go, setUi } from '../shell/nav';
import { Bar, Card, CheckButton, cx, Empty } from '../ui';
import { useDays } from './Planner';
import { SeasonCard } from './Season';

export function Bridge() {
  return (
    <div className="bridge">
      <div className="col" style={{ gap: 14 }}><Today /><Habits /></div>
      <div className="col" style={{ gap: 14 }}><Week /><SeasonCard onOpen={() => go('goals')} /><Goals /><Rest /></div>
      <div className="col" style={{ gap: 14 }}><Station /><Quests /><Identity /></div>
    </div>
  );
}

const More = ({ to, label }: { to: Parameters<typeof go>[0]; label: string }) => <button type="button" className="btn quiet small" onClick={() => go(to)}>{label}<ArrowRight size={14} /></button>;

function Today() {
  const today = useToday(), usual = useApp((s) => s.phone!.settings.focusMin);
  const tasks = useList('task', (t) => (t.scheduledDay === today && t.status !== 'dropped') || (t.completedDay === today && t.status === 'done'), [today]);
  const rank = (t: (typeof tasks)[number]) => (t.status === 'done' ? 3 : isFrog(t, today) ? -1 : t.focusDay === today ? 0 : t.scheduledMin !== null ? 1 : 2);
  tasks.sort((a, b) => rank(a) - rank(b) || (a.scheduledMin ?? 1440) - (b.scheduledMin ?? 1440));
  return (
    <Card title={dayLong(today)} testId="today" tour="bridge.today" action={<More to="planner" label={tr('Plan')} />}>
      {tasks.length === 0 && <Empty title={tr('Nothing planned today')} text={tr('Press N to add something.')} />}
      {tasks.map((t) => (
        <div key={t.id} className={cx('li', t.status === 'done' && 'done')}>
          <CheckButton done={t.status === 'done'} label={t.title} onChange={() => void run(t.status === 'done' ? 'task.reopen' : 'task.complete', { id: t.id })} />
          <button type="button" className="linkish title grow cut" onClick={() => setUi({ task: t.id })}>{t.title}{t.cue && t.status !== 'done' && <><br /><span className="faint small">{t.cue}</span></>}</button>
          {t.status !== 'done' && (isFrog(t, today) ? <span className="chip hot"><Crown size={12} />{tr('Frog')}</span> : t.focusDay === today && <span className="chip hot">{tr('Priority')}</span>)}
          <span className="faint small num">{t.scheduledMin !== null ? hhmm(t.scheduledMin) : ''} {t.estimateMin ? duration(t.estimateMin) : ''}</span>
          {t.status !== 'done' && <button type="button" className="btn quiet icon small" title={tr('Start')} aria-label={tr('Start {title}', { title: t.title })} onClick={() => begin(t.id, Math.min(usual, Math.max(5, t.estimateMin ?? usual)))}><Play size={15} /></button>}
        </div>
      ))}
    </Card>
  );
}

export function habitDue(h: Habit, day: string): boolean {
  if (h.archivedAt !== null || h.startDay > day) return false;
  return h.schedule === 'days' ? h.days.includes(weekday(day)) : true;
}
function Habits() {
  const today = useToday();
  const habits = useList('habit', (h) => habitDue(h, today), [today]);
  const logs = useTable('habitLog');
  const by = Object.fromEntries(Object.values(logs).filter((l) => l.logicalDay === today).map((l) => [l.habitId, l]));
  if (!habits.length) return null;
  return (
    <Card title={tr('Habits today')} testId="habits">
      {habits.map((h) => {
        const l = by[h.id], kept = l?.level === 'normal' || l?.level === 'minimum', count = h.type === 'count' || h.type === 'duration';
        return (
          <div key={h.id} className={cx('li', kept && 'done')}>
            <CheckButton done={kept} label={h.title} onChange={() => void run(kept ? 'habit.clear' : 'habit.log', { id: h.id })} />
            <span className="grow cut title">{h.title}</span>
            {l?.level === 'minimum' && <span className="chip good">{tr('Minimum')}</span>}{l?.level === 'skipped' && <span className="chip">{tr('Skipped')}</span>}
            {count ? <span className="faint small num">{l?.level === 'skipped' ? 0 : l?.value ?? 0}/{h.target} {h.unit}</span>
              : !l && h.minLabel && <button type="button" className="btn quiet small" title={h.minLabel} onClick={() => void run('habit.log', { id: h.id, minimum: true })}><Minus size={13} />{tr('Minimum')}</button>}
          </div>
        );
      })}
    </Card>
  );
}

function Week() {
  const today = useToday(), from = weekStart(today), days = range(from, 7);
  const plans = useDays(from, days[6]!).data, tasks = Object.values(useTable('task'));
  return (
    <Card title={tr('This week')} tour="bridge.week" action={<More to="planner" label={tr('Open planner')} />}>
      <div className="weekmini">
        {days.map((d) => {
          const c = plans?.find((p) => p.day === d)?.capacity, done = tasks.filter((t) => t.completedDay === d && t.status === 'done').length, open = tasks.filter((t) => t.scheduledDay === d && isOpen(t)).length;
          const full = c && c.freeMin > 0 ? Math.min(1, c.plannedMin / c.freeMin) : c?.plannedMin ? 1 : 0, past = d < today;
          return (
            <div key={d} className={cx(d === today && 'now')} title={past ? tr('{n, plural, one{# task done} other{# tasks done}}', { n: done }) : c ? tr('{planned} planned, {free} free time', { planned: duration(c.plannedMin), free: duration(c.freeMin) }) : ''}>
              <span className="muted small">{weekdayName(d)}</span>
              <span className="tower"><i className={cx(!past && c && c.overMin > 0 && 'over', past && 'past')} style={{ height: `${(past ? Math.min(1, done / 8) : full) * 100}%` }} /></span>
              <span className="num small">{past ? tr('{n} done', { n: done }) : open}</span>
            </div>
          );
        })}
      </div>
    </Card>
  );
}

function Goals() {
  const goals = useList('goal', (g) => g.status === 'active');
  const pace = useQuery({ queryKey: ['goals'], queryFn: () => get<{ goals: { id: string; pace: Pace }[] }>('goals').then((r) => Object.fromEntries(r.goals.map((g) => [g.id, g.pace]))) }).data;
  const chip = { ahead: ['good', tr('Ahead')], onPace: ['good', tr('On pace')], behind: ['warn', tr('Behind')], noDeadline: ['', tr('No deadline')], reached: ['good', tr('Reached')] } as const;
  return (
    <Card title={tr('Goals')} action={goals.length > 0 && <More to="goals" label={tr('Goal Map')} />}>
      {!goals.length && <Empty title={tr('No goals yet')} text={tr('Create one on the phone, or import a plan.')} action={<More to="import" label={tr('Import a plan')} />} />}
      <div className="col" style={{ gap: 14 }}>
        {goals.slice(0, 5).map((g) => {
          const p = pace?.[g.id];
          return <div key={g.id}><div className="row" style={{ marginBottom: 6 }}><span className="strong grow cut">{g.title}</span>{p && <span className={`chip ${chip[p.status][0]}`}>{chip[p.status][1]}</span>}</div>{p && <><Bar value={p.progress} mark={p.status === 'noDeadline' ? undefined : p.expected} label={g.title} tone={p.status === 'behind' ? 'warning' : 'success'} /><p className="faint small" style={{ marginTop: 5 }}>{msg(p.explanation)}</p></>}</div>;
        })}
      </div>
    </Card>
  );
}

function Rest() {
  const s = useApp((x) => x.phone!), plan = Object.values(useTable('sleepPlan'))[0], groups = useList('screenGroup');
  return (
    <div className="grid" style={{ gridTemplateColumns: '1fr 1fr' }}>
      <Card title={tr('Sleep')}>
        {s.sleep ? <><div className="stat"><b className="num">{duration(s.sleep.averageMin)}</b><span>{tr('average of {n, plural, one{# night} other{# nights}}', { n: s.sleep.nights })}</span></div>
          <p className="faint small" style={{ marginTop: 8 }}>{s.sleep.shortfallMin >= 15 ? tr('{time} under your plan in total', { time: duration(s.sleep.shortfallMin) }) : tr('In line with your plan')}</p></>
          : <Empty title={tr('No nights yet')} text={plan ? tr('Wake-up at {time}', { time: hhmm(plan.wakeMin) }) : undefined} />}
      </Card>
      <Card title={tr('Won back')}>
        {groups.length ? <div className="stat"><b className="num">≈ {duration(s.reclaimedWeekMin)}</b><span>{tr('this week, against your first week')}</span></div> : <Empty title={tr('Not measured')} text={tr('Set up Screen time on the phone.')} />}
      </Card>
    </div>
  );
}

function Station() {
  const s = useApp((x) => x.phone!.station);
  return (
    <section className="card station" data-testid="station" data-tour="bridge.station">
      <StationArt s={s} className="scene" />
      <div className="inner">
        <h2>{tr(s.rank)} {'I'.repeat(s.division)}</h2><div className="row" style={{ marginTop: 8 }}><span className="chip hot num"><Flame size={13} />{s.streak.current}</span>{s.streak.shields > 0 && <span className="chip calm num" title={tr('Shields protect your streak')}><Shield size={13} />{s.streak.shields}</span>}<span className="chip num"><Coins size={13} />{s.coins}</span></div>
        <div className="row faint small num" style={{ margin: '8px 0 5px' }}><span className="grow">{tr('Level {level}', { level: s.level })}</span><span>{s.xp - s.levelFrom} / {s.levelTo - s.levelFrom} {tr('XP')}</span></div>
        <Bar value={(s.xp - s.levelFrom) / Math.max(1, s.levelTo - s.levelFrom)} label={tr('Level {level}', { level: s.level })} tone="primary" />
        <p className="faint small num" style={{ marginTop: 8 }}>{tr('{n} km high, next stop at {next} km', { n: s.altitude, next: s.nextMilestone })}</p>
      </div>
    </section>
  );
}

/** Every kept habit, finished task and focus session is a vote for who somebody wants to be. */
function Identity() {
  const l = useApp((x) => x.phone!.identities), most = Math.max(1, ...l.map((v) => v.week));
  if (!l.length) return null;
  return (
    <Card title={tr('Who you are becoming')} testId="identity">
      <div className="col" style={{ gap: 12 }}>{l.map((v) => <div key={v.name}><div className="row" style={{ marginBottom: 5 }}><span className="strong grow cut">{v.name}</span><span className="faint small num">{tr('{n, plural, one{# vote} other{# votes}} this week, {total} in all', { n: v.week, total: v.total })}</span></div><Bar value={v.week / most} label={v.name} tone="primary" /></div>)}</div>
    </Card>
  );
}

function Quests() {
  const q = useApp((x) => x.phone!.station.quests);
  if (!q.length) return null;
  const kind = (k: Quest['kind']) => ({ daily: tr('Today'), weekly: tr('This week'), boss: tr('Boss'), comeback: tr('Comeback') })[k];
  return (
    <Card title={tr('Quests')}>
      <div className="col" style={{ gap: 12 }}>
        {q.map((x) => <div key={x.id}><div className="row small" style={{ marginBottom: 5 }}><span className={cx('grow', x.status === 'done' ? 'faint' : 'strong')}>{tr(x.title, x.args ?? {})}</span><span className={x.status === 'done' ? 'chip good' : 'chip'}>{x.status === 'done' ? tr('Done') : kind(x.kind)}</span></div><Bar value={x.target ? x.progress / x.target : 0} label={tr(x.title, x.args ?? {})} tone={x.kind === 'boss' ? 'area6' : 'success'} /></div>)}
      </div>
    </Card>
  );
}
