import 'dart:async';

import '../content/content_models.dart';
import 'mastery.dart';

/// Domain-neutral events other modules (for example a future reward or
/// collection kit) may subscribe to. They carry ids and facts only. Nothing in
/// this project depends on who listens.
sealed class LearningEvent {
  const LearningEvent(
      {required this.learnerId, required this.mode, required this.at});

  /// Stable name suitable for external integrations.
  String get name;

  final String learnerId;
  final LearningMode mode;
  final DateTime at;
}

class LessonCompleted extends LearningEvent {
  const LessonCompleted({
    required super.learnerId,
    required super.mode,
    required super.at,
    required this.lessonId,
    required this.completions,
  });

  @override
  String get name => 'lesson_completed';

  final String lessonId;

  /// 1 on the first completion, then higher on repetition.
  final int completions;
}

class ExerciseCompleted extends LearningEvent {
  const ExerciseCompleted({
    required super.learnerId,
    required super.mode,
    required super.at,
    required this.exerciseId,
    required this.exerciseType,
    required this.correct,
    this.lessonId,
  });

  @override
  String get name => 'exercise_completed';

  final String exerciseId;
  final String exerciseType;
  final bool correct;
  final String? lessonId;
}

class SkillProgressed extends LearningEvent {
  const SkillProgressed({
    required super.learnerId,
    required super.mode,
    required super.at,
    required this.skillId,
    required this.from,
    required this.to,
  });

  @override
  String get name => 'skill_progressed';

  final String skillId;
  final SkillStatus from;
  final SkillStatus to;
}

class ReadingActivityCompleted extends LearningEvent {
  const ReadingActivityCompleted({
    required super.learnerId,
    required super.mode,
    required super.at,
    required this.readingId,
    required this.assessmentMethod,
  });

  @override
  String get name => 'reading_activity_completed';

  final String readingId;

  /// `selfAssessed` or `textComparison`; never an acoustic pronunciation score.
  final String assessmentMethod;
}

abstract class LearningEventSink {
  void emit(LearningEvent event);
}

/// Broadcast bus. Listener errors never break learning flows.
class LearningEventBus implements LearningEventSink {
  final StreamController<LearningEvent> _controller =
      StreamController<LearningEvent>.broadcast(sync: true);

  Stream<LearningEvent> get events => _controller.stream;

  @override
  void emit(LearningEvent event) {
    if (!_controller.isClosed) _controller.add(event);
  }

  Future<void> dispose() => _controller.close();
}
