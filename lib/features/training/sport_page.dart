import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/content/tools.dart';
import '../../domain/entities/entities.dart';
import '../../domain/time/day.dart';
import '../../platform/health.dart';
import '../settings/health_row.dart';
import '../tools/tool_menu.dart';

const workoutKinds = <String, IconData>{
  'run': LucideIcons.footprints,
  'walk': LucideIcons.mountain,
  'ride': LucideIcons.bike,
  'swim': LucideIcons.waves,
  'strength': LucideIcons.dumbbell,
  'yoga': LucideIcons.flower,
  'team': LucideIcons.volleyball,
  'workout': LucideIcons.activity,
};
String workoutName(String k) => switch (k) {
  'run' => tr('Run'),
  'walk' => tr('Walk'),
  'ride' => tr('Ride'),
  'swim' => tr('Swim'),
  'strength' => tr('Strength'),
  'yoga' => tr('Yoga and stretching'),
  'team' => tr('Ball sport'),
  'workout' => tr('Workout'),
  _ => k,
};

final stepsTodayProvider = FutureProvider.autoDispose((ref) async {
  if (!ref.watch(settingsProvider.select((s) => s.flag('healthOn')))) return null;
  final app = ref.watch(appProvider);
  return HealthImport.stepsToday(app.clock.at(ref.watch(todayProvider), 0));
});

class SportPage extends ConsumerWidget {
  const SportPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(workoutsProvider).value, today = ref.watch(todayProvider), s = ref.watch(settingsProvider);
    if (list == null) return AppPage(title: tr('Sport'), children: const [Skeleton(height: 180)]);
    final week = Day.weekStart(today), target = s.integer('sportTarget');
    final now = list.where((w) => w.logicalDay.compareTo(week) >= 0).toList();
    final minutes = now.fold<int>(0, (a, w) => a + w.minutes), steps = ref.watch(stepsTodayProvider).value;
    final weeks = [for (var i = 7; i >= 0; i--) Day.add(week, -7 * i)];
    return AppPage(
      title: tr('Sport'),
      actions: const [ToolMenu(ToolKey.sport)],
      bottom: Anchor(
        'sport.log',
        child: AppButton(tr('Log a workout'), icon: LucideIcons.plus, expand: true, onTap: () => logWorkout(context, ref)),
      ),
      children: [
        AppCard(
          child: Row(
            children: [
              ProgressRing(
                value: now.length / target,
                size: 112,
                stroke: 11,
                color: context.c.success,
                label: tr('{a} of {b} workouts this week', {'a': now.length, 'b': target}),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedNumber(now.length, style: context.t.number(32)),
                    Text(tr('of {n}', {'n': target}), style: context.t.caption),
                  ],
                ),
              ),
              const SizedBox(width: Space.xl),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      now.length >= target
                          ? tr('Weekly target reached')
                          : tr('{n, plural, one{# more this week} other{# more this week}}', {'n': target - now.length}),
                      style: context.t.section,
                    ),
                    const SizedBox(height: Space.xs),
                    Text(tr('{time} of movement', {'time': durationText(minutes)}), style: context.t.secondary),
                    if (steps != null) Text(tr('{n} steps today', {'n': plain(steps)}), style: context.t.secondary),
                    if (now.length > target + 2) Text(tr('Rest days count too.'), style: context.t.caption),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Space.md),
        RowGroup(
          children: [
            Anchor(
              'sport.target',
              child: ListRow(
                icon: LucideIcons.target,
                title: tr('Weekly target'),
                trailing: NumberStepper(
                  label: tr('Weekly target'),
                  value: target,
                  min: 1,
                  max: 14,
                  onChanged: (v) => ref.set('sportTarget', v),
                ),
              ),
            ),
            const HealthRow(),
          ],
        ),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: Space.xl),
            child: EmptyState(
              icon: LucideIcons.dumbbell,
              title: tr('No workouts yet'),
              body: tr('Log one by hand or import from Apple Health. The same workout never counts twice.'),
            ),
          )
        else ...[
          SectionHeader(tr('Minutes per week')),
          AppCard(
            child: BarChart(
              color: context.c.success,
              format: (v) => durationText(v.round()),
              data: [
                for (final w in weeks)
                  if (list.where((x) => Day.weekStart(x.logicalDay) == w).fold<int>(0, (a, x) => a + x.minutes) case final m)
                    BarDatum(
                      dayMini(w),
                      m.toDouble(),
                      highlight: w == week,
                      semantic: tr('Week of {day}: {time}', {'day': dayMini(w), 'time': durationText(m)}),
                    ),
              ],
            ),
          ),
          SectionHeader(tr('Recent')),
          RowGroup(
            children: [
              for (final w in list.take(25))
                ListRow(
                  icon: workoutKinds[w.kind] ?? LucideIcons.activity,
                  iconColor: context.c.successText,
                  title: workoutName(w.kind),
                  detail: [
                    dayName(w.logicalDay, today),
                    durationText(w.minutes),
                    if (w.source == DataSource.health) tr('from Health'),
                    if (w.notes.isNotEmpty) w.notes,
                  ].join('  ·  '),
                  trailing: AppIconButton(
                    LucideIcons.trash2,
                    size: 18,
                    label: tr('Delete this workout'),
                    onTap: () => ref.act('entity.delete', {'type': 'workout', 'id': w.id}),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

Future<void> logWorkout(BuildContext context, WidgetRef ref) {
  var kind = 'workout', minutes = 30, effort = 0, yesterday = false;
  final app = ref.app, notes = TextEditingController();
  return showAppSheet<void>(
    context,
    title: tr('Log a workout'),
    builder: (sheet) => StatefulBuilder(
      builder: (context, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              for (final e in workoutKinds.entries)
                AppChip(workoutName(e.key), icon: e.value, selected: kind == e.key, onTap: () => set(() => kind = e.key)),
            ],
          ),
          const SizedBox(height: Space.lg),
          RowGroup(
            children: [
              ListRow(
                title: tr('Duration'),
                trailing: NumberStepper(
                  label: tr('Duration'),
                  value: minutes,
                  step: 5,
                  min: 5,
                  max: 600,
                  format: (v) => durationText(v),
                  onChanged: (v) => set(() => minutes = v.toInt()),
                ),
              ),
              SwitchRow(title: tr('It was yesterday'), value: yesterday, onChanged: (v) => set(() => yesterday = v)),
            ],
          ),
          const SizedBox(height: Space.lg),
          Text(tr('Effort'), style: context.t.label),
          const SizedBox(height: Space.sm),
          Wrap(
            spacing: Space.xs,
            runSpacing: Space.xs,
            children: [
              for (final (i, t) in [tr('Easy'), tr('Light'), tr('Medium'), tr('Hard'), tr('All out')].indexed)
                AppChip(t, selected: effort == i + 1, onTap: () => set(() => effort = effort == i + 1 ? 0 : i + 1)),
            ],
          ),
          const SizedBox(height: Space.lg),
          AppField(controller: notes, hint: tr('Note, for example distance or exercises')),
          const SizedBox(height: Space.xl),
          Anchor(
            'sport.save',
            child: AppButton(
              tr('Save workout'),
              onTap: () async {
                final c = app.clock;
                final ok = await act(app, 'workout.log', {
                  'kind': kind,
                  'minutes': minutes,
                  if (effort > 0) 'effort': effort,
                  if (notes.text.trim().isNotEmpty) 'notes': notes.text.trim(),
                  if (yesterday) 'endedAt': c.now() - 86400000,
                });
                if (ok != null && sheet.mounted) Navigator.pop(sheet);
              },
            ),
          ),
        ],
      ),
    ),
  );
}
