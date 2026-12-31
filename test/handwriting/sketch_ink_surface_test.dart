import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_core/learning_core.dart';
import 'package:vietnamese_learning/handwriting/sketch_ink_surface.dart';
import 'package:vietnamese_learning/ui/theme.dart';

import '../support/harness.dart';
import '../support/ui_helpers.dart';

void main() {
  late ContentPack pack;
  setUpAll(() async => pack = await loadDemoPack());

  Future<SketchInkSurface> pumpSurface(
    WidgetTester tester, {
    List<List<(double, double)>> guide = const [],
  }) async {
    tester.view.physicalSize = const Size(900, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final surface = SketchInkSurface();
    addTearDown(surface.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 560,
              child: Builder(
                builder: (c) => surface.buildCanvas(c, guide: guide),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return surface;
  }

  testWidgets('a finger stroke becomes one normalised InkStroke', (
    tester,
  ) async {
    final surface = await pumpSurface(tester);
    expect(surface.controller.strokes, isEmpty);
    await drawOnInk(tester, [(0.2, 0.2), (0.4, 0.4), (0.6, 0.4), (0.8, 0.2)]);
    final strokes = surface.controller.strokes;
    expect(strokes, hasLength(1));
    final pts = strokes.single.points;
    expect(pts.length, greaterThanOrEqualTo(4));
    expect(pts.first.x, closeTo(0.2, 0.04));
    expect(pts.first.y, closeTo(0.2, 0.04));
    expect(pts.last.x, closeTo(0.8, 0.04));
    expect(
      pts.every((p) => p.x >= 0 && p.x <= 1 && p.y >= 0 && p.y <= 1),
      isTrue,
    );
  });

  testWidgets('mouse and stylus input are captured too', (tester) async {
    final surface = await pumpSurface(tester);
    await drawOnInk(tester, [
      (0.1, 0.5),
      (0.5, 0.5),
      (0.9, 0.5),
    ], kind: PointerDeviceKind.mouse);
    await drawOnInk(tester, [
      (0.5, 0.1),
      (0.5, 0.5),
      (0.5, 0.9),
    ], kind: PointerDeviceKind.stylus);
    expect(surface.controller.strokes, hasLength(2));
  });

  testWidgets('undo removes the last stroke, clear removes all', (
    tester,
  ) async {
    final surface = await pumpSurface(tester);
    await drawOnInk(tester, [(0.1, 0.1), (0.3, 0.3), (0.5, 0.2)]);
    await drawOnInk(tester, [(0.6, 0.6), (0.8, 0.8), (0.9, 0.7)]);
    expect(surface.controller.strokes, hasLength(2));
    expect(surface.controller.canUndo, isTrue);
    surface.controller.undo();
    await tester.pump();
    expect(surface.controller.strokes, hasLength(1));
    expect(
      surface.controller.strokes.single.points.first.x,
      closeTo(0.1, 0.04),
      reason: 'the first stroke is the one left',
    );
    surface.controller.clear();
    await tester.pump();
    expect(surface.controller.strokes, isEmpty);
    expect(surface.controller.isEmpty, isTrue);
    // A new stroke after clearing works.
    await drawOnInk(tester, [(0.2, 0.8), (0.5, 0.5), (0.8, 0.8)]);
    expect(surface.controller.strokes, hasLength(1));
  });

  testWidgets('tracing the guide through Sketch passes the trace check', (
    tester,
  ) async {
    final guide = pack.exercises['ex.l1.trace-c']!.guide;
    final surface = await pumpSurface(tester, guide: guide);
    await drawOnInk(tester, guide.first);
    final result = const TraceAssessor().assess(
      guide,
      surface.controller.strokes,
    );
    expect(
      result.passed,
      isTrue,
      reason: 'coverage ${result.coverage}, precision ${result.precision}',
    );
  });

  testWidgets(
    'the handwriting exercise works with the Sketch engine selected',
    (tester) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.preschool);
      await h.state.setInkEngine('sketch');
      expect(await h.settings.get('ink_engine'), 'sketch');
      await pumpExercise(tester, h, 'ex.l1.trace-c');
      expect(find.byKey(const ValueKey('sketch-canvas')), findsOneWidget);
      await drawOnInk(tester, pack.exercises['ex.l1.trace-c']!.guide.first);
      await tester.tap(byKey('ink-check'));
      await tester.pump();
      expect(byKey('exercise-next'), findsOneWidget);
      expect((await allAttempts(h)).single.correct, isTrue);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'the engine choice is remembered and unknown engines are ignored',
    (tester) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.preschool);
      await h.state.setInkEngine('sketch');
      await h.state.setInkEngine('does-not-exist');
      expect(h.state.inkEngine, 'sketch');
      final restarted = await h.restart();
      expect(restarted.inkEngine, 'sketch');
      await h.state.setInkEngine('basic');
      expect(h.services.createInkSurface(), isNot(isA<SketchInkSurface>()));
    },
  );
}
