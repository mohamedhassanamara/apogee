import '../entities/entities.dart';

/// Routine timing is always derived from stored timestamps, so it is right after a pause, a kill or a reboot.
abstract final class RoutinePlayer {
  static List<RoutineStep> stepsFor(List<RoutineStep> steps, RunVersion v) => v == RunVersion.full
      ? steps
      : [
          for (final s in steps)
            if (!s.optional && s.shortSec != 0) s,
        ];

  static int secondsOf(RoutineStep s, RunVersion v) => v == RunVersion.short ? s.shortSec ?? s.durationSec : s.durationSec;

  static int totalSec(List<RoutineStep> steps, RunVersion v) => stepsFor(steps, v).fold(0, (sum, s) => sum + secondsOf(s, v));

  static int elapsedMs(RoutineRun r, int now) {
    final e = (r.pausedAt ?? r.endedAt ?? now) - r.stepStartedAt - r.pausedMs;
    return e < 0 ? 0 : e;
  }

  /// Negative once the step runs over.
  static int remainingSec(RoutineRun r, RoutineStep s, int now) => secondsOf(s, r.version) + r.stepExtraSec - elapsedMs(r, now) ~/ 1000;

  static RoutineRun pause(RoutineRun r, int now) => r.pausedAt != null ? r : r.copyWith(pausedAt: now, status: RunStatus.paused);
  static RoutineRun resume(RoutineRun r, int now) =>
      r.pausedAt == null ? r : r.copyWith(pausedAt: null, pausedMs: r.pausedMs + now - r.pausedAt!, status: RunStatus.running);
  static RoutineRun extend(RoutineRun r, int sec) => r.copyWith(stepExtraSec: r.stepExtraSec + sec);

  /// Moves on. [done] false means skipped. Ends the run after the last step.
  static RoutineRun advance(RoutineRun r, List<RoutineStep> steps, int now, {required bool done}) {
    final list = stepsFor(steps, r.version);
    if (r.stepIndex >= list.length) return r.copyWith(status: RunStatus.done, endedAt: now);
    final id = list[r.stepIndex].id;
    final last = r.stepIndex + 1 >= list.length;
    return r.copyWith(
      doneSteps: done ? [...r.doneSteps, id] : null,
      skippedSteps: done ? null : [...r.skippedSteps, id],
      stepIndex: r.stepIndex + 1,
      stepStartedAt: now,
      stepExtraSec: 0,
      pausedAt: null,
      pausedMs: 0,
      status: last ? RunStatus.done : RunStatus.running,
      endedAt: last ? now : null,
    );
  }

  /// A run counts when most of it really happened, not when it was skipped through.
  static bool earned(RoutineRun r) => r.status == RunStatus.done && r.doneSteps.isNotEmpty && r.doneSteps.length >= r.skippedSteps.length;

  /// The version that still fits before [availableSec] runs out. Null when even the short one does not fit.
  static RunVersion? fitting(List<RoutineStep> steps, int availableSec) {
    if (totalSec(steps, RunVersion.full) <= availableSec) return RunVersion.full;
    return totalSec(steps, RunVersion.short) <= availableSec ? RunVersion.short : null;
  }
}

abstract final class FocusTimer {
  static const maxCountUpMin = 240;

  static int elapsedMs(FocusSession s, int now) {
    final e = (s.pausedAt ?? s.endedAt ?? now) - s.startedAt - s.pausedMs;
    return e < 0 ? 0 : e;
  }

  static int remainingSec(FocusSession s, int now) => s.plannedMin * 60 - elapsedMs(s, now) ~/ 1000;
  static bool isOver(FocusSession s, int now) => !s.countUp && remainingSec(s, now) <= 0;
  static int endsAt(FocusSession s) => s.startedAt + s.plannedMin * 60000 + s.pausedMs;

  /// Never more than planned, so a forgotten session cannot claim hours.
  static int focusedMin(FocusSession s, int now) {
    final m = elapsedMs(s, now) ~/ 60000;
    final cap = s.countUp ? maxCountUpMin : s.plannedMin;
    return m > cap ? cap : m;
  }

  static FocusSession pause(FocusSession s, int now) => s.pausedAt != null ? s : s.copyWith(pausedAt: now, status: RunStatus.paused);
  static FocusSession resume(FocusSession s, int now) =>
      s.pausedAt == null ? s : s.copyWith(pausedAt: null, pausedMs: s.pausedMs + now - s.pausedAt!, status: RunStatus.running);
}

/// Two screens can run the same timer while they cannot see each other. This decides what really happened.
abstract final class FocusMerge {
  /// Two clocks are never exactly equal, and a new session may begin in the second the last one ends.
  static const toleranceMs = 30000;

  static bool _open(FocusSession s) => s.status == RunStatus.running || s.status == RunStatus.paused;

  /// When the focus itself ended: a forgotten timer ends when its time was up.
  static int endOf(FocusSession s, int now) {
    final end = s.endedAt ?? now;
    if (s.countUp || s.pausedAt != null) return end;
    final planned = FocusTimer.endsAt(s);
    return end < planned ? end : planned;
  }

  static bool overlaps(FocusSession a, FocusSession b, int now) {
    final from = a.startedAt > b.startedAt ? a.startedAt : b.startedAt;
    final x = endOf(a, now), y = endOf(b, now);
    return (x < y ? x : y) - from > toleranceMs;
  }

  /// [away] changed on the laptop at [changedAt] while [here] changed on the phone. True when the laptop is right.
  /// A finish beats everything else, and of two finishes the earlier one counts.
  static bool awayWins(FocusSession here, FocusSession away, int changedAt, int now) {
    if (here.status == RunStatus.done) return away.status == RunStatus.done && endOf(away, now) < endOf(here, now);
    if (away.status == RunStatus.done) return true;
    if (!_open(here)) return false;
    return !_open(away) || changedAt > here.updatedAt;
  }
}
