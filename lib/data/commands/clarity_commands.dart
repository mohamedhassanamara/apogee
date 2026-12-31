import '../../domain/content/tools.dart';
import '../../domain/entities/entities.dart';
import '../../domain/time/day.dart';
import '../errors.dart';
import 'commands.dart';
import 'task_commands.dart';

/// Raise it when the structure changes again and existing phones have to be told.
const clarityVersion = 1;

/// Tools with something in them. Nobody loses sight of what they already use.
Future<Set<ToolKey>> toolsInUse(Tx tx) async {
  Future<bool> any(String sql) async => await tx.store.scalar('SELECT EXISTS($sql)') > 0;
  final notes = tx.prefs.flag('notifyOn') && tx.prefs.flag('windDownNote');
  return {
    if (await any('SELECT 1 FROM habits WHERE deleted_at IS NULL')) ToolKey.habits,
    if (await any('SELECT 1 FROM routines WHERE deleted_at IS NULL')) ToolKey.routines,
    if (notes ||
        await any('SELECT 1 FROM sleep_logs WHERE deleted_at IS NULL') ||
        await any('SELECT 1 FROM sleep_plans WHERE alarm_on = 1 AND deleted_at IS NULL'))
      ToolKey.sleep,
    if (await any('SELECT 1 FROM screen_groups WHERE deleted_at IS NULL')) ToolKey.social,
    if (await any('SELECT 1 FROM books WHERE deleted_at IS NULL')) ToolKey.reading,
    if (await any('SELECT 1 FROM workouts WHERE deleted_at IS NULL')) ToolKey.sport,
    if (await any('SELECT 1 FROM work_sessions WHERE deleted_at IS NULL')) ToolKey.work,
  };
}

/// Moves a phone that used Apogee before the redesign to the new structure. Adds settings, changes no record.
/// Also runs after an older backup was restored.
Future<void> adoptClarity(Tx tx) async {
  if (tx.prefs.integer('clarity') >= clarityVersion || !tx.prefs.flag('onboarded')) return;
  final used = await toolsInUse(tx);
  await tx.settings.set('tools', [
    for (final t in ToolKey.values)
      if (used.contains(t) || tx.prefs.tool(t)) t.name,
  ]);
  // Someone who knows the app needs no first steps, only the news.
  await tx.settings.set('setupOff', true);
  await tx.settings.set('whatChanged', true);
  await tx.settings.set('clarity', clarityVersion);
  tx.emit('settings', {'key': 'tools'});
}

const _belongsTo = {
  'habit': ToolKey.habits,
  'routine': ToolKey.routines,
  'sleepLog': ToolKey.sleep,
  'screenGroup': ToolKey.social,
  'book': ToolKey.reading,
  'workout': ToolKey.sport,
  'workSession': ToolKey.work,
};

/// Whoever puts something into a tool wants to see it, also when it came from the laptop or an imported plan.
/// Records that arrive by themselves from Apple Health switch nothing on.
Future<void> openUsedTools(Tx tx) async {
  final on = tx.prefs.strings('tools').toSet();
  final fresh = {
    for (final c in tx.changes.values)
      if (c.before == null && c.after?['deletedAt'] == null && c.after?['source'] != DataSource.health.name) ?_belongsTo[c.type]?.name,
  }.difference(on);
  if (fresh.isEmpty) return;
  await tx.settings.set('tools', [
    for (final t in ToolKey.values)
      if (on.contains(t.name) || fresh.contains(t.name)) t.name,
  ]);
  tx.emit('settings', {'key': 'tools'});
}

void registerClarity(Map<String, CommandSpec> r) {
  Future<void> set(Tx tx, String key, Object? value) async {
    await tx.settings.set(key, value);
    tx
      ..undoable = false
      ..emit('settings', {'key': key});
  }

  r['tool.set'] = CommandSpec((tx, a) async {
    final t = a.choice('tool', ToolKey.values), on = a.flag('on', or: true);
    final now = tx.prefs.strings('tools');
    await set(tx, 'tools', [
      for (final k in ToolKey.values)
        if (k == t ? on : now.contains(k.name)) k.name,
    ]);
    tx.say(on ? '{tool} added' : '{tool} is off. Everything you entered stays.', {'tool': toolInfo(t).title.text});
    return null;
  }, laptop: false);

  // "I'm overwhelmed": everything is written down, one thing stays on screen.
  r['calm.start'] = CommandSpec((tx, a) async {
    final id = a.str('taskId'), t = await tx.need<Task>(id);
    if (t.status == TaskStatus.done || t.status == TaskStatus.dropped) throw const InvalidInput('Choose an open task', 'taskId');
    final chosen = await tx.store.list<Task>(where: "focus_day = ? AND status <> 'done'", args: [tx.today], order: 'sort_order');
    if (!chosen.any((x) => x.id == id)) {
      await setFocus(tx, [id, for (final x in chosen.take(maxPriorities - 1)) x.id], tx.today);
    }
    await set(tx, 'calm', {'day': tx.today, 'taskId': id});
    tx.say('Only one thing now. The rest is safe.');
    return null;
  });
  r['calm.end'] = CommandSpec((tx, a) async {
    await set(tx, 'calm', const <String, Object?>{});
    tx.say('Everything is back');
    return null;
  });

  r['learn.done'] = CommandSpec((tx, a) async {
    final id = a.str('id', max: 40);
    await set(tx, 'learned', {...tx.prefs.strings('learned'), id}.toList());
    return null;
  });

  // Shown once, and the only tip of its day.
  r['learn.offer'] = CommandSpec((tx, a) async {
    final id = a.str('id', max: 40);
    await set(tx, 'offered', {...tx.prefs.strings('offered'), id}.toList());
    await set(tx, 'tipDay', tx.today);
    return null;
  }, laptop: true);

  // One personal plan. Every line is kept by a real setting, which is written in the same step.
  r['myPlan.save'] = CommandSpec((tx, a) async {
    final p = a.map('plan');
    String? text(String k) {
      final v = p[k];
      return v is String && v.trim().isNotEmpty ? v.trim().substring(0, v.trim().length.clamp(0, 300)) : null;
    }

    final min = p['min'], day = p['day'];
    if (min != null && (min is! int || min < 0 || min > 1439)) throw const InvalidInput('Invalid time', 'min');
    if (day != null && (day is! String || !Day.isValid(day))) throw const InvalidInput('Invalid day', 'day');
    await set(tx, 'myPlan', {
      ...tx.prefs.map('myPlan'),
      for (final k in const ['goal', 'step', 'where', 'obstacle', 'help', 'taskId', 'goalId'])
        if (p.containsKey(k)) k: text(k),
      if (p.containsKey('min')) 'min': min,
      if (p.containsKey('day')) 'day': day,
    });
    tx.say('Plan saved');
    return null;
  }, laptop: false);
}

/// The task that stands alone while someone is overwhelmed, null on every other day.
String? calmTaskId(Map<String, Object?> calm, String today) => calm['day'] == today ? calm['taskId'] as String? : null;
