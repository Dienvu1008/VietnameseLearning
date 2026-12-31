import '../content/content_models.dart';
import '../exercise/exercise_engine.dart';
import 'events.dart';
import 'mastery.dart';
import 'progress_models.dart';
import 'repositories.dart';

typedef Clock = DateTime Function();
typedef IdGenerator = String Function();

/// Why a skill is suggested for practice.
enum RecommendationKind { weak, dueReview }

class Recommendation {
  const Recommendation(
      {required this.skillId,
      required this.kind,
      required this.priority,
      required this.state});

  final String skillId;
  final RecommendationKind kind;

  /// Higher is more urgent.
  final double priority;
  final SkillState state;
}

/// Counts of skills by status, used for lesson, topic and mode summaries.
class SkillSummary {
  const SkillSummary(this.counts);

  final Map<SkillStatus, int> counts;

  int count(SkillStatus s) => counts[s] ?? 0;
  int get total => counts.values.fold(0, (a, b) => a + b);
}

/// Records what a child does and derives progress from it.
class ProgressService {
  ProgressService({
    required ProgressRepository progress,
    LearningEventSink? events,
    MasteryCalculator calculator = const MasteryCalculator(),
    Clock? clock,
    IdGenerator? idGenerator,
  })  : _progress = progress,
        _events = events,
        _calc = calculator,
        _clock = clock ?? DateTime.now,
        _ids = idGenerator ?? _defaultIds();

  final ProgressRepository _progress;
  final LearningEventSink? _events;
  final MasteryCalculator _calc;
  final Clock _clock;
  final IdGenerator _ids;

  MasteryPolicy get policy => _calc.policy;

  static IdGenerator _defaultIds() {
    var n = 0;
    return () => '${DateTime.now().microsecondsSinceEpoch}-${n++}';
  }

  /// Stores one attempt per practised item and updates lesson progress.
  ///
  /// Results that still need input (`needsMoreInput`) are not recorded.
  Future<void> recordExercise({
    required String learnerId,
    required LearningMode mode,
    required ExerciseDef exercise,
    required ExerciseResult result,
    String? lessonId,
    int hintsUsed = 0,
    int? durationMs,
  }) async {
    if (result.needsMoreInput) return;
    final now = _clock();
    for (final itemId in exercise.itemIds) {
      await _addAttempt(
        Attempt(
          id: _ids(),
          learnerId: learnerId,
          skillId: itemId,
          activity: ActivityKind.exercise,
          activityId: exercise.id,
          lessonId: lessonId,
          exerciseType: exercise.type.name,
          mode: mode,
          correct: result.correct,
          hintsUsed: hintsUsed,
          difficulty: exercise.difficulty,
          durationMs: durationMs,
          method: result.method.name,
          at: now,
        ),
      );
    }
    _events?.emit(
      ExerciseCompleted(
        learnerId: learnerId,
        mode: mode,
        at: now,
        exerciseId: exercise.id,
        exerciseType: exercise.type.name,
        correct: result.correct,
        lessonId: lessonId,
      ),
    );
  }

  /// Records a finished reading activity. [correct] means the child read it
  /// acceptably by the stated [method] (`selfAssessed` or `textComparison`).
  Future<void> recordReading({
    required String learnerId,
    required LearningMode mode,
    required ReadingDef reading,
    required bool correct,
    required String method,
    String? lessonId,
  }) async {
    final now = _clock();
    for (final itemId in reading.itemIds) {
      await _addAttempt(
        Attempt(
          id: _ids(),
          learnerId: learnerId,
          skillId: itemId,
          activity: ActivityKind.reading,
          activityId: reading.id,
          lessonId: lessonId,
          mode: mode,
          correct: correct,
          method: method,
          at: now,
        ),
      );
    }
    _events?.emit(
      ReadingActivityCompleted(
        learnerId: learnerId,
        mode: mode,
        at: now,
        readingId: reading.id,
        assessmentMethod: method,
      ),
    );
  }

  Future<void> _addAttempt(Attempt attempt) async {
    final before = _calc.compute(
        attempt.skillId,
        await _progress.attempts(attempt.learnerId, skillId: attempt.skillId),
        attempt.at);
    await _progress.addAttempt(attempt);
    final after = _calc.compute(
        attempt.skillId,
        await _progress.attempts(attempt.learnerId, skillId: attempt.skillId),
        attempt.at);
    if (before.status != after.status) {
      _events?.emit(
        SkillProgressed(
          learnerId: attempt.learnerId,
          mode: attempt.mode,
          at: attempt.at,
          skillId: attempt.skillId,
          from: before.status,
          to: after.status,
        ),
      );
    }
  }

  Future<LessonProgress> _lesson(
          String learnerId, String lessonId, LearningMode mode) async =>
      await _progress.lessonProgress(learnerId, lessonId, mode) ??
      LessonProgress(learnerId: learnerId, lessonId: lessonId, mode: mode);

