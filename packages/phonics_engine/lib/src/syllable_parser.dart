import 'syllable.dart';
import 'vietnamese_text.dart';

/// Machine-readable reasons a syllable is not valid orthography.
enum SyllableIssueCode {
  empty,
  invalidCharacter,
  notNormalized,
  mixedCase,
  multipleTones,
  unparsable,
  invalidOnset,
  invalidMedial,
  invalidCoda,
  onsetSpelling,
  toneOnStopFinal,
  toneMarkPlacement,
}

class SyllableIssue {
  const SyllableIssue(this.code, this.message);

  final SyllableIssueCode code;
  final String message;

  @override
  String toString() => '${code.name}: $message';
}

/// Result of [parseSyllable]. [syllable] is a best-effort structure and can be
/// non-null even when [issues] is not empty, so callers can show targeted
/// diagnostics. Use [isValid] to decide whether the syllable is acceptable.
class SyllableParseResult {
  const SyllableParseResult(this.syllable, this.issues);

  final Syllable? syllable;
  final List<SyllableIssue> issues;

  bool get isValid => syllable != null && issues.isEmpty;
}

const _onsets = [
  'ngh', 'ng', 'nh', 'ph', 'th', 'tr', 'gh', 'gi', 'kh', 'ch', 'qu', //
  'b', 'c', 'd', 'đ', 'g', 'h', 'k', 'l', 'm', 'n', 'p', 'r', 's', 't', 'v',
  'x',
];

const _codas = ['ng', 'nh', 'ch', 'c', 'm', 'n', 'p', 't', 'i', 'y', 'o', 'u'];

const _nuclei = [
  'iê', 'yê', 'ia', 'ya', 'uô', 'ua', 'ươ', 'ưa', //
  'a', 'ă', 'â', 'e', 'ê', 'i', 'o', 'ô', 'ơ', 'u', 'ư', 'y',
];

/// Allowed codas per nucleus. The empty string means "open syllable".
///
/// This is a permissive description of standard Vietnamese rhymes (vần), checked
/// against a corpus in the tests. It is orthographic, not an official list.
const Map<String, Set<String>> _nucleusCodas = {
  'a': {'', 'c', 'ch', 'i', 'm', 'n', 'ng', 'nh', 'o', 'p', 't', 'u', 'y'},
  'ă': {'c', 'm', 'n', 'ng', 'p', 't'},
  'â': {'c', 'm', 'n', 'ng', 'p', 't', 'u', 'y'},
  'e': {'', 'c', 'm', 'n', 'ng', 'o', 'p', 't'},
  'ê': {'', 'ch', 'm', 'n', 'nh', 'p', 't', 'u'},
  'i': {'', 'ch', 'm', 'n', 'nh', 'p', 't', 'u'},
  'y': {'', 'ch', 'nh', 't', 'u'},
  'o': {'', 'c', 'i', 'm', 'n', 'ng', 'p', 't'},
  'ô': {'', 'c', 'i', 'm', 'n', 'ng', 'p', 't'},
  'ơ': {'', 'i', 'm', 'n', 'p', 't'},
  'u': {'', 'c', 'i', 'm', 'n', 'ng', 'p', 't'},
  'ư': {'', 'c', 'i', 'ng', 'm', 'n', 't', 'u'},
  'ia': {''},
  'ya': {''},
  'ua': {''},
  'ưa': {''},
  'iê': {'c', 'm', 'n', 'ng', 'p', 't', 'u'},
  'yê': {'c', 'm', 'n', 'ng', 'p', 't', 'u'},
  'uô': {'c', 'i', 'm', 'n', 'ng', 'p', 't'},
  'ươ': {'c', 'i', 'm', 'n', 'ng', 'p', 't', 'u'},
};

/// Nuclei that may follow a medial glyph. `qu` consumes its own `u`.
const Map<String, Set<String>> _medialNuclei = {
  'o': {'a', 'ă', 'e'},
  'u': {'â', 'ê', 'ơ', 'y', 'ya', 'yê'},
};

