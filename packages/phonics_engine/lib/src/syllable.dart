import 'vietnamese_text.dart';

/// Structural parts of a Vietnamese syllable that teaching sequences can target.
///
/// `rhyme` is the whole "vần": medial + nucleus + coda.
enum SyllablePart {
  onset,
  medial,
  nucleus,
  coda,
  rhyme,
  tone,
  syllable;

  static SyllablePart? fromName(String name) {
    for (final p in SyllablePart.values) {
      if (p.name == name) return p;
    }
    return null;
  }
}

/// Where the tone mark is placed on `oa`, `oe`, `uy` without a final.
///
/// Both conventions are in real use: `hòa, thủy` (modern) and `hoà, thuỷ`
/// (traditional). Which one is shown is a content/curriculum choice.
enum ToneMarkStyle { modern, traditional }

/// Letter case pattern of a syllable as written.
enum Casing { lower, upper, capitalized }

/// Half-open character range `[start, end)` inside a rendered string.
class TextRange {
  const TextRange(this.start, this.end);

  final int start;
  final int end;

  bool get isEmpty => start >= end;
  int get length => end - start;

  String slice(String text) => text.substring(start, end);

  TextRange shift(int offset) => TextRange(start + offset, end + offset);

  @override
  bool operator ==(Object other) =>
      other is TextRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => '[$start,$end)';
}

/// One Vietnamese syllable, stored as separate orthographic components.
///
/// Components are lowercase, toneless, precomposed letters. The written form
/// is produced by [render]; the original text is not stored, which keeps the
/// model independent of tone-mark placement.
class Syllable {
  const Syllable({
    required this.onset,
    required this.medial,
    required this.nucleus,
    required this.coda,
    required this.tone,
    this.casing = Casing.lower,
  });

  final String onset;
  final String medial;
  final String nucleus;
  final String coda;
  final Tone tone;
  final Casing casing;

  /// Medial + nucleus + coda (Vietnamese "vần").
  String get rhyme => '$medial$nucleus$coda';

  /// Toneless lowercase letters.
  String get skeleton => '$onset$medial$nucleus$coda';

  /// Index (within [skeleton] / the rendered text) of the letter that carries
  /// the tone mark, or `null` for [Tone.ngang].
  int? toneIndex(ToneMarkStyle style) {
    if (tone == Tone.ngang) return null;
    final nucleusStart = onset.length + medial.length;
    if (_twoLetterGlides.contains(nucleus)) {
      // Closed diphthongs iê uô ươ yê: mark on the second letter.
      // Open diphthongs ia ua ưa ya: mark on the first letter.
      return coda.isEmpty ? nucleusStart : nucleusStart + 1;
    }
    if (nucleus.length == 2 && _openGlides.contains(nucleus)) {
      return nucleusStart;
    }
    if (style == ToneMarkStyle.modern &&
        medial.isNotEmpty &&
        coda.isEmpty &&
        (nucleus == 'a' || nucleus == 'e' || nucleus == 'y')) {
      return onset.length; // hòa, khỏe, thủy
    }
    return nucleusStart;
  }

  static const _twoLetterGlides = {'iê', 'yê', 'uô', 'ươ'};
  static const _openGlides = {'ia', 'ya', 'ua', 'ưa'};

  /// Written NFC form.
  String render({ToneMarkStyle style = ToneMarkStyle.modern}) {
    final letters = skeleton.split('');
    final idx = toneIndex(style);
    if (idx != null) {
      final toned = applyTone(letters[idx], tone);
      if (toned != null) letters[idx] = toned;
    }
    final text = letters.join();
    switch (casing) {
      case Casing.lower:
        return text;
      case Casing.upper:
        return text.toUpperCase();
      case Casing.capitalized:
        return text.substring(0, 1).toUpperCase() + text.substring(1);
    }
  }

  /// Character ranges of each part inside [render]'s output.
  Map<SyllablePart, TextRange> spans(
      {ToneMarkStyle style = ToneMarkStyle.modern}) {
    final o = onset.length;
    final m = o + medial.length;
    final n = m + nucleus.length;
    final c = n + coda.length;
    final ti = toneIndex(style);
    return {
      SyllablePart.onset: TextRange(0, o),
      SyllablePart.medial: TextRange(o, m),
      SyllablePart.nucleus: TextRange(m, n),
      SyllablePart.coda: TextRange(n, c),
      SyllablePart.rhyme: TextRange(o, c),
      SyllablePart.tone:
          ti == null ? const TextRange(0, 0) : TextRange(ti, ti + 1),
      SyllablePart.syllable: TextRange(0, c),
    };
  }

  Syllable copyWith({Tone? tone, Casing? casing}) => Syllable(
        onset: onset,
        medial: medial,
        nucleus: nucleus,
        coda: coda,
        tone: tone ?? this.tone,
        casing: casing ?? this.casing,
      );

  /// Orthography-conditioned sound class of the onset. `c`, `k`, `q(u)` all
  /// spell the same consonant; so do `g`/`gh` and `ng`/`ngh`. This is a
  /// spelling-equivalence class, not a phonetic transcription (pronunciation
  /// differs by dialect).
  String get onsetClass => switch (onset) {
        'c' || 'k' || 'q' || 'qu' => 'k',
        'g' || 'gh' => 'g',
        'ng' || 'ngh' => 'ng',
        _ => onset,
      };

  /// Spelling-equivalence class of the nucleus (`iê`, `yê`, `ia`, `ya` share one).
  String get nucleusClass => switch (nucleus) {
        'iê' || 'yê' || 'ia' || 'ya' => 'iê',
        'uô' || 'ua' => 'uô',
        'ươ' || 'ưa' => 'ươ',
        'i' || 'y' => 'i',
        _ => nucleus,
      };

  @override
  bool operator ==(Object other) =>
      other is Syllable &&
      other.onset == onset &&
      other.medial == medial &&
      other.nucleus == nucleus &&
      other.coda == coda &&
      other.tone == tone &&
      other.casing == casing;

  @override
  int get hashCode => Object.hash(onset, medial, nucleus, coda, tone, casing);

  @override
  String toString() =>
      'Syllable(${render()} = [$onset|$medial|$nucleus|$coda]/${tone.name})';
}