  Future<LessonProgress> startLesson(
      String learnerId, String lessonId, LearningMode mode) async {
    final p = await _lesson(learnerId, lessonId, mode);
    final now = _clock();
    final updated = p.copyWith(
      status: p.status == LessonStatus.notStarted
          ? LessonStatus.inProgress
          : p.status,
      startedAt: p.startedAt ?? now,
      lastActivityAt: now,
    );
    await _progress.saveLessonProgress(updated);
    return updated;
  }

  Future<void> markItemViewed(String learnerId, String lessonId,
      LearningMode mode, String itemId) async {
    final p = await _lesson(learnerId, lessonId, mode);
    await _progress.saveLessonProgress(
      p.copyWith(
        viewedItems: {...p.viewedItems, itemId},
        status: p.status == LessonStatus.notStarted
            ? LessonStatus.inProgress
            : p.status,
        startedAt: p.startedAt ?? _clock(),
        lastActivityAt: _clock(),
      ),
    );
  }

  Future<void> markExerciseCompleted(String learnerId, String lessonId,
      LearningMode mode, String exerciseId) async {
    final p = await _lesson(learnerId, lessonId, mode);
    await _progress.saveLessonProgress(
      p.copyWith(
        completedExercises: {...p.completedExercises, exerciseId},
        status: p.status == LessonStatus.notStarted
            ? LessonStatus.inProgress
            : p.status,
        startedAt: p.startedAt ?? _clock(),
        lastActivityAt: _clock(),
      ),
    );
  }

  Future<void> markReadingCompleted(String learnerId, String lessonId,
      LearningMode mode, String readingId) async {
    final p = await _lesson(learnerId, lessonId, mode);
    await _progress.saveLessonProgress(
      p.copyWith(
        completedReadings: {...p.completedReadings, readingId},
        status: p.status == LessonStatus.notStarted
            ? LessonStatus.inProgress
            : p.status,
        startedAt: p.startedAt ?? _clock(),
        lastActivityAt: _clock(),
      ),
    );
  }

  /// Marks a lesson finished. Counts repetitions; the lesson stays completed
  /// but is not treated as mastered.
  Future<LessonProgress> completeLesson(
      String learnerId, String lessonId, LearningMode mode) async {
    final p = await _lesson(learnerId, lessonId, mode);
    final now = _clock();
    final updated = p.copyWith(
      status: LessonStatus.completed,
      completions: p.completions + 1,
      startedAt: p.startedAt ?? now,
      lastActivityAt: now,
      lastCompletedAt: now,
    );
    await _progress.saveLessonProgress(updated);
    _events?.emit(
      LessonCompleted(
        learnerId: learnerId,
        mode: mode,
        at: now,
        lessonId: lessonId,
        completions: updated.completions,
      ),
    );
    return updated;
  }

  /// Current state of every skill the learner has attempted.
  Future<Map<String, SkillState>> skillStates(String learnerId) async =>
      _calc.computeAll(await _progress.attempts(learnerId), _clock());

  Future<List<LessonProgress>> lessonProgressList(String learnerId) =>
      _progress.allLessonProgress(learnerId);

  /// Summarises [skillIds] by status; unseen skills are counted as `unseen`.
  SkillSummary summarize(
      Iterable<String> skillIds, Map<String, SkillState> states) {
    final counts = <SkillStatus, int>{};
    for (final id in skillIds.toSet()) {
      final s = states[id]?.status ?? SkillStatus.unseen;
      counts[s] = (counts[s] ?? 0) + 1;
    }
    return SkillSummary(counts);
  }

  /// Skills worth practising next, most urgent first.
  List<Recommendation> recommendations(Map<String, SkillState> states,
      {int limit = 5}) {
    final out = <Recommendation>[];
    for (final s in states.values) {
      if (_calc.isWeak(s)) {
        out.add(
          Recommendation(
            skillId: s.skillId,
            kind: RecommendationKind.weak,
            priority: 2 + (1 - s.weightedAccuracy),
            state: s,
          ),
        );
      } else if (s.reviewDue) {
        final idle = _clock().difference(s.lastAttemptAt!).inDays;
        out.add(
          Recommendation(
            skillId: s.skillId,
            kind: RecommendationKind.dueReview,
            priority: 1 + (idle / 365).clamp(0, 1),
            state: s,
          ),
        );
      }
    }
    out.sort((a, b) => b.priority.compareTo(a.priority));
    return out.take(limit).toList();
  }

  /// The first lesson in order that the learner has not completed in [mode],
  /// or `null` when all are done. Completion is not mastery; use
  /// [recommendations] to find what needs review.
  LessonDef? nextLesson(List<LessonDef> lessons, LearningMode mode,
      List<LessonProgress> progress) {
    final done = {
      for (final p in progress)
        if (p.mode == mode && p.status == LessonStatus.completed) p.lessonId,
    };
    for (final l in lessons) {
      if (l.supports(mode) && !done.contains(l.id)) return l;
    }
    return null;
  }
}
