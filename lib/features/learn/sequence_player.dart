import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:learning_core/learning_core.dart';
import 'package:phonics_engine/phonics_engine.dart' as ph;

import '../../app/app_scope.dart';
import '../../app/audio_service.dart';
import '../../ui/strings.dart';
import 'animated_word.dart';

const List<double> _speeds = [0.5, 0.75, 1.0, 1.5];

/// Interactive spelling animation: the word, the controls and the audio link.
///
/// All step logic lives in [TimelineController]; this widget feeds it time
/// (a ticker, or the audio position when the sequence has a recording with
/// markers) and paints the result.
class SequencePlayer extends StatefulWidget {
  const SequencePlayer({
    super.key,
    required this.item,
    required this.word,
    required this.timeline,
    required this.config,
  });

  final LexiconItem item;
  final ph.Word word;
  final Timeline timeline;
  final ModeConfig config;

  @override
  State<SequencePlayer> createState() => _SequencePlayerState();
}

class _SequencePlayerState extends State<SequencePlayer>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final TimelineController _c;
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<AudioPlayerState>? _stateSub;
  bool _audioStarted = false;
  VoiceKind _voice = VoiceKind.none;
  AudioService? _audio;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _c = TimelineController(
      widget.timeline,
      speed: widget.config.animationSpeed,
    );
    _c.addListener(_onSnapshot);
    _c.addStepListener(_onStep);
    _ticker = createTicker(_onTick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_audio == null) {
      _audio = context.services.audio;
      if (widget.timeline.usesAudioMarkers) {
        _posSub = _audio!.voicePositions.listen(
          (p) => _c.syncToAudio(p.inMilliseconds),
        );
        _stateSub = _audio!.voiceStates.listen((s) {
          if (s == AudioPlayerState.completed && _c.isPlaying)
            _c.syncToAudio(widget.timeline.totalMs);
        });
      }
      if (widget.config.autoplayAnimation) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _play();
        });
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _posSub?.cancel();
    _stateSub?.cancel();
    _c.removeListener(_onSnapshot);
    _c.removeStepListener(_onStep);
    _audio?.stop();
    super.dispose();
  }

  /// Leaving the app pauses the animation and its sound instead of letting them run on.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _c.isPlaying) _pause();
  }

  void _onTick(Duration elapsed) {
    final dt = elapsed - _lastTick;
    _lastTick = elapsed;
    if (!widget.timeline.usesAudioMarkers) _c.tick(dt.inMilliseconds);
  }

  void _onSnapshot(TimelineSnapshot s) {
    if (!mounted) return;
    final wantTicker =
        s.state == PlaybackState.playing && !widget.timeline.usesAudioMarkers;
    if (wantTicker && !_ticker.isActive) {
      _lastTick = Duration.zero;
      _ticker.start();
    } else if (!wantTicker && _ticker.isActive) {
      _ticker.stop();
    }
    setState(() {});
  }

  Future<void> _onStep(TimelineStep step) async {
    final audio = _audio;
    if (audio == null) return;
    final clip = step.audio;
    if (clip != null) {
      await audio.voice.play(
        AudioSource.asset(
          clip.assetId,
          startMs: clip.startMs,
          endMs: clip.endMs,
        ),
      );
      return;
    }
    // No recording for steps: say the whole word when the sequence reaches its end.
    if (!widget.timeline.usesAudioMarkers &&
        step.index == widget.timeline.steps.length - 1) {
      final kind = await audio.playItem(widget.item);
      if (mounted) setState(() => _voice = kind);
    }
  }

  Future<void> _play() async {
    final audio = _audio!;
    if (widget.timeline.usesAudioMarkers) {
      if (_c.state == PlaybackState.paused && _audioStarted) {
        await audio.voice.resume();
      } else {
        _audioStarted = true;
        await audio.voice.play(AudioSource.asset(widget.timeline.audioAsset!));
        await audio.voice.setRate(_c.speed);
        _voice = VoiceKind.recording;
      }
    }
    _c.play();
  }

  Future<void> _pause() async {
    if (widget.timeline.usesAudioMarkers) await _audio!.voice.pause();
    _c.pause();
  }

  Future<void> _restart() async {
    if (widget.timeline.usesAudioMarkers) {
      _audioStarted = true;
      await _audio!.voice.play(AudioSource.asset(widget.timeline.audioAsset!));
      await _audio!.voice.setRate(_c.speed);
    }
    _c.restart();
  }

  Future<void> _seekStep(int index) async {
    _c.seekToStep(index);
    if (widget.timeline.usesAudioMarkers && _audioStarted) {
      await _audio!.voice.seek(
        Duration(milliseconds: widget.timeline.steps[_c.stepIndex].startMs),
      );
    }
  }

  void _changeSpeed(int direction) {
    final i = _speeds.indexWhere((s) => (s - _c.speed).abs() < 0.01);
    final next = (i < 0 ? 2 : i) + direction;
    if (next < 0 || next >= _speeds.length) return;
    _c.setSpeed(_speeds[next]);
    if (widget.timeline.usesAudioMarkers) _audio!.voice.setRate(_speeds[next]);
  }

  /// Jumps to the first step that shows part of syllable [index] and plays from there.
  void _onSyllableTap(int index) {
    final range = widget.word.rangeOf(ph.SpanTarget(syllable: index))!;
    final target = widget.timeline.steps.indexWhere(
      (s) =>
          s.ranges.isNotEmpty &&
          s.ranges.every((r) => r.start >= range.start && r.end <= range.end),
    );
    _seekStep(target < 0 ? 0 : target);
    if (!_c.isPlaying) _play();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final timeline = widget.timeline;
    final stepIndex = _c.stepIndex;
    final step = stepIndex < 0 ? null : timeline.steps[stepIndex];
    final caption = step == null
        ? ''
        : step.ranges
              .map((r) => timeline.text.substring(r.start, r.end))
              .join(' ');
    final playing = _c.isPlaying;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.space): () =>
            playing ? _pause() : _play(),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _seekStep(stepIndex + 1),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _seekStep(stepIndex - 1),
        const SingleActivator(LogicalKeyboardKey.keyR): _restart,
      },
      child: Focus(
        autofocus: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedWord(
              word: widget.word,
              timeline: timeline,
              positionMs: _c.positionMs,
              onSyllableTap: _onSyllableTap,
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 44,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 150),
                child: caption.isEmpty
                    ? const SizedBox.shrink()
                    : Container(
                        key: ValueKey('caption-$stepIndex'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.tertiaryContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          caption,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            _StepDots(
              count: timeline.steps.length,
              current: stepIndex,
              onTap: _seekStep,
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                IconButton.outlined(
                  key: const ValueKey('previous-step'),
                  tooltip: S.previousStep,
                  onPressed: stepIndex > 0
                      ? () => _seekStep(stepIndex - 1)
                      : null,
                  icon: const Icon(Icons.skip_previous_rounded),
                ),
                IconButton.filled(
                  key: const ValueKey('play-pause'),
                  tooltip: playing ? S.pause : S.play,
                  style: IconButton.styleFrom(minimumSize: const Size(72, 72)),
                  iconSize: 40,
                  onPressed: playing ? _pause : _play,
                  icon: Icon(
                    playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  ),
                ),
                IconButton.outlined(
                  key: const ValueKey('replay'),
                  tooltip: S.watchAgain,
                  onPressed: _restart,
                  icon: const Icon(Icons.replay_rounded),
                ),
                IconButton.outlined(
                  key: const ValueKey('next-step'),
                  tooltip: S.nextStep,
                  onPressed: stepIndex < timeline.steps.length - 1
                      ? () => _seekStep(stepIndex + 1)
                      : null,
                  icon: const Icon(Icons.skip_next_rounded),
                ),
                const SizedBox(width: 12),
                IconButton(
                  key: const ValueKey('slower'),
                  tooltip: S.slower,
                  onPressed: _c.speed > _speeds.first
                      ? () => _changeSpeed(-1)
                      : null,
                  icon: const Icon(Icons.slow_motion_video_rounded),
                ),
                Text(
                  '${_c.speed}×',
                  key: const ValueKey('speed-label'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  key: const ValueKey('faster'),
                  tooltip: S.faster,
                  onPressed: _c.speed < _speeds.last
                      ? () => _changeSpeed(1)
                      : null,
                  icon: const Icon(Icons.fast_forward_rounded),
                ),
              ],
            ),
            if (_voice == VoiceKind.computerVoice)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  S.computerVoice,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots({
    required this.count,
    required this.current,
    required this.onTap,
  });

  final int count;
  final int current;
  final void Function(int) onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          Semantics(
            button: true,
            selected: i == current,
            label: S.stepOf(i + 1, count),
            onTap: () => onTap(i),
            excludeSemantics: true,
            child: InkResponse(
              key: ValueKey('dot-$i'),
              radius: 24,
              onTap: () => onTap(i),
              // 48 x 48 touch target around a small visual dot.
              child: SizedBox(
                width: 48,
                height: 48,
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: i == current ? 22 : 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: i <= current
                          ? scheme.tertiary
                          : scheme.outlineVariant,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
