import '../../domain/entities/entities.dart';
import 'views.dart';

enum NowKind { focus, run, launch, landing, routine, task, block, suggestion, later, clear }

/// The one thing the Today screen puts first.
class NowItem {
  const NowItem(this.kind, {this.slot, this.task, this.run, this.focus, this.late = false});
  final NowKind kind;
  final Slot? slot;
  final Task? task;
  final RoutineRun? run;
  final FocusSession? focus;

  /// Its time has already begun a while ago.
  final bool late;
}

/// Something running wins, then the start or end of the day, then the plan, then the best open task.
NowItem resolveNow({
  required DayPlan plan,
  required int minute,
  required List<Task> priorities,
  required bool launched,
  required bool landed,
  required Set<String> doneRoutines,
  RoutineRun? run,
  FocusSession? focus,
}) {
  if (focus != null) return NowItem(NowKind.focus, focus: focus);
  if (run != null) return NowItem(NowKind.run, run: run);
  final wake = plan.planDay.window.start, windDown = plan.planDay.window.end;
  if (!launched && minute >= wake - 90 && minute < 14 * 60) return const NowItem(NowKind.launch);
  if (!landed && minute >= windDown - 60) return const NowItem(NowKind.landing);

  bool open(Slot s) => switch (s.kind) {
    'task' => s.task!.status != TaskStatus.done,
    'routine' => !doneRoutines.contains(s.id),
    _ => true,
  };
  final current = plan.slots.where((s) => s.start <= minute && s.end > minute && open(s)).toList();
  // A block such as lunch is context, a task or routine inside it is something to do.
  final doing = current.where((s) => s.kind != 'block').firstOrNull ?? current.firstOrNull;
  if (doing != null) {
    return NowItem(
      switch (doing.kind) {
        'task' => NowKind.task,
        'routine' => NowKind.routine,
        _ => NowKind.block,
      },
      slot: doing,
      task: doing.task,
      late: minute - doing.start > 10,
    );
  }
  final missed = plan.slots.where((s) => s.kind == 'task' && open(s) && s.end <= minute).firstOrNull;
  final next = plan.slots.where((s) => s.start > minute && open(s)).firstOrNull;
  if (next != null && next.start - minute <= 10) return NowItem(NowKind.later, slot: next, task: next.task);
  final best = priorities
      .where((t) => t.status == TaskStatus.todo && (t.scheduledMin == null || t.scheduledDay != plan.day || t.scheduledMin! <= minute))
      .firstOrNull;
  final task =
      best ??
      missed?.task ??
      (plan.untimed.where((t) => t.status == TaskStatus.todo).toList()..sort((a, b) => b.priority.compareTo(a.priority))).firstOrNull;
  if (task != null) return NowItem(NowKind.suggestion, task: task, slot: next);
  if (next != null) return NowItem(NowKind.later, slot: next, task: next.task);
  return const NowItem(NowKind.clear);
}
