import 'dart:convert';

import 'package:learning_core/learning_core.dart';
import 'package:learning_core/learning_core_io.dart';
import 'package:phonics_engine/phonics_engine.dart';
import 'package:test/test.dart';

import 'support.dart';

Future<ValidationReport> validate(MemoryContentSource s,
        {ValidatorOptions options = const ValidatorOptions()}) =>
    validatePack(s, options: options);

bool hasError(ValidationReport r, String code) =>
    r.errors.any((e) => e.code == code);

void main() {
  group('demo pack', () {
    test('loads and has the expected shape', () async {
      final pack = await loadDemo();
      expect(pack.id, 'demo.original');
      expect(pack.lessons.map((l) => l.order), [1, 2, 3, 4]);
      expect(pack.manifest.curriculum.official, isFalse);
      expect(pack.lessonsFor(LearningMode.preschool), hasLength(4));
      expect(pack.lessonsFor(LearningMode.grade1), hasLength(4));
      expect(pack.manifest.sounds.keys,
          containsAll(['correct', 'tryAgain', 'complete', 'tap']));
    });

    test('passes validation with no errors', () async {
      final report = await validate(demoSource());
      expect(report.errors, isEmpty, reason: report.format());
    });

    test('covers every exercise type and both modes use the same items',
        () async {
      final pack = await loadDemo();
      final types = pack.exercises.values.map((e) => e.type).toSet();
      expect(types, ExerciseType.values.toSet());
      for (final l in pack.lessons) {
        final pre = l.modes[LearningMode.preschool]!;
        final g1 = l.modes[LearningMode.grade1]!;
        expect(
            pre.exercises.length, lessThanOrEqualTo(g1.exercises.length + 1));
        for (final id in [...pre.learnItems, ...g1.learnItems]) {
          expect(pack.items.containsKey(id), isTrue);
        }
      }
    });

    test('every word-like item parses and has a buildable timeline', () async {
      final pack = await loadDemo();
      for (final item
          in pack.items.values.where((i) => i.kind != ItemKind.letter)) {
        final word = pack.wordOf(item.id);
        expect(word, isNotNull, reason: item.id);
        final seq = pack.sequences[item.sequenceId];
        expect(seq, isNotNull, reason: '${item.id} has no sequence');
        final t = buildTimeline(seq!, word!);
        expect(t.steps, isNotEmpty);
        expect(t.text, item.text);
      }
    });

    test('CON CÁ sequence reveals sound by sound', () async {
      final pack = await loadDemo();
      final t = buildTimeline(
          pack.sequences['seq.con-ca']!, pack.wordOf('word.con-ca')!);
      expect(t.steps.map((s) => s.ranges.map((r) => r.slice(t.text)).join()),
          ['c', 'on', 'con', 'c', 'á', 'cá', 'con cá']);
      expect(t.appearance, StepAppearance.reveal);
    });
  });

  group('validator catches problems', () {
    test('unsupported schema version', () async {
      final r = await validate(
          mutated('manifest.json', (j) => j['schemaVersion'] = 99));
      expect(hasError(r, 'manifest.version'), isTrue);
    });

    test('missing file', () async {
      final files = readDemoPackFiles()..remove('exercises.json');
      final r = await validate(MemoryContentSource(files));
      expect(hasError(r, 'file.missing'), isTrue);
    });

    test('invalid JSON', () async {
      final files = readDemoPackFiles()..['exercises.json'] = '{ nope';
      final r = await validate(MemoryContentSource(files));
      expect(hasError(r, 'format'), isTrue);
    });

    test('duplicate ids', () async {
      final r = await validate(mutated('lexicon.json', (j) {
        final items = listAt(j, 'items');
        items.add(items.first);
      }));
      expect(hasError(r, 'id.duplicate'), isTrue);
    });

    test('invalid id format', () async {
      final r = await validate(mutated('lexicon.json', (j) {
        mapAt(listAt(j, 'items').first)['id'] = 'Letter A';
      }));
      expect(hasError(r, 'id.invalid'), isTrue);
    });

    test('missing asset file and checksum mismatch', () async {
      final files = readDemoPackFiles()..remove('audio/sfx_tap.wav');
      expect(
          hasError(await validate(MemoryContentSource(files)), 'asset.missing'),
          isTrue);

      final bad = readDemoPackFiles();
      bad['audio/sfx_tap.wav'] = utf8.encode('not the original bytes');
      expect(
          hasError(await validate(MemoryContentSource(bad)), 'asset.checksum'),
          isTrue);
      final skipped = await validate(MemoryContentSource(bad),
          options: const ValidatorOptions(verifyChecksums: false));
      expect(hasError(skipped, 'asset.checksum'), isFalse);
    });

    test('reference to undeclared asset', () async {
      final r = await validate(mutated('lexicon.json', (j) {
        mapAt(listAt(j, 'items').first)['audio'] = 'aud.nope';
      }));
      expect(hasError(r, 'ref.asset'), isTrue);
    });

    test('audio requirement is configurable', () async {
      final strict = await validate(demoSource(),
          options: const ValidatorOptions(requireAudio: true));
      expect(hasError(strict, 'item.audio'), isTrue);
      final lax = await validate(demoSource());
      expect(lax.warnings.any((w) => w.code == 'item.audio'), isTrue);
    });

    test('invalid syllable structure and tone rules', () async {
      final r = await validate(mutated('lexicon.json', (j) {
        mapAt(listAt(j, 'items')
            .firstWhere((i) => mapAt(i)['id'] == 'word.hoa'))['text'] = 'kcà t';
      }));
      expect(hasError(r, 'syllable.invalid'), isTrue);
      final tone = await validate(mutated('lexicon.json', (j) {
        mapAt(listAt(j, 'items').firstWhere((i) => mapAt(i)['id'] == 'syl.ca'))[
            'text'] = 'càt';
      }));
      expect(tone.errors.any((e) => e.message.contains('sắc or nặng')), isTrue);
    });

    test('decomposed Unicode is rejected', () async {
      final r = await validate(mutated('lexicon.json', (j) {
        mapAt(listAt(j, 'items')
                .firstWhere((i) => mapAt(i)['id'] == 'syl.ca-sac'))['text'] =
            'ca\u0301';
      }));
      expect(hasError(r, 'unicode'), isTrue);
    });

    test('bad letter item', () async {
      final r = await validate(mutated('lexicon.json', (j) {
        mapAt(listAt(j, 'items').first)['text'] = 'xyz';
      }));
      expect(hasError(r, 'item.letter'), isTrue);
    });

    test('sequence targets a missing syllable', () async {
      final r = await validate(mutated('sequences.json', (j) {
        final steps = listAt(mapAt(listAt(j, 'sequences').first), 'steps');
        mapAt((mapAt(steps.first)['targets']! as List).first)['syllable'] = 5;
      }));
      expect(hasError(r, 'sequence.build'), isTrue);
    });

    test('sequence needs steps or a generator, not both', () async {
      final none = await validate(mutated('sequences.json', (j) {
        final s = mapAt(listAt(j, 'sequences').first);
        s['steps'] = <Object?>[];
      }));
      expect(hasError(none, 'sequence.steps'), isTrue);
      final both = await validate(mutated('sequences.json', (j) {
        final s = mapAt(listAt(j, 'sequences').first);
        s['generate'] = {
          'parts': ['onset']
        };
      }));
      expect(hasError(both, 'sequence.steps'), isTrue);
    });

    test('step with non-positive duration and duplicate step ids', () async {
      final r = await validate(mutated('sequences.json', (j) {
        final steps = listAt(mapAt(listAt(j, 'sequences').first), 'steps');
        mapAt(steps[0])['durationMs'] = 0;
        mapAt(steps[1])['id'] = mapAt(steps[0])['id'];
      }));
      expect(hasError(r, 'sequence.duration'), isTrue);
      expect(hasError(r, 'sequence.stepId'), isTrue);
    });

    test('unknown syllable part is a format error', () async {
      final r = await validate(mutated('sequences.json', (j) {
        final steps = listAt(mapAt(listAt(j, 'sequences').first), 'steps');
        mapAt((mapAt(steps[0])['targets']! as List).first)['part'] = 'banana';
      }));
      expect(hasError(r, 'format'), isTrue);
    });

    test('exercise definitions', () async {
      Future<ValidationReport> run(
              String id, void Function(Map<String, Object?>) f) =>
          validate(mutated('exercises.json', (j) {
            f(mapAt(listAt(j, 'exercises')
                .firstWhere((e) => mapAt(e)['id'] == id)));
          }));
      expect(
          hasError(
              await run('ex.l1.choice-fish', (e) => e['correct'] = ['zzz']),
              'exercise.correct'),
          isTrue);
      expect(
          hasError(
              await run('ex.l1.choice-fish', (e) => e['correct'] = <String>[]),
              'exercise.correct'),
          isTrue);
      expect(
          hasError(
              await run('ex.l1.missing-con',
                  (e) => e['blank'] = {'start': 2, 'end': 9}),
              'exercise.blank'),
          isTrue);
      expect(
          hasError(
              await run(
                  'ex.l1.missing-con',
                  (e) => e['choices'] = [
                        {'id': 'a', 'text': 'x'},
                        {'id': 'b', 'text': 'y'}
                      ]),
              'exercise.choices'),
          isTrue);
      expect(
          hasError(await run('ex.l1.order', (e) => e['pieces'] = ['con']),
              'exercise.pieces'),
          isTrue);
      expect(
          hasError(await run('ex.l1.match-pic', (e) => e['pairs'] = []),
              'exercise.pairs'),
          isTrue);
      expect(
          hasError(await run('ex.l1.type', (e) => e['expected'] = ''),
              'exercise.expected'),
          isTrue);
      expect(
          hasError(await run('ex.l1.type', (e) => e['items'] = ['nope.item']),
              'ref.item'),
          isTrue);
      expect(
          hasError(await run('ex.l1.type', (e) => e['items'] = <String>[]),
              'exercise.items'),
          isTrue);
      expect(
          hasError(await run('ex.l1.type', (e) => e['difficulty'] = 9),
              'exercise.difficulty'),
          isTrue);
      expect(
          hasError(
              await run(
                  'ex.l1.trace-c',
                  (e) => e['guide'] = [
                        [
                          [2.0, 0.5],
                          [0.1, 0.1]
                        ]
                      ]),
              'exercise.guide'),
          isTrue);
      expect(
          hasError(
              await run('ex.l1.write-ca', (e) => e['writing'] = 'scribble'),
              'exercise.writing'),
          isTrue);
      expect(
          hasError(await run('ex.l1.type', (e) => e['type'] = 'telepathy'),
              'format'),
          isTrue);
    });

    test('lessons: references, ordering and modes', () async {
      Future<ValidationReport> run(
              String file, void Function(Map<String, Object?>) f) =>
          validate(mutated(file, f));
      expect(
          hasError(
              await run(
                  'lessons/l01.json',
                  (l) => mapAt(mapAt(l['modes'])['grade1'])['exercises'] = [
                        'ex.nope'
                      ]),
              'ref.exercise'),
          isTrue);
      expect(
          hasError(
              await run(
                  'lessons/l01.json',
                  (l) => mapAt(mapAt(l['modes'])['grade1'])['learn'] = [
                        'item.nope'
                      ]),
              'ref.item'),
          isTrue);
      expect(
          hasError(
              await run(
                  'lessons/l01.json',
                  (l) => mapAt(mapAt(l['modes'])['grade1'])['readings'] = [
                        'read.nope'
                      ]),
              'ref.reading'),
          isTrue);
      expect(
          hasError(await run('lessons/l02.json', (l) => l['order'] = 1),
              'lesson.order'),
          isTrue);
      expect(
          hasError(
              await run(
                  'lessons/l01.json', (l) => l['modes'] = <String, Object?>{}),
              'lesson.modes'),
          isTrue);
      final gap = await run('lessons/l03.json', (l) => l['order'] = 7);
      expect(gap.warnings.any((w) => w.code == 'lesson.orderGap'), isTrue);
      final undeclared =
          await run('manifest.json', (j) => j['modes'] = ['preschool']);
      expect(hasError(undeclared, 'lesson.mode'), isTrue);
    });

    test('reading definitions', () async {
      final r = await validate(mutated('readings.json', (j) {
        final first = mapAt(listAt(j, 'readings').first);
        final s = listAt(first, 'sentences');
        mapAt(s.first)['text'] = 'Con ca\u0301.';
        s.add({'id': 's1', 'text': 'Cá.'});
      }));
      expect(hasError(r, 'unicode'), isTrue);
      expect(hasError(r, 'reading.sentenceId'), isTrue);
    });

    test('official claim rules', () async {
      final r = await validate(mutated(
          'manifest.json', (j) => mapAt(j['curriculum'])['official'] = true));
      expect(hasError(r, 'curriculum.official'), isTrue);
    });

    test('missing license holder', () async {
      final r = await validate(
          mutated('manifest.json', (j) => mapAt(j['license'])['holder'] = ' '));
      expect(hasError(r, 'license.missing'), isTrue);
    });
  });

  group('loader', () {
    test('rejects path traversal in sources', () async {
      final src = DirectoryContentSource(demoPackDir);
      expect(src.readString('../secret.txt'),
          throwsA(isA<ContentSourceException>()));
      expect(src.readString('/etc/passwd'),
          throwsA(isA<ContentSourceException>()));
    });

    test('item text matches NFC', () async {
      final pack = await loadDemo();
      for (final item in pack.items.values) {
        expect(normalizeVietnamese(item.text), item.text, reason: item.id);
      }
    });
  });
}
