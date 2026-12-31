import 'package:phonics_engine/phonics_engine.dart';

import '../content/content_models.dart';
import 'ink.dart';

sealed class ExerciseResponse {
  const ExerciseResponse();
}

class ChoiceResponse extends ExerciseResponse {
  const ChoiceResponse(this.chosen);
  final Set<String> chosen;
}

/// Maps the index of a left item to the index of the right item the child picked.
class MatchingResponse extends ExerciseResponse {
  const MatchingResponse(this.matches);
  final Map<int, int> matches;
}

/// Pieces in the order the child arranged them.
class OrderingResponse extends ExerciseResponse {
  const OrderingResponse(this.order);
  final List<String> order;
}

/// Typed or chosen text (missing letter, word completion, typing).
class TextResponse extends ExerciseResponse {
  const TextResponse(this.text);
  final String text;
}

/// Pen strokes plus an optional self-check for free writing.
class HandwritingResponse extends ExerciseResponse {
  const HandwritingResponse({required this.strokes, this.selfJudgedCorrect});

  final List<InkStroke> strokes;

  /// For `free` writing: the child's or parent's own verdict after seeing the model.
  final bool? selfJudgedCorrect;
}

enum FeedbackCode {
  correct,
  incorrect,
  almostToneDiffers,
  incomplete,
  partiallyCorrect,
  traceTooShort,
  traceOffGuide,
  needsSelfCheck,
}

/// Who or what decided the result.
enum AssessmentMethod { automatic, selfAssessed, geometryCheck }

class ExerciseResult {
  const ExerciseResult({
    required this.correct,
    required this.feedback,
    this.score = 0,
    this.method = AssessmentMethod.automatic,
    this.expectedText,
  });

  final bool correct;
  final FeedbackCode feedback;

  /// 0..1. Partial credit is only given for matching.
  final double score;
  final AssessmentMethod method;

  /// A text form of the right answer, shown after the attempt.
  final String? expectedText;

  /// True when the answer was not decided yet (for example free writing
  /// before the self-check) and should not be recorded as an attempt.
  bool get needsMoreInput =>
      feedback == FeedbackCode.needsSelfCheck ||
      feedback == FeedbackCode.incomplete;
}

/// Compares text the way a Vietnamese teacher would: whitespace and (by
/// default) letter case are ignored, but tone marks and diacritics are not.
String normalizeAnswer(String s, {bool caseSensitive = false}) {
  var t = normalizeVietnamese(s).trim().replaceAll(RegExp(r'\s+'), ' ');
  if (!caseSensitive) t = t.toLowerCase();
  return t;
}

class ExerciseEvaluator {
  const ExerciseEvaluator({this.traceAssessor = const TraceAssessor()});

  final TraceAssessor traceAssessor;

  ExerciseResult evaluate(ExerciseDef def, ExerciseResponse response) {
    switch (def.type) {
      case ExerciseType.multipleChoice:
        return _choice(def, response);
      case ExerciseType.matching:
        return _matching(def, response);
      case ExerciseType.ordering:
        return _ordering(def, response);
      case ExerciseType.missingLetter:
      case ExerciseType.wordCompletion:
        return _text(def, response, def.blankAnswer);
      case ExerciseType.typing:
        return _text(def, response, def.expected);
      case ExerciseType.handwriting:
        return _handwriting(def, response);
    }
  }

  ExerciseResult _choice(ExerciseDef def, ExerciseResponse r) {
    if (r is! ChoiceResponse) return _wrongKind();
    if (r.chosen.isEmpty)
      return const ExerciseResult(
          correct: false, feedback: FeedbackCode.incomplete);
    final expected = def.correctChoices.toSet();
    final ok =
        r.chosen.length == expected.length && r.chosen.containsAll(expected);
    final shown = def.choices
        .where((c) => expected.contains(c.id))
        .map((c) => c.medium.text ?? c.id)
        .join(', ');
    return ExerciseResult(
      correct: ok,
      feedback: ok ? FeedbackCode.correct : FeedbackCode.incorrect,
      score: ok ? 1 : 0,
      expectedText: shown,
    );
  }

