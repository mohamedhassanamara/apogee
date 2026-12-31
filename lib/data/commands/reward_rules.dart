import '../../domain/entities/entities.dart';
import '../../domain/game/economy.dart';
import 'tx.dart';

/// Pays XP for [base], applying easy-day and boost factors. Zero takes the payment back.
///
/// Coins come with a completed day and a new level (see derive.dart). Actions paid coins before the clarity redesign,
/// so taking such an old payment back also takes its coins.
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
  if (amount == 0) await tx.setReward('$base:coin', LedgerKind.coin, 0, day: on, reason: reason, refId: refId);
  if (delta > 1) tx.emit('xp', {'amount': delta, 'reason': reason});
}
