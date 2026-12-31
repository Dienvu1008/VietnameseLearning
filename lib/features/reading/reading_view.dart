import 'dart:async';

import 'package:flutter/material.dart';
import 'package:learning_core/learning_core.dart';

import '../../app/app_scope.dart';
import '../../app/audio_service.dart';
import '../../app/services.dart';
import '../../ui/strings.dart';
import '../../ui/widgets.dart';

enum _RecState { idle, recording, saving, recorded }

/// Reading activity: listen to a model, read aloud, record, play back, and
/// say how it went. Works with no microphone and no speech recogniser.
class ReadingView extends StatefulWidget {
  const ReadingView({
    super.key,
    required this.reading,
    required this.onDone,
    this.lessonId,
  });

  final ReadingDef reading;
  final String? lessonId;
  final VoidCallback onDone;

  @override
  State<ReadingView> createState() => _ReadingViewState();
}

class _ReadingViewState extends State<ReadingView> with WidgetsBindingObserver {
  _RecState _state = _RecState.idle;
  String? _error;
  RecordingMeta? _recording;
  bool _playingMine = false;
  VoiceKind _voice = VoiceKind.none;
  ReadingFeedback? _feedback;
  bool _recognising = false;
  StreamSubscription<AudioPlayerState>? _sub;
  bool _finishing = false;

