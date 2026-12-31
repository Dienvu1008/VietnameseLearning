import 'syllable.dart';
import 'syllable_parser.dart';

/// Points at part of a [Word]: one part of one syllable, or the whole word.
class SpanTarget {
  const SpanTarget({this.syllable, this.part = SyllablePart.syllable});

  /// A target covering the complete word text, including separators.
  const SpanTarget.word()
      : syllable = null,
        part = SyllablePart.syllable;

  /// Zero-based syllable index, or `null` for the whole word.
  final int? syllable;
  final SyllablePart part;

  bool get isWord => syllable == null;

  @override
  bool operator ==(Object other) =>
      other is SpanTarget && other.syllable == syllable && other.part == part;

  @override
  int get hashCode => Object.hash(syllable, part);

  @override
  String toString() => isWord ? 'word' : 'syllable[$syllable].${part.name}';
}

/// A word or short phrase made of one or more syllables.
///
/// Syllables are separated by a space or a hyphen in the written text.
class Word {
  Word._(this.text, this.syllables, this._offsets, this._styles);

  /// Written text exactly as given (NFC).
  final String text;
  final List<Syllable> syllables;
  final List<int> _offsets;
  final List<ToneMarkStyle> _styles;

  int get syllableCount => syllables.length;

  /// Character range of a target inside [text]. Returns `null` when the
  /// syllable index is out of range.
  TextRange? rangeOf(SpanTarget target) {
    if (target.isWord) return TextRange(0, text.length);
    final i = target.syllable!;
    if (i < 0 || i >= syllables.length) return null;
    final spans = syllables[i].spans(style: _styles[i]);
    return spans[target.part]!.shift(_offsets[i]);
  }

  /// The text covered by [target].
  String? textOf(SpanTarget target) => rangeOf(target)?.slice(text);
}

class WordParseResult {
  const WordParseResult(this.word, this.issues);

  final Word? word;

  /// Issues keyed by syllable index (empty when the word is valid).
  final Map<int, List<SyllableIssue>> issues;

  bool get isValid => word != null && issues.isEmpty;
}

/// Parses text such as `con cá` or `bánh mì` into syllables.
WordParseResult parseWord(String text) {
  if (text.trim().isEmpty) {
    return const WordParseResult(null, {
      0: [SyllableIssue(SyllableIssueCode.empty, 'Word is empty.')],
    });
  }
  final syllables = <Syllable>[];
  final offsets = <int>[];
  final styles = <ToneMarkStyle>[];
  final issues = <int, List<SyllableIssue>>{};
  var pos = 0;
  var index = 0;
  final pattern = RegExp(r'[^\s\-]+');
  for (final m in pattern.allMatches(text)) {
    final raw = m.group(0)!;
    final result = parseSyllable(raw);
    if (result.issues.isNotEmpty) issues[index] = result.issues;
    final syl = result.syllable;
    if (syl == null) {
      index++;
      continue;
    }
    pos = m.start;
    var style = ToneMarkStyle.modern;
    if (syl.render(style: ToneMarkStyle.traditional) == raw &&
        syl.render(style: ToneMarkStyle.modern) != raw) {
      style = ToneMarkStyle.traditional;
    }
    syllables.add(syl);
    offsets.add(pos);
    styles.add(style);
    index++;
  }
  if (syllables.length != index) {
    return WordParseResult(null, issues);
  }
  return WordParseResult(Word._(text, syllables, offsets, styles), issues);
}
