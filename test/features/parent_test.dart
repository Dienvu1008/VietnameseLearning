import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_core/learning_core.dart';
import 'package:vietnamese_learning/ui/strings.dart';

import '../support/harness.dart';

Future<void> passGate(WidgetTester tester) async {
  await tester.tap(byKey('open-parents'));
  await tester.pumpAndSettle();
  final q = tester.widget<Text>(byKey('gate-question')).data!; // "a + b = ?"
  final m = RegExp(r'(\d+) \+ (\d+)').firstMatch(q)!;
  final sum = int.parse(m.group(1)!) + int.parse(m.group(2)!);
  await tester.enterText(byKey('gate-field'), '$sum');
  await tester.tap(byKey('gate-enter'));
  await tester.pumpAndSettle();
}

void main() {
  late ContentPack pack;
  setUpAll(() async => pack = await loadDemoPack());

  testWidgets('a wrong answer keeps the gate closed, the right one opens it', (
    tester,
  ) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
    await h.pumpApp(tester);
    await tester.tap(byKey('open-parents'));
    await tester.pumpAndSettle();
    await tester.enterText(byKey('gate-field'), '1');
    await tester.tap(byKey('gate-enter'));
    await tester.pumpAndSettle();
    expect(byKey('gate-wrong'), findsOneWidget);
    expect(find.text(S.progressTitle), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await passGate(tester);
    expect(find.text(S.progressTitle), findsOneWidget);
  });

  testWidgets('shows completed lessons separately from mastered skills', (
    tester,
  ) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
    final id = h.state.learner!.id;
    await h.services.progressService.completeLesson(
      id,
      'lesson.01',
      LearningMode.grade1,
    );
    // Five correct answers on different days master word.con-ca.
    final ex = pack.exercises['ex.l1.type']!;
    for (var d = 0; d < 5; d++) {
      h.advance(const Duration(days: 1));
      await h.services.progressService.recordExercise(
        learnerId: id,
        mode: LearningMode.grade1,
        exercise: ex,
        result: const ExerciseResult(
          correct: true,
          feedback: FeedbackCode.correct,
          score: 1,
        ),
        lessonId: 'lesson.01',
      );
    }
    await h.pumpApp(tester);
    await passGate(tester);
    expect(
      find.text(
        '${S.lessonsDone}: 1 / ${pack.lessonsFor(LearningMode.grade1).length}',
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(
            find
                .descendant(
                  of: byKey('stat-mastered'),
                  matching: find.byType(Text),
                )
                .first,
          )
          .data,
      '1',
    );
    expect(find.text(S.doneNotMastered), findsOneWidget);
    expect(byKey('lesson-row-lesson.01'), findsOneWidget);
  });

  testWidgets('recommends weak skills for review', (tester) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
    final id = h.state.learner!.id;
    final ex = pack.exercises['ex.l2.type-qua']!;
    for (var i = 0; i < 4; i++) {
      h.advance(const Duration(hours: 1));
      await h.services.progressService.recordExercise(
        learnerId: id,
        mode: LearningMode.grade1,
        exercise: ex,
        result: const ExerciseResult(
          correct: false,
          feedback: FeedbackCode.incorrect,
        ),
      );
    }
    await h.pumpApp(tester);
    await passGate(tester);
    await tester.scrollUntilVisible(
      byKey('rec-word.qua'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(byKey('rec-word.qua'), findsOneWidget);
    expect(find.textContaining(S.reviewWeak), findsOneWidget);
  });

  testWidgets('lists recordings and deletes one, including the file', (
    tester,
  ) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
    final id = h.state.learner!.id;
    final path = await h.files.newPath(id, 'r1');
    await h.recordings.add(
      RecordingMeta(
        id: 'r1',
        learnerId: id,
        readingId: 'read.l1',
        path: path,
        createdAt: h.now(),
        durationMs: 2300,
      ),
    );
    await h.pumpApp(tester);
    await passGate(tester);
    await tester.scrollUntilVisible(
      byKey('recording-r1'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Bà và con cá'), findsOneWidget);
    await tester.tap(byKey('delete-recording-r1'));
    await tester.pumpAndSettle();
    expect(byKey('recording-r1'), findsNothing);
    expect(h.files.deleted, [path]);
    expect(await h.recordings.forLearner(id), isEmpty);
  });

  testWidgets(
    'deleting all data removes progress, recordings and the learner',
    (tester) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      final id = h.state.learner!.id;
      await h.services.progressService.completeLesson(
        id,
        'lesson.01',
        LearningMode.grade1,
      );
      final path = await h.files.newPath(id, 'r1');
      await h.recordings.add(
        RecordingMeta(
          id: 'r1',
          learnerId: id,
          readingId: 'read.l1',
          path: path,
          createdAt: h.now(),
        ),
      );
      await h.pumpApp(tester);
      await passGate(tester);
      await tester.scrollUntilVisible(
        byKey('delete-all'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(byKey('delete-all'));
      await tester.pumpAndSettle();
      await tester.tap(byKey('delete-all'));
      await tester.pumpAndSettle();
      expect(find.text(S.deleteAllWarning), findsOneWidget);
      await tester.tap(byKey('confirm-delete-all'));
      await tester.pumpAndSettle();

      expect(
        find.text(S.chooseTitle),
        findsOneWidget,
        reason: 'back to mode selection',
      );
      expect(await h.learners.all(), isEmpty);
      expect(await h.progress.allLessonProgress(id), isEmpty);
      expect(await h.recordings.forLearner(id), isEmpty);
      expect(h.files.files, isEmpty);
      expect(await h.settings.get('current_learner_id'), isNull);
    },
  );

  testWidgets('states the privacy promise and the content status', (
    tester,
  ) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.preschool);
    await h.pumpApp(tester);
    await passGate(tester);
    await tester.scrollUntilVisible(
      find.text(S.assessmentNote),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(S.privacyBody), findsOneWidget);
    expect(find.text(S.contentDemo), findsOneWidget);
    expect(
      find.text(S.contentUnreviewed),
      findsOneWidget,
      reason: 'draft content must say it is a draft',
    );
    expect(find.text(S.assessmentNote), findsOneWidget);
  });
}
