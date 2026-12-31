import 'package:flutter/material.dart';
import 'package:learning_core/learning_core.dart';

import '../../app/app_scope.dart';
import '../../ui/strings.dart';
import '../../ui/widgets.dart';
import 'choice_exercise.dart';
import 'exercise_controller.dart';
import 'fill_blank_exercise.dart';
import 'handwriting_exercise.dart';
import 'matching_exercise.dart';
import 'ordering_exercise.dart';
import 'typing_exercise.dart';

/// Frame shared by every exercise type: prompt, the type-specific body,
/// feedback and a "next" button once the exercise is finished.
class ExerciseView extends StatefulWidget {
  const ExerciseView({
    super.key,
    required this.def,
    required this.onDone,
    this.lessonId,
  });

  final ExerciseDef def;
  final String? lessonId;

  /// Called when the child taps "Tiếp" after the exercise ended.
  final VoidCallback onDone;

  @override
  State<ExerciseView> createState() => _ExerciseViewState();
}

class _ExerciseViewState extends State<ExerciseView> {
  ExerciseController? _controllerOrNull;
  ExerciseController get _controller => _controllerOrNull!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Created once; the app scope does not change during an exercise.
    _controllerOrNull ??= _create();
  }

  @override
  void didUpdateWidget(ExerciseView old) {
    super.didUpdateWidget(old);
    // A different exercise in the same slot starts from a clean controller.
    if (old.def.id != widget.def.id) {
      _controllerOrNull?.dispose();
      _controllerOrNull = _create();
    }
  }

  ExerciseController _create() {
    final state = context.appState;
    return ExerciseController(
      def: widget.def,
      services: state.services,
      learnerId: state.learner!.id,
      mode: state.mode!,
      config: state.config,
      lessonId: widget.lessonId,
    );
  }

  @override
  void dispose() {
    _controllerOrNull?.dispose();
    super.dispose();
  }

  Widget _body(ExerciseController c) => switch (widget.def.type) {
    ExerciseType.multipleChoice => ChoiceExercise(controller: c),
    ExerciseType.matching => MatchingExercise(controller: c),
    ExerciseType.ordering => OrderingExercise(controller: c),
    ExerciseType.missingLetter ||
    ExerciseType.wordCompletion => FillBlankExercise(controller: c),
    ExerciseType.typing => TypingExercise(controller: c),
    ExerciseType.handwriting => HandwritingExercise(controller: c),
  };

  String get _hint => switch (widget.def.type) {
    ExerciseType.multipleChoice => S.choiceHint,
    ExerciseType.matching => S.matchHint,
    ExerciseType.ordering => S.orderHint,
    ExerciseType.handwriting =>
      widget.def.handwritingMode == 'trace' ? S.tracePrompt : S.writeHere,
    _ => '',
  };

  @override
  Widget build(BuildContext context) {
    final prompt = widget.def.prompt;
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final c = _controller;
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      if (prompt.illustration != null) ...[
                        IllustrationView(
                          illustration: prompt.illustration,
                          size: 64,
                        ),
                        const SizedBox(width: 16),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (prompt.text != null)
                              Text(
                                prompt.text!,
                                key: const ValueKey('prompt-text'),
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall,
                              ),
                            if (_hint.isNotEmpty)
                              Text(
                                _hint,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                          ],
                        ),
                      ),
                      if (prompt.text != null || prompt.audioAsset != null)
                        SpeakerButton(
                          key: const ValueKey('prompt-listen'),
                          label: S.listen,
                          onPressed: () =>
                              context.services.audio.playMedium(prompt),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _body(c),
              const SizedBox(height: 16),
              if (c.message != null)
                Center(
                  child: FeedbackBanner(
                    key: const ValueKey('feedback'),
                    message: c.message!,
                    kind: c.messageKind,
                  ),
                ),
              if (c.phase == ExercisePhase.revealed && c.revealedAnswer != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Center(
                    child: Text(
                      '${S.answerIs}: ${c.revealedAnswer}',
                      key: const ValueKey('revealed-answer'),
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              if (c.finished)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Center(
                    child: FilledButton.icon(
                      key: const ValueKey('exercise-next'),
                      onPressed: widget.onDone,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text(S.next),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