const _frontVowelStarts = {'i', 'e', 'ê', 'y'};

/// Parses one written syllable into its components.
///
/// The text may be lower-case, UPPER-CASE or Capitalized, and may use either
/// tone-mark convention for `oa`, `oe`, `uy`. Text must be a single syllable
/// without spaces.
SyllableParseResult parseSyllable(String input) {
  final issues = <SyllableIssue>[];
  if (input.isEmpty) {
    return const SyllableParseResult(
      null,
      [SyllableIssue(SyllableIssueCode.empty, 'Syllable is empty.')],
    );
  }
  final text = normalizeVietnamese(input);
  if (text != input) {
    issues.add(const SyllableIssue(
      SyllableIssueCode.notNormalized,
      'Syllable is not in NFC form.',
    ));
  }
  for (final r in text.runes) {
    if (!isVietnameseLetter(String.fromCharCode(r))) {
      return SyllableParseResult(
        null,
        [
          ...issues,
          SyllableIssue(
            SyllableIssueCode.invalidCharacter,
            'Character "${String.fromCharCode(r)}" is not a Vietnamese letter.',
          ),
        ],
      );
    }
  }

  final casing = _detectCasing(text);
  if (casing == null) {
    return SyllableParseResult(
      null,
      [
        ...issues,
        const SyllableIssue(SyllableIssueCode.mixedCase,
            'Mixed letter case inside a syllable.'),
      ],
    );
  }

  // Remove tone marks, remembering which tone was seen.
  final lower = text.toLowerCase();
  var tone = Tone.ngang;
  var toneCount = 0;
  final skeletonBuf = StringBuffer();
  for (final r in lower.runes) {
    final ch = String.fromCharCode(r);
    final split = splitTone(ch);
    if (split == null) {
      skeletonBuf.write(ch);
    } else {
      skeletonBuf.write(split.$1);
      if (split.$2 != Tone.ngang) {
        tone = split.$2;
        toneCount++;
      }
    }
  }
  if (toneCount > 1) {
    return SyllableParseResult(
      null,
      [
        ...issues,
        const SyllableIssue(
            SyllableIssueCode.multipleTones, 'More than one tone mark.'),
      ],
    );
  }
  final skeleton = skeletonBuf.toString();

  final candidates = _candidates(skeleton);
  if (candidates.isEmpty) {
    return SyllableParseResult(
      null,
      [
        ...issues,
        SyllableIssue(SyllableIssueCode.unparsable,
            'Cannot find vowel structure in "$input".'),
      ],
    );
  }

  Syllable? best;
  List<SyllableIssue>? bestIssues;
  for (final c in candidates) {
    final s = Syllable(
      onset: c.$1,
      medial: c.$2,
      nucleus: c.$3,
      coda: c.$4,
      tone: tone,
      casing: casing,
    );
    final found = _check(s);
    if (bestIssues == null || found.length < bestIssues.length) {
      best = s;
      bestIssues = found;
      if (found.isEmpty) break;
    }
  }
  issues.addAll(bestIssues!);

  // Tone-mark placement: accept only the two documented conventions.
  if (issues.isEmpty && tone != Tone.ngang) {
    final modern = best!.render(style: ToneMarkStyle.modern);
    final traditional = best.render(style: ToneMarkStyle.traditional);
    if (text != modern && text != traditional) {
      issues.add(SyllableIssue(
        SyllableIssueCode.toneMarkPlacement,
        'Tone mark is on the wrong letter; expected "$modern" or "$traditional".',
      ));
    }
  }
  return SyllableParseResult(best, issues);
}

Casing? _detectCasing(String text) {
  final upper = text.toUpperCase();
  final lower = text.toLowerCase();
  if (text == lower) return Casing.lower;
  if (text == upper) return Casing.upper;
  final first = text.substring(0, 1);
  if (first == first.toUpperCase() && text.substring(1) == lower.substring(1)) {
    return Casing.capitalized;
  }
  return null;
}

