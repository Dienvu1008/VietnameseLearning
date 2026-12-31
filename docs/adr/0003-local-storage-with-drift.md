# ADR-0003: SQLite through Drift behind repository interfaces

Status: Accepted

## Context
Offline-first. Needs relational queries (attempts by skill and date), migrations that can be tested, Android and Windows support. Cloud sync is explicitly not required.

## Decision
- Drift with `drift_flutter` (native SQLite) in the app. Generated code is committed so CI and new developers do not need `build_runner` to build.
- Domain code depends only on repository interfaces in `learning_core`; in-memory implementations serve domain tests.
- Tables: `learners`, `attempts` (append-only), `lesson_progress`, `settings`, `recordings`. Schema version starts at 1; every change adds a migration step and a test that opens the previous schema.
- Application configuration (settings) is separate from progress and from content metadata. Recordings are files plus metadata rows.
- No Firebase or Supabase.

## Consequences
- A sync-capable repository can be added later.
- Attempts are never updated or deleted except by an explicit "delete learner data" action.
- Alternative rejected: sqflite plus sqflite_common_ffi (two code paths, hand-written SQL).