import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_core/learning_core.dart';
import 'package:vietnamese_learning/ui/strings.dart';

import '../support/harness.dart';
import 'parent_test.dart' show passGate;

Future<void> openParents(WidgetTester tester) async {
  await tester.tap(byKey('open-parents'));
  await tester.pumpAndSettle();
}

Future<void> enterPin(WidgetTester tester, String pin) async {
  await tester.enterText(byKey('pin-field'), pin);
  await tester.tap(byKey('pin-enter'));
  await tester.pumpAndSettle();
}

Future<void> leaveParents(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
}

void main() {
  late ContentPack pack;
  setUpAll(() async => pack = await loadDemoPack());

  testWidgets('a parent sets a PIN and the gate then asks for it', (
    tester,
  ) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
    await h.pumpApp(tester);
    await passGate(tester);
    await tester.scrollUntilVisible(
      byKey('pin-set'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(byKey('pin-set'));
    await tester.pumpAndSettle();
    expect(find.text(S.pinNone), findsOneWidget);

    await tester.tap(byKey('pin-set'));
    await tester.pumpAndSettle();
    await tester.enterText(byKey('pin-new'), '12');
    await tester.tap(byKey('pin-save'));
    await tester.pump();
    expect(find.text(S.pinInvalid), findsOneWidget);
    await tester.enterText(byKey('pin-new'), '2468');
    await tester.enterText(byKey('pin-repeat'), '2469');
    await tester.tap(byKey('pin-save'));
    await tester.pump();
    expect(find.text(S.pinMismatch), findsOneWidget);
    await tester.enterText(byKey('pin-repeat'), '2468');
    await tester.tap(byKey('pin-save'));
    await tester.pumpAndSettle();
    expect(find.text(S.pinIsSet), findsOneWidget);
    expect(await h.settings.get('parent_pin_hash'), isNotNull);
    expect(await h.settings.get('parent_pin_hash'), isNot(contains('2468')));

    await leaveParents(tester);
    await openParents(tester);
    expect(byKey('pin-field'), findsOneWidget);
    expect(
      byKey('gate-question'),
      findsNothing,
      reason: 'the arithmetic gate is replaced',
    );
  });

  testWidgets('wrong PIN, lockout, then the right PIN after the wait', (
    tester,
  ) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
    await h.services.parentPin.setPin('2468');
    await h.pumpApp(tester);
    await openParents(tester);

    await enterPin(tester, '1111');
    expect(find.text(S.pinWrong(4)), findsOneWidget);
    expect(find.text(S.progressTitle), findsNothing);
    for (var i = 0; i < 4; i++) {
      await enterPin(tester, '1111');
    }
    expect(find.textContaining('Hãy chờ'), findsOneWidget);
    await enterPin(tester, '2468');
    expect(
      find.text(S.progressTitle),
      findsNothing,
      reason: 'locked even for the right PIN',
    );

    h.advance(const Duration(seconds: 40));
    await enterPin(tester, '2468');
    expect(find.text(S.progressTitle), findsOneWidget);
  });

  testWidgets('the PIN can be removed from inside the parent area', (
    tester,
  ) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
    await h.services.parentPin.setPin('2468');
    await h.pumpApp(tester);
    await openParents(tester);
    await enterPin(tester, '2468');
    await tester.scrollUntilVisible(
      byKey('pin-remove'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(byKey('pin-remove'));
    await tester.pumpAndSettle();
    await tester.tap(byKey('pin-remove'));
    await tester.pumpAndSettle();
    expect(find.text(S.pinNone), findsOneWidget);
    expect(await h.services.parentPin.isSet(), isFalse);
  });

  testWidgets('forgetting the PIN erases the learner data, then the PIN', (
    tester,
  ) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
    final id = h.state.learner!.id;
    await h.services.progressService.completeLesson(
      id,
      'lesson.01',
      LearningMode.grade1,
    );
    final path = await h.files.newPath(id, 'r1');
    await h.recordings.add(
      RecordingMeta(
        id: 'r1',
        learnerId: id,
        readingId: 'read.l1',
        path: path,
        createdAt: h.now(),
      ),
    );
    await h.services.parentPin.setPin('2468');
    await h.pumpApp(tester);
    await openParents(tester);

    await tester.tap(byKey('pin-forgot'));
    await tester.pumpAndSettle();
    expect(find.text(S.pinForgotWarning), findsOneWidget);
    await tester.tap(byKey('confirm-forgot-pin'));
    await tester.pumpAndSettle();

    expect(find.text(S.chooseTitle), findsOneWidget);
    expect(await h.services.parentPin.isSet(), isFalse);
    expect(await h.progress.allLessonProgress(id), isEmpty);
    expect(await h.recordings.forLearner(id), isEmpty);
    expect(h.files.files, isEmpty);
  });

  testWidgets('cancelling the forgot-PIN dialog changes nothing', (
    tester,
  ) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
    await h.services.parentPin.setPin('2468');
    await h.pumpApp(tester);
    await openParents(tester);
    await tester.tap(byKey('pin-forgot'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.cancel));
    await tester.pumpAndSettle();
    expect(await h.services.parentPin.isSet(), isTrue);
    expect(h.state.learner, isNotNull);
  });
}
