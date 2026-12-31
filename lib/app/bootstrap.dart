import 'dart:isolate';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:learning_core/learning_core.dart';
import 'package:path_provider/path_provider.dart';

import '../data/app_database.dart';
import '../data/drift_repositories.dart';
import '../platform/audioplayers_port.dart';
import '../platform/record_port.dart';
import '../platform/tts_port.dart';
import 'app_state.dart';
import 'asset_content_source.dart';
import 'audio_service.dart';
import 'recording_files.dart';
import 'services.dart';

const demoPackAssetRoot = 'content/packs/demo_original';

/// Wires the app from a database and platform ports. Tests and the integration
/// test pass their own ports; [bootstrap] passes the real plugins.
Future<AppState> buildAppState({
  required AppDatabase db,
  required ContentPack pack,
  required AudioPlayerPort voice,
  required AudioPlayerPort sfx,
  required TextToSpeechPort tts,
  required AudioRecorderPort recorder,
  required RecordingFiles recordingFiles,
  SpeechRecognizerPort speech = const NoSpeechRecognizer(),
}) async {
  final events = LearningEventBus();
  final progress = DriftProgressRepository(db);
  final settings = DriftSettingsRepository(db);
  final services = AppServices(
    pack: pack,
    learners: DriftLearnerRepository(db),
    progress: progress,
    settings: settings,
    recordings: DriftRecordingRepository(db),
    progressService: ProgressService(progress: progress, events: events),
    events: events,
    audio: AudioService(voice: voice, sfx: sfx, tts: tts, pack: pack),
    recorder: recorder,
    speech: speech,
    recordingFiles: recordingFiles,
    parentPin: ParentPinService(
      settings,
      // Hashing runs off the UI isolate so entering a PIN never freezes the screen.
      derive: (pin, salt, iterations) =>
          Isolate.run(() => pbkdf2(pin, salt, iterations)),
    ),
  );
  final state = AppState(services);
  await state.load();
  return state;
}

/// Creates the real app: SQLite in the app documents folder, platform plugins,
/// the bundled content pack.
Future<AppState> bootstrap() async {
  final pack = await ContentPack.load(AssetContentSource(demoPackAssetRoot));
  String assetPath(String id) {
    final a = pack.asset(id);
    if (a == null) throw StateError('Unknown asset $id');
    return '$demoPackAssetRoot/${a.path}';
  }

  return buildAppState(
    db: AppDatabase(
      driftDatabase(
        name: 'vietnamese_learning',
        native: const DriftNativeOptions(),
      ),
    ),
    pack: pack,
    voice: AudioplayersPort(assetPathOf: assetPath),
    sfx: AudioplayersPort(assetPathOf: assetPath),
    tts: FlutterTtsPort(),
    recorder: RecordPackagePort(),
    recordingFiles: DiskRecordingFiles(
      () async => (await getApplicationDocumentsDirectory()).path,
    ),
  );
}