/// All structural splits (onset, medial, nucleus, coda) of [skeleton].
List<(String, String, String, String)> _candidates(String skeleton) {
  final result = <(String, String, String, String)>[];
  for (final onset in _onsetOptions(skeleton)) {
    final afterOnset = skeleton.substring(onset.length);
    final medialOptions = onset == 'qu' ? const [''] : const ['', 'o', 'u'];
    for (final medial in medialOptions) {
      if (!afterOnset.startsWith(medial)) continue;
      final afterMedial = afterOnset.substring(medial.length);
      for (final nucleus in _nuclei) {
        if (!afterMedial.startsWith(nucleus)) continue;
        final coda = afterMedial.substring(nucleus.length);
        if (coda.isEmpty || _codas.contains(coda)) {
          result.add((onset, medial, nucleus, coda));
        }
      }
    }
  }
  return result;
}

List<String> _onsetOptions(String s) {
  final options = <String>[];
  if (s.startsWith('gi')) {
    final rest = s.substring(2);
    // "gi" is a digraph before a vowel (giá), otherwise it is g + i (gì, gìn).
    if (rest.isNotEmpty && vowelLetters.contains(rest[0])) options.add('gi');
    options.add('g');
    return options;
  }
  for (final o in _onsets) {
    if (s.startsWith(o)) {
      options.add(o);
      break; // _onsets is ordered longest first
    }
  }
  if (options.isEmpty) options.add(''); // vowel-initial syllable
  return options;
}

List<SyllableIssue> _check(Syllable s) {
  final issues = <SyllableIssue>[];
  final codas = _nucleusCodas[s.nucleus];
  if (codas == null || !codas.contains(s.coda)) {
    issues.add(SyllableIssue(
      SyllableIssueCode.invalidCoda,
      'Final "${s.coda}" cannot follow "${s.nucleus}".',
    ));
  }
  if (s.medial.isNotEmpty) {
    final allowed = _medialNuclei[s.medial];
    if (allowed == null || !allowed.contains(s.nucleus)) {
      issues.add(SyllableIssue(
        SyllableIssueCode.invalidMedial,
        'Medial "${s.medial}" cannot precede "${s.nucleus}".',
      ));
    }
  }
  if (s.onset == 'qu' && s.medial.isNotEmpty) {
    issues.add(const SyllableIssue(
        SyllableIssueCode.invalidMedial, 'No medial after "qu".'));
  }
  // Spelling of /k/, /g/, /ŋ/ depends on the following letter.
  final next = (s.medial + s.nucleus).substring(0, 1);
  final front = _frontVowelStarts.contains(next) && s.medial.isEmpty;
  switch (s.onset) {
    case 'c':
      if (front) {
        issues.add(const SyllableIssue(SyllableIssueCode.onsetSpelling,
            '"c" cannot precede i, e, ê, y; use "k".'));
      }
    case 'k':
      if (!front) {
        issues.add(const SyllableIssue(SyllableIssueCode.onsetSpelling,
            '"k" is only written before i, e, ê, y.'));
      }
    case 'gh':
    case 'ngh':
      if (!front || next == 'y') {
        issues.add(SyllableIssue(SyllableIssueCode.onsetSpelling,
            '"${s.onset}" is only written before i, e, ê.'));
      }
    case 'g':
      // "gi" is a digraph (gì, giêng), so g + i/iê/ia is allowed.
      if (front && next != 'i') {
        issues.add(const SyllableIssue(SyllableIssueCode.onsetSpelling,
            '"g" cannot precede e, ê, y; use "gh".'));
      }
    case 'ng':
      if (front) {
        issues.add(const SyllableIssue(
          SyllableIssueCode.onsetSpelling,
          '"ng" cannot precede i, e, ê, y; use "ngh".',
        ));
      }
  }
  if (const {'p', 't', 'c', 'ch'}.contains(s.coda) &&
      !s.tone.allowedOnStopFinal) {
    issues.add(SyllableIssue(
      SyllableIssueCode.toneOnStopFinal,
      'A syllable ending in "${s.coda}" can only carry sắc or nặng.',
    ));
  }
  return issues;
}
