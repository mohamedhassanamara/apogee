import { Orbit, Rocket, Star } from 'lucide-react';
import { useState } from 'react';
import type { SeasonState } from '../api/client';
import { run, useApp, useList, useOnline, useTable, useToday } from '../api/store';
import { tr } from '../i18n';
import { addDays, dayMini, dayShort, weekStart } from '../lib/day';
import { Bar, Card, cx, Dialog } from '../ui';

const WEEKS = 12, SHARE = 0.8, MOST = 3;
const useSeason = () => useApp((s) => s.phone!.season);
const line = (s: SeasonState) => (s.week < 1 ? tr('Starts on {day}', { day: dayShort(s.season.startDay) }) : s.week > WEEKS ? tr('Twelve weeks are over. Time to land it.') : tr('Week {a} of {b}', { a: s.week, b: WEEKS }));
const score = (x: { planned: number; done: number }) => (x.planned ? tr('{a} of {b} done', { a: x.done, b: x.planned }) : tr('Nothing planned'));

/** Twelve stops to the beacon. A strong week has a star, so nothing depends on colour alone. */
function Track({ s }: { s: SeasonState }) {
  return (
    <ol className="track" data-tour="season.track">
      {Array.from({ length: WEEKS }, (_, i) => i + 1).map((n) => {
        const x = s.scores[n], from = addDays(s.season.startDay, (n - 1) * 7), text = `${tr('Week {n}', { n })}, ${dayMini(from)} – ${dayMini(addDays(from, 6))}${x ? `, ${score(x)}` : ''}${x?.strong ? `, ${tr('strong')}` : ''}`;
        return <li key={n} className={cx(n < s.week && 'past', n === s.week && 'now', x?.strong && 'strongweek')} title={text} aria-label={text}>{x?.strong ? <Star size={14} fill="currentColor" /> : <span className="num">{n}</span>}</li>;
      })}
      <li className={cx('beacon', s.strong >= s.strongNeeded && 'lit')} title={tr('Season beacon')} aria-label={tr('Season beacon')}><Star size={17} /></li>
    </ol>
  );
}

/** Short version for the Bridge. */
export function SeasonCard({ onOpen }: { onOpen: () => void }) {
  const s = useSeason(), now = s?.scores[s.week];
  if (!s) return null;
  return (
    <Card title={s.season.title} testId="season" action={<button type="button" className="btn quiet small" onClick={onOpen}><Orbit size={14} />{line(s)}</button>}>
      <Track s={s} />
      {now && <p className="muted small" style={{ marginTop: 10 }}>{tr('This week: {score}', { score: score(now) })}</p>}
    </Card>
  );
}

