import '../../domain/entities/entities.dart';
import '../../domain/game/economy.dart';
import 'tx.dart';

/// Pays XP and the matching coins for [base], applying low-power and boost factors. Zero takes the payment back.
Future<void> pay(Tx tx, String base, int xp, {String? day, String reason = '', String? refId}) async {
  final on = day ?? tx.today;
  var amount = xp;
  if (xp > 1) {
    final s = (await tx.store.list<DaySummary>(where: 'logical_day = ?', args: [on])).firstOrNull;
    if (s?.lowPower ?? false) amount = (amount * Economy.lowPowerFactor).round();
    final boost = await tx.store.scalar(
      "SELECT COUNT(*) FROM shop_items WHERE kind = 'boost' AND last_bought_day = ? AND deleted_at IS NULL",
      [on],
    );
    if (boost > 0) amount = (amount * Economy.boostFactor).round();
  }
  final delta = await tx.setReward(base, LedgerKind.xp, amount, day: on, reason: reason, refId: refId);
  await tx.setReward('$base:coin', LedgerKind.coin, Economy.coinsFor(amount), day: on, reason: reason, refId: refId);
  if (delta > 1) tx.emit('xp', {'amount': delta, 'reason': reason});
}
