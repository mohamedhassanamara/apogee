import { CalendarRange, ChartSpline, Gauge, GraduationCap, HardDriveDownload, ListChecks, Map as MapIcon, NotebookPen, Printer, Repeat, Satellite, Sparkles, Timer, Zap } from 'lucide-react';
import { lazy, Suspense } from 'react';
import { tr } from '../i18n';
import { Bridge } from '../workspaces/Bridge';
import { Data } from '../workspaces/Data';
import { StationDesigner } from '../workspaces/Designer';
import { GoalMap } from '../workspaces/GoalMap';
import { Import } from '../workspaces/Import';
import { Learn } from '../workspaces/Learn';
import { Planner } from '../workspaces/Planner';
import { PrintWeek } from '../workspaces/Print';
import { Routines } from '../workspaces/Routines';
import { RuleBuilder } from '../workspaces/Rules';
import { Tasks } from '../workspaces/Tasks';
import { FocusWall } from '../workspaces/Wall';
import type { Place } from './nav';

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
  { id: 'learn', title: tr('Learn'), icon: GraduationCap, view: () => <Learn /> },
];
