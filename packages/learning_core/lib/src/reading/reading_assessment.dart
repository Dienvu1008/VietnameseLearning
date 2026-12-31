import 'package:phonics_engine/phonics_engine.dart';

enum WordMatch {
  /// Same word, same tones.
  exact,

  /// Same letters but a different tone mark (for example "ma" vs "má").
  toneDiffers,

  /// A different word was recognised in this position.
  different,

  /// An expected word was not recognised.
  missing,

  /// A word was recognised that is not in the text.
  extra,
}

class WordAlignment {
  const WordAlignment({this.expected, this.recognized, required this.match});

  final String? expected;
  final String? recognized;
  final WordMatch match;
}

/// Splits text into lower-case words without punctuation. Tone marks are kept.
List<String> tokenizeWords(String text) {
  final cleaned = normalizeVietnamese(text)
      .toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}\p{M}\s-]', unicode: true), ' ');
  return cleaned.split(RegExp(r'[\s-]+')).where((w) => w.isNotEmpty).toList();
}

/// Aligns recognised words with the expected words (minimum edit distance).
List<WordAlignment> alignWords(String expected, String recognized) {
  final a = tokenizeWords(expected);
  final b = tokenizeWords(recognized);
  const exactCost = 0.0;
  const toneCost = 0.5;
  const diffCost = 1.0;
  const gapCost = 1.0;

  final cost =
      List.generate(a.length + 1, (_) => List<double>.filled(b.length + 1, 0));
  for (var i = 1; i <= a.length; i++) {
    cost[i][0] = i * gapCost;
  }
  for (var j = 1; j <= b.length; j++) {
    cost[0][j] = j * gapCost;
  }
  double sub(String x, String y) {
    if (x == y) return exactCost;
    if (stripTones(x) == stripTones(y)) return toneCost;
    return diffCost;
  }

  for (var i = 1; i <= a.length; i++) {
    for (var j = 1; j <= b.length; j++) {
      final s = cost[i - 1][j - 1] + sub(a[i - 1], b[j - 1]);
      final d = cost[i - 1][j] + gapCost;
      final ins = cost[i][j - 1] + gapCost;
      cost[i][j] = [s, d, ins].reduce((x, y) => x < y ? x : y);
    }
  }

  final out = <WordAlignment>[];
  var i = a.length;
  var j = b.length;
  while (i > 0 || j > 0) {
    if (i > 0 &&
        j > 0 &&
        cost[i][j] == cost[i - 1][j - 1] + sub(a[i - 1], b[j - 1])) {
      final x = a[i - 1];
      final y = b[j - 1];
      out.add(
        WordAlignment(
          expected: x,
          recognized: y,
          match: x == y
              ? WordMatch.exact
              : (stripTones(x) == stripTones(y)
                  ? WordMatch.toneDiffers
                  : WordMatch.different),
        ),
      );
      i--;
      j--;
    } else if (i > 0 && cost[i][j] == cost[i - 1][j] + gapCost) {
      out.add(WordAlignment(expected: a[i - 1], match: WordMatch.missing));
      i--;
    } else {
      out.add(WordAlignment(recognized: b[j - 1], match: WordMatch.extra));
      j--;
    }
  }
  return out.reversed.toList();
}

enum ReadingLevel { wonderful, good, keepPracticing, noSpeechHeard }

/// Feedback from comparing a transcript with the expected text.
///
/// This measures what the speech recogniser wrote down, not how well the
/// child pronounced anything. A correct pronunciation can be mis-transcribed
/// and a wrong one can be transcribed as the expected word.
class ReadingFeedback {
  const ReadingFeedback({
    required this.alignment,
    required this.exactRatio,
    required this.lenientRatio,
    required this.level,
  });

  final List<WordAlignment> alignment;

  /// Share of expected words recognised exactly (tones included).
  final double exactRatio;

  /// Share recognised exactly or with only a tone difference.
  final double lenientRatio;
  final ReadingLevel level;

  /// Always true: this assessment is text comparison, not acoustic scoring.
  bool get isExperimental => true;

  Iterable<WordAlignment> get toRevisit =>
      alignment.where((a) => a.expected != null && a.match != WordMatch.exact);
}

class ReadingAssessor {
  const ReadingAssessor({this.wonderfulAt = 0.9, this.goodAt = 0.6});

  final double wonderfulAt;
  final double goodAt;

  ReadingFeedback assess(String expected, String transcript) {
    final expectedWords = tokenizeWords(expected);
    if (tokenizeWords(transcript).isEmpty) {
      return ReadingFeedback(
        alignment: [
          for (final w in expectedWords)
            WordAlignment(expected: w, match: WordMatch.missing)
        ],
        exactRatio: 0,
        lenientRatio: 0,
        level: ReadingLevel.noSpeechHeard,
      );
    }
    final alignment = alignWords(expected, transcript);
    final exact = alignment.where((a) => a.match == WordMatch.exact).length;
    final lenient = alignment
        .where((a) =>
            a.match == WordMatch.exact || a.match == WordMatch.toneDiffers)
        .length;
    final n = expectedWords.isEmpty ? 1 : expectedWords.length;
    final lenientRatio = lenient / n;
    return ReadingFeedback(
      alignment: alignment,
      exactRatio: exact / n,
      lenientRatio: lenientRatio,
      level: lenientRatio >= wonderfulAt
          ? ReadingLevel.wonderful
          : (lenientRatio >= goodAt
              ? ReadingLevel.good
              : ReadingLevel.keepPracticing),
    );
  }
}
