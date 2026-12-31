import 'dart:convert';
import 'dart:typed_data';

/// Where content bytes come from. The engine never touches the file system or
/// Flutter assets directly, so the same loader serves the app, the CLI
/// validator and tests.
abstract class ContentSource {
  /// Reads a file relative to the pack root. Throws [ContentSourceException]
  /// when missing.
  Future<Uint8List> readBytes(String path);

  Future<bool> exists(String path);

  Future<String> readString(String path) async =>
      utf8.decode(await readBytes(path));
}

class ContentSourceException implements Exception {
  const ContentSourceException(this.path, this.message);

  final String path;
  final String message;

  @override
  String toString() => '$path: $message';
}

/// In-memory source for tests and tools.
class MemoryContentSource extends ContentSource {
  MemoryContentSource(Map<String, Object> files)
      : _files = {
          for (final e in files.entries)
            e.key: e.value is String
                ? Uint8List.fromList(utf8.encode(e.value as String))
                : e.value as Uint8List,
        };

  final Map<String, Uint8List> _files;

  void put(String path, Object content) {
    _files[path] = content is String
        ? Uint8List.fromList(utf8.encode(content))
        : content as Uint8List;
  }

  void remove(String path) => _files.remove(path);

  @override
  Future<bool> exists(String path) async => _files.containsKey(path);

  @override
  Future<Uint8List> readBytes(String path) async {
    final b = _files[path];
    if (b == null) throw ContentSourceException(path, 'file not found');
    return b;
  }
}
