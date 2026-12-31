import 'package:learning_core/learning_core.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  late ContentPack pack;
  setUpAll(() async => pack = await loadDemo());

  Recommendation rec(String skill, RecommendationKind kind) => Recommendation(
        skillId: skill,
        kind: kind,
        priority: 1,
        state: SkillState(
          skillId: skill,
          status: SkillStatus.learning,
          attempts: 4,
          correct: 1,
          incorrect: 3,
          repeated: 3,
          weightedAccuracy: 0.25,
          reviewDue: false,
        ),
      );

  test('weak skills get the easiest exercise of the learner mode', () {
    final plan = planReview(pack, LearningMode.grade1,
        [rec('word.con-ca', RecommendationKind.weak)]);
    expect(plan, hasLength(1));
    expect(plan.single.exercise.itemIds, contains('word.con-ca'));
    expect(plan.single.exercise.difficulty, 1);
  });

  test('due reviews get a harder exercise than weak ones', () {
    final weak = planReview(pack, LearningMode.grade1,
        [rec('word.con-ca', RecommendationKind.weak)]).single;
    final due = planReview(pack, LearningMode.grade1,
        [rec('word.con-ca', RecommendationKind.dueReview)]).single;
    expect(due.exercise.difficulty, greaterThan(weak.exercise.difficulty));
  });

  test('only exercises offered in the learner mode are used', () {
    // ex.l1.type exists only in Grade 1 lessons; pre-school must never receive it.
    final plan = planReview(pack, LearningMode.preschool,
        [rec('word.con-ca', RecommendationKind.dueReview)]);
    expect(plan.single.exercise.id, isNot('ex.l1.type'));
    final preIds = pack
        .lessonsFor(LearningMode.preschool)
        .expand((l) => l.modes[LearningMode.preschool]!.exercises)
        .toSet();
    expect(preIds, contains(plan.single.exercise.id));
  });

  test('self-checked handwriting is the last resort', () {
    final plan = planReview(pack, LearningMode.grade1,
        [rec('syl.ca-sac', RecommendationKind.dueReview)]);
    expect(plan.single.exercise.id, isNot('ex.l1.write-ca'));
  });

  test(
      'skills without any exercise are skipped, an exercise is not repeated, and the plan is capped',
      () {
    final plan = planReview(
      pack,
      LearningMode.grade1,
      [
        rec('does.not.exist', RecommendationKind.weak),
        rec('word.con-ca', RecommendationKind.weak),
        rec('word.con-ca', RecommendationKind.weak),
        rec('word.hoa', RecommendationKind.weak),
        rec('word.qua', RecommendationKind.weak),
        rec('word.nha', RecommendationKind.weak),
      ],
      maxExercises: 3,
    );
    expect(plan, hasLength(3));
    expect(plan.map((p) => p.exercise.id).toSet(), hasLength(3));
    expect(plan.any((p) => p.skillId == 'does.not.exist'), isFalse);
  });
}