  AppServices? _services;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  /// A recording must never continue while the app is in the background or
  /// interrupted (a call, switching apps): stop it, discard the partial file
  /// and tell the child to try again.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) return;
    final services = _services;
    if (services == null) return;
    services.audio.stop();
    if (_state == _RecState.recording) {
      services.recorder.cancel();
      if (mounted) {
        setState(() {
          _state = _RecState.idle;
          _error = S.recordingInterrupted;
        });
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _services = context.services;
    _sub ??= context.services.audio.voiceStates.listen((s) {
      if (!mounted) return;
      if (_playingMine &&
          (s == AudioPlayerState.completed || s == AudioPlayerState.stopped)) {
        setState(() => _playingMine = false);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sub?.cancel();
    final services = _services;
    if (services != null) {
      if (services.recorder.isRecording) services.recorder.cancel();
      services.audio.stop();
    }
    super.dispose();
  }

  Future<void> _listen(ReadingSentence s) async {
    final kind = await context.services.audio.playSentence(s);
    if (mounted) setState(() => _voice = kind);
  }

  Future<void> _startRecording() async {
    final services = context.services;
    final learner = context.appState.learner!;
    await services.audio.stop();
    setState(() {
      _error = null;
      _feedback = null;
    });
    try {
      final id = services.newId();
      final path = await services.recordingFiles.newPath(learner.id, id);
      await services.recorder.start(path);
      if (mounted) setState(() => _state = _RecState.recording);
    } on RecordingFailure catch (f) {
      if (mounted) {
        setState(() {
          _state = _RecState.idle;
          _error = switch (f.reason) {
            RecordingFailureReason.permissionDenied => S.micDenied,
            RecordingFailureReason.noInputDevice => S.micMissing,
            RecordingFailureReason.unsupported => S.micUnsupported,
            _ => S.micError,
          };
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _state = _RecState.idle;
          _error = S.micError;
        });
      }
    }
  }

  Future<void> _stopRecording() async {
    final services = context.services;
    final learner = context.appState.learner!;
    setState(() => _state = _RecState.saving);
    try {
      final audio = await services.recorder.stop();
      // Keep only the newest recording per reading to limit stored voice data.
      for (final old in await services.recordings.forLearner(
        learner.id,
        readingId: widget.reading.id,
      )) {
        await services.recordingFiles.delete(old.path);
        await services.recordings.remove(old.id);
      }
      final meta = RecordingMeta(
        id: services.newId(),
        learnerId: learner.id,
        readingId: widget.reading.id,
        path: audio.path,
        createdAt: services.clock(),
        durationMs: audio.duration.inMilliseconds,
      );
      await services.recordings.add(meta);
      if (!mounted) return;
      setState(() {
        _recording = meta;
        _state = _RecState.recorded;
      });
      unawaited(_maybeRecognise(meta));
    } on RecordingFailure catch (f) {
      if (mounted) {
        setState(() {
          _state = _RecState.idle;
          _error = f.reason == RecordingFailureReason.noInputDevice
              ? S.micMissing
              : S.micError;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _state = _RecState.idle;
          _error = S.recordingFailed;
        });
      }
    }
  }

  Future<void> _maybeRecognise(RecordingMeta meta) async {
    final speech = context.services.speech;
    final assessor = context.services.readingAssessor;
    try {
      if (await speech.availability('vi-VN') != SpeechAvailability.available)
        return;
      setState(() => _recognising = true);
      final t = await speech.transcribe(meta.path);
      final feedback = assessor.assess(widget.reading.fullText, t.text);
      if (mounted) setState(() => _feedback = feedback);
    } catch (_) {
      // Recognition is optional. The child can still self-assess.
    } finally {
      if (mounted) setState(() => _recognising = false);
    }
  }

  Future<void> _togglePlayMine() async {
    final rec = _recording;
    if (rec == null) return;
    final audio = context.services.audio;
    if (_playingMine) {
      await audio.stop();
      setState(() => _playingMine = false);
    } else {
      setState(() => _playingMine = true);
      await audio.playFile(rec.path);
    }
  }

  Future<void> _finish({required bool readWell, required String method}) async {
    if (_finishing) return;
    _finishing = true;
    final state = context.appState;
    final services = context.services;
    final ps = services.progressService;
    final learner = state.learner!;
    // Only a child's claim of reading well is recorded as an attempt. Skipping
    // must not count against a skill.
    if (readWell) {
      await ps.recordReading(
        learnerId: learner.id,
        mode: state.mode!,
        reading: widget.reading,
        correct: true,
        method: method,
        lessonId: widget.lessonId,
      );
    }
    if (widget.lessonId != null) {
      await ps.markReadingCompleted(
        learner.id,
        widget.lessonId!,
        state.mode!,
        widget.reading.id,
      );
    }
    if (readWell) services.audio.playSfx('complete');
    if (mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final reading = widget.reading;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final recording = _state == _RecState.recording;
    final feedback = _feedback;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  if (reading.illustration != null)
                    IllustrationView(
                      illustration: reading.illustration,
                      size: 80,
                    ),
                  Text(reading.title, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 12),
                  for (final s in reading.sentences)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          SpeakerButton(
                            key: ValueKey('listen-${s.id}'),
                            label: S.listenModel,
                            onPressed: () => _listen(s),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              s.text,
                              key: ValueKey('sentence-${s.id}'),
                              style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_voice == VoiceKind.computerVoice)
                    Text(S.computerVoice, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            S.readingHowTo,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              if (!recording)
                FilledButton.icon(
                  key: const ValueKey('record'),
                  onPressed: _state == _RecState.saving
                      ? null
                      : _startRecording,
                  icon: const Icon(Icons.mic_rounded),
                  label: Text(
                    _state == _RecState.recorded ? S.readAgain : S.record,
                  ),
                )
              else
                FilledButton.icon(
                  key: const ValueKey('stop-record'),
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.tertiary,
                    foregroundColor: Colors.black87,
                  ),
                  onPressed: _stopRecording,
                  icon: const Icon(Icons.stop_rounded),
                  label: const Text(S.stopRecording),
                ),
              if (_recording != null && !recording)
                OutlinedButton.icon(
                  key: const ValueKey('play-mine'),
                  onPressed: _togglePlayMine,
                  icon: Icon(
                    _playingMine
                        ? Icons.stop_rounded
                        : Icons.play_arrow_rounded,
                  ),
                  label: const Text(S.playMine),
                ),
            ],
          ),
          if (recording)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Center(
                child: FeedbackBanner(
                  message: S.readAloud,
                  kind: FeedbackKind.info,
                ),
              ),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Center(
                child: FeedbackBanner(
                  key: const ValueKey('reading-error'),
                  message: _error!,
                  kind: FeedbackKind.info,
                ),
              ),
            ),
          if (_state == _RecState.recorded && _error == null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Center(
                child: Text(
                  S.recordingSaved,
                  key: const ValueKey('saved-note'),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            ),
          if (_recognising)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (feedback != null) _FeedbackView(feedback: feedback),
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                key: const ValueKey('read-well'),
                onPressed: () => _finish(
                  readWell: true,
                  method: feedback != null ? 'textComparison' : 'selfAssessed',
                ),
                icon: const Icon(Icons.thumb_up_alt_rounded),
                label: const Text(S.readWell),
              ),
              OutlinedButton.icon(
                key: const ValueKey('read-later'),
                onPressed: () => _finish(
                  readWell: false,
                  method: feedback != null ? 'textComparison' : 'selfAssessed',
                ),
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text(S.next),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeedbackView extends StatelessWidget {
  const _FeedbackView({required this.feedback});

  final ReadingFeedback feedback;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final a in feedback.alignment.where(
                (a) => a.expected != null,
              ))
                Chip(
                  label: Text(
                    a.expected!,
                    style: const TextStyle(fontSize: 24),
                  ),
                  backgroundColor: a.match == WordMatch.exact
                      ? scheme.primaryContainer
                      : scheme.tertiaryContainer,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(S.assessmentNote, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
