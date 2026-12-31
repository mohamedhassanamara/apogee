import { CalendarRange, ChartNoAxesColumnIncreasing, ChartSpline, Gauge, GraduationCap, HardDriveDownload, ListChecks, Map as MapIcon, NotebookPen, Printer, Repeat, Satellite, Sparkles, SunMedium, Timer, Zap } from 'lucide-react';
import { lazy, Suspense } from 'react';
import { useApp } from '../api/store';
import { tr } from '../i18n';
import { Data } from '../workspaces/Data';
import { StationDesigner } from '../workspaces/Designer';
import { GoalMap } from '../workspaces/GoalMap';
import { Import } from '../workspaces/Import';
import { Learn } from '../workspaces/Learn';
import { Planner } from '../workspaces/Planner';
import { PrintWeek } from '../workspaces/Print';
import { Progress } from '../workspaces/Progress';
import { Routines } from '../workspaces/Routines';
import { RuleBuilder } from '../workspaces/Rules';
import { Tasks } from '../workspaces/Tasks';
import { Today } from '../workspaces/Today';
import { FocusWall } from '../workspaces/Wall';
import type { Place } from './nav';

// The chart library is the largest part, so it only loads with its screen.
const ReviewWorkshop = lazy(() => import('../workspaces/Review').then((m) => ({ default: m.ReviewWorkshop })));
const InsightsLab = lazy(() => import('../workspaces/Insights').then((m) => ({ default: m.InsightsLab })));

export interface PlaceInfo { id: Place; title: string; line: string; icon: typeof Gauge; key?: string; flush?: boolean; tool?: boolean; hidden?: boolean; view: () => React.ReactNode }

/** Three areas, the same as on the phone. Everything else is a tool: one click away, never in the way. */
export const places = (on: readonly string[], fullGame: boolean): PlaceInfo[] => ([
  { id: 'today', title: tr('Today'), line: tr('What to do now'), icon: SunMedium, key: '1', view: () => <Today /> },
  { id: 'plan', title: tr('Plan'), line: tr('Drag a task onto a day'), icon: CalendarRange, key: '2', flush: true, view: () => <Planner /> },
  { id: 'progress', title: tr('Progress'), line: tr('What you achieved'), icon: ChartNoAxesColumnIncreasing, key: '3', view: () => <Progress /> },
  { id: 'tasks', title: tr('All tasks'), line: tr('Find, sort and change many at once'), icon: ListChecks, key: '4', flush: true, tool: true, view: () => <Tasks /> },
  { id: 'goals', title: tr('Goals and projects'), line: tr('Your goals on a timeline'), icon: MapIcon, key: '5', tool: true, view: () => <GoalMap /> },
  { id: 'timer', title: tr('Session'), line: tr('One task and a timer'), icon: Timer, key: '6', flush: true, tool: true, view: () => <FocusWall /> },
  { id: 'reset', title: tr('Weekly Reset'), line: tr('Look back, clear out, plan the next week'), icon: NotebookPen, key: '7', tool: true, view: () => <Suspense fallback={null}><ReviewWorkshop /></Suspense> },
  { id: 'insights', title: tr('Insights'), line: tr('What your own days have in common'), icon: ChartSpline, key: '8', tool: true, view: () => <Suspense fallback={null}><InsightsLab /></Suspense> },
  { id: 'routines', title: tr('Routines'), line: tr('Build a routine step by step'), icon: Repeat, key: '9', tool: true, hidden: !on.includes('routines'), view: () => <Routines /> },
  { id: 'station', title: tr('Your station'), line: tr('Move rooms and decorations'), icon: Satellite, tool: true, hidden: !fullGame, view: () => <StationDesigner /> },
  { id: 'import', title: tr('Import a plan'), line: tr('Let an AI draft it, you check it'), icon: Sparkles, tool: true, view: () => <Import /> },
  { id: 'rules', title: tr('Automations'), line: tr('When this happens, do that'), icon: Zap, tool: true, view: () => <RuleBuilder /> },
  { id: 'print', title: tr('Print the week'), line: tr('Your week on paper'), icon: Printer, tool: true, view: () => <PrintWeek /> },
  { id: 'data', title: tr('Backup and files'), line: tr('Export, import, this browser'), icon: HardDriveDownload, tool: true, view: () => <Data /> },
  { id: 'learn', title: tr('Learn'), line: tr('How to do things here'), icon: GraduationCap, view: () => <Learn /> },
] satisfies PlaceInfo[] as PlaceInfo[]).filter((p) => !p.hidden);

const NONE: string[] = [];
export const useTools = () => useApp((s) => s.phone?.settings.tools ?? NONE);
export const useFullGame = () => useApp((s) => s.phone?.settings.gameMode !== 'quiet');
export const LearnIcon = GraduationCap;
