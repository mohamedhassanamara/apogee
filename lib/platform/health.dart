import '../data/commands/commands.dart';
import 'device.dart';

/// Read-only import from Apple Health: sleep, workouts, steps.
abstract final class HealthImport {
  static Future<bool> available() async => await Device.call<bool>('healthAvailable') ?? false;

  /// iOS never tells whether reading was allowed, only that the question was answered.
  static Future<bool> request() async => await Device.call<bool>('healthRequest') ?? false;

  static Future<int?> stepsToday(int from) => Device.call<int>('healthSteps', from);

  static Future<void> run(AppCommands app) async {
    final s = app.settings.current;
    if (!s.flag('healthOn')) return;
    final now = app.clock.now();
    // A few days of overlap catch records that a watch delivers late. The commands ignore what is already known.
    final since = (s['healthSince'] as int? ?? now) - 3 * 86400000;
    final nights = await Device.call<List<Object?>>('healthSleep', since);
    final workouts = await Device.call<List<Object?>>('healthWorkouts', since);
    if (nights == null && workouts == null) return;
    List<Map<String, Object?>> maps(List<Object?>? l) => [for (final m in l ?? const []) (m! as Map).cast<String, Object?>()];
    if (nights?.isNotEmpty ?? false) await app.run('sleep.import', {'nights': maps(nights)});
    if (workouts?.isNotEmpty ?? false) await app.run('workout.import', {'workouts': maps(workouts)});
    await app.settings.set('healthSince', now);
  }
}
