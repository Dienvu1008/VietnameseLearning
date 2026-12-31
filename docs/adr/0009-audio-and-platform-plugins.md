# ADR-0009: Plugin choices for audio, recording and TTS

Status: Accepted

| Capability | Package | Reason |
|---|---|---|
| Playback | `audioplayers` | Supports Android and Windows, position stream, rate control |
| Recording | `record` | Supports Android and Windows, permission check, WAV/AAC |
| Text to speech fallback | `flutter_tts` | Android and Windows system voices; Vietnamese availability depends on the device |
| Paths | `path_provider` | Standard |
| Database | `drift`, `drift_flutter` | See ADR-0003 |

Rejected: `just_audio` (no official Windows support), `speech_to_text` (Android implementation may send audio to a cloud service by default; conflicts with ADR-0007), `permission_handler` for the microphone (the `record` package already performs the permission request on Android; fewer native dependencies).

All plugins are wrapped by ports from `learning_core`. Widget tests use fakes.