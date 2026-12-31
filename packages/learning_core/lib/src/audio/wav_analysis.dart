import 'dart:math' as math;
import 'dart:typed_data';

/// Measurements of a PCM WAV recording. They find technical faults (silence,
/// clipping, wrong length). They say **nothing** about whether the words are
/// pronounced correctly: that needs a human who speaks Vietnamese.
class WavAnalysis {
  const WavAnalysis({
    required this.sampleRate,
    required this.channels,
    required this.bitsPerSample,
    required this.frames,
    required this.peak,
    required this.rms,
    required this.clippedRatio,
    required this.leadingSilenceMs,
    required this.trailingSilenceMs,
  });

  final int sampleRate;
  final int channels;
  final int bitsPerSample;
  final int frames;

  /// 0..1 of full scale.
  final double peak;

  /// 0..1 of full scale.
  final double rms;

  /// Share of samples at or very near full scale.
  final double clippedRatio;
  final int leadingSilenceMs;
  final int trailingSilenceMs;

  int get durationMs =>
      sampleRate == 0 ? 0 : (frames * 1000 / sampleRate).round();
  double get peakDbfs =>
      peak <= 0 ? double.negativeInfinity : 20 * math.log(peak) / math.ln10;
  double get rmsDbfs =>
      rms <= 0 ? double.negativeInfinity : 20 * math.log(rms) / math.ln10;
  bool get isSilent => peak <= 0.001; // below about -60 dBFS
}

class WavFormatException implements Exception {
  const WavFormatException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Reads a RIFF/WAVE file with 16-bit PCM audio. Other encodings throw
/// [WavFormatException] so the caller can say "not analysed" instead of guessing.
///
/// [silenceThresholdDbfs] decides what counts as silence at the edges.
WavAnalysis analyzeWav(Uint8List bytes, {double silenceThresholdDbfs = -50}) {
  if (bytes.length < 44)
    throw const WavFormatException('File is too short to be a WAV file.');
  final data = ByteData.sublistView(bytes);
  String tag(int o) => String.fromCharCodes(bytes.sublist(o, o + 4));
  if (tag(0) != 'RIFF' || tag(8) != 'WAVE')
    throw const WavFormatException('Not a RIFF/WAVE file.');

  int? fmtOffset;
  int? dataOffset;
  int? dataLength;
  var o = 12;
  while (o + 8 <= bytes.length) {
    final id = tag(o);
    final size = data.getUint32(o + 4, Endian.little);
    if (id == 'fmt ') fmtOffset = o + 8;
    if (id == 'data') {
      dataOffset = o + 8;
      // A truncated or streamed file may declare more than exists.
      dataLength = math.min(size, bytes.length - dataOffset);
      break;
    }
    o += 8 + size + (size.isOdd ? 1 : 0);
  }
  if (fmtOffset == null || fmtOffset + 16 > bytes.length)
    throw const WavFormatException('Missing fmt chunk.');
  if (dataOffset == null || dataLength == null)
    throw const WavFormatException('Missing data chunk.');

  final format = data.getUint16(fmtOffset, Endian.little);
  final channels = data.getUint16(fmtOffset + 2, Endian.little);
  final sampleRate = data.getUint32(fmtOffset + 4, Endian.little);
  final bits = data.getUint16(fmtOffset + 14, Endian.little);
  if (format != 1)
    throw WavFormatException('Only PCM WAV is analysed (format tag $format).');
  if (bits != 16)
    throw WavFormatException('Only 16-bit PCM is analysed ($bits-bit found).');
  if (channels < 1 || sampleRate < 1)
    throw const WavFormatException('Invalid channel count or sample rate.');

  final frameBytes = channels * 2;
  final frames = dataLength ~/ frameBytes;
  final silenceLevel = math.pow(10, silenceThresholdDbfs / 20) * 32768;

  var peak = 0;
  var sumSquares = 0.0;
  var clipped = 0;
  int? firstLoud;
  int? lastLoud;
  for (var f = 0; f < frames; f++) {
    var frameMax = 0;
    for (var c = 0; c < channels; c++) {
      final s =
          data.getInt16(dataOffset + f * frameBytes + c * 2, Endian.little);
      final a = s.abs();
      if (a > frameMax) frameMax = a;
      sumSquares += s * s.toDouble();
    }
    if (frameMax > peak) peak = frameMax;
    if (frameMax >= 32700) clipped++;
    if (frameMax >= silenceLevel) {
      firstLoud ??= f;
      lastLoud = f;
    }
  }
  final total = frames * channels;
  return WavAnalysis(
    sampleRate: sampleRate,
    channels: channels,
    bitsPerSample: bits,
    frames: frames,
    peak: peak / 32768,
    rms: total == 0 ? 0 : math.sqrt(sumSquares / total) / 32768,
    clippedRatio: frames == 0 ? 0 : clipped / frames,
    leadingSilenceMs: firstLoud == null
        ? (frames * 1000 / sampleRate).round()
        : (firstLoud * 1000 / sampleRate).round(),
    trailingSilenceMs: lastLoud == null
        ? (frames * 1000 / sampleRate).round()
        : ((frames - 1 - lastLoud) * 1000 / sampleRate).round(),
  );
}
