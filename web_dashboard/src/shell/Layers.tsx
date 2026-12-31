import { Award, Flag, Flame, Rocket, Sparkles, Target } from 'lucide-react';
import { useEffect, useRef } from 'react';
import type { GameEvent } from '../api/client';
import { activeFocus, decide, dismissToast, exportQueue, nextCelebration, phoneNow, resolveConflict, setRest, toast, undoLast, useApp, useTable, type ConflictInfo } from '../api/store';
import type { FocusSession } from '../api/types.gen';
import { focusedMin, isOver, type WallRecord } from '../api/wall';
import { tr } from '../i18n';
import { chime } from '../lib/chime';
import { dayShort, duration, hhmm } from '../lib/day';
import { downloadFile } from '../lib/id';
import { onTick } from '../lib/ticker';
import { cx, Dialog } from '../ui';
import { usePlace } from './nav';

export function Toasts() {
  const toasts = useApp((s) => s.toasts);
  return (
    <div className="toasts" role="status" aria-live="polite">
      {toasts.map((t) => (
        <div key={t.id} className={cx('toast', t.tone)}>
          <span>{t.text}</span>
          {t.undo && <button type="button" onClick={() => { dismissToast(t.id); void undoLast(t.undo); }}>{tr('Undo')}</button>}
        </div>
      ))}
    </div>
  );
}

function describe(e: GameEvent): { icon: typeof Award; title: string; text: string } {
  const title = tr(String(e.title ?? ''), (e.args as Record<string, unknown>) ?? {});
  switch (e.kind) {
    case 'rankUp': return { icon: Rocket, title: tr('New rank: {title}', { title }), text: tr('Your steady work moved the whole crew up.') };
    case 'divisionUp': return { icon: Rocket, title: tr('{title}, next division', { title }), text: tr('One step closer to the next rank.') };
    case 'levelUp': return { icon: Sparkles, title: tr('Level {level}', { level: e.level }), text: tr('Earned with real work.') };
    case 'moduleUp': return { icon: Sparkles, title: tr('{title} grew to level {level}', { title, level: e.level }), text: tr('Your station changed.') };
    case 'bossDefeated': return { icon: Award, title: tr('{title} is beaten', { title }), text: tr('A whole week of small steps did this.') };
    case 'questDone': return { icon: Target, title: tr('Quest done'), text: title };
    case 'achievement': return { icon: Award, title, text: tr(String(e.detail ?? '')) };
    case 'streak': return { icon: Flame, title: tr('{n, plural, one{# day in a row} other{# days in a row}}', { n: e.days }), text: tr('Today counts.') };
    case 'strongWeek': return { icon: Sparkles, title: tr('A strong week'), text: tr('Week {n} of your season: {p}%', { n: e.week, p: e.percent }) };
    case 'seasonDone': return { icon: Rocket, title: tr('Season landed: {title}', { title: String(e.title ?? '') }), text: e.beacon ? tr('The season beacon now shines on your station.') : tr('{n, plural, one{# strong week} other{# strong weeks}}', { n: e.strong }) };
    case 'backOnBoard': return { icon: Rocket, title: tr('Back on board'), text: tr('One small thing was enough.') };
    case 'milestone': return { icon: Flag, title: tr('Milestone reached'), text: title };
    case 'goalReached': return { icon: Flag, title: tr('Goal reached'), text: title };
    default: return { icon: Flame, title: tr('Today counts'), text: tr('Your daily minimum is done.') };
  }
}

export function Celebrations() {
  const c = useApp((s) => s.celebrations[0]);
  const more = useApp((s) => s.celebrations.length - 1);
  useEffect(() => {
    if (!c) return;
    const t = setTimeout(nextCelebration, more > 1 ? 1200 : 2600);
    return () => clearTimeout(t);
  }, [c, more]);
  if (!c) return null;
  const d = describe(c.event);
  return (
    <button type="button" key={c.id} className="party" onClick={nextCelebration}>
      <span className="orb"><d.icon size={21} /></span>
      <span><b>{d.title}</b><br /><span className="muted small">{d.text}</span></span>
    </button>
  );
}

const names: Record<string, string> = { title: 'Title', notes: 'Notes', scheduledDay: 'Day', scheduledMin: 'Time', dueDay: 'Due', priority: 'Priority', estimateMin: 'Estimate', projectId: 'Project', areaId: 'Area', energy: 'Energy', tags: 'Tags', locked: 'Locked', startMin: 'Start', endMin: 'End' };

