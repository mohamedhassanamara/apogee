import 'dart:convert';

import 'package:intl/message_format.dart';

/// Source-string localisation. `tr('{n, plural, one{# task} other{# tasks}}', {'n': 3})`.
class I18n {
  static String locale = 'en';
  static Map<String, String> _catalog = const {};
  static final _formats = <String, MessageFormat>{};

  static void load(String loc, String json) {
    locale = loc;
    _catalog = (jsonDecode(json) as Map).cast<String, String>();
    _formats.clear();
  }

  static String translate(String source, [Map<String, Object>? args]) {
    final pattern = _catalog[source] ?? source;
    if (args == null) return pattern;
    return (_formats[pattern] ??= MessageFormat(pattern, locale: locale)).format(args);
  }
}

String tr(String source, [Map<String, Object>? args]) => I18n.translate(source, args);
