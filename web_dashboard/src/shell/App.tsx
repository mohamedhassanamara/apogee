import { Command, Keyboard, MoonStar, Plus, Sun } from 'lucide-react';
import { useEffect, useMemo, useState } from 'react';
import { exportQueue, retryNow, undoLast, useApp } from '../api/store';
import { tr } from '../i18n';
import { downloadFile } from '../lib/id';
import { layerOpen, typing } from '../ui';
import { Offer } from '../learn/Offer';
import { Ask } from './Begin';
import { Capture } from './Capture';
import { Bell, Celebrations, Conflicts, Decision, Toasts } from './Layers';
import { go, setUi, toggleTheme, usePlace, useUi } from './nav';
import { Pair } from './Pair';
import { Stuck } from './Stuck';
import { places } from './places';
import { Keys, Palette } from './Palette';
import { TaskDrawer } from './TaskDrawer';

export function App() {
  return <><Bell /><Workspace /></>;
}

function Workspace() {
  const connection = useApp((s) => s.connection);
  const phone = useApp((s) => s.phone);
  const place = usePlace();
  // Sessions and edits kept here stay in reach until the phone allows this browser again.
  const holding = useApp((s) => s.wall.length > 0 || s.pending.length > 0 || s.rest !== null), [door, setDoor] = useState(false);
  useEffect(() => { if (connection !== 'unpaired') setDoor(false); }, [connection]);
  const ui = useUi();
  const all = useMemo(places, []);
  const here = all.find((p) => p.id === place) ?? all[0]!;
  useEffect(() => { document.title = `${here.title} · ${tr('Mission Control')}`; }, [here.title]);
  useEffect(() => {
    const key = (e: KeyboardEvent) => {
      const mod = e.metaKey || e.ctrlKey;
      if (mod && e.key.toLowerCase() === 'k') { // works from anywhere, even inside a field
        e.preventDefault(); setUi({ dialog: ui.dialog === 'palette' ? null : 'palette' }); return; }
      if (layerOpen(ui.task ? 1 : 0)) return;
      if (mod && e.key.toLowerCase() === 'z' && !(typing(e) && (e.target as HTMLElement).tagName !== 'SELECT')) { e.preventDefault(); void undoLast(); return; }
      if (typing(e)) return;
      if (mod || e.altKey) return;
      if (e.key === '?') setUi({ dialog: 'keys' });
      else if (e.key === 'n' || e.key === 'c') { e.preventDefault(); setUi({ dialog: 'capture' }); }
      else { const p = all.find((x) => x.key === e.key); if (p) go(p.id); }
    };
    window.addEventListener('keydown', key);
    return () => window.removeEventListener('keydown', key);
  });

  if (window.innerWidth < 700) return <Narrow />;
  // Before the first load, and after a revoked session, there is nothing to show but the door.
  if (!phone || connection === 'revoked' || (connection === 'unpaired' && (door || !holding))) return connection === 'starting' ? <div className="dock" /> : <Pair onBack={phone && holding && connection === 'unpaired' ? () => setDoor(false) : undefined} />;
  return (
    <div className="shell">
      <nav className="rail" aria-label={tr('Workspaces')}>
        <div className="brand"><img src="./icon.svg" alt="" /><span>{tr('Mission Control')}</span></div>
        {all.map((p) => (
          <button type="button" key={p.id} className={p.gap ? 'nav gap' : 'nav'} aria-current={p.id === here.id ? 'page' : undefined} onClick={() => go(p.id)} title={p.title} data-tour={`nav.${p.id}`}>
            <p.icon size={18} /><span>{p.title}</span>{p.key && <kbd>{p.key}</kbd>}
          </button>
        ))}
      </nav>
      <div className="main">
        <header className="top">
          <h1 className="grow">{here.title}</h1>
          <Status />
          <button type="button" className="btn quiet icon" aria-label={tr('Search and commands')} title={tr('Search and commands')} onClick={() => setUi({ dialog: 'palette' })} data-tour="top.search"><Command size={17} /></button>
          <button type="button" className="btn quiet icon" data-tour="top.keys" aria-label={tr('Keyboard shortcuts')} title={tr('Keyboard shortcuts')} onClick={() => setUi({ dialog: 'keys' })}><Keyboard size={17} /></button>
          <button type="button" className="btn quiet icon" aria-label={tr('Change theme')} title={tr('Change theme')} onClick={toggleTheme}><Sun size={17} /></button>
          <button type="button" className="btn primary" onClick={() => setUi({ dialog: 'capture' })} data-tour="top.new"><Plus size={17} />{tr('New task')}</button>
        </header>
        <div className="col" style={{ minHeight: 0, gap: 0 }}>
          <Offline onConnect={() => setDoor(true)} />
          <Offer place={here.id} />
          <main className={here.flush ? 'page flush grow' : 'page grow'} key={here.id}>{here.view()}</main>
        </div>
      </div>
      {ui.dialog === 'capture' && <Capture onClose={() => setUi({ dialog: null })} />}
      {ui.dialog === 'palette' && <Palette places={all} />}
      {ui.dialog === 'keys' && <Keys />}
      {ui.task && <TaskDrawer id={ui.task} />}
      {ui.stuck && <Stuck id={ui.stuck} />}
      {ui.ask && <Ask key={ui.ask.task + ui.ask.why} a={ui.ask} />}
      <Conflicts /><Decision /><Toasts /><Celebrations />
    </div>
  );
}

function Status() {
  const c = useApp((s) => s.connection), n = useApp((s) => s.pending.length + s.wall.filter((r) => !r.held).length);
  if (c === 'online') return <span className={n ? 'link busy' : 'link'} data-testid="status">{n ? tr('Saving') : tr('Phone connected')}</span>;
  return <span className="link off" data-testid="status">{c === 'asleep' ? tr('Phone asleep') : c === 'stopped' ? tr('Closed on the phone') : c === 'unpaired' ? tr('Not connected') : tr('Reconnecting')}</span>;
}

function Offline({ onConnect }: { onConnect: () => void }) {
  const c = useApp((s) => s.connection), n = useApp((s) => s.pending.length + s.wall.length), trusted = useApp((s) => s.browser?.trusted);
  if (c === 'online' || c === 'starting') return null;
  return (
    <div className="banner" role="status" data-tour="offline">
      <MoonStar size={18} />
      <span className="grow">
        {c === 'unpaired' ? tr('The phone is back. It has to allow this browser again.') : c === 'stopped' ? tr('Mission Control was closed on the phone. Launch it again to reconnect.') : tr('Phone is asleep, open Apogee to reconnect.')}{' '}
        <span data-testid="unsent">{n ? tr('{n, plural, one{# change waits here.} other{# changes wait here.}}', { n }) : tr('You can keep planning, changes wait here.')}</span>
        {n > 0 && !trusted && <> {tr('Keep this tab open, or save them as a file.')}</>}
      </span>
      {n > 0 && <button type="button" className="btn small" onClick={() => downloadFile('apogee-unsent.json', exportQueue())}>{tr('Save as file')}</button>}
      {c === 'unpaired' ? <button type="button" className="btn small" onClick={onConnect}>{tr('Connect')}</button> : <button type="button" className="btn small" onClick={retryNow}>{tr('Try now')}</button>}
    </div>
  );
}

function Narrow() {
  return <div className="dock"><div className="panel"><h1>{tr('Better on a big screen')}</h1><p className="muted">{tr('Mission Control needs a laptop or tablet. On a phone, use the Apogee app itself.')}</p></div></div>;
}
