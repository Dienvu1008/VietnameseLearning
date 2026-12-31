import 'package:flutter/foundation.dart';
import 'package:learning_core/learning_core.dart';

import '../../app/services.dart';
import '../../ui/strings.dart';
import '../../ui/widgets.dart';

enum ExercisePhase { answering, correct, revealed }

/// State of one exercise run: evaluates answers, records progress, decides
/// feedback and when the correct answer is shown. Widgets only collect input.
class ExerciseController extends ChangeNotifier {
  ExerciseController({
    required this.def,
    required this.services,
    required this.learnerId,
    required this.mode,
    required this.config,
    this.lessonId,
  }) : _startedAt = services.clock();

  final ExerciseDef def;
  final AppServices services;
  final String learnerId;
  final LearningMode mode;
  final ModeConfig config;
  final String? lessonId;
  final DateTime _startedAt;

  ExercisePhase phase = ExercisePhase.answering;
  int wrongAttempts = 0;
  ExerciseResult? lastResult;
  String? message;
  FeedbackKind messageKind = FeedbackKind.info;
  bool _busy = false;

  bool get finished => phase != ExercisePhase.answering;
  bool get correct => phase == ExercisePhase.correct;

  /// The right answer in text form, once the exercise is finished.
  String? get revealedAnswer => lastResult?.expectedText;

  Future<ExerciseResult> submit(ExerciseResponse response) async {
    if (finished || _busy) return lastResult!;
    _busy = true;
    try {
      final result = services.evaluator.evaluate(def, response);
      lastResult = result;
      if (result.needsMoreInput) {
        if (result.feedback == FeedbackCode.incomplete && !_isEmpty(response)) {
          message = S.incomplete;
          messageKind = FeedbackKind.info;
        } else {
          message = null;
        }
        notifyListeners();
        return result;
      }
      await services.progressService.recordExercise(
        learnerId: learnerId,
        mode: mode,
        exercise: def,
        result: result,
        lessonId: lessonId,
        hintsUsed: result.correct ? wrongAttempts : 0,
        durationMs: services.clock().difference(_startedAt).inMilliseconds,
      );
      if (result.correct) {
        phase = ExercisePhase.correct;
        message = S.praise[_pick(S.praise.length)];
        messageKind = FeedbackKind.success;
        services.audio.playSfx('correct');
      } else {
        wrongAttempts++;
        message = _retryMessage(result.feedback);
        messageKind = FeedbackKind.retry;
        if (wrongAttempts >= config.retriesBeforeAnswer) {
          phase = ExercisePhase.revealed;
        }
        services.audio.playSfx('tryAgain');
      }
      notifyListeners();
      return result;
    } finally {
      _busy = false;
    }
  }

  bool _isEmpty(ExerciseResponse r) => switch (r) {
    TextResponse(:final text) => text.trim().isEmpty,
    ChoiceResponse(:final chosen) => chosen.isEmpty,
    OrderingResponse(:final order) => order.isEmpty,
    MatchingResponse(:final matches) => matches.isEmpty,
    HandwritingResponse(:final strokes) => strokes.isEmpty,
  };

  int _pick(int n) => def.id.hashCode.abs() % n;

  String _retryMessage(FeedbackCode code) => switch (code) {
    FeedbackCode.almostToneDiffers => S.toneAlmost,
    FeedbackCode.partiallyCorrect => S.partial,
    FeedbackCode.traceTooShort => S.traceTooShort,
    FeedbackCode.traceOffGuide => S.traceOffGuide,
    _ => S.encourage[(wrongAttempts - 1) % S.encourage.length],
  };

  /// Lets the child try again after a wrong answer (phase stays `answering`).
  void clearMessage() {
    message = null;
    notifyListeners();
  }
}
