import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/lock.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/time/day.dart';
import '../../platform/device.dart';
import 'health_row.dart';

const appVersion = '1.0.0';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider), work = s.ints('workDays').isNotEmpty;
    Widget flag(String key, String title, {IconData? icon, String? detail, bool invert = false}) =>
        SwitchRow(icon: icon, title: title, detail: detail, value: s.flag(key) != invert, onChanged: (v) => ref.set(key, v != invert));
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
      children: [
        SectionHeader(tr('Look'), top: 0),
        SegmentedTabs<String>(
          options: {'system': tr('Automatic'), 'light': tr('Light'), 'dark': tr('Dark')},
          value: s.text('theme')!,
          onChanged: (v) => ref.set('theme', v),
        ),
        SectionHeader(tr('Your day')),
        RowGroup(
          children: [
            SwitchRow(
              icon: LucideIcons.briefcase,
              title: tr('Fixed work or study hours'),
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
        const SizedBox(height: Space.md),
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
            ListRow(
              title: tr('Pause between tasks'),
              detail: tr('Minutes auto-plan leaves free'),
              trailing: NumberStepper(
                label: tr('Pause between tasks'),
                value: s.integer('bufferMin'),
                max: 60,
                step: 5,
                onChanged: (v) => ref.set('bufferMin', v),
              ),
            ),
            ListRow(
              title: tr('Tasks begun at once'),
              detail: s.integer('openLimit') == 0
                  ? tr('No limit. Five is a good number to try.')
                  : tr('At {n} you finish one first, or decide otherwise', {'n': s.integer('openLimit')}),
              trailing: Anchor(
                'settings.openLimit',
                child: NumberStepper(
                  label: tr('Tasks begun at once'),
                  value: s.integer('openLimit'),
                  max: 9,
                  onChanged: (v) => ref.set('openLimit', v),
                ),
              ),
            ),
            time('dayStartMin', tr('A new day starts at'), ok: (v) => v <= 480, error: tr('Choose a time between midnight and 08:00.')),
          ],
        ),
        Padding(
          padding: const EdgeInsets.all(Space.md),
          child: Text(tr('What you do before this time still counts for the evening before.'), style: context.t.caption),
        ),
        Text(tr('Age'), style: context.t.label),
        const SizedBox(height: Space.sm),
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
        SectionHeader(tr('Sound and touch')),
        RowGroup(
          children: [
            flag('haptics', tr('Haptics'), icon: LucideIcons.vibrate),
            flag('sounds', tr('Sounds'), icon: LucideIcons.volume2, detail: tr('Always quiet in Silent mode')),
            flag('voice', tr('Read routine steps aloud'), icon: LucideIcons.speech),
            flag('junoMuted', tr('Messages from Juno'), icon: LucideIcons.bot, invert: true),
          ],
        ),
        SectionHeader(tr('Privacy')),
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
            if (!Device.android) const HealthRow(),
            ListRow(icon: LucideIcons.shieldCheck, title: tr('Privacy and data'), chevron: true, onTap: () => context.push('/data')),
          ],
        ),
        SectionHeader(tr('App')),
        RowGroup(
          children: [
            ListRow(icon: LucideIcons.graduationCap, title: tr('Learn'), chevron: true, onTap: () => context.push('/learn')),
            ListRow(icon: LucideIcons.bell, title: tr('Reminders'), chevron: true, onTap: () => context.push('/notifications')),
            ListRow(
              icon: LucideIcons.scale,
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
