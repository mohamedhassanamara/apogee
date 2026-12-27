import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/automation/rules.dart';
import '../../domain/entities/entities.dart';
import '../../domain/time/day.dart';

final _rulesProvider = FutureProvider.autoDispose((ref) => ref.listOf<Rule>('rule', order: 'created_at'));
final _runsProvider = FutureProvider.autoDispose((ref) => ref.listOf<RuleRun>('ruleRun', order: 'at DESC'));

/// "When I finish "Slow start", start 50 minutes of focus." The Rule Builder on the laptop says it in the same words.
String ruleSentence(
  Rule r, {
  required Map<String, String> routines,
  required Map<String, String> habits,
  required Map<String, String> areas,
}) {
  final t = r.triggerArgs ?? const {}, a = r.actionArgs ?? const {}, gone = tr('something deleted');
  final when = switch (RuleTrigger.values.byName(r.trigger)) {
    RuleTrigger.routineDone =>
      t['routineId'] == null ? tr('I finish a routine') : tr('I finish "{title}"', {'title': routines[t['routineId']] ?? gone}),
    RuleTrigger.habitKept => t['habitId'] == null ? tr('I keep a habit') : tr('I keep "{title}"', {'title': habits[t['habitId']] ?? gone}),
    RuleTrigger.taskDone =>
      t['areaId'] == null ? tr('I complete a task') : tr('I complete a task in {area}', {'area': areas[t['areaId']] ?? gone}),
    RuleTrigger.focusDone => tr('a focus session ends'),
    RuleTrigger.launch => tr('I finish the morning launch'),
    RuleTrigger.landing => tr('I finish the evening landing'),
  };
  final then = switch (RuleAction.values.byName(r.action)) {
    RuleAction.startFocus => tr('start {n} minutes of focus', {'n': a['plannedMin'] ?? 0}),
    RuleAction.startRoutine => tr('start "{title}"', {'title': routines[a['routineId']] ?? gone}),
    RuleAction.createTask => tr('add the task "{title}"', {'title': a['title'] ?? ''}),
    RuleAction.logHabit => tr('keep "{title}"', {'title': habits[a['habitId']] ?? gone}),
  };
  return tr('When {when}, {then}.', {'when': when, 'then': then});
}

/// The stored sentence of one run, in the language of today.
String ruleMessage(String json) {
  final m = (jsonDecode(json) as Map).cast<String, Object?>();
  return tr(m['text']! as String, {for (final e in ((m['args'] as Map?) ?? const {}).entries) e.key as String: e.value as Object});
}

/// What runs by itself. Rules are built on the laptop, but can be seen and switched off here at any time.
class AutomationsPage extends ConsumerWidget {
  const AutomationsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rules = ref.watch(_rulesProvider).value, runs = ref.watch(_runsProvider).value ?? const <RuleRun>[];
    final routines = {for (final r in ref.watch(routinesProvider).value ?? const <Routine>[]) r.id: r.title};
    final habits = {for (final h in ref.watch(habitsProvider).value ?? const <Habit>[]) h.id: h.title};
    final areas = {for (final a in ref.watch(areaMapProvider).values) a.id: a.name};
    final names = {for (final r in rules ?? const <Rule>[]) r.id: r.name};
    final clock = ref.app.clock, today = ref.watch(todayProvider);
    return AppPage(
      title: tr('Automations'),
      subtitle: tr('Small rules that run when something happens in Apogee.'),
      children: [
        if (rules != null && rules.isEmpty)
          EmptyState(
            icon: LucideIcons.zap,
            title: tr('No rules yet'),
            body: tr('Build them on a laptop in Mission Control, in the Rule Builder. A trial run shows what a rule would have done.'),
            action: tr('Open Mission Control'),
            onAction: () => context.push('/mission'),
          )
        else if (rules != null) ...[
          RowGroup(
            children: [
              for (final r in rules)
                SwitchRow(
                  title: r.name,
                  detail: ruleSentence(r, routines: routines, habits: habits, areas: areas),
                  value: r.enabled,
                  onChanged: (v) => ref.act('entity.update', {
                    'type': 'rule',
                    'id': r.id,
                    'patch': {'enabled': v},
                  }),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(Space.md),
            child: Text(tr('Change or add rules on a laptop, in the Rule Builder of Mission Control.'), style: context.t.caption),
          ),
          SectionHeader(tr('What rules did')),
          if (runs.isEmpty)
            AppCard(child: Text(tr('Nothing yet. Every run appears here, also the ones that were skipped.'), style: context.t.secondary))
          else
            RowGroup(
              children: [
                for (final x in runs.take(20))
                  ListRow(
                    icon: x.ok ? LucideIcons.circleCheck : LucideIcons.circleMinus,
                    iconColor: x.ok ? context.c.successText : context.c.textMuted,
                    title: ruleMessage(x.message),
                    detail:
                        '${names[x.ruleId] ?? tr('A deleted rule')}  ·  ${dayName(clock.dayOf(x.at), today)}, ${hhmm(clock.minuteOf(x.at))}',
                  ),
              ],
            ),
        ],
      ],
    );
  }
}
