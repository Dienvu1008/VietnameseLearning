import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_core/learning_core.dart';
import 'package:learning_core/learning_core_io.dart';
import 'package:vietnamese_learning/app/app.dart';
import 'package:vietnamese_learning/app/app_state.dart';
import 'package:vietnamese_learning/app/audio_service.dart';
import 'package:vietnamese_learning/app/services.dart';

import 'fakes.dart';

/// Loads the demo pack with real file I/O. Call from setUpAll (outside the fake-async zone of testWidgets).
Future<ContentPack> loadDemoPack() =>
    ContentPack.load(DirectoryContentSource('content/packs/demo_original'));

/// Real content pack, real domain code, in-memory storage and fake plugins.
class Harness {
  Harness._(this.pack, this.clockRef);

  final ContentPack pack;
  final List<DateTime> clockRef;

  late final FakeAudioPlayer voice = FakeAudioPlayer();
  late final FakeAudioPlayer sfx = FakeAudioPlayer();
  late final FakeTts tts = FakeTts();
  late final FakeRecorder recorder = FakeRecorder();
  late final FakeRecordingFiles files = FakeRecordingFiles();
  final InMemoryLearnerRepository learners = InMemoryLearnerRepository();
  final InMemoryProgressRepository progress = InMemoryProgressRepository();
  final InMemorySettingsRepository settings = InMemorySettingsRepository();
  final InMemoryRecordingRepository recordings = InMemoryRecordingRepository();
  final LearningEventBus events = LearningEventBus();
  final List<LearningEvent> emitted = [];

  late AppServices services;
  late AppState state;

  DateTime now() => clockRef.first;
  void advance(Duration d) => clockRef[0] = clockRef.first.add(d);

  static Future<Harness> create({
    LearningMode? mode,
    SpeechRecognizerPort speech = const NoSpeechRecognizer(),
    ContentPack? pack,
  }) async {
    final loaded =
        pack ??
        await ContentPack.load(
          DirectoryContentSource('content/packs/demo_original'),
        );
    final h = Harness._(loaded, [DateTime(2026, 3, 1, 9)]);
    h.events.events.listen(h.emitted.add);
    h.services = AppServices(
      pack: loaded,
      learners: h.learners,
      progress: h.progress,
      settings: h.settings,
      recordings: h.recordings,
      progressService: ProgressService(
        progress: h.progress,
        events: h.events,
        clock: h.now,
      ),
      events: h.events,
      audio: AudioService(voice: h.voice, sfx: h.sfx, tts: h.tts, pack: loaded),
      recorder: h.recorder,
      speech: speech,
      recordingFiles: h.files,
      parentPin: ParentPinService(h.settings, clock: h.now, iterations: 20),
      clock: h.now,
    );
    h.state = AppState(h.services);
    await h.state.load();
    if (mode != null) await h.state.chooseMode(mode);
    return h;
  }

  /// A fresh AppState over the same storage, as after restarting the app.
  Future<AppState> restart() async {
    final s = AppState(services);
    await s.load();
    return s;
  }

  Future<void> pumpApp(
    WidgetTester tester, {
    Size size = const Size(1000, 900),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(VietnameseLearningApp(state: state));
    await tester.pump();
  }
}

Finder byKey(String key) => find.byKey(ValueKey(key));
