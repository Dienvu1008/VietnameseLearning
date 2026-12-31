import 'dart:async';

import 'package:audioplayers/audioplayers.dart' as ap;
import 'package:learning_core/learning_core.dart';

/// [AudioPlayerPort] on top of `audioplayers` (Android and Windows).
///
/// Pack assets are Flutter assets. [assetPathOf] maps an asset id to its path
/// inside the Flutter asset bundle (for example `content/packs/x/audio/a.wav`).
class AudioplayersPort implements AudioPlayerPort {
  AudioplayersPort({required this.assetPathOf, ap.AudioPlayer? player})
    : _player = player ?? ap.AudioPlayer() {
    _player.audioCache = ap.AudioCache(prefix: '');
    _stateSub = _player.onPlayerStateChanged.listen(
      (s) => _states.add(_map(s)),
    );
    _posSub = _player.onPositionChanged.listen(_positions.add);
    _completeSub = _player.onPlayerComplete.listen(
      (_) => _states.add(AudioPlayerState.completed),
    );
  }

  final String Function(String assetId) assetPathOf;
  final ap.AudioPlayer _player;
  final _states = StreamController<AudioPlayerState>.broadcast();
  final _positions = StreamController<Duration>.broadcast();
  late final StreamSubscription<ap.PlayerState> _stateSub;
  late final StreamSubscription<Duration> _posSub;
  late final StreamSubscription<void> _completeSub;
  Timer? _clipTimer;

  AudioPlayerState _map(ap.PlayerState s) => switch (s) {
    ap.PlayerState.playing => AudioPlayerState.playing,
    ap.PlayerState.paused => AudioPlayerState.paused,
    ap.PlayerState.stopped => AudioPlayerState.stopped,
    ap.PlayerState.completed => AudioPlayerState.completed,
    ap.PlayerState.disposed => AudioPlayerState.stopped,
  };

  @override
  Stream<AudioPlayerState> get states => _states.stream;

  @override
  Stream<Duration> get positions => _positions.stream;

  @override
  Future<void> play(AudioSource source) async {
    _clipTimer?.cancel();
    await _player.stop();
    final ap.Source src;
    if (source.assetId != null) {
      src = ap.AssetSource(assetPathOf(source.assetId!));
    } else {
      src = ap.DeviceFileSource(source.filePath!);
    }
    await _player.setSource(src);
    if (source.startMs > 0)
      await _player.seek(Duration(milliseconds: source.startMs));
    await _player.resume();
    final end = source.endMs;
    if (end != null) {
      // Clip end is enforced with a timer only for per-step clips; marker-driven
      // sequences use the position stream and never set endMs.
      _clipTimer = Timer(
        Duration(milliseconds: end - source.startMs),
        () => _player.stop(),
      );
    }
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> resume() => _player.resume();

  @override
  Future<void> stop() {
    _clipTimer?.cancel();
    return _player.stop();
  }

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> setRate(double rate) => _player.setPlaybackRate(rate);

  @override
  Future<void> dispose() async {
    _clipTimer?.cancel();
    await _stateSub.cancel();
    await _posSub.cancel();
    await _completeSub.cancel();
    await _states.close();
    await _positions.close();
    await _player.dispose();
  }
}
