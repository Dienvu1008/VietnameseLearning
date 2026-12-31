import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:phonics_engine/phonics_engine.dart';

import '../timeline/timeline.dart';
import 'content_models.dart';
import 'content_pack.dart';
import '../curriculum/curriculum_models.dart';
import '../curriculum/curriculum_validator.dart';
import '../audio/audio_qa.dart';
import 'content_source.dart';
import 'json_node.dart';

enum Severity { error, warning }

class ValidationIssue {
  const ValidationIssue(this.severity, this.code, this.message, {this.where});

  final Severity severity;

  /// Stable machine-readable code, for example `asset.missing`.
  final String code;
  final String message;
  final String? where;

  @override
  String toString() =>
      '${severity == Severity.error ? 'ERROR' : 'warn '} [$code]${where == null ? '' : ' $where:'} $message';
}

class ValidationReport {
  ValidationReport(this.issues, {this.packId, this.packVersion});

  final List<ValidationIssue> issues;
  final String? packId;
  final String? packVersion;

  Iterable<ValidationIssue> get errors =>
      issues.where((i) => i.severity == Severity.error);
  Iterable<ValidationIssue> get warnings =>
      issues.where((i) => i.severity == Severity.warning);
  bool get isValid => errors.isEmpty;

  String format() {
    final b = StringBuffer(
        'Content pack ${packId ?? '(unreadable)'} ${packVersion ?? ''}\n');
    for (final i in issues) {
      b.writeln(i);
    }
    b.write('${errors.length} error(s), ${warnings.length} warning(s)');
    return b.toString();
  }
}

class ValidatorOptions {
  const ValidatorOptions(
      {this.requireAudio = false,
      this.requireImages = false,
      this.verifyChecksums = true,
      this.analyzeAudio = true});

  /// Treat a missing audio reference on a learnable item as an error. Packs
  /// that are still waiting for recordings keep this off and get warnings.
  final bool requireAudio;
  final bool requireImages;
  final bool verifyChecksums;

  /// Run the technical audio checks (silence, clipping, length, metadata).
  final bool analyzeAudio;
}

const _letterUnits = {
  'ch',
  'gh',
  'gi',
  'kh',
  'ng',
  'ngh',
  'nh',
  'ph',
  'qu',
  'th',
  'tr'
};
final RegExp _semver = RegExp(r'^\d+\.\d+\.\d+([+-][0-9A-Za-z.-]+)?$');
final RegExp _sha256 = RegExp(r'^[0-9a-f]{64}$');

