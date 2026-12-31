import { Check, ChevronDown, LifeBuoy, Minus, Play } from 'lucide-react';
import { useState } from 'react';
import { activeFocus, focusAct, run, useApp, useList, useTable, useToday } from '../api/store';
import type { Habit, Task } from '../api/types.gen';
import { tr } from '../i18n';
import { addDays, dayLong, dayMini, duration, hhmm, weekday } from '../lib/day';
import { isOpen } from '../lib/plan';
import { go, setUi } from '../shell/nav';
import { useTools } from '../shell/places';
import { Card, CheckButton, cx } from '../ui';
import { useDays } from './Planner';
import { useNow } from './Wall';

export function habitDue(h: Habit, day: string): boolean {
  if (h.archivedAt !== null || h.startDay > day) return false;
  return h.schedule === 'days' ? h.days.includes(weekday(day)) : true;
}

/** The one planned for now, then those without a time, then those planned for later. The same order as on the phone. */
export function orderChosen(list: Task[], day: string, minute: number): Task[] {
  const group = (t: Task) => (t.scheduledMin === null || t.scheduledDay !== day ? 1 : t.scheduledMin > minute + 10 ? 2 : minute < t.scheduledMin + (t.estimateMin ?? 30) ? 0 : 1);
  return list.filter(isOpen).map((t, i) => ({ t, i, g: group(t) })).sort((a, b) => a.g - b.g || (a.g === 2 ? a.t.scheduledMin! - b.t.scheduledMin! : 0) || a.i - b.i).map((x) => x.t);
}
const openOne = (l: Task[], id: unknown) => l.find((t) => t.id === id && isOpen(t));
export async function startSession(t: Task, min: number) {
  if (await focusAct('start', { taskId: t.id, plannedMin: min, breakMin: min >= 50 ? 10 : 5 })) go('timer');
}

