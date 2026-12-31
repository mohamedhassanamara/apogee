import '../../domain/entities/entities.dart';
import 'views.dart';

/// What the one large card on Today is about. Exactly one at a time.
enum NowKind { focus, run, capture, choose, task, done, close, closed }

class NowItem {
  const NowItem(this.kind, {this.task, this.run, this.focus, this.slot, this.alone = false});
  final NowKind kind;
  final Task? task;
  final RoutineRun? run;
  final FocusSession? focus;

  /// Place of [task] in today's plan, when it has one.
  final Slot? slot;

  /// Someone was overwhelmed and wants to see only this.
  final bool alone;
}

/// The chosen tasks in the order they make sense at [minute]: the one planned for now, then those without a time or
/// already waiting, then those planned for later today.
List<Task> orderChosen(List<Task> chosen, String day, int minute) {
  int group(Task t) {
    if (t.scheduledMin == null || t.scheduledDay != day) return 1;
    if (t.scheduledMin! > minute + 10) return 2;
    return minute < t.scheduledMin! + (t.estimateMin ?? 30) ? 0 : 1;
  }

  final open = [
    for (final (i, t) in chosen.indexed)
      if (t.status == TaskStatus.todo || t.status == TaskStatus.inbox) (i, group(t), t),
  ];
  open.sort((a, b) {
    if (a.$2 != b.$2) return a.$2.compareTo(b.$2);
    if (a.$2 == 2 && a.$3.scheduledMin != b.$3.scheduledMin) return a.$3.scheduledMin!.compareTo(b.$3.scheduledMin!);
    return a.$1.compareTo(b.$1);
  });
  return [for (final t in open) t.$3];
}

/// Something running wins. Then the moment of the day decides: choose, do, or close.
///
/// [chosen] are the tasks chosen for this day, finished ones included. [suggested] is the task yesterday's closing
/// put first; on its own it does not count as having chosen. [working] keeps the tasks on screen in the evening.
NowItem resolveNow({
  required DayPlan plan,
  required int minute,
  required List<Task> chosen,
  required bool closed,
  bool launched = false,
  String? suggested,
  String? calm,
  bool anyTasks = true,
  bool working = false,
  RoutineRun? run,
  FocusSession? focus,
}) {
  if (focus != null) return NowItem(NowKind.focus, focus: focus);
  if (run != null) return NowItem(NowKind.run, run: run);
  final order = orderChosen(chosen, plan.day, minute);
  Slot? slotOf(Task t) => plan.slots.where((s) => s.kind == 'task' && s.id == t.id).firstOrNull;
  final alone = calm == null ? null : order.where((t) => t.id == calm).firstOrNull;
  if (alone != null) return NowItem(NowKind.task, task: alone, slot: slotOf(alone), alone: true);

  if (!working) {
    if (closed) return const NowItem(NowKind.closed);
    if (minute >= plan.planDay.window.end - 60) return const NowItem(NowKind.close);
  }
  // Chose nothing, but a task has a time today: that one is still the answer.
  if (launched && chosen.isEmpty) {
    final next = plan.slots.where((s) => s.kind == 'task' && s.end > minute && s.task?.status != TaskStatus.done).firstOrNull;
    if (next?.task != null) return NowItem(NowKind.task, task: next!.task, slot: next);
  }
  final decided = launched || chosen.any((t) => t.id != suggested);
  if (chosen.isEmpty || !decided) return NowItem(anyTasks ? NowKind.choose : NowKind.capture);
  if (order.isEmpty) return const NowItem(NowKind.done);
  return NowItem(NowKind.task, task: order.first, slot: slotOf(order.first));
}