/** Both sides changed the same thing. Nothing is overwritten until a person decides. */
export function Conflicts() {
  const c = useApp((s) => s.conflicts[0]);
  return c ? <ConflictDialog key={c.op.opId} c={c} /> : null;
}
function ConflictDialog({ c }: { c: ConflictInfo }) {
  const item = useTable(c.type)[c.id] as { title?: string } | undefined;
  const projects = useTable('project'), areas = useTable('area');
  const show = (k: string, v: unknown): string => {
    if (v === null || v === undefined || v === '') return tr('empty');
    if (k.endsWith('Day')) return dayShort(v as string);
    if (k === 'projectId') return projects[v as string]?.title ?? tr('unknown');
    if (k === 'areaId') return areas[v as string]?.name ?? tr('unknown');
    if (k === 'estimateMin') return duration(v as number);
    if (k.endsWith('Min')) return hhmm(v as number);
    return Array.isArray(v) ? v.join(', ') : String(v);
  };
  return (
    <Dialog title={tr('Changed on both sides')} onClose={() => resolveConflict(c, 'theirs')}>
      <p className="muted">{tr('"{title}" was changed on the phone while you edited it here. Which one should stay?', { title: item?.title ?? '' })}</p>
      <div className="grid" style={{ gridTemplateColumns: '1fr 1fr', margin: '16px 0' }}>
        {(['current', 'wanted'] as const).map((side) => (
          <div className="card" key={side} style={{ background: 'var(--surface-sunken)' }} data-testid={`conflict-${side}`}>
            <h3 className="muted" style={{ marginBottom: 8 }}>{side === 'current' ? tr('On the phone') : tr('Your edit here')}</h3>
            {Object.entries(c.fields).map(([k, v]) => <div key={k}><span className="faint small">{tr(names[k] ?? k)}</span><div className="strong">{show(k, v[side])}</div></div>)}
          </div>
        ))}
      </div>
      <div className="row"><button type="button" className="btn primary grow" onClick={() => resolveConflict(c, 'theirs')}>{tr('Keep the phone version')}</button><button type="button" className="btn grow" onClick={() => resolveConflict(c, 'mine')}>{tr('Use my edit')}</button></div>
    </Dialog>
  );
}

/** Rings when the time is up, on every screen and in a hidden tab. A timer that was already over when the page opened stays quiet. */
export function Bell() {
  const s = useApp((x) => activeFocus(x.tables, x.wall)), rest = useApp((x) => x.rest), place = usePlace(), armed = useRef('');
  useEffect(() => {
    if (rest && s) setRest(null); // started on the phone meanwhile
    if (!s && !rest) return;
    const key = s ? s.id : `rest-${rest!.from}`;
    const look = () => {
      const now = phoneNow(), over = s ? isOver(s, now) : now >= rest!.from + rest!.min * 60000;
      if (!over) armed.current = key;
      else if (armed.current === key) {
        armed.current = '';
        const text = s ? tr('Time is up') : tr('Break is over');
        if (!useApp.getState().mute) void chime(!!s);
        if (place !== 'wall') { document.title = text; toast(text); }
      }
    };
    look();
    return onTick(look);
  }, [s, rest, place]);
  return null;
}

/** A session the phone could not simply take. */
export function Decision() {
  const r = useApp((s) => s.wall.find((x) => x.held && x.session.id === s.deciding));
  return r ? <DecisionDialog key={r.session.id} r={r} /> : null;
}
function DecisionDialog({ r }: { r: WallRecord }) {
  const held = r.held!, other = useApp((s) => ('other' in held ? s.base.focusSession?.[held.other] : undefined)), offset = useApp((s) => s.phone?.utcOffsetMin ?? 0), tasks = useTable('task');
  const id = r.session.id, later = () => decide(id, 'later'), now = phoneNow();
  const time = (ms: number) => hhmm(Math.floor(ms / 60000 + offset) % 1440);
  const card = (s: FocusSession | undefined, title: string, test: string) => (
    <div className="card" style={{ background: 'var(--surface-sunken)' }} data-testid={test}>
      <h3 className="muted" style={{ marginBottom: 8 }}>{title}</h3>
      {s && <><div className="strong">{tasks[s.taskId ?? '']?.title ?? (s.intention || tr('Focus'))}</div><div className="num">{dayShort(s.logicalDay)}, {time(s.startedAt)} – {s.endedAt ? time(s.endedAt) : tr('still running')}</div><div className="muted">{tr('{time} of focus', { time: duration(s.endedAt ? s.focusedMin : focusedMin(s, now)) })}</div></>}
    </div>
  );
  if ('refused' in held) {
    return (
      <Dialog title={tr('The phone did not take this session')} onClose={later}>
        <p className="muted">{tr(held.refused)}</p>
        <div className="grid" style={{ margin: '16px 0' }}>{card(r.session, tr('On this laptop'), 'session-here')}</div>
        <div className="row"><button type="button" className="btn grow" onClick={() => downloadFile('apogee-unsent.json', exportQueue())}>{tr('Save as file')}</button><button type="button" className="btn danger grow" onClick={() => decide(id, 'drop')}>{tr('Remove it')}</button></div>
      </Dialog>
    );
  }
  return (
    <Dialog title={tr('Two sessions at the same time')} onClose={later}>
      <p className="muted">{tr('One ran on the phone and one on this laptop. Only one can count. Which one was it?')}</p>
      <div className="grid" style={{ gridTemplateColumns: '1fr 1fr', margin: '16px 0' }}>{card(other, tr('On the phone'), 'session-phone')}{card(r.session, tr('On this laptop'), 'session-here')}</div>
      <div className="row"><button type="button" className="btn primary grow" onClick={() => decide(id, 'laptop')}>{tr('Keep the laptop session')}</button><button type="button" className="btn grow" onClick={() => decide(id, 'drop')}>{tr('Keep the phone session')}</button></div>
    </Dialog>
  );
}
