import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_core/learning_core.dart';
import 'package:vietnamese_learning/app/app_scope.dart';
import 'package:vietnamese_learning/features/exercises/exercise_view.dart';
import 'package:vietnamese_learning/features/reading/reading_view.dart';
import 'package:vietnamese_learning/ui/theme.dart';

import 'harness.dart';

/// Pumps a single exercise inside the real app scope and theme.
Future<void> pumpExercise(
  WidgetTester tester,
  Harness h,
  String exerciseId, {
  VoidCallback? onDone,
  String? lessonId = 'lesson.01',
  Size size = const Size(1000, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    AppScope(
      state: h.state,
      child: MaterialApp(
        theme: buildTheme(),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: ExerciseView(
              def: h.pack.exercises[exerciseId]!,
              lessonId: lessonId,
              onDone: onDone ?? () {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> pumpReading(
  WidgetTester tester,
  Harness h,
  String readingId, {
  VoidCallback? onDone,
  String? lessonId = 'lesson.01',
}) async {
  tester.view.physicalSize = const Size(1000, 1100);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    AppScope(
      state: h.state,
      child: MaterialApp(
        theme: buildTheme(),
        home: Scaffold(
          body: ReadingView(
            reading: h.pack.readings[readingId]!,
            lessonId: lessonId,
            onDone: onDone ?? () {},
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

/// Draws [points] (normalised 0..1) on the writing area using [kind] as input device.
Future<void> drawOnInk(
  WidgetTester tester,
  List<(double, double)> points, {
  PointerDeviceKind kind = PointerDeviceKind.touch,
}) async {
  final basic = find.byKey(const ValueKey('ink-paint'));
  final canvas = basic.evaluate().isNotEmpty
      ? basic
      : find.byKey(const ValueKey('sketch-canvas'));
  final rect = tester.getRect(canvas);
  Offset at((double, double) p) =>
      Offset(rect.left + p.$1 * rect.width, rect.top + p.$2 * rect.height);
  final gesture = await tester.startGesture(
    at(points.first),
    kind: kind,
    buttons: kind == PointerDeviceKind.mouse ? kPrimaryMouseButton : 0,
  );
  for (final p in points.skip(1)) {
    await gesture.moveTo(at(p));
  }
  await gesture.up();
  await tester.pump();
}

Future<List<Attempt>> allAttempts(Harness h) =>
    h.progress.attempts(h.state.learner!.id);
