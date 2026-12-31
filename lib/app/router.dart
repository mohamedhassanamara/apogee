import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/dev/dev_page.dart';
import '../features/game/achievements_page.dart';
import '../features/game/arrange_page.dart';
import '../features/game/shop_page.dart';
import '../features/game/station_page.dart';
import '../features/goals/goal_page.dart';
import '../features/goals/project_page.dart';
import '../features/habits/habit_edit.dart';
import '../features/habits/habit_page.dart';
import '../features/habits/habits_view.dart';
import '../features/routines/player_page.dart';
import '../features/routines/routine_pages.dart';
import '../features/screentime/pass_page.dart';
import '../features/screentime/screentime_page.dart';
import '../features/settings/profile_page.dart';
import '../features/tasks/plan_tab.dart';
import '../features/tasks/task_page.dart';
import '../features/plan/changed_page.dart';
import '../features/plan/how_page.dart';
import '../features/plan/my_plan_page.dart';
import '../features/progress/progress_tab.dart';
import '../features/session/session_page.dart';
import '../features/today/choose_page.dart';
import '../features/today/close_page.dart';
import '../features/today/overwhelmed_page.dart';
import '../features/today/today_tab.dart';
import '../features/tools/tools_page.dart';
import '../features/insights/insights_page.dart';
import '../features/learn/learn_page.dart';
import '../features/learn/offer.dart';
import '../features/learn/tutorial_page.dart';
import '../features/mission/mission_page.dart';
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
import '../core/ui.dart';
import 'providers.dart';
import 'shell.dart';

/// One navigator per container, so a tutorial can run the same pages next to the real app.
final rootKeyProvider = Provider((_) => GlobalKey<NavigatorState>(debugLabel: 'root'));

/// The three places of the app.
const tabPaths = {'/today', '/plan', '/progress'};

/// Addresses of the old structure. Reminders and widgets that were set before still use them.
const movedPaths = {'/launch': '/choose', '/landing': '/close'};

/// Pages that reach outside the app or change how it works. A tutorial never opens them.
const notInPractice = {'/me', '/settings', '/advanced', '/data', '/notifications', '/automations', '/archive', '/learn', '/tools'};

final routerProvider = Provider<GoRouter>((ref) {
  final rootKey = ref.watch(rootKeyProvider);
  Widget Function(BuildContext, GoRouterState) id(Widget Function(String) f) =>
      (_, s) => f(s.pathParameters['id']!);
  GoRoute page(String path, Widget Function(BuildContext, GoRouterState) b) => GoRoute(
    path: path,
    parentNavigatorKey: rootKey,
    builder: (c, s) => TutorialOffer(path.replaceAll('/:id', ''), child: b(c, s)),
  );
  StatefulShellBranch tab(String path, Widget Function(GoRouterState) b) => StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (_, s) => b(s))],
  );
  final app = ref.watch(appProvider), practice = ref.watch(practiceProvider);
  // The welcome comes first, also after everything was deleted, from here or from the laptop.
  final entry = ValueNotifier(app.settings.current.flag('onboarded'));
  ref
    ..listen(settingsProvider, (_, s) => entry.value = s.flag('onboarded'))
    ..onDispose(entry.dispose);
  final router = GoRouter(
    refreshListenable: entry,
    redirect: (_, s) {
      if (!app.settings.current.flag('onboarded') && s.uri.path != '/welcome') return '/welcome';
      if (practice && notInPractice.contains(s.uri.path)) {
        toast(tr('This is not part of the practice.'));
        return '/today';
      }
      return movedPaths[s.uri.path];
    },
    navigatorKey: rootKey,
    initialLocation: '/today',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell),
        branches: [
          tab('/today', (_) => const TodayTab()),
          tab('/plan', (s) => PlanTab(view: s.uri.queryParameters['view'])),
          tab('/progress', (_) => const ProgressTab()),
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
      page('/sleep', (_, s) => SleepPage(log: s.uri.queryParameters['log'] != null)),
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
      page('/welcome', (_, _) => const WelcomePage()),
      page('/review', (_, s) => ReviewPage(week: s.uri.queryParameters['week'])),
      page('/insights', (_, _) => const InsightsPage()),
      page('/settings', (_, _) => const SettingsPage()),
      page('/advanced', (_, _) => const AdvancedPage()),
      page('/data', (_, _) => const DataPage()),
      page('/automations', (_, _) => const AutomationsPage()),
      page('/archive', (_, _) => const ArchivePage()),
      page('/focus', (_, s) => SessionPage(taskId: s.uri.queryParameters['task'], bookId: s.uri.queryParameters['book'])),
      page('/choose', (_, _) => const ChoosePage()),
      page('/close', (_, _) => const ClosePage()),
      page('/overwhelmed', (_, _) => const OverwhelmedPage()),
      page('/station', (_, _) => const StationPage()),
      page('/me', (_, _) => const ProfilePage()),
      page('/my-plan', (_, _) => const MyPlanPage()),
      page('/learn', (_, _) => const LearnPage()),
      page('/learn/:id', (_, s) => TutorialPage(s.pathParameters['id']!, go: s.uri.queryParameters['go'] != null)),
      page('/how', (_, _) => const HowPage()),
      page('/changed', (_, _) => const ChangedPage()),
      page('/tools', (_, _) => const ToolsPage()),
      page('/tool/:id', id(ToolPage.new)),
      page('/habits', (_, _) => const HabitsPage()),
      page('/routines', (_, _) => const RoutinesPage()),
      for (final m in movedPaths.entries) page(m.key, (_, _) => const SizedBox()),
      if (kDebugMode) page('/dev', (_, _) => const DevPage()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
