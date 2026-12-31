import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../app/services.dart';
import '../../core/ui.dart';
import '../../domain/content/tools.dart';
import '../../domain/entities/entities.dart';
import '../../domain/sleep/sleep.dart';
import '../../domain/time/day.dart';
import '../../platform/alarms.dart';
import '../../platform/device.dart';
import '../settings/health_row.dart';
import '../tools/tool_menu.dart';
import '../today/ritual.dart' show instantAt;
import 'nights_chart.dart';

class SleepPage extends ConsumerStatefulWidget {
  const SleepPage({super.key, this.log = false});

  /// Asks about last night right away.
  final bool log;
  @override
  ConsumerState<SleepPage> createState() => _SleepPageState();
}

class _SleepPageState extends ConsumerState<SleepPage> {
  @override
  void initState() {
    super.initState();
    if (!widget.log) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await (ref.read(sleepPlanProvider.future), ref.read(sleepLogsProvider.future)).wait;
      if (mounted) unawaited(editNight(context, ref, ref.read(todayProvider)));
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(sleepPlanProvider).value, logs = ref.watch(sleepLogsProvider).value;
    if (p == null || logs == null) return AppPage(title: tr('Sleep'), children: const [Skeleton(height: 200)]);
    final settings = ref.watch(settingsProvider), age = settings.age, today = ref.watch(todayProvider), clock = ref.app.clock;
    final night = SleepEngine.nightFor(p, Day.add(today, 1), age), stats = ref.watch(sleepStatsProvider).value;
    final shifting = SleepEngine.isShifting(p, today) || SleepEngine.isShifting(p, Day.add(today, 1));
    Future<void> save(Map<String, Object?> d) => ref.act('sleep.plan', {'data': d}, true);
    Future<void> time(String title, int now, String key) async {
      final v = await pickTime(context, title: title, initial: now);
      if (v != null) await save({key: v});
    }

    int off(int ms, String day) => (ms - clock.at(day, 0)) ~/ 60000;
    final byDay = {for (final l in logs) l.logicalDay: l};
    final poor =
        !settings.flag('sleepHintShown') &&
        SleepStats.persistentlyPoor([for (final l in logs.take(14)) SleepNight(l.logicalDay, 0, 0, l.asleepMin, l.quality)]);
    final warning = SleepEngine.freeDayWarning(p);
    return AppPage(
      title: tr('Sleep'),
      actions: const [ToolMenu(ToolKey.sleep)],
      bottomPadding: Space.xxxl,
      children: [
        AppCard(
          color: context.c.calmSoft,
          borderColor: context.c.calmSoft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr('Tonight'), style: context.t.label.copyWith(color: context.c.calmText)),
              const SizedBox(height: Space.sm),
              FittedBox(
                child: Row(
                  children: [
                    AnimatedNumber(night.bedMin, format: (v) => hhmm(v.round() % 1440), style: context.t.number(44)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Space.md),
                      child: Icon(LucideIcons.arrowRight, color: context.c.calmText),
                    ),
                    AnimatedNumber(night.wakeMin, format: (v) => hhmm(v.round() % 1440), style: context.t.number(44)),
                  ],
                ),
              ),
              const SizedBox(height: Space.xs),
              Text(
                tr('{time} of sleep. Start winding down at {start}.', {
                  'time': durationText(night.targetMin),
                  'start': hhmm(night.windDownMin),
                }),
                style: context.t.secondary,
              ),
            ],
          ),
        ),
        if (poor) ...[
          const SizedBox(height: Space.md),
          Notice(
            tr('Many of your recent nights felt poor. If that goes on, a doctor can help you find out why.'),
            icon: LucideIcons.heart,
            action: tr('Got it'),
            onAction: () => ref.set('sleepHintShown', true),
          ),
        ],
        if (shifting) ...[const SizedBox(height: Space.md), _ShiftCard(p, today)],
        SectionHeader(tr('When you get up')),
        RowGroup(
          children: [
            Anchor(
              'sleep.wake',
              child: ListRow(
                icon: LucideIcons.sun,
                title: tr('Wake up'),
                detail: shifting ? tr('Goal of the running shift') : tr('On workdays'),
                trailing: _Value(hhmm(p.wakeMin)),
                onTap: shifting ? null : () => _wake(context, ref, p),
              ),
            ),
            ListRow(
              icon: LucideIcons.coffee,
              title: tr('Wake up on free days'),
              detail: p.freeDays.isEmpty ? tr('No free days chosen') : p.freeDays.map(weekdayName).join(', '),
              trailing: _Value(hhmm(p.freeWakeMin)),
              onTap: () => time(tr('Wake up on free days'), p.freeWakeMin, 'freeWakeMin'),
            ),
          ],
        ),
        if (warning != null) ...[
          const SizedBox(height: Space.md),
          Notice(trMsg(warning), icon: LucideIcons.scale, tone: NoticeTone.warning),
        ],
        const SizedBox(height: Space.md),
        const Anchor('sleep.alarm', child: AlarmSection()),
        Anchor(
          'sleep.nights',
          child: SectionHeader(tr('Last 14 nights'), action: tr('Log a night'), onAction: () => editNight(context, ref, today)),
        ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NightsChart([
                for (final d in Day.range(Day.add(today, -13), today))
                  if (SleepEngine.nightFor(p, d, age) case final n)
                    NightBar(
                      d,
                      from: byDay[d] == null ? null : off(byDay[d]!.bedAt, d),
                      to: byDay[d] == null ? null : off(byDay[d]!.wakeAt, d),
                      planFrom: n.bedOffset,
                      planTo: n.wakeMin,
                    ),
              ], onTap: (d) => editNight(context, ref, d)),
              const SizedBox(height: Space.md),
              Text(tr('Shaded: your current plan. Tap a night to correct it.'), style: context.t.caption),
            ],
          ),
        ),
        if (stats != null) ...[
          const SizedBox(height: Space.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: StatTile(label: tr('Average'), value: stats.averageMin, format: (v) => durationText(v.round())),
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: stats.consistency == null
                    ? StatTile(label: tr('Regularity'), value: 0, format: (_) => '–', detail: tr('after 5 nights'))
                    : StatTile(label: tr('Regularity'), value: stats.consistency!, format: (v) => '${v.round()}%'),
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: StatTile(
                  label: tr('Shortfall'),
                  value: stats.shortfallMin,
                  format: (v) => v < 1 ? tr('none') : durationText(v.round()),
                  detail: tr('{n, plural, one{# night} other{# nights}}', {'n': stats.nights}),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: Space.md),
        MoreFold(
          children: [
            RowGroup(
              children: [
                const HealthRow(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Space.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(tr('Free days'), style: context.t.label),
                      const SizedBox(height: Space.sm),
                      WeekdayPicker(value: p.freeDays, onChanged: (v) => save({'freeDays': v})),
                    ],
                  ),
                ),
                ListRow(
                  title: tr('Sleep per night'),
                  detail: tr('At least {time} for your age', {'time': durationText(minimumSleepMin(age))}),
                  trailing: NumberStepper(
                    label: tr('Sleep per night'),
                    value: night.targetMin,
                    step: 15,
                    min: minimumSleepMin(age),
                    max: 660,
                    format: (v) => durationText(v),
                    onChanged: (v) => save({'targetMin': v}),
                  ),
                ),
                ListRow(
                  title: tr('Time to slow down before bed'),
                  trailing: NumberStepper(
                    label: tr('Time to slow down before bed'),
                    value: p.windDownMin,
                    step: 5,
                    max: 180,
                    format: (v) => durationText(v),
                    onChanged: (v) => save({'windDownMin': v}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.md),
          ],
        ),
        const SizedBox(height: Space.lg),
        Text(
          tr('Apogee helps you keep regular hours. It does not diagnose anything and does not replace medical advice.'),
          style: context.t.caption,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /// A big change is offered as a gentle shift first.
  Future<void> _wake(BuildContext context, WidgetRef ref, SleepPlan p) async {
    final app = ref.app;
    final v = await pickTime(context, title: tr('Wake up'), initial: p.wakeMin);
    if (v == null || v == p.wakeMin || !context.mounted) return;
    if (clockDelta(p.wakeMin, v).abs() < 30) {
      await act(app, 'sleep.plan', {
        'data': {'wakeMin': v},
      }, true);
      return;
    }
    final days = SleepEngine.shiftDays(p.wakeMin, v);
    await showAppSheet<void>(
      context,
      title: tr('Move slowly or at once?'),
      builder: (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            tr('Your body follows best in steps of 15 minutes every two days. From {a} to {b} takes {n} days.', {
              'a': hhmm(p.wakeMin),
              'b': hhmm(v),
              'n': days,
            }),
            style: context.t.secondary,
          ),
          const SizedBox(height: Space.lg),
          AppButton(
            tr('Shift step by step'),
            icon: LucideIcons.footprints,
            onTap: () {
              Navigator.pop(sheet);
              act(app, 'sleep.shift', {'toMin': v});
            },
          ),
          const SizedBox(height: Space.sm),
          AppButton(
            tr('Change it tonight'),
            kind: ButtonKind.tonal,
            onTap: () {
              Navigator.pop(sheet);
              act(app, 'sleep.plan', {
                'data': {'wakeMin': v},
              });
            },
          ),
        ],
      ),
    );
  }
}

class _Value extends StatelessWidget {
  const _Value(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(text, style: context.t.number(18));
}

class _ShiftCard extends ConsumerWidget {
  const _ShiftCard(this.p, this.today);
  final SleepPlan p;
  final String today;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tomorrow = Day.add(today, 1);
    final now = SleepEngine.shiftedWake(p, tomorrow.compareTo(p.shiftStartDay!) < 0 ? p.shiftStartDay! : tomorrow);
    final total = clockDelta(p.shiftFromMin!, p.shiftToMin!).abs(), moved = clockDelta(p.shiftFromMin!, now).abs();
    final left = SleepEngine.shiftDays(now, p.shiftToMin!);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr('Shifting to {time}', {'time': hhmm(p.shiftToMin!)}), style: context.t.section),
          const SizedBox(height: Space.xs),
          Text(
            tr('Tomorrow {time}. {n, plural, =0{Last step.} one{# more day.} other{About # more days.}}', {'time': hhmm(now), 'n': left}),
            style: context.t.secondary,
          ),
          const SizedBox(height: Space.md),
          ProgressLine(value: moved / total, color: context.c.calm, label: tr('Shift progress')),
          if (p.shiftHeldDays > 0) ...[
            const SizedBox(height: Space.md),
            Text(tr('Two nights were off, so this step stays a little longer. That is part of the plan.'), style: context.t.caption),
          ],
          const SizedBox(height: Space.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(tr('Stop here'), kind: ButtonKind.tonal, compact: true, onTap: () => ref.act('sleep.stopShift')),
          ),
        ],
      ),
    );
  }
}

