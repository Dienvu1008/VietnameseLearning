import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_core/learning_core.dart';
import 'package:vietnamese_learning/ui/strings.dart';

import '../support/harness.dart';

void main() {
  late ContentPack pack;
  setUpAll(() async => pack = await loadDemoPack());
  testWidgets('first launch shows mode selection and remembers the choice', (
    tester,
  ) async {
    final h = await Harness.create(pack: pack);
    await h.pumpApp(tester);

    expect(find.text(S.chooseTitle), findsOneWidget);
    expect(byKey('mode-preschool'), findsOneWidget);
    expect(byKey('mode-grade1'), findsOneWidget);

    await tester.tap(byKey('mode-grade1'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('mode-title')), findsOneWidget);
    expect(find.text(S.grade1Title), findsOneWidget);
    expect(h.state.mode, LearningMode.grade1);
    expect((await h.learners.all()), hasLength(1));
  });

  testWidgets('Pre-school mode shows lessons of the pack', (tester) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.preschool);
    await h.pumpApp(tester);
    expect(find.text(S.preschoolTitle), findsOneWidget);
    for (final l in h.pack.lessonsFor(LearningMode.preschool)) {
      expect(byKey('lesson-card-${l.id}'), findsOneWidget);
    }
    expect(find.text('Con cá'), findsOneWidget);
  });

  testWidgets('changing mode keeps the learner and switches the lesson list', (
    tester,
  ) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.preschool);
    await h.pumpApp(tester);
    await tester.tap(byKey('change-mode'));
    await tester.pumpAndSettle();
    await tester.tap(byKey('mode-grade1'));
    await tester.pumpAndSettle();
    expect(find.text(S.grade1Title), findsOneWidget);
    expect(await h.learners.all(), hasLength(1));
    expect(h.state.mode, LearningMode.grade1);
  });

  testWidgets('the saved mode is restored after a restart', (tester) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
    final restarted = await h.restart();
    expect(restarted.mode, LearningMode.grade1);
    expect(restarted.learner!.id, h.state.learner!.id);
  });

  testWidgets('layout works on a phone-sized and a desktop-sized window', (
    tester,
  ) async {
    final h = await Harness.create(pack: pack, mode: LearningMode.preschool);
    await h.pumpApp(tester, size: const Size(360, 740));
    expect(tester.takeException(), isNull);
    expect(byKey('lesson-card-lesson.01'), findsOneWidget);
    await h.pumpApp(tester, size: const Size(1600, 900));
    expect(tester.takeException(), isNull);
  });
}
