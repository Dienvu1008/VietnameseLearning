import 'package:phonics_engine/phonics_engine.dart';
import 'package:test/test.dart';

void main() {
  group('Unicode', () {
    test('composes decomposed text to NFC', () {
      // "ế" as e + circumflex + acute, and as e + acute + circumflex.
      expect(normalizeVietnamese('e\u0302\u0301'), 'ế');
      expect(normalizeVietnamese('e\u0301\u0302'), 'ế');
      expect(normalizeVietnamese('Vie\u0323\u0302t'), 'Việt');
      expect(normalizeVietnamese('u\u031B\u0301'), 'ứ');
      expect(normalizeVietnamese('a\u0306\u0303'), 'ẵ');
    });

    test('keeps NFC text unchanged and leaves đ alone', () {
      const s = 'Đường về nhà thật xa';
      expect(normalizeVietnamese(s), s);
    });

    test('reports decomposed and foreign characters', () {
      expect(unicodeProblems('cá'), isEmpty);
      expect(unicodeProblems('ca\u0301'), isNotEmpty);
      expect(unicodeProblems('wifi'), isNotEmpty);
      expect(unicodeProblems('chào!'), isNotEmpty);
      expect(unicodeProblems('chào!', allowPunctuation: true), isEmpty);
    });

    test('tone split / apply round trip for every vowel and tone', () {
      for (final v in vowelLetters.split('')) {
        for (final t in Tone.values) {
          final c = applyTone(v, t)!;
          expect(splitTone(c), (v, t));
          expect(splitTone(c.toUpperCase()), (v.toUpperCase(), t));
        }
      }
    });

    test('stripTones', () {
      expect(stripTones('Nguyễn Việt'), 'Nguyên Viêt');
    });
  });

  group('valid syllables parse into components', () {
    // text, onset, medial, nucleus, coda, tone
    final cases = <(String, String, String, String, String, Tone)>[
      ('ba', 'b', '', 'a', '', Tone.ngang),
      ('cá', 'c', '', 'a', '', Tone.sac),
      ('con', 'c', '', 'o', 'n', Tone.ngang),
      ('ghế', 'gh', '', 'ê', '', Tone.sac),
      ('nghỉ', 'ngh', '', 'i', '', Tone.hoi),
      ('nghiêng', 'ngh', '', 'iê', 'ng', Tone.ngang),
      ('người', 'ng', '', 'ươ', 'i', Tone.huyen),
      ('đường', 'đ', '', 'ươ', 'ng', Tone.huyen),
      ('mưa', 'm', '', 'ưa', '', Tone.ngang),
      ('múa', 'm', '', 'ua', '', Tone.sac),
      ('mía', 'm', '', 'ia', '', Tone.sac),
      ('cuốc', 'c', '', 'uô', 'c', Tone.sac),
      ('quả', 'qu', '', 'a', '', Tone.hoi),
      ('quý', 'qu', '', 'y', '', Tone.sac),
      ('quyền', 'qu', '', 'yê', 'n', Tone.huyen),
      ('hoa', 'h', 'o', 'a', '', Tone.ngang),
      ('hòa', 'h', 'o', 'a', '', Tone.huyen),
      ('khỏe', 'kh', 'o', 'e', '', Tone.hoi),
      ('thủy', 'th', 'u', 'y', '', Tone.hoi),
      ('thuở', 'th', 'u', 'ơ', '', Tone.hoi),
      ('tuần', 't', 'u', 'â', 'n', Tone.huyen),
      ('khuya', 'kh', 'u', 'ya', '', Tone.ngang),
      ('thuyền', 'th', 'u', 'yê', 'n', Tone.huyen),
      ('toán', 't', 'o', 'a', 'n', Tone.sac),
      ('ngoài', 'ng', 'o', 'a', 'i', Tone.huyen),
      ('loanh', 'l', 'o', 'a', 'nh', Tone.ngang),
      ('huỳnh', 'h', 'u', 'y', 'nh', Tone.huyen),
      ('yêu', '', '', 'yê', 'u', Tone.ngang),
      ('ý', '', '', 'y', '', Tone.sac),
      ('uy', '', 'u', 'y', '', Tone.ngang),
      ('ăn', '', '', 'ă', 'n', Tone.ngang),
      ('gì', 'g', '', 'i', '', Tone.huyen),
      ('gia', 'gi', '', 'a', '', Tone.ngang),
      ('giếng', 'g', '', 'iê', 'ng', Tone.sac),
      ('giữa', 'gi', '', 'ưa', '', Tone.nga),
      ('kẹo', 'k', '', 'e', 'o', Tone.nang),
      ('kỳ', 'k', '', 'y', '', Tone.huyen),
      ('xinh', 'x', '', 'i', 'nh', Tone.ngang),
      ('ếch', '', '', 'ê', 'ch', Tone.sac),
      ('đẹp', 'đ', '', 'e', 'p', Tone.nang),
      ('trường', 'tr', '', 'ươ', 'ng', Tone.huyen),
      ('chuối', 'ch', '', 'uô', 'i', Tone.sac),
      ('hươu', 'h', '', 'ươ', 'u', Tone.ngang),
      ('khuỷu', 'kh', 'u', 'y', 'u', Tone.hoi),
      ('nguệch', 'ng', 'u', 'ê', 'ch', Tone.nang),
      ('phở', 'ph', '', 'ơ', '', Tone.hoi),
      ('ngủ', 'ng', '', 'u', '', Tone.hoi),
      ('hoạch', 'h', 'o', 'a', 'ch', Tone.nang),
    ];
    for (final c in cases) {
      test(c.$1, () {
        final r = parseSyllable(c.$1);
        expect(r.issues, isEmpty, reason: r.issues.join('; '));
        final s = r.syllable!;
        expect((s.onset, s.medial, s.nucleus, s.coda, s.tone),
            (c.$2, c.$3, c.$4, c.$5, c.$6));
        expect(s.render(), c.$1, reason: 'render must round trip');
      });
    }
  });

  group('tone mark placement', () {
    test('modern vs traditional on oa/oe/uy', () {
      final s = parseSyllable('hòa').syllable!;
      expect(s.render(style: ToneMarkStyle.modern), 'hòa');
      expect(s.render(style: ToneMarkStyle.traditional), 'hoà');
      expect(parseSyllable('hoà').isValid, isTrue);
      final t = parseSyllable('thuỷ').syllable!;
      expect(t.render(style: ToneMarkStyle.modern), 'thủy');
      expect(t.render(style: ToneMarkStyle.traditional), 'thuỷ');
    });

    test('closed syllable puts tone on nucleus in both styles', () {
      final s = parseSyllable('toán').syllable!;
      expect(s.render(style: ToneMarkStyle.traditional), 'toán');
    });

    test('diphthongs', () {
      expect(parseSyllable('MỪA').syllable!.render(), 'MỪA');
      expect(parseSyllable('Nghiêng').syllable!.render(), 'Nghiêng');
      expect(parseSyllable('được').syllable!.render(), 'được');
    });

    test('wrongly placed tone mark is reported', () {
      final r =
          parseSyllable('toàn'.replaceFirst('à', 'a').replaceFirst('o', 'ò'));
      expect(r.isValid, isFalse);
      expect(r.issues.single.code, SyllableIssueCode.toneMarkPlacement);
    });
  });

  group('casing', () {
    test('upper and capitalized', () {
      expect(parseSyllable('CÁ').syllable!.casing, Casing.upper);
      expect(parseSyllable('Cá').syllable!.casing, Casing.capitalized);
      expect(parseSyllable('CÁ').syllable!.render(), 'CÁ');
      expect(parseSyllable('Đường').syllable!.render(), 'Đường');
    });
    test('mixed case is rejected', () {
      expect(
          parseSyllable('cÁ').issues.single.code, SyllableIssueCode.mixedCase);
    });
  });

  group('invalid syllables', () {
    SyllableIssueCode? firstCode(String s) {
      final r = parseSyllable(s);
      return r.issues.isEmpty ? null : r.issues.first.code;
    }

    test('foreign letters', () {
      expect(firstCode('wa'), SyllableIssueCode.invalidCharacter);
      expect(firstCode('zo'), SyllableIssueCode.invalidCharacter);
    });
    test('no vowel', () {
      expect(firstCode('bcd'), SyllableIssueCode.unparsable);
    });
    test('onset spelling rules', () {
      expect(firstCode('ka'), SyllableIssueCode.onsetSpelling);
      expect(firstCode('ci'), SyllableIssueCode.onsetSpelling);
      expect(firstCode('ngi'), SyllableIssueCode.onsetSpelling);
      expect(firstCode('ghi'), isNull);
      expect(firstCode('ge'), SyllableIssueCode.onsetSpelling);
      expect(firstCode('gha'), SyllableIssueCode.onsetSpelling);
    });
    test('tone on stop finals', () {
      expect(firstCode('cát'), isNull);
      expect(firstCode('cạt'), isNull);
      expect(firstCode('càt'), SyllableIssueCode.toneOnStopFinal);
      expect(firstCode('bãp'), SyllableIssueCode.toneOnStopFinal);
    });
    test('impossible finals', () {
      expect(firstCode('ích'), isNull);
      expect(firstCode('eng'), isNull); // loan words such as "xẻng" exist
      expect(firstCode('ing'), SyllableIssueCode.invalidCoda);
      expect(firstCode('êng'), SyllableIssueCode.invalidCoda);
      expect(firstCode('ănh'), SyllableIssueCode.invalidCoda);
      expect(firstCode('ăy'), SyllableIssueCode.invalidCoda);
    });
    test('diphthong open/closed', () {
      expect(firstCode('tiên'), isNull);
      expect(firstCode('tia'), isNull);
      expect(firstCode('tiên'), isNull);
      expect(firstCode('iên'), isNull);
      expect(firstCode('iêa'), isNotNull);
    });
    test('multiple tone marks', () {
      expect(firstCode('báó'), SyllableIssueCode.multipleTones);
    });
    test('decomposed input is flagged but still parsed', () {
      final r = parseSyllable('ca\u0301');
      expect(r.issues.first.code, SyllableIssueCode.notNormalized);
      expect(r.syllable!.render(), 'cá');
    });
    test('empty', () {
      expect(parseSyllable('').issues.single.code, SyllableIssueCode.empty);
    });
  });

  group('spans', () {
    test('component ranges of "thuyền"', () {
      final s = parseSyllable('thuyền').syllable!;
      final text = s.render();
      final sp = s.spans();
      expect(sp[SyllablePart.onset]!.slice(text), 'th');
      expect(sp[SyllablePart.medial]!.slice(text), 'u');
      expect(sp[SyllablePart.nucleus]!.slice(text), 'yề');
      expect(sp[SyllablePart.coda]!.slice(text), 'n');
      expect(sp[SyllablePart.rhyme]!.slice(text), 'uyền');
      expect(sp[SyllablePart.tone]!.slice(text), 'ề');
    });
    test('tone span follows style', () {
      final s = parseSyllable('hoà').syllable!;
      expect(
          s
              .spans(style: ToneMarkStyle.traditional)[SyllablePart.tone]!
              .slice('hoà'),
          'à');
      expect(s.spans()[SyllablePart.tone]!.slice('hòa'), 'ò');
    });
    test('ngang has an empty tone span', () {
      expect(parseSyllable('ba').syllable!.spans()[SyllablePart.tone]!.isEmpty,
          isTrue);
    });
  });

  group('equivalence classes', () {
    test('c, k, qu share a class', () {
      expect(parseSyllable('cá').syllable!.onsetClass, 'k');
      expect(parseSyllable('kê').syllable!.onsetClass, 'k');
      expect(parseSyllable('quả').syllable!.onsetClass, 'k');
      expect(parseSyllable('nghe').syllable!.onsetClass,
          parseSyllable('ngủ').syllable!.onsetClass);
      expect(parseSyllable('mía').syllable!.nucleusClass,
          parseSyllable('tiên').syllable!.nucleusClass);
    });
  });

  group('words', () {
    test('CON CÁ', () {
      final w = parseWord('CON CÁ').word!;
      expect(w.syllableCount, 2);
      expect(w.textOf(const SpanTarget(syllable: 0, part: SyllablePart.onset)),
          'C');
      expect(w.textOf(const SpanTarget(syllable: 0, part: SyllablePart.rhyme)),
          'ON');
      expect(
          w.textOf(const SpanTarget(syllable: 1, part: SyllablePart.syllable)),
          'CÁ');
      expect(w.textOf(const SpanTarget(syllable: 1, part: SyllablePart.tone)),
          'Á');
      expect(w.textOf(const SpanTarget.word()), 'CON CÁ');
      expect(w.rangeOf(const SpanTarget(syllable: 2)), isNull);
    });
    test('hyphen separated and traditional tone style', () {
      final w = parseWord('hoà-bình').word!;
      expect(w.textOf(const SpanTarget(syllable: 0, part: SyllablePart.tone)),
          'à');
      expect(
          w.textOf(const SpanTarget(syllable: 1, part: SyllablePart.nucleus)),
          'ì');
    });
    test('reports which syllable is invalid', () {
      final r = parseWord('con ka');
      expect(r.isValid, isFalse);
      expect(r.issues.keys, [1]);
    });
  });

  group('corpus of common words is valid', () {
    const corpus = '''
bà ba bố mẹ anh chị em ông cô chú bác dì cậu mợ
nhà cửa bàn ghế giường tủ sách vở bút thước cặp
con chó mèo gà vịt ngỗng heo bò trâu voi hổ khỉ chim cá tôm cua ốc ếch rùa
cây lá hoa quả trái cam chuối xoài ổi nho dưa
trời mây mưa nắng gió sấm chớp sông suối biển núi đồi
đi chạy nhảy nằm ngồi đứng ăn uống ngủ chơi học đọc viết
đỏ vàng xanh tím trắng đen hồng nâu
một hai ba bốn năm sáu bảy tám chín mười
trường lớp thầy cô bạn trò sách giáo khoa
quê hương tổ quốc việt nam hà nội huế sài gòn
khuya sớm trưa chiều tối ngày đêm tuần tháng năm
nghe nghĩ nghỉ nghiêng nguyên nguồn người ngoài ngày ngủ
yêu yên ý ếch ách ích uống uốn ướt ước
quyển quyết khuyên thuyền tuyết huyện luyện chuyện
hoàng hoạt hoán khoẻ khỏe thuỷ thủy hòa hoà hóa
giặt giường giúp giỏi giá gió gìn
sạch sẽ gọn gàng đẹp xinh tươi vui buồn
xe đạp máy bay tàu thủy ô tô
bánh mì cơm phở bún cháo canh sữa nước trà
''';
    final words =
        corpus.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toSet();
    test('all ${words.length} words parse without issues', () {
      final failures = <String>[];
      for (final w in words) {
        final r = parseSyllable(w);
        if (!r.isValid) failures.add('$w: ${r.issues.join(', ')}');
      }
      expect(failures, isEmpty);
    });
    test('every parsed word re-renders to a valid tone style', () {
      for (final w in words) {
        final s = parseSyllable(w).syllable!;
        final a = s.render();
        final b = s.render(style: ToneMarkStyle.traditional);
        expect(w == a || w == b, isTrue, reason: w);
      }
    });
  });
}
