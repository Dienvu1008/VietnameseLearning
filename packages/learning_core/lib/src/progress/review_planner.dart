import '../content/content_models.dart';
import '../content/content_pack.dart';
import 'progress_service.dart';

/// One review exercise and the skill it was chosen for.
class ReviewItem {
  const ReviewItem(
      {required this.exercise, required this.skillId, required this.kind});

  final ExerciseDef exercise;
  final String skillId;
  final RecommendationKind kind;
}

/// Picks short review exercises for the skills that need practice.
///
/// Only exercises already used in lessons of the learner's mode are offered, so
/// a pre-school child never gets a Grade 1 exercise. Weak skills get the
/// easiest matching exercise first; due reviews get a harder one, because the
/// child once mastered them. Handwriting that cannot be checked automatically
/// is only chosen when nothing else practises the skill.
List<ReviewItem> planReview(
  ContentPack pack,
  LearningMode mode,
  List<Recommendation> recommendations, {
  int maxExercises = 4,
}) {
  final usable = <ExerciseDef>{};
  for (final lesson in pack.lessonsFor(mode)) {
    for (final id in lesson.modes[mode]!.exercises) {
      final e = pack.exercises[id];
      if (e != null) usable.add(e);
    }
  }
  final used = <String>{};
  final out = <ReviewItem>[];
  for (final r in recommendations) {
    if (out.length >= maxExercises) break;
    final candidates = usable
        .where((e) => e.itemIds.contains(r.skillId) && !used.contains(e.id))
        .toList()
      ..sort((a, b) {
        final freeA = _needsSelfCheck(a) ? 1 : 0;
        final freeB = _needsSelfCheck(b) ? 1 : 0;
        if (freeA != freeB) return freeA - freeB;
        return r.kind == RecommendationKind.weak
            ? a.difficulty.compareTo(b.difficulty)
            : b.difficulty.compareTo(a.difficulty);
      });
    if (candidates.isEmpty) continue;
    used.add(candidates.first.id);
    out.add(ReviewItem(
        exercise: candidates.first, skillId: r.skillId, kind: r.kind));
  }
  return out;
}

bool _needsSelfCheck(ExerciseDef e) =>
    e.type == ExerciseType.handwriting && e.handwritingMode != 'trace';
