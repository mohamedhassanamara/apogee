import { BellOff, BellRing, Check, Maximize, Minimize, Pause, Play, Plus, Unplug, X } from 'lucide-react';
import { useEffect, useRef, useState } from 'react';
import { activeFocus, continueAlone, focusAct, phoneNow, setMute, setRest, useApp, useList, useOnline, useTable } from '../api/store';
import type { FocusSession } from '../api/types.gen';
import { dayAt, elapsedMs, isOpen, type Break } from '../api/wall';
import { tr } from '../i18n';
import { duration } from '../lib/day';
import { onTick } from '../lib/ticker';
import { isFrog } from '../lib/plan';
import { mayBegin } from '../shell/Begin';
import { cx } from '../ui';

/** The phone's clock, because both screens have to show the same second. */
export function useNow(): number {
  const skew = useApp((s) => s.clockSkew), [now, setNow] = useState(() => Date.now());
  useEffect(() => onTick(() => setNow(Date.now())), []);
  return now + skew;
}
export const clock = (sec: number) => { const s = Math.max(0, sec), h = Math.floor(s / 3600), two = (n: number) => String(n).padStart(2, '0'); return h ? `${h}:${two(Math.floor(s / 60) % 60)}:${two(s % 60)}` : `${two(Math.floor(s / 60))}:${two(s % 60)}`; };

export function FocusWall() {
  const s = useApp((x) => activeFocus(x.tables, x.wall)), rest = useApp((x) => x.rest), mute = useApp((x) => x.mute), undecided = useApp((x) => x.wall.find((r) => r.held && x.deciding !== r.session.id)?.session.id), box = useRef<HTMLDivElement>(null), [full, setFull] = useState(false);
  useEffect(() => { const f = () => setFull(document.fullscreenElement !== null); document.addEventListener('fullscreenchange', f); return () => document.removeEventListener('fullscreenchange', f); }, []);
  const toggle = () => void (document.fullscreenElement ? document.exitFullscreen() : box.current?.requestFullscreen?.())?.catch(() => {});
  return (
    <div className="wall" ref={box} data-testid="wall">
      <div className="corner row">
        <button type="button" className="btn quiet icon" onClick={() => setMute(!mute)} aria-pressed={!mute} aria-label={tr('Sound at the end')} title={mute ? tr('Sound at the end: off') : tr('Sound at the end: on')}>{mute ? <BellOff size={19} /> : <BellRing size={19} />}</button>
        <button type="button" className="btn quiet icon" onClick={toggle} aria-label={full ? tr('Leave full screen') : tr('Full screen')} title={full ? tr('Leave full screen') : tr('Full screen')}>{full ? <Minimize size={19} /> : <Maximize size={19} />}</button>
      </div>
      {s ? <Running s={s} /> : rest ? <Resting rest={rest} /> : <Start />}
      {undecided && <button type="button" className="btn" onClick={() => useApp.setState({ deciding: undecided })}>{tr('A session waits for your decision')}</button>}
      <Alone running={!!s} />
    </div>
  );
}

function Dial(p: { part: number; look?: string; time: string; under: string; label: string }) {
  const R = 150, C = 2 * Math.PI * R;
  return (
    <div className={cx('dial', p.look)}>
      <svg viewBox="0 0 340 340" aria-hidden><circle cx="170" cy="170" r={R} className="t" /><circle cx="170" cy="170" r={R} className="p" strokeDasharray={C} strokeDashoffset={C * (1 - p.part)} transform="rotate(-90 170 170)" /></svg>
      <div className="face"><span className="time" role="timer" aria-label={p.label}>{p.time}</span><span className="muted">{p.under}</span></div>
    </div>
  );
}

/** Can the phone rest? Says what happens to the session while it does. */
function Alone({ running }: { running: boolean }) {
  const online = useOnline(), trusted = useApp((s) => s.browser?.trusted), waiting = useApp((s) => s.wall.filter((r) => !isOpen(r.session)).length), [busy, setBusy] = useState(false);
  if (online) {
    return (
      <div className="alone">
        <button type="button" className="btn quiet" disabled={busy} onClick={() => { setBusy(true); void continueAlone().finally(() => setBusy(false)); }}><Unplug size={17} />{tr('Continue without phone')}</button>
        <p className="muted small">{trusted ? tr('Ends Mission Control, so you can lock the phone. The timer stays here and syncs later.') : tr('Ends Mission Control, so you can lock the phone. The timer stays in this tab, and the phone asks for a new code later.')}</p>
      </div>
    );
  }
  return (
    <div className="alone" data-testid="alone">
      <p className="strong">{waiting ? tr('{n, plural, one{# session saved here, syncs later} other{# sessions saved here, sync later}}', { n: waiting }) : running ? tr('Saved here, syncs later') : tr('The timer works without the phone')}</p>
      <p className="muted small">{tr('Keep this tab open and do not reload it: the page itself comes from the phone.')}</p>
    </div>
  );
}

function Resting({ rest }: { rest: Break }) {
  const now = useNow(), total = rest.min * 60, left = total - Math.floor((now - rest.from) / 1000), over = left <= 0;
  useEffect(() => { document.title = `${over ? tr('Break is over') : clock(left)} · ${tr('Focus Wall')}`; });
  return (
    <>
      <Dial part={Math.min(1, 1 - left / total)} look={cx('rest', over && 'over')} time={over ? tr('Ready') : clock(left)} under={over ? tr('Break is over') : tr('of {time}', { time: duration(rest.min) })} label={over ? tr('Break is over') : tr('{n} minutes left', { n: Math.ceil(left / 60) })} />
      <div className="goalline"><h1>{over ? tr('Ready for the next one?') : tr('Time for a break')}</h1>{!over && <p className="muted">{tr('Stand up, drink something, look into the distance.')}</p>}</div>
      <button type="button" className={over ? 'btn primary' : 'btn'} onClick={() => setRest(null)}>{over ? tr('Next session') : tr('Skip the break')}</button>
    </>
  );
}

