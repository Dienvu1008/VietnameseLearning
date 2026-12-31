import 'package:flutter_test/flutter_test.dart';
import 'package:learning_core/learning_core.dart';
import 'package:vietnamese_learning/app/audio_service.dart';

import 'support/harness.dart';

AudioService svc(Harness h) =>
    AudioService(voice: h.voice, sfx: h.sfx, tts: h.tts, pack: h.pack);

void main() {
  late ContentPack pack;
  setUpAll(() async => pack = await loadDemoPack());

  test('with a Vietnamese voice the text is spoken and labelled', () async {
    final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
    expect(await svc(h).speak('con cá'), VoiceKind.computerVoice);
    expect(h.tts.spoken, ['con cá']);
  });

  test(
    'without a Vietnamese voice nothing is claimed and nothing throws',
    () async {
      final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
      h.tts.available = false;
      expect(await svc(h).speak('con cá'), VoiceKind.none);
      expect(h.tts.spoken, isEmpty);
    },
  );

  test('a recorded asset is preferred over the computer voice', () async {
    final h = await Harness.create(pack: pack, mode: LearningMode.grade1);
    h.tts.available = false;
    final withAudio = pack.items.values
        .where((i) => i.audioAsset != null)
        .firstOrNull;
    if (withAudio != null) {
      expect(await svc(h).playItem(withAudio), VoiceKind.recording);
    }
  });
}