/** One question, as on the phone: what should I do now? */
export function Today() {
  const today = useToday(), phone = useApp((s) => s.phone!), tools = useTools();
  const minute = (Math.floor(useNow() / 60000 + phone.utcOffsetMin) % 1440 + 1440) % 1440;
  const window = useDays(today, today).data?.[0]?.window, late = minute < phone.dayStartMin ? minute + 1440 : minute;
  const session = useApp((s) => activeFocus(s.tables, s.wall)), tasks = useTable('task');
  const chosen = useList('task', (t) => t.focusDay === today && t.status !== 'dropped', [today]);
  const checks = useList('checkIn', (c) => c.logicalDay === today, [today]), closed = checks.some((c) => c.kind === 'evening'), launched = checks.some((c) => c.kind === 'morning');
  const [working, setWorking] = useState(false), [choosing, setChoosing] = useState(false), [closing, setClosing] = useState(false);
  // "I'm overwhelmed" on the phone: one thing here too, until it is done or the rest is wanted back.
  const only = phone.settings.calm.day === today ? openOne(chosen, phone.settings.calm.taskId) : undefined;
  const order = only ? [only] : orderChosen(chosen, today, minute), now = order[0], others = only ? [] : [...order.slice(1), ...chosen.filter((t) => t.status === 'done')];
  const suggested = useList('checkIn', (c) => c.logicalDay === addDays(today, -1) && c.kind === 'evening', [today])[0]?.nextTaskId;
  const decided = launched || chosen.some((t) => t.id !== suggested);
  const evening = !working && !closed && !!window && late >= window.end - 60;

  if (choosing) return <Choose chosen={order} done={() => setChoosing(false)} />;
  if (closing) return <CloseDay done={() => setClosing(false)} />;
  const card = (label: string, title: string, text: string, actions: React.ReactNode) => <section className="nowcard" data-testid="now" data-tour="today.card"><span className="eyebrow">{label}</span><h2>{title}</h2><p className="muted">{text}</p><div className="row wrap">{actions}</div></section>;
  const keep = <button type="button" className="btn quiet" onClick={() => setWorking(true)}>{tr('Keep working')}</button>;
  return (
    <div className="slim">
      <p className="muted">{dayLong(today)}</p>
      {session ? card(tr('In session'), tasks[session.taskId ?? '']?.title ?? (session.intention || tr('One thing at a time')), session.status === 'paused' ? tr('Paused') : '', <button type="button" className="btn primary large" onClick={() => go('timer')}>{tr('Back to the session')}</button>)
        : closed && !working ? card(tr('Day closed'), tr('That was enough for today'), tr('See you tomorrow.'), keep)
          : evening ? card(tr('Evening'), tr('Close the day'), tr('Decide about what is left and choose where tomorrow starts. Less than a minute.'), <><button type="button" className="btn primary large" onClick={() => setClosing(true)}>{tr('Close the day')}</button>{keep}</>)
            : !chosen.length || !decided ? card(tr('Your day'), tr('Choose your 3'), tr('Pick up to 3 things that matter today. The rest can wait.'), <button type="button" className="btn primary large" data-tour="today.choose" onClick={() => setChoosing(true)}>{tr('Choose')}</button>)
              : !now ? card(tr('Well done'), tr('Everything you chose is finished'), tr('The rest of the day is yours.'), <><button type="button" className="btn primary large" onClick={() => setClosing(true)}>{tr('Close the day')}</button><button type="button" className="btn quiet" onClick={() => setChoosing(true)}>{tr('Pick one more')}</button></>)
                : card(tr('Do this now'), now.title, [now.estimateMin && tr('about {time}', { time: duration(now.estimateMin) }), now.scheduledDay === today && now.scheduledMin !== null && tr('planned for {time}', { time: hhmm(now.scheduledMin) })].filter(Boolean).join('  ·  '),
                  <>
                    <button type="button" className="btn primary large" data-tour="today.start" onClick={() => void startSession(now, now.estimateMin ?? phone.settings.focusMin)}><Play size={17} />{tr('Start')}</button>
                    <button type="button" className="btn quiet" onClick={() => void startSession(now, 5)}>{tr('Just 5 minutes')}</button>
                    <button type="button" className="btn quiet" onClick={() => setUi({ stuck: now.id })}><LifeBuoy size={16} />{tr('I\'m stuck')}</button>
                    <span className="grow" /><button type="button" className="btn quiet" onClick={() => void run('task.complete', { id: now.id })}><Check size={16} />{tr('Done')}</button>
                  </>)}
      {others.length > 0 && !evening && !closed && <Card title={tr('Also chosen for today')} testId="today" action={<button type="button" className="btn quiet small" onClick={() => setChoosing(true)}>{tr('Change')}</button>}>{others.map((t) => <Line key={t.id} t={t} />)}</Card>}
      {only ? <div className="row"><span className="muted grow">{tr('Everything else is put away.')}</span><button type="button" className="btn quiet" onClick={() => void run('calm.end')}>{tr('Bring it back')}</button></div> : <><Rest skip={chosen} />{tools.includes('habits') && <Habits />}</>}
    </div>
  );
}

function Line({ t }: { t: Task }) {
  const done = t.status === 'done';
  return (
    <div className={cx('li', done && 'done')}>
      <CheckButton done={done} label={t.title} onChange={() => void run(done ? 'task.reopen' : 'task.complete', { id: t.id })} />
      <button type="button" className="linkish title grow cut" onClick={() => setUi({ task: t.id })}>{t.title}</button>
      <span className="faint small num">{[t.scheduledMin !== null ? hhmm(t.scheduledMin) : '', t.estimateMin ? duration(t.estimateMin) : ''].filter(Boolean).join(' ')}</span>
    </div>
  );
}

/** Closed until asked for: what is planned for today but was not chosen. */
function Rest({ skip }: { skip: Task[] }) {
  const today = useToday(), ids = new Set(skip.map((t) => t.id)), [open, setOpen] = useState(false);
  const list = useList('task', (t) => t.scheduledDay === today && isOpen(t), [today]).filter((t) => !ids.has(t.id));
  list.sort((a, b) => (a.scheduledMin ?? 1440) - (b.scheduledMin ?? 1440));
  if (!list.length) return null;
  return (
    <section data-testid="rest">
      <button type="button" className="btn quiet" aria-expanded={open} onClick={() => setOpen(!open)}><ChevronDown size={16} className={cx('chev', open && 'up')} />{tr('{n, plural, one{# more planned for today} other{# more planned for today}}', { n: list.length })}</button>
      {open && <Card>{list.map((t) => <Line key={t.id} t={t} />)}</Card>}
    </section>
  );
}

