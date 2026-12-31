// Generates the original, license-free UI sound effects of the demo pack.
// Usage: dart run tools/gen_sfx.dart content/packs/demo_original/audio
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

const int rate = 22050;

List<double> note(double freq, double seconds, {double gain = 0.35}) {
  final n = (rate * seconds).round();
  return List.generate(n, (i) {
    final t = i / rate;
    final attack = math.min(1.0, i / (rate * 0.01));
    final decay = math.exp(-3.0 * t / seconds);
    return gain *
        attack *
        decay *
        (math.sin(2 * math.pi * freq * t) +
            0.25 * math.sin(4 * math.pi * freq * t));
  });
}

Uint8List wav(List<double> samples) {
  final data = ByteData(44 + samples.length * 2);
  void s(int o, String v) {
    for (var i = 0; i < v.length; i++) {
      data.setUint8(o + i, v.codeUnitAt(i));
    }
  }

  s(0, 'RIFF');
  data.setUint32(4, 36 + samples.length * 2, Endian.little);
  s(8, 'WAVEfmt ');
  data.setUint32(16, 16, Endian.little);
  data.setUint16(20, 1, Endian.little);
  data.setUint16(22, 1, Endian.little);
  data.setUint32(24, rate, Endian.little);
  data.setUint32(28, rate * 2, Endian.little);
  data.setUint16(32, 2, Endian.little);
  data.setUint16(34, 16, Endian.little);
  s(36, 'data');
  data.setUint32(40, samples.length * 2, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    data.setInt16(
      44 + i * 2,
      (samples[i].clamp(-1.0, 1.0) * 32767).round(),
      Endian.little,
    );
  }
  return data.buffer.asUint8List();
}

List<double> seq(List<(double, double)> notes) => [
  for (final n in notes) ...note(n.$1, n.$2),
];

void main(List<String> args) {
  final dir = args.isEmpty ? '.' : args.first;
  Directory(dir).createSync(recursive: true);
  final files = {
    'sfx_correct.wav': seq([(523.25, 0.14), (659.25, 0.14), (783.99, 0.3)]),
    // Gentle, not a buzzer: a soft two-note "let's look again".
    'sfx_try_again.wav': seq([(440.0, 0.16), (392.0, 0.3)]),
    'sfx_complete.wav': seq([
      (523.25, 0.12),
      (659.25, 0.12),
      (783.99, 0.12),
      (1046.5, 0.4),
    ]),
    'sfx_tap.wav': note(660, 0.08, gain: 0.25),
  };
  files.forEach((name, samples) {
    File('$dir/$name').writeAsBytesSync(wav(samples));
    stdout.writeln('$name ${(samples.length * 1000 / rate).round()} ms');
  });
}
