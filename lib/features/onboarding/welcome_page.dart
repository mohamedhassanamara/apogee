import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../app/screen_service.dart';
import '../../app/services.dart';
import '../../core/ui.dart';
import '../../domain/content/obstacles.dart';
import '../../domain/content/templates.dart';
import '../../domain/content/tools.dart';
import '../../domain/time/day.dart';
import '../../platform/screen_time.dart';
import '../plan/how_page.dart' show MethodLines;
import '../settings/data_page.dart';
import '../today/ritual.dart';

enum _Age { child, teen, adult }

/// Four short questions, then a plan on one page. The first task is written down here and waits on Today.
class WelcomePage extends ConsumerStatefulWidget {
  const WelcomePage({super.key});
  @override
  ConsumerState<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends ConsumerState<WelcomePage> {
  static const _last = 5;
  int step = 0;
  final goal = TextEditingController(), first = TextEditingController(), where = TextEditingController();
  late String day = ref.read(todayProvider);
  int length = 15;
  int? min;
  String? obstacle;
  bool remind = false, skipped = false, busy = false;
  _Age? age;

  @override
  void initState() {
    super.initState();
    // Late in the evening nobody starts something new.
    if (ref.read(minuteProvider) >= 21 * 60) day = Day.add(day, 1);
  }

  @override
  void dispose() {
    goal.dispose();
    first.dispose();
    where.dispose();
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

  Future<void> _finish() async {
    final o = skipped ? null : obstacleOf(obstacle), router = GoRouter.of(context), app = ref.app;
    if (remind && !await ensureNotifications(context, ref, why: tr('One reminder in the morning, so your plan is not forgotten.'))) {
      remind = false;
    }
    if (!mounted) return;
    setState(() => busy = true);
    final r = await act(app, 'setup.finish', {
      'ageBand': age!.name,
      'intents': const <String>[],
      'areas': [
        for (final (name, icon, color, module) in starterAreas)
          {'name': trMsg(name), 'icon': icon, 'color': color, 'module': ?module?.name},
      ],
      if (!skipped) ...{
        'goal': goal.text.trim(),
        'step': first.text.trim(),
        'stepDay': day,
        'stepMin': ?min,
        'stepLength': length,
        'where': where.text.trim(),
        'obstacle': ?obstacle,
        'tool': ?o?.tool?.name,
        'focusMin': ?o?.settings['focusMin'],
      },
    }, true);
    for (final e in (o?.settings ?? const <String, Object?>{}).entries) {
      if (r != null && e.key != 'focusMin') await act(app, 'settings.set', {'key': e.key, 'value': e.value}, true);
    }
    if (!mounted) return;
    if (r == null) return setState(() => busy = false);
    router.go('/today');
  }

  Future<void> _restore() async {
    final router = GoRouter.of(context);
    if (await restoreBackup(context, ref)) router.go('/today');
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final blocks = ref.watch(screenStatusProvider).mode != ScreenMode.manual;
    final o = obstacleOf(obstacle);
    final (String title, String subtitle, Widget child, String action, VoidCallback? onAction) = switch (step) {
      0 => (
        tr('Get the important things done'),
        tr('Apogee helps you with four small steps, every day.'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const MethodLines(),
            const SizedBox(height: Space.xl),
            AppButton(tr('I have a backup'), icon: LucideIcons.history, kind: ButtonKind.ghost, onTap: _restore),
          ],
        ),
        tr('Let\'s start'),
        () => _go(1),
      ),
      1 => (
        tr('What do you want to achieve?'),
        tr('One thing that would make a real difference in the next weeks.'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppField(
              controller: goal,
              autofocus: true,
              hint: tr('Write it, or pick one below'),
              maxLength: 120,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: Space.md),
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                for (final g in goalIdeas)
                  AppChip(trMsg(g), selected: goal.text == trMsg(g), onTap: () => setState(() => goal.text = trMsg(g))),
              ],
            ),
          ],
        ),
        tr('Next'),
        goal.text.trim().isEmpty ? null : () => _go(2),
      ),
      2 => (
        tr('What is the first small step?'),
        tr('Something you can finish in one go. This becomes your first task.'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppField(
              controller: first,
              autofocus: true,
              hint: tr('For example: list the topics I have to study'),
              maxLength: 120,
              onChanged: (_) => setState(() {}),
            ),
            Reveal(
              visible: first.text.trim().isNotEmpty,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeader(tr('How long will it take?')),
                  Wrap(
                    spacing: Space.sm,
                    children: [
                      for (final m in const [5, 15, 25, 45])
                        AppChip(durationText(m), selected: length == m, onTap: () => setState(() => length = m)),
                    ],
                  ),
                  SectionHeader(tr('When and where?')),
                  Wrap(
                    spacing: Space.sm,
                    runSpacing: Space.sm,
                    children: [
                      for (final d in [today, Day.add(today, 1)])
                        AppChip(dayName(d, today), selected: day == d, onTap: () => setState(() => day = d)),
                      AppChip(
                        min == null ? tr('Add a time') : hhmm(min!),
                        icon: LucideIcons.clock,
                        selected: min != null,
                        removeLabel: tr('Remove the time'),
                        onRemove: min == null ? null : () => setState(() => min = null),
                        onTap: () async {
                          final v = await pickTime(context, title: tr('What time?'), initial: min ?? 18 * 60);
                          if (v != null) setState(() => min = v);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: Space.md),
                  AppField(controller: where, hint: tr('Where? For example: at the kitchen table'), maxLength: 80),
                ],
              ),
            ),
          ],
        ),
        tr('Next'),
        first.text.trim().isEmpty ? null : () => _go(3),
      ),
      3 => (
        tr('What usually gets in your way?'),
        tr('Pick the biggest one. Apogee sets itself up for it.'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final x in obstacles)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.sm),
                child: OptionTile(
                  title: trMsg(x.title),
                  detail: obstacle != x.key ? null : trMsg(blocks ? x.help : x.helpWithout ?? x.help),
                  on: obstacle == x.key,
                  onTap: () => setState(() {
                    obstacle = x.key;
                    remind = x.remind;
                  }),
                ),
              ),
          ],
        ),
        tr('Next'),
        obstacle == null ? null : () => _go(4),
      ),
      4 => (
        tr('How old are you?'),
        tr('Apogee is made for people from 13 years on.'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (a, text) in [(_Age.child, tr('Under 13')), (_Age.teen, tr('13 to 17')), (_Age.adult, tr('18 or older'))])
              Padding(
                padding: const EdgeInsets.only(bottom: Space.sm),
                child: OptionTile(title: text, on: age == a, onTap: () => setState(() => age = a)),
              ),
            Reveal(
              visible: age == _Age.child,
              child: Padding(
                padding: const EdgeInsets.only(top: Space.sm),
                child: Notice(tr('Apogee is not made for people under 13. Please come back later.'), icon: LucideIcons.sprout),
              ),
            ),
          ],
        ),
        skipped ? tr('Open Apogee') : tr('See my plan'),
        age == null || age == _Age.child ? null : (skipped ? _finish : () => _go(5)),
      ),
      _ => (
        tr('Your plan'),
        tr('You can open and change it at any time, under your profile.'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RowGroup(
              children: [
                ListRow(icon: LucideIcons.flag, title: goal.text.trim(), detail: tr('What I want to achieve'), onTap: () => _go(1)),
                ListRow(icon: LucideIcons.footprints, title: first.text.trim(), detail: tr('My first small step'), onTap: () => _go(2)),
                ListRow(
                  icon: LucideIcons.calendarClock,
                  title: [
                    dayName(day, today),
                    if (min != null) hhmm(min!),
                    durationText(length),
                    if (where.text.trim().isNotEmpty) where.text.trim(),
                  ].join('  ·  '),
                  detail: tr('When and where'),
                  onTap: () => _go(2),
                ),
                ListRow(
                  icon: LucideIcons.construction,
                  title: trMsg(o!.title),
                  detail: tr('What usually gets in my way'),
                  onTap: () => _go(3),
                ),
              ],
            ),
            SectionHeader(tr('What Apogee does about it')),
            RowGroup(
              children: [
                ListRow(icon: LucideIcons.check, iconColor: context.c.successText, title: trMsg(blocks ? o.help : o.helpWithout ?? o.help)),
                SwitchRow(
                  icon: LucideIcons.bell,
                  title: tr('Remind me to choose my 3'),
                  detail: tr('Every morning, shortly after you wake up'),
                  value: remind,
                  onChanged: (v) => setState(() => remind = v),
                ),
              ],
            ),
            if (o.tool != null)
              Padding(
                padding: const EdgeInsets.only(top: Space.md),
                child: Text(
                  tr('{tool} waits under your profile. Set it up when you are ready.', {'tool': trMsg(toolInfo(o.tool!).title)}),
                  style: context.t.caption,
                ),
              ),
          ],
        ),
        day == today ? tr('Start with my first step') : tr('Open Apogee'),
        _finish,
      ),
    };
    return PopScope(
      canPop: false,
      child: RitualPage(
        step: step,
        steps: _last + 1,
        title: title,
        subtitle: subtitle,
        close: false,
        onBack: _back,
        trailing: step < 4
            ? AppButton(
                tr('Skip'),
                kind: ButtonKind.ghost,
                compact: true,
                onTap: () {
                  skipped = true;
                  _go(4);
                },
              )
            : const SizedBox(width: Space.sm, height: 44),
        actions: [AppButton(action, onTap: busy ? null : onAction, busy: busy)],
        child: child,
      ),
    );
  }
}

/// One answer out of a few.
class OptionTile extends StatelessWidget {
  const OptionTile({super.key, required this.title, this.detail, required this.on, required this.onTap});
  final String title;
  final String? detail;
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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.t.bodyStrong),
                  if (detail != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(detail!, style: context.t.secondary),
                    ),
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
