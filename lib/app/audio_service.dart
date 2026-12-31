import 'dart:async';

import 'package:learning_core/learning_core.dart';

/// How a spoken prompt was produced. The UI uses this to label computer voices.
enum VoiceKind { recording, computerVoice, none }

/// Plays pronunciation, instructions and feedback sounds.
///
/// Order of preference for an item: its recorded asset, then device text to
/// speech (labelled), then nothing. Failures never throw into the UI.
class AudioService {
  AudioService({
    required this.voice,
    required this.sfx,
    required this.tts,
    required this.pack,
    this.enabled = true,
  });

  final AudioPlayerPort voice;
  final AudioPlayerPort sfx;
  final TextToSpeechPort tts;
  final ContentPack pack;
  bool enabled;

  Stream<Duration> get voicePositions => voice.positions;
  Stream<AudioPlayerState> get voiceStates => voice.states;

  Future<VoiceKind> playItem(LexiconItem item) async {
    if (!enabled) return VoiceKind.none;
    final id = item.audioAsset;
    if (id != null) {
      try {
        await voice.play(AudioSource.asset(id));
        return VoiceKind.recording;
      } catch (_) {
        // fall through to TTS
      }
    }
    return speak(item.text);
  }

  Future<VoiceKind> playMedium(Medium m) async {
    if (!enabled) return VoiceKind.none;
    if (m.audioAsset != null) {
      try {
        await voice.play(AudioSource.asset(m.audioAsset!));
        return VoiceKind.recording;
      } catch (_) {}
    }
    return m.text == null ? VoiceKind.none : speak(m.text!);
  }

  Future<VoiceKind> playSentence(ReadingSentence s) async {
    if (!enabled) return VoiceKind.none;
    if (s.audioAsset != null) {
      try {
        await voice.play(AudioSource.asset(s.audioAsset!));
        return VoiceKind.recording;
      } catch (_) {}
    }
    return speak(s.text);
  }

  Future<VoiceKind> speak(String text) async {
    if (!enabled) return VoiceKind.none;
    try {
      if (!await tts.isLanguageAvailable('vi-VN')) return VoiceKind.none;
      await tts.speak(text);
      return VoiceKind.computerVoice;
    } catch (_) {
      return VoiceKind.none;
    }
  }

  /// Plays a feedback sound defined by the pack's `sounds` map
  /// (`correct`, `tryAgain`, `complete`, `tap`).
  Future<void> playSfx(String role) async {
    if (!enabled) return;
    final id = pack.manifest.sounds[role];
    if (id == null) return;
    try {
      await sfx.play(AudioSource.asset(id));
    } catch (_) {}
  }

  Future<void> playFile(String path) async {
    try {
      await voice.play(AudioSource.file(path));
    } catch (_) {}
  }

  Future<void> stop() async {
    try {
      await voice.stop();
      await tts.stop();
    } catch (_) {}
  }

  Future<void> dispose() async {
    await voice.dispose();
    await sfx.dispose();
  }
}
