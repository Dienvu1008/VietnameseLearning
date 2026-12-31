import 'package:flutter/material.dart';
import 'package:learning_core/learning_core.dart';

import '../../handwriting/ink_surface.dart';
import '../../ui/strings.dart';
import 'exercise_controller.dart';

/// Writing on screen with a finger, mouse or stylus.
///
/// `trace` exercises follow a faint guide and are checked geometrically.
/// `free` exercises cannot be recognised automatically: after writing, the
/// child (or a parent) compares with the model and says whether it matches.
class HandwritingExercise extends StatefulWidget {
  const HandwritingExercise({super.key, required this.controller});

  final ExerciseController controller;

  @override
  State<HandwritingExercise> createState() => _HandwritingExerciseState();
}

class _HandwritingExerciseState extends State<HandwritingExercise> {
  late final InkSurface _surface = widget.controller.services
      .inkSurfaceFactory();
  int _seenWrong = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onController);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onController);
    _surface.dispose();
    super.dispose();
  }

  void _onController() {
    // After a wrong attempt, start with a clean page.
    if (widget.controller.wrongAttempts != _seenWrong) {
      _seenWrong = widget.controller.wrongAttempts;
      _surface.controller.clear();
    }
  }

  bool get _isTrace => widget.controller.def.handwritingMode == 'trace';

  bool get _awaitingSelfCheck =>
      !widget.controller.finished &&
      widget.controller.lastResult?.feedback == FeedbackCode.needsSelfCheck;

  Future<void> _check() => widget.controller.submit(
    HandwritingResponse(strokes: _surface.controller.strokes),
  );

  Future<void> _selfCheck(bool same) => widget.controller.submit(
    HandwritingResponse(
      strokes: _surface.controller.strokes,
      selfJudgedCorrect: same,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final def = c.def;
    return Column(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: _surface.buildCanvas(
            context,
            guide: _isTrace ? def.guide : const [],
            semanticLabel: S.writeHere,
          ),
        ),
        const SizedBox(height: 16),
        ListenableBuilder(
          listenable: _surface.controller,
          builder: (context, _) {
            final empty = _surface.controller.isEmpty;
            if (_awaitingSelfCheck) {
              return Column(
                children: [
                  Text(
                    S.modelAnswer,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    def.expected ?? '',
                    key: const ValueKey('model-answer'),
                    style: const TextStyle(
                      fontSize: 72,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    S.selfCheckQuestion,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      FilledButton.icon(
                        key: const ValueKey('self-yes'),
                        onPressed: () => _selfCheck(true),
                        icon: const Icon(Icons.thumb_up_alt_rounded),
                        label: const Text(S.selfCheckYes),
                      ),
                      OutlinedButton.icon(
                        key: const ValueKey('self-no'),
                        onPressed: () => _selfCheck(false),
                        icon: const Icon(Icons.edit_rounded),
                        label: const Text(S.selfCheckNo),
                      ),
                    ],
                  ),
                ],
              );
            }
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                OutlinedButton.icon(
                  key: const ValueKey('ink-undo'),
                  onPressed: !c.finished && _surface.controller.canUndo
                      ? _surface.controller.undo
                      : null,
                  icon: const Icon(Icons.undo_rounded),
                  label: const Text(S.undo),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('ink-clear'),
                  onPressed: !c.finished && !empty
                      ? _surface.controller.clear
                      : null,
                  icon: const Icon(Icons.delete_sweep_rounded),
                  label: const Text(S.clear),
                ),
                if (!c.finished)
                  FilledButton.icon(
                    key: const ValueKey('ink-check'),
                    onPressed: empty ? null : _check,
                    icon: const Icon(Icons.check_rounded),
                    label: Text(_isTrace ? S.check : S.done),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
