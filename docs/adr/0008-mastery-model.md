# ADR-0008: Attempt-based mastery, lesson completion kept separate

Status: Accepted. Default thresholds are engineering estimates and need educator review (R-05).

## Decision
- Attempts are append-only and are the only input to skill state.
- Mastery requires: at least 5 attempts, recency- and difficulty-weighted accuracy ≥ 0.85 over the latest 8, the last 3 correct without hints, and correct answers on at least 2 calendar days.
- Correct-with-hint counts as half credit. Attempt weight halves every 21 days.
- Mastered skills are flagged for review after 7 idle days. Weak skills (≥ 3 attempts, weighted accuracy < 0.6) are recommended first.
- Lesson completion (with a repetition counter) is stored separately and never marks skills mastered.
- All numbers live in `MasteryPolicy`.

## Consequences
A child cannot reach "mastered" in one sitting, which is intended. Policies can be tuned per content pack later.