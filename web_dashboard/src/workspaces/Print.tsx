import { ChevronLeft, ChevronRight, Printer } from 'lucide-react';
import { useState } from 'react';
import { useList, useTable, useToday } from '../api/store';
import { tr } from '../i18n';
import { addDays, dayMini, dayShort, duration, hhmm, range, weekStart } from '../lib/day';
import { cx } from '../ui';
import { habitDue } from './Bridge';
import { useDays } from './Planner';

/** One landscape page: the plan of a week, with boxes to tick by hand. */
export function PrintWeek() {
  const today = useToday(), [from, setFrom] = useState(() => weekStart(addDays(today, 2))), days = range(from, 7), plans = useDays(from, days[6]!).data;
  const [show, setShow] = useState({ routines: true, habits: true, notes: true });
  const tasks = useList('task', (t) => !!t.scheduledDay && t.scheduledDay >= from && t.scheduledDay <= days[6]! && t.status !== 'dropped', [from]), blocks = Object.values(useTable('timeBlock')), habits = useList('habit', (h) => h.archivedAt === null);
  const review = Object.values(useTable('review')).find((r) => r.weekStart === addDays(from, -7));
  const opt = (k: keyof typeof show, l: string) => <label className="row"><input type="checkbox" checked={show[k]} onChange={(e) => setShow({ ...show, [k]: e.target.checked })} />{l}</label>;
  return (
    <div className="col" style={{ gap: 14 }}>
      <div className="row wrap noprint">
        <button type="button" className="btn quiet icon" aria-label={tr('Week before')} onClick={() => setFrom(addDays(from, -7))}><ChevronLeft size={17} /></button><span className="strong num">{dayMini(from)} – {dayMini(days[6]!)}</span><button type="button" className="btn quiet icon" aria-label={tr('Week after')} onClick={() => setFrom(addDays(from, 7))}><ChevronRight size={17} /></button>
        <span className="grow" />{opt('routines', tr('Routines'))}{opt('habits', tr('Habits'))}{opt('notes', tr('Space for notes'))}
        <button type="button" className="btn primary" onClick={() => window.print()}><Printer size={16} />{tr('Print')}</button>
      </div>
      <article className="paper" data-testid="paper">
        <header><h1>{tr('Week of {day}', { day: dayMini(from) })}</h1>{review?.nextFocus && <p>{tr('This week is about: {what}', { what: review.nextFocus })}</p>}</header>
        <div className="pdays">
          {days.map((d) => {
            const timed = [
              ...tasks.filter((t) => t.scheduledDay === d && t.scheduledMin !== null).map((t) => ({ k: t.id, at: t.scheduledMin!, end: t.scheduledMin! + (t.estimateMin ?? 30), title: t.title, box: true, done: t.status === 'done' })),
              ...blocks.filter((b) => b.day === d && !b.taskId).map((b) => ({ k: b.id, at: b.startMin, end: b.endMin, title: b.title || tr('Block'), box: false, done: false })),
              ...(show.routines ? (plans?.find((p) => p.day === d)?.slots ?? []).filter((s) => s.kind === 'routine').map((s) => ({ k: `r${s.id}`, at: s.start, end: s.end, title: s.title, box: false, done: false })) : []),
            ].sort((a, b) => a.at - b.at);
            return (
              <section key={d}>
                <h2>{dayShort(d)}</h2>
                {timed.map((i) => <div key={i.k} className={cx('pi', i.done && 'done')}><span className="num ptime">{hhmm(i.at)}</span>{i.box ? <i className={cx('box', i.done && 'x')} /> : <i className="nobox" />}<span>{i.title} <small className="num">{duration(i.end - i.at)}</small></span></div>)}
                {tasks.filter((t) => t.scheduledDay === d && t.scheduledMin === null).map((t) => <div key={t.id} className={cx('pi', t.status === 'done' && 'done')}><span className="ptime" /><i className={cx('box', t.status === 'done' && 'x')} /><span>{t.title}</span></div>)}
              </section>
            );
          })}
        </div>
        {show.habits && habits.length > 0 && <table><thead><tr><th>{tr('Habits')}</th>{days.map((d) => <th key={d}>{dayShort(d).split(/[ ,]/)[0]}</th>)}</tr></thead><tbody>{habits.map((h) => <tr key={h.id}><td>{h.title}</td>{days.map((d) => <td key={d}>{habitDue(h, d) ? <i className="box" /> : ''}</td>)}</tr>)}</tbody></table>}
        {show.notes && <div className="lines"><span>{tr('Notes')}</span><i /><i /><i /></div>}
      </article>
    </div>
  );
}
