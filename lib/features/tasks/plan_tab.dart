import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../goals/goals_view.dart';
import '../today/today_tab.dart' show ProfileButton;
import 'day_view.dart';
import 'task_row.dart';

enum PlanSection { inbox, days, goals }

final planSectionProvider = NotifierProvider<_Section, PlanSection>(_Section.new);

class _Section extends Notifier<PlanSection> {
  @override
  PlanSection build() => PlanSection.inbox;
  void go(PlanSection s) => state = s;
}

/// Inbox, upcoming days, projects and goals. The place for choosing, not for doing.
class PlanTab extends ConsumerStatefulWidget {
  const PlanTab({super.key, this.view});

  /// From an address like /plan?view=days.
  final String? view;
  @override
  ConsumerState<PlanTab> createState() => _PlanTabState();
}

class _PlanTabState extends ConsumerState<PlanTab> {
  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(PlanTab old) {
    super.didUpdateWidget(old);
    if (old.view != widget.view) _follow();
  }

  void _follow() {
    final to = PlanSection.values.asNameMap()[widget.view];
    if (to != null) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? ref.read(planSectionProvider.notifier).go(to) : null);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(planSectionProvider), inbox = ref.watch(inboxProvider).value?.length ?? 0;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(Space.lg, Space.md, Space.lg, Space.lg),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(header: true, child: Text(tr('Plan'), style: context.t.title)),
                  ),
                  const ProfileButton(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg),
              child: Anchor(
                'plan.tabs',
                child: SegmentedTabs<PlanSection>(
                  options: {
                    PlanSection.inbox: inbox == 0 ? tr('Inbox') : tr('Inbox {n}', {'n': inbox}),
                    PlanSection.days: tr('Days'),
                    PlanSection.goals: tr('Goals'),
                  },
                  value: s,
                  onChanged: ref.read(planSectionProvider.notifier).go,
                ),
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: Motion.of(context, Motion.standard),
                switchInCurve: Motion.curveOut,
                child: KeyedSubtree(
                  key: ValueKey(s),
                  child: switch (s) {
                    PlanSection.inbox => const InboxView(),
                    PlanSection.days => const DayView(),
                    PlanSection.goals => const GoalsView(),
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Written down and without a day. Tasks of a project wait in their project.
final inboxProvider = FutureProvider(
  (ref) => ref.listOf<Task>(
    'task',
    where: "status IN ('inbox','todo') AND scheduled_day IS NULL AND focus_day IS NULL AND project_id IS NULL",
    order: 'priority DESC, sort_order DESC',
  ),
);
final laterProvider = FutureProvider((ref) => ref.listOf<Task>('task', where: "status = 'someday'", order: 'sort_order DESC'));

class InboxView extends ConsumerStatefulWidget {
  const InboxView({super.key});
  @override
  ConsumerState<InboxView> createState() => _InboxViewState();
}

class _InboxViewState extends ConsumerState<InboxView> {
  var later = false;

  /// Long lists are lazy: thousands of rows stay smooth.
  static Widget _rows(List<Task> tasks) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: Space.lg),
    sliver: SliverAnimatedItems<Task>(items: tasks, idOf: (t) => t.id, builder: (_, t, _) => TaskRow(t, plan: true)),
  );
  static Widget _box(Widget w) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: Space.lg),
    sliver: SliverToBoxAdapter(child: w),
  );

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(inboxProvider).value, parked = ref.watch(laterProvider).value ?? const <Task>[];
    if (tasks == null) return const SizedBox();
    return CustomScrollView(
      slivers: [
        if (tasks.isEmpty)
          _box(
            EmptyState(
              icon: LucideIcons.inbox,
              title: tr('Your Inbox is empty'),
              body: tr('Whatever you write down with + waits here until you give it a day.'),
            ),
          )
        else ...[
          _box(
            Padding(
              padding: const EdgeInsets.only(bottom: Space.md),
              child: Text(tr('Not planned yet. Tap the calendar to give a task a day.'), style: context.t.secondary),
            ),
          ),
          _rows(tasks),
        ],
        if (parked.isNotEmpty) ...[
          _box(
            Padding(
              padding: const EdgeInsets.only(top: Space.xl),
              child: AppButton(
                later ? tr('Hide Later') : tr('Later: {n, plural, one{# task} other{# tasks}}', {'n': parked.length}),
                icon: later ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                kind: ButtonKind.ghost,
                onTap: () => setState(() => later = !later),
              ),
            ),
          ),
          if (later) _rows(parked),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 120)),
      ],
    );
  }
}

/// Opens one part of Plan from anywhere.
void openPlan(BuildContext context, PlanSection s) => context.go('/plan?view=${s.name}');
