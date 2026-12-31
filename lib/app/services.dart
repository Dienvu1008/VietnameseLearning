import 'package:learning_core/learning_core.dart';

import '../handwriting/basic_ink_surface.dart';
import '../handwriting/ink_surface.dart';
import 'audio_service.dart';
import 'recording_files.dart';

/// Everything the UI needs from the outside world, created once at start-up
/// (or by tests with fakes). Widgets never create plugins or databases.
class AppServices {
  AppServices({
    required this.pack,
    required this.learners,
    required this.progress,
    required this.settings,
    required this.recordings,
    required this.progressService,
    required this.events,
    required this.audio,
    required this.recorder,
    required this.speech,
    required this.recordingFiles,
    InkSurfaceFactory? inkSurfaceFactory,
    Clock? clock,
  }) : clock = clock ?? DateTime.now,
       inkSurfaceFactory = inkSurfaceFactory ?? BasicInkSurface.new;

  final ContentPack pack;
  final LearnerRepository learners;
  final ProgressRepository progress;
  final SettingsRepository settings;
  final RecordingRepository recordings;
  final ProgressService progressService;
  final LearningEventBus events;
  final AudioService audio;
  final AudioRecorderPort recorder;
  final SpeechRecognizerPort speech;

  /// Recordings are stored in the private app documents folder.
  final RecordingFiles recordingFiles;

  /// Creates the writing area used by handwriting exercises.
  final InkSurfaceFactory inkSurfaceFactory;
  final Clock clock;

  final ExerciseEvaluator evaluator = const ExerciseEvaluator();
  final ReadingAssessor readingAssessor = const ReadingAssessor();

  String newId() =>
      '${clock().microsecondsSinceEpoch.toRadixString(36)}${_counter++}';
  int _counter = 0;
}
