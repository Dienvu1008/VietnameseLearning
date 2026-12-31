import 'package:flutter/material.dart';
import 'package:learning_core/learning_core.dart';

import '../../ui/strings.dart';
import 'choice_exercise.dart';
import 'exercise_controller.dart';

/// Missing letter and word completion. Shows the text with a box where the
/// blank is. With choices, tapping one answers. Without, the child types.
class FillBlankExercise extends StatefulWidget {
  const FillBlankExercise({super.key, required this.controller});

  final ExerciseController controller;

  @override
  State<FillBlankExercise> createState() => _FillBlankExerciseState();
}

class _FillBlankExerciseState extends State<FillBlankExercise> {
  final Set<String> _wrong = {};
  final _text = TextEditingController();
  String? _picked;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit(String answer) async {
    final c = widget.controller;
    setState(() => _picked = answer);
    final r = await c.submit(TextResponse(answer));
    if (!mounted) return;
    setState(() {
      if (!r.correct && !r.needsMoreInput) {
        _wrong.add(answer);
        _picked = null; // let the child try again
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final def = c.def;
    final text = def.text!;
    final start = def.blankStart!;
    final end = def.blankEnd!;
    final shown = c.correct ? def.blankAnswer! : (_picked ?? '');
    final scheme = Theme.of(context).colorScheme;
    const style = TextStyle(fontSize: 64, fontWeight: FontWeight.w700);

    final choices = def.choices;
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(text.substring(0, start), style: style),
            Container(
              key: const ValueKey('blank'),
              constraints: const BoxConstraints(minWidth: 64, minHeight: 80),
              margin: const EdgeInsets.symmetric(horizontal: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: c.correct
                    ? scheme.primaryContainer
                    : scheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: c.correct ? scheme.primary : scheme.tertiary,
                  width: 3,
                ),
              ),
              alignment: Alignment.center,
              child: Text(shown.isEmpty ? '' : shown, style: style),
            ),
            Text(text.substring(end), style: style),
          ],
        ),
        const SizedBox(height: 24),
        if (choices.isNotEmpty)
          ChoiceGrid(
            choices: visibleChoices(def, c.config.maxChoices),
            wrong: {
              for (final ch in choices)
                if (_wrong.contains(ch.medium.text)) ch.id,
            },
            correctIds: {
              for (final ch in choices)
                if (ch.medium.text == def.blankAnswer) ch.id,
            },
            finished: c.finished,
            onPick: (ch) => _submit(ch.medium.text!),
          )
        else
          SizedBox(
            width: 320,
            child: TextField(
              key: const ValueKey('answer-field'),
              controller: _text,
              enabled: !c.finished,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 36),
              decoration: const InputDecoration(
                hintText: S.typeHere,
                border: OutlineInputBorder(),
              ),
              onSubmitted: _submit,
            ),
          ),
      ],
    );
  }
}
