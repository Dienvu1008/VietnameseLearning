# Coding standards

- Dart: `dart format`, analyzer clean (`strict-casts`, `strict-raw-types`), lints in each `analysis_options.yaml`. No `print`.
- Packages in `packages/` import no Flutter. Only `lib/` may import Flutter or plugins.
- Public classes and non-obvious behaviour have doc comments that say why, not what.
- Content ids are stable lowercase ASCII; display text never serves as an id.
- Immutable models; state in `ChangeNotifier` controllers that are unit-testable without a widget tree.
- Time and ids are injected (`Clock`, `IdGenerator`), never read from globals inside domain code.
- No `Future.delayed` for animation or audio synchronisation.
- Errors that a child could meet are caught at the UI boundary and shown as a friendly message with a next step. No raw exception text in the UI.
- Never silently discard learner data. Deletion is an explicit parent action.
- UI strings live in `lib/ui/strings.dart` (Vietnamese). No string literals for user text inside widgets.
- Commits: Conventional Commits (`feat(scope):`, `fix:`, `docs:`, `test:`, `chore:`, `ci:`).