import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_core/learning_core.dart';
import 'package:vietnamese_learning/ui/strings.dart';

import '../support/fakes.dart';
import '../support/harness.dart';
import '../support/ui_helpers.dart';

void main() {
  late ContentPack pack;
  setUpAll(() async => pack = await loadDemoPack());

  testWidgets(
    'shows the passage and can read each sentence aloud (computer voice, labelled)',
    (tester) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      await pumpReading(tester, h, 'read.l1');
      expect(find.text('Bà có con cá.'), findsOneWidget);
      expect(find.text('Cá to.'), findsOneWidget);
      await tester.tap(byKey('listen-s2'));
      await tester.pump();
      expect(h.tts.spoken, ['Cá to.']);
      expect(find.text(S.computerVoice), findsOneWidget);
    },
  );

  testWidgets('record, save, play back and finish with a self-assessment', (
    tester,
  ) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
    var done = 0;
    await pumpReading(tester, h, 'read.l1', onDone: () => done++);

    await tester.tap(byKey('record'));
    await tester.pump();
    expect(h.recorder.isRecording, isTrue);
    expect(byKey('stop-record'), findsOneWidget);

    await tester.tap(byKey('stop-record'));
    await tester.pump();
    await tester.pump();
    expect(byKey('saved-note'), findsOneWidget);
    expect(byKey('play-mine'), findsOneWidget);

    final saved = await h.recordings.forLearner(h.state.learner!.id);
    expect(saved, hasLength(1));
    expect(saved.single.readingId, 'read.l1');
    expect(saved.single.durationMs, 2300);

    await tester.tap(byKey('play-mine'));
    await tester.pump();
    expect(h.voice.played.last.filePath, saved.single.path);

    await tester.tap(byKey('read-well'));
    await tester.pump();
    await tester.pump();
    expect(done, 1);
    final attempts = await allAttempts(h);
    expect(attempts.map((a) => a.skillId), ['word.con-ca', 'word.ba']);
    expect(
      attempts.every((a) => a.correct && a.method == 'selfAssessed'),
      isTrue,
    );
    expect(
      h.emitted.whereType<ReadingActivityCompleted>().single.assessmentMethod,
      'selfAssessed',
    );
  });

  testWidgets('only the newest recording of a reading is kept', (tester) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
    await pumpReading(tester, h, 'read.l1');
    for (var i = 0; i < 2; i++) {
      await tester.tap(byKey('record'));
      await tester.pump();
      await tester.tap(byKey('stop-record'));
      await tester.pump();
      await tester.pump();
    }
    final saved = await h.recordings.forLearner(h.state.learner!.id);
    expect(saved, hasLength(1));
    expect(
      h.files.deleted,
      hasLength(1),
      reason: 'the older file was removed from disk',
    );
    expect(h.files.files, {saved.single.path});
  });

  testWidgets(
    'microphone permission denied is explained and the activity still works',
    (tester) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      h.recorder.permissionResult = RecordingPermission.denied;
      var done = 0;
      await pumpReading(tester, h, 'read.l1', onDone: () => done++);
      await tester.tap(byKey('record'));
      await tester.pump();
      await tester.pump();
      expect(find.text(S.micDenied), findsOneWidget);
      expect(byKey('record'), findsOneWidget, reason: 'can try again');
      expect(await h.recordings.forLearner(h.state.learner!.id), isEmpty);

      await tester.tap(byKey('read-well'));
      await tester.pump();
      await tester.pump();
      expect(done, 1);
    },
  );

  testWidgets('no input device, and failures while stopping, are handled', (
    tester,
  ) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
    h.recorder.failOnStart = const RecordingFailure(
      RecordingFailureReason.noInputDevice,
    );
    await pumpReading(tester, h, 'read.l1');
    await tester.tap(byKey('record'));
    await tester.pump();
    await tester.pump();
    expect(find.text(S.micMissing), findsOneWidget);

    h.recorder.failOnStart = null;
    h.recorder.failOnStop = const RecordingFailure(
      RecordingFailureReason.platformError,
      'boom',
    );
    await tester.tap(byKey('record'));
    await tester.pump();
    await tester.tap(byKey('stop-record'));
    await tester.pump();
    await tester.pump();
    expect(find.text(S.micError), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(byKey('record'), findsOneWidget);
    expect(await h.recordings.forLearner(h.state.learner!.id), isEmpty);
  });

  testWidgets(
    'unsupported platform recording degrades to listening and self-assessment',
    (tester) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      h.recorder.failOnStart = const RecordingFailure(
        RecordingFailureReason.unsupported,
      );
      await pumpReading(tester, h, 'read.l1');
      await tester.tap(byKey('record'));
      await tester.pump();
      await tester.pump();
      expect(find.text(S.micUnsupported), findsOneWidget);
      expect(byKey('read-well'), findsOneWidget);
    },
  );

  testWidgets('skipping does not count against the child', (tester) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
    var done = 0;
    await pumpReading(tester, h, 'read.l1', onDone: () => done++);
    await tester.tap(byKey('read-later'));
    await tester.pump();
    await tester.pump();
    expect(done, 1);
    expect(await allAttempts(h), isEmpty);
  });

  testWidgets('leaving while recording cancels the recording', (tester) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
    await pumpReading(tester, h, 'read.l1');
    await tester.tap(byKey('record'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    expect(h.recorder.cancels, 1);
    expect(await h.recordings.forLearner(h.state.learner!.id), isEmpty);
  });

  group('with a speech recogniser available', () {
    testWidgets(
      'compares the transcript with the text and labels it as text comparison',
      (tester) async {
        final h = await Harness.create(
          pack: pack,
          mode: LearningMode.grade1,
          speech: FakeSpeech(transcript: 'ba có con cá'),
        );
        await pumpReading(tester, h, 'read.l1');
        await tester.tap(byKey('record'));
        await tester.pump();
        await tester.tap(byKey('stop-record'));
        await tester.pump();
        await tester.pump();
        await tester.pump();
        expect(find.text(S.assessmentNote), findsOneWidget);
        expect(
          find.text('bà'),
          findsOneWidget,
          reason: 'the word whose tone was not recognised is listed',
        );
        await tester.tap(byKey('read-well'));
        await tester.pump();
        await tester.pump();
        expect((await allAttempts(h)).first.method, 'textComparison');
      },
    );

    testWidgets('an unavailable recogniser is silently skipped', (
      tester,
    ) async {
      final h = await Harness.create(
        pack: pack,
        mode: LearningMode.grade1,
        speech: FakeSpeech(available: false),
      );
      await pumpReading(tester, h, 'read.l1');
      await tester.tap(byKey('record'));
      await tester.pump();
      await tester.tap(byKey('stop-record'));
      await tester.pump();
      await tester.pump();
      expect(find.text(S.assessmentNote), findsNothing);
      expect(byKey('read-well'), findsOneWidget);
    });
  });
}
