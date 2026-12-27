import 'dart:io';
import 'dart:typed_data';

/// Where the dashboard files come from: the app bundle on the phone, a folder during development.
abstract interface class AssetSource {
  Future<Uint8List?> read(String path);
}

class FolderAssets implements AssetSource {
  FolderAssets(this.root);
  final String root;
  @override
  Future<Uint8List?> read(String path) async {
    final f = File('$root/$path');
    return await f.exists() ? f.readAsBytes() : null;
  }
}

/// Only plain relative names pass. Anything with dots at the start of a segment, backslashes or encodings is refused.
String? safePath(String raw) {
  final String p;
  try {
    p = Uri.decodeComponent(raw);
  } catch (_) {
    return null;
  }
  if (p.isEmpty) return 'index.html';
  if (!RegExp(r'^[A-Za-z0-9_-][A-Za-z0-9._-]*(/[A-Za-z0-9_-][A-Za-z0-9._-]*)*$').hasMatch(p)) return null;
  return p;
}

const mimeTypes = {
  'html': 'text/html; charset=utf-8',
  'js': 'text/javascript; charset=utf-8',
  'css': 'text/css; charset=utf-8',
  'json': 'application/json; charset=utf-8',
  'svg': 'image/svg+xml',
  'png': 'image/png',
  'ico': 'image/x-icon',
  'ttf': 'font/ttf',
  'woff2': 'font/woff2',
  'txt': 'text/plain; charset=utf-8',
  'mp3': 'audio/mpeg',
};