/** The season on top of the Goal Map: where it stands, what counts, and how it ends. */
export function SeasonPanel() {
  const s = useSeason(), online = useOnline(), goals = useTable('goal'), any = Object.values(goals).some((g) => g.status === 'active'), [form, setForm] = useState<null | 'new' | 'edit'>(null), [ending, setEnding] = useState(false);
  if (!s) {
    return any ? (
      <section className="card row wrap" data-tour="season.panel" data-testid="season">
        <Orbit size={20} className="hot" /><span className="grow"><b>{tr('Start a 12-week season')}</b><br /><span className="muted small">{tr('One to three goals, a weekly score and a reward')}</span></span>
        <button type="button" className="btn" data-tour="season.new" disabled={!online} onClick={() => setForm('new')}><Rocket size={16} />{tr('Choose the goals')}</button>
        {form && <Form onClose={() => setForm(null)} />}
      </section>
    ) : null;
  }
  const now = s.scores[s.week], left = s.strongNeeded - s.strong;
  return (
    <section className="card col" style={{ gap: 12 }} data-tour="season.panel" data-testid="season">
      <div className="row wrap">
        <Orbit size={20} className="hot" /><h2>{s.season.title}</h2><span className="muted small grow">{line(s)} · {s.season.goalIds.map((id) => goals[id]?.title).filter(Boolean).join(', ')}</span>
        {s.week > WEEKS ? <button type="button" className="btn primary" disabled={!online} onClick={() => void run('season.finish', { id: s.season.id })}>{tr('Land the season')}</button> : <button type="button" className="btn quiet small" disabled={!online} onClick={() => setEnding(true)}>{tr('End it early')}</button>}
        <button type="button" className="btn small" disabled={!online} onClick={() => setForm('edit')}>{tr('Change name or goals')}</button>
      </div>
      <Track s={s} />
      <div className="row wrap">
        {now && <span className="grow" style={{ minWidth: 220 }}><Bar value={now.planned ? now.done / now.planned : 0} mark={SHARE} label={tr('This week')} tone="primary" /><span className="muted small">{tr('This week: {score}', { score: score(now) })}. {tr('From 80% on it is a strong week.')}</span></span>}
        <span className="chip">{left <= 0 ? tr('The season beacon is yours when you land.') : tr('{n, plural, one{# more strong week} other{# more strong weeks}} to the season beacon', { n: left })}</span>
      </div>
      {form && <Form s={s} onClose={() => setForm(null)} />}
      {ending && <Dialog title={tr('End this season?')} onClose={() => setEnding(false)}><p className="muted">{tr('Everything you earned stays. Your goals stay too.')}</p><div className="row" style={{ marginTop: 16 }}><span className="grow" /><button type="button" className="btn" onClick={() => setEnding(false)}>{tr('Keep it running')}</button><button type="button" className="btn primary" onClick={() => { setEnding(false); void run('season.end', { id: s.season.id }); }}>{tr('End it early')}</button></div></Dialog>}
    </section>
  );
}

function Form({ s, onClose }: { s?: SeasonState; onClose: () => void }) {
  const today = useToday(), goals = useList('goal', (g) => g.status === 'active'), monday = weekStart(today);
  const [ids, setIds] = useState<string[]>(s?.season.goalIds ?? []), [title, setTitle] = useState(s?.season.title ?? ''), [start, setStart] = useState(monday);
  const chosen = ids.filter((id) => goals.some((g) => g.id === id)), ok = title.trim() !== '' && chosen.length > 0;
  const save = () => void run(s ? 'season.update' : 'season.start', { ...(s ? { id: s.season.id } : { startDay: start }), title: title.trim(), goalIds: chosen }).then((r) => { if (r) onClose(); });
  return (
    <Dialog title={s ? tr('Edit season') : tr('Start a 12-week season')} onClose={onClose} tour="season.form">
      <form className="col" style={{ gap: 14 }} onSubmit={(e) => { e.preventDefault(); if (ok) save(); }}>
        <fieldset className="col plainset"><legend className="muted small">{tr('Which goals? One to three.')}</legend>{goals.map((g) => <label key={g.id} className="li"><input type="checkbox" checked={chosen.includes(g.id)} disabled={!chosen.includes(g.id) && chosen.length >= MOST} onChange={() => setIds(chosen.includes(g.id) ? chosen.filter((x) => x !== g.id) : [...chosen, g.id])} /><span className="grow">{g.title}</span></label>)}</fieldset>
        <label className="lab">{tr('Name of the season')}<input className="field" maxLength={120} placeholder={tr('Spring of running')} value={title} onChange={(e) => setTitle(e.target.value)} /></label>
        {!s && <label className="lab">{tr('Starts on')}<select className="field" value={start} onChange={(e) => setStart(e.target.value)}><option value={monday}>{tr('This week')}</option><option value={addDays(monday, 7)}>{tr('Next Monday')}</option></select></label>}
        <div className="row"><span className="grow" /><button className="btn primary" disabled={!ok}>{s ? tr('Save') : tr('Start the season')}</button></div>
      </form>
    </Dialog>
  );
}
