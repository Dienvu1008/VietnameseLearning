import 'package:flutter/material.dart';
import 'package:learning_core/learning_core.dart';

import '../../ui/widgets.dart';
import 'exercise_controller.dart';

/// Keeps every correct choice and fills up with the others, in content order,
/// until [max] choices are shown.
List<Choice> visibleChoices(ExerciseDef def, int max) {
  if (def.choices.length <= max) return def.choices;
  // Fill-blank exercises have no `correct` list: the right choice is the one equal to the blank.
  bool isCorrect(Choice c) => def.correctChoices.isNotEmpty
      ? def.correctChoices.contains(c.id)
      : c.medium.text == def.blankAnswer;
  final correct = def.choices.where(isCorrect).toList();
  final others = def.choices.where((c) => !isCorrect(c)).toList();
  final keep = {...correct, ...others.take(max - correct.length)};
  return [
    for (final c in def.choices)
      if (keep.contains(c)) c,
  ];
}

/// A grid of big answer tiles. Tapping a tile is the answer.
class ChoiceGrid extends StatelessWidget {
  const ChoiceGrid({
    super.key,
    required this.choices,
    required this.onPick,
    required this.wrong,
    required this.correctIds,
    required this.finished,
  });

  final List<Choice> choices;
  final void Function(Choice choice) onPick;
  final Set<String> wrong;
  final Set<String> correctIds;
  final bool finished;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      runSpacing: 16,
      children: [
        for (final c in choices)
          SizedBox(
            width: 190,
            child: AnswerTile(
              minHeight: 120,
              key: ValueKey('choice-${c.id}'),
              good: finished && correctIds.contains(c.id),
              dimmed:
                  wrong.contains(c.id) ||
                  (finished && !correctIds.contains(c.id)),
              onTap: finished || wrong.contains(c.id) ? null : () => onPick(c),
              semanticLabel: c.medium.text,
              child: MediumView(
                medium: c.medium,
                textSize: 36,
                pictureSize: 52,
              ),
            ),
          ),
      ],
    );
  }
}

class ChoiceExercise extends StatefulWidget {
  const ChoiceExercise({super.key, required this.controller});

  final ExerciseController controller;

  @override
  State<ChoiceExercise> createState() => _ChoiceExerciseState();
}

class _ChoiceExerciseState extends State<ChoiceExercise> {
  final Set<String> _wrong = {};

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ChoiceGrid(
      choices: visibleChoices(c.def, c.config.maxChoices),
      wrong: _wrong,
      correctIds: c.def.correctChoices.toSet(),
      finished: c.finished,
      onPick: (choice) async {
        final result = await c.submit(ChoiceResponse({choice.id}));
        if (!result.correct && mounted) setState(() => _wrong.add(choice.id));
      },
    );
  }
}
