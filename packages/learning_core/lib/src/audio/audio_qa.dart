import 'dart:typed_data';

import '../content/content_models.dart';
import '../content/content_validator.dart';
import 'wav_analysis.dart';

/// Technical checks for one audio asset. Deterministic, no AI.
///
/// These find missing sound, silence, clipping, wrong length and metadata
/// that contradicts the file. They cannot tell whether the speaker said the
/// right word, with the right tone, in the intended accent. That judgement is
/// recorded as `linguistically_reviewed` by a person, never by this code.
class AudioAudit {
  AudioAudit(this.issues, this.analysis);

  final List<ValidationIssue> issues;

  /// Null when the format is not analysable.
  final WavAnalysis? analysis;
}

AudioAudit auditAudioAsset(AssetRef asset, Uint8List bytes) {
  final where = 'asset ${asset.id}';
  final issues = <ValidationIssue>[];
  void err(String code, String msg) =>
      issues.add(ValidationIssue(Severity.error, code, msg, where: where));
  void warn(String code, String msg) =>
      issues.add(ValidationIssue(Severity.warning, code, msg, where: where));

  final meta = asset.audio;
  final isFeedback = meta?.contentType == AudioContentType.feedback;

  if (!asset.path.toLowerCase().endsWith('.wav')) {
    warn('audio.unanalysed',
        'Only 16-bit PCM WAV files are analysed; "${asset.path}" was not.');
    return AudioAudit(issues, null);
  }

  final WavAnalysis a;
  try {
    a = analyzeWav(bytes);
  } on WavFormatException catch (e) {
    err('audio.format', e.message);
    return AudioAudit(issues, null);
  }

  if (a.isSilent)
    err('audio.silent',
        'The recording contains no sound (peak below -60 dBFS).');
  if (a.frames == 0) err('audio.empty', 'The recording has no audio data.');

  final declared = asset.durationMs;
  if (declared != null) {
    final tolerance = (a.durationMs * 0.05).clamp(60, 1000);
    if ((a.durationMs - declared).abs() > tolerance) {
      err('audio.duration',
          'Declared duration is $declared ms but the file is ${a.durationMs} ms.');
    }
  }

  if (a.clippedRatio > 0.001) {
    err('audio.clipping',
        '${(a.clippedRatio * 100).toStringAsFixed(2)}% of samples are at full scale (clipped).');
  }
  if (!a.isSilent && a.peakDbfs < -30) {
    warn('audio.quiet',
        'Peak level is ${a.peakDbfs.toStringAsFixed(1)} dBFS; normalise to about -3 dBFS.');
  }
  if (!isFeedback) {
    if (a.leadingSilenceMs > 1000 || a.trailingSilenceMs > 1000) {
      warn('audio.edgeSilence',
          'Silence at the start (${a.leadingSilenceMs} ms) or end (${a.trailingSilenceMs} ms) is over 1 s; trim it.');
    }
    if (a.sampleRate < 22050)
      warn('audio.lowSampleRate',
          'Sample rate ${a.sampleRate} Hz is low for speech.');
  }

  if (meta != null) {
    if (meta.sampleRate != null && meta.sampleRate != a.sampleRate) {
      err('audio.sampleRate',
          'Metadata says ${meta.sampleRate} Hz; the file is ${a.sampleRate} Hz.');
    }
    if (meta.channels != null && meta.channels != a.channels) {
      err('audio.channels',
          'Metadata says ${meta.channels} channel(s); the file has ${a.channels}.');
    }
  }
  return AudioAudit(issues, a);
}
