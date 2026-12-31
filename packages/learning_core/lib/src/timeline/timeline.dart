import 'package:phonics_engine/phonics_engine.dart';

import '../content/content_models.dart';

/// Default length of a step that has no marker, audio length or explicit duration.
const int defaultStepDurationMs = 1200;

/// One resolved step: which characters are emphasised and when.
class TimelineStep {
  const TimelineStep({
    required this.id,
    required this.index,
    required this.ranges,
    required this.startMs,
    required this.durationMs,
    this.label,
    this.audio,
  });

  final String id;
  final int index;
  final String? label;

  /// Character ranges inside [Timeline.text].
  final List<TextRange> ranges;
  final int startMs;
  final int durationMs;

  /// A clip to play when the step starts (per-step audio).
  final AudioClipRef? audio;

  int get endMs => startMs + durationMs;
}

/// A resolved teaching sequence for one word, independent of any widget.
class Timeline {
  const Timeline({
    required this.sequenceId,
    required this.text,
    required this.appearance,
    required this.steps,
    this.audioAsset,
  });

  final String sequenceId;

  /// The written text the ranges point into.
  final String text;
  final StepAppearance appearance;
  final List<TimelineStep> steps;

  /// One recording for the whole sequence. When set, step starts are markers in it.
  final String? audioAsset;

  int get totalMs => steps.isEmpty ? 0 : steps.last.endMs;

  bool get usesAudioMarkers => audioAsset != null;

  /// Index of the step active at [positionMs], or -1 when [steps] is empty.
  int stepIndexAt(int positionMs) {
    if (steps.isEmpty) return -1;
    var found = 0;
    for (final s in steps) {
      if (s.startMs <= positionMs) {
        found = s.index;
      } else {
        break;
      }
    }
    return found;
  }

  /// Ranges that are visible at [positionMs] when the sequence reveals text
  /// progressively (union of every step up to and including the current one).
  List<TextRange> revealedRanges(int positionMs) {
    final i = stepIndexAt(positionMs);
    if (i < 0) return const [];
    return [for (var k = 0; k <= i; k++) ...steps[k].ranges];
  }
}

class TimelineBuildException implements Exception {
  const TimelineBuildException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Resolves a [SequenceDef] against its [Word].
///
/// [audioDurationOf] gives the clip length for an asset id when known, so a
/// step that references a clip lasts exactly as long as the clip.
Timeline buildTimeline(
  SequenceDef def,
  Word word, {
  int? Function(String assetId)? audioDurationOf,
}) {
  final stepDefs = _expand(def, word);
  if (stepDefs.isEmpty) {
    throw TimelineBuildException('Sequence "${def.id}" has no steps.');
  }

  final steps = <TimelineStep>[];
  var cursor = 0;
  final markered = stepDefs.where((s) => s.atMs != null).length;
  if (markered != 0 && markered != stepDefs.length) {
    throw TimelineBuildException(
        'Sequence "${def.id}" mixes steps with and without markers (atMs).');
  }
  for (var i = 0; i < stepDefs.length; i++) {
    final s = stepDefs[i];
    final ranges = <TextRange>[];
    for (final t in s.targets) {
      final r = word.rangeOf(t);
      if (r == null) {
        throw TimelineBuildException(
            'Step "${s.id}" targets missing syllable ${t.syllable}.');
      }
      if (!r.isEmpty) ranges.add(r);
    }
    final int start;
    int duration;
    if (markered > 0) {
      start = s.atMs!;
      final next = i + 1 < stepDefs.length ? stepDefs[i + 1].atMs! : null;
      duration =
          s.durationMs ?? (next != null ? next - start : defaultStepDurationMs);
    } else {
      start = cursor;
      duration = s.durationMs ??
          _clipLength(s.audio, audioDurationOf) ??
          defaultStepDurationMs;
    }
    if (duration <= 0) {
      throw TimelineBuildException(
          'Step "${s.id}" has a non-positive duration.');
    }
    steps.add(
      TimelineStep(
        id: s.id,
        index: i,
        label: s.label,
        ranges: ranges,
        startMs: start,
        durationMs: duration,
        audio: s.audio,
      ),
    );
    cursor = start + duration;
  }
  for (var i = 1; i < steps.length; i++) {
    if (steps[i].startMs < steps[i - 1].startMs) {
      throw TimelineBuildException(
          'Sequence "${def.id}" step markers are not in increasing order.');
    }
  }
  return Timeline(
    sequenceId: def.id,
    text: word.text,
    appearance: def.appearance,
    steps: steps,
    audioAsset: def.audio,
  );
}

int? _clipLength(AudioClipRef? clip, int? Function(String)? lookup) {
  if (clip == null) return null;
  if (clip.endMs != null) return clip.endMs! - clip.startMs;
  final total = lookup?.call(clip.assetId);
  return total == null ? null : total - clip.startMs;
}

List<StepDef> _expand(SequenceDef def, Word word) {
  final g = def.generator;
  if (g == null) return def.steps;
  final out = <StepDef>[];
  var n = 0;
  for (var si = 0; si < word.syllableCount; si++) {
    for (final part in g.parts) {
      final target = SpanTarget(syllable: si, part: part);
      final r = word.rangeOf(target);
      if (r == null || r.isEmpty) continue; // e.g. no medial or no tone mark
      out.add(
        StepDef(
          id: 'g${n++}',
          label: '${part.name} of syllable ${si + 1}',
          targets: [target],
          durationMs: g.durationMs,
        ),
      );
    }
  }
  if (g.finalWord) {
    out.add(
      StepDef(
        id: 'g${n++}',
        label: 'whole word',
        targets: const [SpanTarget.word()],
        durationMs: g.durationMs,
      ),
    );
  }
  return out;
}