function Habits() {
  const today = useToday(), habits = useList('habit', (h) => habitDue(h, today), [today]), logs = useTable('habitLog'), [open, setOpen] = useState(false);
  const by = Object.fromEntries(Object.values(logs).filter((l) => l.logicalDay === today).map((l) => [l.habitId, l])), left = habits.filter((h) => !by[h.id]).length;
  if (!habits.length) return null;
  return (
    <section data-testid="habits">
      <button type="button" className="btn quiet" aria-expanded={open} onClick={() => setOpen(!open)}><ChevronDown size={16} className={cx('chev', open && 'up')} />{left ? tr('{n, plural, one{# habit left} other{# habits left}}', { n: left }) : tr('All habits done')}</button>
      {open && <Card>{habits.map((h) => {
        const l = by[h.id], kept = l?.level === 'normal' || l?.level === 'minimum', count = h.type === 'count' || h.type === 'duration';
        return (
          <div key={h.id} className={cx('li', kept && 'done')}>
            <CheckButton done={kept} label={h.title} onChange={() => void run(kept ? 'habit.clear' : 'habit.log', { id: h.id })} />
            <span className="grow cut title">{h.title}</span>
            {l?.level === 'minimum' && <span className="chip good">{tr('Small version')}</span>}{l?.level === 'skipped' && <span className="chip">{tr('Skipped')}</span>}
            {count ? <span className="faint small num">{l?.level === 'skipped' ? 0 : l?.value ?? 0}/{h.target} {h.unit}</span>
              : !l && h.minLabel && <button type="button" className="btn quiet small" title={h.minLabel} onClick={() => void run('habit.log', { id: h.id, minimum: true })}><Minus size={13} />{tr('Small version')}</button>}
          </div>
        );
      })}</Card>}
    </section>
  );
}

/** Up to three clicks, and one sentence when the day is too small for them. */
function Choose({ chosen, done }: { chosen: Task[]; done: () => void }) {
  const today = useToday(), focusMin = useApp((s) => s.phone!.settings.focusMin), free = useDays(today, today).data?.[0]?.capacity.freeMin;
  const [ids, setIds] = useState(() => chosen.map((t) => t.id)), [all, setAll] = useState(false), [later, setLater] = useState<string[]>([]);
  const soon = addDays(today, 2), rank = (t: Task) => (t.focusDay && t.focusDay <= today ? 0 : t.scheduledDay && t.scheduledDay <= today ? 1 : t.dueDay && t.dueDay <= soon ? 2 : 3);
  const list = useList('task', (t) => t.status === 'todo' || t.status === 'inbox').filter((t) => !later.includes(t.id)).sort((a, b) => rank(a) - rank(b) || b.priority - a.priority);
  const shown = all ? list : list.filter((t, i) => i < 7 || ids.includes(t.id)), length = (t: Task) => t.estimateMin ?? focusMin;
  const picked = list.filter((t) => ids.includes(t.id)), need = picked.reduce((n, t) => n + length(t), 0), big = [...picked].sort((a, b) => length(b) - length(a))[0];
  const flip = (id: string) => setIds(ids.includes(id) ? ids.filter((x) => x !== id) : ids.length < 3 ? [...ids, id] : ids);
  const save = async () => { await run('checkin.morning', { priorities: ids }); if (later.length) await run('task.schedule', { ids: later, day: addDays(today, 1), min: null }); done(); };
  return (
    <div className="slim" data-testid="choose">
      <div><h2 className="bigline">{tr('Choose your 3')}</h2><p className="muted">{tr('What would make today a good day? Pick up to 3.')}</p></div>
      <Card>
        {!list.length && <p className="muted">{tr('Nothing written down yet. Press N to add the first thing.')}</p>}
        {shown.map((t) => { const n = ids.indexOf(t.id) + 1; return <button type="button" key={t.id} className="li pickrow" role="checkbox" aria-checked={n > 0} disabled={!n && ids.length === 3} onClick={() => flip(t.id)}><span className="pickbox num">{n || ''}</span><span className="grow cut strong">{t.title}</span><span className="faint small num">{[t.dueDay && tr('Due {day}', { day: dayMini(t.dueDay) }), t.estimateMin && duration(t.estimateMin)].filter(Boolean).join('  ·  ')}</span></button>; })}
        {shown.length < list.length && <button type="button" className="btn quiet" onClick={() => setAll(true)}>{tr('Show all {n}', { n: list.length })}</button>}
      </Card>
      {free !== undefined && picked.length > 1 && need > free && big && <div className="hint"><span className="grow">{tr('These need about {need}, and about {free} is free today.', { need: duration(need), free: duration(free) })}</span><button type="button" className="btn small" onClick={() => { setIds(ids.filter((x) => x !== big.id)); setLater([...later, big.id]); }}>{tr('Move "{title}" to tomorrow', { title: big.title })}</button></div>}
      <div className="row"><button type="button" className="btn primary large" onClick={() => void save()}>{ids.length ? tr('{n, plural, one{This is my day} other{These # are my day}}', { n: ids.length }) : tr('Nothing today')}</button><button type="button" className="btn quiet" onClick={done}>{tr('Cancel')}</button></div>
    </div>
  );
}

