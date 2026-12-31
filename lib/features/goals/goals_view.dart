import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../data/read/views.dart';
import '../../domain/entities/entities.dart';
import '../../domain/goals/pace.dart';

String paceText(PaceStatus s) => switch (s) {
  PaceStatus.ahead => tr('Ahead'),
  PaceStatus.onPace => tr('On pace'),
  PaceStatus.behind => tr('Behind'),
  PaceStatus.noDeadline => tr('No deadline'),
  PaceStatus.reached => tr('Reached'),
};
Color paceColor(BuildContext context, PaceStatus s) => switch (s) {
  PaceStatus.behind => context.c.warningText,
  PaceStatus.noDeadline => context.c.textMuted,
  _ => context.c.successText,
};
IconData paceIcon(PaceStatus s) => switch (s) {
  PaceStatus.ahead => LucideIcons.trendingUp,
  PaceStatus.onPace => LucideIcons.arrowRight,
  PaceStatus.behind => LucideIcons.trendingDown,
  PaceStatus.noDeadline => LucideIcons.infinity,
  PaceStatus.reached => LucideIcons.flag,
};

class GoalsView extends ConsumerWidget {
  const GoalsView({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(goalsProvider).value;
    if (goals == null) return const SizedBox();
    final active = goals.where((g) => g.goal.status == GoalStatus.active).toList();
    final rest = goals.where((g) => g.goal.status != GoalStatus.active).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, 120),
      children: [
        if (goals.isEmpty)
          EmptyState(
            icon: LucideIcons.flag,
            title: tr('Where do you want to be?'),
            body: tr('A goal gives your tasks and habits a direction. One is enough to begin.'),
            action: tr('Set a goal'),
            onAction: () => context.push('/goal-edit'),
          )
        else ...[
          Anchor(
            'goals.list',
            child: AnimatedItems<GoalView>(
              items: active,
              idOf: (g) => g.goal.id,
              builder: (_, g, _) => Padding(
                padding: const EdgeInsets.only(bottom: Space.md),
                child: GoalCard(g),
              ),
            ),
          ),
          if (active.length > 3)
            Notice(
              tr('You have {n} active goals. With three or fewer, each one moves faster. Pausing one keeps everything in it.', {
                'n': active.length,
              }),
            ),
          const SizedBox(height: Space.sm),
          AppButton(tr('Set a goal'), icon: LucideIcons.plus, kind: ButtonKind.tonal, onTap: () => context.push('/goal-edit')),
          if (rest.isNotEmpty) ...[
            SectionHeader(tr('Resting and reached')),
            RowGroup(
              children: [
                for (final g in rest)
                  ListRow(
                    icon: g.goal.status == GoalStatus.done ? LucideIcons.flag : LucideIcons.pause,
                    title: g.goal.title,
                    detail: switch (g.goal.status) {
                      GoalStatus.done => tr('Reached'),
                      GoalStatus.paused => tr('Paused'),
                      _ => tr('Let go'),
                    },
                    chevron: true,
                    onTap: () => context.push('/goal/${g.goal.id}'),
                  ),
              ],
            ),
          ],
        ],
        const _Projects(),
      ],
    );
  }
}

final _openByProject = FutureProvider((ref) async {
  ref.watch(revProvider('task'));
  return {
    for (final r
        in await ref
            .watch(appProvider)
            .store
            .rows(
              "SELECT project_id p, COUNT(*) n FROM tasks WHERE status IN ('todo','inbox') AND project_id IS NOT NULL AND deleted_at IS NULL GROUP BY project_id",
            ))
      r['p']! as String: (r['n']! as num).toInt(),
  };
});

class _Projects extends ConsumerWidget {
  const _Projects();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(projectsProvider).value ?? const <Project>[],
        open = ref.watch(_openByProject).value ?? const <String, int>{};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(tr('Projects'), action: tr('New project'), onAction: () => context.push('/project-edit')),
        if (projects.isEmpty)
          Text(tr('A project holds the tasks that lead to one result.'), style: context.t.secondary)
        else
          RowGroup(
            children: [
              for (final p in projects)
                ListRow(
                  icon: LucideIcons.folder,
                  iconColor: areaColor(context, p.color),
                  title: p.title,
                  detail: [
                    if (p.status != ProjectStatus.active) p.status == ProjectStatus.done ? tr('Finished') : tr('Paused'),
                    tr('{n, plural, =0{no open tasks} one{# open task} other{# open tasks}}', {'n': open[p.id] ?? 0}),
                  ].join('  ·  '),
                  chevron: true,
                  onTap: () => context.push('/project/${p.id}'),
                ),
            ],
          ),
      ],
    );
  }
}

