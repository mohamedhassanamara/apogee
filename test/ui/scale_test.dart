import 'package:apogee/data/dev/seeder.dart';
import 'package:apogee/data/read/views.dart';
import 'package:apogee/domain/time/day.dart';
import 'package:apogee/features/tasks/task_row.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

/// 5,000 tasks. Unoptimised code and a slow machine must still stay far inside limits that a person would notice.
void main() {
  testWidgets('5,000 tasks: quick answers and only visible rows are built', (t) async {
    final u = await UiHarness.start(t);
    final app = u.h.app, times = <String, int>{};
    await u.real(() => seedDemo(app, days: 20, extraTasks: 5000));
    Future<void> time(String n, Future<Object?> Function() f) => u.real(() async {
      final w = Stopwatch()..start();
      await f();
      times[n] = w.elapsedMilliseconds;
    });
    final v = Views(app), today = app.clock.today;
    await time('week', () => v.days(today, Day.add(today, 6)));
    await time('autoPlan', () => v.autoPlan(from: today, to: Day.add(today, 6)));
    await time('facts', v.facts);
    await time('goals', v.goals);
    final id = (await u.real(() => app.store.rows("SELECT id FROM tasks WHERE status = 'todo' AND deleted_at IS NULL LIMIT 1")))
        .single['id'];
    await time('complete', () => app.run('task.complete', {'id': id}));
    await u.go('/plan');
    final built = find.byType(TaskRow, skipOffstage: false).evaluate().length;
    expect(built, inInclusiveRange(1, 40));
    final w = Stopwatch()..start();
    for (var i = 0; i < 30; i++) {
      await t.drag(find.byType(Scrollable).hitTestable().last, const Offset(0, -500));
      await t.pump(const Duration(milliseconds: 16));
    }
    times['scroll frame'] = w.elapsedMilliseconds ~/ 30;
    debugPrint('5,000 tasks, ms: $times, rows built: $built');
    for (final e in times.entries) {
      expect(e.value, lessThan(e.key == 'autoPlan' ? 1500 : 600), reason: e.key);
    }
    await u.end();
  }, timeout: const Timeout(Duration(minutes: 1)));
}
