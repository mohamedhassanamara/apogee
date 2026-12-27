import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../app/services.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../platform/device.dart';

final _allowedProvider = FutureProvider.autoDispose((ref) {
  ref
    ..watch(nowProvider)
    ..watch(settingsProvider);
  return ref.watch(noteGatewayProvider).allowed();
});

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider), on = s.flag('notifyOn'), blocked = on && ref.watch(_allowedProvider).value == false;
    return AppPage(
      title: tr('Reminders'),
      subtitle: tr('One planner decides what may reach you, and when.'),
      children: [
        RowGroup(
          children: [
            SwitchRow(
              icon: LucideIcons.bell,
              title: tr('Allow reminders'),
              value: on,
              onChanged: (v) async {
                if (!v) return ref.set('notifyOn', false).ignore();
                await ensureNotifications(context, ref, why: tr('For habits, routines and planned tasks you want to be reminded of.'));
              },
            ),
          ],
        ),
        if (blocked) ...[
          const SizedBox(height: Space.md),
          Notice(
            tr('iOS currently blocks notifications from Apogee.'),
            tone: NoticeTone.warning,
            icon: LucideIcons.bellOff,
            action: tr('Open iOS Settings'),
            onAction: Device.openSettings,
          ),
        ],
        Reveal(
          visible: on,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(tr('Limits')),
              RowGroup(
                children: [
                  ListRow(
                    title: tr('At most per day'),
                    detail: tr('Close reminders arrive together'),
                    trailing: NumberStepper(
                      label: tr('At most per day'),
                      value: s.integer('notifyMax'),
                      min: 1,
                      max: 20,
                      onChanged: (v) => ref.set('notifyMax', v),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(Space.md),
                child: Text(
                  tr('Nothing is sent in your sleep hours or during a focus session, except your alarm.'),
                  style: context.t.caption,
                ),
              ),
              SectionHeader(tr('Daily moments')),
              RowGroup(
                children: [
                  for (final (key, icon, title) in [
                    ('morningBrief', LucideIcons.sunrise, tr('Morning launch')),
                    ('eveningBrief', LucideIcons.sunset, tr('Evening landing')),
                    ('windDownNote', LucideIcons.moon, tr('Start of wind-down')),
                    ('reviewNote', LucideIcons.calendarCheck, tr('Weekly review on Sunday')),
                  ])
                    SwitchRow(icon: icon, title: title, value: s.flag(key), onChanged: (v) => ref.set(key, v)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A reminder that was passed over five times: move it or let it go.
class IgnoredReminder extends ConsumerWidget {
  const IgnoredReminder({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ignored = ref.watch(settingsProvider).map('ignored');
    final habits = ref.watch(habitsProvider).value ?? const <Habit>[], routines = ref.watch(routinesProvider).value ?? const <Routine>[];
    final app = ref.app;
    Future<void> settled(String key) => ref.set('ignored', {...ignored}..remove(key));

    for (final e in ignored.entries.where((e) => (e.value! as num) >= 5)) {
      final key = e.key, id = key.contains(':') ? key.substring(key.indexOf(':') + 1) : '';
      final h = habits.where((h) => key == 'habit:${h.id}' && h.reminderMin != null).firstOrNull;
      final r = routines.where((r) => key == 'routine:${r.id}' && r.remind).firstOrNull;
      final flag = const {'morning': 'morningBrief', 'evening': 'eveningBrief', 'review': 'reviewNote'}[key];
      final title =
          h?.title ??
          r?.title ??
          switch (key) {
            'morning' => tr('Morning launch'),
            'evening' => tr('Evening landing'),
            'review' => tr('Weekly review on Sunday'),
            _ => null,
          };
      if (title == null) continue;
      return Padding(
        key: ValueKey(key),
        padding: const EdgeInsets.only(top: Space.md),
        child: AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr('The reminder "{title}" does not seem to fit', {'title': title}), style: context.t.bodyStrong),
              const SizedBox(height: Space.xs),
              Text(tr('It passed five times, so it is paused. What would help?'), style: context.t.secondary),
              const SizedBox(height: Space.md),
              Wrap(
                spacing: Space.sm,
                runSpacing: Space.sm,
                children: [
                  if (h != null || (r != null && r.trigger == RoutineTrigger.clock))
                    AppChip(
                      tr('Another time'),
                      onTap: () async {
                        final v = await pickTime(context, title: tr('Remind me at'), initial: h?.reminderMin ?? r?.triggerMin ?? 540);
                        if (v == null) return;
                        h != null
                            ? await act(app, 'habit.update', {
                                'id': id,
                                'patch': {'reminderMin': v},
                              })
                            : await act(app, 'entity.update', {
                                'type': 'routine',
                                'id': id,
                                'patch': {'triggerMin': v},
                              });
                        await settled(key);
                      },
                    ),
                  AppChip(tr('Try again'), onTap: () => settled(key)),
                  AppChip(
                    tr('Remove it'),
                    onTap: () async {
                      if (h != null)
                        await act(app, 'habit.update', {
                          'id': id,
                          'patch': {'reminderMin': null},
                        });
                      if (r != null)
                        await act(app, 'entity.update', {
                          'type': 'routine',
                          'id': id,
                          'patch': {'remind': false},
                        });
                      if (flag != null) await act(app, 'settings.set', {'key': flag, 'value': false}, true);
                      await settled(key);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }
    return const SizedBox();
  }
}
