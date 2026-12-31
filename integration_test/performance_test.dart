import 'dart:io';
import 'dart:ui';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:learning_core/learning_core.dart';
import 'package:vietnamese_learning/app/app.dart';
import 'package:vietnamese_learning/app/asset_content_source.dart';
import 'package:vietnamese_learning/app/bootstrap.dart';
import 'package:vietnamese_learning/app/recording_files.dart';
import 'package:vietnamese_learning/data/app_database.dart';

import '../test/support/fakes.dart';

/// Collects frame timings while the busiest screens run (spelling animation,
/// ink drawing) and prints a summary. Run:
///   flutter test integration_test/performance_test.dart -d windows
///
/// Numbers from a debug build on a desktop are only a regression guard, not a
/// statement about low-end Android devices. Thresholds are deliberately loose.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('animation and ink drawing keep frame times reasonable', (
    tester,
  ) async {
    final dir = await Directory.systemTemp.createTemp('vl_perf');
    final boot = Stopwatch()..start();
    final pack = await ContentPack.load(AssetContentSource(demoPackAssetRoot));
    final state = await buildAppState(
      db: AppDatabase(NativeDatabase(File('${dir.path}/app.sqlite'))),
      pack: pack,
      voice: FakeAudioPlayer(),
      sfx: FakeAudioPlayer(),
      tts: FakeTts(),
      recorder: FakeRecorder(),
      recordingFiles: DiskRecordingFiles(() async => dir.path),
    );
    boot.stop();
    // ignore: avoid_print
    print(
      'PERF bootstrap (pack load + database open + state load): ${boot.elapsedMilliseconds} ms',
    );
    expect(boot.elapsedMilliseconds, lessThan(3000));
    await state.chooseMode(LearningMode.grade1);
    await tester.pumpWidget(VietnameseLearningApp(state: state));
    await tester.pumpAndSettle();

    final timings = <FrameTiming>[];
    void collect(List<FrameTiming> t) => timings.addAll(t);
    tester.binding.addTimingsCallback(collect);

    await tester.tap(find.byKey(const ValueKey('lesson-card-lesson.01')));
    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byKey(const ValueKey('lesson-next')));
      await tester.pumpAndSettle();
    }
    // Run the whole spelling animation (about 9 s of timeline).
    await tester.tap(find.byKey(const ValueKey('play-pause')));
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }

    tester.binding.removeTimingsCallback(collect);

    expect(timings, isNotEmpty);
    double ms(Duration d) => d.inMicroseconds / 1000;
    final build = timings.map((t) => ms(t.buildDuration)).toList()..sort();
    final raster = timings.map((t) => ms(t.rasterDuration)).toList()..sort();
    double pct(List<double> v, double p) => v[((v.length - 1) * p).round()];
    // ignore: avoid_print
    print(
      'PERF frames=${timings.length} '
      'build avg=${(build.reduce((a, b) => a + b) / build.length).toStringAsFixed(2)}ms '
      'p90=${pct(build, 0.9).toStringAsFixed(2)}ms p99=${pct(build, 0.99).toStringAsFixed(2)}ms | '
      'raster avg=${(raster.reduce((a, b) => a + b) / raster.length).toStringAsFixed(2)}ms '
      'p90=${pct(raster, 0.9).toStringAsFixed(2)}ms p99=${pct(raster, 0.99).toStringAsFixed(2)}ms',
    );
    expect(
      pct(build, 0.9),
      lessThan(50),
      reason: 'build p90 regression guard (debug build)',
    );
    expect(
      pct(raster, 0.9),
      lessThan(50),
      reason: 'raster p90 regression guard (debug build)',
    );
  });
}