  ExerciseResult _matching(ExerciseDef def, ExerciseResponse r) {
    if (r is! MatchingResponse) return _wrongKind();
    if (r.matches.length < def.pairs.length) {
      return const ExerciseResult(
          correct: false, feedback: FeedbackCode.incomplete);
    }
    var right = 0;
    for (var i = 0; i < def.pairs.length; i++) {
      if (r.matches[i] == i) right++;
    }
    final all = right == def.pairs.length;
    return ExerciseResult(
      correct: all,
      feedback: all
          ? FeedbackCode.correct
          : (right > 0
              ? FeedbackCode.partiallyCorrect
              : FeedbackCode.incorrect),
      score: def.pairs.isEmpty ? 0 : right / def.pairs.length,
    );
  }

  ExerciseResult _ordering(ExerciseDef def, ExerciseResponse r) {
    if (r is! OrderingResponse) return _wrongKind();
    if (r.order.length < def.pieces.length) {
      return const ExerciseResult(
          correct: false, feedback: FeedbackCode.incomplete);
    }
    var ok = r.order.length == def.pieces.length;
    for (var i = 0; ok && i < def.pieces.length; i++) {
      ok = normalizeAnswer(r.order[i], caseSensitive: true) ==
          normalizeAnswer(def.pieces[i], caseSensitive: true);
    }
    return ExerciseResult(
      correct: ok,
      feedback: ok ? FeedbackCode.correct : FeedbackCode.incorrect,
      score: ok ? 1 : 0,
      expectedText: def.pieces.join(' '),
    );
  }

  ExerciseResult _text(ExerciseDef def, ExerciseResponse r, String? expected) {
    if (r is! TextResponse) return _wrongKind();
    if (expected == null) {
      return const ExerciseResult(
          correct: false, feedback: FeedbackCode.incorrect);
    }
    final given = normalizeAnswer(r.text, caseSensitive: true);
    if (given.isEmpty)
      return const ExerciseResult(
          correct: false, feedback: FeedbackCode.incomplete);
    final want = normalizeAnswer(expected, caseSensitive: true);
    if (given == want) {
      return ExerciseResult(
          correct: true,
          feedback: FeedbackCode.correct,
          score: 1,
          expectedText: expected);
    }
    if (!def.caseSensitive && given.toLowerCase() == want.toLowerCase()) {
      return ExerciseResult(
          correct: true,
          feedback: FeedbackCode.correct,
          score: 1,
          expectedText: expected);
    }
    final feedback =
        stripTones(given.toLowerCase()) == stripTones(want.toLowerCase())
            ? FeedbackCode.almostToneDiffers
            : FeedbackCode.incorrect;
    return ExerciseResult(
        correct: false, feedback: feedback, expectedText: expected);
  }

  ExerciseResult _handwriting(ExerciseDef def, ExerciseResponse r) {
    if (r is! HandwritingResponse) return _wrongKind();
    final strokes = r.strokes.where((s) => !s.isEmpty).toList();
    if (strokes.isEmpty)
      return const ExerciseResult(
          correct: false, feedback: FeedbackCode.incomplete);
    if (def.handwritingMode == 'trace' && def.guide.isNotEmpty) {
      final t = traceAssessor.assess(def.guide, strokes);
      final feedback = t.passed
          ? FeedbackCode.correct
          : (t.coverage < traceAssessor.minCoverage
              ? FeedbackCode.traceTooShort
              : FeedbackCode.traceOffGuide);
      return ExerciseResult(
        correct: t.passed,
        feedback: feedback,
        score: (t.coverage + t.precision) / 2,
        method: AssessmentMethod.geometryCheck,
        expectedText: def.expected,
      );
    }
    // Free writing cannot be recognised reliably. The child or a parent
    // compares with the model answer and decides.
    final judged = r.selfJudgedCorrect;
    if (judged == null) {
      return ExerciseResult(
        correct: false,
        feedback: FeedbackCode.needsSelfCheck,
        method: AssessmentMethod.selfAssessed,
        expectedText: def.expected,
      );
    }
    return ExerciseResult(
      correct: judged,
      feedback: judged ? FeedbackCode.correct : FeedbackCode.incorrect,
      score: judged ? 1 : 0,
      method: AssessmentMethod.selfAssessed,
      expectedText: def.expected,
    );
  }

  ExerciseResult _wrongKind() =>
      const ExerciseResult(correct: false, feedback: FeedbackCode.incomplete);
}
