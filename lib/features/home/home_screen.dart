import 'package:flutter/material.dart';
import 'package:learning_core/learning_core.dart';

import '../../app/app_scope.dart';
import '../../ui/responsive.dart';
import '../../ui/strings.dart';
import '../lesson/lesson_screen.dart';
import '../parent/parent_screen.dart';
import 'mode_selection_screen.dart';

/// The lesson map for the selected mode.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<LessonProgress> _progress = const [];
  bool _loading = true;
  LearningMode? _loadedFor;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadedFor != context.appState.mode) _load();
  }

  Future<void> _load() async {
    final state = context.appState;
    final learner = state.learner;
    // After "delete all data" the root shows mode selection; nothing to load.
    if (learner == null) return;
    _loadedFor = state.mode;
    final list = await state.services.progressService.lessonProgressList(
      learner.id,
    );
    if (mounted) {
      setState(() {
        _progress = list;
        _loading = false;
      });
    }
  }

  Future<void> _open(LessonDef lesson) async {
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(builder: (_) => LessonScreen(lesson: lesson)),
    );
    await _load();
  }

  void _openModeSelection() => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const ModeSelectionScreen()));

  void _openParents() =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const ParentScreen()))
          .then((_) => _load());

  @override
  Widget build(BuildContext context) {
    final state = context.appState;
    final pack = state.services.pack;
    final mode = state.mode!;
    final lessons = pack.lessonsFor(mode);
    final next = state.services.progressService.nextLesson(
      lessons,
      mode,
      _progress,
    );
    final theme = Theme.of(context);
    final compact =
        windowClassOf(MediaQuery.sizeOf(context).width) == WindowClass.compact;
    final modeTitle = mode == LearningMode.preschool
        ? S.preschoolTitle
        : S.grade1Title;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          S.appTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          if (compact) ...[
            IconButton(
              key: const ValueKey('change-mode'),
              tooltip: S.changeMode,
              onPressed: _openModeSelection,
              icon: const Icon(Icons.swap_horiz_rounded),
            ),
            IconButton(
              key: const ValueKey('open-parents'),
              tooltip: S.parents,
              onPressed: _openParents,
              icon: const Icon(Icons.family_restroom_rounded),
            ),
          ] else ...[
            TextButton.icon(
              key: const ValueKey('change-mode'),
              onPressed: _openModeSelection,
              icon: const Icon(Icons.swap_horiz_rounded),
              label: const Text(S.changeMode),
            ),
            TextButton.icon(
              key: const ValueKey('open-parents'),
              onPressed: _openParents,
              icon: const Icon(Icons.family_restroom_rounded),
              label: const Text(S.parents),
            ),
          ],
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ContentFrame(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : lessons.isEmpty
              ? const Center(child: Text(S.noLessons))
              : ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        modeTitle,
                        key: const ValueKey('mode-title'),
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    LayoutBuilder(
                      builder: (context, c) {
                        final columns =
                            windowClassOf(c.maxWidth) == WindowClass.compact
                            ? 1
                            : 2;
                        final width =
                            (c.maxWidth - (columns - 1) * 16) / columns;
                        return Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            for (final l in lessons)
                              SizedBox(
                                width: width,
                                child: _LessonCard(
                                  lesson: l,
                                  progress: _progress
                                      .where(
                                        (p) =>
                                            p.lessonId == l.id &&
                                            p.mode == mode,
                                      )
                                      .firstOrNull,
                                  isNext: next?.id == l.id,
                                  onTap: () => _open(l),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.lesson,
    required this.progress,
    required this.isNext,
    required this.onTap,
  });

  final LessonDef lesson;
  final LessonProgress? progress;
  final bool isNext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = progress?.status ?? LessonStatus.notStarted;
    final (label, icon, color) = switch (status) {
      LessonStatus.completed => (
        S.lessonCompleted,
        Icons.check_circle_rounded,
        scheme.primary,
      ),
      LessonStatus.inProgress => (
        S.lessonInProgress,
        Icons.play_circle_rounded,
        scheme.tertiary,
      ),
      LessonStatus.notStarted => (
        S.lessonNotStarted,
        Icons.radio_button_unchecked_rounded,
        scheme.outline,
      ),
    };
    return Semantics(
      button: true,
      label: '${S.lessonLabel} ${lesson.order}: ${lesson.title}. $label',
      excludeSemantics: true,
      child: Card(
        key: ValueKey('lesson-card-${lesson.id}'),
        color: isNext ? scheme.primaryContainer : Colors.white,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: scheme.primary,
                  foregroundColor: scheme.onPrimary,
                  child: Text(
                    '${lesson.order}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lesson.title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(lesson.topicTitle, style: theme.textTheme.bodyLarge),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(icon, color: color, size: 22),
                          const SizedBox(width: 6),
                          Text(
                            label,
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if ((progress?.completions ?? 0) > 1)
                            Text('  ×${progress!.completions}'),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isNext) const Icon(Icons.arrow_forward_rounded, size: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
