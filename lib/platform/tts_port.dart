import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:learning_core/learning_core.dart';

/// Device text to speech through `flutter_tts`. Used only when an item has no
/// recorded audio. Every call is guarded: a missing voice or engine must never
/// break a lesson.
class FlutterTtsPort implements TextToSpeechPort {
  FlutterTtsPort([FlutterTts? tts]) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;

  @override
  Future<bool> isLanguageAvailable(String languageTag) async {
    try {
      final r = await _tts.isLanguageAvailable(languageTag);
      return r == true || r == 1;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> speak(
    String text, {
    String languageTag = 'vi-VN',
    double rate = 0.4,
  }) async {
    try {
      if (!await isLanguageAvailable(languageTag)) return;
      await _tts.setLanguage(languageTag);
      await _tts.setSpeechRate(rate);
      await _tts.speak(text);
    } catch (_) {
      // No voice available. The lesson continues with text only.
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
