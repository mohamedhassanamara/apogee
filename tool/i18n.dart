// Collects every translatable source string into the catalogues. New languages copy en.json and translate the values.
//   dart run tool/i18n.dart [--check]
import 'dart:convert';
import 'dart:io';

final _q = r"'((?:[^'\\]|\\.)*)'";
// Dart: tr('…'), Msg('…'), .say('…'), errors shown to people, and the short label helpers of the content files.
final _dart = RegExp('(?:\\btr|\\bMsg|\\.say|\\.\\.say|InvalidInput|NotAllowed)\\(\\s*$_q');
final _say = RegExp(r'\.say\(([^;]*?)\);', dotAll: true);
final _any = RegExp(_q);
final _web = RegExp('(?:\\btr)\\(\\s*(?:$_q|"((?:[^"\\\\]|\\\\.)*)"|`((?:[^`\\\\\$]|\\\\.)*)`)');

String _un(String s) => s.replaceAllMapped(RegExp(r'\\(.)'), (m) => m[1] == 'n' ? '\n' : m[1]!);

Set<String> _scan(Directory d, Set<String> ext, void Function(String, Set<String>) read) {
  final out = <String>{};
  for (final f in d.listSync(recursive: true).whereType<File>()) {
    if (!ext.any(f.path.endsWith) || f.path.contains('.gen.') || f.path.contains('.g.dart') || f.path.contains('/dev/')) continue;
    read(f.readAsStringSync(), out);
  }
  return out;
}

/// Juno's lines sit in plain lists.
void _juno(Set<String> out) => out.addAll(
  _any
      .allMatches(File('lib/domain/content/juno.dart').readAsStringSync().split('junoLines = ').last.split('\n};').first)
      .map((m) => _un(m[1]!)),
);

/// Labels of finished commands, also when they are chosen: `say(on ? 'A' : 'B')`.
void _labels(String s, Set<String> out) {
  for (final m in _say.allMatches(s)) {
    out.addAll(_any.allMatches(m[1]!).map((x) => _un(x[1]!)).where((x) => x.contains(RegExp('[A-Z{]'))));
  }
}

void main(List<String> args) {
  final phone = _scan(Directory('lib'), {'.dart'}, (s, out) {
    out.addAll(_dart.allMatches(s).map((m) => _un(m[1]!)));
    _labels(s, out);
  });
  final web = _scan(Directory('web_dashboard/src'), {'.ts', '.tsx'}, (s, out) {
    out.addAll(_web.allMatches(s).map((m) => _un(m[1] ?? m[2] ?? m[3]!)));
  });
  // Texts produced by the phone also appear on the laptop.
  web.addAll(_scan(Directory('lib/domain'), {'.dart'}, (s, out) => out.addAll(_dart.allMatches(s).map((m) => _un(m[1]!)))));
  web.addAll(
    _scan(Directory('lib/data'), {'.dart'}, (s, out) {
      out.addAll(_dart.allMatches(s).map((m) => _un(m[1]!)));
      _labels(s, out);
    }),
  );
  // The laptop shows its own tutorials only, the phone knows the names of all.
  for (final t
      in ((jsonDecode(File('design/tutorials.json').readAsStringSync()) as Map)['tutorials'] as List).cast<Map<String, dynamic>>()) {
    final out = t['platform'] == 'phone' ? phone : web;
    out.addAll([
      for (final k in ['title', 'what', 'when', 'how', 'mistake']) t[k] as String,
    ]);
    for (final s in (t['steps'] as List).cast<Map<String, dynamic>>()) {
      out.add(s['text'] as String);
      if (s['fill'] case final Map<String, dynamic> f) out.add(f['label'] as String);
    }
  }
  _juno(phone);
  _juno(web);
  var stale = false;
  void write(String path, Set<String> keys) {
    final list = keys.where((k) => k.trim().isNotEmpty).toList()..sort();
    final json = '${const JsonEncoder.withIndent('  ').convert({for (final k in list) k: k})}\n';
    final f = File(path);
    if (f.existsSync() && f.readAsStringSync() == json) return;
    stale = true;
    if (!args.contains('--check')) {
      f
        ..createSync(recursive: true)
        ..writeAsStringSync(json);
    }
    stdout.writeln('$path: ${list.length} strings');
  }

  write('assets/i18n/en.json', phone);
  write('web_dashboard/src/i18n/en.json', web);
  if (stale && args.contains('--check')) {
    stderr.writeln('Catalogues are out of date, run: dart run tool/i18n.dart');
    exit(1);
  }
}
