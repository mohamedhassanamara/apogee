import 'dart:io';

import 'package:flutter/services.dart';

/// Small things only the phone's own system can do. Every call is safe where the native side is missing (tests), or where
/// one system cannot do it.
abstract final class Device {
  static const _ch = MethodChannel('apogee/device');

  /// Tests set it to see the other system.
  static bool android = Platform.isAndroid;

  static Future<T?> call<T>(String m, [Object? args]) async {
    try {
      return await _ch.invokeMethod<T>(m, args);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// Several screens can need this at once. The display may sleep again when the last one is done.
  static Future<void> keepAwake({required bool on, required String by}) {
    on ? _awake.add(by) : _awake.remove(by);
    return call('keepAwake', _awake.isNotEmpty);
  }

  static final _awake = <String>{};
  static Future<void> speak(String text) => call('speak', text);
  static Future<void> stopSpeaking() => call('stopSpeaking');

  /// 0..1, null when unknown (simulator).
  static Future<double?> battery() => call<double>('battery');
  static Future<bool> charging() async => await call<bool>('charging') ?? false;
  static Future<void> brightness(double? value) => call('brightness', value);
  static Future<void> openSettings() => call('openSettings');

  /// Starts or changes the soundscape. Null stops it with a short fade.
  static Future<void> soundscape(String? name, {double volume = 0.6}) =>
      call('soundscape', name == null ? null : {'name': name, 'volume': volume});

  /// The page a tapped widget asks for, once.
  static Future<String?> takeOpen() => call<String>('takeOpen');

  /// Called when a widget was tapped while the app was already there.
  static void onOpen(void Function() f) => _ch.setMethodCallHandler((c) async => c.method == 'opened' ? f() : null);
  static Future<void> sfx(String name) => call('sfx', name);
}
