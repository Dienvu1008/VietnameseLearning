import 'dart:io';

import 'package:learning_core/learning_core.dart';
import 'package:record/record.dart' as rec;

/// [AudioRecorderPort] on top of the `record` package (Android and Windows).
/// Recordings are 16 kHz mono WAV, small and easy to replay and delete.
class RecordPackagePort implements AudioRecorderPort {
  RecordPackagePort([rec.AudioRecorder? recorder])
    : _recorder = recorder ?? rec.AudioRecorder();

  final rec.AudioRecorder _recorder;
  final Stopwatch _clock = Stopwatch();
  String? _path;
  bool _recording = false;

  @override
  bool get isRecording => _recording;

  @override
  Future<RecordingPermission> permission({bool request = false}) async {
    try {
      final granted = await _recorder.hasPermission(request: request);
      return granted ? RecordingPermission.granted : RecordingPermission.denied;
    } catch (_) {
      return RecordingPermission.unsupported;
    }
  }

  @override
  Future<void> start(String path) async {
    if (_recording)
      throw const RecordingFailure(RecordingFailureReason.alreadyRecording);
    final perm = await permission(request: true);
    if (perm == RecordingPermission.unsupported) {
      throw const RecordingFailure(RecordingFailureReason.unsupported);
    }
    if (perm != RecordingPermission.granted) {
      throw const RecordingFailure(RecordingFailureReason.permissionDenied);
    }
    try {
      await File(path).parent.create(recursive: true);
      await _recorder.start(
        const rec.RecordConfig(
          encoder: rec.AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: path,
      );
      _path = path;
      _recording = true;
      _clock
        ..reset()
        ..start();
    } on RecordingFailure {
      rethrow;
    } catch (e) {
      _recording = false;
      throw RecordingFailure(
        RecordingFailureReason.platformError,
        e.toString(),
      );
    }
  }

  @override
  Future<RecordedAudio> stop() async {
    if (!_recording)
      throw const RecordingFailure(
        RecordingFailureReason.platformError,
        'not recording',
      );
    _clock.stop();
    _recording = false;
    try {
      final result = await _recorder.stop() ?? _path;
      if (result == null ||
          !File(result).existsSync() ||
          File(result).lengthSync() < 100) {
        throw const RecordingFailure(
          RecordingFailureReason.noInputDevice,
          'empty recording',
        );
      }
      _path = null; // ownership of the file passes to the caller
      return RecordedAudio(path: result, duration: _clock.elapsed);
    } on RecordingFailure {
      await _discard();
      rethrow;
    } catch (e) {
      await _discard();
      throw RecordingFailure(
        RecordingFailureReason.platformError,
        e.toString(),
      );
    }
  }

  @override
  Future<void> cancel() async {
    if (_recording) {
      _recording = false;
      try {
        await _recorder.cancel();
      } catch (_) {}
    }
    await _discard();
  }

  Future<void> _discard() async {
    final p = _path;
    _path = null;
    if (p != null) {
      try {
        final f = File(p);
        if (f.existsSync()) await f.delete();
      } catch (_) {}
    }
  }

  @override
  Future<void> dispose() async {
    await cancel();
    await _recorder.dispose();
  }
}
