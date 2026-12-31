/// Vietnamese Unicode handling without `dart:ui` or ICU.
///
/// Dart's core library has no NFC/NFD normalization, so this file contains a
/// small, closed composition table for the Vietnamese vowel letters. All
/// content in this project is stored in NFC (precomposed) form.
library;

/// The six Vietnamese tones. The order is the conventional teaching order
/// (ngang, huyền, sắc, hỏi, ngã, nặng) and matches the rows of the vowel table.
enum Tone {
  ngang('ngang', ''),
  huyen('huyền', '\u0300'),
  sac('sắc', '\u0301'),
  hoi('hỏi', '\u0309'),
  nga('ngã', '\u0303'),
  nang('nặng', '\u0323');

  const Tone(this.vietnameseName, this.combiningMark);

  /// Name as taught in Vietnamese schools.
  final String vietnameseName;

  /// Unicode combining mark (empty for [ngang]).
  final String combiningMark;

  /// Tones that are the only ones allowed on a syllable ending in p, t, c, ch.
  bool get allowedOnStopFinal => this == sac || this == nang;

  static Tone? fromName(String name) {
    for (final t in Tone.values) {
      if (t.name == name || t.vietnameseName == name) return t;
    }
    return null;
  }
}

/// Toneless vowel letters, lowercase, in precomposed form.
const String vowelLetters = 'aăâeêioôơuưy';

/// Rows: [ngang, huyền, sắc, hỏi, ngã, nặng] for each lowercase vowel.
const Map<String, String> _toneRows = {
  'a': 'aàáảãạ',
  'ă': 'ăằắẳẵặ',
  'â': 'âầấẩẫậ',
  'e': 'eèéẻẽẹ',
  'ê': 'êềếểễệ',
  'i': 'iìíỉĩị',
  'o': 'oòóỏõọ',
  'ô': 'ôồốổỗộ',
  'ơ': 'ơờớởỡợ',
  'u': 'uùúủũụ',
  'ư': 'ưừứửữự',
  'y': 'yỳýỷỹỵ',
};

/// Plain letter + modifier for letters that carry one.
const Map<String, (String, String)> _modifiers = {
  'ă': ('a', '\u0306'),
  'â': ('a', '\u0302'),
  'ê': ('e', '\u0302'),
  'ô': ('o', '\u0302'),
  'ơ': ('o', '\u031B'),
  'ư': ('u', '\u031B'),
};

final Map<String, (String, Tone)> _decompose = _buildDecompose();
final Map<String, String> _composeKey = _buildComposeKey();

Map<String, (String, Tone)> _buildDecompose() {
  final map = <String, (String, Tone)>{};
  _toneRows.forEach((base, row) {
    final chars = row.runes.map(String.fromCharCode).toList();
    for (var i = 0; i < Tone.values.length; i++) {
      map[chars[i]] = (base, Tone.values[i]);
    }
  });
  return map;
}

/// Key: plainLetter + modifier mark + tone mark -> precomposed letter.
Map<String, String> _buildComposeKey() {
  final map = <String, String>{};
  _decompose.forEach((char, value) {
    final (base, tone) = value;
    final mod = _modifiers[base];
    final plain = mod?.$1 ?? base;
    final modMark = mod?.$2 ?? '';
    map['$plain$modMark${tone.combiningMark}'] = char;
  });
  return map;
}

const Set<int> _combiningMarks = {
  0x0300,
  0x0301,
  0x0302,
  0x0303,
  0x0306,
  0x0309,
  0x031B,
  0x0323
};

/// Returns true when [char] (a single lowercase or uppercase letter) is a
/// Vietnamese vowel in any tone.
bool isVowelChar(String char) => _decompose.containsKey(char.toLowerCase());

/// Splits a vowel letter into its toneless form and tone.
/// Returns `null` when [char] is not a Vietnamese vowel (case-insensitive).
(String, Tone)? splitTone(String char) {
  final lower = char.toLowerCase();
  final hit = _decompose[lower];
  if (hit == null) return null;
  final (base, tone) = hit;
  return (char == lower ? base : base.toUpperCase(), tone);
}

/// Applies [tone] to a toneless vowel letter. Returns `null` when [vowel]
/// is not one of the twelve vowel letters.
String? applyTone(String vowel, Tone tone) {
  final lower = vowel.toLowerCase();
  final row = _toneRows[lower];
  if (row == null) return null;
  final chars = row.runes.map(String.fromCharCode).toList();
  final result = chars[tone.index];
  return vowel == lower ? result : result.toUpperCase();
}