/// Validates a pack without running the app. Used by the CLI and in CI.
Future<ValidationReport> validatePack(ContentSource source,
    {ValidatorOptions options = const ValidatorOptions(),
    Curriculum? curriculum}) async {
  final issues = <ValidationIssue>[];
  void err(String code, String msg, {String? where}) =>
      issues.add(ValidationIssue(Severity.error, code, msg, where: where));
  void warn(String code, String msg, {String? where}) =>
      issues.add(ValidationIssue(Severity.warning, code, msg, where: where));

  late ContentPack pack;
  try {
    pack = await ContentPack.load(source);
  } on UnsupportedContentVersion catch (e) {
    err('manifest.version', e.toString(), where: 'manifest.json');
    return ValidationReport(issues);
  } on ContentFormatException catch (e) {
    err('format', e.message, where: e.path);
    return ValidationReport(issues);
  } on ContentSourceException catch (e) {
    err('file.missing', e.message, where: e.path);
    return ValidationReport(issues);
  }

  final m = pack.manifest;

  // --- identifiers and duplicates
  for (final d in pack.duplicateIds) {
    err('id.duplicate', 'Identifier defined more than once: $d');
  }
  void checkId(String kind, String id) {
    if (!contentIdPattern.hasMatch(id)) {
      err('id.invalid',
          '$kind id "$id" must be lowercase ASCII words joined by . - _',
          where: id);
    }
  }

  checkId('pack', m.id);
  for (final a in m.assets) {
    checkId('asset', a.id);
  }
  for (final id in pack.items.keys) {
    checkId('item', id);
  }
  for (final id in pack.sequences.keys) {
    checkId('sequence', id);
  }
  for (final id in pack.exercises.keys) {
    checkId('exercise', id);
  }
  for (final id in pack.readings.keys) {
    checkId('reading', id);
  }
  for (final l in pack.lessons) {
    checkId('lesson', l.id);
  }

  // --- manifest
  if (!_semver.hasMatch(m.version))
    err('manifest.version', 'Version "${m.version}" is not semantic (x.y.z).');
  if (m.language != 'vi')
    err('manifest.language', 'Language must be "vi" (found "${m.language}").');
  if (m.modes.isEmpty)
    err('manifest.modes', 'At least one learning mode is required.');
  if (m.license.holder.trim().isEmpty || m.license.spdx.trim().isEmpty) {
    err('license.missing', 'License holder and SPDX id are required.');
  }
  if (m.curriculum.official && !m.license.redistributable) {
    warn('license.official',
        'Pack claims an official curriculum but is not marked redistributable.');
  }
  if (m.curriculum.official && m.curriculum.series == 'original-demo') {
    err('curriculum.official',
        'An original demo pack must not claim to be official.');
  }

  // --- assets
  final assetsById = {for (final a in m.assets) a.id: a};
  final referencedAssets = <String>{};
  final unanalysedAudio = <String>[];
  for (final a in m.assets) {
    final where = 'asset ${a.id}';
    if (!_sha256.hasMatch(a.sha256)) {
      err('asset.checksum', 'sha256 must be 64 lowercase hex characters.',
          where: where);
    }
    if (a.license == null && m.license.spdx.trim().isEmpty) {
      err('asset.license', 'Asset has no license information.', where: where);
    }
    if (!await source.exists(a.path)) {
      err('asset.missing', 'File "${a.path}" does not exist.', where: where);
      continue;
    }
    Uint8List? bytes;
    if (options.verifyChecksums && _sha256.hasMatch(a.sha256)) {
      bytes = await source.readBytes(a.path);
      final actual = crypto.sha256.convert(bytes).toString();
      if (actual != a.sha256) {
        err('asset.checksum',
            'Checksum mismatch for "${a.path}" (expected ${a.sha256}, got $actual).',
            where: where);
      }
    }
    if (options.analyzeAudio && a.kind == AssetKind.audio) {
      bytes ??= await source.readBytes(a.path);
      final audit = auditAudioAsset(a, bytes);
      for (final i in audit.issues) {
        if (i.code == 'audio.unanalysed') {
          unanalysedAudio.add(a.id);
        } else {
          issues.add(i);
        }
      }
    }
  }
  if (unanalysedAudio.isNotEmpty) {
    warn('audio.unanalysed',
        '${unanalysedAudio.length} audio file(s) are not WAV and were not analysed: ${unanalysedAudio.take(4).join(', ')}.');
  }

  bool assetOk(String? id, AssetKind kind, String where) {
    if (id == null) return true;
    referencedAssets.add(id);
    final a = assetsById[id];
    if (a == null) {
      err('ref.asset', 'Asset "$id" is not declared in the manifest.',
          where: where);
      return false;
    }
    if (a.kind != kind) {
      err('ref.assetKind',
          'Asset "$id" is ${a.kind.name}, expected ${kind.name}.',
          where: where);
      return false;
    }
    return true;
  }

  void illustrationOk(Illustration? ill, String where) {
    if (ill == null) return;
    assetOk(ill.imageAsset, AssetKind.image, where);
    if (ill.imageAsset == null && (ill.emoji == null || ill.emoji!.isEmpty)) {
      err('illustration.empty', 'Illustration needs an image or an emoji.',
          where: where);
    }
  }

  void mediumOk(Medium med, String where) {
    assetOk(med.audioAsset, AssetKind.audio, where);
    illustrationOk(med.illustration, where);
    if (med.text != null) {
      for (final p in unicodeProblems(med.text!, allowPunctuation: true)) {
        err('unicode', p, where: where);
      }
    }
  }

  // --- lexicon
  final itemsWithoutAudio = <String>[];
  final sentencesWithoutAudio = <String>[];
  for (final item in pack.items.values) {
    final where = 'item ${item.id}';
    for (final p in unicodeProblems(item.text)) {
      err('unicode', p, where: where);
    }
    if (item.text.trim().isEmpty)
      err('item.text', 'Item text is empty.', where: where);
    switch (item.kind) {
      case ItemKind.letter:
        final t = item.text.toLowerCase();
        if (!(t.runes.length == 1 && isVietnameseLetter(t)) &&
            !_letterUnits.contains(t)) {
          err('item.letter',
              '"${item.text}" is not a Vietnamese letter or consonant digraph.',
              where: where);
        }
      case ItemKind.syllable:
        final r = parseSyllable(item.text);
        for (final i in r.issues) {
          err('syllable.invalid', '${i.message} (${item.text})', where: where);
        }
      case ItemKind.word:
      case ItemKind.phrase:
        final r = parseWord(item.text);
        r.issues.forEach((k, v) {
          for (final i in v) {
            err('syllable.invalid',
                '${i.message} (syllable ${k + 1} of "${item.text}")',
                where: where);
          }
        });
    }
    if (item.audioAsset == null) {
      if (options.requireAudio) {
        err('item.audio', 'Item has no audio recording.', where: where);
      } else {
        itemsWithoutAudio.add(item.id);
      }
    }
    assetOk(item.audioAsset, AssetKind.audio, where);
    if (item.illustration == null) {
      final msg = 'Item has no illustration.';
      if (options.requireImages) err('item.image', msg, where: where);
    }
    illustrationOk(item.illustration, where);
    if (item.sequenceId != null) {
      final seq = pack.sequences[item.sequenceId];
      if (seq == null) {
        err('ref.sequence', 'Sequence "${item.sequenceId}" does not exist.',
            where: where);
      } else if (seq.itemId != item.id) {
        err('ref.sequence',
            'Sequence "${seq.id}" belongs to "${seq.itemId}", not this item.',
            where: where);
      }
    }
  }

  // Which items depend on teaching choices an educator must confirm.
  final byRule = <String, List<String>>{};
  for (final item in pack.items.values) {
    if (item.kind == ItemKind.letter) continue;
    final w = parseWord(item.text).word;
    if (w == null) continue;
    for (final s in w.syllables) {
      for (final n in suitabilityNotes(s)) {
        final list = byRule.putIfAbsent(n.pointId, () => []);
        if (!list.contains(item.id)) list.add(item.id);
      }
    }
  }
  if (byRule.isNotEmpty) {
    final summary = [
      for (final e in byRule.entries) '${e.key} (${e.value.length})'
    ].join(', ');
    warn('pedagogy.review',
        'Items depend on teaching rules that need educator confirmation: $summary. See phonics_engine reviewPoints and PHONICS_EDUCATIONAL_REVIEW.md.');
  }

  bool itemOk(String id, String where) {
    if (pack.items.containsKey(id)) return true;
    err('ref.item', 'Item "$id" does not exist.', where: where);
    return false;
  }

  // --- sequences
  for (final seq in pack.sequences.values) {
    final where = 'sequence ${seq.id}';
    final item = pack.items[seq.itemId];
    if (item == null) {
      err('ref.item', 'Item "${seq.itemId}" does not exist.', where: where);
      continue;
    }
    if (item.kind == ItemKind.letter) {
      err('sequence.item',
          'Spelling sequences need a syllable or word, not a letter.',
          where: where);
      continue;
    }
    if (seq.generator != null && seq.steps.isNotEmpty) {
      err('sequence.steps', 'Use either "generate" or "steps", not both.',
          where: where);
    }
    if (seq.generator == null && seq.steps.isEmpty) {
      err('sequence.steps', 'Sequence has no steps.', where: where);
      continue;
    }
    final ids = <String>{};
    for (final s in seq.steps) {
      if (!ids.add(s.id))
        err('sequence.stepId', 'Duplicate step id "${s.id}".', where: where);
      if (s.targets.isEmpty)
        err('sequence.target', 'Step "${s.id}" has no targets.', where: where);
      if (s.durationMs != null && s.durationMs! <= 0)
        err('sequence.duration', 'Step "${s.id}" duration must be positive.',
            where: where);
      final clip = s.audio;
      if (clip != null && assetOk(clip.assetId, AssetKind.audio, where)) {
        final dur = assetsById[clip.assetId]!.durationMs;
        if (clip.startMs < 0 ||
            (clip.endMs != null && clip.endMs! <= clip.startMs)) {
          err('sequence.clip', 'Step "${s.id}" has an invalid audio range.',
              where: where);
        } else if (dur != null &&
            ((clip.endMs ?? 0) > dur || clip.startMs >= dur)) {
          err('sequence.clip',
              'Step "${s.id}" audio range exceeds the clip length ($dur ms).',
              where: where);
        }
      }
    }
    assetOk(seq.audio, AssetKind.audio, where);
    final parsed = parseWord(item.text);
    if (parsed.word == null) continue; // already reported on the item
    try {
      final t = buildTimeline(seq, parsed.word!,
          audioDurationOf: (id) => assetsById[id]?.durationMs);
      if (seq.audio != null) {
        final dur = assetsById[seq.audio!]?.durationMs;
        if (dur != null && t.totalMs > dur + 50) {
          warn('sequence.audioLength',
              'Steps run to ${t.totalMs} ms but the recording is $dur ms.',
              where: where);
        }
        if (seq.steps.any((s) => s.atMs == null)) {
          err('sequence.markers',
              'A sequence with one recording needs "atMs" on every step.',
              where: where);
        }
      }
    } on TimelineBuildException catch (e) {
      err('sequence.build', e.message, where: where);
    }
  }

  // --- exercises
  for (final ex in pack.exercises.values) {
    final where = 'exercise ${ex.id}';
    if (ex.itemIds.isEmpty)
      err('exercise.items',
          'Exercise practises no items, so progress cannot be tracked.',
          where: where);
    for (final id in ex.itemIds) {
      itemOk(id, where);
    }
    if (ex.difficulty < 1 || ex.difficulty > 5)
      err('exercise.difficulty', 'Difficulty must be 1..5.', where: where);
    mediumOk(ex.prompt, where);
    switch (ex.type) {
      case ExerciseType.multipleChoice:
        final ids = ex.choices.map((c) => c.id).toList();
        if (ex.choices.length < 2)
          err('exercise.choices', 'Needs at least two choices.', where: where);
        if (ids.toSet().length != ids.length)
          err('exercise.choices', 'Choice ids must be unique.', where: where);
        if (ex.correctChoices.isEmpty)
          err('exercise.correct', 'No correct choice defined.', where: where);
        for (final c in ex.correctChoices) {
          if (!ids.contains(c))
            err('exercise.correct',
                'Correct choice "$c" is not one of the choices.',
                where: where);
        }
        for (final c in ex.choices) {
          if (c.medium.isEmpty)
            err('exercise.choices', 'Choice "${c.id}" is empty.', where: where);
          mediumOk(c.medium, where);
        }
      case ExerciseType.matching:
        if (ex.pairs.length < 2)
          err('exercise.pairs', 'Needs at least two pairs.', where: where);
        for (final p in ex.pairs) {
          if (p.$1.isEmpty || p.$2.isEmpty)
            err('exercise.pairs', 'A pair has an empty side.', where: where);
          mediumOk(p.$1, where);
          mediumOk(p.$2, where);
        }
      case ExerciseType.ordering:
        if (ex.pieces.length < 2)
          err('exercise.pieces', 'Needs at least two pieces.', where: where);
        for (final p in ex.pieces) {
          for (final u in unicodeProblems(p)) {
            err('unicode', u, where: where);
          }
        }
      case ExerciseType.missingLetter:
      case ExerciseType.wordCompletion:
        final t = ex.text;
        if (t == null || t.isEmpty) {
          err('exercise.text', 'Missing text.', where: where);
        } else {
          for (final u in unicodeProblems(t)) {
            err('unicode', u, where: where);
          }
          final s = ex.blankStart;
          final e = ex.blankEnd;
          if (s == null || e == null || s < 0 || e <= s || e > t.length) {
            err('exercise.blank',
                'Blank range must satisfy 0 <= start < end <= ${t.length}.',
                where: where);
          } else if (ex.choices.isNotEmpty) {
            final answer = t.substring(s, e);
            final texts = ex.choices.map((c) => c.medium.text).toList();
            if (!texts.contains(answer))
              err('exercise.choices',
                  'Choices do not include the answer "$answer".',
                  where: where);
            if (texts.toSet().length != texts.length)
              err('exercise.choices', 'Duplicate choices.', where: where);
          }
        }
      case ExerciseType.typing:
      case ExerciseType.handwriting:
        final e = ex.expected;
        if (e == null || e.trim().isEmpty) {
          err('exercise.expected', 'Expected answer is missing.', where: where);
        } else {
          for (final u in unicodeProblems(e)) {
            err('unicode', u, where: where);
          }
        }
        if (ex.type == ExerciseType.handwriting) {
          final mode = ex.handwritingMode;
          if (mode != 'trace' && mode != 'free') {
            err('exercise.writing',
                'Handwriting "writing" must be "trace" or "free".',
                where: where);
          }
          if (mode == 'trace' && ex.guide.isEmpty)
            err('exercise.guide', 'Trace exercises need a guide.',
                where: where);
          for (final stroke in ex.guide) {
            for (final pt in stroke) {
              if (pt.$1 < 0 || pt.$1 > 1 || pt.$2 < 0 || pt.$2 > 1) {
                err('exercise.guide', 'Guide points must be within 0..1.',
                    where: where);
                break;
              }
            }
          }
        }
    }
  }

  // --- readings
  for (final r in pack.readings.values) {
    final where = 'reading ${r.id}';
    if (r.sentences.isEmpty)
      err('reading.sentences', 'Reading has no sentences.', where: where);
    final ids = <String>{};
    for (final s in r.sentences) {
      if (!ids.add(s.id))
        err('reading.sentenceId', 'Duplicate sentence id "${s.id}".',
            where: where);
      for (final u in unicodeProblems(s.text, allowPunctuation: true)) {
        err('unicode', u, where: where);
      }
      assetOk(s.audioAsset, AssetKind.audio, where);
      if (s.audioAsset == null) {
        if (options.requireAudio) {
          err('reading.audio', 'Sentence "${s.id}" has no model recording.',
              where: where);
        } else {
          sentencesWithoutAudio.add('${r.id}/${s.id}');
        }
      }
      for (final w in tokenizeSimple(s.text)) {
        final res = parseSyllable(w);
        if (!res.isValid) {
          warn('reading.word',
              '"$w" is not a regular Vietnamese syllable (names and loan words are fine).',
              where: where);
        }
      }
    }
    for (final id in r.itemIds) {
      itemOk(id, where);
    }
    illustrationOk(r.illustration, where);
  }

  String sample(List<String> ids) =>
      ids.take(4).join(', ') + (ids.length > 4 ? ', ...' : '');
  if (itemsWithoutAudio.isNotEmpty) {
    warn(
      'item.audio',
      '${itemsWithoutAudio.length} item(s) have no audio recording yet (${sample(itemsWithoutAudio)}).',
    );
  }
  if (sentencesWithoutAudio.isNotEmpty) {
    warn(
      'reading.audio',
      '${sentencesWithoutAudio.length} reading sentence(s) have no model recording '
          '(${sample(sentencesWithoutAudio)}).',
    );
  }
  for (final e in m.sounds.entries) {
    assetOk(e.value, AssetKind.audio, 'sounds.${e.key}');
  }

  // --- lessons
  final orders = <int, String>{};
  for (final l in pack.lessons) {
    final where = 'lesson ${l.id}';
    final clash = orders[l.order];
    if (clash != null)
      err('lesson.order', 'Order ${l.order} is used by "$clash" and "${l.id}".',
          where: where);
    orders[l.order] = l.id;
    if (l.objectives.isEmpty)
      warn('lesson.objectives', 'Lesson has no learning objectives.',
          where: where);
    if (l.modes.isEmpty)
      err('lesson.modes', 'Lesson supports no learning mode.', where: where);
    for (final e in l.modes.entries) {
      if (!m.modes.contains(e.key)) {
        err('lesson.mode',
            'Lesson uses mode "${e.key.id}" which the pack does not declare.',
            where: where);
      }
      final a = e.value;
      if (a.learnItems.isEmpty && a.exercises.isEmpty && a.readings.isEmpty) {
        err('lesson.empty', 'Mode "${e.key.id}" has no activities.',
            where: where);
      }
      for (final id in a.learnItems) {
        itemOk(id, where);
      }
      for (final id in a.exercises) {
        if (!pack.exercises.containsKey(id))
          err('ref.exercise', 'Exercise "$id" does not exist.', where: where);
      }
      for (final id in a.readings) {
        if (!pack.readings.containsKey(id))
          err('ref.reading', 'Reading "$id" does not exist.', where: where);
      }
    }
  }
  final sortedOrders = orders.keys.toList()..sort();
  for (var i = 0; i < sortedOrders.length; i++) {
    if (sortedOrders[i] != i + 1) {
      warn('lesson.orderGap',
          'Lesson orders should run 1..n without gaps (found ${sortedOrders.join(', ')}).');
      break;
    }
  }

  // --- unused content
  final usedItems = <String>{};
  final usedExercises = <String>{};
  final usedReadings = <String>{};
  for (final l in pack.lessons) {
    for (final a in l.modes.values) {
      usedItems.addAll(a.learnItems);
      usedExercises.addAll(a.exercises);
      usedReadings.addAll(a.readings);
    }
  }
  for (final id in usedExercises) {
    usedItems.addAll(pack.exercises[id]?.itemIds ?? const []);
  }
  for (final id in usedReadings) {
    usedItems.addAll(pack.readings[id]?.itemIds ?? const []);
  }
  for (final id in pack.items.keys.where((i) => !usedItems.contains(i))) {
    warn('item.unused', 'Item is not used by any lesson.', where: 'item $id');
  }
  for (final id
      in pack.exercises.keys.where((i) => !usedExercises.contains(i))) {
    warn('exercise.unused', 'Exercise is not used by any lesson.',
        where: 'exercise $id');
  }
  for (final id in pack.readings.keys.where((i) => !usedReadings.contains(i))) {
    warn('reading.unused', 'Reading is not used by any lesson.',
        where: 'reading $id');
  }
  for (final a in m.assets.where((a) => !referencedAssets.contains(a.id))) {
    warn('asset.unused', 'Asset is not referenced.', where: 'asset ${a.id}');
  }

  // --- audio production metadata
  const accents = {'northern', 'central', 'southern', 'unspecified'};
  const qualities = {'studio', 'home', 'synthetic', 'unknown'};
  final sentenceRefs = {
    for (final r in pack.readings.values)
      for (final s in r.sentences) '${r.id}/${s.id}',
  };
  for (final a in m.assets.where((a) => a.audio != null)) {
    final meta = a.audio!;
    final where = 'asset ${a.id}';
    if (meta.contentType != AudioContentType.feedback &&
        meta.language != 'vi') {
      err('audio.language',
          'Speech content must be language "vi" (found "${meta.language}").',
          where: where);
    }
    if (!accents.contains(meta.accent))
      err('audio.accent', 'Accent must be one of ${accents.join(', ')}.',
          where: where);
    if (!qualities.contains(meta.quality))
      err('audio.quality', 'Quality must be one of ${qualities.join(', ')}.',
          where: where);
    if (meta.production.index >= AudioProduction.recorded.index &&
        !meta.synthetic &&
        (meta.speakerId == null || meta.speakerId!.trim().isEmpty)) {
      err('audio.speaker', 'A recorded asset needs a speakerId.', where: where);
    }
    if (meta.synthetic &&
        meta.production == AudioProduction.linguisticallyReviewed) {
      err('audio.review',
          'Generated sound cannot be marked linguistically reviewed.',
          where: where);
    }
    if (meta.synthetic != (meta.quality == 'synthetic')) {
      warn('audio.synthetic',
          'synthetic and quality "synthetic" should agree, so computer-made sound is never presented as human.',
          where: where);
    }
    for (final ref in meta.contentRefs) {
      if (!pack.items.containsKey(ref) && !sentenceRefs.contains(ref)) {
        err('ref.audioContent',
            'contentRef "$ref" is neither an item id nor "readingId/sentenceId".',
            where: where);
      }
    }
  }
  for (final item in pack.items.values) {
    final meta =
        item.audioAsset == null ? null : assetsById[item.audioAsset]?.audio;
    if (meta != null &&
        meta.contentRefs.isNotEmpty &&
        !meta.contentRefs.contains(item.id)) {
      warn('audio.contentRef',
          'Asset "${item.audioAsset}" does not list this item in its contentRefs.',
          where: 'item ${item.id}');
    }
  }
  validateAlignment(pack, curriculum, issues.add);

  return ValidationReport(issues, packId: m.id, packVersion: m.version);
}

/// Splits on whitespace and strips punctuation; used for reading text checks.
List<String> tokenizeSimple(String text) => text
    .replaceAll(RegExp(r'[^\p{L}\p{M}\s-]', unicode: true), ' ')
    .split(RegExp(r'[\s-]+'))
    .where((w) => w.isNotEmpty)
    .toList();
