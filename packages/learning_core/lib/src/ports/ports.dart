import 'dart:async';

/// Capability interfaces the app implements with platform plugins. The domain
/// and the tests use fakes; nothing here imports Flutter.

// ---- Audio playback -------------------------------------------------------

/// What to play: a pack asset (resolved by the host) or a local file path.
class AudioSource {
  const AudioSource.asset(this.assetId, {this.startMs = 0, this.endMs})
      : filePath = null;
  const AudioSource.file(this.filePath)
      : assetId = null,
        startMs = 0,
        endMs = null;

  final String? assetId;
  final String? filePath;
  final int startMs;
  final int? endMs;
}

enum AudioPlayerState { stopped, playing, paused, completed, error }

abstract class AudioPlayerPort {
  Stream<AudioPlayerState> get states;

  /// Playback position, emitted often enough to drive marker-synchronised
  /// animation (about every 30-50 ms while playing).
  Stream<Duration> get positions;

  Future<void> play(AudioSource source);
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
  Future<void> seek(Duration position);
  Future<void> setRate(double rate);
  Future<void> dispose();
}

/// Plays spoken text when no recording exists. Fallback only; a recorded asset
/// always wins (see `AudioResolver`).
abstract class TextToSpeechPort {
  Future<bool> isLanguageAvailable(String languageTag);
  Future<void> speak(String text,
      {String languageTag = 'vi-VN', double rate = 0.4});
  Future<void> stop();
}

// ---- Recording ------------------------------------------------------------

enum RecordingPermission { granted, denied, permanentlyDenied, unsupported }

class RecordingFailure implements Exception {
  const RecordingFailure(this.reason, [this.detail]);

  final RecordingFailureReason reason;
  final String? detail;

  @override
  String toString() =>
      'RecordingFailure(${reason.name}${detail == null ? '' : ': $detail'})';
}

enum RecordingFailureReason {
  permissionDenied,
  noInputDevice,
  alreadyRecording,
  platformError,
  unsupported
}

class RecordedAudio {
  const RecordedAudio({required this.path, required this.duration});

  final String path;
  final Duration duration;
}

abstract class AudioRecorderPort {
  Future<RecordingPermission> permission({bool request = false});
  Future<void> start(String path);

  /// Stops and returns the file, or throws [RecordingFailure].
  Future<RecordedAudio> stop();
  Future<void> cancel();
  bool get isRecording;
  Future<void> dispose();
}

// ---- Speech recognition ---------------------------------------------------

class SpeechTranscript {
  const SpeechTranscript(
      {required this.text,
      required this.providerId,
      this.confidence,
      this.onDevice = true});

  final String text;
  final String providerId;

  /// 0..1 when the provider reports one. Not a pronunciation score.
  final double? confidence;

  /// False when the audio left the device to be processed.
  final bool onDevice;
}

enum SpeechAvailability { available, unavailable, needsDownload }

/// A speech-to-text provider. None is required for the app to run; the reading
/// activity falls back to listening back and self-assessment.
abstract class SpeechRecognizerPort {
  String get id;

  /// True only if audio is processed on the device. Providers that upload audio
  /// must say so and must only be enabled with explicit consent.
  bool get processesOnDevice;

  Future<SpeechAvailability> availability(String languageTag);
  Future<SpeechTranscript> transcribe(String audioPath,
      {String languageTag = 'vi-VN'});
}

class NoSpeechRecognizer implements SpeechRecognizerPort {
  const NoSpeechRecognizer();

  @override
  String get id => 'none';

  @override
  bool get processesOnDevice => true;

  @override
  Future<SpeechAvailability> availability(String languageTag) async =>
      SpeechAvailability.unavailable;

  @override
  Future<SpeechTranscript> transcribe(String audioPath,
      {String languageTag = 'vi-VN'}) {
    throw UnsupportedError('No speech recognizer is configured.');
  }
}
