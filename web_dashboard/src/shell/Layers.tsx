import { Award, Flag, Flame, Rocket, Sparkles, Target } from 'lucide-react';
import { useEffect } from 'react';
import type { GameEvent } from '../api/client';
import { dismissToast, nextCelebration, resolveConflict, undoLast, useApp, useTable, type ConflictInfo } from '../api/store';
import { tr } from '../i18n';
import { dayShort, duration, hhmm } from '../lib/day';
import { cx, Dialog } from '../ui';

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
