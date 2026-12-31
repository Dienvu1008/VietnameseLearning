import 'syllable.dart';

/// A rule in this engine that encodes a teaching or orthographic choice rather
/// than a fact every textbook agrees on. These are the points a Vietnamese
/// literacy educator must confirm (see PHONICS_EDUCATIONAL_REVIEW.md).
///
/// "Valid" and "suitable as a teaching example" are different questions. The
/// parser answers the first. These points flag the second.
class ReviewPoint {
  const ReviewPoint(
      {required this.id,
      required this.topic,
      required this.currentBehaviour,
      required this.question});

  final String id;
  final String topic;

  /// What the engine does today.
  final String currentBehaviour;

  /// What an educator needs to decide.
  final String question;
}

const List<ReviewPoint> reviewPoints = [
  ReviewPoint(
    id: 'tone-placement',
    topic: 'Tone mark on oa, oe, uy without a final consonant',
    currentBehaviour:
        'Both conventions (hòa/hoà, thủy/thuỷ) parse. Content chooses how to display with toneMarkStyle (default modern).',
    question:
        'Which convention should the pack for the target school or textbook use, and should the app show the other form at all?',
  ),
  ReviewPoint(
    id: 'medial-analysis',
    topic: 'Medial o/u analysed as a separate part',
    currentBehaviour:
        'In hoa, thuyền, khuya the glide is stored as a medial between the initial and the nucleus; the rhyme (vần) includes it.',
    question:
        'Does the target method teach oa, oe, uy, uyê as units of the rhyme, or the glide as a separate step?',
  ),
  ReviewPoint(
    id: 'gi-digraph',
    topic: 'gi as one initial consonant',
    currentBehaviour:
        'gi is an initial consonant before a vowel (giá). In gì, gìn and giếng the engine stores g + i / g + iê.',
    question:
        'How is gi taught when the i is also the vowel (gì), and is the g + iê analysis of giếng acceptable for teaching?',
  ),
  ReviewPoint(
    id: 'qu-onset',
    topic: 'qu as one initial consonant',
    currentBehaviour:
        'qu is a single onset, so quả has onset qu and nucleus ả, with no medial u.',
    question: 'Does the target method teach qu as a unit, or q + u?',
  ),
  ReviewPoint(
    id: 'c-k-q-spelling',
    topic: 'c, k and q for the same sound',
    currentBehaviour:
        'The parser enforces the spelling rules (k before i, e, ê, y; c elsewhere; qu always).',
    question:
        'In which order are these taught, and are "k" examples such as kẹo suitable early in Grade 1?',
  ),
  ReviewPoint(
    id: 'open-closed-diphthong',
    topic: 'ia/ua/ưa versus iê/uô/ươ',
    currentBehaviour:
        'A diphthong with no final is spelled ia, ua, ưa (ya after a glide); with a final it is iê, uô, ươ (yê).',
    question:
        'Are these taught as two spellings of one sound, or as separate rhymes?',
  ),
  ReviewPoint(
    id: 'loan-or-rare-rhyme',
    topic: 'Rare, onomatopoeic or loan rhymes',
    currentBehaviour:
        'The inventory accepts e+c, e+ng and an initial p for words such as séc, xẻng and pin. oo and uu are rejected.',
    question:
        'Should such syllables ever appear in teaching content for Grade 1, and which exact set is acceptable?',
  ),
  ReviewPoint(
    id: 'inventory-permissive',
    topic: 'The rhyme inventory is a permissive orthographic list',
    currentBehaviour:
        'It was checked against a corpus of common words, not against an authoritative list of Vietnamese rhymes.',
    question:
        'Provide the authoritative list (or confirm this one) so that invalid combinations can be rejected rather than tolerated.',
  ),
  ReviewPoint(
    id: 'y-versus-i',
    topic: 'y and i for the same vowel',
    currentBehaviour:
        'Both parse in every position they can occur. Usage (ly/li, ky/ki) is not judged.',
    question:
        'Which spelling should content use for Sino-Vietnamese words, and should the app mark the variant?',
  ),
];

/// A flag attached to one syllable because it depends on a [ReviewPoint].
class SuitabilityNote {
  const SuitabilityNote(this.pointId, this.detail);

  final String pointId;
  final String detail;
}

/// Which review points a syllable depends on. An empty list means the syllable
/// uses only choices that need no special confirmation. It does **not** mean
/// the syllable has been approved: nothing has.
List<SuitabilityNote> suitabilityNotes(Syllable s) {
  final notes = <SuitabilityNote>[];
  void add(String id, String detail) => notes.add(SuitabilityNote(id, detail));

  if (s.medial.isNotEmpty)
    add('medial-analysis', 'medial "${s.medial}" before "${s.nucleus}"');
  if (s.medial.isNotEmpty &&
      s.coda.isEmpty &&
      s.tone.index != 0 &&
      (s.nucleus == 'a' || s.nucleus == 'e' || s.nucleus == 'y')) {
    add('tone-placement', 'open ${s.medial}${s.nucleus} with a tone mark');
  }
  if (s.onset == 'gi' || (s.onset == 'g' && s.nucleus.startsWith('i')))
    add('gi-digraph', 'gi as part of ${s.skeleton}');
  if (s.onset == 'qu') add('qu-onset', 'qu as one initial consonant');
  if (s.onset == 'k') add('c-k-q-spelling', 'k before ${s.medial}${s.nucleus}');
  if (const {'ia', 'ya', 'ua', 'ưa', 'iê', 'yê', 'uô', 'ươ'}
      .contains(s.nucleus)) {
    add('open-closed-diphthong', 'diphthong ${s.nucleus}');
  }
  if (s.onset == 'p' ||
      (s.nucleus == 'e' && (s.coda == 'c' || s.coda == 'ng'))) {
    add('loan-or-rare-rhyme',
        s.onset == 'p' ? 'initial p' : 'rhyme e+${s.coda}');
  }
  if (s.nucleus == 'y' &&
      s.onset.isNotEmpty &&
      s.medial.isEmpty &&
      s.onset != 'qu') {
    add('y-versus-i', 'y after ${s.onset}');
  }
  return notes;
}
