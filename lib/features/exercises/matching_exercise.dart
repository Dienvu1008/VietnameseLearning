import 'package:flutter/material.dart';
import 'package:learning_core/learning_core.dart';

import '../../ui/widgets.dart';
import 'exercise_controller.dart';

const _pairColors = [
  Color(0xFFBBDEFB),
  Color(0xFFC8E6C9),
  Color(0xFFFFE0B2),
  Color(0xFFE1BEE7),
  Color(0xFFFFF59D),
  Color(0xFFB2EBF2),
];

/// Deterministic shuffle that never returns the identity order for n > 1, so
/// the answer is not "everything in the same row".
List<int> shuffledOrder(int n, String seed) {
  final order = List<int>.generate(n, (i) => i);
  var h = seed.hashCode.abs();
  for (var i = n - 1; i > 0; i--) {
    h = (h * 1103515245 + 12345) & 0x7fffffff;
    final j = h % (i + 1);
    final tmp = order[i];
    order[i] = order[j];
    order[j] = tmp;
  }
  if (n > 1 && List.generate(n, (i) => i).toString() == order.toString()) {
    order.add(order.removeAt(0));
  }
  return order;
}

/// Tap a picture, then tap the word that goes with it.
class MatchingExercise extends StatefulWidget {
  const MatchingExercise({super.key, required this.controller});

  final ExerciseController controller;

  @override
  State<MatchingExercise> createState() => _MatchingExerciseState();
}

class _MatchingExerciseState extends State<MatchingExercise> {
  late final List<int> _rightOrder = shuffledOrder(
    widget.controller.def.pairs.length,
    widget.controller.def.id,
  );
  final Map<int, int> _matches = {}; // left index -> right (original) index
  final Set<int> _locked = {};
  int? _selected;

  int _colorOf(int left) => left % _pairColors.length;

  Future<void> _tapLeft(int i) async {
    if (widget.controller.finished || _locked.contains(i)) return;
    setState(() {
      if (_matches.containsKey(i)) {
        _matches.remove(i);
        _selected = i;
      } else {
        _selected = _selected == i ? null : i;
      }
    });
  }

  Future<void> _tapRight(int rightIndex) async {
    final c = widget.controller;
    if (c.finished) return;
    final taken = _matches.entries
        .where((e) => e.value == rightIndex)
        .map((e) => e.key);
    if (taken.isNotEmpty) {
      if (_locked.contains(taken.first)) return;
      setState(() => _matches.remove(taken.first));
      return;
    }
    final left = _selected;
    if (left == null) return;
    setState(() {
      _matches[left] = rightIndex;
      _selected = null;
    });
    if (_matches.length == c.def.pairs.length) {
      final result = await c.submit(MatchingResponse(Map.of(_matches)));
      if (!mounted || result.correct) return;
      setState(() {
        // Keep the pairs that were right, let the child redo the others.
        for (final e in _matches.entries.toList()) {
          if (e.key == e.value) {
            _locked.add(e.key);
          } else {
            _matches.remove(e.key);
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final pairs = c.def.pairs;
    final scheme = Theme.of(context).colorScheme;
    final revealed = c.phase == ExercisePhase.revealed;

    Widget left(int i) {
      final paired = _matches.containsKey(i) || revealed;
      return AnswerTile(
        key: ValueKey('left-$i'),
        selected: _selected == i,
        good: _locked.contains(i) || c.correct || revealed,
        onTap: () => _tapLeft(i),
        child: Container(
          decoration: paired
              ? BoxDecoration(
                  color: _pairColors[_colorOf(i)],
                  borderRadius: BorderRadius.circular(16),
                )
              : null,
          padding: const EdgeInsets.all(6),
          child: MediumView(medium: pairs[i].$1, textSize: 30, pictureSize: 52),
        ),
      );
    }

    Widget right(int original) {
      final owner = _matches.entries
          .where((e) => e.value == original)
          .map((e) => e.key)
          .firstOrNull;
      return AnswerTile(
        key: ValueKey('right-$original'),
        good:
            (owner != null && _locked.contains(owner)) || c.correct || revealed,
        onTap: () => _tapRight(original),
        child: Container(
          decoration: owner != null || revealed
              ? BoxDecoration(
                  color: _pairColors[_colorOf(owner ?? original)],
                  borderRadius: BorderRadius.circular(16),
                )
              : null,
          padding: const EdgeInsets.all(6),
          child: MediumView(
            medium: pairs[original].$2,
            textSize: 30,
            pictureSize: 52,
          ),
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              for (var i = 0; i < pairs.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SizedBox(width: double.infinity, child: left(i)),
                ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Icon(Icons.swap_horiz_rounded, color: scheme.outline, size: 32),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            children: [
              for (final original in _rightOrder)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: right(original),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
