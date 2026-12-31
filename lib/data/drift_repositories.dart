import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:learning_core/learning_core.dart';

import 'app_database.dart';

int _ms(DateTime d) => d.toUtc().millisecondsSinceEpoch;
DateTime _dt(int ms) =>
    DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toLocal();
DateTime? _dtn(int? ms) => ms == null ? null : _dt(ms);

String _encodeSet(Set<String> s) => jsonEncode(s.toList()..sort());
Set<String> _decodeSet(String s) => s.isEmpty
    ? <String>{}
    : (jsonDecode(s) as List<dynamic>).cast<String>().toSet();

LearningMode _mode(String id) =>
    LearningMode.fromId(id) ?? LearningMode.preschool;

class DriftLearnerRepository implements LearnerRepository {
  DriftLearnerRepository(this._db);

  final AppDatabase _db;

  Learner _from(LearnerRow r) => Learner(
    id: r.id,
    nickname: r.nickname,
    mode: _mode(r.mode),
    createdAt: _dt(r.createdAtMs),
  );

  @override
  Future<List<Learner>> all() async {
    final rows = await (_db.select(
      _db.learners,
    )..orderBy([(t) => OrderingTerm.asc(t.createdAtMs)])).get();
    return rows.map(_from).toList();
  }

  @override
  Future<Learner?> byId(String id) async {
    final r = await (_db.select(
      _db.learners,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return r == null ? null : _from(r);
  }

  @override
  Future<void> save(Learner l) => _db
      .into(_db.learners)
      .insertOnConflictUpdate(
        LearnersCompanion.insert(
          id: l.id,
          nickname: l.nickname,
          mode: l.mode.id,
          createdAtMs: _ms(l.createdAt),
        ),
      );

  @override
  Future<void> delete(String id) =>
      (_db.delete(_db.learners)..where((t) => t.id.equals(id))).go();
}

class DriftProgressRepository implements ProgressRepository {
  DriftProgressRepository(this._db);

  final AppDatabase _db;

  @override
  Future<void> addAttempt(Attempt a) => _db
      .into(_db.attempts)
      .insert(
        AttemptsCompanion.insert(
          id: a.id,
          learnerId: a.learnerId,
          skillId: a.skillId,
          activity: a.activity.name,
          activityId: a.activityId,
          lessonId: Value(a.lessonId),
          exerciseType: Value(a.exerciseType),
          mode: a.mode.id,
          correct: a.correct,
          hintsUsed: Value(a.hintsUsed),
          difficulty: Value(a.difficulty),
          durationMs: Value(a.durationMs),
          method: Value(a.method),
          atMs: _ms(a.at),
        ),
      );

  @override
  Future<List<Attempt>> attempts(
    String learnerId, {
    String? skillId,
    DateTime? since,
  }) async {
    final q = _db.select(_db.attempts)
      ..where((t) => t.learnerId.equals(learnerId));
    if (skillId != null) q.where((t) => t.skillId.equals(skillId));
    if (since != null) q.where((t) => t.atMs.isBiggerOrEqualValue(_ms(since)));
    q.orderBy([(t) => OrderingTerm.asc(t.atMs)]);
    final rows = await q.get();
    return [
      for (final r in rows)
        Attempt(
          id: r.id,
          learnerId: r.learnerId,
          skillId: r.skillId,
          activity: ActivityKind.values.firstWhere(
            (k) => k.name == r.activity,
            orElse: () => ActivityKind.exercise,
          ),
          activityId: r.activityId,
          lessonId: r.lessonId,
          exerciseType: r.exerciseType,
          mode: _mode(r.mode),
          correct: r.correct,
          hintsUsed: r.hintsUsed,
          difficulty: r.difficulty,
          durationMs: r.durationMs,
          method: r.method,
          at: _dt(r.atMs),
        ),
    ];
  }

  LessonProgress _lesson(LessonProgressRow r) => LessonProgress(
    learnerId: r.learnerId,
    lessonId: r.lessonId,
    mode: _mode(r.mode),
    status: LessonStatus.values.firstWhere(
      (s) => s.name == r.status,
      orElse: () => LessonStatus.notStarted,
    ),
    viewedItems: _decodeSet(r.viewedItems),
    completedExercises: _decodeSet(r.completedExercises),
    completedReadings: _decodeSet(r.completedReadings),
    completions: r.completions,
    startedAt: _dtn(r.startedAtMs),
    lastActivityAt: _dtn(r.lastActivityAtMs),
    lastCompletedAt: _dtn(r.lastCompletedAtMs),
  );

  @override
  Future<LessonProgress?> lessonProgress(
    String learnerId,
    String lessonId,
    LearningMode mode,
  ) async {
    final r =
        await (_db.select(_db.lessonProgressRows)..where(
              (t) =>
                  t.learnerId.equals(learnerId) &
                  t.lessonId.equals(lessonId) &
                  t.mode.equals(mode.id),
            ))
            .getSingleOrNull();
    return r == null ? null : _lesson(r);
  }

  @override
  Future<List<LessonProgress>> allLessonProgress(String learnerId) async {
    final rows = await (_db.select(
      _db.lessonProgressRows,
    )..where((t) => t.learnerId.equals(learnerId))).get();
    return rows.map(_lesson).toList();
  }

  @override
  Future<void> saveLessonProgress(LessonProgress p) => _db
      .into(_db.lessonProgressRows)
      .insertOnConflictUpdate(
        LessonProgressRowsCompanion.insert(
          learnerId: p.learnerId,
          lessonId: p.lessonId,
          mode: p.mode.id,
          status: p.status.name,
          viewedItems: Value(_encodeSet(p.viewedItems)),
          completedExercises: Value(_encodeSet(p.completedExercises)),
          completedReadings: Value(_encodeSet(p.completedReadings)),
          completions: Value(p.completions),
          startedAtMs: Value(p.startedAt == null ? null : _ms(p.startedAt!)),
          lastActivityAtMs: Value(
            p.lastActivityAt == null ? null : _ms(p.lastActivityAt!),
          ),
          lastCompletedAtMs: Value(
            p.lastCompletedAt == null ? null : _ms(p.lastCompletedAt!),
          ),
        ),
      );

  @override
  Future<void> deleteLearnerData(String learnerId) => _db.transaction(() async {
    await (_db.delete(
      _db.attempts,
    )..where((t) => t.learnerId.equals(learnerId))).go();
    await (_db.delete(
      _db.lessonProgressRows,
    )..where((t) => t.learnerId.equals(learnerId))).go();
  });
}

class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);