class GoalCard extends ConsumerWidget {
  const GoalCard(this.g, {super.key});
  final GoalView g;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final area = ref.watch(areaMapProvider)[g.goal.areaId], p = g.pace;
    return AppCard(
      onTap: () => context.push('/goal/${g.goal.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(g.goal.title, style: context.t.section)),
              const SizedBox(width: Space.sm),
              Icon(paceIcon(p.status), size: 16, color: paceColor(context, p.status)),
              const SizedBox(width: Space.xs),
              Text(paceText(p.status), style: context.t.label.copyWith(color: paceColor(context, p.status))),
            ],
          ),
          const SizedBox(height: Space.md),
          ProgressLine(
            value: p.progress,
            marker: g.goal.deadline == null ? null : p.expected,
            color: area == null ? context.c.primary : areaColor(context, area.color),
            label: tr('Progress'),
          ),
          const SizedBox(height: Space.sm),
          Text(
            [
              '${(p.progress * 100).round()}%',
              if (g.milestones.isNotEmpty)
                tr('{a} of {b} milestones', {'a': g.milestones.where((m) => m.doneAt != null).length, 'b': g.milestones.length}),
              if (g.goal.deadline != null) tr('until {day}', {'day': dayMini(g.goal.deadline!)}),
              ?area?.name,
            ].join('  ·  '),
            style: context.t.caption,
          ),
        ],
      ),
    );
  }
}

class AreasCard extends ConsumerWidget {
  const AreasCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final areas = ref.watch(areasProvider).value ?? const <Area>[];
    return Wrap(
      spacing: Space.sm,
      runSpacing: Space.sm,
      children: [
        for (final a in areas)
          AppChip(
            a.name,
            icon: iconOf(a.icon),
            color: areaColor(context, a.color),
            onTap: () => editArea(context, area: a),
          ),
        AppChip(tr('Add area'), icon: LucideIcons.plus, onTap: () => editArea(context)),
      ],
    );
  }
}

Future<void> editArea(BuildContext context, {Area? area}) =>
    showAppSheet<void>(context, title: area == null ? tr('New area') : tr('Edit area'), builder: (_) => _AreaForm(area));

class ColorPicker extends StatelessWidget {
  const ColorPicker({super.key, required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => Wrap(
    children: [
      for (var i = 1; i <= 8; i++)
        Pressable(
          semanticLabel: tr('Colour {n}', {'n': i}),
          selected: i == value,
          onTap: () => onChanged(i),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: AnimatedContainer(
                duration: Motion.of(context, Motion.quick),
                width: i == value ? 34 : 28,
                height: i == value ? 34 : 28,
                decoration: BoxDecoration(
                  color: areaColor(context, i),
                  shape: BoxShape.circle,
                  border: Border.all(color: i == value ? context.c.text : areaColor(context, i), width: 2.5),
                ),
                child: i == value ? Icon(LucideIcons.check, size: 16, color: context.c.onPrimary) : null,
              ),
            ),
          ),
        ),
    ],
  );
}

class _AreaForm extends ConsumerStatefulWidget {
  const _AreaForm(this.area);
  final Area? area;
  @override
  ConsumerState<_AreaForm> createState() => _AreaFormState();
}

class _AreaFormState extends ConsumerState<_AreaForm> {
  late final name = TextEditingController(text: widget.area?.name ?? '');
  late var color = widget.area?.color ?? 1, icon = widget.area?.icon ?? 'circle';
  late ModuleKey? module = widget.area?.module;
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppField(controller: name, autofocus: widget.area == null, hint: tr('Work, Health, Family'), onChanged: (_) => setState(() {})),
      const SizedBox(height: Space.lg),
      ColorPicker(value: color, onChanged: (v) => setState(() => color = v)),
      const SizedBox(height: Space.md),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        children: [
          for (final k in const [
            'briefcase',
            'heart',
            'book',
            'house',
            'users',
            'brain',
            'wallet',
            'palette',
            'leaf',
            'graduation',
            'star',
            'circle',
          ])
            AppIconButton(
              iconOf(k),
              label: k,
              filled: icon == k,
              color: icon == k ? context.c.primaryText : context.c.textMuted,
              onTap: () => setState(() => icon = k),
            ),
        ],
      ),
      const SizedBox(height: Space.md),
      SwitchRow(
        title: tr('This is work'),
        detail: tr('Auto-plan keeps its tasks inside your work hours'),
        value: module == ModuleKey.workDeck,
        onChanged: (v) => setState(() => module = v ? ModuleKey.workDeck : null),
      ),
      const SizedBox(height: Space.lg),
      Row(
        children: [
          if (widget.area != null) ...[
            Expanded(
              child: AppButton(
                tr('Delete'),
                kind: ButtonKind.danger,
                onTap: () {
                  Navigator.pop(context);
                  ref.act('entity.delete', {'type': 'area', 'id': widget.area!.id});
                },
              ),
            ),
            const SizedBox(width: Space.sm),
          ],
          Expanded(
            child: AppButton(
              tr('Save'),
              onTap: name.text.trim().isEmpty
                  ? null
                  : () async {
                      final nav = Navigator.of(context);
                      final data = {'name': name.text.trim(), 'color': color, 'icon': icon, 'module': module?.name};
                      final r = widget.area == null
                          ? await ref.act('entity.create', {'type': 'area', 'data': data})
                          : await ref.patch(widget.area!, data);
                      if (r != null) nav.pop();
                    },
            ),
          ),
        ],
      ),
    ],
  );
}
