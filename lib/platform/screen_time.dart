import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import '../core/i18n/tr.dart';
import '../domain/screentime/screentime.dart';
import '../domain/screentime/usage.dart';
import 'device.dart';

/// Where usage comes from: iOS itself, the usage statistics of Android, numbers typed in by hand, or a stand-in for the simulator.
enum ScreenMode { ios, android, manual, fake }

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

  /// What was measured. [days] are the logical days (from, to) that may still change, for a system that is asked instead of telling.
  Future<List<RawSample>> samples(List<(int, int)> days);
  Future<void> ack();
  Future<bool> pass(String groupId, int minutes);
  Future<String?> pendingPass();

  /// Opens everything that is closed right now.
  Future<void> lift();

  /// Part of "Delete everything".
  Future<void> forget();

  static Future<ScreenTimeProvider> choose() async => switch (await Device.call<String>('screenMode')) {
    'ios' => const IosScreenTime(),
    'android' => const AndroidScreenTime(),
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
  Future<List<RawSample>> samples(List<(int, int)> days) async => const [];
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
  Future<List<RawSample>> samples(List<(int, int)> days) async => [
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

class PhoneApp {
  const PhoneApp(this.id, this.name, this.icon);
  final String id, name;
  final Uint8List icon;
}

/// The apps of one group, and since when. Earlier days keep what was measured with the apps of that time.
class AppChoice {
  const AppChoice(this.apps, this.since);
  final Set<String> apps;
  final int since;
}

/// Android keeps usage by itself and is asked whenever Apogee opens. Nothing is ever closed here.
/// Which apps belong to a group stays in the storage of the system side: not in the database, an export or Mission Control.
class AndroidScreenTime implements ScreenTimeProvider {
  const AndroidScreenTime();

  /// An app opened up to this long before a day began is still counted from its first minute.
  static const _before = 6 * 3600000;

  @override
  ScreenMode get mode => ScreenMode.android;
  @override
  Future<bool> allowed() async => await Device.call<bool>('screenAllowed') ?? false;
  @override
  Future<String?> request() => Device.call<String>('screenRequest');

  /// Android has no such page, so Apogee shows its own list. See `chooseApps`.
  @override
  Future<int?> pick(String groupId) async => null;

  Future<List<PhoneApp>> apps() async => [
    for (final a in await Device.call<List<Object?>>('screenApps') ?? const <Object?>[])
      if (a case {'id': final String id, 'name': final String name, 'icon': final Uint8List icon}) PhoneApp(id, name, icon),
  ];

  Future<Map<String, AppChoice>> chosen() async {
    final raw = await Device.call<String>('screenChosen');
    return {
      if (raw != null)
        for (final MapEntry(:key, :value) in (jsonDecode(raw) as Map).entries)
          key as String: AppChoice({...((value as Map)['apps'] as List).cast<String>()}, value['since'] as int),
    };
  }

  Future<void> _keep(Map<String, AppChoice> all) => Device.call(
    'screenChoose',
    jsonEncode({
      for (final MapEntry(:key, :value) in all.entries)
        key: {
          'apps': [...value.apps],
          'since': value.since,
        },
    }),
  );

  Future<void> choose(String groupId, Set<String> apps, {required int now}) async =>
      _keep({...await chosen(), groupId: AppChoice(apps, now)}..removeWhere((_, c) => c.apps.isEmpty));

  @override
  Future<void> drop(String groupId) async => _keep(
    await chosen()
      ..remove(groupId),
  );
  @override
  Future<List<String>> apply(Map<String, Object?> plan) async => const [];

  @override
  Future<List<RawSample>> samples(List<(int, int)> days) async {
    final groups = await chosen();
    if (groups.isEmpty || days.isEmpty) return [];
    final since = groups.values.map((c) => c.since).reduce(math.min);
    final open = [
      for (final d in days)
        if (d.$2 >= since) d,
    ];
    if (open.isEmpty) return [];
    final raw = await Device.call<Map<Object?, Object?>>('screenEvents', {
      'from': open.map((d) => d.$1).reduce(math.min) - _before,
      'apps': [
        ...{for (final c in groups.values) ...c.apps},
      ],
    });
    if (raw case {
      'kinds': final List<int> kinds,
      'times': final List<int> times,
      'pages': final List<int> pages,
      'names': final List<Object?> names,
    }) {
      final events = [
        for (var i = 0; i < kinds.length; i++)
          if ('${names[pages[i]]}'.split('/') case final n) UsageEvent(UsageKind.values[kinds[i]], times[i], n.first, n.last),
      ];
      final now = open.map((d) => d.$2).reduce(math.max);
      return [
        for (final MapEntry(key: id, value: c) in groups.entries)
          if ([
                for (final d in open)
                  if (d.$2 >= c.since) d,
              ]
              case final mine)
            for (final (i, ms) in UsageMeter.onScreen(events, c.apps, mine, now: now).indexed)
              if (ms >= 60000) RawSample(id, ms ~/ 60000, mine[i].$2),
      ];
    }
    return [];
  }

  @override
  Future<void> ack() async {}
  @override
  Future<bool> pass(String groupId, int minutes) async => false;
  @override
  Future<String?> pendingPass() async => null;
  @override
  Future<void> lift() async {}
  @override
  Future<void> forget() => Device.call('screenChoose');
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
  Future<List<RawSample>> samples(List<(int, int)> days) async => List.of(_samples);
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
