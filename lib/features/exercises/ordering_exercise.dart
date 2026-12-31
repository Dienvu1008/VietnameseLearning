import 'package:flutter/material.dart';
import 'package:learning_core/learning_core.dart';

import '../../ui/widgets.dart';
import 'exercise_controller.dart';
import 'matching_exercise.dart' show shuffledOrder;

/// Arrange syllables into a word by tapping them in order. Tapping a placed
/// piece returns it to the bank.
class OrderingExercise extends StatefulWidget {
  const OrderingExercise({super.key, required this.controller});

  final ExerciseController controller;

  @override
  State<OrderingExercise> createState() => _OrderingExerciseState();
}

class _OrderingExerciseState extends State<OrderingExercise> {
  late final List<int> _bankOrder = shuffledOrder(
    widget.controller.def.pieces.length,
    widget.controller.def.id,
  );
  final List<int> _placed =
      []; // indices into def.pieces, in the order the child chose

  Future<void> _place(int piece) async {
    final c = widget.controller;
    if (c.finished || _placed.contains(piece)) return;
    setState(() => _placed.add(piece));
    if (_placed.length == c.def.pieces.length) {
      final result = await c.submit(
        OrderingResponse([for (final i in _placed) c.def.pieces[i]]),
      );
      if (mounted && !result.correct) setState(_placed.clear);
    }
  }

  void _unplace(int piece) {
    if (widget.controller.finished) return;
    setState(() => _placed.remove(piece));
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final pieces = c.def.pieces;
    final scheme = Theme.of(context).colorScheme;
    final shownOrder = c.finished
        ? List<int>.generate(pieces.length, (i) => i)
        : _placed;

    return Column(
      children: [
        Container(
          key: const ValueKey('answer-row'),
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 110),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.correct ? scheme.primaryContainer : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: scheme.outlineVariant, width: 2),
          ),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final i in shownOrder)
                AnswerTile(
                  key: ValueKey('placed-$i'),
                  good: c.finished,
                  onTap: () => _unplace(i),
                  child: Text(
                    pieces[i],
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final i in _bankOrder)
              AnswerTile(
                key: ValueKey('bank-$i'),
                dimmed: _placed.contains(i) || c.finished,
                onTap: _placed.contains(i) || c.finished
                    ? null
                    : () => _place(i),
                child: Text(
                  pieces[i],
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
