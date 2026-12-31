import 'content_models.dart';

/// Per-mode learning configuration. The two modes share all engines and
/// content; they differ only in these parameters.
class ModeConfig {
  const ModeConfig({
    required this.mode,
    required this.animationSpeed,
    required this.autoplayAnimation,
    required this.autoplayAudio,
    required this.maxChoices,
    required this.retriesBeforeAnswer,
    required this.exercisesPerSession,
    required this.showTextWithAudio,
    required this.encouragementLevel,
  });

  final LearningMode mode;

  /// Starting speed of spelling animations (1.0 = normal).
  final double animationSpeed;
  final bool autoplayAnimation;
  final bool autoplayAudio;

  /// Upper bound on options shown in a choice exercise.
  final int maxChoices;

  /// Tries before the right answer is shown kindly.
  final int retriesBeforeAnswer;
  final int exercisesPerSession;
  final bool showTextWithAudio;

  /// 0 = brief, 1 = frequent praise.
  final int encouragementLevel;

  static const preschool = ModeConfig(
    mode: LearningMode.preschool,
    animationSpeed: 0.75,
    autoplayAnimation: true,
    autoplayAudio: true,
    maxChoices: 3,
    retriesBeforeAnswer: 3,
    exercisesPerSession: 4,
    showTextWithAudio: true,
    encouragementLevel: 2,
  );

  static const grade1 = ModeConfig(
    mode: LearningMode.grade1,
    animationSpeed: 1.0,
    autoplayAnimation: false,
    autoplayAudio: false,
    maxChoices: 4,
    retriesBeforeAnswer: 2,
    exercisesPerSession: 8,
    showTextWithAudio: true,
    encouragementLevel: 1,
  );

  static ModeConfig of(LearningMode mode) =>
      mode == LearningMode.preschool ? preschool : grade1;
}
