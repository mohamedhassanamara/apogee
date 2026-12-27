import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

final _random = Random.secure();

/// 256 random bits, safe for cookies and paths.
String randomToken() => base64UrlEncode(List.generate(32, (_) => _random.nextInt(256))).replaceAll('=', '');
String pairingCode() => _random.nextInt(1000000).toString().padLeft(6, '0');
String hashToken(String t) => sha256.convert(utf8.encode(t)).toString();

/// At most [max] events per [windowMs].
class RateLimit {
  RateLimit(this.max, this.windowMs);
  final int max, windowMs;
  final _hits = <String, List<int>>{};
  bool allow(String key, int now) {
    final l = _hits[key] ??= [];
    l.removeWhere((t) => t <= now - windowMs);
    if (_hits.length > 2000) _hits.removeWhere((k, v) => v.isEmpty && k != key);
    if (l.length >= max) return false;
    l.add(now);
    return true;
  }
}

Map<String, String> securityHeaders(String host) => {
  'content-security-policy':
      "default-src 'none'; script-src 'self'; style-src 'self'; img-src 'self' data: blob:; font-src 'self'; media-src 'self'; "
      "connect-src 'self' ws://$host; manifest-src 'self'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'",
  'x-content-type-options': 'nosniff',
  'x-frame-options': 'DENY',
  'referrer-policy': 'no-referrer',
  'cross-origin-resource-policy': 'same-origin',
  'permissions-policy': 'camera=(), microphone=(), geolocation=()',
};

/// Browser and system in words a person recognises. Only ever shown as text.
String browserName(String? ua) {
  final u = ua ?? '';
  final browser = u.contains('Edg/')
      ? 'Edge'
      : u.contains('OPR/')
      ? 'Opera'
      : u.contains('Firefox/')
      ? 'Firefox'
      : u.contains('Chrome/')
      ? 'Chrome'
      : u.contains('Safari/')
      ? 'Safari'
      : 'Browser';
  final os = u.contains('iPad')
      ? 'iPad'
      : u.contains('iPhone')
      ? 'iPhone'
      : u.contains('Windows')
      ? 'Windows'
      : u.contains('Mac OS X')
      ? 'Mac'
      : u.contains('CrOS')
      ? 'ChromeOS'
      : u.contains('Android')
      ? 'Android'
      : u.contains('Linux')
      ? 'Linux'
      : 'unknown system';
  return '$browser, $os';
}

String? cookieOf(String? header, String name) {
  for (final p in (header ?? '').split(';')) {
    final i = p.indexOf('=');
    if (i > 0 && p.substring(0, i).trim() == name) return p.substring(i + 1).trim();
  }
  return null;
}
