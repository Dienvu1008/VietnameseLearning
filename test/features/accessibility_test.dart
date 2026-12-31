import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_core/learning_core.dart';
import 'package:vietnamese_learning/ui/strings.dart';

import '../support/harness.dart';
import '../support/ui_helpers.dart';

/// Automated accessibility checks: tap-target size and labels (Material and
/// Android guidelines), text contrast, large system font sizes and screen
/// reader semantics. A manual TalkBack/Narrator pass is still listed as open
/// in RELEASE_READINESS.md.
void main() {
  late ContentPack pack;
  setUpAll(() async => pack = await loadDemoPack());

  group('guidelines on the main screens', () {
    testWidgets('mode selection', (tester) async {
      final semantics = tester.ensureSemantics();
      final h = await Harness.create(pack: pack);
      await h.pumpApp(tester, size: const Size(400, 800));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });

    testWidgets('lesson map', (tester) async {
      final semantics = tester.ensureSemantics();
      final h = await Harness.create(pack: pack, mode: LearningMode.preschool);
      await h.pumpApp(tester, size: const Size(400, 800));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });

    testWidgets('multiple choice exercise', (tester) async {
      final semantics = tester.ensureSemantics();
      final h = await Harness.create(pack: pack, mode: LearningMode.preschool);
      await pumpExercise(
        tester,
        h,
        'ex.l1.choice-fish',
        size: const Size(400, 800),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });

    testWidgets('spelling animation controls', (tester) async {
      final semantics = tester.ensureSemantics();
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      await h.pumpApp(tester, size: const Size(400, 900));
      await tester.pumpAndSettle();
      await tester.tap(byKey('lesson-card-lesson.01'));
      await tester.pumpAndSettle();
      for (var i = 0; i < 5; i++) {
        await tester.tap(byKey('lesson-next'));
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(byKey('play-pause'), findsOneWidget);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semantics.dispose();
    });
  });

  group('large text (system font scale) does not break layouts', () {
    for (final scale in [1.5, 2.0]) {
      testWidgets('lesson map and a lesson at ${scale}x', (tester) async {
        final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await h.pumpApp(tester, size: const Size(412, 800));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(byKey('lesson-card-lesson.01'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        for (var i = 0; i < 6; i++) {
          await tester.tap(byKey('lesson-next'));
          await tester.pump(const Duration(milliseconds: 100));
          expect(tester.takeException(), isNull, reason: 'learn step $i');
        }
      });
    }

    testWidgets('exercises at 2x on a phone', (tester) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final id in [
        'ex.l1.choice-fish',
        'ex.l1.match-pic',
        'ex.l1.order',
        'ex.l1.complete-word',
        'ex.l1.type',
        'ex.l1.trace-c',
      ]) {
        await pumpExercise(tester, h, id, size: const Size(412, 800));
        expect(tester.takeException(), isNull, reason: id);
      }
    });
  });

  group('screen reader semantics', () {
    testWidgets('mode cards read as buttons with title and subtitle', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final h = await Harness.create(pack: pack);
      await h.pumpApp(tester);
      final node = tester.getSemantics(byKey('mode-grade1'));
      expect(node.label, '${S.grade1Title}. ${S.grade1Subtitle}');
      expect(node.flagsCollection.isButton, isTrue);
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
        reason: 'a screen reader can activate it',
      );
      semantics.dispose();
    });

    testWidgets('feedback is announced as a live region', (tester) async {
      final semantics = tester.ensureSemantics();
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      await pumpExercise(tester, h, 'ex.l1.choice-fish');
      await tester.tap(byKey('choice-b'));
      await tester.pump();
      final node = tester.getSemantics(
        find
            .descendant(of: byKey('feedback'), matching: find.byType(Semantics))
            .first,
      );
      expect(node.flagsCollection.isLiveRegion, isTrue);
      semantics.dispose();
    });

    testWidgets('picture-only tiles still have a spoken label', (tester) async {
      final semantics = tester.ensureSemantics();
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      await h.pumpApp(tester);
      await tester.pumpAndSettle();
      await tester.tap(byKey('lesson-card-lesson.01'));
      await tester.pumpAndSettle();
      for (var i = 0; i < 5; i++) {
        await tester.tap(byKey('lesson-next'));
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(
        find.bySemanticsLabel(S.pictureOf(pack.items['word.con-ca']!.text)),
        findsOneWidget,
        reason: 'the picture has a Vietnamese description',
      );
      semantics.dispose();
    });
  });
}
