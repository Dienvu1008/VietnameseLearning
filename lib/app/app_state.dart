import 'package:flutter/foundation.dart';
import 'package:learning_core/learning_core.dart';

import 'services.dart';

const _currentLearnerKey = 'current_learner_id';
const _inkEngineKey = 'ink_engine';

/// The selected learner and learning mode. One learner per device in the MVP;
/// storage already supports several.
class AppState extends ChangeNotifier {
  AppState(this.services);

  final AppServices services;
  Learner? _learner;
  bool _loaded = false;

  bool get isLoaded => _loaded;
  Learner? get learner => _learner;
  LearningMode? get mode => _learner?.mode;
  ModeConfig get config => ModeConfig.of(mode ?? LearningMode.preschool);

  Future<void> load() async {
    final id = await services.settings.get(_currentLearnerKey);
    if (id != null) _learner = await services.learners.byId(id);
    final ink = await services.settings.get(_inkEngineKey);
    if (ink != null && services.inkFactories.containsKey(ink))
      services.inkEngine = ink;
    _loaded = true;
    notifyListeners();
  }

  Future<void> chooseMode(LearningMode mode) async {
    final existing = _learner;
    final updated = existing == null
        ? Learner(
            id: services.newId(),
            nickname: 'Bé',
            mode: mode,
            createdAt: services.clock(),
          )
        : existing.copyWith(mode: mode);
    await services.learners.save(updated);
    await services.settings.set(_currentLearnerKey, updated.id);
    _learner = updated;
    notifyListeners();
  }

  String get inkEngine => services.inkEngine;

  Future<void> setInkEngine(String id) async {
    if (!services.inkFactories.containsKey(id)) return;
    services.inkEngine = id;
    await services.settings.set(_inkEngineKey, id);
    notifyListeners();
  }

  /// Deletes progress and recordings of the current learner, then returns to mode selection.
  Future<void> deleteCurrentLearnerData() async {
    final l = _learner;
    if (l == null) return;
    final recs = await services.recordings.forLearner(l.id);
    for (final r in recs) {
      await services.recordingFiles.delete(r.path);
      await services.recordings.remove(r.id);
    }
    await services.progress.deleteLearnerData(l.id);
    await services.learners.delete(l.id);
    await services.settings.remove(_currentLearnerKey);
    _learner = null;
    notifyListeners();
  }
}
