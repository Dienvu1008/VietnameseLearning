import 'timeline.dart';

enum PlaybackState { idle, playing, paused, completed }

/// Immutable view of a controller for widgets and tests.
class TimelineSnapshot {
  const TimelineSnapshot({
    required this.state,
    required this.positionMs,
    required this.stepIndex,
    required this.speed,
  });

  final PlaybackState state;
  final int positionMs;
  final int stepIndex;
  final double speed;
}

/// Plays a [Timeline] without depending on Flutter.
///
/// Time is injected: call [tick] with the elapsed wall time (from a Flutter
/// `Ticker`, a test, or anything else), or call [syncToAudio] with the audio
/// player's position so that markers inside a recording drive the steps. The
/// controller therefore never relies on `Future.delayed`.
class TimelineController {
  TimelineController(this.timeline, {double speed = 1.0})
      : _speed = speed.clamp(minSpeed, maxSpeed);

  static const double minSpeed = 0.25;
  static const double maxSpeed = 2.0;

  final Timeline timeline;
  final List<void Function(TimelineSnapshot)> _listeners = [];
  final List<void Function(TimelineStep)> _stepListeners = [];

  PlaybackState _state = PlaybackState.idle;
  double _positionMs = 0;
  double _speed;
  int _lastStep = -1;

  PlaybackState get state => _state;
  int get positionMs => _positionMs.round();
  double get speed => _speed;
  bool get isPlaying => _state == PlaybackState.playing;
  int get stepIndex => timeline.stepIndexAt(positionMs);

  TimelineSnapshot get snapshot => TimelineSnapshot(
        state: _state,
        positionMs: positionMs,
        stepIndex: stepIndex,
        speed: _speed,
      );

  void addListener(void Function(TimelineSnapshot) listener) =>
      _listeners.add(listener);
  void removeListener(void Function(TimelineSnapshot) listener) =>
      _listeners.remove(listener);

  /// Called once each time playback enters a step (including after a seek).
  void addStepListener(void Function(TimelineStep) listener) =>
      _stepListeners.add(listener);
  void removeStepListener(void Function(TimelineStep) listener) =>
      _stepListeners.remove(listener);

  void play() {
    if (timeline.steps.isEmpty) return;
    if (_state == PlaybackState.completed) {
      _positionMs = 0;
      _lastStep = -1;
    }
    _state = PlaybackState.playing;
    _notifyStep();
    _notify();
  }

  void pause() {
    if (_state != PlaybackState.playing) return;
    _state = PlaybackState.paused;
    _notify();
  }

  void toggle() => isPlaying ? pause() : play();

  /// Back to the first step and plays.
  void restart() {
    _positionMs = 0;
    _lastStep = -1;
    _state = PlaybackState.idle;
    play();
  }

  /// Stops and rewinds without playing.
  void reset() {
    _positionMs = 0;
    _lastStep = -1;
    _state = PlaybackState.idle;
    _notify();
  }

  void setSpeed(double value) {
    _speed = value.clamp(minSpeed, maxSpeed);
    _notify();
  }

  /// Jumps to the start of step [index]; keeps playing or pausing as before.
  void seekToStep(int index) {
    if (timeline.steps.isEmpty) return;
    final i = index.clamp(0, timeline.steps.length - 1);
    _positionMs = timeline.steps[i].startMs.toDouble();
    if (_state == PlaybackState.completed) _state = PlaybackState.paused;
    if (_state == PlaybackState.idle) _state = PlaybackState.paused;
    _lastStep = -1;
    _notifyStep();
    _notify();
  }

  void next() => seekToStep(stepIndex + 1);

  void previous() {
    // Within the first 300ms of a step go to the previous one, otherwise restart the step.
    final i = stepIndex;
    if (i < 0) return;
    final intoStep = positionMs - timeline.steps[i].startMs;
    seekToStep(intoStep > 300 ? i : i - 1);
  }

  /// Advances by [elapsed] wall-clock milliseconds, scaled by [speed].
  void tick(int elapsedMs) {
    if (_state != PlaybackState.playing) return;
    _setPosition(_positionMs + elapsedMs * _speed);
  }

  /// Positions the timeline from an external clock, usually the audio player.
  /// Only has an effect while playing.
  void syncToAudio(int audioPositionMs) {
    if (_state != PlaybackState.playing) return;
    _setPosition(audioPositionMs.toDouble());
  }

  void _setPosition(double value) {
    final end = timeline.totalMs.toDouble();
    if (value >= end) {
      _positionMs = end;
      _state = PlaybackState.completed;
      _notifyStep(); // makes sure the last step has been announced
      _notify();
      return;
    }
    _positionMs = value < 0 ? 0 : value;
    _notifyStep();
    _notify();
  }

  void _notifyStep() {
    final i = _state == PlaybackState.completed
        ? timeline.steps.length - 1
        : stepIndex;
    if (i < 0 || i == _lastStep) return;
    // Announce every step passed since the last notification so none is skipped
    // by a long frame.
    final from = _lastStep < 0 || i < _lastStep ? i : _lastStep + 1;
    for (var k = from; k <= i; k++) {
      for (final l in List.of(_stepListeners)) {
        l(timeline.steps[k]);
      }
    }
    _lastStep = i;
  }

  void _notify() {
    final s = snapshot;
    for (final l in List.of(_listeners)) {
      l(s);
    }
  }
}
