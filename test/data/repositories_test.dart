import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_core/learning_core.dart';
import 'package:vietnamese_learning/data/app_database.dart';
import 'package:vietnamese_learning/data/drift_repositories.dart';

Attempt attempt(
  String id, {
  String learner = 'kid',
  String skill = 'word.con-ca',
  bool correct = true,
  DateTime? at,
}) => Attempt(
  id: id,
  learnerId: learner,
  skillId: skill,
  activity: ActivityKind.exercise,
  activityId: 'ex.l1.type',
  lessonId: 'lesson.01',
  exerciseType: 'typing',
  mode: LearningMode.grade1,
  correct: correct,
  hintsUsed: 1,
  difficulty: 3,
  durationMs: 1500,
  method: 'automatic',
  at: at ?? DateTime(2026, 1, 1, 10),
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('learners round trip and update in place', () async {
    final repo = DriftLearnerRepository(db);
    final created = DateTime(2026, 1, 1);
    await repo.save(
      Learner(
        id: 'a',
        nickname: 'Bi',
        mode: LearningMode.preschool,
        createdAt: created,
      ),
    );
    await repo.save(
      Learner(
        id: 'b',
        nickname: 'Su',
        mode: LearningMode.grade1,
        createdAt: created.add(const Duration(days: 1)),
      ),
    );
    final all = await repo.all();
    expect(all.map((l) => l.id), ['a', 'b']);
    await repo.save(all.first.copyWith(mode: LearningMode.grade1));
    expect((await repo.byId('a'))!.mode, LearningMode.grade1);
    expect((await repo.byId('a'))!.createdAt, created);
    await repo.delete('a');
    expect(await repo.byId('a'), isNull);
  });

  test('attempts keep every field and sub-second ordering', () async {
    final repo = DriftProgressRepository(db);
    final t = DateTime(2026, 3, 4, 5, 6, 7, 123);
    await repo.addAttempt(
      attempt('2', at: t.add(const Duration(milliseconds: 5))),
    );
    await repo.addAttempt(attempt('1', at: t));
    final list = await repo.attempts('kid');
    expect(list.map((a) => a.id), ['1', '2']);
    final a = list.first;
    expect(a.at, t);
    expect(
      (a.skillId, a.activity, a.lessonId, a.exerciseType, a.mode),
      (
        'word.con-ca',
        ActivityKind.exercise,
        'lesson.01',
        'typing',
        LearningMode.grade1,
      ),
    );
    expect(
      (a.correct, a.hintsUsed, a.difficulty, a.durationMs, a.method),
      (true, 1, 3, 1500, 'automatic'),
    );
  });

  test('attempt queries filter by skill, learner and date', () async {
    final repo = DriftProgressRepository(db);
    await repo.addAttempt(attempt('1', skill: 'a'));
    await repo.addAttempt(attempt('2', skill: 'b', at: DateTime(2026, 2, 1)));
    await repo.addAttempt(attempt('3', learner: 'other'));
    expect((await repo.attempts('kid', skillId: 'b')).map((a) => a.id), ['2']);
    expect(
      (await repo.attempts(
        'kid',
        since: DateTime(2026, 1, 15),
      )).map((a) => a.id),
      ['2'],
    );
    expect(await repo.attempts('other'), hasLength(1));
  });

  test('duplicate attempt ids are rejected rather than overwritten', () async {
    final repo = DriftProgressRepository(db);
    await repo.addAttempt(attempt('1'));
    expect(
      () => repo.addAttempt(attempt('1', correct: false)),
      throwsA(anything),
    );
    expect((await repo.attempts('kid')).single.correct, isTrue);
  });

  test('lesson progress upserts per learner, lesson and mode', () async {
    final repo = DriftProgressRepository(db);
    final p = LessonProgress(
      learnerId: 'kid',
      lessonId: 'lesson.01',
      mode: LearningMode.grade1,
      status: LessonStatus.inProgress,
      viewedItems: {'b', 'a'},
      completedExercises: {'ex.1'},
      completions: 2,
      startedAt: DateTime(2026, 1, 1),
    );
    await repo.saveLessonProgress(p);
    await repo.saveLessonProgress(
      p.copyWith(
        status: LessonStatus.completed,
        completedReadings: {'read.1'},
        lastCompletedAt: DateTime(2026, 1, 2),
      ),
    );
    await repo.saveLessonProgress(
      LessonProgress(
        learnerId: 'kid',
        lessonId: 'lesson.01',
        mode: LearningMode.preschool,
      ),
    );
    final g1 = (await repo.lessonProgress(
      'kid',
      'lesson.01',
      LearningMode.grade1,
    ))!;
    expect(g1.status, LessonStatus.completed);
    expect(g1.viewedItems, {'a', 'b'});
    expect(g1.completedReadings, {'read.1'});
    expect(g1.completions, 2);
    expect(g1.lastCompletedAt, DateTime(2026, 1, 2));
    expect(await repo.allLessonProgress('kid'), hasLength(2));
    expect(
      await repo.lessonProgress('kid', 'lesson.02', LearningMode.grade1),
      isNull,
    );
  });

  test('deleteLearnerData removes only that learner', () async {
    final repo = DriftProgressRepository(db);
    await repo.addAttempt(attempt('1'));
    await repo.addAttempt(attempt('2', learner: 'other'));
    await repo.saveLessonProgress(
      LessonProgress(
        learnerId: 'kid',
        lessonId: 'l',
        mode: LearningMode.grade1,
      ),
    );
    await repo.deleteLearnerData('kid');
    expect(await repo.attempts('kid'), isEmpty);
    expect(await repo.allLessonProgress('kid'), isEmpty);
    expect(await repo.attempts('other'), hasLength(1));
  });

  test('settings and recordings', () async {
    final s = DriftSettingsRepository(db);
    expect(await s.get('k'), isNull);
    await s.set('k', 'v1');
    await s.set('k', 'v2');
    expect(await s.get('k'), 'v2');
    await s.remove('k');
    expect(await s.get('k'), isNull);

    final r = DriftRecordingRepository(db);
    await r.add(
      RecordingMeta(
        id: '1',
        learnerId: 'kid',
        readingId: 'read.1',
        path: 'a.wav',
        createdAt: DateTime(2026, 1, 1),
        durationMs: 900,
      ),
    );
    await r.add(
      RecordingMeta(
        id: '2',
        learnerId: 'kid',
        readingId: 'read.2',
        path: 'b.wav',
        createdAt: DateTime(2026, 1, 2),
      ),
    );
    expect((await r.forLearner('kid')).map((e) => e.id), [
      '2',
      '1',
    ], reason: 'newest first');
    expect(
      (await r.forLearner('kid', readingId: 'read.1')).single.durationMs,
      900,
    );
    await r.remove('1');
    expect(await r.forLearner('kid'), hasLength(1));
  });

  test(
    'data survives closing and reopening the database file (app restart)',
    () async {
      final dir = Directory.systemTemp.createTempSync('vl_db_test');
      final file = File('${dir.path}/app.sqlite');
      try {
        var d = AppDatabase(NativeDatabase(file));
        await DriftLearnerRepository(d).save(
          Learner(
            id: 'a',
            nickname: 'Bi',
            mode: LearningMode.grade1,
            createdAt: DateTime(2026, 1, 1),
          ),
        );
        await DriftProgressRepository(d).addAttempt(attempt('1'));
        await d.close();

        d = AppDatabase(NativeDatabase(file));
        expect((await DriftLearnerRepository(d).byId('a'))!.nickname, 'Bi');
        expect(await DriftProgressRepository(d).attempts('kid'), hasLength(1));
        expect(
          await d
              .customSelect('PRAGMA user_version')
              .getSingle()
              .then((r) => r.read<int>('user_version')),
          1,
        );
        await d.close();
      } finally {
        // Temp directory is left for the OS to clean; test data holds no personal information.
      }
    },
  );

  test('works as the store behind ProgressService end to end', () async {
    final progress = DriftProgressRepository(db);
    final service = ProgressService(
      progress: progress,
      clock: () => DateTime(2026, 1, 1, 10),
    );
    await service.startLesson('kid', 'lesson.01', LearningMode.grade1);
    await service.markItemViewed(
      'kid',
      'lesson.01',
      LearningMode.grade1,
      'word.con-ca',
    );
    await service.completeLesson('kid', 'lesson.01', LearningMode.grade1);
    final list = await service.lessonProgressList('kid');
    expect(list.single.status, LessonStatus.completed);
    expect(list.single.completions, 1);
    expect(list.single.viewedItems, {'word.con-ca'});
  });
}
