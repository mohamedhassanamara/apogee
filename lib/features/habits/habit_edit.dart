import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../app/services.dart';
import '../../core/ui.dart';
import '../../domain/content/templates.dart';
import '../../domain/entities/entities.dart';
import '../../domain/time/day.dart';
import '../goals/goals_view.dart' show ColorPicker;
import '../tasks/pickers.dart';

/// Kits first, a blank habit second. One tap adds, details can wait.
class HabitNewPage extends ConsumerWidget {
  const HabitNewPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => AppPage(
    title: tr('Choose a habit'),
    subtitle: tr('Every habit has a minimum version for hard days.'),
    bottom: AppButton(
      tr('Create my own'),
      icon: LucideIcons.pencil,
      kind: ButtonKind.tonal,
      expand: true,
      onTap: () => context.pushReplacement('/habit-edit'),
    ),
    children: [
      for (final (n, k) in habitKits.indexed) ...[
        SectionHeader(trMsg(k.title)),
        Anchor(
          n == 0 ? 'habit.ideas' : '',
          child: RowGroup(
            children: [
              for (final (i, t) in k.habits.indexed)
                ListRow(
                  icon: iconOf(t.icon),
                  iconColor: areaColor(context, t.color),
                  title: trMsg(t.title),
                  detail: _detail(t),
                  chevron: true,
                  onTap: () => context.pushReplacement('/habit-edit?kit=${k.key}&n=$i'),
                ),
            ],
          ),
        ),
      ],
    ],
  );

  static String _detail(HabitTemplate t) => [
    if (t.type == HabitType.count || t.type == HabitType.duration) '${plain(t.target)} ${trMsg(t.unit)}',
    trMsg(t.cue),
  ].where((s) => s.isNotEmpty).join('  ·  ');
}

class HabitEditPage extends ConsumerStatefulWidget {
  const HabitEditPage({super.key, this.id, this.kit, this.n});
  final String? id, kit;
  final int? n;
  @override
  ConsumerState<HabitEditPage> createState() => _HabitEditPageState();
}

class _HabitEditPageState extends ConsumerState<HabitEditPage> {
  final title = TextEditingController(),
      cue = TextEditingController(),
      identity = TextEditingController(),
      unit = TextEditingController(),
      minLabel = TextEditingController();
  final target = TextEditingController(text: '1'), minimum = TextEditingController(text: '1');
  Habit? old;
  var type = HabitType.yesNo, schedule = HabitSchedule.daily, source = HabitSource.manual;
  var days = <int>[1, 2, 3, 4, 5], perWeek = 3, color = 3, icon = 'sprout';
  int? reminder;
  String? goal, area;

  @override
  void initState() {
    super.initState();
    old = ref.read(habitsProvider).value?.where((h) => h.id == widget.id).firstOrNull;
    final t = habitKits.where((k) => k.key == widget.kit).firstOrNull?.habits[widget.n ?? 0];
    final j = old?.toJson() ?? t?.toData(trMsg);
    if (j == null) return;
    title.text = j['title']! as String;
    cue.text = j['cue']! as String;
    unit.text = j['unit']! as String;
    minLabel.text = j['minLabel']! as String;
    target.text = _n(j['target']! as num);
    minimum.text = _n(j['minTarget']! as num);
    type = HabitType.values.byName(j['type']! as String);
    schedule = HabitSchedule.values.byName(j['schedule']! as String);
    source = HabitSource.values.byName(j['source']! as String);
    if ((j['days']! as List).isNotEmpty) days = (j['days']! as List).cast<int>().toList();
    perWeek = j['perWeek']! as int;
    color = j['color']! as int;
    icon = j['icon']! as String;
    identity.text = old?.identity ?? '';
    reminder = old?.reminderMin;
    goal = old?.goalId;
    area = old?.areaId;
  }

