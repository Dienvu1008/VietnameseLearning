import 'package:learning_core/learning_core.dart';
import 'package:test/test.dart';

void main() {
  const assessor = ReadingAssessor();

  test('tokenizeWords strips punctuation, lowercases and normalises', () {
    expect(tokenizeWords('Bà có con cá, to!'), ['bà', 'có', 'con', 'cá', 'to']);
    expect(tokenizeWords('Ca\u0301 '), ['cá']);
    expect(tokenizeWords('hoa-hồng'), ['hoa', 'hồng']);
    expect(tokenizeWords(''), isEmpty);
  });

  test('identical text is wonderful', () {
    final f = assessor.assess('Bà có con cá.', 'bà có con cá');
    expect(f.level, ReadingLevel.wonderful);
    expect(f.exactRatio, 1);
    expect(f.toRevisit, isEmpty);
    expect(f.isExperimental, isTrue);
  });

  test('a tone difference is reported separately and counted leniently', () {
    final f = assessor.assess('Bà có con cá', 'ba có con cá');
    expect(f.exactRatio, 0.75);
    expect(f.lenientRatio, 1);
    expect(f.alignment.first.match, WordMatch.toneDiffers);
    expect(f.toRevisit.single.expected, 'bà');
  });

  test('missing, extra and different words', () {
    final f = assessor.assess('Mẹ có hoa', 'mẹ có rất nhiều quả');
    final kinds = f.alignment.map((a) => a.match).toList();
    expect(kinds.first, WordMatch.exact);
    expect(kinds, contains(WordMatch.extra));
    expect(f.level, ReadingLevel.good,
        reason: 'two of three words were recognised');
    expect(f.toRevisit.single.expected, 'hoa');

    final missing = assessor.assess('Bé có quả', 'bé quả');
    expect(missing.alignment.map((a) => a.match),
        [WordMatch.exact, WordMatch.missing, WordMatch.exact]);
    expect(missing.level, ReadingLevel.good);
    expect(
        assessor.assess('Bé có quả', 'quả').level, ReadingLevel.keepPracticing);
  });

  test('no transcript means nothing was heard, not a failure score', () {
    final f = assessor.assess('Trời mưa to', '   ');
    expect(f.level, ReadingLevel.noSpeechHeard);
    expect(f.alignment.every((a) => a.match == WordMatch.missing), isTrue);
  });

  test('alignment keeps order when a middle word differs', () {
    final a = alignWords('con cá to', 'con mèo to');
    expect(a.map((x) => x.match),
        [WordMatch.exact, WordMatch.different, WordMatch.exact]);
    expect(a[1].recognized, 'mèo');
  });

  test('NoSpeechRecognizer reports unavailable and refuses to transcribe',
      () async {
    const r = NoSpeechRecognizer();
    expect(await r.availability('vi-VN'), SpeechAvailability.unavailable);
    expect(r.processesOnDevice, isTrue);
    expect(() => r.transcribe('x.wav'), throwsUnsupportedError);
  });
}
