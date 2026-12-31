import 'package:flutter/material.dart';
import 'package:learning_core/learning_core.dart';

import '../../app/app_scope.dart';
import '../../ui/responsive.dart';
import '../../ui/strings.dart';
import '../exercises/exercise_view.dart';
import '../learn/learn_item_view.dart';
import '../reading/reading_view.dart';

sealed class LessonStep {
  const LessonStep();
  String get key;
}

class LearnStep extends LessonStep {
  const LearnStep(this.item);
  final LexiconItem item;
  @override
  String get key => 'learn-${item.id}';
}

class ExerciseStep extends LessonStep {
  const ExerciseStep(this.def);
  final ExerciseDef def;
  @override
  String get key => 'exercise-${def.id}';
}

class ReadingStep extends LessonStep {
  const ReadingStep(this.def);
  final ReadingDef def;
  @override
  String get key => 'reading-${def.id}';
}

/// Builds the ordered steps of a lesson for a mode: learn, then practise, then read.
List<LessonStep> buildLessonSteps(
  ContentPack pack,
  LessonDef lesson,
  LearningMode mode,
  ModeConfig config,
) {
  final a = lesson.modes[mode];
  if (a == null) return const [];
  return [
    for (final id in a.learnItems)
      if (pack.items[id] != null) LearnStep(pack.items[id]!),
    for (final id in a.exercises.take(config.exercisesPerSession))
      if (pack.exercises[id] != null) ExerciseStep(pack.exercises[id]!),
    for (final id in a.readings)
      if (pack.readings[id] != null) ReadingStep(pack.readings[id]!),
  ];
}

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.lesson}) : reviewSteps = null;

  /// A short practice session built from recommendations. It records attempts
  /// but is not a lesson: no lesson progress, no completion count.
  const LessonScreen.review({super.key, required List<LessonStep> steps})
    : lesson = null,
      reviewSteps = steps;

  final LessonDef? lesson;
  final List<LessonStep>? reviewSteps;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late final List<LessonStep> _steps;
  int _index = 0;
  bool _finished = false;
  bool _initialised = false;

  String? get _lessonId => widget.lesson?.id;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;
    final state = context.appState;
    final lesson = widget.lesson;
    if (lesson != null) {
      _steps = buildLessonSteps(
        state.services.pack,
        lesson,
        state.mode!,
        state.config,
      );
      state.services.progressService.startLesson(
        state.learner!.id,
        lesson.id,
        state.mode!,
      );
    } else {
      _steps = widget.reviewSteps!;
    }
    _onEnter();
  }

  void _onEnter() {
    final step = _steps.isEmpty ? null : _steps[_index];
    final lessonId = _lessonId;
    if (step is LearnStep && lessonId != null) {
      final state = context.appState;
      state.services.progressService.markItemViewed(
        state.learner!.id,
        lessonId,
        state.mode!,
        step.item.id,
      );
    }
  }

  Future<void> _advance() async {
    final state = context.appState;
    final ps = state.services.progressService;
    final step = _steps[_index];
    final lessonId = _lessonId;
    if (step is ExerciseStep && lessonId != null) {
      await ps.markExerciseCompleted(
        state.learner!.id,
        lessonId,
        state.mode!,
        step.def.id,
      );
    }
    if (!mounted) return;
    if (_index + 1 >= _steps.length) {
      if (lessonId != null) {
        await ps.completeLesson(state.learner!.id, lessonId, state.mode!);
      }
      state.services.audio.playSfx('complete');
      if (mounted) setState(() => _finished = true);
    } else {
      setState(() => _index++);
      _onEnter();
    }
  }

  void _back() {
    if (_index > 0) {
      setState(() => _index--);
    }
  }

  Future<void> _confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text(S.leaveQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text(S.stay),
          ),
          FilledButton(
            key: const ValueKey('confirm-leave'),
            onPressed: () => Navigator.pop(c, true),
            child: const Text(S.leave),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop(true);
  }

  (IconData, String) _stage(LessonStep s) => switch (s) {
    LearnStep() => (Icons.lightbulb_rounded, S.learnStage),
    ExerciseStep() => (Icons.extension_rounded, S.practiceStage),
    ReadingStep() => (Icons.menu_book_rounded, S.readStage),
  };

  @override
  Widget build(BuildContext context) {
    if (_finished) return _Finished(lesson: widget.lesson);
    final theme = Theme.of(context);
    if (_steps.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text(S.noLessons)),
      );
    }
    final step = _steps[_index];
    final (icon, label) = _stage(step);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            key: const ValueKey('close-lesson'),
            tooltip: S.leaveLesson,
            icon: const Icon(Icons.close_rounded),
            onPressed: _confirmLeave,
          ),
          title: Row(
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text(label, key: const ValueKey('stage-label')),
            ],
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(8),
            child: LinearProgressIndicator(
              key: const ValueKey('lesson-progress'),
              value: (_index + 1) / _steps.length,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        body: SafeArea(
          child: ContentFrame(
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Column(
                children: [
                  Expanded(
                    child: switch (step) {
                      LearnStep() => SingleChildScrollView(
                        child: LearnItemView(
                          key: ValueKey(step.key),
                          item: step.item,
                        ),
                      ),
                      ExerciseStep() => ExerciseView(
                        key: ValueKey(step.key),
                        def: step.def,
                        lessonId: _lessonId,
                        onDone: _advance,
                      ),
                      ReadingStep() => ReadingView(
                        key: ValueKey(step.key),
                        reading: step.def,
                        lessonId: _lessonId,
                        onDone: _advance,
                      ),
                    },
                  ),
                  if (step is LearnStep)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 16,
                        runSpacing: 12,
                        children: [
                          if (_index > 0)
                            OutlinedButton.icon(
                              key: const ValueKey('lesson-back'),
                              onPressed: _back,
                              icon: const Icon(Icons.arrow_back_rounded),
                              label: const Text(S.back),
                            ),
                          FilledButton.icon(
                            key: const ValueKey('lesson-next'),
                            onPressed: _advance,
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: const Text(S.next),
                          ),
                        ],
                      ),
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

class _Finished extends StatelessWidget {
  const _Finished({required this.lesson});

  final LessonDef? lesson;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🎉', style: TextStyle(fontSize: 96)),
                const SizedBox(height: 12),
                Text(
                  lesson == null ? S.reviewDoneTitle : S.lessonDoneTitle,
                  key: const ValueKey('lesson-done'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium,
                ),
                if (lesson != null)
                  Text(
                    '${S.lessonLabel} ${lesson!.order}: ${lesson!.title}',
                    style: theme.textTheme.titleLarge,
                  ),
                const SizedBox(height: 8),
                Text(
                  S.lessonDoneBody,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  key: const ValueKey('back-to-lessons'),
                  onPressed: () => Navigator.of(context).pop(true),
                  icon: const Icon(Icons.home_rounded),
                  label: const Text(S.backToLessons),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
