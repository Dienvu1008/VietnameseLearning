import 'package:flutter/material.dart';
import 'package:learning_core/learning_core.dart';

import '../../app/app_scope.dart';
import '../../ui/responsive.dart';
import '../../ui/strings.dart';

/// First screen: pick Pre-school or Grade 1 mode. Big, with pictures, so a
/// child can choose or a parent can choose for them.
class ModeSelectionScreen extends StatelessWidget {
  const ModeSelectionScreen({super.key});

  Future<void> _choose(BuildContext context, LearningMode mode) async {
    final nav = Navigator.of(context);
    await context.appState.chooseMode(mode);
    if (nav.canPop()) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: Navigator.of(context).canPop() ? AppBar() : null,
      body: SafeArea(
        child: ContentFrame(
          maxWidth: 900,
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    S.appTitle,
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(S.chooseTitle, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 24),
                  LayoutBuilder(
                    builder: (context, c) {
                      final wide = c.maxWidth >= 640;
                      final cards = [
                        _ModeCard(
                          key: const ValueKey('mode-preschool'),
                          emoji: '🌱',
                          title: S.preschoolTitle,
                          subtitle: S.preschoolSubtitle,
                          color: theme.colorScheme.primaryContainer,
                          onTap: () => _choose(context, LearningMode.preschool),
                        ),
                        _ModeCard(
                          key: const ValueKey('mode-grade1'),
                          emoji: '🎒',
                          title: S.grade1Title,
                          subtitle: S.grade1Subtitle,
                          color: theme.colorScheme.tertiaryContainer,
                          onTap: () => _choose(context, LearningMode.grade1),
                        ),
                      ];
                      return wide
                          ? Row(
                              children: [
                                for (final c in cards)
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: c,
                                    ),
                                  ),
                              ],
                            )
                          : Column(
                              children: [
                                for (final c in cards)
                                  Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: c,
                                  ),
                              ],
                            );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    super.key,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(32),
        child: InkWell(
          borderRadius: BorderRadius.circular(32),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
            child: Column(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 80)),
                const SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
