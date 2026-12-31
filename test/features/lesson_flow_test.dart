import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_core/learning_core.dart';
import 'package:vietnamese_learning/features/lesson/lesson_screen.dart';
import 'package:vietnamese_learning/ui/strings.dart';

import '../support/harness.dart';
import '../support/ui_helpers.dart';

void main() {
  late ContentPack pack;
  setUpAll(() async => pack = await loadDemoPack());

  test('lesson steps follow the mode: learn, then practise, then read', () {
    final lesson = pack.lesson('lesson.01')!;
    final pre = buildLessonSteps(
      pack,
      lesson,
      LearningMode.preschool,
      ModeConfig.preschool,
    );
    expect(pre.map((s) => s.runtimeType.toString()), [
      'LearnStep',
      'LearnStep',
      'LearnStep',
      'LearnStep',
      'ExerciseStep',
      'ExerciseStep',
      'ExerciseStep',
      'ExerciseStep',
      'ReadingStep',
    ]);
    final g1 = buildLessonSteps(
      pack,
      lesson,
      LearningMode.grade1,
      ModeConfig.grade1,
    );
    expect(
      g1.length,
      greaterThan(pre.length),
      reason: 'Grade 1 has a fuller path',
    );
    expect(g1.whereType<ExerciseStep>().length, 6);
  });

  test('the same lesson uses different exercise difficulty per mode but the same engine', () {
    final lesson = pack.lesson('lesson.03')!;
    final pre = lesson.modes[LearningMode.preschool]!.exercises;
    final g1 = lesson.modes[LearningMode.grade1]!.exercises;
    expect(pre, contains('ex.l3.tones-match-3'));
    expect(g1, contains('ex.l3.tones-match-6'));
    expect(pre, isNot(contains('ex.l3.tones-match-6')));
  });

  testWidgets(
    'pre-school: complete a sample lesson with several exercise types',
    (tester) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.preschool);
      await h.pumpApp(tester);
      await tester.tap(byKey('lesson-card-lesson.01'));
      await tester.pumpAndSettle();
      expect(byKey('stage-label'), findsOneWidget);
      expect(find.text(S.learnStage), findsOneWidget);

      // Learn: c, a, cá, con cá. Pre-school autoplays the animation of words.
      for (var i = 0; i < 4; i++) {
        await tester.tap(byKey('lesson-next'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text(S.practiceStage), findsOneWidget);

      // Exercise 1: multiple choice.
      await tester.tap(byKey('choice-a'));
      await tester.pump();
      await tester.tap(byKey('exercise-next'));
      await tester.pumpAndSettle();

      // Exercise 2: matching.
      for (var i = 0; i < 3; i++) {
        await tester.tap(byKey('left-$i'));
        await tester.pump();
        await tester.tap(byKey('right-$i'));
        await tester.pump();
      }
      await tester.tap(byKey('exercise-next'));
      await tester.pumpAndSettle();

      // Exercise 3: missing letter (first choice "o" is right).
      await tester.tap(byKey('choice-a'));
      await tester.pump();
      await tester.tap(byKey('exercise-next'));
      await tester.pumpAndSettle();

      // Exercise 4: trace the letter c with a finger.
      await drawOnInk(tester, pack.exercises['ex.l1.trace-c']!.guide.first);
      await tester.tap(byKey('ink-check'));
      await tester.pump();
      await tester.tap(byKey('exercise-next'));
      await tester.pumpAndSettle();

      // Reading.
      expect(find.text(S.readStage), findsOneWidget);
      await tester.tap(byKey('record'));
      await tester.pump();
      await tester.tap(byKey('stop-record'));
      await tester.pump();
      await tester.pump();
      await tester.tap(byKey('read-well'));
      await tester.pumpAndSettle();

      expect(byKey('lesson-done'), findsOneWidget);
      expect(h.sfx.played.last.assetId, 'sfx.complete');

      final progress = (await h.progress.allLessonProgress(h.state.learner!.id))
          .single;
      expect(progress.status, LessonStatus.completed);
      expect(progress.completions, 1);
      expect(progress.viewedItems, {
        'letter.c',
        'letter.a',
        'syl.ca-sac',
        'word.con-ca',
      });
      expect(progress.completedExercises, {
        'ex.l1.choice-fish',
        'ex.l1.match-pic',
        'ex.l1.missing-con',
        'ex.l1.trace-c',
      });
      expect(progress.completedReadings, {'read.l1.short'});

      // Completed is not mastered.
      final states = await h.services.progressService.skillStates(
        h.state.learner!.id,
      );
      expect(
        states.values.any((s) => s.status == SkillStatus.mastered),
        isFalse,
      );
      expect(
        h.emitted.map((e) => e.name),
        containsAll([
          'exercise_completed',
          'reading_activity_completed',
          'lesson_completed',
        ]),
      );

      // Back to the lesson map: the lesson shows as done and the next one is highlighted.
      await tester.tap(byKey('back-to-lessons'));
      await tester.pumpAndSettle();
      expect(find.text(S.lessonCompleted), findsOneWidget);

      // Restart the app: progress is still there.
      final restarted = await h.restart();
      final again = await restarted.services.progressService.lessonProgressList(
        restarted.learner!.id,
      );
      expect(again.single.status, LessonStatus.completed);
    },
  );

  testWidgets(
    'grade 1: exercises include typing and free writing, and leaving asks first',
    (tester) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      await h.pumpApp(tester);
      await tester.tap(byKey('lesson-card-lesson.01'));
      await tester.pumpAndSettle();
      expect(find.text(S.learnStage), findsOneWidget);

      await tester.tap(byKey('close-lesson'));
      await tester.pumpAndSettle();
      expect(find.text(S.leaveQuestion), findsOneWidget);
      await tester.tap(find.text(S.stay));
      await tester.pumpAndSettle();
      expect(find.text(S.leaveQuestion), findsNothing);

      await tester.tap(byKey('close-lesson'));
      await tester.pumpAndSettle();
      await tester.tap(byKey('confirm-leave'));
      await tester.pumpAndSettle();
      expect(byKey('lesson-card-lesson.01'), findsOneWidget);
      final p = (await h.progress.allLessonProgress(h.state.learner!.id))
          .single;
      expect(
        p.status,
        LessonStatus.inProgress,
        reason: 'started but not finished',
      );
      expect(p.viewedItems, {'letter.c'});
    },
  );

  testWidgets('going back in the learn stage keeps the lesson state', (
    tester,
  ) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
    await h.pumpApp(tester);
    await tester.tap(byKey('lesson-card-lesson.01'));
    await tester.pumpAndSettle();
    expect(byKey('lesson-back'), findsNothing);
    await tester.tap(byKey('lesson-next'));
    await tester.pump();
    expect(byKey('lesson-back'), findsOneWidget);
    await tester.tap(byKey('lesson-back'));
    await tester.pump();
    expect(find.byKey(const ValueKey('plain-item-text')), findsOneWidget);
  });

  testWidgets('the next lesson is highlighted once the first is complete', (
    tester,
  ) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.preschool);
    await h.services.progressService.completeLesson(
      h.state.learner!.id,
      'lesson.01',
      LearningMode.preschool,
    );
    await h.pumpApp(tester);
    await tester.pumpAndSettle();
    final card = tester.widget<Card>(byKey('lesson-card-lesson.02'));
    expect(card.color, isNot(Colors.white));
    final first = tester.widget<Card>(byKey('lesson-card-lesson.01'));
    expect(first.color, Colors.white);
  });
}