  final AppDatabase _db;

  @override
  Future<String?> get(String key) async => (await (_db.select(
    _db.settings,
  )..where((t) => t.key.equals(key))).getSingleOrNull())?.value;

  @override
  Future<void> set(String key, String value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

  @override
  Future<void> remove(String key) =>
      (_db.delete(_db.settings)..where((t) => t.key.equals(key))).go();
}

class DriftRecordingRepository implements RecordingRepository {
  DriftRecordingRepository(this._db);

  final AppDatabase _db;

  @override
  Future<void> add(RecordingMeta m) => _db
      .into(_db.recordings)
      .insert(
        RecordingsCompanion.insert(
          id: m.id,
          learnerId: m.learnerId,
          readingId: m.readingId,
          path: m.path,
          createdAtMs: _ms(m.createdAt),
          durationMs: Value(m.durationMs),
        ),
      );

  @override
  Future<List<RecordingMeta>> forLearner(
    String learnerId, {
    String? readingId,
  }) async {
    final q = _db.select(_db.recordings)
      ..where((t) => t.learnerId.equals(learnerId));
    if (readingId != null) q.where((t) => t.readingId.equals(readingId));
    q.orderBy([(t) => OrderingTerm.desc(t.createdAtMs)]);
    return [
      for (final r in await q.get())
        RecordingMeta(
          id: r.id,
          learnerId: r.learnerId,
          readingId: r.readingId,
          path: r.path,
          createdAt: _dt(r.createdAtMs),
          durationMs: r.durationMs,
        ),
    ];
  }

  @override
  Future<void> remove(String id) =>
      (_db.delete(_db.recordings)..where((t) => t.id.equals(id))).go();
}
