import 'dart:math' as math;
import 'dart:typed_data';

import 'package:learning_core/learning_core.dart';
import 'package:test/test.dart';

Uint8List wav({
  int rate = 48000,
  int channels = 1,
  int ms = 500,
  double amp = 0.5,
  int lead = 0,
  int trail = 0,
  bool clip = false,
}) {
  final frames = rate * ms ~/ 1000;
  final n = frames * channels;
  final d = ByteData(44 + n * 2);
  void tag(int o, String s) {
    for (var i = 0; i < 4; i++) {
      d.setUint8(o + i, s.codeUnitAt(i));
    }
  }

  tag(0, 'RIFF');
  d.setUint32(4, 36 + n * 2, Endian.little);
  tag(8, 'WAVE');
  tag(12, 'fmt ');
  d.setUint32(16, 16, Endian.little);
  d.setUint16(20, 1, Endian.little);
  d.setUint16(22, channels, Endian.little);
  d.setUint32(24, rate, Endian.little);
  d.setUint32(28, rate * channels * 2, Endian.little);
  d.setUint16(32, channels * 2, Endian.little);
  d.setUint16(34, 16, Endian.little);
  tag(36, 'data');
  d.setUint32(40, n * 2, Endian.little);
  final leadF = rate * lead ~/ 1000;
  final trailF = rate * trail ~/ 1000;
  for (var f = 0; f < frames; f++) {
    final silent = f < leadF || f >= frames - trailF;
    var v = silent ? 0.0 : amp * math.sin(2 * math.pi * 440 * f / rate);
    if (clip && !silent) v = v.sign * 1.0;
    final s = (v * 32767).round().clamp(-32768, 32767);
    for (var c = 0; c < channels; c++) {
      d.setInt16(44 + (f * channels + c) * 2, s, Endian.little);
    }
  }
  return d.buffer.asUint8List();
}

AssetRef asset({int? durationMs, AudioMeta? meta, String path = 'a.wav'}) =>
    AssetRef(
      id: 'a',
      path: path,
      kind: AssetKind.audio,
      sha256: 'x',
      durationMs: durationMs,
      audio: meta,
    );

Set<String> codes(AudioAudit a) => a.issues.map((i) => i.code).toSet();

void main() {
  test('a normal recording has no issues', () {
    final a = auditAudioAsset(asset(durationMs: 500), wav());
    expect(a.issues, isEmpty);
    expect(a.analysis!.sampleRate, 48000);
    expect(a.analysis!.durationMs, 500);
  });

  test('silence is an error', () {
    expect(
        codes(auditAudioAsset(asset(), wav(amp: 0))), contains('audio.silent'));
  });

  test('clipping is an error', () {
    expect(codes(auditAudioAsset(asset(), wav(clip: true))),
        contains('audio.clipping'));
  });

  test('a very quiet file warns', () {
    final a = auditAudioAsset(asset(), wav(amp: 0.01));
    expect(codes(a), contains('audio.quiet'));
  });

  test('declared duration must match', () {
    expect(codes(auditAudioAsset(asset(durationMs: 2000), wav())),
        contains('audio.duration'));
  });

  test('long edge silence warns for speech but not feedback', () {
    final b = wav(ms: 3000, lead: 1500);
    expect(codes(auditAudioAsset(asset(), b)), contains('audio.edgeSilence'));
    const fb = AudioMeta(
        language: 'none',
        contentType: AudioContentType.feedback,
        production: AudioProduction.technicalQcPassed);
    expect(codes(auditAudioAsset(asset(meta: fb), b)),
        isNot(contains('audio.edgeSilence')));
  });

  test('a broken header is a format error, not a crash', () {
    final bad = Uint8List.fromList(List.filled(100, 7));
    expect(codes(auditAudioAsset(asset(), bad)), contains('audio.format'));
    expect(codes(auditAudioAsset(asset(), Uint8List(0))),
        contains('audio.format'));
  });

  test('non-WAV files are reported as unanalysed', () {
    final a = auditAudioAsset(asset(path: 'a.mp3'), Uint8List(10));
    expect(codes(a), {'audio.unanalysed'});
  });

  test('metadata that contradicts the file is an error', () {
    const meta = AudioMeta(
        language: 'vi',
        contentType: AudioContentType.word,
        production: AudioProduction.recorded,
        sampleRate: 44100,
        channels: 2);
    final c = codes(auditAudioAsset(asset(meta: meta), wav()));
    expect(c, containsAll(['audio.sampleRate', 'audio.channels']));
  });

  test('stereo files are analysed', () {
    final a = auditAudioAsset(asset(), wav(channels: 2));
    expect(a.analysis!.channels, 2);
    expect(a.issues, isEmpty);
  });
}
