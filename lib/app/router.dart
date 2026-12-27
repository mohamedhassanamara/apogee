import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/dev/dev_page.dart';
import '../features/focus/focus_tab.dart';
import '../features/game/achievements_page.dart';
import '../features/game/arrange_page.dart';
import '../features/game/shop_page.dart';
import '../features/game/station_tab.dart';
import '../features/goals/goal_page.dart';
import '../features/goals/project_page.dart';
import '../features/habits/habit_edit.dart';
import '../features/habits/habit_page.dart';
import '../features/routines/player_page.dart';
import '../features/routines/routine_pages.dart';
import '../features/screentime/pass_page.dart';
import '../features/screentime/screentime_page.dart';
import '../features/settings/me_tab.dart';
import '../features/tasks/plan_tab.dart';
import '../features/tasks/task_page.dart';
import '../features/today/launch.dart';
import '../features/today/today_tab.dart';
import '../features/insights/insights_page.dart';
import '../features/mission/mission_page.dart';
import '../features/mission/tour_page.dart';
import '../features/onboarding/welcome_page.dart';
import '../features/review/review_page.dart';
import '../features/settings/archive_page.dart';
import '../features/settings/automations_page.dart';
import '../features/settings/data_page.dart';
import '../features/settings/settings_page.dart';
import '../features/reading/reading_pages.dart';
import '../features/sleep/sleep_page.dart';
import '../features/sleep/wake_page.dart';
import '../features/training/sport_page.dart';
import '../features/work/work_page.dart';
import '../features/settings/notifications_page.dart';
import 'providers.dart';
import 'shell.dart';

final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final routerProvider = Provider<GoRouter>((ref) {
  Widget Function(BuildContext, GoRouterState) id(Widget Function(String) f) =>
      (_, s) => f(s.pathParameters['id']!);
  GoRoute page(String path, Widget Function(BuildContext, GoRouterState) b) => GoRoute(path: path, parentNavigatorKey: rootKey, builder: b);
  StatefulShellBranch tab(String path, Widget Function(GoRouterState) b) => StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (_, s) => b(s))],
  );
  final app = ref.watch(appProvider);
  // The welcome comes first, also after everything was deleted, from here or from the laptop.
  final entry = ValueNotifier(app.settings.current.flag('onboarded'));
  ref
    ..listen(settingsProvider, (_, s) => entry.value = s.flag('onboarded'))
    ..onDispose(entry.dispose);
  final router = GoRouter(
    refreshListenable: entry,
    redirect: (_, s) => app.settings.current.flag('onboarded') || s.uri.path == '/welcome' ? null : '/welcome',
    navigatorKey: rootKey,
    initialLocation: '/today',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell),
        branches: [
          tab('/today', (_) => const TodayTab()),
          tab('/plan', (_) => const PlanTab()),
          tab('/focus', (s) => FocusTab(taskId: s.uri.queryParameters['task'], bookId: s.uri.queryParameters['book'])),
          tab('/station', (_) => const StationTab()),
          tab('/me', (_) => const MeTab()),
        ],
      ),
      page('/task/:id', id(TaskPage.new)),
      page('/project/:id', id(ProjectPage.new)),
      page('/project-edit', (_, s) => ProjectEditPage(id: s.uri.queryParameters['id'])),
      page('/goal/:id', id(GoalPage.new)),
      page('/goal-edit', (_, s) => GoalEditPage(id: s.uri.queryParameters['id'])),
      page('/habit/:id', id(HabitPage.new)),
      page('/habit-new', (_, _) => const HabitNewPage()),
      page(
        '/habit-edit',
        (_, s) => HabitEditPage(
          id: s.uri.queryParameters['id'],
          kit: s.uri.queryParameters['kit'],
          n: int.tryParse(s.uri.queryParameters['n'] ?? ''),
        ),
      ),
      page('/routine/:id', id(RoutinePage.new)),
      page('/routine-new', (_, _) => const RoutineNewPage()),
      page('/routine-edit', (_, s) => RoutineEditPage(id: s.uri.queryParameters['id'], template: s.uri.queryParameters['template'])),
      page('/player', (_, _) => const PlayerPage()),
      page('/sleep', (_, _) => const SleepPage()),
      page('/wake', (_, _) => const WakePage()),
      page('/books', (_, _) => const LibraryPage()),
      page('/book/:id', id(BookPage.new)),
      page('/sport', (_, _) => const SportPage()),
      page('/work', (_, _) => const WorkPage()),
      page('/notifications', (_, _) => const NotificationsPage()),
      page('/shop', (_, _) => const ShopPage()),
      page('/achievements', (_, _) => const AchievementsPage()),
      page('/arrange', (_, _) => const ArrangePage()),
      page('/screentime', (_, _) => const ScreenTimePage()),
      page('/pass', (_, s) => PassPage(s.uri.queryParameters['group'] ?? '')),
      page('/mission', (_, _) => const MissionPage()),
      page('/mission-tour', (_, _) => const MissionTourPage()),
      page('/welcome', (_, _) => const WelcomePage()),
      page('/review', (_, s) => ReviewPage(week: s.uri.queryParameters['week'])),
      page('/insights', (_, _) => const InsightsPage()),
      page('/settings', (_, _) => const SettingsPage()),
      page('/data', (_, _) => const DataPage()),
      page('/automations', (_, _) => const AutomationsPage()),
      page('/archive', (_, _) => const ArchivePage()),
      page('/launch', (_, _) => const LaunchPage()),
      page('/landing', (_, _) => const LandingPage()),
      if (kDebugMode) page('/dev', (_, _) => const DevPage()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