/** What was finished, one click for each thing that was not, and where tomorrow starts. */
function CloseDay({ done }: { done: () => void }) {
  const today = useToday(), tomorrow = addDays(today, 1), [first, setFirst] = useState<string | null>(null);
  const finished = useList('task', (t) => t.status === 'done' && t.completedDay === today, [today]);
  const left = useList('task', (t) => isOpen(t) && (t.scheduledDay === today || t.focusDay === today), [today]);
  const next = useList('task', (t) => isOpen(t) && t.status !== 'someday' && (t.scheduledDay === tomorrow || t.focusDay === tomorrow), [tomorrow]);
  const options = next.length ? next.slice(0, 6) : [];
  return (
    <div className="slim" data-testid="close">
      <div><h2 className="bigline">{finished.length ? tr('{n, plural, one{You finished # thing} other{You finished # things}}', { n: finished.length }) : tr('Close the day')}</h2><p className="muted">{finished.map((t) => t.title).join(', ')}</p></div>
      {left.length > 0 && (
        <Card title={tr('What about these?')}>
          {left.map((t) => (
            <div key={t.id} className="li"><span className="grow cut strong">{t.title}</span>
              <button type="button" className="btn small" onClick={() => void run('task.schedule', { id: t.id, day: tomorrow, min: null }, { toast: false })}>{tr('Tomorrow')}</button>
              <button type="button" className="btn small" onClick={() => void run('task.status', { ids: [t.id], status: 'someday' }, { toast: false })}>{tr('Later')}</button>
              <button type="button" className="btn small" onClick={() => void run('task.stuck', { id: t.id, choice: 'delete' })}>{tr('Remove')}</button>
            </div>
          ))}
        </Card>
      )}
      {!left.length && options.length > 0 && <Card title={tr('Where does tomorrow start?')}>{options.map((t) => <button type="button" key={t.id} className="li pickrow" role="radio" aria-checked={first === t.id} onClick={() => setFirst(t.id)}><span className="pickbox round">{first === t.id && <Check size={13} strokeWidth={3} />}</span><span className="grow cut strong">{t.title}</span></button>)}</Card>}
      <div className="row"><button type="button" className="btn primary large" disabled={left.length > 0} onClick={() => void run('checkin.evening', first ? { nextTaskId: first } : {}).then((r) => { if (r) done(); })}>{tr('Close the day')}</button><button type="button" className="btn quiet" onClick={done}>{tr('Not yet')}</button></div>
    </div>
  );
}
