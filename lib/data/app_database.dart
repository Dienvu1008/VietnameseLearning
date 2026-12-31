import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// Timestamps are stored as UTC epoch milliseconds so sub-second ordering of
/// attempts is preserved.
@DataClassName('LearnerRow')
class Learners extends Table {
  TextColumn get id => text()();
  TextColumn get nickname => text()();
  TextColumn get mode => text()();
  IntColumn get createdAtMs => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Append-only history. Rows are only removed by an explicit "delete learner data".
@DataClassName('AttemptRow')
class Attempts extends Table {
  TextColumn get id => text()();
  TextColumn get learnerId => text()();
  TextColumn get skillId => text()();
  TextColumn get activity => text()();
  TextColumn get activityId => text()();
  TextColumn get lessonId => text().nullable()();
  TextColumn get exerciseType => text().nullable()();
  TextColumn get mode => text()();
  BoolColumn get correct => boolean()();
  IntColumn get hintsUsed => integer().withDefault(const Constant(0))();
  IntColumn get difficulty => integer().withDefault(const Constant(1))();
  IntColumn get durationMs => integer().nullable()();
  TextColumn get method => text().withDefault(const Constant('automatic'))();
  IntColumn get atMs => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class LessonProgressRows extends Table {
  TextColumn get learnerId => text()();
  TextColumn get lessonId => text()();
  TextColumn get mode => text()();
  TextColumn get status => text()();
  TextColumn get viewedItems => text().withDefault(const Constant(''))();
  TextColumn get completedExercises => text().withDefault(const Constant(''))();
  TextColumn get completedReadings => text().withDefault(const Constant(''))();
  IntColumn get completions => integer().withDefault(const Constant(0))();
  IntColumn get startedAtMs => integer().nullable()();
  IntColumn get lastActivityAtMs => integer().nullable()();
  IntColumn get lastCompletedAtMs => integer().nullable()();

  @override
  Set<Column> get primaryKey => {learnerId, lessonId, mode};
}

@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('RecordingRow')
class Recordings extends Table {
  TextColumn get id => text()();
  TextColumn get learnerId => text()();
  TextColumn get readingId => text()();
  TextColumn get path => text()();
  IntColumn get createdAtMs => integer()();
  IntColumn get durationMs => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [Learners, Attempts, LessonProgressRows, Settings, Recordings],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Version 1. Each future change adds a step in [onUpgrade] and a test that
  /// opens a database created by the previous version.
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE INDEX idx_attempts_learner_skill ON attempts (learner_id, skill_id)',
      );
      await customStatement(
        'CREATE INDEX idx_recordings_learner ON recordings (learner_id)',
      );
    },
    onUpgrade: (m, from, to) async {
      // No upgrades yet. Never drop tables here: user data must survive.
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
