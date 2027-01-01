import 'dart:convert';
import 'dart:io';

import 'package:apogee/core/i18n/tr.dart';
import 'package:apogee/server/addresses.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, String> _read(String f) => (jsonDecode(File('assets/i18n/$f').readAsStringSync()) as Map).cast<String, String>();

/// Sentences only an iPhone ever shows: the Health import, Screen Time and the Local Network switch are hidden on Android.
final _onlyIphone = RegExp(
  'Apple (Health|Account)|Screen Time|Let iOS|Set a passcode on this iPhone|iOS (needs an internet|did not accept|never tells)|'
  '(drawn|shown) by iOS|hear from iOS|Local Network',
);
final _iphoneWords = RegExp(r'iPhone|\biOS\b|Apple|Face ID|passcode|Personal Hotspot|a Focus\b');

void main() {
  final all = _read('en.json'), android = _read('en.android.json');

  test('Android texts belong to existing sentences and keep their placeholders', () {
    final hole = RegExp(r'\{\w+');
    for (final e in android.entries) {
      expect(all, contains(e.key));
      expect(hole.allMatches(e.value).map((m) => m[0]).toSet(), hole.allMatches(e.key).map((m) => m[0]).toSet(), reason: e.key);
      expect(_iphoneWords.hasMatch(e.value), isFalse, reason: e.value);
    }
  });

  test('no sentence on Android speaks of an iPhone', () {
    final left = all.keys.where((k) => _iphoneWords.hasMatch(k) && !android.containsKey(k) && !_onlyIphone.hasMatch(k));
    expect(left, isEmpty, reason: 'Add these to assets/i18n/en.android.json');
  });

  test('the words of the system win', () {
    final en = jsonEncode(all);
    addTearDown(() => I18n.load('en', en));
    I18n.load('en', en, system: jsonEncode(android));
    expect(tr('Open iOS Settings'), 'Open Android Settings');
    expect(tr('Today'), 'Today');
    I18n.load('en', en);
    expect(tr('Open iOS Settings'), 'Open iOS Settings');
  });

  test('addresses of an Android phone: Wi-Fi, then its own hotspot, never mobile data', () {
    final r = rankAddresses([
      ('rmnet_data0', '10.20.1.4'),
      ('ccmni1', '10.21.1.4'),
      ('v4-rmnet_data1', '192.0.0.4'),
      ('tun0', '10.8.0.2'),
      ('swlan0', '192.168.43.1'),
      ('wlan0', '192.168.1.23'),
    ]);
    expect(r.map((a) => (a.ip, a.kind)), [('192.168.1.23', NetworkKind.wifi), ('192.168.43.1', NetworkKind.hotspot)]);
  });
}
