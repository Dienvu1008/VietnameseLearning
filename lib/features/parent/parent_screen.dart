import 'dart:async';

import 'package:flutter/material.dart';
import 'package:learning_core/learning_core.dart';

import '../../app/app_scope.dart';
import '../../ui/responsive.dart';
import '../../ui/strings.dart';
import 'pin_widgets.dart';

/// Parent area: a simple arithmetic gate, then progress, recordings and data deletion.
/// The gate keeps young children out; it is not a security feature.
class ParentScreen extends StatefulWidget {
  const ParentScreen({super.key});

  @override
  State<ParentScreen> createState() => _ParentScreenState();
}

class _ParentScreenState extends State<ParentScreen> {
  bool _open = false;
  Future<bool>? _hasPin;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Decided once when the screen opens: a PIN set inside the dashboard does not re-lock it.
    _hasPin ??= context.services.parentPin.isSet();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(S.parentArea)),
      body: SafeArea(
        child: ContentFrame(
          maxWidth: 820,
          child: _open
              ? const _Dashboard()
              : FutureBuilder<bool>(
                  future: _hasPin,
                  builder: (context, snap) {
                    if (!snap.hasData) return const SizedBox.shrink();
                    void open() => setState(() => _open = true);
                    return snap.data!
                        ? PinGate(onPassed: open)
                        : _Gate(onPassed: open);
                  },
                ),
        ),
      ),
    );
  }
}

class _Gate extends StatefulWidget {
  const _Gate({required this.onPassed});

  final VoidCallback onPassed;

  @override
  State<_Gate> createState() => _GateState();
}

class _GateState extends State<_Gate> {
  final _answer = TextEditingController();
  late final int _a;
  late final int _b;
  bool _wrong = false;

  @override
  void initState() {
    super.initState();
    final ms = DateTime.now().millisecondsSinceEpoch;
    _a = 6 + ms % 7;
    _b = 4 + (ms ~/ 7) % 6;
  }

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  void _submit() {
    if (int.tryParse(_answer.text.trim()) == _a + _b) {
      widget.onPassed();
    } else {
      setState(() => _wrong = true);
      _answer.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline_rounded, size: 56),
            const SizedBox(height: 12),
            Text(S.gateTitle, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(S.gatePrompt),
            const SizedBox(height: 8),
            Text(
              '$_a + $_b = ?',
              key: const ValueKey('gate-question'),
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 200,
              child: TextField(
                key: const ValueKey('gate-field'),
                controller: _answer,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                autofocus: true,
                style: const TextStyle(fontSize: 32),
                onSubmitted: (_) => _submit(),
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
            ),
            if (_wrong)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(S.gateWrong, key: ValueKey('gate-wrong')),
              ),
            const SizedBox(height: 16),
            FilledButton(
              key: const ValueKey('gate-enter'),
              onPressed: _submit,
              child: const Text(S.enter),
            ),
          ],
        ),
      ),
    );
  }
}

class _Data {
  _Data(
    this.states,
    this.lessonProgress,
    this.recordings,
    this.recommendations,
  );

  final Map<String, SkillState> states;
  final List<LessonProgress> lessonProgress;
  final List<RecordingMeta> recordings;
  final List<Recommendation> recommendations;
}

class _Dashboard extends StatefulWidget {
  const _Dashboard();