  static String _n(num v) => v == v.roundToDouble() ? '${v.round()}' : '$v';
  double? _p(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '.'));

  @override
  void dispose() {
    for (final c in [title, cue, identity, unit, minLabel, target, minimum]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get measured => type == HabitType.count || type == HabitType.duration;

  Future<void> save() async {
    final t = measured ? _p(target) : 1.0, m = measured ? _p(minimum) : 1.0;
    if (t == null || m == null) return toastError(tr('Please enter a number'));
    final router = GoRouter.of(context);
    final data = {
      'title': title.text.trim(),
      'cue': cue.text.trim(),
      'identity': identity.text.trim().isEmpty ? null : identity.text.trim(),
      'unit': type == HabitType.duration ? tr('min') : unit.text.trim(),
      'minLabel': minLabel.text.trim(), //
      'type': type.name,
      'schedule': schedule.name,
      'days': schedule == HabitSchedule.days ? days : <int>[],
      'perWeek': perWeek,
      'target': t,
      'minTarget': m,
      'color': color, 'icon': icon, 'source': source.name, 'reminderMin': reminder, 'goalId': goal, 'areaId': area,
    };
    final r = old == null
        ? await ref.act('habit.create', {'data': data..removeWhere((_, v) => v == null)})
        : await ref.act('habit.update', {'id': old!.id, 'patch': data});
    if (r == null) return;
    if (reminder != null && reminder != old?.reminderMin && mounted) {
      await ensureNotifications(context, ref, why: tr('Apogee can remind you of this habit.'));
    }
    router.pop();
  }

  @override
  Widget build(BuildContext context) {
    final goals = ref.watch(goalsProvider).value ?? const [];
    return AppPage(
      title: old == null ? tr('New habit') : tr('Edit habit'),
      bottom: Anchor(
        'habit.save',
        child: AppButton(old == null ? tr('Add habit') : tr('Save'), expand: true, onTap: title.text.trim().isEmpty ? null : save),
      ),
      children: [
        AppField(
          controller: title,
          label: tr('Habit'),
          hint: tr('Read before bed'),
          autofocus: old == null && widget.kit == null,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: Space.md),
        AppField(controller: cue, label: tr('When exactly?'), hint: tr('after coffee')),
        const SizedBox(height: Space.md),
        Anchor(
          'habit.identity',
          child: AppField(controller: identity, label: tr('Who does it make you?'), hint: tr('I am a reader'), maxLength: 80),
        ),
        SectionHeader(tr('How do you count it?')),
        SegmentedTabs<HabitType>(
          options: {
            HabitType.yesNo: tr('Yes / no'),
            HabitType.count: tr('Amount'),
            HabitType.duration: tr('Time'),
            HabitType.avoid: tr('Avoid'),
          },
          value: type,
          onChanged: (v) => setState(() => type = v),
        ),
        const SizedBox(height: Space.md),
        AnimatedSize(
          duration: Motion.of(context, Motion.standard),
          alignment: Alignment.topCenter,
          child: measured
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: AppField(
                        controller: target,
                        label: tr('Target'),
                        decimal: true,
                        suffix: type == HabitType.duration ? tr('min') : null,
                      ),
                    ),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: AppField(
                        controller: minimum,
                        label: tr('Minimum'),
                        decimal: true,
                        suffix: type == HabitType.duration ? tr('min') : null,
                      ),
                    ),
                    if (type == HabitType.count) ...[
                      const SizedBox(width: Space.sm),
                      Expanded(
                        child: AppField(controller: unit, label: tr('Unit'), hint: tr('pages')),
                      ),
                    ],
                  ],
                )
              : (type == HabitType.avoid
                    ? Text(tr('Mark the day when you stayed away from it. A slip is just an empty day.'), style: context.t.secondary)
                    : AppField(controller: minLabel, label: tr('Minimum version'), hint: tr('Put on running shoes'))),
        ),
        SectionHeader(tr('How often?')),
        SegmentedTabs<HabitSchedule>(
          options: {HabitSchedule.daily: tr('Daily'), HabitSchedule.days: tr('Days'), HabitSchedule.perWeek: tr('Per week')},
          value: schedule,
          onChanged: (v) => setState(() => schedule = v),
        ),
        const SizedBox(height: Space.md),
        AnimatedSize(
          duration: Motion.of(context, Motion.standard),
          alignment: Alignment.topCenter,
          child: switch (schedule) {
            HabitSchedule.daily => const SizedBox(width: double.infinity),
            HabitSchedule.days => WeekdayPicker(value: days, onChanged: (v) => setState(() => days = v)),
            HabitSchedule.perWeek => Center(
              child: NumberStepper(
                value: perWeek,
                min: 1,
                max: 7,
                label: tr('Times a week'),
                format: (v) => tr('{n, plural, one{# time a week} other{# times a week}}', {'n': v.round()}),
                onChanged: (v) => setState(() => perWeek = v.round()),
              ),
            ),
          },
        ),
        SectionHeader(tr('Look')),
        ColorPicker(value: color, onChanged: (v) => setState(() => color = v)),
        const SizedBox(height: Space.sm),
        Wrap(
          children: [
            for (final k in const [
              'sprout',
              'dumbbell',
              'footprints',
              'book',
              'droplet',
              'leaf',
              'moon',
              'sun',
              'pencil',
              'brain',
              'house',
              'utensils',
              'music',
              'smile',
              'phoneOff',
              'star',
            ])
              AppIconButton(
                iconOf(k),
                label: k,
                filled: icon == k,
                color: icon == k ? areaColor(context, color) : context.c.textMuted,
                onTap: () => setState(() => icon = k),
              ),
          ],
        ),
        SectionHeader(tr('Extras')),
        RowGroup(
          children: [
            ListRow(
              icon: LucideIcons.bell,
              title: reminder == null ? tr('No reminder') : tr('Reminder at {time}', {'time': hhmm(reminder!)}),
              trailing: reminder == null
                  ? null
                  : AppIconButton(LucideIcons.x, size: 18, label: tr('Remove reminder'), onTap: () => setState(() => reminder = null)),
              onTap: () async {
                final v = await pickTime(context, title: tr('Remind me at'), initial: reminder ?? 20 * 60);
                if (v != null) setState(() => reminder = v);
              },
            ),
            ListRow(
              icon: LucideIcons.link,
              title: sourceText(source),
              detail: tr('How it gets completed'),
              chevron: true,
              onTap: () async {
                final v = await pickOne<HabitSource>(
                  context,
                  title: tr('Complete it automatically?'),
                  value: source,
                  options: [
                    for (final s in HabitSource.values)
                      if (s != HabitSource.sleep) (s, sourceText(s), null, null),
                  ],
                );
                if (v?.value != null) setState(() => source = v!.value!);
              },
            ),
            ListRow(
              icon: LucideIcons.flag,
              title: goals.where((g) => g.goal.id == goal).firstOrNull?.goal.title ?? tr('No goal'),
              detail: tr('Goal'),
              chevron: true,
              onTap: () async {
                final v = await pickOne<String>(
                  context,
                  title: tr('Goal'),
                  value: goal,
                  none: tr('No goal'),
                  options: [
                    for (final g in goals)
                      if (g.goal.status == GoalStatus.active) (g.goal.id, g.goal.title, LucideIcons.flag, null),
                  ],
                );
                if (v != null) setState(() => goal = v.value);
              },
            ),
          ],
        ),
      ],
    );
  }
}

String sourceText(HabitSource s) => switch (s) {
  HabitSource.manual => tr('I check it off myself'),
  HabitSource.workout => tr('Counts logged workouts'),
  HabitSource.reading => tr('Counts logged reading'),
  HabitSource.focus => tr('Counts focus time'),
  HabitSource.work => tr('Counts work sessions'),
  HabitSource.sleep => tr('Counts sleep'),
};
