import 'dart:convert';
import 'dart:io';

import 'package:learning_core/learning_core.dart';
import 'package:learning_core/learning_core_io.dart';
import 'package:test/test.dart';

import 'support.dart';

const curriculumDir = '../../content/curricula/vn.literacy.app';

Map<String, Object> readCurriculumFiles() => {
      'curriculum.json':
          File('$curriculumDir/curriculum.json').readAsStringSync(),
    };

MemoryContentSource mutatedCurriculum(
    void Function(Map<String, Object?> json) edit) {
  final files = readCurriculumFiles();
  final json =
      jsonDecode(files['curriculum.json']! as String) as Map<String, Object?>;
  edit(json);
  return MemoryContentSource({'curriculum.json': jsonEncode(json)});
}

Map<String, Object?> outcome(Map<String, Object?> json, String id) =>
    ((json['outcomes']! as List).firstWhere((o) => (o as Map)['id'] == id)
            as Map)
        .cast<String, Object?>();

bool hasError(ValidationReport r, String code) =>
    r.errors.any((e) => e.code == code);

Future<Curriculum> loadRealCurriculum() =>
    loadCurriculum(DirectoryContentSource(curriculumDir));

void main() {
  group('the bundled curriculum', () {
    test('is valid and honest about its sources', () async {
      final report =
          await validateCurriculum(DirectoryContentSource(curriculumDir));
      expect(report.errors, isEmpty, reason: report.format());
      final c = await loadRealCurriculum();
      expect(c.stages.map((s) => s.id), ['preschool', 'primary.grade1']);
      expect(c.stageForMode('preschool')!.id, 'preschool');
      expect(c.stageForMode('grade1')!.id, 'primary.grade1');
      // Nothing may claim more than it has: no source text was read, no reviewer is named.
      expect(
          c.sources.every((s) => s.retrieval != 'primary_text_read'), isTrue);
      expect(
          c.outcomes.every((o) =>
              o.review.status.index <=
              ReviewStatus.educatorReviewRequired.index),
          isTrue);
      expect(c.outcomes.every((o) => o.review.history.isEmpty), isTrue);
      expect(c.review.status, ReviewStatus.educatorReviewRequired);
    });

    test('preschool and Grade 1 have separate outcome sets', () async {
      final c = await loadRealCurriculum();
      final pre = c.outcomesForStage('preschool');
      final g1 = c.outcomesForStage('primary.grade1');
      expect(pre.length, greaterThanOrEqualTo(8));
      expect(g1.length, greaterThanOrEqualTo(10));
      expect(
          pre
              .map((o) => o.id)
              .toSet()
              .intersection(g1.map((o) => o.id).toSet()),
          isEmpty);
      expect(pre.every((o) => o.id.startsWith('pre.')), isTrue);
      expect(g1.every((o) => o.id.startsWith('g1.')), isTrue);
      for (final o in c.outcomes) {
        for (final p in o.prerequisites) {
          expect(c.outcomeById[p]!.stage, o.stage,
              reason: '${o.id} depends across stages');
        }
      }
    });

    test('Grade 1 reading speed and dictation length are not encoded',
        () async {
      final text = File('$curriculumDir/curriculum.json').readAsStringSync();
      expect(
          RegExp(r'\b\d+\s*(-|–)\s*\d+\s*(tiếng|words per minute|ký tự|chữ)')
              .hasMatch(text),
          isFalse);
    });
  });

  group('curriculum validator catches problems', () {
    test('duplicate and malformed ids', () async {
      final dup = await validateCurriculum(mutatedCurriculum((j) {
        final outs = j['outcomes']! as List;
        outs.add(outs.first);
      }));
      expect(hasError(dup, 'id.duplicate'), isTrue);
      final bad = await validateCurriculum(mutatedCurriculum(
          (j) => outcome(j, 'g1.lang.tones')['id'] = 'G1 Tones'));
      expect(hasError(bad, 'id.invalid'), isTrue);
    });

    test('broken references', () async {
      final r = await validateCurriculum(mutatedCurriculum((j) {
        final o = outcome(j, 'g1.read.sentences');
        o['stage'] = 'nowhere';
        o['strand'] = 'no.strand';
        o['prerequisites'] = ['g1.nothing'];
        o['sourceRefs'] = [
          {'source': 'src.none'}
        ];
      }));
      expect(hasError(r, 'ref.stage'), isTrue);
      expect(hasError(r, 'ref.strand'), isTrue);
      expect(hasError(r, 'ref.outcome'), isTrue);
      expect(hasError(r, 'ref.source'), isTrue);
    });

    test('an outcome in the wrong domain or strand', () async {
      final r = await validateCurriculum(mutatedCurriculum((j) {
        outcome(j, 'g1.lang.tones')['domain'] = 'g1.reading';
      }));
      expect(hasError(r, 'outcome.stage') || hasError(r, 'outcome.strand'),
          isTrue);
    });

    test('an outcome without any source', () async {
      final r = await validateCurriculum(mutatedCurriculum(
          (j) => outcome(j, 'g1.lang.tones')['sourceRefs'] = <Object?>[]));
      expect(hasError(r, 'outcome.source'), isTrue);
    });

    test('prerequisite cycles and self reference', () async {
      final cycle = await validateCurriculum(mutatedCurriculum((j) {
        outcome(j, 'g1.lang.letters-and-sounds')['prerequisites'] = [
          'g1.lang.tones'
        ];
      }));
      expect(hasError(cycle, 'outcome.cycle'), isTrue);
      final self = await validateCurriculum(mutatedCurriculum((j) =>
          outcome(j, 'g1.lang.tones')['prerequisites'] = ['g1.lang.tones']));
      expect(hasError(self, 'outcome.prerequisite'), isTrue);
    });

    test('review status cannot claim an expert who is not named', () async {
      for (final status in ['educator_reviewed', 'approved']) {
        final r = await validateCurriculum(mutatedCurriculum((j) {
          outcome(j, 'g1.lang.tones')['review'] = {
            'status': status,
            'history': <Object?>[]
          };
        }));
        expect(hasError(r, 'review.unsupported'), isTrue, reason: status);
      }
    });

    test('research_verified is refused while the cited source was not read',
        () async {
      final r = await validateCurriculum(mutatedCurriculum((j) {
        outcome(j, 'g1.lang.tones')['review'] = {
          'status': 'research_verified',
          'history': <Object?>[]
        };
      }));
      expect(hasError(r, 'review.unverifiable'), isTrue);
    });

    test('a named reviewer and a read source make a higher status valid',
        () async {
      final r = await validateCurriculum(mutatedCurriculum((j) {
        for (final s in j['sources']! as List) {
          (s as Map)['retrieval'] = 'primary_text_read';
        }
        outcome(j, 'g1.lang.tones')['review'] = {
          'status': 'educator_reviewed',
          'history': [
            {
              'reviewer': 'Test Reviewer',
              'role': 'primary teacher',
              'date': '2027-01-05',
              'result': 'educator_reviewed'
            },
          ],
        };
      }));
      expect(r.errors, isEmpty, reason: r.format());
    });

    test('unknown review status, bad dates, non-https url, unsupported schema',
        () async {
      expect(
          hasError(
              await validateCurriculum(mutatedCurriculum((j) => outcome(
                  j, 'g1.lang.tones')['review'] = {'status': 'blessed'})),
              'format'),
          isTrue);
      final dates = await validateCurriculum(mutatedCurriculum((j) {
        (j['sources']! as List)
            .cast<Map<String, Object?>>()
            .first['researchedOn'] = '31/12/2026';
        (j['sources']! as List).cast<Map<String, Object?>>().last['url'] =
            'http://example.org/x';
      }));
      expect(hasError(dates, 'source.date'), isTrue);
      expect(hasError(dates, 'source.url'), isTrue);
      expect(
          hasError(
              await validateCurriculum(
                  mutatedCurriculum((j) => j['schemaVersion'] = 7)),
              'curriculum.version'),
          isTrue);
    });

    test('decomposed Unicode in an outcome', () async {
      final r = await validateCurriculum(mutatedCurriculum(
          (j) => outcome(j, 'g1.lang.tones')['title'] = 'Ca\u0301'));
      expect(hasError(r, 'unicode'), isTrue);
    });

    test('a mode served by two stages', () async {
      final r = await validateCurriculum(mutatedCurriculum((j) =>
          ((j['stages']! as List).first as Map)['modes'] = [
            'preschool',
            'grade1'
          ]));
      expect(hasError(r, 'stage.mode'), isTrue);
    });
  });

  group('pack alignment', () {
    Future<ValidationReport> validateWith(MemoryContentSource packSource,
            {bool withCurriculum = true}) async =>
        validatePack(packSource,
            curriculum: withCurriculum ? await loadRealCurriculum() : null);

    test('the demo pack is aligned and valid against the curriculum', () async {
      final r = await validateWith(demoSource());
      expect(r.errors, isEmpty, reason: r.format());
      expect(r.warnings.any((w) => w.code == 'alignment.unchecked'), isFalse);
    });

    test(
        'alignment is separate from "official": the pack is a draft and not official',
        () async {
      final pack = await loadDemo();
      expect(pack.manifest.curriculum.official, isFalse);
      expect(pack.manifest.alignment!.review.status,
          ReviewStatus.educatorReviewRequired);
      expect(pack.manifest.alignment!.review.status.requiresNamedReviewer,
          isFalse);
    });

    test('unknown outcome ids are reported', () async {
      final r = await validateWith(mutated('lessons/l01.json', (l) {
        (((l['modes']! as Map)['grade1']! as Map)['outcomes']! as List)
            .add('g1.does.not.exist');
      }));
      expect(hasError(r, 'ref.outcome'), isTrue);
    });

    test('a preschool lesson cannot cite a Grade 1 outcome', () async {
      final r = await validateWith(mutated('lessons/l01.json', (l) {
        (((l['modes']! as Map)['preschool']! as Map)['outcomes']! as List)
            .add('g1.lang.tones');
      }));
      expect(hasError(r, 'alignment.stage'), isTrue);
    });

    test('exercise outcomes are checked too', () async {
      final r = await validateWith(mutated('exercises.json', (j) {
        ((j['exercises']! as List).first as Map)['outcomes'] = ['pre.nothing'];
      }));
      expect(hasError(r, 'ref.outcome'), isTrue);
    });

    test('outcomes without an alignment block are an error', () async {
      final files = readDemoPackFiles();
      final manifest = jsonDecode(files['manifest.json']! as String)
          as Map<String, Object?>
        ..remove('alignment');
      files['manifest.json'] = jsonEncode(manifest);
      final r = await validateWith(MemoryContentSource(files));
      expect(hasError(r, 'alignment.missing'), isTrue);
    });

    test(
        'a pack cannot be marked reviewed without a reviewer, nor above its outcomes',
        () async {
      final noName = await validateWith(mutated('manifest.json', (m) {
        (m['alignment']! as Map)['review'] = {
          'status': 'approved',
          'history': <Object?>[]
        };
      }));
      expect(hasError(noName, 'review.unsupported'), isTrue);
      final tooHigh = await validateWith(mutated('manifest.json', (m) {
        (m['alignment']! as Map)['review'] = {
          'status': 'educator_reviewed',
          'history': [
            {
              'reviewer': 'A. Teacher',
              'role': 'teacher',
              'date': '2027-01-01',
              'result': 'educator_reviewed'
            },
          ],
        };
      }));
      expect(hasError(tooHigh, 'alignment.review'), isTrue,
          reason: 'its outcomes are only drafts');
    });

    test('declaring alignment but supplying no curriculum is a visible warning',
        () async {
      final r = await validateWith(demoSource(), withCurriculum: false);
      expect(r.errors, isEmpty);
      expect(r.warnings.any((w) => w.code == 'alignment.unchecked'), isTrue);
    });

    test('a different curriculum id is an error, a different version a warning',
        () async {
      final wrongId = await validateWith(mutated('manifest.json',
          (m) => (m['alignment']! as Map)['curriculum'] = 'other.curriculum'));
      expect(hasError(wrongId, 'alignment.curriculum'), isTrue);
      final version = await validateWith(mutated('manifest.json',
          (m) => (m['alignment']! as Map)['curriculumVersion'] = '0.0.9'));
      expect(version.errors, isEmpty);
      expect(
          version.warnings.any((w) => w.code == 'alignment.version'), isTrue);
    });
  });

  group('backward compatibility', () {
    test('a pack from before alignment existed still loads and validates',
        () async {
      final files = readDemoPackFiles();
      final manifest = jsonDecode(files['manifest.json']! as String)
          as Map<String, Object?>
        ..remove('alignment');
      files['manifest.json'] = jsonEncode(manifest);
      // Strip the outcome fields from lessons and exercises as an old pack would not have them.
      for (final f
          in files.keys.where((k) => k.startsWith('lessons/')).toList()) {
        final l = jsonDecode(files[f]! as String) as Map<String, Object?>;
        for (final m in (l['modes']! as Map).values) {
          (m as Map).remove('outcomes');
        }
        files[f] = jsonEncode(l);
      }
      final ex = jsonDecode(files['exercises.json']! as String)
          as Map<String, Object?>;
      for (final e in ex['exercises']! as List) {
        (e as Map).remove('outcomes');
      }
      files['exercises.json'] = jsonEncode(ex);
      final source = MemoryContentSource(files);
      final pack = await ContentPack.load(source);
      expect(pack.manifest.alignment, isNull);
      final r = await validatePack(source);
      expect(r.errors, isEmpty, reason: r.format());
    });
  });

  group('coverage report', () {
    test('lists practised outcomes, lesson-only outcomes and gaps', () async {
      final c = await loadRealCurriculum();
      final report = buildCoverage(c, [await loadDemo()]);
      OutcomeCoverage of(String id) =>
          report.items.firstWhere((i) => i.outcome.id == id);
      expect(of('g1.lang.tones').level, CoverageLevel.practised);
      expect(of('pre.lang.initial-sound').level, CoverageLevel.practised);
      expect(of('g1.read.fluency').level, CoverageLevel.none,
          reason: 'no lesson targets fluency yet');
      expect(of('g1.write.dictation').level, CoverageLevel.none);
      expect(of('pre.lang.tone-difference').level, CoverageLevel.lessonOnly,
          reason: 'named by lesson 3 but no exercise provides evidence');
      expect(report.count('primary.grade1', CoverageLevel.none), greaterThan(0),
          reason: 'gaps are shown, not hidden');
    });

    test('flags a prerequisite that comes later', () async {
      final c = await loadRealCurriculum();
      final files = readDemoPackFiles();
      // Make lesson 1 (order 1) address a skill whose prerequisite is only taught in lesson 4.
      final l = jsonDecode(files['lessons/l01.json']! as String)
          as Map<String, Object?>;
      (((l['modes']! as Map)['preschool']! as Map)['outcomes']! as List)
          .remove('pre.lang.letter-recognition');
      (((l['modes']! as Map)['preschool']! as Map)['outcomes']! as List)
          .remove('pre.lang.print-carries-meaning');
      files['lessons/l01.json'] = jsonEncode(l);
      for (final f in ['lessons/l02.json']) {
        final l2 = jsonDecode(files[f]! as String) as Map<String, Object?>;
        (((l2['modes']! as Map)['preschool']! as Map)['outcomes']! as List)
            .remove('pre.lang.print-carries-meaning');
        files[f] = jsonEncode(l2);
      }
      final ex = jsonDecode(files['exercises.json']! as String)
          as Map<String, Object?>;
      for (final e in (ex['exercises']! as List).cast<Map<String, Object?>>()) {
        (e['outcomes'] as List?)?.remove('pre.lang.print-carries-meaning');
      }
      files['exercises.json'] = jsonEncode(ex);
      final report = buildCoverage(
          c, [await ContentPack.load(MemoryContentSource(files))]);
      final wordPicture = report.items
          .firstWhere((i) => i.outcome.id == 'pre.lang.word-picture-match');
      expect(
          wordPicture.problems
              .any((p) => p.contains('pre.lang.letter-recognition')),
          isTrue,
          reason: wordPicture.problems.join('; '));
    });

    test('markdown contains every stage and a clear caveat', () async {
      final c = await loadRealCurriculum();
      final md = buildCoverage(c, [await loadDemo()]).toMarkdown();
      expect(md, contains('GAP'));
      expect(md, contains('primary.grade1'));
      expect(md, contains('does not mean the outcome is taught well'));
    });
  });
}
