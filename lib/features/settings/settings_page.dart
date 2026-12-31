import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/lock.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/content/tools.dart';
import '../../domain/time/day.dart';
import '../goals/goals_view.dart' show AreasCard;
import 'health_row.dart';

const appVersion = '1.0.0';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider), work = s.ints('workDays').isNotEmpty;
    Widget time(String key, String title, {bool Function(int)? ok, String? error}) => ListRow(
      title: title,
      trailing: Text(hhmm(s.integer(key)), style: context.t.section),
      onTap: () async {
        final app = ref.app, v = await pickTime(context, title: title, initial: s.integer(key));
        if (v == null) return;
        if (ok != null && !ok(v)) return toastError(error!);
        await act(app, 'settings.set', {'key': key, 'value': v}, true);
      },
    );
    return AppPage(
      title: tr('Settings'),
      bottomPadding: Space.xxxl,
      children: [
        SegmentedTabs<String>(
          options: {'system': tr('Automatic'), 'light': tr('Light'), 'dark': tr('Dark')},
          value: s.text('theme')!,
          onChanged: (v) => ref.set('theme', v),
        ),
        const SizedBox(height: Space.lg),
        RowGroup(
          children: [
            ListRow(icon: LucideIcons.bell, title: tr('Reminders'), chevron: true, onTap: () => context.push('/notifications')),
            SwitchRow(
              icon: LucideIcons.briefcase,
              title: tr('Fixed work or study hours'),
              detail: tr('Apogee keeps them free when it plans'),
              value: work,
              onChanged: (v) => ref.set('workDays', v ? const [1, 2, 3, 4, 5] : const <int>[]),
            ),
            if (work) ...[
              time('workStart', tr('From'), ok: (v) => v < s.integer('workEnd'), error: tr('The start must be before the end.')),
              time('workEnd', tr('Until'), ok: (v) => v > s.integer('workStart'), error: tr('The end must be after the start.')),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: Space.md),
                child: WeekdayPicker(value: s.ints('workDays'), onChanged: (v) => ref.set('workDays', v)),
              ),
            ],
          ],
        ),
        SectionHeader(tr('Game')),
        SegmentedTabs<String>(
          options: {'full': tr('Full'), 'quiet': tr('Quiet')},
          value: s.text('gameMode')!,
          onChanged: (v) => ref.set('gameMode', v),
        ),
        Padding(
          padding: const EdgeInsets.all(Space.md),
          child: Text(
            s.fullGame
                ? tr('Your streak, and a station under Progress that grows with what you finish.')
                : tr('Only your streak and your progress. Your station waits, nothing is lost.'),
            style: context.t.caption,
          ),
        ),
        RowGroup(
          children: [
            SwitchRow(
              icon: LucideIcons.scanFace,
              title: tr('Lock with Face ID'),
              detail: tr('Your passcode works too'),
              value: s.flag('faceId'),
              onChanged: (v) async {
                final app = ref.app, guard = ref.read(guardProvider);
                if (!await guard.available()) return toast(tr('Set a passcode in iOS Settings first.'));
                // Both ways: whoever turns it off must be the owner too.
                if (!await guard.check(v ? tr('Lock Apogee') : tr('Remove the lock'))) return;
                await act(app, 'settings.set', {'key': 'faceId', 'value': v}, true);
              },
            ),
            ListRow(icon: LucideIcons.shieldCheck, title: tr('Your data'), chevron: true, onTap: () => context.push('/data')),
            ListRow(
              icon: LucideIcons.slidersHorizontal,
              title: tr('Advanced'),
              detail: tr('Sounds, session length, planning details'),
              chevron: true,
              onTap: () => context.push('/advanced'),
            ),
          ],
        ),
      ],
    );
  }
}

/// Everything with a good default that few people need to change.
class AdvancedPage extends ConsumerWidget {
  const AdvancedPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    Widget flag(String key, String title, {String? detail, bool invert = false}) =>
        SwitchRow(title: title, detail: detail, value: s.flag(key) != invert, onChanged: (v) => ref.set(key, v != invert));
    Widget number(String key, String title, {String? detail, int min = 0, int max = 60}) => ListRow(
      title: title,
      detail: detail,
      trailing: NumberStepper(
        label: title,
        value: s.integer(key),
        min: min.toDouble(),
        max: max.toDouble(),
        step: 5,
        onChanged: (v) => ref.set(key, v.round()),
      ),
    );
    return AppPage(
      title: tr('Advanced'),
      subtitle: tr('Everything here already has a good default.'),
      bottomPadding: Space.xxxl,
      children: [
        SectionHeader(tr('Working'), top: 0),
        RowGroup(
          children: [
            number('focusMin', tr('Session length'), detail: tr('Minutes, when a task has no estimate'), min: 5, max: 120),
            flag('askFirstStep', tr('Ask for the first small step'), detail: tr('Only when a new task sounds unclear')),
          ],
        ),
        SectionHeader(tr('Planning')),
        Text(tr('When do you think best?'), style: context.t.label),
        const SizedBox(height: Space.sm),
        SegmentedTabs<String>(
          options: {'morning': tr('Morning'), 'afternoon': tr('Afternoon'), 'evening': tr('Evening')},
          value: s.text('peak')!,
          onChanged: (v) => ref.set('peak', v),
        ),
        const SizedBox(height: Space.md),
        RowGroup(
          children: [
            number('bufferMin', tr('Pause between tasks'), detail: tr('Minutes that stay free')),
            ListRow(
              title: tr('A new day starts at'),
              detail: tr('What you do before counts for the evening before'),
              trailing: Text(hhmm(s.integer('dayStartMin')), style: context.t.section),
              onTap: () async {
                final app = ref.app, v = await pickTime(context, title: tr('A new day starts at'), initial: s.integer('dayStartMin'));
                if (v == null) return;
                if (v > 480) return toastError(tr('Choose a time between midnight and 08:00.'));
                await act(app, 'settings.set', {'key': 'dayStartMin', 'value': v}, true);
              },
            ),
            ListRow(
              title: tr('Automations'),
              detail: tr('Rules you made on your laptop'),
              chevron: true,
              onTap: () => context.push('/automations'),
            ),
          ],
        ),
        SectionHeader(tr('Life areas')),
        const AreasCard(),
        SectionHeader(tr('Sound and touch')),
        RowGroup(
          children: [
            flag('haptics', tr('Vibration')),
            flag('sounds', tr('Sounds'), detail: tr('Always quiet in Silent mode')),
            if (s.tool(ToolKey.routines)) flag('voice', tr('Read routine steps aloud')),
            if (s.fullGame) flag('junoMuted', tr('Messages from Juno'), invert: true),
          ],
        ),
        SectionHeader(tr('About you')),
        SegmentedTabs<String>(
          options: {'teen': tr('13 to 17'), 'adult': tr('18 or older')},
          value: s.text('ageBand')!,
          onChanged: (v) async {
            final app = ref.app;
            await act(app, 'settings.set', {'key': 'ageBand', 'value': v}, true);
            // Raises the sleep target when the new minimum is higher.
            await act(app, 'sleep.plan', {'data': const <String, Object?>{}}, true);
          },
        ),
        const SizedBox(height: Space.md),
        RowGroup(
          children: [
            const HealthRow(),
            ListRow(
              title: tr('Licences'),
              detail: tr('Version {v}', {'v': appVersion}),
              chevron: true,
              onTap: () => showLicensePage(context: context, applicationName: 'Apogee', applicationVersion: appVersion),
            ),
          ],
        ),
      ],
    );
  }
}
