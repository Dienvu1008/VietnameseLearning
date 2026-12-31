# ADR-0007: Optional speech provider; text comparison is not pronunciation scoring

Status: Accepted

## Decision
- Separate capabilities: recording, recognition, text alignment, reading assessment, pronunciation assessment (not built).
- `SpeechRecognizerPort` has a default `NoSpeechRecognizer`. The app must be fully usable without it.
- A provider declares `processesOnDevice`. Providers that upload audio need explicit parental consent and are not part of the MVP.
- `ReadingAssessor` compares transcripts with expected text and labels the result experimental. It never claims to evaluate pronunciation or tone production.
- Without a recogniser, the reading flow is: listen to model, record, replay, self-assess.

## Consequences
Pronunciation and tone assessment remain an extension point that needs validated acoustic models and Vietnamese child speech data.