import 'package:learning_core/learning_core.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  const evaluator = ExerciseEvaluator();
  late ContentPack pack;

  setUpAll(() async => pack = await loadDemo());

  ExerciseDef ex(String id) => pack.exercises[id]!;

  group('multiple choice', () {
    test('correct and incorrect', () {
      final e = ex('ex.l1.choice-fish');
      expect(
          evaluator.evaluate(e, const ChoiceResponse({'a'})).correct, isTrue);
      final wrong = evaluator.evaluate(e, const ChoiceResponse({'b'}));
      expect(wrong.correct, isFalse);
      expect(wrong.feedback, FeedbackCode.incorrect);
      expect(wrong.expectedText, 'con cá');
    });

    test('nothing chosen is incomplete, extra choices are wrong', () {
      final e = ex('ex.l1.choice-fish');
      expect(evaluator.evaluate(e, const ChoiceResponse({})).needsMoreInput,
          isTrue);
      expect(evaluator.evaluate(e, const ChoiceResponse({'a', 'b'})).correct,
          isFalse);
    });

    test('tone matters: huyền question', () {
      final e = ex('ex.l3.tone-huyen');
      expect(
          evaluator.evaluate(e, const ChoiceResponse({'c'})).correct, isTrue);
      expect(
          evaluator.evaluate(e, const ChoiceResponse({'b'})).correct, isFalse);
    });
  });

  group('matching', () {
    test('all right, partial and incomplete', () {
      final e = ex('ex.l1.match-pic');
      expect(
          evaluator
              .evaluate(e, const MatchingResponse({0: 0, 1: 1, 2: 2}))
              .correct,
          isTrue);
      final partial =
          evaluator.evaluate(e, const MatchingResponse({0: 0, 1: 2, 2: 1}));
      expect(partial.correct, isFalse);
      expect(partial.feedback, FeedbackCode.partiallyCorrect);
      expect(partial.score, closeTo(1 / 3, 1e-9));
      expect(
          evaluator.evaluate(e, const MatchingResponse({0: 0})).needsMoreInput,
          isTrue);
      expect(
          evaluator
              .evaluate(e, const MatchingResponse({0: 1, 1: 2, 2: 0}))
              .feedback,
          FeedbackCode.incorrect);
    });
  });

  group('ordering', () {
    test('right and wrong order', () {
      final e = ex('ex.l1.order');
      expect(
          evaluator.evaluate(e, const OrderingResponse(['con', 'cá'])).correct,
          isTrue);
      final wrong =
          evaluator.evaluate(e, const OrderingResponse(['cá', 'con']));
      expect(wrong.correct, isFalse);
      expect(wrong.expectedText, 'con cá');
      expect(
          evaluator.evaluate(e, const OrderingResponse(['con'])).needsMoreInput,
          isTrue);
    });
  });

  group('missing letter and word completion', () {
    test('answers come from the blank range', () {
      final e = ex('ex.l1.missing-con');
      expect(e.blankAnswer, 'o');
      expect(evaluator.evaluate(e, const TextResponse('o')).correct, isTrue);
      expect(evaluator.evaluate(e, const TextResponse('a')).correct, isFalse);
      expect(ex('ex.l1.complete-word').blankAnswer, 'cá');
      expect(ex('ex.l3.complete-troi').blankAnswer, 'mưa');
      expect(ex('ex.l2.missing-qua').blankAnswer, 'qu');
    });

    test('a tone mistake is flagged as almost right but still incorrect', () {
      final e = ex('ex.l1.complete-word');
      final r = evaluator.evaluate(e, const TextResponse('ca'));
      expect(r.correct, isFalse);
      expect(r.feedback, FeedbackCode.almostToneDiffers);
      expect(evaluator.evaluate(e, const TextResponse('cà')).feedback,
          FeedbackCode.almostToneDiffers);
    });

    test('decomposed typing equals precomposed answer', () {
      expect(
          evaluator
              .evaluate(
                  ex('ex.l1.complete-word'), const TextResponse('ca\u0301'))
              .correct,
          isTrue);
    });
  });

  group('typing', () {
    test('ignores case and surrounding or repeated spaces, keeps tones', () {
      final e = ex('ex.l1.type');
      expect(
          evaluator.evaluate(e, const TextResponse('CON CÁ')).correct, isTrue);
      expect(evaluator.evaluate(e, const TextResponse('  con   cá ')).correct,
          isTrue);
      expect(evaluator.evaluate(e, const TextResponse('con ca')).feedback,
          FeedbackCode.almostToneDiffers);
      expect(evaluator.evaluate(e, const TextResponse('con cò')).feedback,
          FeedbackCode.incorrect);
      expect(evaluator.evaluate(e, const TextResponse('  ')).needsMoreInput,
          isTrue);
    });

    test('đ is not d', () {
      final e = const ExerciseDef(
          id: 'e',
          type: ExerciseType.typing,
          itemIds: ['x'],
          prompt: Medium(),
          expected: 'đi');
      expect(evaluator.evaluate(e, const TextResponse('di')).correct, isFalse);
      expect(evaluator.evaluate(e, const TextResponse('đi')).correct, isTrue);
    });

    test('case sensitive exercises', () {
      final e = const ExerciseDef(
          id: 'e',
          type: ExerciseType.typing,
          itemIds: ['x'],
          prompt: Medium(),
          expected: 'Hà Nội',
          caseSensitive: true);
      expect(
          evaluator.evaluate(e, const TextResponse('Hà Nội')).correct, isTrue);
      expect(
          evaluator.evaluate(e, const TextResponse('hà nội')).correct, isFalse);
    });
  });

  group('handwriting', () {
    InkStroke stroke(List<(double, double)> pts) =>
        InkStroke([for (final p in pts) InkPoint(p.$1, p.$2)]);

    test('tracing the guide passes', () {
      final e = ex('ex.l1.trace-c');
      final r = evaluator.evaluate(
          e, HandwritingResponse(strokes: [stroke(e.guide.first)]));
      expect(r.correct, isTrue);
      expect(r.method, AssessmentMethod.geometryCheck);
    });

    test('slightly wobbly tracing still passes', () {
      final e = ex('ex.l1.trace-c');
      final wobbly = [
        for (final p in e.guide.first) (p.$1 + 0.03, p.$2 - 0.02)
      ];
      expect(
          evaluator
              .evaluate(e, HandwritingResponse(strokes: [stroke(wobbly)]))
              .correct,
          isTrue);
    });

    test('a short or off-guide scribble does not pass', () {
      final e = ex('ex.l1.trace-c');
      final tooShort = evaluator.evaluate(
          e,
          HandwritingResponse(
              strokes: [stroke(e.guide.first.take(3).toList())]));
      expect(tooShort.correct, isFalse);
      expect(tooShort.feedback, FeedbackCode.traceTooShort);
      final off = evaluator.evaluate(
          e,
          HandwritingResponse(strokes: [
            stroke([(0.9, 0.9), (0.95, 0.95)])
          ]));
      expect(off.correct, isFalse);
    });

    test('tracing "o" with the "c" guide fails on coverage', () {
      final c = ex('ex.l1.trace-c');
      final o = ex('ex.l2.trace-o');
      expect(
          evaluator
              .evaluate(
                  o, HandwritingResponse(strokes: [stroke(o.guide.first)]))
              .correct,
          isTrue);
      expect(
          evaluator
              .evaluate(
                  c, HandwritingResponse(strokes: [stroke(o.guide.first)]))
              .correct,
          isFalse);
    });

    test('empty canvas is incomplete', () {
      expect(
          evaluator
              .evaluate(
                  ex('ex.l1.trace-c'), const HandwritingResponse(strokes: []))
              .needsMoreInput,
          isTrue);
    });

    test('free writing needs a self check and says so', () {
      final e = ex('ex.l1.write-ca');
      final s = stroke([(0.1, 0.1), (0.5, 0.5)]);
      final pending = evaluator.evaluate(e, HandwritingResponse(strokes: [s]));
      expect(pending.needsMoreInput, isTrue);
      expect(pending.expectedText, 'cá');
      final yes = evaluator.evaluate(
          e, HandwritingResponse(strokes: [s], selfJudgedCorrect: true));
      expect(yes.correct, isTrue);
      expect(yes.method, AssessmentMethod.selfAssessed);
      expect(
          evaluator
              .evaluate(e,
                  HandwritingResponse(strokes: [s], selfJudgedCorrect: false))
              .correct,
          isFalse);
    });
  });

  test('wrong response type is never treated as correct', () {
    expect(
        evaluator
            .evaluate(ex('ex.l1.type'), const ChoiceResponse({'a'}))
            .correct,
        isFalse);
  });
}
