# Phase 09 report: audio infrastructure

## Delivered

- Audio metadata on every asset in `manifest.json` (`audio` block: language, content type, production state, speaker id, accent, quality, sample rate, channels, synthetic flag, content references). The field is optional, so existing packs still load. Schema version stays at 1.
- `analyzeWav` (pure Dart, 16-bit PCM WAV): duration, peak, RMS, clipped-sample ratio, leading and trailing silence.
- `auditAudioAsset`: technical checks with stable codes: `audio.format`, `audio.silent`, `audio.empty`, `audio.duration`, `audio.clipping`, `audio.quiet`, `audio.edgeSilence`, `audio.lowSampleRate`, `audio.sampleRate`, `audio.channels`, `audio.unanalysed`.
- Validator rules for metadata: `audio.language`, `audio.accent`, `audio.quality`, `audio.speaker`, `audio.review`, `audio.synthetic`, `ref.audioContent`, `audio.contentRef`. The validator runs the audit on every audio asset it can read.
- The four feedback sounds in the demo pack carry metadata (`synthetic`, `technical_qc_passed`) and pass the audit.
- Fix: `AudioService.speak` returned "computer voice" even when the device had no Vietnamese voice, so the UI would label silence as speech. It now checks for a `vi-VN` voice first and returns `VoiceKind.none`, which makes the existing "no sound yet" notice appear.
- `docs/AUDIO_RECORDING_SPEC.md`: format, scripts, speakers and consent, accent handling, rights, asset-size strategy, QA workflow.

## Tests

- `packages/learning_core/test/audio_qa_test.dart`: 10 tests on synthetic WAVs (normal, silent, clipped, quiet, wrong duration, edge silence, broken header, non-WAV, metadata mismatch, stereo).
- `test/audio_fallback_test.dart`: 3 tests (voice present, voice absent, recorded asset preferred).

## Limits

- Automated checks cannot judge whether the speech is correct. `linguistically_reviewed` is a human state and no asset has it.
- No human recordings exist. Nothing here was run against real recordings.
- Only 16-bit PCM WAV is analysed. Compressed formats are reported as unanalysed.
- Voice availability on Android and Windows was not verified on hardware.
- A downloadable audio pack mechanism is a proposal in the spec, not implemented.
- The planned separate `audio_report` CLI was not written. `validate_content` reports all audio findings.
- Accent policy (which regional accent the Grade 1 pack uses) is an open owner and educator decision.