function Running({ s }: { s: FocusSession }) {
  const now = useNow(), task = useTable('task')[s.taskId ?? ''], book = useTable('book')[s.bookId ?? ''], project = useTable('project')[s.projectId ?? ''], [ending, setEnding] = useState(false);
  const done = elapsedMs(s, now) / 1000, total = s.plannedMin * 60, left = total - Math.floor(done), over = !s.countUp && left <= 0, paused = s.status === 'paused';
  const part = s.countUp ? (done % 3600) / 3600 : Math.min(1, done / total);
  const what = task?.title ?? book?.title ?? project?.title;
  const finish = (outcome: string, completeTask = false) => void focusAct('finish', { outcome, completeTask });
  useEffect(() => { document.title = `${over ? tr('Done') : clock(s.countUp ? Math.floor(done) : left)} · ${tr('Focus Wall')}`; });
  return (
    <>
      <Dial part={part} look={cx(paused && 'paused', over && 'over')} time={over ? tr('Done') : clock(s.countUp ? Math.floor(done) : left)} under={paused ? tr('Paused') : over ? tr('{time} of focus', { time: duration(s.plannedMin) }) : s.countUp ? tr('Counting up') : tr('of {time}', { time: duration(s.plannedMin) })} label={over ? tr('Time is up') : s.countUp ? tr('{n} minutes so far', { n: Math.floor(done / 60) }) : tr('{n} minutes left', { n: Math.ceil(left / 60) })} />
      <div className="goalline">{what && <h1>{what}</h1>}{s.intention && <p className="muted">{s.intention}</p>}</div>
      {over || ending ? (
        <div className="col mid" data-testid="outcome">
          <span className="strong">{tr('Did you finish what you planned?')}</span>
          <div className="row wrap mid">
            <button type="button" className="btn primary" onClick={() => finish('done', !!task)}><Check size={17} />{task ? tr('Yes, task done') : tr('Yes')}</button>
            <button type="button" className="btn" onClick={() => finish('partly')}>{tr('Partly')}</button>
            <button type="button" className="btn" onClick={() => finish('notDone')}>{tr('Not yet')}</button>
            {!over && <button type="button" className="btn quiet" onClick={() => setEnding(false)}>{tr('Keep going')}</button>}
          </div>
        </div>
      ) : (
        <div className="row wrap mid">
          <button type="button" className="btn primary" onClick={() => void focusAct(paused ? 'resume' : 'pause')}>{paused ? <Play size={17} /> : <Pause size={17} />}{paused ? tr('Continue') : tr('Pause')}</button>
          {!s.countUp && <button type="button" className="btn" onClick={() => void focusAct('extend', { min: 5 })}><Plus size={17} />{tr('5 minutes')}</button>}
          <button type="button" className="btn" onClick={() => setEnding(true)}><Check size={17} />{tr('Finish now')}</button>
          {done < 60 && <button type="button" className="btn quiet" onClick={() => void focusAct('cancel')}><X size={17} />{tr('Cancel')}</button>}
        </div>
      )}
    </>
  );
}

function Start() {
  const phone = useApp((s) => s.phone), today = phone ? dayAt(phoneNow(), phone) : '', [task, setTask] = useState(''), [aim, setAim] = useState('');
  const tasks = useList('task', (t) => t.scheduledDay === today && t.status !== 'done' && t.status !== 'dropped', [today]).sort((a, b) => Number(isFrog(b, today)) - Number(isFrog(a, today)) || Number(b.focusDay === today) - Number(a.focusDay === today));
  const past = useList('focusSession', (f) => f.logicalDay === today && f.status === 'done', [today]), sum = past.reduce((n, f) => n + f.focusedMin, 0);
  const start = (plannedMin: number, breakMin: number, countUp = false) => { const f = () => begin(plannedMin, breakMin, countUp); if (task) mayBegin(task, f); else f(); };
  const begin = (plannedMin: number, breakMin: number, countUp: boolean) => void focusAct('start', { plannedMin, breakMin, countUp, taskId: task || null, intention: aim.trim() }).then((ok) => { if (ok) setAim(''); });
  return (
    <div className="col startbox">
      <h1>{tr('What will be finished at the end?')}</h1>
      <input className="field big" value={aim} maxLength={500} onChange={(e) => setAim(e.target.value)} placeholder={tr('One sentence is enough')} aria-label={tr('What will be finished at the end?')} />
      <select className="field big" aria-label={tr('Task')} value={task} onChange={(e) => setTask(e.target.value)}><option value="">{tr('Without a task')}</option>{tasks.map((t) => <option key={t.id} value={t.id}>{t.title}</option>)}</select>
      <div className="presets">{([[25, 5], [50, 10], [90, 20]] as const).map(([a, b]) => <button type="button" key={a} className="btn" onClick={() => start(a, b)}><b className="num">{a}</b><span className="muted small">{tr('minutes, then {n} break', { n: b })}</span></button>)}<button type="button" className="btn" onClick={() => start(25, 5, true)}><b>∞</b><span className="muted small">{tr('count up')}</span></button></div>
      <p className="muted small">{sum ? tr('{time} of focus today', { time: duration(sum) }) : tr('The phone shows the same timer.')}</p>
    </div>
  );
}