/// Removes the tone from every vowel in [text] and returns the result.
String stripTones(String text) {
  final buf = StringBuffer();
  for (final r in text.runes) {
    final ch = String.fromCharCode(r);
    final s = splitTone(ch);
    buf.write(s == null ? ch : s.$1);
  }
  return buf.toString();
}

/// Composes decomposed (NFD-style) Vietnamese text into NFC.
///
/// Only Vietnamese vowel combinations are composed. Combining marks that do
/// not form a Vietnamese letter are kept as they are so that [unicodeProblems]
/// can report them.
String normalizeVietnamese(String text) {
  final out = <String>[];
  final pendingMarks = <int>[];
  String? base;

  void flush() {
    if (base == null) return;
    out.add(_composeWithMarks(base!, pendingMarks));
    base = null;
    pendingMarks.clear();
  }

  for (final r in text.runes) {
    if (_combiningMarks.contains(r)) {
      if (base == null) {
        out.add(String.fromCharCode(r));
      } else {
        pendingMarks.add(r);
      }
      continue;
    }
    flush();
    base = String.fromCharCode(r);
  }
  flush();
  return out.join();
}

String _composeWithMarks(String base, List<int> marks) {
  if (marks.isEmpty) return base;
  final lower = base.toLowerCase();
  // Start from a possibly precomposed letter and merge in extra marks.
  var plain = lower;
  var modMark = '';
  var tone = Tone.ngang;
  final known = _decompose[lower];
  if (known != null) {
    final (toneless, t) = known;
    final mod = _modifiers[toneless];
    plain = mod?.$1 ?? toneless;
    modMark = mod?.$2 ?? '';
    tone = t;
  }
  var ok = true;
  for (final m in marks) {
    final s = String.fromCharCode(m);
    if (m == 0x0302 || m == 0x0306 || m == 0x031B) {
      if (modMark.isNotEmpty) ok = false;
      modMark = s;
    } else {
      if (tone != Tone.ngang) ok = false;
      tone = Tone.values.firstWhere((t) => t.combiningMark == s);
    }
  }
  if (ok) {
    final composed = _composeKey['$plain$modMark${tone.combiningMark}'];
    if (composed != null) {
      return base == lower ? composed : composed.toUpperCase();
    }
  }
  // Not a Vietnamese letter: keep the input untouched.
  return base + marks.map(String.fromCharCode).join();
}

/// Letters that may appear in Vietnamese words, lowercase.
const String _consonantLetters = 'bcdđghklmnpqrstvx';

/// True when [char] (single code point, any case) is part of the Vietnamese
/// alphabet used for syllables.
bool isVietnameseLetter(String char) {
  final lower = char.toLowerCase();
  return _consonantLetters.contains(lower) || _decompose.containsKey(lower);
}

/// Describes reasons why [text] is not clean NFC Vietnamese text.
///
/// [allowPunctuation] additionally permits common sentence punctuation.
List<String> unicodeProblems(String text, {bool allowPunctuation = false}) {
  final problems = <String>[];
  if (text.isEmpty) return problems;
  if (normalizeVietnamese(text) != text) {
    problems
        .add('Text is not in NFC form (decomposed or combining marks found).');
  }
  const punctuation = '.,;:!?\'"()-\u2013\u2014\u2026\u2018\u2019\u201C\u201D ';
  final seen = <int>{};
  for (final r in text.runes) {
    if (_combiningMarks.contains(r)) {
      if (seen.add(r)) {
        problems.add(
            'Combining mark U+${r.toRadixString(16).toUpperCase().padLeft(4, '0')} '
            'does not form a Vietnamese letter.');
      }
      continue;
    }
    final ch = String.fromCharCode(r);
    if (r == 0x20 || r == 0x2D) continue; // space and hyphen
    if (isVietnameseLetter(ch)) continue;
    if (allowPunctuation && (punctuation.contains(ch) || _isDigit(r))) continue;
    if (seen.add(r)) {
      problems.add(
          'Character "${_printable(ch)}" (U+${r.toRadixString(16).toUpperCase().padLeft(4, '0')}) '
          'is not allowed here.');
    }
  }
  return problems;
}

bool _isDigit(int r) => r >= 0x30 && r <= 0x39;

String _printable(String ch) => ch.trim().isEmpty ? '(whitespace)' : ch;
