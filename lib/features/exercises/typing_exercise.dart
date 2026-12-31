import 'package:flutter/material.dart';
import 'package:learning_core/learning_core.dart';

import '../../ui/strings.dart';
import 'exercise_controller.dart';

/// Type the answer with the keyboard (physical or on screen).
class TypingExercise extends StatefulWidget {
  const TypingExercise({super.key, required this.controller});

  final ExerciseController controller;

  @override
  State<TypingExercise> createState() => _TypingExerciseState();
}

class _TypingExerciseState extends State<TypingExercise> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final r = await widget.controller.submit(TextResponse(_text.text));
    if (mounted && !r.correct && !r.needsMoreInput) {
      _text.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _text.text.length,
      );
      _focus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return Column(
      children: [
        SizedBox(
          width: 420,
          child: TextField(
            key: const ValueKey('answer-field'),
            controller: _text,
            focusNode: _focus,
            enabled: !c.finished,
            autofocus: true,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w600),
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              hintText: S.typeHere,
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => _submit(),
          ),
        ),
        const SizedBox(height: 16),
        if (!c.finished)
          FilledButton.icon(
            key: const ValueKey('check'),
            onPressed: _submit,
            icon: const Icon(Icons.check_rounded),
            label: const Text(S.check),
          ),
      ],
    );
  }
}
