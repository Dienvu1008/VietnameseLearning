import '../content/content_models.dart';
import 'progress_models.dart';

/// Storage contracts. The domain depends on these interfaces only, so a SQLite
/// implementation today and a synchronising one later are interchangeable.
abstract class LearnerRepository {
  Future<List<Learner>> all();
  Future<Learner?> byId(String id);
  Future<void> save(Learner learner);
  Future<void> delete(String id);
}

abstract class ProgressRepository {
  Future<void> addAttempt(Attempt attempt);
  Future<List<Attempt>> attempts(String learnerId,
      {String? skillId, DateTime? since});
  Future<LessonProgress?> lessonProgress(
      String learnerId, String lessonId, LearningMode mode);
  Future<List<LessonProgress>> allLessonProgress(String learnerId);
  Future<void> saveLessonProgress(LessonProgress progress);

  /// Removes everything stored about a learner (privacy: "delete my data").
  Future<void> deleteLearnerData(String learnerId);
}

abstract class SettingsRepository {
  Future<String?> get(String key);
  Future<void> set(String key, String value);
  Future<void> remove(String key);
}

abstract class RecordingRepository {
  Future<void> add(RecordingMeta meta);
  Future<List<RecordingMeta>> forLearner(String learnerId, {String? readingId});
  Future<void> remove(String id);
}

class InMemoryLearnerRepository implements LearnerRepository {
  final Map<String, Learner> _data = {};

  @override
  Future<List<Learner>> all() async =>
      _data.values.toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  @override
  Future<Learner?> byId(String id) async => _data[id];

  @override
  Future<void> delete(String id) async => _data.remove(id);

  @override
  Future<void> save(Learner learner) async => _data[learner.id] = learner;
}

class InMemoryProgressRepository implements ProgressRepository {
  final List<Attempt> _attempts = [];
  final Map<String, LessonProgress> _lessons = {};

  String _key(String learnerId, String lessonId, LearningMode mode) =>
      '$learnerId|$lessonId|${mode.id}';

  @override
  Future<void> addAttempt(Attempt attempt) async => _attempts.add(attempt);

  @override
  Future<List<Attempt>> attempts(String learnerId,
          {String? skillId, DateTime? since}) async =>
      [
        for (final a in _attempts)
          if (a.learnerId == learnerId &&
              (skillId == null || a.skillId == skillId) &&
              (since == null || !a.at.isBefore(since)))
            a,
      ];

  @override
  Future<LessonProgress?> lessonProgress(
          String learnerId, String lessonId, LearningMode mode) async =>
      _lessons[_key(learnerId, lessonId, mode)];

  @override
  Future<List<LessonProgress>> allLessonProgress(String learnerId) async =>
      _lessons.values.where((p) => p.learnerId == learnerId).toList();

  @override
  Future<void> saveLessonProgress(LessonProgress p) async =>
      _lessons[_key(p.learnerId, p.lessonId, p.mode)] = p;

  @override
  Future<void> deleteLearnerData(String learnerId) async {
    _attempts.removeWhere((a) => a.learnerId == learnerId);
    _lessons.removeWhere((_, p) => p.learnerId == learnerId);
  }
}

class InMemorySettingsRepository implements SettingsRepository {
  final Map<String, String> _data = {};

  @override
  Future<String?> get(String key) async => _data[key];

  @override
  Future<void> remove(String key) async => _data.remove(key);

  @override
  Future<void> set(String key, String value) async => _data[key] = value;
}

class InMemoryRecordingRepository implements RecordingRepository {
  final List<RecordingMeta> _data = [];

  @override
  Future<void> add(RecordingMeta meta) async => _data.add(meta);

  @override
  Future<List<RecordingMeta>> forLearner(String learnerId,
          {String? readingId}) async =>
      [
        for (final r in _data)
          if (r.learnerId == learnerId &&
              (readingId == null || r.readingId == readingId))
            r,
      ];

  @override
  Future<void> remove(String id) async => _data.removeWhere((r) => r.id == id);
}
