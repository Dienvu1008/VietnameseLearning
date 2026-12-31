import 'dart:io';
import 'dart:typed_data';

import 'content_source.dart';

/// Reads a pack from a directory. Only for tools, tests and desktop import.
class DirectoryContentSource extends ContentSource {
  DirectoryContentSource(this.root);

  final String root;

  File _file(String path) {
    final normalized = path.replaceAll('\\', '/');
    if (normalized.startsWith('/') || normalized.split('/').contains('..')) {
      throw ContentSourceException(path, 'path escapes the pack directory');
    }
    return File('$root${Platform.pathSeparator}$normalized');
  }

  @override
  Future<bool> exists(String path) async => _file(path).exists();

  @override
  Future<Uint8List> readBytes(String path) async {
    final f = _file(path);
    if (!await f.exists()) throw ContentSourceException(path, 'file not found');
    return f.readAsBytes();
  }
}
