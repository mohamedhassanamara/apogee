import 'commands.dart';

/// Which tutorials were finished and offered. Nothing else is remembered about learning.
void registerLearn(Map<String, CommandSpec> r) {
  Future<void> add(Tx tx, String key, String id) async {
    await tx.settings.set(key, {...tx.prefs.strings(key), id}.toList());
    tx
      ..undoable = false
      ..emit('settings', {'key': key});
  }

  r['learn.done'] = CommandSpec((tx, a) async {
    await add(tx, 'learned', a.str('id', max: 40));
    return null;
  });

  // Shown once, and the only tip of its day.
  r['learn.offer'] = CommandSpec((tx, a) async {
    await add(tx, 'offered', a.str('id', max: 40));
    await tx.settings.set('tipDay', tx.today);
    return null;
  });
}
