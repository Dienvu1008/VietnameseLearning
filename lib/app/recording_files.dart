import 'dart:io';

/// Where recordings live on disk. Kept behind an interface so tests use a
/// temporary directory and the parent area can delete files without knowing paths.
abstract class RecordingFiles {
  Future<String> newPath(String learnerId, String recordingId);
  Future<void> delete(String path);
  Future<bool> exists(String path);
}

class DiskRecordingFiles implements RecordingFiles {
  DiskRecordingFiles(this._baseDir);

  final Future<String> Function() _baseDir;

  @override
  Future<String> newPath(String learnerId, String recordingId) async {
    final base = await _baseDir();
    final dir = Directory(
      '$base${Platform.pathSeparator}recordings${Platform.pathSeparator}$learnerId',
    );
    await dir.create(recursive: true);
    return '${dir.path}${Platform.pathSeparator}$recordingId.wav';
  }

  @override
  Future<void> delete(String path) async {
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {
      // A file that cannot be removed must not block deleting the database row.
    }
  }

  @override
  Future<bool> exists(String path) => File(path).exists();
}
