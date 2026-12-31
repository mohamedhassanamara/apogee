import { ChevronDown, MoonStar, Plus, Search, Wrench } from 'lucide-react';
import { useEffect, useMemo, useState } from 'react';
import { exportQueue, retryNow, undoLast, useApp } from '../api/store';
import { tr } from '../i18n';
import { downloadFile } from '../lib/id';
import { layerOpen, typing } from '../ui';
import { Offer } from '../learn/Offer';
import { Capture } from './Capture';
import { Bell, Celebrations, Conflicts, Decision, Toasts } from './Layers';
import { go, setUi, usePlace, useUi } from './nav';
import { Pair } from './Pair';
import { Stuck } from './Stuck';
import { Keys, Palette } from './Palette';
import { LearnIcon, places, type PlaceInfo, useFullGame, useTools } from './places';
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
  const tools = useTools(), full = useFullGame();
  const all = useMemo(() => places(tools, full), [tools, full]);
  const here = all.find((p) => p.id === place) ?? all[1]!;
  const [more, setMore] = useState(false), open = more || !!here.tool;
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
      if (e.key === '?') go('learn');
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
      <nav className="rail" aria-label={tr('Areas')}>
        <div className="brand"><img src="./icon.svg" alt="" /><span>{tr('Mission Control')}<small>{tr('Apogee on your laptop')}</small></span></div>
        {all.filter((p) => !p.tool && p.id !== 'learn').map((p) => <NavItem key={p.id} p={p} on={p.id === here.id} big />)}
        <button type="button" className="nav more" aria-expanded={open} onClick={() => (here.tool ? go('plan') : setMore(!more))} title={tr('Tools')} data-tour="nav.tools"><Wrench size={18} /><span>{tr('Tools')}</span><ChevronDown size={15} className="chev" /></button>
        {open && <div className="tools">{all.filter((p) => p.tool).map((p) => <NavItem key={p.id} p={p} on={p.id === here.id} />)}</div>}
        <span className="grow" />
        <button type="button" className="nav" aria-current={place === 'learn' ? 'page' : undefined} onClick={() => go('learn')} title={tr('Learn')} data-tour="nav.learn"><LearnIcon size={18} /><span>{tr('Learn')}</span><kbd>?</kbd></button>
      </nav>
      <div className="main">
        <header className="top">
          <div className="grow"><h1>{here.title}</h1><p className="muted small">{here.line}</p></div>
          <Status />
          <button type="button" className="btn quiet" title={tr('Search and commands')} onClick={() => setUi({ dialog: 'palette' })} data-tour="top.search"><Search size={16} />{tr('Search')}<kbd>⌘K</kbd></button>
          <button type="button" className="btn primary" onClick={() => setUi({ dialog: 'capture' })} title={tr('New task, key N')} data-tour="top.new"><Plus size={17} />{tr('New task')}<kbd>N</kbd></button>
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
      <Conflicts /><Decision /><Toasts /><Celebrations />
    </div>
  );
}

function NavItem({ p, on, big }: { p: PlaceInfo; on: boolean; big?: boolean }) {
  return <button type="button" className={big ? 'nav big' : 'nav'} aria-current={on ? 'page' : undefined} onClick={() => go(p.id)} title={p.line} data-tour={`nav.${p.id}`}><p.icon size={big ? 19 : 16} /><span>{p.title}</span>{p.key && <kbd>{p.key}</kbd>}</button>;
}

function Status() {
  const c = useApp((s) => s.connection), n = useApp((s) => s.pending.length + s.wall.filter((r) => !r.held).length);
  if (c === 'online') return <span className={n ? 'link busy' : 'link'} data-testid="status">{n ? tr('Saving') : tr('Phone connected')}</span>;
  return <span className="link off" data-testid="status">{c === 'asleep' ? tr('Phone asleep') : c === 'stopped' ? tr('Turned off on the phone') : c === 'unpaired' ? tr('Not connected') : tr('Reconnecting')}</span>;
}

function Offline({ onConnect }: { onConnect: () => void }) {
  const c = useApp((s) => s.connection), n = useApp((s) => s.pending.length + s.wall.length), trusted = useApp((s) => s.browser?.trusted);
  if (c === 'online' || c === 'starting') return null;
  return (
    <div className="banner" role="status" data-tour="offline">
      <MoonStar size={18} />
      <span className="grow">
        {c === 'unpaired' ? tr('The phone is back. It has to allow this browser again.') : c === 'stopped' ? tr('Mission Control was turned off on the phone. Turn it on again to reconnect.') : tr('Phone is asleep, open Apogee to reconnect.')}{' '}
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
