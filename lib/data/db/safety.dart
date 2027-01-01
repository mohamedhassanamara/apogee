import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

import 'database.dart';

/// Before a newer version changes the shape of the database, the old one is copied next to it.
/// The copy is complete: SQLite writes it, including what was still waiting in its journal.
void keepBeforeUpgrade(File file) {
  if (!file.existsSync()) return;
  final db = sqlite3.open(file.path);
  try {
    final from = db.select('PRAGMA user_version').first.values.first! as int;
    if (from == 0 || from >= AppDatabase.version) return;
    final copy = File('${file.path}.v$from');
    if (!copy.existsSync()) db.execute('VACUUM INTO ?', [copy.path]);
  } on SqliteException {
    // A full disk must not lock anybody out: the upgrade itself only adds.
  } finally {
    db.close();
  }
}

List<File> copiesOf(File file) => [
  for (var v = 1; v < AppDatabase.version; v++)
    if (File('${file.path}.v$v').existsSync()) File('${file.path}.v$v'),
];
