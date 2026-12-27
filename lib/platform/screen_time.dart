import 'dart:convert';

import '../core/i18n/tr.dart';
import '../domain/screentime/screentime.dart';
import 'device.dart';

/// Where usage comes from: iOS itself, numbers typed in by hand, or a stand-in for the simulator.
enum ScreenMode { ios, manual, fake }

abstract interface class ScreenTimeProvider {
  ScreenMode get mode;
  Future<bool> allowed();

  /// Null when it worked, otherwise a short reason code.
  Future<String?> request();

  /// Lets the user choose apps for a group. Returns how many, or null when cancelled.
  Future<int?> pick(String groupId);
  Future<void> drop(String groupId);

  /// Returns what could not be set up.
  Future<List<String>> apply(Map<String, Object?> plan);
  Future<List<RawSample>> samples();
  Future<void> ack();
  Future<bool> pass(String groupId, int minutes);
  Future<String?> pendingPass();

  /// Opens everything that is closed right now.
  Future<void> lift();

  /// Part of "Delete everything".
  Future<void> forget();

  static Future<ScreenTimeProvider> choose() async => switch (await Device.call<String>('screenMode')) {
    'ios' => const IosScreenTime(),
    'simulator' => FakeScreenTime(),
    _ => const ManualScreenTime(),
  };
}

/// The user copies totals from iOS Settings once a day.
class ManualScreenTime implements ScreenTimeProvider {
  const ManualScreenTime();
  @override
  ScreenMode get mode => ScreenMode.manual;
  @override
  Future<bool> allowed() async => false;
  @override
  Future<String?> request() async => 'manual';
  @override
  Future<int?> pick(String groupId) async => null;
  @override
  Future<void> drop(String groupId) async {}
  @override
  Future<List<String>> apply(Map<String, Object?> plan) async => const [];
  @override
  Future<List<RawSample>> samples() async => const [];
  @override
  Future<void> ack() async {}
  @override
  Future<bool> pass(String groupId, int minutes) async => false;
  @override
  Future<String?> pendingPass() async => null;
  @override
  Future<void> lift() async {}
  @override
  Future<void> forget() async {}
}

class IosScreenTime implements ScreenTimeProvider {
  const IosScreenTime();
  @override
  ScreenMode get mode => ScreenMode.ios;
  @override
  Future<bool> allowed() async => await Device.call<bool>('screenAllowed') ?? false;
  @override
  Future<String?> request() => Device.call<String>('screenRequest');
  @override
  Future<int?> pick(String groupId) =>
      Device.call<int>('screenPick', {'id': groupId, 'title': tr('Choose apps'), 'done': tr('Done'), 'cancel': tr('Cancel')});
  @override
  Future<void> drop(String groupId) => Device.call('screenDrop', groupId);
  @override
  Future<List<String>> apply(Map<String, Object?> plan) async =>
      (await Device.call<List<Object?>>('screenApply', jsonEncode(plan)) ?? const []).cast<String>();
  @override
  Future<List<RawSample>> samples() async => [
    for (final s in await Device.call<List<Object?>>('screenSamples') ?? const <Object?>[]) ?RawSample.parse(s),
  ];
  @override
  Future<void> ack() => Device.call('screenAck');
  @override
  Future<bool> pass(String groupId, int minutes) async =>
      await Device.call<bool>('screenPass', {'id': groupId, 'minutes': minutes}) ?? false;
  @override
  Future<String?> pendingPass() => Device.call<String>('screenPending');
  @override
  Future<void> lift() => Device.call('screenLift');
  @override
  Future<void> forget() => Device.call('screenForget');
}

/// Behaves like iOS without blocking anything, for the simulator and for tests.
class FakeScreenTime implements ScreenTimeProvider {
  FakeScreenTime({this.permission = false, this.answer});
  bool permission;
  final String? answer;
  Map<String, Object?>? plan;
  final passes = <String, int>{};
  final _samples = <RawSample>[];
  var lifted = 0, forgotten = false;
  String? pending;

  /// As if a threshold had been reached.
  void use(String groupId, int minutes, int at, {bool fresh = false}) => _samples.add(RawSample(groupId, minutes, at, fresh: fresh));

  @override
  ScreenMode get mode => ScreenMode.fake;
  @override
  Future<bool> allowed() async => permission;
  @override
  Future<String?> request() async {
    permission = answer == null;
    return answer;
  }

  @override
  Future<int?> pick(String groupId) async => 3;
  @override
  Future<void> drop(String groupId) async {}
  @override
  Future<List<String>> apply(Map<String, Object?> p) async {
    plan = p;
    return const [];
  }

  @override
  Future<List<RawSample>> samples() async => List.of(_samples);
  @override
  Future<void> ack() async => _samples.clear();
  @override
  Future<bool> pass(String groupId, int minutes) async {
    passes[groupId] = minutes;
    return true;
  }

  @override
  Future<String?> pendingPass() async {
    final p = pending;
    pending = null;
    return p;
  }

  @override
  Future<void> lift() async => lifted++;
  @override
  Future<void> forget() async {
    forgotten = true;
    permission = false;
    plan = null;
  }
}
