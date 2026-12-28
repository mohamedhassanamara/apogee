import { CalendarRange, ChartSpline, Command, Gauge, HardDriveDownload, Keyboard, ListChecks, Map as MapIcon, MoonStar, NotebookPen, Plus, Printer, Repeat, Satellite, Sparkles, Sun, Timer, Zap } from 'lucide-react';
import { lazy, Suspense, useEffect, useMemo, useState } from 'react';
import { exportQueue, retryNow, undoLast, useApp } from '../api/store';
import { tr } from '../i18n';
import { downloadFile } from '../lib/id';
import { layerOpen, typing } from '../ui';
import { Bridge } from '../workspaces/Bridge';
import { Data } from '../workspaces/Data';
import { StationDesigner } from '../workspaces/Designer';
import { GoalMap } from '../workspaces/GoalMap';
import { Import } from '../workspaces/Import';
import { Planner } from '../workspaces/Planner';
import { PrintWeek } from '../workspaces/Print';
import { Routines } from '../workspaces/Routines';
import { RuleBuilder } from '../workspaces/Rules';
import { Tasks } from '../workspaces/Tasks';
import { FocusWall } from '../workspaces/Wall';
import { Capture } from './Capture';
import { Bell, Celebrations, Conflicts, Decision, Toasts } from './Layers';
import { go, setUi, toggleTheme, usePlace, useUi, type Place } from './nav';
import { Pair } from './Pair';
import { Keys, Palette } from './Palette';
import { TaskDrawer } from './TaskDrawer';

// The chart library is the largest part, so it only loads with its workspace.
const ReviewWorkshop = lazy(() => import('../workspaces/Review').then((m) => ({ default: m.ReviewWorkshop })));
const InsightsLab = lazy(() => import('../workspaces/Insights').then((m) => ({ default: m.InsightsLab })));

export interface PlaceInfo { id: Place; title: string; icon: typeof Gauge; key?: string; flush?: boolean; gap?: boolean; view: () => React.ReactNode }
export const places = (): PlaceInfo[] => [
  { id: 'bridge', title: tr('Bridge'), icon: Gauge, key: '1', view: () => <Bridge /> },
  { id: 'planner', title: tr('Week Planner'), icon: CalendarRange, key: '2', flush: true, view: () => <Planner /> },
  { id: 'tasks', title: tr('Task Workbench'), icon: ListChecks, key: '3', flush: true, view: () => <Tasks /> },
  { id: 'routines', title: tr('Routine Studio'), icon: Repeat, key: '4', view: () => <Routines /> },
  { id: 'insights', title: tr('Insights Lab'), icon: ChartSpline, key: '5', view: () => <Suspense fallback={null}><InsightsLab /></Suspense> },
  { id: 'goals', title: tr('Goal Map'), icon: MapIcon, key: '6', view: () => <GoalMap /> },
  { id: 'review', title: tr('Review Workshop'), icon: NotebookPen, key: '7', view: () => <Suspense fallback={null}><ReviewWorkshop /></Suspense> },
  { id: 'wall', title: tr('Focus Wall'), icon: Timer, key: '8', flush: true, view: () => <FocusWall /> },
  { id: 'station', title: tr('Station Designer'), icon: Satellite, key: '9', view: () => <StationDesigner /> },
  { id: 'rules', title: tr('Rule Builder'), icon: Zap, key: '0', gap: true, view: () => <RuleBuilder /> },
  { id: 'import', title: tr('AI plan import'), icon: Sparkles, view: () => <Import /> },
  { id: 'print', title: tr('Printable week'), icon: Printer, view: () => <PrintWeek /> },
  { id: 'data', title: tr('Data and browser'), icon: HardDriveDownload, view: () => <Data /> },
];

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
          <button type="button" key={p.id} className={p.gap ? 'nav gap' : 'nav'} aria-current={p.id === here.id ? 'page' : undefined} onClick={() => go(p.id)} title={p.title}>
            <p.icon size={18} /><span>{p.title}</span>{p.key && <kbd>{p.key}</kbd>}
          </button>
        ))}
      </nav>
      <div className="main">
        <header className="top">
          <h1 className="grow">{here.title}</h1>
          <Status />
          <button type="button" className="btn quiet icon" aria-label={tr('Search and commands')} title={tr('Search and commands')} onClick={() => setUi({ dialog: 'palette' })}><Command size={17} /></button>
          <button type="button" className="btn quiet icon" aria-label={tr('Keyboard shortcuts')} title={tr('Keyboard shortcuts')} onClick={() => setUi({ dialog: 'keys' })}><Keyboard size={17} /></button>
          <button type="button" className="btn quiet icon" aria-label={tr('Change theme')} title={tr('Change theme')} onClick={toggleTheme}><Sun size={17} /></button>
          <button type="button" className="btn primary" onClick={() => setUi({ dialog: 'capture' })}><Plus size={17} />{tr('New task')}</button>
        </header>
        <div className="col" style={{ minHeight: 0, gap: 0 }}>
          <Offline onConnect={() => setDoor(true)} />
          <main className={here.flush ? 'page flush grow' : 'page grow'} key={here.id}>{here.view()}</main>
        </div>
      </div>
      {ui.dialog === 'capture' && <Capture onClose={() => setUi({ dialog: null })} />}
      {ui.dialog === 'palette' && <Palette places={all} />}
      {ui.dialog === 'keys' && <Keys />}
      {ui.task && <TaskDrawer id={ui.task} />}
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
    <div className="banner" role="status">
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
