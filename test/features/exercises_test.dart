import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_core/learning_core.dart';
import 'package:vietnamese_learning/ui/strings.dart';

import '../support/harness.dart';
import '../support/ui_helpers.dart';

void main() {
  late ContentPack pack;
  setUpAll(() async => pack = await loadDemoPack());

  Future<Harness> harness(LearningMode mode) =>
      Harness.create(pack: pack, mode: mode);

  group('multiple choice', () {
    testWidgets(
      'wrong answer is gentle, right answer finishes and is recorded',
      (tester) async {
        final h = await harness(LearningMode.grade1);
        var done = 0;
        await pumpExercise(
          tester,
          h,
          'ex.l1.choice-fish',
          onDone: () => done++,
        );

        await tester.tap(byKey('choice-b'));
        await tester.pump();
        expect(byKey('feedback'), findsOneWidget);
        expect(
          byKey('exercise-next'),
          findsNothing,
          reason: 'child can try again',
        );
        expect(h.sfx.played.last.assetId, 'sfx.try-again');

        await tester.tap(byKey('choice-a'));
        await tester.pump();
        expect(
          find.text(
            S.praise[('ex.l1.choice-fish'.hashCode.abs()) % S.praise.length],
          ),
          findsOneWidget,
        );
        expect(h.sfx.played.last.assetId, 'sfx.correct');

        await tester.tap(byKey('exercise-next'));
        expect(done, 1);

        final attempts = await allAttempts(h);
        expect(attempts.map((a) => a.correct), [false, true]);
        expect(
          attempts.every(
            (a) =>
                a.skillId == 'word.con-ca' &&
                a.exerciseType == 'multipleChoice',
          ),
          isTrue,
        );
        expect(
          attempts.last.hintsUsed,
          1,
          reason: 'success after one miss counts as hinted',
        );
      },
    );

    testWidgets('after the allowed retries the answer is shown kindly', (
      tester,
    ) async {
      final h = await harness(LearningMode.grade1); // 2 retries
      await pumpExercise(tester, h, 'ex.l1.choice-fish');
      await tester.tap(byKey('choice-b'));
      await tester.pump();
      await tester.tap(byKey('choice-c'));
      await tester.pump();
      expect(byKey('revealed-answer'), findsOneWidget);
      expect(find.textContaining('con cá'), findsWidgets);
      expect(byKey('exercise-next'), findsOneWidget);
      final a = await allAttempts(h);
      expect(a.where((x) => x.correct), isEmpty);
    });

    testWidgets(
      'pre-school shows at most 3 choices and always includes the right one',
      (tester) async {
        final h = await harness(LearningMode.preschool);
        await pumpExercise(
          tester,
          h,
          'ex.l2.choice-fruit',
        ); // 4 choices in the pack
        expect(
          find.byWidgetPredicate(
            (w) =>
                w.key is ValueKey &&
                (w.key! as ValueKey).value.toString().startsWith('choice-'),
          ),
          findsNWidgets(3),
        );
        expect(byKey('choice-a'), findsOneWidget);
      },
    );

    testWidgets('prompt can be read aloud with the computer voice fallback', (
      tester,
    ) async {
      final h = await harness(LearningMode.preschool);
      await pumpExercise(tester, h, 'ex.l1.choice-fish');
      await tester.tap(byKey('prompt-listen'));
      await tester.pump();
      expect(h.tts.spoken, ['Chọn chữ cho hình này']);
    });
  });

  group('matching', () {
    testWidgets('pairing everything correctly completes the exercise', (
      tester,
    ) async {
      final h = await harness(LearningMode.grade1);
      await pumpExercise(tester, h, 'ex.l1.match-pic');
      for (var i = 0; i < 3; i++) {
        await tester.tap(byKey('left-$i'));
        await tester.pump();
        await tester.tap(byKey('right-$i'));
        await tester.pump();
      }
      expect(byKey('exercise-next'), findsOneWidget);
      final a = await allAttempts(h);
      expect(a, hasLength(3), reason: 'one attempt per practised item');
      expect(a.every((x) => x.correct), isTrue);
      expect(a.map((x) => x.skillId).toSet(), {
        'word.con-ca',
        'word.hoa',
        'word.nha',
      });
    });

    testWidgets('wrong pairs are cleared, right pairs stay locked', (
      tester,
    ) async {
      final h = await harness(LearningMode.grade1);
      await pumpExercise(tester, h, 'ex.l1.match-pic');
      // 0-0 right, 1-2 and 2-1 swapped.
      for (final (l, r) in [(0, 0), (1, 2), (2, 1)]) {
        await tester.tap(byKey('left-$l'));
        await tester.pump();
        await tester.tap(byKey('right-$r'));
        await tester.pump();
      }
      expect(byKey('exercise-next'), findsNothing);
      expect(find.text(S.partial), findsOneWidget);
      // Redo the two wrong ones.
      for (final (l, r) in [(1, 1), (2, 2)]) {
        await tester.tap(byKey('left-$l'));
        await tester.pump();
        await tester.tap(byKey('right-$r'));
        await tester.pump();
      }
      expect(byKey('exercise-next'), findsOneWidget);
      expect(
        (await allAttempts(h))
            .where((a) => a.skillId == 'word.hoa')
            .map((a) => a.correct),
        [false, true],
      );
    });

    testWidgets('matching sound tiles to tone names works for the six tones', (
      tester,
    ) async {
      final h = await harness(LearningMode.grade1);
      await pumpExercise(
        tester,
        h,
        'ex.l3.tones-match-6',
        lessonId: 'lesson.03',
      );
      for (var i = 0; i < 6; i++) {
        await tester.tap(byKey('left-$i'));
        await tester.pump();
        await tester.tap(byKey('right-$i'));
        await tester.pump();
      }
      expect(byKey('exercise-next'), findsOneWidget);
      expect(
        (await allAttempts(h)),
        hasLength(6),
        reason: 'one attempt per practised skill',
      );
    });
  });

  group('ordering', () {
    testWidgets('arranging syllables in order is correct', (tester) async {
      final h = await harness(LearningMode.grade1);
      await pumpExercise(tester, h, 'ex.l1.order');
      await tester.tap(byKey('bank-0'));
      await tester.pump();
      await tester.tap(byKey('bank-1'));
      await tester.pump();
      expect(byKey('exercise-next'), findsOneWidget);
      expect((await allAttempts(h)).single.correct, isTrue);
    });

    testWidgets(
      'wrong order resets the pieces and tapping a placed piece returns it',
      (tester) async {
        final h = await harness(LearningMode.grade1);
        await pumpExercise(tester, h, 'ex.l1.order');
        await tester.tap(byKey('bank-1'));
        await tester.pump();
        await tester.tap(byKey('placed-1')); // take it back
        await tester.pump();
        expect(byKey('placed-1'), findsNothing);
        await tester.tap(byKey('bank-1'));
        await tester.pump();
        await tester.tap(byKey('bank-0'));
        await tester.pump();
        expect(byKey('exercise-next'), findsNothing);
        expect(
          byKey('placed-0'),
          findsNothing,
          reason: 'pieces go back to the bank for another try',
        );
        expect((await allAttempts(h)).single.correct, isFalse);
      },
    );
  });

  group('missing letter and word completion', () {
    testWidgets('choose the missing letter', (tester) async {
      final h = await harness(LearningMode.grade1);
      await pumpExercise(tester, h, 'ex.l1.missing-con');
      await tester.tap(byKey('choice-b')); // "a": wrong
      await tester.pump();
      await tester.tap(byKey('choice-a')); // "o"
      await tester.pump();
      expect(byKey('exercise-next'), findsOneWidget);
      expect(
        find.descendant(of: byKey('blank'), matching: find.text('o')),
        findsOneWidget,
      );
    });

    testWidgets('word completion with a tone-sensitive choice', (tester) async {
      final h = await harness(LearningMode.grade1);
      await pumpExercise(tester, h, 'ex.l1.complete-word');
      await tester.tap(byKey('choice-a'));
      await tester.pump();
      expect(byKey('exercise-next'), findsOneWidget);
      final a = await allAttempts(h);
      expect(a.map((x) => x.skillId).toSet(), {'word.con-ca', 'syl.ca-sac'});
    });

    testWidgets('qu is one unit in a missing-letter exercise', (tester) async {
      final h = await harness(LearningMode.grade1);
      await pumpExercise(tester, h, 'ex.l2.missing-qua', lessonId: 'lesson.02');
      await tester.tap(byKey('choice-b'));
      await tester.pump();
      expect(byKey('exercise-next'), findsOneWidget);
    });
  });

  group('typing with the keyboard', () {
    testWidgets('tone mistake gets a specific hint; correct answer passes', (
      tester,
    ) async {
      final h = await harness(LearningMode.grade1);
      await pumpExercise(tester, h, 'ex.l1.type');
      await tester.enterText(byKey('answer-field'), 'con ca');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.text(S.toneAlmost), findsOneWidget);
      expect(byKey('exercise-next'), findsNothing);

      await tester.enterText(byKey('answer-field'), 'CON CÁ');
      await tester.tap(byKey('check'));
      await tester.pump();
      expect(byKey('exercise-next'), findsOneWidget);
      final a = await allAttempts(h);
      expect(a.map((x) => x.correct), [false, true]);
    });

    testWidgets('empty input is not recorded as an attempt', (tester) async {
      final h = await harness(LearningMode.grade1);
      await pumpExercise(tester, h, 'ex.l1.type');
      await tester.tap(byKey('check'));
      await tester.pump();
      expect(await allAttempts(h), isEmpty);
    });

    testWidgets('decomposed Unicode from an input method is accepted', (
      tester,
    ) async {
      final h = await harness(LearningMode.grade1);
      await pumpExercise(tester, h, 'ex.l2.type-qua', lessonId: 'lesson.02');
      await tester.enterText(byKey('answer-field'), 'qua\u0309');
      await tester.tap(byKey('check'));
      await tester.pump();
      expect(byKey('exercise-next'), findsOneWidget);
    });
  });

  group('handwriting', () {
    testWidgets(
      'tracing the guide with a finger passes and is recorded as a geometry check',
      (tester) async {
        final h = await harness(LearningMode.preschool);
        await pumpExercise(tester, h, 'ex.l1.trace-c');
        expect(find.text(S.tracePrompt), findsOneWidget);
        await drawOnInk(tester, pack.exercises['ex.l1.trace-c']!.guide.first);
        await tester.tap(byKey('ink-check'));
        await tester.pump();
        expect(byKey('exercise-next'), findsOneWidget);
        final a = await allAttempts(h);
        expect(a.single.method, 'geometryCheck');
        expect(a.single.correct, isTrue);
      },
    );

    testWidgets('mouse and stylus input draw too', (tester) async {
      final h = await harness(LearningMode.preschool);
      await pumpExercise(tester, h, 'ex.l2.trace-o', lessonId: 'lesson.02');
      final guide = pack.exercises['ex.l2.trace-o']!.guide.first;
      await drawOnInk(
        tester,
        guide.take(6).toList(),
        kind: PointerDeviceKind.mouse,
      );
      await drawOnInk(
        tester,
        guide.skip(5).toList(),
        kind: PointerDeviceKind.stylus,
      );
      await tester.tap(byKey('ink-check'));
      await tester.pump();
      expect(byKey('exercise-next'), findsOneWidget);
    });

    testWidgets(
      'a short scribble is not enough and the page is cleared for another try',
      (tester) async {
        final h = await harness(LearningMode.preschool);
        await pumpExercise(tester, h, 'ex.l1.trace-c');
        await drawOnInk(tester, [(0.1, 0.1), (0.15, 0.15)]);
        await tester.tap(byKey('ink-check'));
        await tester.pump();
        expect(byKey('exercise-next'), findsNothing);
        expect(byKey('feedback'), findsOneWidget);
        expect(
          tester.widget<OutlinedButton>(byKey('ink-clear')).onPressed,
          isNull,
          reason: 'canvas was cleared',
        );
      },
    );

    testWidgets('undo removes the last stroke and clear removes everything', (
      tester,
    ) async {
      final h = await harness(LearningMode.preschool);
      await pumpExercise(tester, h, 'ex.l1.trace-c');
      await drawOnInk(tester, [(0.2, 0.2), (0.4, 0.4)]);
      await drawOnInk(tester, [(0.6, 0.2), (0.8, 0.4)]);
      await tester.tap(byKey('ink-undo'));
      await tester.pump();
      expect(
        tester.widget<FilledButton>(byKey('ink-check')).onPressed,
        isNotNull,
        reason: 'one stroke is left',
      );
      await tester.tap(byKey('ink-undo'));
      await tester.pump();
      expect(
        tester.widget<FilledButton>(byKey('ink-check')).onPressed,
        isNull,
        reason: 'empty canvas cannot be checked',
      );
      await drawOnInk(tester, [(0.2, 0.2), (0.4, 0.4)]);
      await tester.tap(byKey('ink-clear'));
      await tester.pump();
      expect(tester.widget<FilledButton>(byKey('ink-check')).onPressed, isNull);
    });

    testWidgets('free writing is self-checked against the model and says so', (
      tester,
    ) async {
      final h = await harness(LearningMode.grade1);
      await pumpExercise(tester, h, 'ex.l1.write-ca');
      await drawOnInk(tester, [(0.2, 0.5), (0.4, 0.3), (0.6, 0.5)]);
      await tester.tap(byKey('ink-check'));
      await tester.pump();
      expect(byKey('model-answer'), findsOneWidget);
      expect(
        await allAttempts(h),
        isEmpty,
        reason: 'nothing is recorded before the self-check',
      );
      await tester.tap(byKey('self-yes'));
      await tester.pump();
      expect(byKey('exercise-next'), findsOneWidget);
      final a = await allAttempts(h);
      expect(a.single.method, 'selfAssessed');
      expect(a.single.correct, isTrue);
    });
  });
}
