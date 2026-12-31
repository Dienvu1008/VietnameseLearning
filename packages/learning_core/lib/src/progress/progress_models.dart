import '../content/content_models.dart';

/// What kind of activity produced an [Attempt].
enum ActivityKind { exercise, reading }

/// One scored try at a skill. Attempts are append-only: they are never edited
/// or silently dropped, so mastery can always be recomputed.
class Attempt {
  const Attempt({
    required this.id,
    required this.learnerId,
    required this.skillId,
    required this.activity,
    required this.activityId,
    required this.mode,
    required this.correct,
    required this.at,
    this.lessonId,
    this.exerciseType,
    this.hintsUsed = 0,
    this.difficulty = 1,
    this.durationMs,
    this.method = 'automatic',
  });

  final String id;
  final String learnerId;

  /// A lexicon item id (letter, syllable or word).
  final String skillId;
  final ActivityKind activity;

  /// The exercise or reading id.
  final String activityId;
  final String? lessonId;
  final String? exerciseType;
  final LearningMode mode;
  final bool correct;
  final int hintsUsed;
  final int difficulty;
  final int? durationMs;

  /// `automatic`, `selfAssessed` or `geometryCheck`, so reports can say how a result was decided.
  final String method;
  final DateTime at;
}

enum LessonStatus { notStarted, inProgress, completed }

class LessonProgress {
  const LessonProgress({
    required this.learnerId,
    required this.lessonId,
    required this.mode,
    this.status = LessonStatus.notStarted,
    this.viewedItems = const {},
    this.completedExercises = const {},
    this.completedReadings = const {},
    this.completions = 0,
    this.startedAt,
    this.lastActivityAt,
    this.lastCompletedAt,
  });

  final String learnerId;
  final String lessonId;
  final LearningMode mode;
  final LessonStatus status;
  final Set<String> viewedItems;
  final Set<String> completedExercises;
  final Set<String> completedReadings;

  /// How many times the lesson has been finished (repetition).
  final int completions;
  final DateTime? startedAt;
  final DateTime? lastActivityAt;
  final DateTime? lastCompletedAt;

  LessonProgress copyWith({
    LessonStatus? status,
    Set<String>? viewedItems,
    Set<String>? completedExercises,
    Set<String>? completedReadings,
    int? completions,
    DateTime? startedAt,
    DateTime? lastActivityAt,
    DateTime? lastCompletedAt,
  }) =>
      LessonProgress(
        learnerId: learnerId,
        lessonId: lessonId,
        mode: mode,
        status: status ?? this.status,
        viewedItems: viewedItems ?? this.viewedItems,
        completedExercises: completedExercises ?? this.completedExercises,
        completedReadings: completedReadings ?? this.completedReadings,
        completions: completions ?? this.completions,
        startedAt: startedAt ?? this.startedAt,
        lastActivityAt: lastActivityAt ?? this.lastActivityAt,
        lastCompletedAt: lastCompletedAt ?? this.lastCompletedAt,
      );
}

/// A local learner profile. Only a nickname is stored; no real name, birth
/// date or contact details.
class Learner {
  const Learner(
      {required this.id,
      required this.nickname,
      required this.mode,
      required this.createdAt});

  final String id;
  final String nickname;
  final LearningMode mode;
  final DateTime createdAt;

  Learner copyWith({String? nickname, LearningMode? mode}) => Learner(
      id: id,
      nickname: nickname ?? this.nickname,
      mode: mode ?? this.mode,
      createdAt: createdAt);
}

/// A recording a child made. The audio file stays on the device.
class RecordingMeta {
  const RecordingMeta({
    required this.id,
    required this.learnerId,
    required this.readingId,
    required this.path,
    required this.createdAt,
    this.durationMs,
  });

  final String id;
  final String learnerId;
  final String readingId;
  final String path;
  final DateTime createdAt;
  final int? durationMs;
}
