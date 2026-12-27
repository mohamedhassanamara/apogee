import { Check, Maximize, Minimize, Pause, Play, Plus, X } from 'lucide-react';
import { useEffect, useRef, useState } from 'react';
import { run, useApp, useList, useOnline, useTable, useToday } from '../api/store';
import type { FocusSession } from '../api/types.gen';
import { tr } from '../i18n';
import { duration } from '../lib/day';
import { cx } from '../ui';

/** The phone's clock, because both screens have to show the same second. */
export function useNow(): number {
  const skew = useApp((s) => s.clockSkew), [now, setNow] = useState(() => Date.now());
  useEffect(() => { const t = setInterval(() => setNow(Date.now()), 250); return () => clearInterval(t); }, []);
  return now + skew;
}
export const elapsedMs = (s: Pick<FocusSession, 'pausedAt' | 'endedAt' | 'startedAt' | 'pausedMs'>, now: number) => Math.max(0, (s.pausedAt ?? s.endedAt ?? now) - s.startedAt - s.pausedMs);
export const clock = (sec: number) => { const s = Math.max(0, sec), h = Math.floor(s / 3600), two = (n: number) => String(n).padStart(2, '0'); return h ? `${h}:${two(Math.floor(s / 60) % 60)}:${two(s % 60)}` : `${two(Math.floor(s / 60))}:${two(s % 60)}`; };

export function FocusWall() {
  const s = useList('focusSession', (f) => f.status === 'running' || f.status === 'paused')[0], box = useRef<HTMLDivElement>(null), [full, setFull] = useState(false);
  useEffect(() => { const f = () => setFull(document.fullscreenElement !== null); document.addEventListener('fullscreenchange', f); return () => document.removeEventListener('fullscreenchange', f); }, []);
  const toggle = () => void (document.fullscreenElement ? document.exitFullscreen() : box.current?.requestFullscreen?.())?.catch(() => {});
  return (
    <div className="wall" ref={box} data-testid="wall">
      <button type="button" className="btn quiet icon corner" onClick={toggle} aria-label={full ? tr('Leave full screen') : tr('Full screen')} title={full ? tr('Leave full screen') : tr('Full screen')}>{full ? <Minimize size={19} /> : <Maximize size={19} />}</button>
      {s ? <Running s={s} /> : <Start />}
    </div>
  );
}

