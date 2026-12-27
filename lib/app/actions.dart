import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/ui.dart';
import '../data/commands/commands.dart';
import '../data/errors.dart';
import '../domain/entities/entities.dart';
import '../domain/msg.dart';
import 'providers.dart';

String trMsg(Msg m) => tr(m.text, m.args);

int xpIn(CommandResult r) => r.changes.fold(0, (s, c) {
  if (c.type != 'ledgerEntry' || c.before != null || c.after!['kind'] != LedgerKind.xp.name) return s;
  return s + (c.after!['amount']! as int);
});

/// Runs a command from the phone UI: feedback, an undo offer, and errors in words. Returns null when it was refused.
Future<CommandResult?> act(AppCommands app, String name, [Map<String, Object?> args = const {}, bool quiet = false]) async {
  try {
    final r = await app.run(name, args);
    final xp = xpIn(r);
    if (xp > 0) {
      Feedbacks.done();
    } else if (!quiet) {
      Feedbacks.light();
    }
    if (!quiet && r.label.text.isNotEmpty) {
      toast(
        xp > 0 ? '${trMsg(r.label)}  ·  ${tr('+{n} XP', {'n': xp})}' : trMsg(r.label),
        action: r.undoable ? tr('Undo') : null,
        onAction: r.undoable ? () => act(app, 'undo', {'opId': r.opId}, true) : null,
      );
    }
    return r;
  } on AppError catch (e) {
    toastError(tr(e.message));
    return null;
  }
}

extension Act on WidgetRef {
  AppCommands get app => read(appProvider);
  Future<CommandResult?> act(String name, [Map<String, Object?> args = const {}, bool quiet = false]) => _act(app, name, args, quiet);
  Future<CommandResult?> set(String key, Object? value) => _act(app, 'settings.set', {'key': key, 'value': value}, true);
  Future<CommandResult?> patch(Entity e, Map<String, Object?> patch) =>
      act('entity.update', {'type': e.entityType, 'id': e.id, 'patch': patch}, true);
}

Future<CommandResult?> _act(AppCommands app, String n, Map<String, Object?> a, bool q) => act(app, n, a, q);
