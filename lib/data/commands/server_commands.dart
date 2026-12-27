import '../../domain/entities/entities.dart';
import 'commands.dart';

/// Browsers the user trusts. Only ever called by the phone itself.
void registerServer(Map<String, CommandSpec> r) {
  r['browser.trust'] = CommandSpec((tx, a) async {
    tx.undoable = false;
    final id = tx.newId();
    await tx.put(
      PairedBrowser(id: id, name: a.str('name', max: 80), tokenHash: a.str('tokenHash', max: 64), trusted: true, lastSeenAt: tx.now),
    );
    return id;
  }, laptop: false);
  r['browser.seen'] = CommandSpec((tx, a) async {
    tx.undoable = false;
    final b = await tx.store.get<PairedBrowser>(a.str('id'));
    if (b != null) await tx.put(b.copyWith(lastSeenAt: tx.now));
    return null;
  }, laptop: false);
  // The hash goes too, so the old cookie can never match again.
  r['browser.revoke'] = CommandSpec((tx, a) async {
    tx.undoable = false;
    final b = await tx.store.get<PairedBrowser>(a.str('id'));
    if (b != null) await tx.store.erase('pairedBrowser', b.id);
    return null;
  }, laptop: false);
}
