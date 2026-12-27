import 'dart:io';

import 'package:apogee/server/api.dart';
import 'package:apogee/server/assets.dart';
import 'package:apogee/server/mission_server.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  test('docs/API.md lists every route and every command of the laptop, and nothing else', () async {
    final h = await Harness.start();
    final doc = File('docs/API.md').readAsStringSync();
    final routes = {
      for (final r in apiRoutes(MissionServer(app: h.app, assets: FolderAssets('assets/dashboard')))) '${r.method} ${r.path}',
    };
    final told = {
      for (final m in RegExp(r'^\| (GET|POST|PATCH|DELETE) \| `([^`]+)`', multiLine: true).allMatches(doc)) '${m[1]} /api/v1${m[2]}',
    };
    expect(told, routes);

    final table = doc.substring(doc.indexOf('| Area | Commands |'), doc.indexOf('Everything else answers'));
    final commands = {for (final m in RegExp('`([^`]+)`').allMatches(table)) m[1]!};
    final allowed = {
      for (final n in h.app.names)
        if (h.app.allowedOnLaptop(n)) n,
    };
    expect(allowed.difference(commands), isEmpty, reason: 'missing in the document');
    expect(commands.difference(allowed), isEmpty, reason: 'not allowed on the laptop');
    await h.close();
  });
}
