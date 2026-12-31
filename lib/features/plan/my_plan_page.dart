import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../app/screen_service.dart';
import '../../app/services.dart';
import '../../core/ui.dart';
import '../../domain/content/obstacles.dart';
import '../../domain/content/tools.dart';
import '../../domain/entities/entities.dart';
import '../../domain/time/day.dart';
import '../../platform/screen_time.dart';
import '../onboarding/welcome_page.dart' show OptionTile;
import '../tasks/pickers.dart';
import '../tasks/stuck.dart' show OneLine;

/// "Your plan" on one page. Every line shows what is really set right now, and changing it changes that.
class MyPlanPage extends ConsumerWidget {
  const MyPlanPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider), p = s.map('myPlan'), today = ref.watch(todayProvider), app = ref.app;
    String text(String k) => p[k] as String? ?? '';
    final goal = ref.watch(goalsProvider).value?.where((g) => g.goal.id == p['goalId']).firstOrNull?.goal;
    final task = p['taskId'] == null ? null : ref.watch(taskProvider(p['taskId']! as String)).value;
    final open = task != null && (task.status == TaskStatus.todo || task.status == TaskStatus.inbox);
    final o = obstacleOf(p['obstacle']), blocks = ref.watch(screenStatusProvider).mode != ScreenMode.manual;
    final chooseMin = s['chooseMin'] as int?, notes = s.flag('notifyOn');
    Future<void> save(Map<String, Object?> v) => act(app, 'myPlan.save', {'plan': v}, true);

    Future<void> ask(String title, String hint, String value, Future<void> Function(String) onSave) => showAppSheet<void>(
      context,
      title: title,
      builder: (_) => OneLine(hint: hint, action: tr('Save'), value: value, onSave: onSave),
    );

    Future<void> setGoal(String v) async {
      if (goal != null) {
        await ref.patch(goal, {'title': v});
        return save({'goal': v});
      }
      final r = await act(app, 'entity.create', {
        'type': 'goal',
        'data': {'title': v, 'mode': GoalMode.tasks.name, 'startDay': today},
      }, true);
      if (r != null) await save({'goal': v, 'goalId': (r.value! as Map)['id']});
    }

    Future<void> setStep(String v) async {
      if (open) {
        await ref.patch(task, {'title': v});
        return save({'step': v});
      }
      final r = await act(app, 'task.capture', {
        'text': v,
        'data': {'goalId': ?goal?.id},
      }, true);
      if (r != null) await save({'step': v, 'taskId': (r.value! as Map)['id']});
    }

    Future<void> setWhen() async {
      if (!open) return toast(tr('Write down the next small step first.'));
      final day = await pickDay(context, title: tr('Which day?'), today: today, value: task.scheduledDay, clearable: false);
      if (day?.value == null || !context.mounted) return;
      final min = await pickTime(context, title: tr('What time?'), initial: task.scheduledMin ?? 18 * 60);
      await act(app, 'task.schedule', {'id': task.id, 'day': day!.value, 'min': ?min}, true);
      await save({'day': day.value, 'min': min});
    }

    Future<void> setObstacle() => showAppSheet<void>(
      context,
      title: tr('What usually gets in your way?'),
      builder: (sheet) => Column(
        children: [
          for (final x in obstacles)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.sm),
              child: OptionTile(
                title: trMsg(x.title),
                on: x.key == o?.key,
                onTap: () async {
                  Navigator.pop(sheet);
                  for (final e in x.settings.entries) {
                    await ref.set(e.key, e.value);
                  }
                  if (x.tool != null) await act(app, 'tool.set', {'tool': x.tool!.name, 'on': true}, true);
                  await save({'obstacle': x.key});
                },
              ),
            ),
        ],
      ),
    );

    return AppPage(
      title: tr('Your plan'),
      subtitle: tr('Tap a line to change it.'),
      bottomPadding: Space.xxxl,
      children: [
        RowGroup(
          children: [
            ListRow(
              icon: LucideIcons.flag,
              title: goal?.title ?? (text('goal').isEmpty ? tr('Not decided yet') : text('goal')),
              detail: tr('What I want to achieve'),
              chevron: true,
              onTap: () => ask(tr('What do you want to achieve?'), tr('For example: pass my exams'), goal?.title ?? text('goal'), setGoal),
            ),
            ListRow(
              icon: open || text('step').isEmpty ? LucideIcons.footprints : LucideIcons.check,
              title: open ? task.title : (text('step').isEmpty ? tr('Not decided yet') : tr('Done. What is the next one?')),
              detail: tr('My next small step'),
              chevron: true,
              onTap: () =>
                  ask(tr('What is the next small step?'), tr('Something you can finish in one go'), open ? task.title : '', setStep),
            ),
            ListRow(
              icon: LucideIcons.calendarClock,
              title: !open || task.scheduledDay == null
                  ? tr('No day yet')
                  : [dayName(task.scheduledDay!, today), if (task.scheduledMin != null) hhmm(task.scheduledMin!)].join('  ·  '),
              detail: tr('When'),
              chevron: true,
              onTap: setWhen,
            ),
            ListRow(
              icon: LucideIcons.mapPin,
              title: text('where').isEmpty ? tr('Not decided yet') : text('where'),
              detail: tr('Where'),
              chevron: true,
              onTap: () => ask(tr('Where will you work on it?'), tr('At the kitchen table'), text('where'), (v) => save({'where': v})),
            ),
            ListRow(
              icon: LucideIcons.construction,
              title: o == null ? tr('Not decided yet') : trMsg(o.title),
              detail: tr('What usually gets in my way'),
              chevron: true,
              onTap: setObstacle,
            ),
          ],
        ),
        SectionHeader(tr('What Apogee does about it')),
        RowGroup(
          children: [
            if (o != null && !(o.tool != null && !s.tool(o.tool!)))
              ListRow(
                icon: LucideIcons.check,
                iconColor: context.c.successText,
                title: trMsg(blocks ? o.help : o.helpWithout ?? o.help),
                chevron: o.tool != null,
                onTap: o.tool == null ? null : () => context.push(toolInfo(o.tool!).path),
              ),
            if (o?.tool != null && !s.tool(o!.tool!))
              ListRow(
                icon: LucideIcons.blocks,
                title: tr('{tool} is off right now', {'tool': trMsg(toolInfo(o.tool!).title)}),
                chevron: true,
                onTap: () => context.push('/tool/${o.tool!.name}'),
              ),
            SwitchRow(
              icon: LucideIcons.bell,
              title: tr('Remind me to choose my 3'),
              value: notes && s.flag('morningBrief'),
              onChanged: (v) async {
                if (v && !await ensureNotifications(context, ref, why: tr('One reminder in the morning, so your plan is not forgotten.')))
                  return;
                await act(app, 'settings.set', {'key': 'morningBrief', 'value': v}, true);
              },
            ),
            if (notes && s.flag('morningBrief'))
              ListRow(
                title: chooseMin == null ? tr('Shortly after you wake up') : tr('At {time}', {'time': hhmm(chooseMin)}),
                detail: tr('When to remind me'),
                chevron: true,
                onTap: () async {
                  final v = await pickTime(context, title: tr('Remind me to choose my 3'), initial: chooseMin ?? 8 * 60);
                  if (v != null) await act(app, 'settings.set', {'key': 'chooseMin', 'value': v}, true);
                },
              ),
          ],
        ),
      ],
    );
  }
}
