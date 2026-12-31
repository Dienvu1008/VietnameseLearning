import 'package:learning_core/learning_core.dart';
import 'package:phonics_engine/phonics_engine.dart';
import 'package:test/test.dart';

SequenceDef def(List<StepDef> steps,
        {String? audio, StepAppearance a = StepAppearance.reveal}) =>
    SequenceDef(
        id: 'seq.t',
        itemId: 'word.t',
        appearance: a,
        steps: steps,
        audio: audio);

StepDef step(String id, SyllablePart part,
        {int syllable = 0, int? ms, int? at, AudioClipRef? audio}) =>
    StepDef(
      id: id,
      targets: [SpanTarget(syllable: syllable, part: part)],
      durationMs: ms,
      atMs: at,
      audio: audio,
    );

void main() {
  final word = parseWord('con cá').word!;

  group('buildTimeline', () {
    test('lays steps out one after another', () {
      final t = buildTimeline(
        def([
          step('a', SyllablePart.onset, ms: 500),
          step('b', SyllablePart.rhyme, ms: 700)
        ]),
        word,
      );
      expect(t.steps[0].startMs, 0);
      expect(t.steps[1].startMs, 500);
      expect(t.totalMs, 1200);
      expect(t.stepIndexAt(499), 0);
      expect(t.stepIndexAt(500), 1);
      expect(t.stepIndexAt(99999), 1);
    });

    test('uses default duration when none is given', () {
      final t = buildTimeline(def([step('a', SyllablePart.onset)]), word);
      expect(t.steps.single.durationMs, defaultStepDurationMs);
    });

    test('step with an audio clip lasts as long as the clip', () {
      final t = buildTimeline(
        def([
          step('a', SyllablePart.onset,
              audio:
                  const AudioClipRef(assetId: 'x', startMs: 100, endMs: 450)),
          step('b', SyllablePart.rhyme,
              audio: const AudioClipRef(assetId: 'y', startMs: 200)),
        ]),
        word,
        audioDurationOf: (id) => id == 'y' ? 1000 : null,
      );
      expect(t.steps[0].durationMs, 350);
      expect(t.steps[1].durationMs, 800);
    });

    test('markers inside one recording position the steps', () {
      final t = buildTimeline(
        def(
          [
            step('a', SyllablePart.onset, at: 0),
            step('b', SyllablePart.rhyme, at: 320),
            step('c', SyllablePart.syllable, at: 900)
          ],
          audio: 'rec',
        ),
        word,
      );
      expect(t.usesAudioMarkers, isTrue);
      expect(t.steps.map((s) => s.startMs), [0, 320, 900]);
      expect(t.steps[0].durationMs, 320);
      expect(t.stepIndexAt(321), 1);
    });

    test('rejects mixed or unordered markers', () {
      expect(
        () => buildTimeline(
            def([
              step('a', SyllablePart.onset, at: 0),
              step('b', SyllablePart.rhyme)
            ]),
            word),
        throwsA(isA<TimelineBuildException>()),
      );
      expect(
        () => buildTimeline(
            def([
              step('a', SyllablePart.onset, at: 500),
              step('b', SyllablePart.rhyme, at: 100)
            ]),
            word),
        throwsA(isA<TimelineBuildException>()),
      );
    });

    test('rejects missing syllable and empty steps', () {
      expect(
          () => buildTimeline(
              def([step('a', SyllablePart.onset, syllable: 4)]), word),
          throwsA(isA<TimelineBuildException>()));
      expect(() => buildTimeline(def([]), word),
          throwsA(isA<TimelineBuildException>()));
    });

    test('generator skips parts that do not exist', () {
      final ba = parseWord('ba').word!;
      final t = buildTimeline(
        const SequenceDef(
          id: 's',
          itemId: 'i',
          appearance: StepAppearance.reveal,
          generator: StepGenerator(parts: [
            SyllablePart.onset,
            SyllablePart.medial,
            SyllablePart.tone,
            SyllablePart.nucleus
          ]),
        ),
        ba,
      );
      // ba has no medial and no tone mark: onset, nucleus, whole word.
      expect(t.steps.map((s) => s.ranges.map((r) => r.slice('ba')).join()),
          ['b', 'a', 'ba']);
    });

    test('revealedRanges accumulate in reveal mode', () {
      final t = buildTimeline(
        def([
          step('a', SyllablePart.onset, ms: 100),
          step('b', SyllablePart.rhyme, ms: 100)
        ]),
        word,
      );
      expect(t.revealedRanges(0), [const TextRange(0, 1)]);
      expect(t.revealedRanges(150),
          [const TextRange(0, 1), const TextRange(1, 3)]);
    });
  });

  group('TimelineController', () {
    late Timeline timeline;
    late TimelineController c;
    final entered = <String>[];

    setUp(() {
      entered.clear();
      timeline = buildTimeline(
        def([
          step('a', SyllablePart.onset, ms: 1000),
          step('b', SyllablePart.rhyme, ms: 1000),
          step('c', SyllablePart.syllable, ms: 1000),
        ]),
        word,
      );
      c = TimelineController(timeline)
        ..addStepListener((s) => entered.add(s.id));
    });

    test('does not advance until played', () {
      c.tick(5000);
      expect(c.positionMs, 0);
      expect(c.state, PlaybackState.idle);
    });

    test('plays through steps and completes', () {
      c.play();
      expect(entered, ['a']);
      c.tick(1000);
      expect(c.stepIndex, 1);
      c.tick(1000);
      expect(c.stepIndex, 2);
      c.tick(1000);
      expect(c.state, PlaybackState.completed);
      expect(entered, ['a', 'b', 'c']);
    });

    test('a long frame does not skip step notifications', () {
      c.play();
      c.tick(2500);
      expect(entered, ['a', 'b', 'c']);
    });

    test('pause holds position and resume continues', () {
      c.play();
      c.tick(400);
      c.pause();
      c.tick(5000);
      expect(c.positionMs, 400);
      expect(c.state, PlaybackState.paused);
      c.play();
      c.tick(100);
      expect(c.positionMs, 500);
    });

    test('restart goes back to the first step and plays', () {
      c.play();
      c.tick(2500);
      c.restart();
      expect(c.positionMs, 0);
      expect(c.isPlaying, isTrue);
      expect(entered.last, 'a');
    });

    test('play after completion starts over', () {
      c.play();
      c.tick(9999);
      expect(c.state, PlaybackState.completed);
      c.play();
      expect(c.positionMs, 0);
      expect(c.isPlaying, isTrue);
    });

    test('speed scales elapsed time and is clamped', () {
      c.setSpeed(0.5);
      c.play();
      c.tick(1000);
      expect(c.positionMs, 500);
      c.setSpeed(10);
      expect(c.speed, TimelineController.maxSpeed);
      c.setSpeed(0);
      expect(c.speed, TimelineController.minSpeed);
    });

    test('seeking, next and previous', () {
      c.seekToStep(2);
      expect(c.stepIndex, 2);
      expect(c.state, PlaybackState.paused);
      c.previous();
      expect(c.stepIndex, 1,
          reason: 'at the very start of a step, previous goes back one step');
      c.previous();
      expect(c.stepIndex, 0);
      c.next();
      c.next();
      expect(c.stepIndex, 2, reason: 'next is clamped to the last step');
    });

    test('previous inside a step restarts that step', () {
      c.play();
      c.tick(1600);
      c.previous();
      expect(c.positionMs, 1000);
    });

    test('syncToAudio follows an external clock only while playing', () {
      c.syncToAudio(1500);
      expect(c.positionMs, 0);
      c.play();
      c.syncToAudio(1500);
      expect(c.stepIndex, 1);
      c.syncToAudio(2999);
      expect(c.stepIndex, 2);
      c.syncToAudio(3000);
      expect(c.state, PlaybackState.completed);
    });

    test('listeners get snapshots', () {
      final snaps = <TimelineSnapshot>[];
      c.addListener(snaps.add);
      c.play();
      c.tick(1000);
      c.pause();
      expect(snaps.last.state, PlaybackState.paused);
      expect(snaps.map((s) => s.stepIndex), containsAllInOrder([0, 1]));
    });
  });
}
