import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:learning_core/learning_core.dart';
import 'package:vietnamese_learning/app/app.dart';
import 'package:vietnamese_learning/app/asset_content_source.dart';
import 'package:vietnamese_learning/app/bootstrap.dart';
import 'package:vietnamese_learning/app/recording_files.dart';
import 'package:vietnamese_learning/data/app_database.dart';
import 'package:vietnamese_learning/ui/strings.dart';

import '../test/support/fakes.dart';

/// Real Flutter engine, real asset bundle, real SQLite file on disk, real
/// widgets. Only the hardware plugins (speaker, microphone, TTS) are faked.
///
/// Run: flutter test integration_test -d windows
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('learn, practise, close the app, reopen and find the progress', (
    tester,
  ) async {
    final dir = await Directory.systemTemp.createTemp('vl_it');
    final dbFile = File('${dir.path}/app.sqlite');
    final pack = await ContentPack.load(AssetContentSource(demoPackAssetRoot));

    Future<dynamic> launch() async {
      final state = await buildAppState(
        db: AppDatabase(NativeDatabase(dbFile)),
        pack: pack,
        voice: FakeAudioPlayer(),
        sfx: FakeAudioPlayer(),
        tts: FakeTts(),
        recorder: FakeRecorder(),
        recordingFiles: DiskRecordingFiles(() async => dir.path),
      );
      await tester.pumpWidget(VietnameseLearningApp(state: state));
      await tester.pumpAndSettle();
      return state;
    }

    // First launch: choose Grade 1 mode.
    var state = await launch();
    expect(find.text(S.chooseTitle), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('mode-grade1')));
    await tester.pumpAndSettle();
    expect(find.text(S.grade1Title), findsOneWidget);

    // Open lesson 1, step through the learn items, answer the first exercise.
    await tester.tap(find.byKey(const ValueKey('lesson-card-lesson.01')));
    await tester.pumpAndSettle();
    final learnCount = pack
        .lesson('lesson.01')!
        .modes[LearningMode.grade1]!
        .learnItems
        .length;
    for (var i = 0; i < learnCount; i++) {
      await tester.tap(find.byKey(const ValueKey('lesson-next')));
      await tester.pumpAndSettle();
    }
    expect(find.text(S.practiceStage), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('choice-a')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('exercise-next')), findsOneWidget);

    // Leave the lesson half way.
    await tester.tap(find.byKey(const ValueKey('close-lesson')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-leave')));
    await tester.pumpAndSettle();

    // "Restart": a new database connection and a new app state over the same file.
    await tester.pumpWidget(const SizedBox());
    await state.services.progress
        .attempts(state.learner!.id)
        .then((a) => expect(a, hasLength(1)));
    state = await launch();

    // Mode and progress survived: no mode selection, lesson is in progress.
    expect(find.text(S.chooseTitle), findsNothing);
    expect(find.text(S.grade1Title), findsOneWidget);
    expect(find.text(S.lessonInProgress), findsOneWidget);
    final attempts = await state.services.progress.attempts(state.learner!.id);
    expect(attempts.single.skillId, 'word.con-ca');
    expect(attempts.single.correct, isTrue);
    final lp = (await state.services.progress.allLessonProgress(
      state.learner!.id,
    )).single;
    expect(lp.viewedItems.length, learnCount);
    expect(
      lp.completedExercises,
      isEmpty,
      reason: 'left before pressing next on the exercise',
    );
  });

  testWidgets('the bundled pack loads from assets and validates', (
    tester,
  ) async {
    final report = await validatePack(AssetContentSource(demoPackAssetRoot));
    expect(report.errors, isEmpty, reason: report.format());
  });
}
