import 'package:flutter/material.dart';
import 'package:learning_core/learning_core.dart';

import '../../app/app_scope.dart';
import '../../app/audio_service.dart';
import '../../ui/strings.dart';
import '../../ui/widgets.dart';
import 'sequence_player.dart';

/// Presents one letter, syllable or word: picture, sound and the spelling animation.
class LearnItemView extends StatefulWidget {
  const LearnItemView({super.key, required this.item});

  final LexiconItem item;

  @override
  State<LearnItemView> createState() => _LearnItemViewState();
}

class _LearnItemViewState extends State<LearnItemView> {
  VoiceKind _voice = VoiceKind.none;
  bool _spokeOnce = false;

  Future<void> _listen() async {
    final kind = await context.services.audio.playItem(widget.item);
    if (mounted) setState(() => _voice = kind);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Letters have no animation, so pre-school mode says them on arrival.
    if (!_spokeOnce &&
        widget.item.kind == ItemKind.letter &&
        context.appState.config.autoplayAudio) {
      _spokeOnce = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _listen();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = context.services;
    final config = context.appState.config;
    final item = widget.item;
    final sequence = item.sequenceId == null
        ? null
        : services.pack.sequences[item.sequenceId];
    final word = services.pack.wordOf(item.id);
    Timeline? timeline;
    if (sequence != null && word != null) {
      try {
        timeline = buildTimeline(
          sequence,
          word,
          audioDurationOf: (id) => services.pack.asset(id)?.durationMs,
        );
      } on TimelineBuildException {
        timeline = null; // The validator reports this at authoring time; show the plain word.
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.illustration != null)
              IllustrationView(
                illustration: item.illustration,
                size: 96,
                semanticLabel: S.pictureOf(item.text),
              ),
            const SizedBox(height: 8),
            if (timeline != null && word != null)
              SequencePlayer(
                key: ValueKey('player-${item.id}'),
                item: item,
                word: word,
                timeline: timeline,
                config: config,
              )
            else
              Text(
                item.text,
                key: const ValueKey('plain-item-text'),
                style: TextStyle(
                  fontSize: item.kind == ItemKind.letter ? 120 : 72,
                  fontWeight: FontWeight.w700,
                ),
              ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                SpeakerButton(
                  key: const ValueKey('listen'),
                  onPressed: _listen,
                  label: S.listen,
                ),
                Text(S.listen, style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            if (_voice == VoiceKind.computerVoice)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(S.computerVoice),
              ),
            if (item.audioAsset == null &&
                _voice == VoiceKind.none &&
                _spokeOnce)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(S.noSoundYet),
              ),
          ],
        ),
      ),
    );
  }
}
