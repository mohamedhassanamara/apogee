import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Files that leave or enter the app, always through the iOS sheets, so the user decides where they go.
class FileGateway {
  /// Returns false when the sheet was closed without choosing anything.
  Future<bool> share(String name, String text, {Rect? from}) async {
    final dir = Directory('${(await getTemporaryDirectory()).path}/export');
    await dir.create(recursive: true);
    final f = File('${dir.path}/$name');
    try {
      await f.writeAsString(text);
      final r = await SharePlus.instance.share(ShareParams(files: [XFile(f.path)], sharePositionOrigin: from));
      return r.status != ShareResultStatus.dismissed;
    } finally {
      if (dir.existsSync()) await dir.delete(recursive: true);
    }
  }

  /// Text of a chosen JSON file, null when nothing was chosen.
  Future<String?> pickJson() async {
    final f = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: const ['json']);
    if (f == null) return null;
    return utf8.decode(await f.readAsBytes());
  }
}
