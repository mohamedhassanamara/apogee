import { Check, ChevronRight, Search } from 'lucide-react';
import { useState } from 'react';
import { useApp } from '../api/store';
import { tr } from '../i18n';
import { openPractice, tutorials } from '../learn/tutorials';
import { shortcuts } from '../shell/Palette';
import { Card, Empty } from '../ui';

const NONE: string[] = [];
/** The "?" page: practices with sample data, and every shortcut. Nothing here is needed to use Mission Control. */
export function Learn() {
  const [q, setQ] = useState(''), learned = useApp((s) => s.phone?.settings.learned ?? NONE);
  // The page loads once more for a practice, so everything has to be on the phone before.
  const ready = useApp((s) => s.connection === 'online' && !s.pending.length && !s.wall.length);
  const words = q.toLowerCase().trim().split(/\s+/), list = tutorials.filter((t) => { const all = [t.title, t.what, t.when].map((x) => tr(x)).join(' ').toLowerCase(); return words.every((w) => all.includes(w)); });
  return (
    <div className="slim wide">
      <Card title={tr('Try it with sample data')} action={<div className="searchbox"><Search size={15} /><input className="field" aria-label={tr('Search practices')} placeholder={tr('Search')} value={q} onChange={(e) => setQ(e.target.value)} /></div>} testId="practices">
        <p className="muted" style={{ marginBottom: 8 }}>{ready ? tr('Each one takes less than a minute. Nothing of yours changes.') : tr('Practices open when the phone is connected and has all your changes.')}</p>
        {list.map((t) => { const ok = learned.includes(t.id); return (
          <button type="button" key={t.id} className="li" disabled={!ready} onClick={() => openPractice(t.id)}>
            <span className="grow"><span className="strong">{tr(t.title)}</span><br /><span className="muted small">{tr(t.what)}</span></span>
            <span className="faint small num">{ok ? tr('Done') : tr('{n} seconds', { n: t.sec })}</span>{ok ? <Check size={17} className="oktext" /> : <ChevronRight size={17} className="faint" />}
          </button>); })}
        {!list.length && <Empty title={tr('Nothing found')} text={tr('Try another word, for example "week".')} />}
      </Card>
      <Card title={tr('Keyboard shortcuts')}><p className="muted" style={{ marginBottom: 12 }}>{tr('Never needed, sometimes faster.')}</p><Shortcuts /></Card>
    </div>
  );
}
export const Shortcuts = () => <div className="keys">{shortcuts().map(([g, l]) => <section key={g}><h3 className="muted">{g}</h3>{l.map(([k, t]) => <div key={k + t} className="row between"><span>{t}</span><kbd>{k}</kbd></div>)}</section>)}</div>;