function Running({ s }: { s: FocusSession }) {
  const now = useNow(), online = useOnline(), task = useTable('task')[s.taskId ?? ''], book = useTable('book')[s.bookId ?? ''], project = useTable('project')[s.projectId ?? ''], [ending, setEnding] = useState(false);
  const done = elapsedMs(s, now) / 1000, total = s.plannedMin * 60, left = total - Math.floor(done), over = !s.countUp && left <= 0, paused = s.status === 'paused';
  const part = s.countUp ? (done % 3600) / 3600 : Math.min(1, done / total), R = 150, C = 2 * Math.PI * R;
  const what = task?.title ?? book?.title ?? project?.title;
  const finish = (outcome: string, completeTask = false) => void run('focus.finish', { outcome, completeTask });
  useEffect(() => { document.title = `${over ? tr('Done') : clock(s.countUp ? Math.floor(done) : left)} · ${tr('Focus Wall')}`; });
  return (
    <>
      <div className={cx('dial', paused && 'paused', over && 'over')}>
        <svg viewBox="0 0 340 340" aria-hidden><circle cx="170" cy="170" r={R} className="t" /><circle cx="170" cy="170" r={R} className="p" strokeDasharray={C} strokeDashoffset={C * (1 - part)} transform="rotate(-90 170 170)" /></svg>
        <div className="face"><span className="time" role="timer" aria-label={over ? tr('Time is up') : s.countUp ? tr('{n} minutes so far', { n: Math.floor(done / 60) }) : tr('{n} minutes left', { n: Math.ceil(left / 60) })}>{over ? tr('Done') : clock(s.countUp ? Math.floor(done) : left)}</span><span className="muted">{paused ? tr('Paused') : over ? tr('{time} of focus', { time: duration(s.plannedMin) }) : s.countUp ? tr('Counting up') : tr('of {time}', { time: duration(s.plannedMin) })}</span></div>
      </div>
      <div className="goalline">{what && <h1>{what}</h1>}{s.intention && <p className="muted">{s.intention}</p>}</div>
      {over || ending ? (
        <div className="col mid" data-testid="outcome">
          <span className="strong">{tr('Did you finish what you planned?')}</span>
          <div className="row wrap mid">
            <button type="button" className="btn primary" disabled={!online} onClick={() => finish('done', !!task)}><Check size={17} />{task ? tr('Yes, task done') : tr('Yes')}</button>
            <button type="button" className="btn" disabled={!online} onClick={() => finish('partly')}>{tr('Partly')}</button>
            <button type="button" className="btn" disabled={!online} onClick={() => finish('notDone')}>{tr('Not yet')}</button>
            {!over && <button type="button" className="btn quiet" onClick={() => setEnding(false)}>{tr('Keep going')}</button>}
          </div>
        </div>
      ) : (
        <div className="row wrap mid">
          <button type="button" className="btn primary" disabled={!online} onClick={() => void run(paused ? 'focus.resume' : 'focus.pause')}>{paused ? <Play size={17} /> : <Pause size={17} />}{paused ? tr('Continue') : tr('Pause')}</button>
          {!s.countUp && <button type="button" className="btn" disabled={!online} onClick={() => void run('focus.extend', { min: 5 })}><Plus size={17} />{tr('5 minutes')}</button>}
          <button type="button" className="btn" disabled={!online} onClick={() => setEnding(true)}><Check size={17} />{tr('Finish now')}</button>
          {done < 60 && <button type="button" className="btn quiet" disabled={!online} onClick={() => void run('focus.cancel')}><X size={17} />{tr('Cancel')}</button>}
        </div>
      )}
      {!online && <p className="warntext small">{tr('The phone sleeps. The timer keeps counting, the buttons need the phone.')}</p>}
    </>
  );
}

function Start() {
  const today = useToday(), online = useOnline(), [task, setTask] = useState(''), [aim, setAim] = useState('');
  const tasks = useList('task', (t) => t.scheduledDay === today && t.status !== 'done' && t.status !== 'dropped', [today]).sort((a, b) => Number(b.focusDay === today) - Number(a.focusDay === today));
  const past = useList('focusSession', (f) => f.logicalDay === today && f.status === 'done', [today]), sum = past.reduce((n, f) => n + f.focusedMin, 0);
  const start = (plannedMin: number, breakMin: number, countUp = false) => void run('focus.start', { plannedMin, breakMin, countUp, taskId: task || null, intention: aim.trim() }).then((r) => { if (r) setAim(''); });
  return (
    <div className="col startbox">
      <h1>{tr('What will be finished at the end?')}</h1>
      <input className="field big" value={aim} maxLength={500} onChange={(e) => setAim(e.target.value)} placeholder={tr('One sentence is enough')} aria-label={tr('What will be finished at the end?')} />
      <select className="field big" aria-label={tr('Task')} value={task} onChange={(e) => setTask(e.target.value)}><option value="">{tr('Without a task')}</option>{tasks.map((t) => <option key={t.id} value={t.id}>{t.title}</option>)}</select>
      <div className="presets">{([[25, 5], [50, 10], [90, 20]] as const).map(([a, b]) => <button type="button" key={a} className="btn" disabled={!online} onClick={() => start(a, b)}><b className="num">{a}</b><span className="muted small">{tr('minutes, then {n} break', { n: b })}</span></button>)}<button type="button" className="btn" disabled={!online} onClick={() => start(25, 5, true)}><b>∞</b><span className="muted small">{tr('count up')}</span></button></div>
      <p className="muted small">{sum ? tr('{time} of focus today', { time: duration(sum) }) : tr('The phone shows the same timer.')}</p>
    </div>
  );
}
