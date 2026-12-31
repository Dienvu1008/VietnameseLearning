import 'package:flutter_test/flutter_test.dart';
import 'package:learning_core/learning_core.dart';
import 'package:vietnamese_learning/app/launcher.dart';
import 'package:vietnamese_learning/ui/strings.dart';

import '../support/harness.dart';

void main() {
  late ContentPack pack;
  setUpAll(() async => pack = await loadDemoPack());

  testWidgets(
    'the splash is on screen at once and the app replaces it when ready',
    (tester) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      final gate = Future<void>.delayed(const Duration(milliseconds: 300));
      await tester.pumpWidget(
        AppLauncher(
          bootstrap: () async {
            await gate;
            return h.state;
          },
        ),
      );
      expect(byKey('splash-title'), findsOneWidget);
      expect(find.text(S.grade1Title), findsNothing);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(byKey('splash-title'), findsNothing);
      expect(find.text(S.grade1Title), findsOneWidget);
    },
  );

  testWidgets(
    'a failed start shows a friendly message (no raw error) and can retry',
    (tester) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      var attempts = 0;
      await tester.pumpWidget(
        AppLauncher(
          bootstrap: () async {
            attempts++;
            if (attempts == 1)
              throw StateError('database is locked: secret internal detail');
            return h.state;
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(S.loadError), findsOneWidget);
      expect(find.textContaining('secret internal detail'), findsNothing);
      await tester.tap(byKey('load-retry'));
      await tester.pumpAndSettle();
      expect(find.text(S.grade1Title), findsOneWidget);
      expect(attempts, 2);
    },
  );
}
