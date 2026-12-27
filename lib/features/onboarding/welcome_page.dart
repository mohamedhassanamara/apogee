import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/content/juno.dart';
import '../../domain/content/templates.dart';
import '../../domain/entities/entities.dart';
import '../../domain/sleep/sleep.dart';
import '../../domain/time/day.dart';
import '../game/juno.dart';
import '../settings/data_page.dart';
import '../tasks/day_view.dart';
import '../today/launch.dart';

enum _Age { child, teen, adult }

/// Five short steps, then a real tomorrow.
class WelcomePage extends ConsumerStatefulWidget {
  const WelcomePage({super.key});
  @override
  ConsumerState<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends ConsumerState<WelcomePage> {
  static const _limit = 3;
  int step = 0;
  final chosen = <String>[];
  int wake = 420, start = 540, end = 1020;
  List<int> days = [1, 2, 3, 4, 5];
  bool hours = true, morning = true, evening = true, skipped = false, busy = false;
  final goal = TextEditingController(), first = TextEditingController();
  final habits = <(String, int)>[];
  _Age? age;
  String? opId;

  @override
  void dispose() {
    goal.dispose();
    first.dispose();
    super.dispose();
  }

  void _go(int s) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => step = s);
  }

  void _back() {
    final to = skipped ? 0 : step - 1;
    skipped = false;
    _go(to);
  }

  /// Suggestions follow the answers of the first step. Without any, a small mix.
  List<(String, int)> get suggested {
    final all = <(String, int)>{for (final i in intents.where((i) => chosen.contains(i.key))) ...i.habits};
    return (all.isEmpty ? {('water', 0), ('sport', 1), ('reading', 0), ('tidy', 0)} : all).toList();
  }

  Future<void> _finish() async {
    setState(() => busy = true);
    final r = await ref.act('setup.finish', {
      'ageBand': age!.name,
      'intents': skipped ? const <String>[] : chosen,
      'areas': [
        for (final (name, icon, color, module) in starterAreas)
          {'name': trMsg(name), 'icon': icon, 'color': color, 'module': ?module?.name},
      ],
      if (!skipped) ...{
        'wakeMin': wake,
        'work': {'start': start, 'end': end, 'days': hours ? days : const <int>[]},
        'goal': goal.text.trim(),
        'step': first.text.trim(),
        'habits': [for (final h in habits) habitTemplate(h).toData(trMsg)],
        'routines': [
          for (final (on, key) in [(morning, 'calmMorning'), (evening, 'evening')])
            if (on) routineTemplates.firstWhere((t) => t.key == key).toData(trMsg),
        ],
      },
    }, true);
    if (!mounted) return;
    setState(() {
      busy = false;
      if (r != null) {
        opId = r.opId;
        step = 4;
      }
    });
  }

  /// Back from the preview takes the plan apart again, so changed answers never leave doubles.
  Future<void> _reopen() async {
    if (opId != null) await ref.act('undo', {'opId': opId}, true);
    await ref.set('onboarded', false);
    if (mounted)
      setState(() {
        opId = null;
        step = 3;
      });
  }

  Future<void> _restore() async {
    final router = GoRouter.of(context);
    if (await restoreBackup(context, ref)) router.go('/today');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    Widget next(String l, VoidCallback? f, {bool busy = false}) => AppButton(l, onTap: f, busy: busy);
    final (String title, String subtitle, Widget child, List<Widget> actions) = switch (step) {
      0 => (
        tr('What do you want to change?'),
        tr('Choose up to three. You can do everything else later.'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const JunoFigure(JunoMood.happy, size: 64),
                const SizedBox(width: Space.lg),
                Expanded(child: Text(tr('Hello, I am Juno. I look after the station that grows with your days.'), style: t.body)),
              ],
            ),
            const SizedBox(height: Space.xl),
            for (final i in intents)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.sm),
                child: _Option(
                  title: trMsg(i.title),
                  icon: iconOf(i.icon),
                  on: chosen.contains(i.key),
                  onTap: () => setState(() {
                    if (chosen.remove(i.key)) return;
                    if (chosen.length == _limit) {
                      toast(tr('Three are enough for a good start.'));
                    } else {
                      chosen.add(i.key);
                    }
                  }),
                ),
              ),
            const SizedBox(height: Space.sm),
            AppButton(tr('I have a backup'), icon: LucideIcons.history, kind: ButtonKind.ghost, onTap: _restore),
          ],
        ),
        [next(tr('Continue'), () => _go(1))],
      ),
      1 => (
        tr('When does your day begin?'),
        tr('Apogee plans around these hours.'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RowGroup(children: [_Time(tr('Wake up'), LucideIcons.sunrise, wake, (v) => setState(() => wake = v))]),
            const SizedBox(height: Space.md),
            RowGroup(
              children: [
                SwitchRow(
                  icon: LucideIcons.briefcase,
                  title: tr('Fixed work or study hours'),
                  value: hours,
                  onChanged: (v) => setState(() => hours = v),
                ),
                if (hours) ...[
                  _Time(tr('From'), null, start, (v) => setState(() => start = v)),
                  _Time(tr('Until'), null, end, (v) => setState(() => end = v)),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: Space.md),
                    child: WeekdayPicker(value: days, onChanged: (v) => setState(() => days = v)),
                  ),
                ],
              ],
            ),
            if (hours && end <= start) ...[
              const SizedBox(height: Space.md),
              Notice(tr('The end must be after the start.'), tone: NoticeTone.warning, icon: LucideIcons.clock),
            ],
            const SizedBox(height: Space.md),
            RowGroup(
              children: [
                SwitchRow(
                  icon: LucideIcons.sun,
                  title: tr('A calm morning routine'),
                  detail: tr('Water, movement, breakfast without a screen'),
                  value: morning,
                  onChanged: (v) => setState(() => morning = v),
                ),
                SwitchRow(
                  icon: LucideIcons.moon,
                  title: tr('A slow evening'),
                  detail: tr('A quiet half hour before bed'),
                  value: evening,
                  onChanged: (v) => setState(() => evening = v),
                ),
              ],
            ),
          ],
        ),
        [next(tr('Continue'), hours && (end <= start || days.isEmpty) ? null : () => _go(2))],
      ),
      2 => (
        tr('One goal, a few habits'),
        tr('Small and clear works best. Leave empty what you do not know yet.'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppField(
              controller: goal,
              label: tr('One goal'),
              hint: tr('What would make you proud?'),
              maxLength: 120,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: Space.sm),
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                for (final g in intents.where((i) => chosen.contains(i.key)).expand((i) => i.goals))
                  AppChip(trMsg(g), selected: goal.text == trMsg(g), onTap: () => setState(() => goal.text = trMsg(g))),
              ],
            ),
            Reveal(
              visible: goal.text.trim().isNotEmpty,
              child: Padding(
                padding: const EdgeInsets.only(top: Space.lg),
                child: AppField(
                  controller: first,
                  label: tr('First small step, for tomorrow'),
                  hint: tr('Something you can finish in half an hour'),
                  maxLength: 120,
                ),
              ),
            ),
            SectionHeader(tr('Habits'), trailing: Text(tr('{a} of {b}', {'a': habits.length, 'b': _limit}), style: t.secondary)),
            for (final h in {...habits, ...suggested})
              Padding(
                padding: const EdgeInsets.only(bottom: Space.sm),
                child: Builder(
                  builder: (_) {
                    final x = habitTemplate(h);
                    return _Option(
                      title: trMsg(x.title),
                      detail: x.cue.text.isEmpty ? null : trMsg(x.cue),
                      icon: iconOf(x.icon),
                      on: habits.contains(h),
                      onTap: () => setState(() {
                        if (habits.remove(h)) return;
                        if (habits.length == _limit) {
                          toast(tr('Three are enough for a good start.'));
                        } else {
                          habits.add(h);
                        }
                      }),
                    );
                  },
                ),
              ),
          ],
        ),
        [next(tr('Continue'), () => _go(3))],
      ),
      3 => (
        tr('How old are you?'),
        tr('Young people need more sleep, so Apogee plans at least 8 hours for them and 7 for adults.'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (a, text) in [(_Age.child, tr('Under 13')), (_Age.teen, tr('13 to 17')), (_Age.adult, tr('18 or older'))])
              Padding(
                padding: const EdgeInsets.only(bottom: Space.sm),
                child: _Option(title: text, on: age == a, onTap: () => setState(() => age = a)),
              ),
            Reveal(
              visible: age == _Age.child,
              child: Padding(
                padding: const EdgeInsets.only(top: Space.sm),
                child: Notice(
                  tr('Apogee is not made for people under 13. Please come back later, the station will wait.'),
                  icon: LucideIcons.sprout,
                ),
              ),
            ),
          ],
        ),
        [next(skipped ? tr('Start') : tr('Show me tomorrow'), age == null || age == _Age.child ? null : _finish, busy: busy)],
      ),
      _ => (
        tr('This is your tomorrow'),
        tr('Nothing is fixed. Everything can move.'),
        _Tomorrow(goal: goal.text.trim()),
        [next(tr('Start'), () => context.go('/today'))],
      ),
    };
    return PopScope(
      canPop: false,

      child: RitualPage(
        step: step,
        steps: 5,
        title: title,
        subtitle: subtitle,
        close: false,
        onBack: () => step == 4 ? unawaited(_reopen()) : _back(),
        trailing: step < 3
            ? AppButton(
                tr('Skip'),
                kind: ButtonKind.ghost,
                compact: true,
                onTap: () {
                  skipped = true;
                  _go(3);
                },
              )
            : const SizedBox(width: Space.sm, height: 44),
        actions: actions,
        child: child,
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.title, this.detail, this.icon, required this.on, required this.onTap});
  final String title;
  final String? detail;
  final IconData? icon;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      semanticLabel: detail == null ? title : '$title, $detail',
      excludeChildSemantics: true,
      selected: on,
      onTap: () {
        Feedbacks.select();
        onTap();
      },
      child: AnimatedContainer(
        duration: Motion.of(context, Motion.quick),
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
        decoration: BoxDecoration(
          color: on ? c.primarySoft : c.surface,
          borderRadius: BorderRadius.circular(Radii.lg),
          border: Border.all(color: on ? c.primary : c.line, width: 1.5),
        ),
        child: Row(
          children: [
            if (icon != null) ...[Icon(icon, size: 21, color: on ? c.primaryText : c.textMuted), const SizedBox(width: Space.md)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.t.bodyStrong),
                  if (detail != null) Text(detail!, style: context.t.secondary),
                ],
              ),
            ),
            AnimatedOpacity(
              opacity: on ? 1 : 0,
              duration: Motion.of(context, Motion.quick),
              child: Icon(LucideIcons.check, size: 20, color: c.primaryText),
            ),
          ],
        ),
      ),
    );
  }
}

