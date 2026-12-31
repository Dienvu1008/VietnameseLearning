# ADR-0013: Optional local parent PIN

Status: Accepted

## Context
The arithmetic gate keeps small children out but is not authentication. Parent-only operations: viewing progress, playing and deleting recordings, deleting all data.

## Decision
- An optional 4 to 8 digit PIN, set and removed in the parent area. Without a PIN the arithmetic gate remains.
- Stored as random 16-byte salt + PBKDF2-HMAC-SHA256 (60,000 iterations, count stored with the hash) in the settings table. Never in clear. Derivation runs in a background isolate.
- Five wrong tries lock the check for 30 s, doubling per further five tries up to 15 min. The lock is stored, so restarting the app does not reset it.
- No recovery question, no master code, no account. "Forgot PIN" erases the learner's progress and recordings first and then clears the PIN, so protection is never bypassed silently.
- Not used: `flutter_secure_storage` (extra native dependency, and the threat is a child with the device, not a file-system attacker).

## Security boundary
The PIN protects against a child using the app. It does **not** protect against anyone who can read the app's data files or the database; recordings and progress are not encrypted at rest. Documented in the app and in `docs/SECURITY_PRIVACY_REVIEW.md`.

## Consequences
Simple, offline, testable (domain tests with a fake clock). Weaker than OS-keystore storage; revisit if cloud sync or accounts are ever added.