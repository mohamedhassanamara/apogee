import '../entities/entities.dart';
import '../msg.dart';

/// The fixed list of moments a rule can wait for. All of them happen inside the app,
/// because iOS wakes nobody up for a clock time while the app sleeps.
enum RuleTrigger { routineDone, habitKept, taskDone, focusDone, launch, landing }

enum RuleAction { startFocus, startRoutine, createTask, logHabit }

/// Something that just happened and may set off a rule.
class RuleMoment {
  const RuleMoment(this.trigger, {this.refId, this.areaId});
  final RuleTrigger trigger;

  /// The routine, habit or task.
  final String? refId;
  final String? areaId;
}

abstract final class Rules {
  /// A rule may set off another one, but a chain ends here and never visits the same rule twice.
  static const maxChain = 3;

  /// Runs of one rule on one day.
  static const maxPerDay = 10;

  static bool matches(Rule r, RuleMoment m) {
    if (!r.enabled || r.trigger != m.trigger.name) return false;
    final a = r.triggerArgs ?? const {};
    return switch (m.trigger) {
      RuleTrigger.routineDone => a['routineId'] == null || a['routineId'] == m.refId,
      RuleTrigger.habitKept => a['habitId'] == null || a['habitId'] == m.refId,
      RuleTrigger.taskDone => a['areaId'] == null || a['areaId'] == m.areaId,
      _ => true,
    };
  }

  /// Rules whose action can set off a rule again, following only what happens without a person.
  static bool loops(Rule from, Iterable<Rule> all) {
    final seen = <String>{};
    bool reaches(Rule r) {
      if (r.action != RuleAction.logHabit.name) return false;
      final m = RuleMoment(RuleTrigger.habitKept, refId: r.actionArgs?['habitId'] as String?);
      for (final n in [from, ...all.where((x) => x.id != from.id)]) {
        if (!matches(n, m)) continue;
        if (n.id == from.id) return true;
        if (seen.add(n.id) && reaches(n)) return true;
      }
      return false;
    }

    return reaches(from);
  }

  static const reasons = (
    tooOften: Msg('Stopped: this rule already ran {n} times today.'),
    chain: Msg('Stopped: rules were setting each other off.'),
    focusBusy: Msg('Skipped: a focus session was already running.'),
    routineBusy: Msg('Skipped: a routine was already running.'),
    alreadyKept: Msg('Skipped: the habit was already kept today.'),
    alreadyThere: Msg('Skipped: this task is already on the list.'),
  );
}