class AlarmSection extends ConsumerWidget {
  const AlarmSection({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(sleepPlanProvider).value, s = ref.watch(wakeStateProvider);
    if (p == null) return const SizedBox();
    Future<void> save(Map<String, Object?> d) => ref.act('sleep.plan', {'data': d}, true);
    Future<void> flip(bool on) async {
      if (!on) return save({'alarmOn': false});
      final wake = ref.read(wakeServiceProvider);
      if (await wake.bridge.mode() == AlarmMode.system) {
        if (await wake.bridge.access() == AlarmAccess.unknown && context.mounted) {
          final yes = await confirm(
            context,
            title: tr('Wake up with Apogee?'),
            body: tr('iOS will ask if Apogee may set alarms. The alarm follows your plan and rings in Silent mode and during a Focus.'),
            action: tr('Continue'),
          );
          if (!yes) return;
        }
        if (await wake.request() != AlarmAccess.granted && context.mounted) {
          await ensureNotifications(context, ref, why: tr('Without alarm access the wake-up arrives as a notification.'));
        }
      } else if (!context.mounted ||
          !await ensureNotifications(context, ref, why: tr('On this iOS version the wake-up arrives as a notification.'))) {
        return;
      }
      await save({'alarmOn': true});
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RowGroup(
          children: [SwitchRow(icon: LucideIcons.alarmClock, title: tr('Wake me at the planned time'), value: p.alarmOn, onChanged: flip)],
        ),
        Reveal(
          visible: p.alarmOn,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: Space.md),
              if (s.rings)
                Notice(tr('iOS holds your alarm. It rings in Silent mode and during a Focus.'), icon: LucideIcons.bellRing)
              else
                Notice(
                  s.mode == AlarmMode.system && s.access == AlarmAccess.denied
                      ? tr('Alarm access is off, so you get a notification. Silent mode or a Focus can silence it. Keep a second alarm.')
                      : tr('The wake-up is a notification here. Silent mode or a Focus can silence it. Keep a second alarm.'),
                  icon: LucideIcons.bellOff,
                  tone: NoticeTone.warning,
                  action: s.mode == AlarmMode.system ? tr('Open iOS Settings') : null,
                  onAction: s.mode == AlarmMode.system ? Device.openSettings : null,
                ),
              const SizedBox(height: Space.lg),
              Text(tr('Wake check'), style: context.t.section),
              const SizedBox(height: Space.xs),
              Text(
                tr('Something small to finish within five minutes. Otherwise it rings again, twice at most.'),
                style: context.t.secondary,
              ),
              const SizedBox(height: Space.md),
              SegmentedTabs<WakeCheck>(
                options: {WakeCheck.none: tr('Off'), WakeCheck.puzzle: tr('Small sum'), WakeCheck.routine: tr('Routine')},
                value: p.wakeCheck,
                onChanged: (v) => save({'wakeCheck': v.name}),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

Future<void> editNight(BuildContext context, WidgetRef ref, String day) => showAppSheet<void>(context, builder: (_) => _NightEditor(day));

class _NightEditor extends ConsumerStatefulWidget {
  const _NightEditor(this.day);
  final String day;
  @override
  ConsumerState<_NightEditor> createState() => _NightEditorState();
}

class _NightEditorState extends ConsumerState<_NightEditor> {
  late String day = widget.day;
  late int bed, wake;
  int? quality;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final l = ref.read(sleepLogsProvider).value?.where((l) => l.logicalDay == day).firstOrNull, c = ref.app.clock;
    final n = SleepEngine.nightFor(ref.read(sleepPlanProvider).value!, day, ref.read(settingsProvider).age);
    bed = l == null ? n.bedMin : c.minuteOf(l.bedAt);
    wake = l == null ? n.wakeMin : c.minuteOf(l.wakeAt);
    quality = l?.quality;
  }

  @override
  Widget build(BuildContext context) {
    final asleep = (wake - bed) % 1440, today = ref.watch(todayProvider), ago = Day.diff(day, today);
    Widget step(IconData i, String label, int by, bool on) => AppIconButton(
      i,
      label: label,
      color: on ? null : context.c.textFaint,
      onTap: on
          ? () => setState(() {
              day = Day.add(day, by);
              _load();
            })
          : null,
    );
    Widget row(IconData i, String t, int v, ValueChanged<int> set) => ListRow(
      icon: i,
      title: t,
      trailing: _Value(hhmm(v)),
      onTap: () async {
        final r = await pickTime(context, title: t, initial: v);
        if (r != null) setState(() => set(r));
      },
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            step(LucideIcons.chevronLeft, tr('Night before'), -1, ago < 13),
            Expanded(
              child: Text(dayName(day, today), style: context.t.headline, textAlign: TextAlign.center),
            ),
            step(LucideIcons.chevronRight, tr('Night after'), 1, ago > 0),
          ],
        ),
        const SizedBox(height: Space.md),
        RowGroup(
          children: [
            row(LucideIcons.moon, tr('Fell asleep'), bed, (v) => bed = v),
            row(LucideIcons.sun, tr('Woke up'), wake, (v) => wake = v),
          ],
        ),
        const SizedBox(height: Space.lg),
        Text(tr('{time} of sleep', {'time': durationText(asleep)}), style: context.t.section, textAlign: TextAlign.center),
        const SizedBox(height: Space.lg),
        Text(tr('How did it feel?'), style: context.t.label),
        const SizedBox(height: Space.sm),
        Wrap(
          spacing: Space.xs,
          runSpacing: Space.xs,
          children: [
            for (final (i, t) in [tr('Bad'), tr('Poor'), tr('Okay'), tr('Good'), tr('Great')].indexed)
              AppChip(t, selected: quality == i + 1, onTap: () => setState(() => quality = quality == i + 1 ? null : i + 1)),
          ],
        ),
        const SizedBox(height: Space.xl),
        AppButton(
          tr('Save night'),
          onTap: () async {
            final c = ref.app.clock, nav = Navigator.of(context);
            final ok = await ref.act('sleep.log', {
              'bedAt': instantAt(c, day, wake - asleep),
              'wakeAt': c.at(day, wake),
              'quality': ?quality,
            });
            if (ok != null) nav.pop();
          },
        ),
      ],
    );
  }
}
