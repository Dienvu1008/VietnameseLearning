import 'package:learning_core/learning_core.dart';
import 'package:test/test.dart';

import 'support.dart';

final t0 = DateTime(2026, 1, 1, 9);

Attempt attempt(
  int i, {
  required bool correct,
  DateTime? at,
  String skill = 'word.x',
  int hints = 0,
  int difficulty = 1,
}) =>
    Attempt(
      id: 'a$i',
      learnerId: 'kid',
      skillId: skill,
      activity: ActivityKind.exercise,
      activityId: 'ex.x',
      mode: LearningMode.grade1,
      correct: correct,
      at: at ?? t0.add(Duration(minutes: i)),
      hintsUsed: hints,
      difficulty: difficulty,
    );

void main() {
  const calc = MasteryCalculator();

  group('mastery', () {
    test('no attempts is unseen', () {
      expect(calc.compute('x', [], t0).status, SkillStatus.unseen);
    });

    test('a single correct answer is not mastery', () {
      final s = calc.compute('x', [attempt(0, correct: true)], t0);
      expect(s.status, SkillStatus.learning);
      expect(s.attempts, 1);
      expect(s.repeated, 0);
    });

    test(
        'five correct answers in one sitting are not mastery (needs spaced days)',
        () {
      final list = [for (var i = 0; i < 6; i++) attempt(i, correct: true)];
      final s = calc.compute('x', list, t0.add(const Duration(hours: 1)));
      expect(s.status, SkillStatus.practicing);
    });

    test('repeated success over several days is mastery', () {
      final list = [
        for (var i = 0; i < 5; i++)
          attempt(i, correct: true, at: t0.add(Duration(days: i)))
      ];
      final now = t0.add(const Duration(days: 5));
      final s = calc.compute('x', list, now);
      expect(s.status, SkillStatus.mastered);
      expect(s.masteredAt, list.last.at,
          reason: 'mastery was first demonstrated on the fifth attempt');
      expect(s.reviewDue, isFalse);
    });

    test('hints do not count toward the success streak', () {
      final list = [
        for (var i = 0; i < 5; i++)
          attempt(i,
              correct: true,
              at: t0.add(Duration(days: i)),
              hints: i == 4 ? 1 : 0),
      ];
      expect(calc.compute('x', list, t0.add(const Duration(days: 5))).status,
          SkillStatus.practicing);
    });

    test('a recent mistake breaks the streak', () {
      final list = [
        for (var i = 0; i < 6; i++)
          attempt(i, correct: i != 5, at: t0.add(Duration(days: i))),
      ];
      expect(calc.compute('x', list, t0.add(const Duration(days: 6))).status,
          SkillStatus.practicing);
    });

    test('old mistakes fade out of the window', () {
      final list = [
        attempt(0, correct: false, at: t0),
        attempt(1, correct: false, at: t0.add(const Duration(days: 1))),
        for (var i = 2; i < 12; i++)
          attempt(i, correct: true, at: t0.add(Duration(days: i))),
      ];
      final s = calc.compute('x', list, t0.add(const Duration(days: 12)));
      expect(s.status, SkillStatus.mastered);
      expect(s.incorrect, 2,
          reason: 'history is kept even when it no longer counts');
    });

    test('mastered skills become due for review after an idle period', () {
      final list = [
        for (var i = 0; i < 5; i++)
          attempt(i, correct: true, at: t0.add(Duration(days: i)))
      ];
      final later = list.last.at.add(const Duration(days: 8));
      final s = calc.compute('x', list, later);
      expect(s.status, SkillStatus.mastered);
      expect(s.reviewDue, isTrue);
    });

    test('policy is configurable', () {
      const strict = MasteryCalculator(MasteryPolicy(minAttempts: 8));
      final list = [
        for (var i = 0; i < 6; i++)
          attempt(i, correct: true, at: t0.add(Duration(days: i)))
      ];
      final now = t0.add(const Duration(days: 6));
      expect(calc.compute('x', list, now).status, SkillStatus.mastered);
      expect(strict.compute('x', list, now).status, SkillStatus.practicing);
    });

    test('weak skill detection', () {
      final list = [
        attempt(0, correct: false),
        attempt(1, correct: true),
        attempt(2, correct: false),
        attempt(3, correct: false),
      ];
      final s = calc.compute('x', list, t0.add(const Duration(hours: 1)));
      expect(calc.isWeak(s), isTrue);
      expect(calc.isWeak(calc.compute('x', [attempt(0, correct: false)], t0)),
          isFalse,
          reason: 'too few attempts');
    });

    test('harder exercises weigh more', () {
      final easyWrong = [
        attempt(0, correct: true, difficulty: 5),
        attempt(1, correct: false, difficulty: 1)
      ];
      final hardWrong = [
        attempt(0, correct: true, difficulty: 1),
        attempt(1, correct: false, difficulty: 5)
      ];
      final now = t0.add(const Duration(hours: 1));
      expect(calc.compute('x', easyWrong, now).weightedAccuracy,
          greaterThan(calc.compute('x', hardWrong, now).weightedAccuracy));
    });
  });

  group('ProgressService', () {
    late InMemoryProgressRepository repo;
    late LearningEventBus bus;
    late List<LearningEvent> events;
    late ProgressService service;
    late ContentPack pack;
    var now = t0;

    setUp(() async {
      pack = await loadDemo();
      repo = InMemoryProgressRepository();
      bus = LearningEventBus();
      events = [];
      bus.events.listen(events.add);
      now = t0;
      service = ProgressService(progress: repo, events: bus, clock: () => now);
    });

    tearDown(() => bus.dispose());

    ExerciseResult right() => const ExerciseResult(
        correct: true, feedback: FeedbackCode.correct, score: 1);
    ExerciseResult wrong() =>
        const ExerciseResult(correct: false, feedback: FeedbackCode.incorrect);

    Future<void> answer(String exId, ExerciseResult r) =>
        service.recordExercise(
            learnerId: 'kid',
            mode: LearningMode.grade1,
            exercise: pack.exercises[exId]!,
            result: r,
            lessonId: 'lesson.01');

    test('records one attempt per practised item and emits an event', () async {
      await answer('ex.l1.complete-word', right());
      final attempts = await repo.attempts('kid');
      expect(attempts.map((a) => a.skillId),
          unorderedEquals(['word.con-ca', 'syl.ca-sac']));
      expect(attempts.first.exerciseType, 'wordCompletion');
      expect(events.whereType<ExerciseCompleted>().single.correct, isTrue);
    });

    test('results that still need input are not recorded', () async {
      await answer(
          'ex.l1.write-ca',
          const ExerciseResult(
              correct: false, feedback: FeedbackCode.needsSelfCheck));
      expect(await repo.attempts('kid'), isEmpty);
    });

    test('completing a lesson is not mastering its skills', () async {
      await service.startLesson('kid', 'lesson.01', LearningMode.grade1);
      await answer('ex.l1.type', right());
      final done =
          await service.completeLesson('kid', 'lesson.01', LearningMode.grade1);
      expect(done.status, LessonStatus.completed);
      final states = await service.skillStates('kid');
      expect(states['word.con-ca']!.status, SkillStatus.learning);
      expect(events.whereType<LessonCompleted>().single.completions, 1);
      final again =
          await service.completeLesson('kid', 'lesson.01', LearningMode.grade1);
      expect(again.completions, 2);
    });

    test('skill_progressed fires when status changes', () async {
      for (var i = 0; i < 5; i++) {
        now = t0.add(Duration(days: i));
        await answer('ex.l1.type', right());
      }
      final progressed = events
          .whereType<SkillProgressed>()
          .where((e) => e.skillId == 'word.con-ca')
          .toList();
      expect(progressed.first.from, SkillStatus.unseen);
      expect(progressed.last.to, SkillStatus.mastered);
      expect((await service.skillStates('kid'))['word.con-ca']!.status,
          SkillStatus.mastered);
    });

    test('recommendations list weak skills before due reviews', () async {
      for (var i = 0; i < 4; i++) {
        now = t0.add(Duration(hours: i));
        await answer('ex.l2.type-qua', i == 0 ? right() : wrong());
      }
      for (var i = 0; i < 5; i++) {
        now = t0.add(Duration(days: i));
        await answer('ex.l1.type', right());
      }
      now = t0.add(const Duration(days: 30));
      final states = await service.skillStates('kid');
      final recs = service.recommendations(states);
      expect(recs.first.skillId, 'word.qua');
      expect(recs.first.kind, RecommendationKind.weak);
      expect(
          recs.any((r) =>
              r.skillId == 'word.con-ca' &&
              r.kind == RecommendationKind.dueReview),
          isTrue);
    });

    test('next lesson is the first uncompleted one for the mode', () async {
      final lessons = pack.lessons;
      expect(
          service.nextLesson(lessons, LearningMode.grade1, []), lessons.first);
      await service.completeLesson('kid', 'lesson.01', LearningMode.grade1);
      final progress = await service.lessonProgressList('kid');
      expect(service.nextLesson(lessons, LearningMode.grade1, progress)!.id,
          'lesson.02');
      expect(service.nextLesson(lessons, LearningMode.preschool, progress)!.id,
          'lesson.01',
          reason: 'progress is per mode');
    });

    test('summaries count unseen skills', () async {
      await answer('ex.l1.type', right());
      final s = service.summarize(
          ['word.con-ca', 'word.hoa'], await service.skillStates('kid'));
      expect(s.count(SkillStatus.learning), 1);
      expect(s.count(SkillStatus.unseen), 1);
    });

    test('reading attempts and events', () async {
      await service.recordReading(
          learnerId: 'kid',
          mode: LearningMode.preschool,
          reading: pack.readings['read.l1']!,
          correct: true,
          method: 'selfAssessed');
      expect((await repo.attempts('kid')).map((a) => a.skillId),
          ['word.con-ca', 'word.ba']);
      expect(
          events.whereType<ReadingActivityCompleted>().single.assessmentMethod,
          'selfAssessed');
    });

    test(
        'deleting learner data removes attempts and lesson progress only for that learner',
        () async {
      await answer('ex.l1.type', right());
      await service.startLesson('kid', 'lesson.01', LearningMode.grade1);
      await service.startLesson('other', 'lesson.01', LearningMode.grade1);
      await repo.deleteLearnerData('kid');
      expect(await repo.attempts('kid'), isEmpty);
      expect(await service.lessonProgressList('kid'), isEmpty);
      expect(await service.lessonProgressList('other'), hasLength(1));
    });
  });
}
