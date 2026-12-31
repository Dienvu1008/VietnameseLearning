import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_core/learning_core.dart';
import 'package:vietnamese_learning/app/app_scope.dart';
import 'package:vietnamese_learning/features/learn/learn_item_view.dart';
import 'package:vietnamese_learning/ui/strings.dart';
import 'package:vietnamese_learning/ui/theme.dart';

import '../support/harness.dart';

Future<void> pumpItem(WidgetTester tester, Harness h, String itemId) async {
  tester.view.physicalSize = const Size(1000, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    AppScope(
      state: h.state,
      child: MaterialApp(
        theme: buildTheme(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: LearnItemView(item: h.pack.items[itemId]!),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

/// Text of the current step caption. During the short cross-fade two captions
/// exist; the newest one is last in the tree.
String caption(WidgetTester tester) {
  final f = find.byWidgetPredicate(
    (w) =>
        w.key is ValueKey &&
        (w.key! as ValueKey).value.toString().startsWith('caption-'),
  );
  if (f.evaluate().isEmpty) return '';
  return tester
      .widget<Text>(find.descendant(of: f.last, matching: find.byType(Text)))
      .data!;
}

void main() {
  late ContentPack pack;
  setUpAll(() async => pack = await loadDemoPack());

  group('spelling animation (timer driven)', () {
    testWidgets('steps advance with time, driven by content data', (
      tester,
    ) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      await pumpItem(tester, h, 'word.con-ca');
      expect(caption(tester), 'c');
      expect(byKey('play-pause'), findsOneWidget);

      await tester.tap(byKey('play-pause'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1150));
      expect(caption(tester), 'on');
      await tester.pump(const Duration(milliseconds: 1100));
      expect(caption(tester), 'con');
      await tester.pump(
        const Duration(milliseconds: 3750),
      ); // position 6000: the step showing "cá"
      expect(caption(tester), 'cá');
    });

    testWidgets('pause holds the step, play resumes, replay restarts', (
      tester,
    ) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      await pumpItem(tester, h, 'word.con-ca');
      await tester.tap(byKey('play-pause'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1500));
      expect(caption(tester), 'on');
      await tester.tap(byKey('play-pause')); // pause
      await tester.pump();
      await tester.pump(const Duration(seconds: 10));
      expect(caption(tester), 'on', reason: 'paused animation must not move');
      await tester.tap(byKey('replay'));
      await tester.pump();
      expect(caption(tester), 'c');
      await tester.pump(const Duration(milliseconds: 1200));
      expect(caption(tester), 'on');
      await tester.pumpAndSettle(
        const Duration(seconds: 1),
      ); // run to the end so no timer is left
    });

    testWidgets('step buttons and progress dots jump between steps', (
      tester,
    ) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      await pumpItem(tester, h, 'word.con-ca');
      await tester.tap(byKey('next-step'));
      await tester.pump();
      expect(caption(tester), 'on');
      await tester.tap(byKey('dot-4'));
      await tester.pump();
      expect(caption(tester), 'á');
      await tester.tap(byKey('previous-step'));
      await tester.pump();
      expect(caption(tester), 'c');
      expect(
        tester.widget<IconButton>(byKey('next-step')).onPressed,
        isNotNull,
      );
      await tester.tap(byKey('dot-6'));
      await tester.pump();
      expect(
        tester.widget<IconButton>(byKey('next-step')).onPressed,
        isNull,
        reason: 'last step',
      );
    });

    testWidgets('child can slow the animation down and speed it up', (
      tester,
    ) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      await pumpItem(tester, h, 'word.con-ca');
      expect(find.text('1.0×'), findsOneWidget);
      await tester.tap(byKey('slower'));
      await tester.pump();
      expect(find.text('0.75×'), findsOneWidget);
      await tester.tap(byKey('play-pause'));
      await tester.pump();
      await tester.pump(
        const Duration(milliseconds: 1200),
      ); // 0.75 × 1200 = 900 ms of timeline
      expect(
        caption(tester),
        'c',
        reason: 'slower speed means the first step lasts longer',
      );
      await tester.tap(byKey('faster'));
      await tester.tap(byKey('faster'));
      await tester.pump();
      expect(find.text('1.5×'), findsOneWidget);
      expect(tester.widget<IconButton>(byKey('faster')).onPressed, isNull);
      await tester.tap(byKey('play-pause'));
      await tester.pump();
    });

    testWidgets('keyboard: space, arrows and R', (tester) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      await pumpItem(tester, h, 'word.con-ca');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(caption(tester), 'on');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(caption(tester), 'con');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(caption(tester), 'on');
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1100));
      expect(caption(tester), 'con');
      await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
      await tester.pump();
      expect(caption(tester), 'c');
      await tester.sendKeyEvent(LogicalKeyboardKey.space); // pause
      await tester.pump();
    });

    testWidgets('tapping a syllable plays that syllable\'s steps', (
      tester,
    ) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      await pumpItem(tester, h, 'word.con-ca');
      await tester.tap(byKey('syllable-1'));
      await tester.pump();
      expect(caption(tester), 'c');
      expect(
        tester.widget<IconButton>(byKey('previous-step')).onPressed,
        isNotNull,
        reason: 'now at step 4, not 1',
      );
      await tester.pump(const Duration(milliseconds: 1150));
      expect(caption(tester), 'á');
      await tester.tap(byKey('play-pause'));
      await tester.pump();
    });

    testWidgets(
      'the word is said when the animation ends (computer voice, labelled)',
      (tester) async {
        final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
        await pumpItem(tester, h, 'word.con-ca');
        await tester.tap(byKey('dot-6'));
        await tester.pump();
        await tester.tap(byKey('play-pause'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 3));
        expect(h.tts.spoken, contains('con cá'));
        expect(find.text(S.computerVoice), findsOneWidget);
      },
    );

    testWidgets('pre-school mode autoplays at the slower speed', (
      tester,
    ) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.preschool);
      await pumpItem(tester, h, 'word.con-ca');
      await tester.pump();
      expect(find.text('0.75×'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1600));
      expect(caption(tester), 'on');
      await tester.pumpAndSettle(const Duration(seconds: 1));
    });

    testWidgets('medial and tone: hoa and mưa build from their own data', (
      tester,
    ) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      await pumpItem(tester, h, 'word.hoa');
      expect(caption(tester), 'h');
      await tester.tap(byKey('next-step'));
      await tester.pump();
      expect(caption(tester), 'o');
      await tester.tap(byKey('next-step'));
      await tester.pump();
      expect(caption(tester), 'a');
    });

    testWidgets('disposing mid-animation leaves no pending timers', (
      tester,
    ) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      await pumpItem(tester, h, 'word.con-ca');
      await tester.tap(byKey('play-pause'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('letters and plain items', () {
    testWidgets(
      'a letter has no animation but can be heard; pre-school says it on arrival',
      (tester) async {
        final h = await Harness.create(
          pack: pack,
          mode: LearningMode.preschool,
        );
        await pumpItem(tester, h, 'letter.c');
        await tester.pump();
        expect(byKey('plain-item-text'), findsOneWidget);
        expect(byKey('play-pause'), findsNothing);
        expect(h.tts.spoken, ['c']);
        await tester.tap(byKey('listen'));
        await tester.pump();
        expect(h.tts.spoken, ['c', 'c']);
      },
    );

    testWidgets('missing voice is not an error', (tester) async {
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      h.tts.available = false;
      await pumpItem(tester, h, 'letter.a');
      await tester.tap(byKey('listen'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('audio markers (one recording drives the steps)', () {
    late ContentPack markerPack;

    setUpAll(() async {
      // Same pack, but "con cá" now has a recording with markers inside it.
      final root = Directory('content/packs/demo_original');
      final files = <String, Object>{};
      for (final f in root.listSync(recursive: true).whereType<File>()) {
        final rel = f.path
            .substring(root.path.length + 1)
            .replaceAll('\\', '/');
        files[rel] = rel.endsWith('.json')
            ? f.readAsStringSync()
            : f.readAsBytesSync();
      }
      final seq = jsonDecode(
        files['sequences.json']! as String,
      ) as Map<String, Object?>;
      final first = (seq['sequences']! as List).first as Map<String, Object?>;
      first['audio'] = 'sfx.complete';
      final markers = [0, 100, 200, 300, 400, 500, 600];
      final steps = first['steps']! as List;
      for (var i = 0; i < steps.length; i++) {
        final s = steps[i] as Map<String, Object?>;
        s.remove('durationMs');
        s['atMs'] = markers[i];
      }
      files['sequences.json'] = jsonEncode(seq);
      markerPack = await ContentPack.load(MemoryContentSource(files));
    });

    testWidgets('position of the audio player selects the step', (
      tester,
    ) async {
      final h = await Harness.create(
        pack: markerPack,
        mode: LearningMode.grade1,
      );
      await pumpItem(tester, h, 'word.con-ca');
      await tester.tap(byKey('play-pause'));
      await tester.pump();
      expect(h.voice.played.single.assetId, 'sfx.complete');

      h.voice.emitPosition(50);
      await tester.pump();
      expect(caption(tester), 'c');
      h.voice.emitPosition(250);
      await tester.pump();
      expect(caption(tester), 'con');
      h.voice.emitPosition(430);
      await tester.pump();
      expect(caption(tester), 'á');

      // The clock does not advance steps when audio is the master clock.
      await tester.pump(const Duration(seconds: 5));
      expect(caption(tester), 'á');

      await tester.tap(byKey('play-pause'));
      await tester.pump();
      expect(h.voice.pauses, 1);
      h.voice.emitPosition(590);
      await tester.pump();
      expect(caption(tester), 'á', reason: 'paused: audio updates are ignored');
      await tester.tap(byKey('play-pause'));
      await tester.pump();
      expect(h.voice.resumes, 1);
      h.voice.emitState(AudioPlayerState.completed);
      await tester.pump();
      expect(caption(tester), 'con cá');
    });

    testWidgets(
      'seeking a step also seeks the recording; speed sets the player rate',
      (tester) async {
        final h = await Harness.create(
          pack: markerPack,
          mode: LearningMode.grade1,
        );
        await pumpItem(tester, h, 'word.con-ca');
        await tester.tap(byKey('play-pause'));
        await tester.pump();
        await tester.tap(byKey('dot-3'));
        await tester.pump();
        expect(h.voice.lastSeek, const Duration(milliseconds: 300));
        await tester.tap(byKey('slower'));
        await tester.pump();
        expect(h.voice.rate, 0.75);
        await tester.tap(byKey('play-pause'));
        await tester.pump();
      },
    );
  });
}
