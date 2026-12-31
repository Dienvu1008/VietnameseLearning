import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vietnamese_learning/handwriting/basic_ink_surface.dart';
import 'package:vietnamese_learning/handwriting/ink_surface.dart';
import 'package:vietnamese_learning/handwriting/sketch_ink_surface.dart';
import 'package:vietnamese_learning/ui/theme.dart';

import '../support/ui_helpers.dart';

/// Pointer-lifecycle regressions that both writing surfaces must satisfy.
/// Real touch and stylus hardware is not covered; these use simulated events.
void main() {
  final factories = <String, InkSurface Function()>{
    'basic': BasicInkSurface.new,
    'sketch': SketchInkSurface.new,
  };

  for (final entry in factories.entries) {
    group('${entry.key} canvas', () {
      Future<InkSurface> pump(WidgetTester tester) async {
        tester.view.physicalSize = const Size(900, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        final surface = entry.value();
        addTearDown(surface.dispose);
        await tester.pumpWidget(
          MaterialApp(
            theme: buildTheme(),
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 560,
                  child: Builder(builder: (c) => surface.buildCanvas(c)),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        return surface;
      }

      Rect canvasRect(WidgetTester tester) {
        final basic = find.byKey(const ValueKey('ink-paint'));
        final f = basic.evaluate().isNotEmpty
            ? basic
            : find.byKey(const ValueKey('sketch-canvas'));
        return tester.getRect(f);
      }

      Offset at(Rect r, double x, double y) =>
          Offset(r.left + x * r.width, r.top + y * r.height);

      testWidgets(
        'a cancelled gesture ends cleanly and the next stroke works',
        (tester) async {
          final s = await pump(tester);
          final r = canvasRect(tester);
          final g = await tester.startGesture(at(r, 0.2, 0.2));
          await g.moveTo(at(r, 0.4, 0.4));
          await g.moveTo(at(r, 0.6, 0.4));
          await g.cancel();
          await tester.pump();
          final afterCancel = s.controller.strokes.length;
          expect(afterCancel, lessThanOrEqualTo(1));
          await drawOnInk(tester, [(0.2, 0.8), (0.5, 0.5), (0.8, 0.8)]);
          expect(s.controller.strokes.length, afterCancel + 1);
        },
      );

      testWidgets('a second finger does not add a stroke while one is down', (
        tester,
      ) async {
        final s = await pump(tester);
        final r = canvasRect(tester);
        final first = await tester.startGesture(at(r, 0.2, 0.2), pointer: 1);
        await first.moveTo(at(r, 0.4, 0.4));
        final second = await tester.startGesture(at(r, 0.8, 0.8), pointer: 2);
        await second.moveTo(at(r, 0.9, 0.9));
        await second.up();
        await first.moveTo(at(r, 0.6, 0.4));
        await first.up();
        await tester.pump();
        expect(s.controller.strokes, hasLength(1));
        final xs = s.controller.strokes.single.points.map((p) => p.x);
        expect(
          xs.every((x) => x < 0.75),
          isTrue,
          reason: 'the second finger must not leak into the stroke',
        );
      });

      testWidgets(
        'undo and clear with nothing drawn do nothing and do not throw',
        (tester) async {
          final s = await pump(tester);
          expect(s.controller.canUndo, isFalse);
          s.controller.undo();
          s.controller.clear();
          await tester.pump();
          expect(s.controller.strokes, isEmpty);
          expect(s.controller.isEmpty, isTrue);
        },
      );

      testWidgets('drawing outside the frame is clamped to 0..1', (
        tester,
      ) async {
        final s = await pump(tester);
        final r = canvasRect(tester);
        final g = await tester.startGesture(at(r, 0.5, 0.5));
        await g.moveTo(at(r, 1.4, 0.5));
        await g.moveTo(at(r, 1.4, -0.3));
        await g.up();
        await tester.pump();
        for (final st in s.controller.strokes) {
          for (final p in st.points) {
            expect(p.x, inInclusiveRange(0, 1));
            expect(p.y, inInclusiveRange(0, 1));
          }
        }
      });

      testWidgets('a long stroke records time stamps that never go backwards', (
        tester,
      ) async {
        final s = await pump(tester);
        final pts = [for (var i = 0; i < 30; i++) (0.1 + i * 0.027, 0.5)];
        await drawOnInk(tester, pts);
        final ts = s.controller.strokes.single.points.map((p) => p.t).toList();
        for (var i = 1; i < ts.length; i++) {
          expect(ts[i], greaterThanOrEqualTo(ts[i - 1]));
        }
      });
    });
  }

  group('basic canvas specifics', () {
    testWidgets('a secondary mouse button does not draw', (tester) async {
      final surface = BasicInkSurface();
      addTearDown(surface.dispose);
      tester.view.physicalSize = const Size(900, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(),
          home: Scaffold(
            body: SizedBox(
              width: 500,
              height: 500,
              child: Builder(builder: (c) => surface.buildCanvas(c)),
            ),
          ),
        ),
      );
      final r = tester.getRect(find.byKey(const ValueKey('ink-paint')));
      final g = await tester.startGesture(
        r.center,
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await g.moveTo(r.center + const Offset(40, 40));
      await g.up();
      await tester.pump();
      expect(surface.controller.strokes, isEmpty);
    });

    testWidgets('a tap leaves a dot and counts as a stroke', (tester) async {
      final surface = BasicInkSurface();
      addTearDown(surface.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(),
          home: Scaffold(
            body: SizedBox(
              width: 500,
              height: 500,
              child: Builder(builder: (c) => surface.buildCanvas(c)),
            ),
          ),
        ),
      );
      await tester.tapAt(
        tester.getCenter(find.byKey(const ValueKey('ink-paint'))),
      );
      await tester.pump();
      expect(surface.controller.strokes, hasLength(1));
    });
  });
}
