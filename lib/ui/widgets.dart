import 'package:flutter/material.dart';
import 'package:learning_core/learning_core.dart';

/// Shows a pack illustration. Until real artwork exists packs use emoji.
class IllustrationView extends StatelessWidget {
  const IllustrationView({
    super.key,
    required this.illustration,
    this.size = 96,
    this.semanticLabel,
  });

  final Illustration? illustration;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final emoji = illustration?.emoji;
    if (emoji == null) return SizedBox(width: size, height: size);
    return Semantics(
      container: true,
      label: semanticLabel,
      image: true,
      excludeSemantics: semanticLabel != null,
      child: SizedBox(
        width: size * 1.2,
        height: size * 1.2,
        child: FittedBox(
          fit: BoxFit.contain,
          child: Text(emoji, style: TextStyle(fontSize: size)),
        ),
      ),
    );
  }
}

/// A large round "listen" button.
class SpeakerButton extends StatelessWidget {
  const SpeakerButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon = Icons.volume_up_rounded,
  });

  final VoidCallback? onPressed;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: IconButton.filledTonal(
        onPressed: onPressed,
        icon: Icon(icon),
        iconSize: 36,
        style: IconButton.styleFrom(minimumSize: const Size(64, 64)),
        tooltip: label,
      ),
    );
  }
}

enum FeedbackKind { success, retry, info }

/// Gentle feedback. "Retry" uses amber, never red, and never blocks the child.
class FeedbackBanner extends StatelessWidget {
  const FeedbackBanner({super.key, required this.message, required this.kind});

  final String message;
  final FeedbackKind kind;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg, icon) = switch (kind) {
      FeedbackKind.success => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        Icons.celebration_rounded,
      ),
      FeedbackKind.retry => (
        scheme.tertiaryContainer,
        const Color(0xFF5C3B00),
        Icons.lightbulb_rounded,
      ),
      FeedbackKind.info => (
        scheme.surfaceContainerHighest,
        scheme.onSurface,
        Icons.info_outline_rounded,
      ),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: fg, size: 30),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                message,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A big tappable tile used for choices and match cards.
class AnswerTile extends StatelessWidget {
  const AnswerTile({
    super.key,
    required this.child,
    required this.onTap,
    this.selected = false,
    this.dimmed = false,
    this.good = false,
    this.semanticLabel,
    this.minHeight = 88,
  });

  final double minHeight;
  final Widget child;
  final VoidCallback? onTap;
  final bool selected;
  final bool dimmed;
  final bool good;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final border = good
        ? scheme.primary
        : selected
        ? scheme.tertiary
        : scheme.outlineVariant;
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      child: Opacity(
        opacity: dimmed ? 0.45 : 1,
        child: Material(
          color: good
              ? scheme.primaryContainer
              : (selected ? scheme.tertiaryContainer : Colors.white),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: border, width: selected || good ? 4 : 2),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: 96, minHeight: minHeight),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Center(child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Renders a [Medium] (picture and/or text) at a size good for children.
class MediumView extends StatelessWidget {
  const MediumView({
    super.key,
    required this.medium,
    this.textSize = 40,
    this.pictureSize = 72,
  });

  final Medium medium;
  final double textSize;
  final double pictureSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (medium.illustration != null)
          IllustrationView(
            illustration: medium.illustration,
            size: pictureSize,
          ),
        if (medium.text != null)
          Padding(
            padding: EdgeInsets.only(top: medium.illustration != null ? 6 : 0),
            child: Text(
              medium.text!,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: textSize, fontWeight: FontWeight.w700),
            ),
          ),
        if (medium.text == null &&
            medium.illustration == null &&
            medium.audioAsset != null)
          const Icon(Icons.volume_up_rounded, size: 44),
      ],
    );
  }
}
