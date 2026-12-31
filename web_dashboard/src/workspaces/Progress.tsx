import { ChartSpline, ChevronRight, Flame, NotebookPen, Shield } from 'lucide-react';
import { useApp, useList, useToday } from '../api/store';
import { StationArt } from '../art/Station';
import { tr } from '../i18n';
import { addDays, range, weekdayName, weekStart } from '../lib/day';
import { go } from '../shell/nav';
import { useFullGame } from '../shell/places';
import { Bar, Card, cx } from '../ui';

/** What was achieved. Never time spent in the app. */
export function Progress() {
  const today = useToday(), week = weekStart(today), full = useFullGame(), station = useApp((s) => s.phone!.station);
  const done = useList('task', (t) => t.status === 'done' && t.focusDay !== null && (t.completedDay ?? '') >= addDays(week, -7), [week]);
  const now = done.filter((t) => t.completedDay! >= week), before = done.length - now.length, days = range(week, 7);
  const reset = useList('review', (r) => r.completedAt !== null && r.weekStart >= addDays(week, -7), [week]).length > 0;
  const quest = station.quests.find((q) => q.status !== 'done' && q.kind === 'daily') ?? station.quests.find((q) => q.status !== 'done');
  return (
    <div className="slim wide">
      <section className="card achieved" data-testid="achieved" data-tour="progress.week">
        <b className="num">{now.length}</b>
        <div className="grow"><h2>{tr('{n, plural, one{important thing finished this week} other{important things finished this week}}', { n: now.length })}</h2><p className="muted">{before && now.length > before ? tr('{n} more than last week', { n: now.length - before }) : tr('The tasks you chose for a day and finished')}</p></div>
        <div className="dots">{days.map((d) => { const n = now.filter((t) => t.completedDay === d).length; return <span key={d} className={cx(n > 0 && 'full', d === today && 'now')}><i className="num">{n || ''}</i>{weekdayName(d)}</span>; })}</div>
      </section>
      <div className="grid" style={{ gridTemplateColumns: '1fr 1fr' }}>
        <Card><div className="row"><Flame size={22} className="hot" /><div className="grow"><h2>{tr('{n, plural, =0{Your next streak starts with one good day} one{# day in a row} other{# days in a row}}', { n: station.streak.current })}</h2><p className="muted small">{tr('Longest: {n}', { n: station.streak.longest })}</p></div>{station.streak.shields > 0 && <span className="chip calm num" title={tr('Shields protect your streak')}><Shield size={13} />{station.streak.shields}</span>}</div></Card>
        <button type="button" className="card row cardlink" onClick={() => go('reset')} data-tour="progress.reset"><NotebookPen size={22} className="hot" /><div className="grow"><h2>{tr('Weekly Reset')}</h2><p className="muted small">{reset ? tr('Done for this week. You looked back and set up the next one.') : tr('Look back, clear out and plan the next week. Ten minutes.')}</p></div><ChevronRight size={18} className="faint" /></button>
      </div>
      {full && (
        <section className="card station side-by-side" data-testid="station">
          <StationArt s={station} className="scene" />
          <div className="inner">
            <h2>{tr('Your station')}</h2>
            <p className="muted">{tr('It grows and rises with what you finish.')}</p>
            <div><div className="row small num" style={{ marginBottom: 6 }}><span className="grow strong">{tr('Level {level}', { level: station.level })}</span><span className="faint">{tr('{n} XP to the next level', { n: station.levelTo - station.xp })}</span></div><Bar value={(station.xp - station.levelFrom) / Math.max(1, station.levelTo - station.levelFrom)} label={tr('Level {level}', { level: station.level })} tone="primary" /></div>
            {quest && <div><h3 className="muted">{tr('Your quest')}</h3><p className="strong">{tr(quest.title, quest.args ?? {})}</p></div>}
            <button type="button" className="btn" onClick={() => go('station')}>{tr('Change your station')}</button>
          </div>
        </section>
      )}
      <button type="button" className="btn quiet" style={{ justifySelf: 'center' }} onClick={() => go('insights')}><ChartSpline size={16} />{tr('See more insights')}</button>
    </div>
  );
}
