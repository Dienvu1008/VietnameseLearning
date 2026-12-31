import 'dart:async';

import 'package:learning_core/learning_core.dart';
import 'package:vietnamese_learning/app/recording_files.dart';

class FakeAudioPlayer implements AudioPlayerPort {
  final List<AudioSource> played = [];
  final _states = StreamController<AudioPlayerState>.broadcast();
  final _positions = StreamController<Duration>.broadcast();
  int stops = 0;
  int pauses = 0;
  int resumes = 0;
  double rate = 1;
  bool failPlay = false;
  Duration? lastSeek;

  void emitPosition(int ms) => _positions.add(Duration(milliseconds: ms));
  void emitState(AudioPlayerState s) => _states.add(s);

  @override
  Stream<AudioPlayerState> get states => _states.stream;

  @override
  Stream<Duration> get positions => _positions.stream;

  @override
  Future<void> play(AudioSource source) async {
    if (failPlay) throw StateError('audio unavailable');
    played.add(source);
  }

  @override
  Future<void> pause() async => pauses++;

  @override
  Future<void> resume() async => resumes++;

  @override
  Future<void> stop() async => stops++;

  @override
  Future<void> seek(Duration position) async => lastSeek = position;

  @override
  Future<void> setRate(double r) async => rate = r;

  @override
  Future<void> dispose() async {}
}

class FakeTts implements TextToSpeechPort {
  final List<String> spoken = [];
  bool available = true;

  @override
  Future<bool> isLanguageAvailable(String languageTag) async => available;

  @override
  Future<void> speak(
    String text, {
    String languageTag = 'vi-VN',
    double rate = 0.4,
  }) async {
    if (available) spoken.add(text);
  }

  @override
  Future<void> stop() async {}
}

class FakeRecorder implements AudioRecorderPort {
  RecordingPermission permissionResult = RecordingPermission.granted;
  RecordingFailure? failOnStart;
  RecordingFailure? failOnStop;
  final List<String> started = [];
  bool _recording = false;
  int cancels = 0;
  String? _path;

  @override
  bool get isRecording => _recording;

  @override
  Future<RecordingPermission> permission({bool request = false}) async =>
      permissionResult;

  @override
  Future<void> start(String path) async {
    if (permissionResult != RecordingPermission.granted) {
      throw const RecordingFailure(RecordingFailureReason.permissionDenied);
    }
    if (failOnStart != null) throw failOnStart!;
    _recording = true;
    _path = path;
    started.add(path);
  }

  @override
  Future<RecordedAudio> stop() async {
    _recording = false;
    if (failOnStop != null) throw failOnStop!;
    return RecordedAudio(
      path: _path!,
      duration: const Duration(milliseconds: 2300),
    );
  }

  @override
  Future<void> cancel() async {
    _recording = false;
    cancels++;
  }

  @override
  Future<void> dispose() async {}
}

class FakeSpeech implements SpeechRecognizerPort {
  FakeSpeech({this.transcript, this.available = true});

  final String? transcript;
  final bool available;

  @override
  String get id => 'fake';

  @override
  bool get processesOnDevice => true;

  @override
  Future<SpeechAvailability> availability(String languageTag) async =>
      available ? SpeechAvailability.available : SpeechAvailability.unavailable;

  @override
  Future<SpeechTranscript> transcribe(
    String audioPath, {
    String languageTag = 'vi-VN',
  }) async => SpeechTranscript(text: transcript ?? '', providerId: id);
}

class FakeRecordingFiles implements RecordingFiles {
  final Set<String> files = {};
  final List<String> deleted = [];

  @override
  Future<String> newPath(String learnerId, String recordingId) async {
    final p = '/fake/$learnerId/$recordingId.wav';
    files.add(p);
    return p;
  }

  @override
  Future<void> delete(String path) async {
    files.remove(path);
    deleted.add(path);
  }

  @override
  Future<bool> exists(String path) async => files.contains(path);
}