class _Time extends StatelessWidget {
  const _Time(this.title, this.icon, this.value, this.onChanged);
  final String title;
  final IconData? icon;
  final int value;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => ListRow(
    icon: icon,
    title: title,
    trailing: Text(hhmm(value), style: context.t.section),
    onTap: () async {
      final v = await pickTime(context, title: title, initial: value);
      if (v != null) onChanged(v);
    },
  );
}

/// Read from the finished plan, not from the answers: what is shown here is what tomorrow will be.
class _Tomorrow extends ConsumerWidget {
  const _Tomorrow({required this.goal});
  final String goal;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = Day.add(ref.watch(todayProvider), 1), plan = ref.watch(dayPlanProvider(day)).value;
    final habits = ref.watch(habitsProvider).value ?? const <Habit>[], sleep = ref.watch(sleepPlanProvider).value;
    if (plan == null || sleep == null) return const Skeleton(height: 240);
    final work = plan.planDay.workHours;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RowGroup(
          children: [
            ListRow(
              icon: LucideIcons.sunrise,
              title: tr('Wake up'),
              trailing: Text(hhmm(SleepEngine.wakeMinOn(sleep, day)), style: context.t.section),
            ),
            if (work != null)
              ListRow(
                icon: LucideIcons.briefcase,
                title: tr('Work or study'),
                trailing: Text(span(work.start, work.end), style: context.t.section),
              ),
            ListRow(
              icon: LucideIcons.moon,
              title: tr('Bedtime'),
              trailing: Text(hhmm(plan.night.bedMin), style: context.t.section),
            ),
          ],
        ),
        if (plan.slots.isNotEmpty) ...[SectionHeader(tr('With a fixed place')), IgnorePointer(child: Timeline(plan))],
        if (plan.untimed.isNotEmpty || habits.isNotEmpty) ...[
          SectionHeader(tr('Somewhere in the day')),
          RowGroup(
            children: [
              for (final t in plan.untimed) ListRow(icon: LucideIcons.flag, title: t.title, detail: goal.isEmpty ? null : goal),
              for (final h in habits) ListRow(icon: iconOf(h.icon), title: h.title, detail: h.cue.isEmpty ? null : h.cue),
            ],
          ),
        ],
      ],
    );
  }
}
