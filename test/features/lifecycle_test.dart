import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_core/learning_core.dart';
import 'package:vietnamese_learning/app/app_scope.dart';
import 'package:vietnamese_learning/features/learn/learn_item_view.dart';
import 'package:vietnamese_learning/ui/strings.dart';
import 'package:vietnamese_learning/ui/theme.dart';

import '../support/harness.dart';
import '../support/ui_helpers.dart';

/// Interruptions: the app going to the background, a call, switching apps.
void main() {
  late ContentPack pack;
  setUpAll(() async => pack = await loadDemoPack());

  testWidgets('a recording in progress is cancelled when the app is paused', (
    tester,
  ) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
    await pumpReading(tester, h, 'read.l1');
    await tester.tap(byKey('record'));
    await tester.pump();
    expect(h.recorder.isRecording, isTrue);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(h.recorder.isRecording, isFalse);
    expect(h.recorder.cancels, 1);
    expect(find.text(S.recordingInterrupted), findsOneWidget);
    expect(
      byKey('record'),
      findsOneWidget,
      reason: 'the child can start again',
    );
    expect(
      await h.recordings.forLearner(h.state.learner!.id),
      isEmpty,
      reason: 'nothing half-finished is kept',
    );

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.tap(byKey('record'));
    await tester.pump();
    expect(h.recorder.isRecording, isTrue);
    await tester.tap(byKey('stop-record'));
    await tester.pump();
    await tester.pump();
    expect(byKey('saved-note'), findsOneWidget);
  });

  testWidgets(
    'going to the background stops audio and does not touch a finished recording',
    (tester) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      await pumpReading(tester, h, 'read.l1');
      await tester.tap(byKey('record'));
      await tester.pump();
      await tester.tap(byKey('stop-record'));
      await tester.pump();
      await tester.pump();
      final stopsBefore = h.voice.stops;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(h.voice.stops, greaterThan(stopsBefore));
      expect(await h.recordings.forLearner(h.state.learner!.id), hasLength(1));
      expect(h.files.deleted, isEmpty);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    },
  );

  testWidgets(
    'the spelling animation pauses when the app is paused and stays paused after resume',
    (tester) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      tester.view.physicalSize = const Size(1000, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        AppScope(
          state: h.state,
          child: MaterialApp(
            theme: buildTheme(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: LearnItemView(item: pack.items['word.con-ca']!),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(byKey('play-pause'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1500));
      expect(tester.widget<IconButton>(byKey('play-pause')).tooltip, S.pause);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(
        tester.widget<IconButton>(byKey('play-pause')).tooltip,
        S.play,
        reason: 'paused',
      );
      await tester.pump(const Duration(seconds: 5));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(
        tester.widget<IconButton>(byKey('play-pause')).tooltip,
        S.play,
        reason: 'the child restarts it',
      );
    },
  );
}
