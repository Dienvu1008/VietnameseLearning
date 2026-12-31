import 'package:flutter_test/flutter_test.dart';
import 'package:learning_core/learning_core.dart';
import 'package:vietnamese_learning/ui/strings.dart';

import '../support/harness.dart';

Future<void> practise(
  Harness h,
  String exerciseId,
  bool correct, {
  int times = 1,
}) async {
  for (var i = 0; i < times; i++) {
    h.advance(const Duration(minutes: 30));
    await h.services.progressService.recordExercise(
      learnerId: h.state.learner!.id,
      mode: h.state.mode!,
      exercise: h.pack.exercises[exerciseId]!,
      result: ExerciseResult(
        correct: correct,
        feedback: correct ? FeedbackCode.correct : FeedbackCode.incorrect,
      ),
    );
  }
}

void main() {
  late ContentPack pack;
  setUpAll(() async => pack = await loadDemoPack());

  testWidgets('no review banner for a new learner', (tester) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
    await h.pumpApp(tester);
    await tester.pumpAndSettle();
    expect(byKey('review-banner'), findsNothing);
  });

  testWidgets(
    'review session runs an easy exercise for the weak skill and finishes',
    (tester) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.preschool);
      await practise(h, 'ex.l2.choice-fruit', false, times: 4);
      await h.pumpApp(tester);
      await tester.pumpAndSettle();
      expect(byKey('review-banner'), findsOneWidget);

      await tester.tap(byKey('start-review'));
      await tester.pumpAndSettle();
      expect(find.text(S.practiceStage), findsOneWidget);
      await tester.tap(byKey('choice-a')); // quả
      await tester.pump();
      await tester.tap(byKey('exercise-next'));
      await tester.pumpAndSettle();
      expect(find.text(S.reviewDoneTitle), findsOneWidget);

      final attempts = await h.progress.attempts(h.state.learner!.id);
      expect(attempts.length, 5);
      expect(attempts.last.correct, isTrue);
      expect(
        attempts.last.lessonId,
        isNull,
        reason: 'a review is not part of a lesson',
      );
      expect(await h.progress.allLessonProgress(h.state.learner!.id), isEmpty);
      expect(h.emitted.whereType<LessonCompleted>(), isEmpty);

      await tester.tap(byKey('back-to-lessons'));
      await tester.pumpAndSettle();
      expect(byKey('lesson-card-lesson.01'), findsOneWidget);
    },
  );

  testWidgets(
    'a mastered skill that has not been practised for a week is offered for review',
    (tester) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      for (var d = 0; d < 5; d++) {
        h.advance(const Duration(days: 1));
        await h.services.progressService.recordExercise(
          learnerId: h.state.learner!.id,
          mode: LearningMode.grade1,
          exercise: pack.exercises['ex.l1.choice-fish']!,
          result: const ExerciseResult(
            correct: true,
            feedback: FeedbackCode.correct,
            score: 1,
          ),
        );
      }
      final states = await h.services.progressService.skillStates(
        h.state.learner!.id,
      );
      expect(states['word.con-ca']!.status, SkillStatus.mastered);
      expect(
        h.services.progressService.recommendations(states),
        isEmpty,
        reason: 'fresh success needs no review',
      );

      h.advance(const Duration(days: 10));
      await h.pumpApp(tester);
      await tester.pumpAndSettle();
      expect(byKey('review-banner'), findsOneWidget);
    },
  );
}
