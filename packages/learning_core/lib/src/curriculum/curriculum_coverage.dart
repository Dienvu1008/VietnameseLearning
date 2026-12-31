import '../content/content_models.dart';
import '../content/content_pack.dart';
import 'curriculum_models.dart';

/// Where in a pack an outcome is addressed.
class OutcomeEvidence {
  const OutcomeEvidence(
      {required this.packId,
      required this.lessonId,
      required this.lessonOrder,
      required this.mode,
      this.exerciseIds = const []});

  final String packId;
  final String lessonId;
  final int lessonOrder;
  final LearningMode mode;
  final List<String> exerciseIds;
}

enum CoverageLevel {
  /// No lesson names this outcome.
  none,

  /// A lesson names it but no exercise practises it.
  lessonOnly,

  /// A lesson names it and at least one exercise provides evidence.
  practised,
}

class OutcomeCoverage {
  const OutcomeCoverage(this.outcome, this.evidence, this.level, this.problems);

  final LearningOutcome outcome;
  final List<OutcomeEvidence> evidence;
  final CoverageLevel level;

  /// For example a prerequisite that is taught after the outcome that needs it.
  final List<String> problems;
}

class CoverageReport {
  CoverageReport(this.curriculum, this.items, this.packs);

  final Curriculum curriculum;
  final List<OutcomeCoverage> items;
  final List<String> packs;

  Iterable<OutcomeCoverage> forStage(String stage) =>
      items.where((i) => i.outcome.stage == stage);

  int count(String stage, CoverageLevel level) =>
      forStage(stage).where((i) => i.level == level).length;

  /// Review status of the content behind each covered outcome: packs are drafts until reviewed.
  String toMarkdown() {
    final b = StringBuffer()
      ..writeln('# Curriculum coverage: ${curriculum.title}')
      ..writeln()
      ..writeln(
          'Curriculum `${curriculum.id}` ${curriculum.version}. Packs: ${packs.isEmpty ? '(none)' : packs.join(', ')}.')
      ..writeln()
      ..writeln(
          'Coverage means a lesson or exercise names the outcome. It does not mean the outcome is taught well, or that the content has been reviewed.')
      ..writeln();
    for (final stage in curriculum.stages) {
      final list = forStage(stage.id).toList();
      b
        ..writeln('## ${stage.title} (${stage.id}, ${stage.ageBand})')
        ..writeln()
        ..writeln(
            'Outcomes: ${list.length}. Practised: ${count(stage.id, CoverageLevel.practised)}, '
            'lesson only: ${count(stage.id, CoverageLevel.lessonOnly)}, not covered: ${count(stage.id, CoverageLevel.none)}.')
        ..writeln()
        ..writeln('| Outcome | Title | Coverage | Lessons | Problems |')
        ..writeln('|---|---|---|---|---|');
      for (final i in list) {
        final lessons = {for (final e in i.evidence) e.lessonId}.join(', ');
        b.writeln(
            '| `${i.outcome.id}` | ${i.outcome.title} | ${_label(i.level)} | ${lessons.isEmpty ? '-' : lessons} | ${i.problems.isEmpty ? '-' : i.problems.join('; ')} |');
      }
      b.writeln();
    }
    return b.toString();
  }

  static String _label(CoverageLevel l) => switch (l) {
        CoverageLevel.none => 'GAP',
        CoverageLevel.lessonOnly => 'lesson only',
        CoverageLevel.practised => 'practised',
      };
}

/// Computes which outcomes the [packs] cover, and flags prerequisites that are
/// never taught or taught later than the outcome that needs them.
CoverageReport buildCoverage(Curriculum curriculum, List<ContentPack> packs) {
  final evidence = <String, List<OutcomeEvidence>>{};
  for (final pack in packs) {
    for (final lesson in pack.lessons) {
      for (final entry in lesson.modes.entries) {
        final exercisesByOutcome = <String, List<String>>{};
        for (final exId in entry.value.exercises) {
          final ex = pack.exercises[exId];
          if (ex == null) continue;
          for (final o in ex.outcomes) {
            exercisesByOutcome.putIfAbsent(o, () => []).add(exId);
          }
        }
        for (final o in {...entry.value.outcomes, ...exercisesByOutcome.keys}) {
          evidence.putIfAbsent(o, () => []).add(
                OutcomeEvidence(
                  packId: pack.id,
                  lessonId: lesson.id,
                  lessonOrder: lesson.order,
                  mode: entry.key,
                  exerciseIds: exercisesByOutcome[o] ?? const [],
                ),
              );
        }
      }
    }
  }

  int? firstOrder(String outcomeId, String stageMode) {
    final e = evidence[outcomeId];
    if (e == null || e.isEmpty) return null;
    final orders =
        e.where((x) => x.mode.id == stageMode).map((x) => x.lessonOrder);
    return orders.isEmpty ? null : orders.reduce((a, b) => a < b ? a : b);
  }

  final items = <OutcomeCoverage>[];
  for (final o in curriculum.outcomes) {
    final ev = evidence[o.id] ?? const <OutcomeEvidence>[];
    final practised = ev.any((e) => e.exerciseIds.isNotEmpty);
    final level = ev.isEmpty
        ? CoverageLevel.none
        : (practised ? CoverageLevel.practised : CoverageLevel.lessonOnly);
    final problems = <String>[];
    final stage = curriculum.stages.where((s) => s.id == o.stage).firstOrNull;
    if (ev.isNotEmpty && stage != null) {
      for (final p in o.prerequisites) {
        final pre = curriculum.outcomeById[p];
        if (pre == null) continue;
        for (final mode in stage.modes) {
          final mine = firstOrder(o.id, mode);
          if (mine == null) continue;
          final theirs = pre.stage == o.stage ? firstOrder(p, mode) : null;
          if (pre.stage == o.stage && theirs == null) {
            problems.add('prerequisite $p is not covered in $mode');
          } else if (theirs != null && theirs > mine) {
            problems.add(
                'prerequisite $p comes after (lesson $theirs vs $mine) in $mode');
          }
        }
      }
    }
    items.add(OutcomeCoverage(o, ev, level, problems));
  }
  return CoverageReport(
      curriculum, items, [for (final p in packs) '${p.id} ${p.version}']);
}
