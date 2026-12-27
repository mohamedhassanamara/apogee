import 'dart:async';

import '../domain/sleep/alarms.dart';
import 'device.dart';

/// system: AlarmKit, rings through Silent mode and Focus. notification: older iOS, can be silenced.
enum AlarmMode { system, notification }

enum AlarmAccess { unknown, granted, denied }

/// The iOS alarm bridge. Without a native side (tests) it reports the notification fallback.
class AlarmBridge {
  const AlarmBridge();

  Future<AlarmMode> mode() async => await Device.call<bool>('alarmKit') ?? false ? AlarmMode.system : AlarmMode.notification;
  Future<AlarmAccess> access() async => _access(await Device.call<String>('alarmAccess'));
  Future<AlarmAccess> request() async => _access(await Device.call<String>('alarmRequest'));
  static AlarmAccess _access(String? s) => AlarmAccess.values.asNameMap()[s] ?? AlarmAccess.unknown;

  /// Replaces every wake alarm. Returns false when iOS refused one of them.
  Future<bool> set(
    List<AlarmSpec> alarms, {
    required String title,
    required String stop,
    required bool wakeCheck,
    required String checkTitle,
  }) async =>
      await Device.call<bool>('alarmSet', {
        'alarms': [for (final a in alarms) a.toJson()],
        'title': title,
        'stop': stop,
        'wakeCheck': wakeCheck,
        'checkTitle': checkTitle,
      }) ??
      false;

  /// When the last alarm was stopped and the wake check is still open (epoch ms).
  Future<int?> pendingCheck() => Device.call<int>('alarmPendingCheck');
  Future<void> checkDone() => Device.call('alarmCheckDone');
}
