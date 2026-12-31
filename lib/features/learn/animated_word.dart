import 'package:flutter/material.dart';
import 'package:learning_core/learning_core.dart';
import 'package:phonics_engine/phonics_engine.dart' as ph;

/// Draws a word split into tappable syllables, with the characters of the
/// current step highlighted. It only paints what the [timeline] says: no step
/// logic lives here.
class AnimatedWord extends StatelessWidget {
  const AnimatedWord({
    super.key,
    required this.word,
    required this.timeline,
    required this.positionMs,
    required this.onSyllableTap,
    this.fontSize = 72,
  });

  final ph.Word word;
  final Timeline timeline;
  final int positionMs;
  final void Function(int syllableIndex) onSyllableTap;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final stepIndex = timeline.stepIndexAt(positionMs);
    final current = stepIndex < 0
        ? const <ph.TextRange>[]
        : timeline.steps[stepIndex].ranges;
    final revealed = timeline.revealedRanges(positionMs);
    final reveal = timeline.appearance == StepAppearance.reveal;

    bool inRanges(int i, List<ph.TextRange> ranges) =>
        ranges.any((r) => i >= r.start && i < r.end);

    final children = <Widget>[];
    for (var s = 0; s < word.syllableCount; s++) {
      final range = word.rangeOf(ph.SpanTarget(syllable: s))!;
      final spans = <InlineSpan>[];
      for (var i = range.start; i < range.end; i++) {
        final isCurrent = inRanges(i, current);
        final visible = !reveal || inRanges(i, revealed);
        spans.add(
          TextSpan(
            text: timeline.text[i],
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
              color: !visible
                  ? Colors.transparent
                  : isCurrent
                  ? scheme.tertiary
                  : (reveal
                        ? scheme.onSurface
                        : scheme.onSurface.withValues(alpha: 0.55)),
              backgroundColor: isCurrent ? scheme.tertiaryContainer : null,
            ),
          ),
        );
      }
      children.add(
        Semantics(
          button: true,
          label: timeline.text.substring(range.start, range.end),
          child: InkWell(
            key: ValueKey('syllable-$s'),
            borderRadius: BorderRadius.circular(16),
            onTap: () => onSyllableTap(s),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 64, minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: Text.rich(
                  TextSpan(children: spans),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
      );
    }
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      children: children,
    );
  }
}