  @override
  State<_Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<_Dashboard> {
  late Future<_Data> _future;
  bool _initialised = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialised) {
      _initialised = true;
      _future = _load();
    }
  }

  Future<_Data> _load() async {
    final services = context.services;
    final learner = context.appState.learner!;
    final states = await services.progressService.skillStates(learner.id);
    return _Data(
      states,
      await services.progressService.lessonProgressList(learner.id),
      await services.recordings.forLearner(learner.id),
      services.progressService.recommendations(states),
    );
  }

  void _reload() {
    final next = _load();
    setState(() {
      _future = next;
    });
  }

  Future<void> _confirmDeleteAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text(S.deleteAll),
        content: const Text(S.deleteAllWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text(S.cancel),
          ),
          FilledButton(
            key: const ValueKey('confirm-delete-all'),
            onPressed: () => Navigator.pop(c, true),
            child: const Text(S.delete),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      final nav = Navigator.of(context);
      await context.appState.deleteCurrentLearnerData();
      nav.popUntil((r) => r.isFirst);
    }
  }

  Future<void> _deleteRecording(RecordingMeta r) async {
    final services = context.services;
    await services.recordingFiles.delete(r.path);
    await services.recordings.remove(r.id);
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final services = context.services;
    final pack = services.pack;
    final mode = context.appState.mode;
    // Data was just deleted; the route is about to be popped.
    if (mode == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return FutureBuilder<_Data>(
      future: _future,
      builder: (context, snap) {
        if (!snap.hasData)
          return const Center(child: CircularProgressIndicator());
        final d = snap.data!;
        final lessons = pack.lessonsFor(mode);
        final skillIds = <String>{
          for (final l in lessons)
            ...l.allItemIds(mode, pack.exercises, pack.readings),
        };
        final summary = services.progressService.summarize(skillIds, d.states);
        final done = lessons
            .where(
              (l) => d.lessonProgress.any(
                (p) =>
                    p.lessonId == l.id &&
                    p.mode == mode &&
                    p.status == LessonStatus.completed,
              ),
            )
            .length;

        Widget stat(String label, int n, Color color) => Column(
          children: [
            Text(
              '$n',
              style: theme.textTheme.displaySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(label),
          ],
        );

        return ListView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: [
            Text(S.progressTitle, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${S.lessonsDone}: $done / ${lessons.length}',
                      key: const ValueKey('lessons-done'),
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 28,
                      runSpacing: 12,
                      children: [
                        KeyedSubtree(
                          key: const ValueKey('stat-mastered'),
                          child: stat(
                            S.skillsMastered,
                            summary.count(SkillStatus.mastered),
                            theme.colorScheme.primary,
                          ),
                        ),
                        KeyedSubtree(
                          key: const ValueKey('stat-practicing'),
                          child: stat(
                            S.skillsPracticing,
                            summary.count(SkillStatus.practicing),
                            theme.colorScheme.tertiary,
                          ),
                        ),
                        KeyedSubtree(
                          key: const ValueKey('stat-learning'),
                          child: stat(
                            S.skillsLearning,
                            summary.count(SkillStatus.learning),
                            theme.colorScheme.secondary,
                          ),
                        ),
                        KeyedSubtree(
                          key: const ValueKey('stat-unseen'),
                          child: stat(
                            S.skillsUnseen,
                            summary.count(SkillStatus.unseen),
                            theme.colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(S.doneNotMastered, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            for (final l in lessons) _LessonRow(lesson: l, mode: mode, data: d),
            const SizedBox(height: 16),
            Text(S.reviewTitle, style: theme.textTheme.titleLarge),
            if (d.recommendations.isEmpty)
              const Padding(
                padding: EdgeInsets.all(8),
                child: Text(S.nothingToReview, key: ValueKey('no-review')),
              )
            else
              for (final r in d.recommendations)
                ListTile(
                  key: ValueKey('rec-${r.skillId}'),
                  leading: Icon(
                    r.kind == RecommendationKind.weak
                        ? Icons.fitness_center_rounded
                        : Icons.history_rounded,
                  ),
                  title: Text(
                    pack.items[r.skillId]?.text ?? r.skillId,
                    style: const TextStyle(fontSize: 22),
                  ),
                  subtitle: Text(
                    '${r.kind == RecommendationKind.weak ? S.reviewWeak : S.reviewDue} · ${r.state.correct}/${r.state.attempts} ${S.accuracy}',
                  ),
                ),
            const SizedBox(height: 16),
            Text(S.recordingsTitle, style: theme.textTheme.titleLarge),
            if (d.recordings.isEmpty)
              const Padding(
                padding: EdgeInsets.all(8),
                child: Text(S.noRecordings, key: ValueKey('no-recordings')),
              )
            else
              for (final r in d.recordings)
                ListTile(
                  key: ValueKey('recording-${r.id}'),
                  leading: IconButton(
                    tooltip: S.listen,
                    icon: const Icon(Icons.play_circle_fill_rounded, size: 36),
                    onPressed: () => services.audio.playFile(r.path),
                  ),
                  title: Text(pack.readings[r.readingId]?.title ?? r.readingId),
                  subtitle: Text(
                    '${r.createdAt.toLocal().toString().substring(0, 16)}${r.durationMs == null ? '' : ' · ${(r.durationMs! / 1000).toStringAsFixed(1)} s'}',
                  ),
                  trailing: IconButton(
                    key: ValueKey('delete-recording-${r.id}'),
                    tooltip: S.delete,
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () => _deleteRecording(r),
                  ),
                ),
            const Divider(height: 32),
            const PinSettingsSection(),
            const Divider(height: 32),
            Text(S.writingTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              key: const ValueKey('ink-engine'),
              segments: const [
                ButtonSegment(value: 'basic', label: Text(S.writingBasic)),
                ButtonSegment(value: 'sketch', label: Text(S.writingSketch)),
              ],
              selected: {context.appState.inkEngine},
              onSelectionChanged: (s) => context.appState.setInkEngine(s.first),
            ),
            const SizedBox(height: 4),
            const Text(S.writingNote),
            const Divider(height: 32),
            Text(S.privacyTitle, style: theme.textTheme.titleLarge),
            const Text(S.privacyBody),
            const SizedBox(height: 12),
            Text(S.contentTitle, style: theme.textTheme.titleLarge),
            Text('${pack.manifest.title} ${pack.version}'),
            if (!pack.manifest.curriculum.official) const Text(S.contentDemo),
            if (!_isReviewed(pack))
              const Text(
                S.contentUnreviewed,
                key: ValueKey('content-unreviewed'),
              ),
            const Text(S.assessmentNote),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const ValueKey('open-licenses'),
                onPressed: () => showLicensePage(
                  context: context,
                  applicationName: S.appTitle,
                  applicationVersion: '0.1.0',
                ),
                icon: const Icon(Icons.description_outlined),
                label: const Text(S.licenses),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: OutlinedButton.icon(
                key: const ValueKey('delete-all'),
                onPressed: _confirmDeleteAll,
                icon: const Icon(Icons.delete_forever_rounded),
                label: const Text(S.deleteAll),
              ),
            ),
            const SizedBox(height: 32),
          ],
        );
      },
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({
    required this.lesson,
    required this.mode,
    required this.data,
  });

  final LessonDef lesson;
  final LearningMode mode;
  final _Data data;

  @override
  Widget build(BuildContext context) {
    final services = context.services;
    final p = data.lessonProgress
        .where((p) => p.lessonId == lesson.id && p.mode == mode)
        .firstOrNull;
    final ids = lesson.allItemIds(
      mode,
      services.pack.exercises,
      services.pack.readings,
    );
    final mastered = ids
        .where((i) => data.states[i]?.status == SkillStatus.mastered)
        .length;
    final status = switch (p?.status ?? LessonStatus.notStarted) {
      LessonStatus.completed => S.lessonCompleted,
      LessonStatus.inProgress => S.lessonInProgress,
      LessonStatus.notStarted => S.lessonNotStarted,
    };
    return ListTile(
      key: ValueKey('lesson-row-${lesson.id}'),
      title: Text('${S.lessonLabel} ${lesson.order}: ${lesson.title}'),
      subtitle: Text(
        '$status${(p?.completions ?? 0) > 1 ? ' · ×${p!.completions}' : ''} · ${S.skillsMastered}: $mastered/${ids.length}',
      ),
    );
  }
}

/// True only when a named educator has reviewed the pack (see ReviewStatus).
bool _isReviewed(ContentPack pack) {
  final s = pack.manifest.alignment?.review.status;
  return s == ReviewStatus.educatorReviewed || s == ReviewStatus.approved;
}
