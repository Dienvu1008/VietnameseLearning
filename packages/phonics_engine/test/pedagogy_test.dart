import 'package:phonics_engine/phonics_engine.dart';
import 'package:test/test.dart';

List<String> ids(String text) => suitabilityNotes(parseSyllable(text).syllable!)
    .map((n) => n.pointId)
    .toList();

void main() {
  test('every note refers to a documented review point', () {
    final known = reviewPoints.map((p) => p.id).toSet();
    for (final w in [
      'hòa',
      'quả',
      'gì',
      'giếng',
      'kẹo',
      'mưa',
      'séc',
      'pin',
      'ký',
      'xẻng',
      'thuyền'
    ]) {
      for (final n in suitabilityNotes(parseSyllable(w).syllable!)) {
        expect(known, contains(n.pointId), reason: w);
      }
    }
    expect(known.length, reviewPoints.length, reason: 'ids are unique');
  });

  test('review points are complete: each has a question for the educator', () {
    for (final p in reviewPoints) {
      expect(p.question.trim(), isNotEmpty, reason: p.id);
      expect(p.currentBehaviour.trim(), isNotEmpty, reason: p.id);
    }
  });

  test('plain syllables carry no notes (which is not an approval)', () {
    for (final w in ['ba', 'cá', 'con', 'nhà', 'cơm', 'bò', 'bóng']) {
      expect(ids(w), isEmpty, reason: w);
    }
  });

  test('syllables are flagged for the rule they depend on', () {
    expect(ids('hoa'), contains('medial-analysis'));
    expect(ids('hòa'), containsAll(['medial-analysis', 'tone-placement']));
    expect(ids('hoàn'), isNot(contains('tone-placement')),
        reason: 'the final consonant makes placement unambiguous');
    expect(ids('quả'), contains('qu-onset'));
    expect(ids('gì'), contains('gi-digraph'));
    expect(ids('giá'), contains('gi-digraph'));
    expect(ids('kẹo'), contains('c-k-q-spelling'));
    expect(ids('mưa'), contains('open-closed-diphthong'));
    expect(ids('người'), contains('open-closed-diphthong'));
    expect(ids('séc'), contains('loan-or-rare-rhyme'));
    expect(ids('pin'), contains('loan-or-rare-rhyme'));
    expect(ids('ký'), contains('y-versus-i'));
  });
}
