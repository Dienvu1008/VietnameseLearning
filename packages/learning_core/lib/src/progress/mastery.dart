import 'dart:math' as math;

import 'progress_models.dart';

enum SkillStatus {
  /// No attempt yet.
  unseen,

  /// Attempted but too little or too inaccurate to count as practised.
  learning,

  /// Enough attempts to judge, but the mastery criteria are not all met.
  practicing,

  /// Every criterion of the [MasteryPolicy] is met.
  mastered,
}

/// Configurable rules for "demonstrated mastery". A single correct answer, or
/// finishing a lesson, never satisfies them.
class MasteryPolicy {
  const MasteryPolicy({
    this.minAttempts = 5,
    this.window = 8,
    this.minWeightedAccuracy = 0.85,
    this.recentStreak = 3,
    this.minDistinctDays = 2,
    this.halfLifeDays = 21,
    this.hintCredit = 0.5,
    this.difficultyStep = 0.25,
    this.reviewAfterDays = 7,
    this.weakAccuracy = 0.6,
    this.weakMinAttempts = 3,
  });

  /// Total attempts needed before mastery can be declared.
  final int minAttempts;

  /// Only the most recent [window] attempts are judged, so old mistakes fade.
  final int window;
  final double minWeightedAccuracy;

  /// The latest [recentStreak] attempts must all be correct without hints.
  final int recentStreak;

  /// Correct answers in the window must come from at least this many calendar days
  /// (repeated, spaced success, not one sitting).
  final int minDistinctDays;

  /// An attempt's weight halves every [halfLifeDays].
  final double halfLifeDays;

  /// Credit for a correct answer that needed a hint (0..1).
  final double hintCredit;

  /// Extra weight per difficulty level above 1.
  final double difficultyStep;

  /// A mastered skill becomes due for review after this many days without practice.
  final int reviewAfterDays;
  final double weakAccuracy;
  final int weakMinAttempts;

  double difficultyWeight(int difficulty) =>
      1 + difficultyStep * (math.max(1, difficulty) - 1);
}

class SkillState {
  const SkillState({
    required this.skillId,
    required this.status,
    required this.attempts,
    required this.correct,
    required this.incorrect,
    required this.repeated,
    required this.weightedAccuracy,
    required this.reviewDue,
    this.lastAttemptAt,
    this.lastCorrectAt,
    this.masteredAt,
  });

  final String skillId;
  final SkillStatus status;
  final int attempts;
  final int correct;
  final int incorrect;

  /// Attempts after the first one.
  final int repeated;

  /// Recency-, difficulty- and hint-weighted accuracy over the window (0..1).
  final double weightedAccuracy;
  final bool reviewDue;
  final DateTime? lastAttemptAt;
  final DateTime? lastCorrectAt;

  /// When the criteria were first satisfied, if ever.
  final DateTime? masteredAt;
}

class MasteryCalculator {
  const MasteryCalculator([this.policy = const MasteryPolicy()]);

  final MasteryPolicy policy;

  /// Computes the state of one skill from all of its [attempts].
  SkillState compute(String skillId, List<Attempt> attempts, DateTime now) {
    if (attempts.isEmpty) {
      return SkillState(
        skillId: skillId,
        status: SkillStatus.unseen,
        attempts: 0,
        correct: 0,
        incorrect: 0,
        repeated: 0,
        weightedAccuracy: 0,
        reviewDue: false,
      );
    }
    final sorted = [...attempts]..sort((a, b) => a.at.compareTo(b.at));
    final correct = sorted.where((a) => a.correct).length;
    final status = _statusAt(sorted, now);
    final acc = _windowAccuracy(sorted, now);
    final last = sorted.last;
    final lastCorrect =
        sorted.where((a) => a.correct).map((a) => a.at).fold<DateTime?>(
              null,
              (p, e) => p == null || e.isAfter(p) ? e : p,
            );

    DateTime? masteredAt;
    for (var i = policy.minAttempts; i <= sorted.length; i++) {
      final prefix = sorted.sublist(0, i);
      if (_statusAt(prefix, prefix.last.at) == SkillStatus.mastered) {
        masteredAt = prefix.last.at;
        break;
      }
    }

    final idleDays = now.difference(last.at).inDays;
    final due =
        status == SkillStatus.mastered && idleDays >= policy.reviewAfterDays;
    return SkillState(
      skillId: skillId,
      status: status,
      attempts: sorted.length,
      correct: correct,
      incorrect: sorted.length - correct,
      repeated: sorted.length - 1,
      weightedAccuracy: acc,
      reviewDue: due,
      lastAttemptAt: last.at,
      lastCorrectAt: lastCorrect,
      masteredAt: masteredAt,
    );
  }

  SkillStatus _statusAt(List<Attempt> sorted, DateTime now) {
    if (sorted.isEmpty) return SkillStatus.unseen;
    final windowed = sorted.length > policy.window
        ? sorted.sublist(sorted.length - policy.window)
        : sorted;
    final acc = _windowAccuracy(sorted, now);

    if (sorted.length >= policy.minAttempts &&
        acc >= policy.minWeightedAccuracy) {
      final streakOk = windowed.length >= policy.recentStreak &&
          windowed
              .sublist(windowed.length - policy.recentStreak)
              .every((a) => a.correct && a.hintsUsed == 0);
      final days = windowed
          .where((a) => a.correct)
          .map((a) => _day(a.at))
          .toSet()
          .length;
      if (streakOk && days >= policy.minDistinctDays)
        return SkillStatus.mastered;
    }
    if (sorted.length >= 2 && acc >= 0.5) return SkillStatus.practicing;
    if (sorted.length >= policy.minAttempts) return SkillStatus.practicing;
    return SkillStatus.learning;
  }

  double _windowAccuracy(List<Attempt> sorted, DateTime now) {
    final windowed = sorted.length > policy.window
        ? sorted.sublist(sorted.length - policy.window)
        : sorted;
    var num = 0.0;
    var den = 0.0;
    for (final a in windowed) {
      final ageDays = math.max(0, now.difference(a.at).inMinutes) / (60 * 24);
      final w = policy.difficultyWeight(a.difficulty) *
          math.pow(0.5, ageDays / policy.halfLifeDays);
      final credit =
          a.correct ? (a.hintsUsed > 0 ? policy.hintCredit : 1.0) : 0.0;
      num += w * credit;
      den += w;
    }
    return den == 0 ? 0 : num / den;
  }

  (int, int, int) _day(DateTime d) => (d.year, d.month, d.day);

  /// Computes the state of every skill that has attempts.
  Map<String, SkillState> computeAll(Iterable<Attempt> attempts, DateTime now) {
    final bySkill = <String, List<Attempt>>{};
    for (final a in attempts) {
      bySkill.putIfAbsent(a.skillId, () => []).add(a);
    }
    return {
      for (final e in bySkill.entries) e.key: compute(e.key, e.value, now)
    };
  }

  /// True when a skill with enough attempts is performing poorly.
  bool isWeak(SkillState s) =>
      s.status != SkillStatus.mastered &&
      s.attempts >= policy.weakMinAttempts &&
      s.weightedAccuracy < policy.weakAccuracy;
}
