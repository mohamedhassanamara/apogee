import 'dart:convert';

import '../domain/sleep/sleep.dart';
import '../domain/tasks/planner.dart';
import '../domain/screentime/shield_plan.dart';
import 'db/database.dart';

/// User preferences with their defaults. Unknown keys are refused, so a typo can never create a silent setting.
class Settings {
  Settings(this._v);
  final Map<String, Object?> _v;

  static const defaults = <String, Object?>{
    'onboarded': false,
    'firstDay': null,
    'lastRolledDay': null,
    'theme': 'system',
    'dayStartMin': 240,
    'ageBand': 'adult',
    'intents': <String>[],
    'peak': 'morning',
    'workStart': 540,
    'workEnd': 1020,
    'workDays': [1, 2, 3, 4, 5],
    'bufferMin': 10,
    'haptics': true,
    'sounds': true,
    'junoMuted': false,
    'voice': false,
    'notifyMax': 6,
    'notifyOn': false,
    'morningBrief': true,
    'eveningBrief': true,
    'ignored': <String, Object?>{},
    'notesPlanned': <Object?>[],
    'notesSent': <String, Object?>{},
    'windDownNote': true,
    'reviewNote': true,
    'wakeCheckedDay': null,
    'sportTarget': 3,
    'healthSince': null,
    'faceId': false,
    'healthOn': false,
    'healthToLaptop': false,
    'notesToLaptop': false,
    'serverPort': 8090,
    'serverIdleMin': 30,
    'serverNoticeSeen': false,
    'juno': <String, Object?>{},
    'estimateFactors': <String, Object?>{},
    'sleepHintShown': false,
    'lowEnergyHintShown': null,
    'soundscape': 'none',
    'soundscapeVolume': 0.6,
    'screenOn': false,
    'blockWindDown': false,
    'blockMorning': false,
    'blockFocus': true,
    'blockCustom': <Object?>[],
    'limitSteps': <String, Object?>{},
    'habitTipDay': null,
    'lastExportAt': null,
    // Tutorials: what was finished, what was offered, and the day of the last offer.
    'learned': <String>[],
    'offered': <String>[],
    'tipDay': null,
    // The length the last session was started with. Start uses it.
    'focusMin': 25,
    // How many tasks may be begun at once. 0 means no limit.
    'openLimit': 0,
    // Tasks whose first step was already asked for, so the question comes only once.
    'stepAsked': <String>[],
  };

  /// Settings the laptop may read and change. Everything else belongs to the phone.
  static const laptop = {'peak', 'workStart', 'workEnd', 'workDays', 'bufferMin', 'dayStartMin'};

  /// Shown on the laptop, changed on the phone only.
  static const laptopReads = {'learned', 'offered', 'tipDay', 'firstDay', 'focusMin', 'openLimit', 'stepAsked'};

  Object? operator [](String k) => _v.containsKey(k) ? _v[k] : defaults[k];
  Map<String, Object?> toJson() => {for (final k in defaults.keys) k: this[k]};

  bool flag(String k) => this[k] == true;
  int integer(String k) => (this[k]! as num).toInt();
  String? text(String k) => this[k] as String?;
  Map<String, Object?> map(String k) => (this[k]! as Map).cast<String, Object?>();
  List<String> strings(String k) => (this[k]! as List).cast<String>();
  List<int> ints(String k) => (this[k]! as List).cast<num>().map((e) => e.toInt()).toList();

  AgeBand get age => AgeBand.values.byName(text('ageBand')!);
  PeakTime get peak => PeakTime.values.byName(text('peak')!);

  static bool valid(String k, Object? v) {
    if (!defaults.containsKey(k)) return false;
    final d = defaults[k];
    return switch (k) {
      'theme' => const ['system', 'light', 'dark'].contains(v),
      'ageBand' => AgeBand.values.any((e) => e.name == v),
      'peak' => PeakTime.values.any((e) => e.name == v),
      'dayStartMin' => v is int && v >= 0 && v <= 480,
      'workStart' || 'workEnd' => v is int && v >= 0 && v < 1440,
      'sportTarget' => v is int && v >= 1 && v <= 14,
      'notifyMax' => v is int && v >= 0 && v <= 20,
      'serverPort' => v is int && v >= 1024 && v <= 65000,
      'serverIdleMin' => v is int && v >= 5 && v <= 480,
      'bufferMin' => v is int && v >= 0 && v <= 60,
      'openLimit' => v is int && v >= 0 && v <= 9,
      'focusMin' => v is int && v >= 5 && v <= 240,
      'blockCustom' => v is List && v.length <= ShieldPlanner.maxCustom && v.every((e) => BlockPeriod.parse(e) != null),
      'workDays' => v is List && v.every((e) => e is int && e >= 1 && e <= 7),
      _ => switch (d) {
        null => v == null || v is String || v is int,
        bool() => v is bool,
        num() => v is num,
        String() => v is String,
        List() => v is List,
        _ => v is Map,
      },
    };
  }
}

class SettingsStore {
  SettingsStore(this.db);
  final AppDatabase db;
  Settings current = Settings({});

  Future<Settings> load() async => current = _parse(await db.select(db.settingRows).get());
  Stream<Settings> watch() => db.select(db.settingRows).watch().map((r) => current = _parse(r));
  static Settings _parse(List<SettingRow> rows) => Settings({for (final r in rows) r.key: jsonDecode(r.value)});

  Future<void> set(String k, Object? v) async {
    if (!Settings.valid(k, v)) throw ArgumentError('Invalid setting $k');
    await db.into(db.settingRows).insertOnConflictUpdate(SettingRowsCompanion.insert(key: k, value: jsonEncode(v)));
    current = Settings({...current._v, k: v});
  }
}
