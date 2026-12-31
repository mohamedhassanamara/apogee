import '../store.dart';

/// "Getting set up": the first days, in the order that helps. [tool] is known from the settings.
enum FirstStep { finish, choose, close, tool, reset, laptop }

abstract final class FirstSteps {
  /// What was really done, read from the data itself.
  static Future<Set<FirstStep>> read(EntityStore store) async {
    Future<bool> any(String sql) async => (await store.scalar('SELECT EXISTS($sql)')) == 1;
    return {
      if (await any("SELECT 1 FROM tasks WHERE status = 'done'")) FirstStep.finish,
      if (await any("SELECT 1 FROM check_ins WHERE kind = 'morning'")) FirstStep.choose,
      if (await any("SELECT 1 FROM check_ins WHERE kind = 'evening'")) FirstStep.close,
      if (await any('SELECT 1 FROM reviews WHERE completed_at IS NOT NULL')) FirstStep.reset,
      if (await any('SELECT 1 FROM paired_browsers')) FirstStep.laptop,
    };
  }
}
