// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LearnersTable extends Learners
    with TableInfo<$LearnersTable, LearnerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LearnersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nicknameMeta = const VerificationMeta(
    'nickname',
  );
  @override
  late final GeneratedColumn<String> nickname = GeneratedColumn<String>(
    'nickname',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nickname, mode, createdAtMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'learners';
  @override
  VerificationContext validateIntegrity(
    Insertable<LearnerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nickname')) {
      context.handle(
        _nicknameMeta,
        nickname.isAcceptableOrUnknown(data['nickname']!, _nicknameMeta),
      );
    } else if (isInserting) {
      context.missing(_nicknameMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LearnerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LearnerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nickname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nickname'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
    );
  }

  @override
  $LearnersTable createAlias(String alias) {
    return $LearnersTable(attachedDatabase, alias);
  }
}

class LearnerRow extends DataClass implements Insertable<LearnerRow> {
  final String id;
  final String nickname;
  final String mode;
  final int createdAtMs;
  const LearnerRow({
    required this.id,
    required this.nickname,
    required this.mode,
    required this.createdAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nickname'] = Variable<String>(nickname);
    map['mode'] = Variable<String>(mode);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    return map;
  }

  LearnersCompanion toCompanion(bool nullToAbsent) {
    return LearnersCompanion(
      id: Value(id),
      nickname: Value(nickname),
      mode: Value(mode),
      createdAtMs: Value(createdAtMs),
    );
  }

  factory LearnerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LearnerRow(
      id: serializer.fromJson<String>(json['id']),
      nickname: serializer.fromJson<String>(json['nickname']),
      mode: serializer.fromJson<String>(json['mode']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nickname': serializer.toJson<String>(nickname),
      'mode': serializer.toJson<String>(mode),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
    };
  }

  LearnerRow copyWith({
    String? id,
    String? nickname,
    String? mode,
    int? createdAtMs,
  }) => LearnerRow(
    id: id ?? this.id,
    nickname: nickname ?? this.nickname,
    mode: mode ?? this.mode,
    createdAtMs: createdAtMs ?? this.createdAtMs,
  );
  LearnerRow copyWithCompanion(LearnersCompanion data) {
    return LearnerRow(
      id: data.id.present ? data.id.value : this.id,
      nickname: data.nickname.present ? data.nickname.value : this.nickname,
      mode: data.mode.present ? data.mode.value : this.mode,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LearnerRow(')
          ..write('id: $id, ')
          ..write('nickname: $nickname, ')
          ..write('mode: $mode, ')
          ..write('createdAtMs: $createdAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nickname, mode, createdAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LearnerRow &&
          other.id == this.id &&
          other.nickname == this.nickname &&
          other.mode == this.mode &&
          other.createdAtMs == this.createdAtMs);
}

class LearnersCompanion extends UpdateCompanion<LearnerRow> {
  final Value<String> id;
  final Value<String> nickname;
  final Value<String> mode;
  final Value<int> createdAtMs;
  final Value<int> rowid;
  const LearnersCompanion({
    this.id = const Value.absent(),
    this.nickname = const Value.absent(),
    this.mode = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LearnersCompanion.insert({
    required String id,
    required String nickname,
    required String mode,
    required int createdAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nickname = Value(nickname),
       mode = Value(mode),
       createdAtMs = Value(createdAtMs);
  static Insertable<LearnerRow> custom({
    Expression<String>? id,
    Expression<String>? nickname,
    Expression<String>? mode,
    Expression<int>? createdAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nickname != null) 'nickname': nickname,
      if (mode != null) 'mode': mode,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LearnersCompanion copyWith({
    Value<String>? id,
    Value<String>? nickname,
    Value<String>? mode,
    Value<int>? createdAtMs,
    Value<int>? rowid,
  }) {
    return LearnersCompanion(
      id: id ?? this.id,
      nickname: nickname ?? this.nickname,
      mode: mode ?? this.mode,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nickname.present) {
      map['nickname'] = Variable<String>(nickname.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LearnersCompanion(')
          ..write('id: $id, ')
          ..write('nickname: $nickname, ')
          ..write('mode: $mode, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttemptsTable extends Attempts
    with TableInfo<$AttemptsTable, AttemptRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttemptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _learnerIdMeta = const VerificationMeta(
    'learnerId',
  );
  @override
  late final GeneratedColumn<String> learnerId = GeneratedColumn<String>(
    'learner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _skillIdMeta = const VerificationMeta(
    'skillId',
  );
  @override
  late final GeneratedColumn<String> skillId = GeneratedColumn<String>(
    'skill_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activityMeta = const VerificationMeta(
    'activity',
  );
  @override
  late final GeneratedColumn<String> activity = GeneratedColumn<String>(
    'activity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exerciseTypeMeta = const VerificationMeta(
    'exerciseType',
  );
  @override
  late final GeneratedColumn<String> exerciseType = GeneratedColumn<String>(
    'exercise_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctMeta = const VerificationMeta(
    'correct',
  );
  @override
  late final GeneratedColumn<bool> correct = GeneratedColumn<bool>(
    'correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("correct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _hintsUsedMeta = const VerificationMeta(
    'hintsUsed',
  );
  @override
  late final GeneratedColumn<int> hintsUsed = GeneratedColumn<int>(
    'hints_used',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<int> difficulty = GeneratedColumn<int>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('automatic'),
  );
  static const VerificationMeta _atMsMeta = const VerificationMeta('atMs');
  @override
  late final GeneratedColumn<int> atMs = GeneratedColumn<int>(
    'at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    learnerId,
    skillId,
    activity,
    activityId,
    lessonId,
    exerciseType,
    mode,
    correct,
    hintsUsed,
    difficulty,
    durationMs,
    method,
    atMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttemptRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('learner_id')) {
      context.handle(
        _learnerIdMeta,
        learnerId.isAcceptableOrUnknown(data['learner_id']!, _learnerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_learnerIdMeta);
    }
    if (data.containsKey('skill_id')) {
      context.handle(
        _skillIdMeta,
        skillId.isAcceptableOrUnknown(data['skill_id']!, _skillIdMeta),
      );
    } else if (isInserting) {
      context.missing(_skillIdMeta);
    }
    if (data.containsKey('activity')) {
      context.handle(
        _activityMeta,
        activity.isAcceptableOrUnknown(data['activity']!, _activityMeta),
      );
    } else if (isInserting) {
      context.missing(_activityMeta);
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_activityIdMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    }
    if (data.containsKey('exercise_type')) {
      context.handle(
        _exerciseTypeMeta,
        exerciseType.isAcceptableOrUnknown(
          data['exercise_type']!,
          _exerciseTypeMeta,
        ),
      );
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('correct')) {
      context.handle(
        _correctMeta,
        correct.isAcceptableOrUnknown(data['correct']!, _correctMeta),
      );
    } else if (isInserting) {
      context.missing(_correctMeta);
    }
    if (data.containsKey('hints_used')) {
      context.handle(
        _hintsUsedMeta,
        hintsUsed.isAcceptableOrUnknown(data['hints_used']!, _hintsUsedMeta),
      );
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    }
    if (data.containsKey('at_ms')) {
      context.handle(
        _atMsMeta,
        atMs.isAcceptableOrUnknown(data['at_ms']!, _atMsMeta),
      );
    } else if (isInserting) {
      context.missing(_atMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AttemptRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttemptRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      learnerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}learner_id'],
      )!,
      skillId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skill_id'],
      )!,
      activity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      ),
      exerciseType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_type'],
      ),
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      correct: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}correct'],
      )!,
      hintsUsed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hints_used'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}difficulty'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      atMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at_ms'],
      )!,
    );
  }

  @override
  $AttemptsTable createAlias(String alias) {
    return $AttemptsTable(attachedDatabase, alias);
  }
}

class AttemptRow extends DataClass implements Insertable<AttemptRow> {
  final String id;
  final String learnerId;
  final String skillId;
  final String activity;
  final String activityId;
  final String? lessonId;
  final String? exerciseType;
  final String mode;
  final bool correct;
  final int hintsUsed;
  final int difficulty;
  final int? durationMs;
  final String method;
  final int atMs;
  const AttemptRow({
    required this.id,
    required this.learnerId,
    required this.skillId,
    required this.activity,
    required this.activityId,
    this.lessonId,
    this.exerciseType,
    required this.mode,
    required this.correct,
    required this.hintsUsed,
    required this.difficulty,
    this.durationMs,
    required this.method,
    required this.atMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['learner_id'] = Variable<String>(learnerId);
    map['skill_id'] = Variable<String>(skillId);
    map['activity'] = Variable<String>(activity);
    map['activity_id'] = Variable<String>(activityId);
    if (!nullToAbsent || lessonId != null) {
      map['lesson_id'] = Variable<String>(lessonId);
    }
    if (!nullToAbsent || exerciseType != null) {
      map['exercise_type'] = Variable<String>(exerciseType);
    }
    map['mode'] = Variable<String>(mode);
    map['correct'] = Variable<bool>(correct);
    map['hints_used'] = Variable<int>(hintsUsed);
    map['difficulty'] = Variable<int>(difficulty);
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    map['method'] = Variable<String>(method);
    map['at_ms'] = Variable<int>(atMs);
    return map;
  }

  AttemptsCompanion toCompanion(bool nullToAbsent) {
    return AttemptsCompanion(
      id: Value(id),
      learnerId: Value(learnerId),
      skillId: Value(skillId),
      activity: Value(activity),
      activityId: Value(activityId),
      lessonId: lessonId == null && nullToAbsent
          ? const Value.absent()
          : Value(lessonId),
      exerciseType: exerciseType == null && nullToAbsent
          ? const Value.absent()
          : Value(exerciseType),
      mode: Value(mode),
      correct: Value(correct),
      hintsUsed: Value(hintsUsed),
      difficulty: Value(difficulty),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      method: Value(method),
      atMs: Value(atMs),
    );
  }

  factory AttemptRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttemptRow(
      id: serializer.fromJson<String>(json['id']),
      learnerId: serializer.fromJson<String>(json['learnerId']),
      skillId: serializer.fromJson<String>(json['skillId']),
      activity: serializer.fromJson<String>(json['activity']),
      activityId: serializer.fromJson<String>(json['activityId']),
      lessonId: serializer.fromJson<String?>(json['lessonId']),
      exerciseType: serializer.fromJson<String?>(json['exerciseType']),
      mode: serializer.fromJson<String>(json['mode']),
      correct: serializer.fromJson<bool>(json['correct']),
      hintsUsed: serializer.fromJson<int>(json['hintsUsed']),
      difficulty: serializer.fromJson<int>(json['difficulty']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      method: serializer.fromJson<String>(json['method']),
      atMs: serializer.fromJson<int>(json['atMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'learnerId': serializer.toJson<String>(learnerId),
      'skillId': serializer.toJson<String>(skillId),
      'activity': serializer.toJson<String>(activity),
      'activityId': serializer.toJson<String>(activityId),
      'lessonId': serializer.toJson<String?>(lessonId),
      'exerciseType': serializer.toJson<String?>(exerciseType),
      'mode': serializer.toJson<String>(mode),
      'correct': serializer.toJson<bool>(correct),
      'hintsUsed': serializer.toJson<int>(hintsUsed),
      'difficulty': serializer.toJson<int>(difficulty),
      'durationMs': serializer.toJson<int?>(durationMs),
      'method': serializer.toJson<String>(method),
      'atMs': serializer.toJson<int>(atMs),
    };
  }

  AttemptRow copyWith({
    String? id,
    String? learnerId,
    String? skillId,
    String? activity,
    String? activityId,
    Value<String?> lessonId = const Value.absent(),
    Value<String?> exerciseType = const Value.absent(),
    String? mode,
    bool? correct,
    int? hintsUsed,
    int? difficulty,
    Value<int?> durationMs = const Value.absent(),
    String? method,
    int? atMs,
  }) => AttemptRow(
    id: id ?? this.id,
    learnerId: learnerId ?? this.learnerId,
    skillId: skillId ?? this.skillId,
    activity: activity ?? this.activity,
    activityId: activityId ?? this.activityId,
    lessonId: lessonId.present ? lessonId.value : this.lessonId,
    exerciseType: exerciseType.present ? exerciseType.value : this.exerciseType,
    mode: mode ?? this.mode,
    correct: correct ?? this.correct,
    hintsUsed: hintsUsed ?? this.hintsUsed,
    difficulty: difficulty ?? this.difficulty,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    method: method ?? this.method,
    atMs: atMs ?? this.atMs,
  );
  AttemptRow copyWithCompanion(AttemptsCompanion data) {
    return AttemptRow(
      id: data.id.present ? data.id.value : this.id,
      learnerId: data.learnerId.present ? data.learnerId.value : this.learnerId,
      skillId: data.skillId.present ? data.skillId.value : this.skillId,
      activity: data.activity.present ? data.activity.value : this.activity,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      exerciseType: data.exerciseType.present
          ? data.exerciseType.value
          : this.exerciseType,
      mode: data.mode.present ? data.mode.value : this.mode,
      correct: data.correct.present ? data.correct.value : this.correct,
      hintsUsed: data.hintsUsed.present ? data.hintsUsed.value : this.hintsUsed,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      method: data.method.present ? data.method.value : this.method,
      atMs: data.atMs.present ? data.atMs.value : this.atMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttemptRow(')
          ..write('id: $id, ')
          ..write('learnerId: $learnerId, ')
          ..write('skillId: $skillId, ')
          ..write('activity: $activity, ')
          ..write('activityId: $activityId, ')
          ..write('lessonId: $lessonId, ')
          ..write('exerciseType: $exerciseType, ')
          ..write('mode: $mode, ')
          ..write('correct: $correct, ')
          ..write('hintsUsed: $hintsUsed, ')
          ..write('difficulty: $difficulty, ')
          ..write('durationMs: $durationMs, ')
          ..write('method: $method, ')
          ..write('atMs: $atMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    learnerId,
    skillId,
    activity,
    activityId,
    lessonId,
    exerciseType,
    mode,
    correct,
    hintsUsed,
    difficulty,
    durationMs,
    method,
    atMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttemptRow &&
          other.id == this.id &&
          other.learnerId == this.learnerId &&
          other.skillId == this.skillId &&
          other.activity == this.activity &&
          other.activityId == this.activityId &&
          other.lessonId == this.lessonId &&
          other.exerciseType == this.exerciseType &&
          other.mode == this.mode &&
          other.correct == this.correct &&
          other.hintsUsed == this.hintsUsed &&
          other.difficulty == this.difficulty &&
          other.durationMs == this.durationMs &&
          other.method == this.method &&
          other.atMs == this.atMs);
}

class AttemptsCompanion extends UpdateCompanion<AttemptRow> {
  final Value<String> id;
  final Value<String> learnerId;
  final Value<String> skillId;
  final Value<String> activity;
  final Value<String> activityId;
  final Value<String?> lessonId;
  final Value<String?> exerciseType;
  final Value<String> mode;
  final Value<bool> correct;
  final Value<int> hintsUsed;
  final Value<int> difficulty;
  final Value<int?> durationMs;
  final Value<String> method;
  final Value<int> atMs;
  final Value<int> rowid;
  const AttemptsCompanion({
    this.id = const Value.absent(),
    this.learnerId = const Value.absent(),
    this.skillId = const Value.absent(),
    this.activity = const Value.absent(),
    this.activityId = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.exerciseType = const Value.absent(),
    this.mode = const Value.absent(),
    this.correct = const Value.absent(),
    this.hintsUsed = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.method = const Value.absent(),
    this.atMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttemptsCompanion.insert({
    required String id,
    required String learnerId,
    required String skillId,
    required String activity,
    required String activityId,
    this.lessonId = const Value.absent(),
    this.exerciseType = const Value.absent(),
    required String mode,
    required bool correct,
    this.hintsUsed = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.method = const Value.absent(),
    required int atMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       learnerId = Value(learnerId),
       skillId = Value(skillId),
       activity = Value(activity),
       activityId = Value(activityId),
       mode = Value(mode),
       correct = Value(correct),
       atMs = Value(atMs);
  static Insertable<AttemptRow> custom({
    Expression<String>? id,
    Expression<String>? learnerId,
    Expression<String>? skillId,
    Expression<String>? activity,
    Expression<String>? activityId,
    Expression<String>? lessonId,
    Expression<String>? exerciseType,
    Expression<String>? mode,
    Expression<bool>? correct,
    Expression<int>? hintsUsed,
    Expression<int>? difficulty,
    Expression<int>? durationMs,
    Expression<String>? method,
    Expression<int>? atMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (learnerId != null) 'learner_id': learnerId,
      if (skillId != null) 'skill_id': skillId,
      if (activity != null) 'activity': activity,
      if (activityId != null) 'activity_id': activityId,
      if (lessonId != null) 'lesson_id': lessonId,
      if (exerciseType != null) 'exercise_type': exerciseType,
      if (mode != null) 'mode': mode,
      if (correct != null) 'correct': correct,
      if (hintsUsed != null) 'hints_used': hintsUsed,
      if (difficulty != null) 'difficulty': difficulty,
      if (durationMs != null) 'duration_ms': durationMs,
      if (method != null) 'method': method,
      if (atMs != null) 'at_ms': atMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttemptsCompanion copyWith({
    Value<String>? id,
    Value<String>? learnerId,
    Value<String>? skillId,
    Value<String>? activity,
    Value<String>? activityId,
    Value<String?>? lessonId,
    Value<String?>? exerciseType,
    Value<String>? mode,
    Value<bool>? correct,
    Value<int>? hintsUsed,
    Value<int>? difficulty,
    Value<int?>? durationMs,
    Value<String>? method,
    Value<int>? atMs,
    Value<int>? rowid,
  }) {
    return AttemptsCompanion(
      id: id ?? this.id,
      learnerId: learnerId ?? this.learnerId,
      skillId: skillId ?? this.skillId,
      activity: activity ?? this.activity,
      activityId: activityId ?? this.activityId,
      lessonId: lessonId ?? this.lessonId,
      exerciseType: exerciseType ?? this.exerciseType,
      mode: mode ?? this.mode,
      correct: correct ?? this.correct,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      difficulty: difficulty ?? this.difficulty,
      durationMs: durationMs ?? this.durationMs,
      method: method ?? this.method,
      atMs: atMs ?? this.atMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (learnerId.present) {
      map['learner_id'] = Variable<String>(learnerId.value);
    }
    if (skillId.present) {
      map['skill_id'] = Variable<String>(skillId.value);
    }
    if (activity.present) {
      map['activity'] = Variable<String>(activity.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (exerciseType.present) {
      map['exercise_type'] = Variable<String>(exerciseType.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (correct.present) {
      map['correct'] = Variable<bool>(correct.value);
    }
    if (hintsUsed.present) {
      map['hints_used'] = Variable<int>(hintsUsed.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<int>(difficulty.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (atMs.present) {
      map['at_ms'] = Variable<int>(atMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttemptsCompanion(')
          ..write('id: $id, ')
          ..write('learnerId: $learnerId, ')
          ..write('skillId: $skillId, ')
          ..write('activity: $activity, ')
          ..write('activityId: $activityId, ')
          ..write('lessonId: $lessonId, ')
          ..write('exerciseType: $exerciseType, ')
          ..write('mode: $mode, ')
          ..write('correct: $correct, ')
          ..write('hintsUsed: $hintsUsed, ')
          ..write('difficulty: $difficulty, ')
          ..write('durationMs: $durationMs, ')
          ..write('method: $method, ')
          ..write('atMs: $atMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LessonProgressRowsTable extends LessonProgressRows
    with TableInfo<$LessonProgressRowsTable, LessonProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LessonProgressRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _learnerIdMeta = const VerificationMeta(
    'learnerId',
  );
  @override
  late final GeneratedColumn<String> learnerId = GeneratedColumn<String>(
    'learner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _viewedItemsMeta = const VerificationMeta(
    'viewedItems',
  );
  @override
  late final GeneratedColumn<String> viewedItems = GeneratedColumn<String>(
    'viewed_items',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _completedExercisesMeta =
      const VerificationMeta('completedExercises');
  @override
  late final GeneratedColumn<String> completedExercises =
      GeneratedColumn<String>(
        'completed_exercises',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _completedReadingsMeta = const VerificationMeta(
    'completedReadings',
  );
  @override
  late final GeneratedColumn<String> completedReadings =
      GeneratedColumn<String>(
        'completed_readings',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _completionsMeta = const VerificationMeta(
    'completions',
  );
  @override
  late final GeneratedColumn<int> completions = GeneratedColumn<int>(
    'completions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _startedAtMsMeta = const VerificationMeta(
    'startedAtMs',
  );
  @override
  late final GeneratedColumn<int> startedAtMs = GeneratedColumn<int>(
    'started_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastActivityAtMsMeta = const VerificationMeta(
    'lastActivityAtMs',
  );
  @override
  late final GeneratedColumn<int> lastActivityAtMs = GeneratedColumn<int>(
    'last_activity_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastCompletedAtMsMeta = const VerificationMeta(
    'lastCompletedAtMs',
  );
  @override
  late final GeneratedColumn<int> lastCompletedAtMs = GeneratedColumn<int>(
    'last_completed_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    learnerId,
    lessonId,
    mode,
    status,
    viewedItems,
    completedExercises,
    completedReadings,
    completions,
    startedAtMs,
    lastActivityAtMs,
    lastCompletedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lesson_progress_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<LessonProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('learner_id')) {
      context.handle(
        _learnerIdMeta,
        learnerId.isAcceptableOrUnknown(data['learner_id']!, _learnerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_learnerIdMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('viewed_items')) {
      context.handle(
        _viewedItemsMeta,
        viewedItems.isAcceptableOrUnknown(
          data['viewed_items']!,
          _viewedItemsMeta,
        ),
      );
    }
    if (data.containsKey('completed_exercises')) {
      context.handle(
        _completedExercisesMeta,
        completedExercises.isAcceptableOrUnknown(
          data['completed_exercises']!,
          _completedExercisesMeta,
        ),
      );
    }
    if (data.containsKey('completed_readings')) {
      context.handle(
        _completedReadingsMeta,
        completedReadings.isAcceptableOrUnknown(
          data['completed_readings']!,
          _completedReadingsMeta,
        ),
      );
    }
    if (data.containsKey('completions')) {
      context.handle(
        _completionsMeta,
        completions.isAcceptableOrUnknown(
          data['completions']!,
          _completionsMeta,
        ),
      );
    }
    if (data.containsKey('started_at_ms')) {
      context.handle(
        _startedAtMsMeta,
        startedAtMs.isAcceptableOrUnknown(
          data['started_at_ms']!,
          _startedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('last_activity_at_ms')) {
      context.handle(
        _lastActivityAtMsMeta,
        lastActivityAtMs.isAcceptableOrUnknown(
          data['last_activity_at_ms']!,
          _lastActivityAtMsMeta,
        ),
      );
    }
    if (data.containsKey('last_completed_at_ms')) {
      context.handle(
        _lastCompletedAtMsMeta,
        lastCompletedAtMs.isAcceptableOrUnknown(
          data['last_completed_at_ms']!,
          _lastCompletedAtMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {learnerId, lessonId, mode};
  @override
  LessonProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LessonProgressRow(
      learnerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}learner_id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      viewedItems: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}viewed_items'],
      )!,
      completedExercises: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completed_exercises'],
      )!,
      completedReadings: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completed_readings'],
      )!,
      completions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completions'],
      )!,
      startedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at_ms'],
      ),
      lastActivityAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_activity_at_ms'],
      ),
      lastCompletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_completed_at_ms'],
      ),
    );
  }

  @override
  $LessonProgressRowsTable createAlias(String alias) {
    return $LessonProgressRowsTable(attachedDatabase, alias);
  }
}

class LessonProgressRow extends DataClass
    implements Insertable<LessonProgressRow> {
  final String learnerId;
  final String lessonId;
  final String mode;
  final String status;
  final String viewedItems;
  final String completedExercises;
  final String completedReadings;
  final int completions;
  final int? startedAtMs;
  final int? lastActivityAtMs;
  final int? lastCompletedAtMs;
  const LessonProgressRow({
    required this.learnerId,
    required this.lessonId,
    required this.mode,
    required this.status,
    required this.viewedItems,
    required this.completedExercises,
    required this.completedReadings,
    required this.completions,
    this.startedAtMs,
    this.lastActivityAtMs,
    this.lastCompletedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['learner_id'] = Variable<String>(learnerId);
    map['lesson_id'] = Variable<String>(lessonId);
    map['mode'] = Variable<String>(mode);
    map['status'] = Variable<String>(status);
    map['viewed_items'] = Variable<String>(viewedItems);
    map['completed_exercises'] = Variable<String>(completedExercises);
    map['completed_readings'] = Variable<String>(completedReadings);
    map['completions'] = Variable<int>(completions);
    if (!nullToAbsent || startedAtMs != null) {
      map['started_at_ms'] = Variable<int>(startedAtMs);
    }
    if (!nullToAbsent || lastActivityAtMs != null) {
      map['last_activity_at_ms'] = Variable<int>(lastActivityAtMs);
    }
    if (!nullToAbsent || lastCompletedAtMs != null) {
      map['last_completed_at_ms'] = Variable<int>(lastCompletedAtMs);
    }
    return map;
  }

  LessonProgressRowsCompanion toCompanion(bool nullToAbsent) {
    return LessonProgressRowsCompanion(
      learnerId: Value(learnerId),
      lessonId: Value(lessonId),
      mode: Value(mode),
      status: Value(status),
      viewedItems: Value(viewedItems),
      completedExercises: Value(completedExercises),
      completedReadings: Value(completedReadings),
      completions: Value(completions),
      startedAtMs: startedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAtMs),
      lastActivityAtMs: lastActivityAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(lastActivityAtMs),
      lastCompletedAtMs: lastCompletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCompletedAtMs),
    );
  }

  factory LessonProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LessonProgressRow(
      learnerId: serializer.fromJson<String>(json['learnerId']),
      lessonId: serializer.fromJson<String>(json['lessonId']),
      mode: serializer.fromJson<String>(json['mode']),
      status: serializer.fromJson<String>(json['status']),
      viewedItems: serializer.fromJson<String>(json['viewedItems']),
      completedExercises: serializer.fromJson<String>(
        json['completedExercises'],
      ),
      completedReadings: serializer.fromJson<String>(json['completedReadings']),
      completions: serializer.fromJson<int>(json['completions']),
      startedAtMs: serializer.fromJson<int?>(json['startedAtMs']),
      lastActivityAtMs: serializer.fromJson<int?>(json['lastActivityAtMs']),
      lastCompletedAtMs: serializer.fromJson<int?>(json['lastCompletedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'learnerId': serializer.toJson<String>(learnerId),
      'lessonId': serializer.toJson<String>(lessonId),
      'mode': serializer.toJson<String>(mode),
      'status': serializer.toJson<String>(status),
      'viewedItems': serializer.toJson<String>(viewedItems),
      'completedExercises': serializer.toJson<String>(completedExercises),
      'completedReadings': serializer.toJson<String>(completedReadings),
      'completions': serializer.toJson<int>(completions),
      'startedAtMs': serializer.toJson<int?>(startedAtMs),
      'lastActivityAtMs': serializer.toJson<int?>(lastActivityAtMs),
      'lastCompletedAtMs': serializer.toJson<int?>(lastCompletedAtMs),
    };
  }

  LessonProgressRow copyWith({
    String? learnerId,
    String? lessonId,
    String? mode,
    String? status,
    String? viewedItems,
    String? completedExercises,
    String? completedReadings,
    int? completions,
    Value<int?> startedAtMs = const Value.absent(),
    Value<int?> lastActivityAtMs = const Value.absent(),
    Value<int?> lastCompletedAtMs = const Value.absent(),
  }) => LessonProgressRow(
    learnerId: learnerId ?? this.learnerId,
    lessonId: lessonId ?? this.lessonId,
    mode: mode ?? this.mode,
    status: status ?? this.status,
    viewedItems: viewedItems ?? this.viewedItems,
    completedExercises: completedExercises ?? this.completedExercises,
    completedReadings: completedReadings ?? this.completedReadings,
    completions: completions ?? this.completions,
    startedAtMs: startedAtMs.present ? startedAtMs.value : this.startedAtMs,
    lastActivityAtMs: lastActivityAtMs.present
        ? lastActivityAtMs.value
        : this.lastActivityAtMs,
    lastCompletedAtMs: lastCompletedAtMs.present
        ? lastCompletedAtMs.value
        : this.lastCompletedAtMs,
  );
  LessonProgressRow copyWithCompanion(LessonProgressRowsCompanion data) {
    return LessonProgressRow(
      learnerId: data.learnerId.present ? data.learnerId.value : this.learnerId,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      mode: data.mode.present ? data.mode.value : this.mode,
      status: data.status.present ? data.status.value : this.status,
      viewedItems: data.viewedItems.present
          ? data.viewedItems.value
          : this.viewedItems,
      completedExercises: data.completedExercises.present
          ? data.completedExercises.value
          : this.completedExercises,
      completedReadings: data.completedReadings.present
          ? data.completedReadings.value
          : this.completedReadings,
      completions: data.completions.present
          ? data.completions.value
          : this.completions,
      startedAtMs: data.startedAtMs.present
          ? data.startedAtMs.value
          : this.startedAtMs,
      lastActivityAtMs: data.lastActivityAtMs.present
          ? data.lastActivityAtMs.value
          : this.lastActivityAtMs,
      lastCompletedAtMs: data.lastCompletedAtMs.present
          ? data.lastCompletedAtMs.value
          : this.lastCompletedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LessonProgressRow(')
          ..write('learnerId: $learnerId, ')
          ..write('lessonId: $lessonId, ')
          ..write('mode: $mode, ')
          ..write('status: $status, ')
          ..write('viewedItems: $viewedItems, ')
          ..write('completedExercises: $completedExercises, ')
          ..write('completedReadings: $completedReadings, ')
          ..write('completions: $completions, ')
          ..write('startedAtMs: $startedAtMs, ')
          ..write('lastActivityAtMs: $lastActivityAtMs, ')
          ..write('lastCompletedAtMs: $lastCompletedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    learnerId,
    lessonId,
    mode,
    status,
    viewedItems,
    completedExercises,
    completedReadings,
    completions,
    startedAtMs,
    lastActivityAtMs,
    lastCompletedAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LessonProgressRow &&
          other.learnerId == this.learnerId &&
          other.lessonId == this.lessonId &&
          other.mode == this.mode &&
          other.status == this.status &&
          other.viewedItems == this.viewedItems &&
          other.completedExercises == this.completedExercises &&
          other.completedReadings == this.completedReadings &&
          other.completions == this.completions &&
          other.startedAtMs == this.startedAtMs &&
          other.lastActivityAtMs == this.lastActivityAtMs &&
          other.lastCompletedAtMs == this.lastCompletedAtMs);
}

class LessonProgressRowsCompanion extends UpdateCompanion<LessonProgressRow> {
  final Value<String> learnerId;
  final Value<String> lessonId;
  final Value<String> mode;
  final Value<String> status;
  final Value<String> viewedItems;
  final Value<String> completedExercises;
  final Value<String> completedReadings;
  final Value<int> completions;
  final Value<int?> startedAtMs;
  final Value<int?> lastActivityAtMs;
  final Value<int?> lastCompletedAtMs;
  final Value<int> rowid;
  const LessonProgressRowsCompanion({
    this.learnerId = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.mode = const Value.absent(),
    this.status = const Value.absent(),
    this.viewedItems = const Value.absent(),
    this.completedExercises = const Value.absent(),
    this.completedReadings = const Value.absent(),
    this.completions = const Value.absent(),
    this.startedAtMs = const Value.absent(),
    this.lastActivityAtMs = const Value.absent(),
    this.lastCompletedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LessonProgressRowsCompanion.insert({
    required String learnerId,
    required String lessonId,
    required String mode,
    required String status,
    this.viewedItems = const Value.absent(),
    this.completedExercises = const Value.absent(),
    this.completedReadings = const Value.absent(),
    this.completions = const Value.absent(),
    this.startedAtMs = const Value.absent(),
    this.lastActivityAtMs = const Value.absent(),
    this.lastCompletedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : learnerId = Value(learnerId),
       lessonId = Value(lessonId),
       mode = Value(mode),
       status = Value(status);
  static Insertable<LessonProgressRow> custom({
    Expression<String>? learnerId,
    Expression<String>? lessonId,
    Expression<String>? mode,
    Expression<String>? status,
    Expression<String>? viewedItems,
    Expression<String>? completedExercises,
    Expression<String>? completedReadings,
    Expression<int>? completions,
    Expression<int>? startedAtMs,
    Expression<int>? lastActivityAtMs,
    Expression<int>? lastCompletedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (learnerId != null) 'learner_id': learnerId,
      if (lessonId != null) 'lesson_id': lessonId,
      if (mode != null) 'mode': mode,
      if (status != null) 'status': status,
      if (viewedItems != null) 'viewed_items': viewedItems,
      if (completedExercises != null) 'completed_exercises': completedExercises,
      if (completedReadings != null) 'completed_readings': completedReadings,
      if (completions != null) 'completions': completions,
      if (startedAtMs != null) 'started_at_ms': startedAtMs,
      if (lastActivityAtMs != null) 'last_activity_at_ms': lastActivityAtMs,
      if (lastCompletedAtMs != null) 'last_completed_at_ms': lastCompletedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LessonProgressRowsCompanion copyWith({
    Value<String>? learnerId,
    Value<String>? lessonId,
    Value<String>? mode,
    Value<String>? status,
    Value<String>? viewedItems,
    Value<String>? completedExercises,
    Value<String>? completedReadings,
    Value<int>? completions,
    Value<int?>? startedAtMs,
    Value<int?>? lastActivityAtMs,
    Value<int?>? lastCompletedAtMs,
    Value<int>? rowid,
  }) {
    return LessonProgressRowsCompanion(
      learnerId: learnerId ?? this.learnerId,
      lessonId: lessonId ?? this.lessonId,
      mode: mode ?? this.mode,
      status: status ?? this.status,
      viewedItems: viewedItems ?? this.viewedItems,
      completedExercises: completedExercises ?? this.completedExercises,
      completedReadings: completedReadings ?? this.completedReadings,
      completions: completions ?? this.completions,
      startedAtMs: startedAtMs ?? this.startedAtMs,
      lastActivityAtMs: lastActivityAtMs ?? this.lastActivityAtMs,
      lastCompletedAtMs: lastCompletedAtMs ?? this.lastCompletedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (learnerId.present) {
      map['learner_id'] = Variable<String>(learnerId.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (viewedItems.present) {
      map['viewed_items'] = Variable<String>(viewedItems.value);
    }
    if (completedExercises.present) {
      map['completed_exercises'] = Variable<String>(completedExercises.value);
    }
    if (completedReadings.present) {
      map['completed_readings'] = Variable<String>(completedReadings.value);
    }
    if (completions.present) {
      map['completions'] = Variable<int>(completions.value);
    }
    if (startedAtMs.present) {
      map['started_at_ms'] = Variable<int>(startedAtMs.value);
    }
    if (lastActivityAtMs.present) {
      map['last_activity_at_ms'] = Variable<int>(lastActivityAtMs.value);
    }
    if (lastCompletedAtMs.present) {
      map['last_completed_at_ms'] = Variable<int>(lastCompletedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LessonProgressRowsCompanion(')
          ..write('learnerId: $learnerId, ')
          ..write('lessonId: $lessonId, ')
          ..write('mode: $mode, ')
          ..write('status: $status, ')
          ..write('viewedItems: $viewedItems, ')
          ..write('completedExercises: $completedExercises, ')
          ..write('completedReadings: $completedReadings, ')
          ..write('completions: $completions, ')
          ..write('startedAtMs: $startedAtMs, ')
          ..write('lastActivityAtMs: $lastActivityAtMs, ')
          ..write('lastCompletedAtMs: $lastCompletedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({String? key, String? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(SettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecordingsTable extends Recordings
    with TableInfo<$RecordingsTable, RecordingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecordingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _learnerIdMeta = const VerificationMeta(
    'learnerId',
  );
  @override
  late final GeneratedColumn<String> learnerId = GeneratedColumn<String>(
    'learner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingIdMeta = const VerificationMeta(
    'readingId',
  );
  @override
  late final GeneratedColumn<String> readingId = GeneratedColumn<String>(
    'reading_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    learnerId,
    readingId,
    path,
    createdAtMs,
    durationMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recordings';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecordingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('learner_id')) {
      context.handle(
        _learnerIdMeta,
        learnerId.isAcceptableOrUnknown(data['learner_id']!, _learnerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_learnerIdMeta);
    }
    if (data.containsKey('reading_id')) {
      context.handle(
        _readingIdMeta,
        readingId.isAcceptableOrUnknown(data['reading_id']!, _readingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_readingIdMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecordingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecordingRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      learnerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}learner_id'],
      )!,
      readingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading_id'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
    );
  }

  @override
  $RecordingsTable createAlias(String alias) {
    return $RecordingsTable(attachedDatabase, alias);
  }
}

class RecordingRow extends DataClass implements Insertable<RecordingRow> {
  final String id;
  final String learnerId;
  final String readingId;
  final String path;
  final int createdAtMs;
  final int? durationMs;
  const RecordingRow({
    required this.id,
    required this.learnerId,
    required this.readingId,
    required this.path,
    required this.createdAtMs,
    this.durationMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['learner_id'] = Variable<String>(learnerId);
    map['reading_id'] = Variable<String>(readingId);
    map['path'] = Variable<String>(path);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    return map;
  }

  RecordingsCompanion toCompanion(bool nullToAbsent) {
    return RecordingsCompanion(
      id: Value(id),
      learnerId: Value(learnerId),
      readingId: Value(readingId),
      path: Value(path),
      createdAtMs: Value(createdAtMs),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
    );
  }

  factory RecordingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecordingRow(
      id: serializer.fromJson<String>(json['id']),
      learnerId: serializer.fromJson<String>(json['learnerId']),
      readingId: serializer.fromJson<String>(json['readingId']),
      path: serializer.fromJson<String>(json['path']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'learnerId': serializer.toJson<String>(learnerId),
      'readingId': serializer.toJson<String>(readingId),
      'path': serializer.toJson<String>(path),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'durationMs': serializer.toJson<int?>(durationMs),
    };
  }

  RecordingRow copyWith({
    String? id,
    String? learnerId,
    String? readingId,
    String? path,
    int? createdAtMs,
    Value<int?> durationMs = const Value.absent(),
  }) => RecordingRow(
    id: id ?? this.id,
    learnerId: learnerId ?? this.learnerId,
    readingId: readingId ?? this.readingId,
    path: path ?? this.path,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
  );
  RecordingRow copyWithCompanion(RecordingsCompanion data) {
    return RecordingRow(
      id: data.id.present ? data.id.value : this.id,
      learnerId: data.learnerId.present ? data.learnerId.value : this.learnerId,
      readingId: data.readingId.present ? data.readingId.value : this.readingId,
      path: data.path.present ? data.path.value : this.path,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecordingRow(')
          ..write('id: $id, ')
          ..write('learnerId: $learnerId, ')
          ..write('readingId: $readingId, ')
          ..write('path: $path, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('durationMs: $durationMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, learnerId, readingId, path, createdAtMs, durationMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecordingRow &&
          other.id == this.id &&
          other.learnerId == this.learnerId &&
          other.readingId == this.readingId &&
          other.path == this.path &&
          other.createdAtMs == this.createdAtMs &&
          other.durationMs == this.durationMs);
}

class RecordingsCompanion extends UpdateCompanion<RecordingRow> {
  final Value<String> id;
  final Value<String> learnerId;
  final Value<String> readingId;
  final Value<String> path;
  final Value<int> createdAtMs;
  final Value<int?> durationMs;
  final Value<int> rowid;
  const RecordingsCompanion({
    this.id = const Value.absent(),
    this.learnerId = const Value.absent(),
    this.readingId = const Value.absent(),
    this.path = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecordingsCompanion.insert({
    required String id,
    required String learnerId,
    required String readingId,
    required String path,
    required int createdAtMs,
    this.durationMs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       learnerId = Value(learnerId),
       readingId = Value(readingId),
       path = Value(path),
       createdAtMs = Value(createdAtMs);
  static Insertable<RecordingRow> custom({
    Expression<String>? id,
    Expression<String>? learnerId,
    Expression<String>? readingId,
    Expression<String>? path,
    Expression<int>? createdAtMs,
    Expression<int>? durationMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (learnerId != null) 'learner_id': learnerId,
      if (readingId != null) 'reading_id': readingId,
      if (path != null) 'path': path,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (durationMs != null) 'duration_ms': durationMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecordingsCompanion copyWith({
    Value<String>? id,
    Value<String>? learnerId,
    Value<String>? readingId,
    Value<String>? path,
    Value<int>? createdAtMs,
    Value<int?>? durationMs,
    Value<int>? rowid,
  }) {
    return RecordingsCompanion(
      id: id ?? this.id,
      learnerId: learnerId ?? this.learnerId,
      readingId: readingId ?? this.readingId,
      path: path ?? this.path,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      durationMs: durationMs ?? this.durationMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (learnerId.present) {
      map['learner_id'] = Variable<String>(learnerId.value);
    }
    if (readingId.present) {
      map['reading_id'] = Variable<String>(readingId.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecordingsCompanion(')
          ..write('id: $id, ')
          ..write('learnerId: $learnerId, ')
          ..write('readingId: $readingId, ')
          ..write('path: $path, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LearnersTable learners = $LearnersTable(this);
  late final $AttemptsTable attempts = $AttemptsTable(this);
  late final $LessonProgressRowsTable lessonProgressRows =
      $LessonProgressRowsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $RecordingsTable recordings = $RecordingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    learners,
    attempts,
    lessonProgressRows,
    settings,
    recordings,
  ];
}

typedef $$LearnersTableCreateCompanionBuilder = LearnersCompanion Function({
  required String id,
  required String nickname,
  required String mode,
  required int createdAtMs,
  Value<int> rowid,
});
typedef $$LearnersTableUpdateCompanionBuilder = LearnersCompanion Function({
  Value<String> id,
  Value<String> nickname,
  Value<String> mode,
  Value<int> createdAtMs,
  Value<int> rowid,
});

class $$LearnersTableFilterComposer
    extends Composer<_$AppDatabase, $LearnersTable> {
  $$LearnersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LearnersTableOrderingComposer
    extends Composer<_$AppDatabase, $LearnersTable> {
  $$LearnersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LearnersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LearnersTable> {
  $$LearnersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nickname =>
      $composableBuilder(column: $table.nickname, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );
}

class $$LearnersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LearnersTable,
          LearnerRow,
          $$LearnersTableFilterComposer,
          $$LearnersTableOrderingComposer,
          $$LearnersTableAnnotationComposer,
          $$LearnersTableCreateCompanionBuilder,
          $$LearnersTableUpdateCompanionBuilder,
          (
            LearnerRow,
            BaseReferences<_$AppDatabase, $LearnersTable, LearnerRow>,
          ),
          LearnerRow,
          PrefetchHooks Function()
        > {
  $$LearnersTableTableManager(_$AppDatabase db, $LearnersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LearnersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LearnersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LearnersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nickname = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LearnersCompanion(
                id: id,
                nickname: nickname,
                mode: mode,
                createdAtMs: createdAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nickname,
                required String mode,
                required int createdAtMs,
                Value<int> rowid = const Value.absent(),
              }) => LearnersCompanion.insert(
                id: id,
                nickname: nickname,
                mode: mode,
                createdAtMs: createdAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LearnersTable, LearnerRow>(table),
                  BaseReferences<_$AppDatabase, $LearnersTable, LearnerRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LearnersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LearnersTable,
      LearnerRow,
      $$LearnersTableFilterComposer,
      $$LearnersTableOrderingComposer,
      $$LearnersTableAnnotationComposer,
      $$LearnersTableCreateCompanionBuilder,
      $$LearnersTableUpdateCompanionBuilder,
      (LearnerRow, BaseReferences<_$AppDatabase, $LearnersTable, LearnerRow>),
      LearnerRow,
      PrefetchHooks Function()
    >;
typedef $$AttemptsTableCreateCompanionBuilder = AttemptsCompanion Function({
  required String id,
  required String learnerId,
  required String skillId,
  required String activity,
  required String activityId,
  Value<String?> lessonId,
  Value<String?> exerciseType,
  required String mode,
  required bool correct,
  Value<int> hintsUsed,
  Value<int> difficulty,
  Value<int?> durationMs,
  Value<String> method,
  required int atMs,
  Value<int> rowid,
});
typedef $$AttemptsTableUpdateCompanionBuilder = AttemptsCompanion Function({
  Value<String> id,
  Value<String> learnerId,
  Value<String> skillId,
  Value<String> activity,
  Value<String> activityId,
  Value<String?> lessonId,
  Value<String?> exerciseType,
  Value<String> mode,
  Value<bool> correct,
  Value<int> hintsUsed,
  Value<int> difficulty,
  Value<int?> durationMs,
  Value<String> method,
  Value<int> atMs,
  Value<int> rowid,
});

class $$AttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $AttemptsTable> {
  $$AttemptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get learnerId => $composableBuilder(
    column: $table.learnerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skillId => $composableBuilder(
    column: $table.skillId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activity => $composableBuilder(
    column: $table.activity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseType => $composableBuilder(
    column: $table.exerciseType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hintsUsed => $composableBuilder(
    column: $table.hintsUsed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get atMs => $composableBuilder(
    column: $table.atMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttemptsTable> {
  $$AttemptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get learnerId => $composableBuilder(
    column: $table.learnerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skillId => $composableBuilder(
    column: $table.skillId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activity => $composableBuilder(
    column: $table.activity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseType => $composableBuilder(
    column: $table.exerciseType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hintsUsed => $composableBuilder(
    column: $table.hintsUsed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get atMs => $composableBuilder(
    column: $table.atMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttemptsTable> {
  $$AttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get learnerId =>
      $composableBuilder(column: $table.learnerId, builder: (column) => column);

  GeneratedColumn<String> get skillId =>
      $composableBuilder(column: $table.skillId, builder: (column) => column);

  GeneratedColumn<String> get activity =>
      $composableBuilder(column: $table.activity, builder: (column) => column);

  GeneratedColumn<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<String> get exerciseType => $composableBuilder(
    column: $table.exerciseType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<bool> get correct =>
      $composableBuilder(column: $table.correct, builder: (column) => column);

  GeneratedColumn<int> get hintsUsed =>
      $composableBuilder(column: $table.hintsUsed, builder: (column) => column);

  GeneratedColumn<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<int> get atMs =>
      $composableBuilder(column: $table.atMs, builder: (column) => column);
}

class $$AttemptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttemptsTable,
          AttemptRow,
          $$AttemptsTableFilterComposer,
          $$AttemptsTableOrderingComposer,
          $$AttemptsTableAnnotationComposer,
          $$AttemptsTableCreateCompanionBuilder,
          $$AttemptsTableUpdateCompanionBuilder,
          (
            AttemptRow,
            BaseReferences<_$AppDatabase, $AttemptsTable, AttemptRow>,
          ),
          AttemptRow,
          PrefetchHooks Function()
        > {
  $$AttemptsTableTableManager(_$AppDatabase db, $AttemptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> learnerId = const Value.absent(),
                Value<String> skillId = const Value.absent(),
                Value<String> activity = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<String?> lessonId = const Value.absent(),
                Value<String?> exerciseType = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<bool> correct = const Value.absent(),
                Value<int> hintsUsed = const Value.absent(),
                Value<int> difficulty = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<int> atMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttemptsCompanion(
                id: id,
                learnerId: learnerId,
                skillId: skillId,
                activity: activity,
                activityId: activityId,
                lessonId: lessonId,
                exerciseType: exerciseType,
                mode: mode,
                correct: correct,
                hintsUsed: hintsUsed,
                difficulty: difficulty,
                durationMs: durationMs,
                method: method,
                atMs: atMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String learnerId,
                required String skillId,
                required String activity,
                required String activityId,
                Value<String?> lessonId = const Value.absent(),
                Value<String?> exerciseType = const Value.absent(),
                required String mode,
                required bool correct,
                Value<int> hintsUsed = const Value.absent(),
                Value<int> difficulty = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<String> method = const Value.absent(),
                required int atMs,
                Value<int> rowid = const Value.absent(),
              }) => AttemptsCompanion.insert(
                id: id,
                learnerId: learnerId,
                skillId: skillId,
                activity: activity,
                activityId: activityId,
                lessonId: lessonId,
                exerciseType: exerciseType,
                mode: mode,
                correct: correct,
                hintsUsed: hintsUsed,
                difficulty: difficulty,
                durationMs: durationMs,
                method: method,
                atMs: atMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttemptsTable, AttemptRow>(table),
                  BaseReferences<_$AppDatabase, $AttemptsTable, AttemptRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttemptsTable,
      AttemptRow,
      $$AttemptsTableFilterComposer,
      $$AttemptsTableOrderingComposer,
      $$AttemptsTableAnnotationComposer,
      $$AttemptsTableCreateCompanionBuilder,
      $$AttemptsTableUpdateCompanionBuilder,
      (AttemptRow, BaseReferences<_$AppDatabase, $AttemptsTable, AttemptRow>),
      AttemptRow,
      PrefetchHooks Function()
    >;
typedef $$LessonProgressRowsTableCreateCompanionBuilder =
    LessonProgressRowsCompanion Function({
      required String learnerId,
      required String lessonId,
      required String mode,
      required String status,
      Value<String> viewedItems,
      Value<String> completedExercises,
      Value<String> completedReadings,
      Value<int> completions,
      Value<int?> startedAtMs,
      Value<int?> lastActivityAtMs,
      Value<int?> lastCompletedAtMs,
      Value<int> rowid,
    });
typedef $$LessonProgressRowsTableUpdateCompanionBuilder =
    LessonProgressRowsCompanion Function({
      Value<String> learnerId,
      Value<String> lessonId,
      Value<String> mode,
      Value<String> status,
      Value<String> viewedItems,
      Value<String> completedExercises,
      Value<String> completedReadings,
      Value<int> completions,
      Value<int?> startedAtMs,
      Value<int?> lastActivityAtMs,
      Value<int?> lastCompletedAtMs,
      Value<int> rowid,
    });

class $$LessonProgressRowsTableFilterComposer
    extends Composer<_$AppDatabase, $LessonProgressRowsTable> {
  $$LessonProgressRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get learnerId => $composableBuilder(
    column: $table.learnerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get viewedItems => $composableBuilder(
    column: $table.viewedItems,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completedExercises => $composableBuilder(
    column: $table.completedExercises,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completedReadings => $composableBuilder(
    column: $table.completedReadings,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completions => $composableBuilder(
    column: $table.completions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastActivityAtMs => $composableBuilder(
    column: $table.lastActivityAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastCompletedAtMs => $composableBuilder(
    column: $table.lastCompletedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LessonProgressRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $LessonProgressRowsTable> {
  $$LessonProgressRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get learnerId => $composableBuilder(
    column: $table.learnerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get viewedItems => $composableBuilder(
    column: $table.viewedItems,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completedExercises => $composableBuilder(
    column: $table.completedExercises,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completedReadings => $composableBuilder(
    column: $table.completedReadings,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completions => $composableBuilder(
    column: $table.completions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastActivityAtMs => $composableBuilder(
    column: $table.lastActivityAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastCompletedAtMs => $composableBuilder(
    column: $table.lastCompletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LessonProgressRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LessonProgressRowsTable> {
  $$LessonProgressRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get learnerId =>
      $composableBuilder(column: $table.learnerId, builder: (column) => column);

  GeneratedColumn<String> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get viewedItems => $composableBuilder(
    column: $table.viewedItems,
    builder: (column) => column,
  );

  GeneratedColumn<String> get completedExercises => $composableBuilder(
    column: $table.completedExercises,
    builder: (column) => column,
  );

  GeneratedColumn<String> get completedReadings => $composableBuilder(
    column: $table.completedReadings,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completions => $composableBuilder(
    column: $table.completions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastActivityAtMs => $composableBuilder(
    column: $table.lastActivityAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastCompletedAtMs => $composableBuilder(
    column: $table.lastCompletedAtMs,
    builder: (column) => column,
  );
}

class $$LessonProgressRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LessonProgressRowsTable,
          LessonProgressRow,
          $$LessonProgressRowsTableFilterComposer,
          $$LessonProgressRowsTableOrderingComposer,
          $$LessonProgressRowsTableAnnotationComposer,
          $$LessonProgressRowsTableCreateCompanionBuilder,
          $$LessonProgressRowsTableUpdateCompanionBuilder,
          (
            LessonProgressRow,
            BaseReferences<
              _$AppDatabase,
              $LessonProgressRowsTable,
              LessonProgressRow
            >,
          ),
          LessonProgressRow,
          PrefetchHooks Function()
        > {
  $$LessonProgressRowsTableTableManager(
    _$AppDatabase db,
    $LessonProgressRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LessonProgressRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LessonProgressRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LessonProgressRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> learnerId = const Value.absent(),
                Value<String> lessonId = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> viewedItems = const Value.absent(),
                Value<String> completedExercises = const Value.absent(),
                Value<String> completedReadings = const Value.absent(),
                Value<int> completions = const Value.absent(),
                Value<int?> startedAtMs = const Value.absent(),
                Value<int?> lastActivityAtMs = const Value.absent(),
                Value<int?> lastCompletedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LessonProgressRowsCompanion(
                learnerId: learnerId,
                lessonId: lessonId,
                mode: mode,
                status: status,
                viewedItems: viewedItems,
                completedExercises: completedExercises,
                completedReadings: completedReadings,
                completions: completions,
                startedAtMs: startedAtMs,
                lastActivityAtMs: lastActivityAtMs,
                lastCompletedAtMs: lastCompletedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String learnerId,
                required String lessonId,
                required String mode,
                required String status,
                Value<String> viewedItems = const Value.absent(),
                Value<String> completedExercises = const Value.absent(),
                Value<String> completedReadings = const Value.absent(),
                Value<int> completions = const Value.absent(),
                Value<int?> startedAtMs = const Value.absent(),
                Value<int?> lastActivityAtMs = const Value.absent(),
                Value<int?> lastCompletedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LessonProgressRowsCompanion.insert(
                learnerId: learnerId,
                lessonId: lessonId,
                mode: mode,
                status: status,
                viewedItems: viewedItems,
                completedExercises: completedExercises,
                completedReadings: completedReadings,
                completions: completions,
                startedAtMs: startedAtMs,
                lastActivityAtMs: lastActivityAtMs,
                lastCompletedAtMs: lastCompletedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LessonProgressRowsTable, LessonProgressRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $LessonProgressRowsTable,
                    LessonProgressRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LessonProgressRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LessonProgressRowsTable,
      LessonProgressRow,
      $$LessonProgressRowsTableFilterComposer,
      $$LessonProgressRowsTableOrderingComposer,
      $$LessonProgressRowsTableAnnotationComposer,
      $$LessonProgressRowsTableCreateCompanionBuilder,
      $$LessonProgressRowsTableUpdateCompanionBuilder,
      (
        LessonProgressRow,
        BaseReferences<
          _$AppDatabase,
          $LessonProgressRowsTable,
          LessonProgressRow
        >,
      ),
      LessonProgressRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          SettingRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingRow>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      SettingRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (SettingRow, BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>),
      SettingRow,
      PrefetchHooks Function()
    >;
typedef $$RecordingsTableCreateCompanionBuilder = RecordingsCompanion Function({
  required String id,
  required String learnerId,
  required String readingId,
  required String path,
  required int createdAtMs,
  Value<int?> durationMs,
  Value<int> rowid,
});
typedef $$RecordingsTableUpdateCompanionBuilder = RecordingsCompanion Function({
  Value<String> id,
  Value<String> learnerId,
  Value<String> readingId,
  Value<String> path,
  Value<int> createdAtMs,
  Value<int?> durationMs,
  Value<int> rowid,
});

class $$RecordingsTableFilterComposer
    extends Composer<_$AppDatabase, $RecordingsTable> {
  $$RecordingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get learnerId => $composableBuilder(
    column: $table.learnerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get readingId => $composableBuilder(
    column: $table.readingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecordingsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecordingsTable> {
  $$RecordingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get learnerId => $composableBuilder(
    column: $table.learnerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get readingId => $composableBuilder(
    column: $table.readingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecordingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecordingsTable> {
  $$RecordingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get learnerId =>
      $composableBuilder(column: $table.learnerId, builder: (column) => column);

  GeneratedColumn<String> get readingId =>
      $composableBuilder(column: $table.readingId, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );
}

class $$RecordingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecordingsTable,
          RecordingRow,
          $$RecordingsTableFilterComposer,
          $$RecordingsTableOrderingComposer,
          $$RecordingsTableAnnotationComposer,
          $$RecordingsTableCreateCompanionBuilder,
          $$RecordingsTableUpdateCompanionBuilder,
          (
            RecordingRow,
            BaseReferences<_$AppDatabase, $RecordingsTable, RecordingRow>,
          ),
          RecordingRow,
          PrefetchHooks Function()
        > {
  $$RecordingsTableTableManager(_$AppDatabase db, $RecordingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecordingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecordingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecordingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> learnerId = const Value.absent(),
                Value<String> readingId = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordingsCompanion(
                id: id,
                learnerId: learnerId,
                readingId: readingId,
                path: path,
                createdAtMs: createdAtMs,
                durationMs: durationMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String learnerId,
                required String readingId,
                required String path,
                required int createdAtMs,
                Value<int?> durationMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordingsCompanion.insert(
                id: id,
                learnerId: learnerId,
                readingId: readingId,
                path: path,
                createdAtMs: createdAtMs,
                durationMs: durationMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecordingsTable, RecordingRow>(table),
                  BaseReferences<_$AppDatabase, $RecordingsTable, RecordingRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecordingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecordingsTable,
      RecordingRow,
      $$RecordingsTableFilterComposer,
      $$RecordingsTableOrderingComposer,
      $$RecordingsTableAnnotationComposer,
      $$RecordingsTableCreateCompanionBuilder,
      $$RecordingsTableUpdateCompanionBuilder,
      (
        RecordingRow,
        BaseReferences<_$AppDatabase, $RecordingsTable, RecordingRow>,
      ),
      RecordingRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LearnersTableTableManager get learners =>
      $$LearnersTableTableManager(_db, _db.learners);
  $$AttemptsTableTableManager get attempts =>
      $$AttemptsTableTableManager(_db, _db.attempts);
  $$LessonProgressRowsTableTableManager get lessonProgressRows =>
      $$LessonProgressRowsTableTableManager(_db, _db.lessonProgressRows);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$RecordingsTableTableManager get recordings =>
      $$RecordingsTableTableManager(_db, _db.recordings);
}
