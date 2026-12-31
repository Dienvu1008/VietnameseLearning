import 'dart:convert';

import 'package:phonics_engine/phonics_engine.dart';

import '../content/content_models.dart';
import '../content/content_pack.dart';
import '../content/content_source.dart';
import '../content/content_validator.dart';
import '../content/json_node.dart';
import 'curriculum_models.dart';

const curriculumFileName = 'curriculum.json';

Future<Curriculum> loadCurriculum(ContentSource source,
    {String path = curriculumFileName}) async {
  final text = await source.readString(path);
  final Object? json;
  try {
    json = jsonDecode(text);
  } on FormatException catch (e) {
    throw ContentFormatException(path, 'invalid JSON: ${e.message}');
  }
  final root = JsonNode.root(json, path);
  final version = root.child('schemaVersion').value;
  if (version is! int) root.child('schemaVersion').fail('expected an integer');
  if (version < 1 || version > supportedCurriculumSchemaVersion)
    throw UnsupportedCurriculumVersion(version);
  return Curriculum.fromJson(root);
}

final RegExp _idPattern = contentIdPattern;
final RegExp _isoDate = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Checks a curriculum on its own: structure, references, prerequisites and the
/// honesty rules about review status and sources.
Future<ValidationReport> validateCurriculum(ContentSource source) async {
  final issues = <ValidationIssue>[];
  void err(String code, String msg, {String? where}) =>
      issues.add(ValidationIssue(Severity.error, code, msg, where: where));
  void warn(String code, String msg, {String? where}) =>
      issues.add(ValidationIssue(Severity.warning, code, msg, where: where));

  late Curriculum c;
  try {
    c = await loadCurriculum(source);
  } on UnsupportedCurriculumVersion catch (e) {
    err('curriculum.version', e.toString(), where: curriculumFileName);
    return ValidationReport(issues);
  } on ContentFormatException catch (e) {
    err('format', e.message, where: e.path);
    return ValidationReport(issues);
  } on ContentSourceException catch (e) {
    err('file.missing', e.message, where: e.path);
    return ValidationReport(issues);
  }

  void unique(String kind, Iterable<String> ids) {
    final seen = <String>{};
    for (final id in ids) {
      if (!_idPattern.hasMatch(id))
        err('id.invalid',
            '$kind id "$id" must be lowercase ASCII words joined by . - _',
            where: id);
      if (!seen.add(id))
        err('id.duplicate', 'Identifier defined more than once: $kind:$id');
    }
  }

  unique('stage', c.stages.map((s) => s.id));
  unique('source', c.sources.map((s) => s.id));
  unique('domain', c.domains.map((s) => s.id));
  unique('strand', c.strands.map((s) => s.id));
  unique('outcome', c.outcomes.map((s) => s.id));
  if (!_idPattern.hasMatch(c.id))
    err('id.invalid', 'curriculum id "${c.id}" is not a valid id');

  final stageIds = c.stages.map((s) => s.id).toSet();
  final domainById = {for (final d in c.domains) d.id: d};
  final strandById = {for (final s in c.strands) s.id: s};

  // Review of the curriculum itself.
  _checkReview(c.review, 'curriculum ${c.id}', err);

  const knownModes = {'preschool', 'grade1'};
  final modeOwner = <String, String>{};
  for (final s in c.stages) {
    for (final m in s.modes) {
      if (!knownModes.contains(m))
        err('stage.mode', 'Unknown learning mode "$m".',
            where: 'stage ${s.id}');
      final prev = modeOwner[m];
      if (prev != null && prev != s.id)
        err('stage.mode', 'Mode "$m" is served by both "$prev" and "${s.id}".',
            where: 'stage ${s.id}');
      modeOwner[m] = s.id;
    }
  }

  for (final s in c.sources) {
    final where = 'source ${s.id}';
    if (!_isoDate.hasMatch(s.researchedOn))
      err('source.date', 'researchedOn must be YYYY-MM-DD.', where: where);
    if (s.date != null && !_isoDate.hasMatch(s.date!))
      err('source.date', 'date must be YYYY-MM-DD.', where: where);
    if (s.url != null && !s.url!.startsWith('https://'))
      err('source.url', 'url must use https.', where: where);
    if (s.interpretation.trim().isEmpty)
      err('source.interpretation', 'State how the source is interpreted.',
          where: where);
    if (s.number == null)
      warn('source.number', 'No document number recorded.', where: where);
    if (s.retrieval != 'primary_text_read') {
      warn('source.retrieval',
          'Primary text was not read (${s.retrieval}); outcomes citing it cannot be research_verified.',
          where: where);
    }
  }

  for (final d in c.domains) {
    if (!stageIds.contains(d.stage))
      err('ref.stage', 'Unknown stage "${d.stage}".', where: 'domain ${d.id}');
  }
  for (final s in c.strands) {
    if (!domainById.containsKey(s.domain))
      err('ref.domain', 'Unknown domain "${s.domain}".',
          where: 'strand ${s.id}');
  }

  final outcomeIds = c.outcomes.map((o) => o.id).toSet();
  for (final o in c.outcomes) {
    final where = 'outcome ${o.id}';
    if (!stageIds.contains(o.stage))
      err('ref.stage', 'Unknown stage "${o.stage}".', where: where);
    final d = domainById[o.domain];
    final st = strandById[o.strand];
    if (d == null)
      err('ref.domain', 'Unknown domain "${o.domain}".', where: where);
    if (st == null)
      err('ref.strand', 'Unknown strand "${o.strand}".', where: where);
    if (d != null && d.stage != o.stage)
      err('outcome.stage',
          'Domain "${d.id}" belongs to stage "${d.stage}", not "${o.stage}".',
          where: where);
    if (st != null && st.domain != o.domain)
      err('outcome.strand',
          'Strand "${st.id}" belongs to domain "${st.domain}", not "${o.domain}".',
          where: where);
    for (final text in [o.title, o.description, ...o.assessmentCriteria]) {
      for (final p in unicodeProblems(text, allowPunctuation: true)
          .where((p) => p.contains('NFC') || p.contains('Combining'))) {
        err('unicode', p, where: where);
      }
    }
    if (o.assessmentCriteria.isEmpty)
      warn('outcome.assessment', 'No assessment criteria.', where: where);
    if (o.sourceRefs.isEmpty) {
      err('outcome.source',
          'Every outcome must cite a source document, or say in "notes" that it is a project-defined objective with no source.',
          where: where);
    }
    for (final r in o.sourceRefs) {
      if (!c.sourceById.containsKey(r.source))
        err('ref.source', 'Unknown source "${r.source}".', where: where);
    }
    for (final p in o.prerequisites) {
      if (p == o.id)
        err('outcome.prerequisite',
            'An outcome cannot be its own prerequisite.',
            where: where);
      if (!outcomeIds.contains(p))
        err('ref.outcome', 'Unknown prerequisite "$p".', where: where);
    }
    _checkReview(o.review, where, err);
    if (o.review.status == ReviewStatus.researchVerified ||
        o.review.status == ReviewStatus.educatorReviewed ||
        o.review.status == ReviewStatus.approved) {
      final unread = o.sourceRefs
          .where(
              (r) => c.sourceById[r.source]?.retrieval != 'primary_text_read')
          .toList();
      if (unread.isNotEmpty || o.sourceRefs.isEmpty) {
        err(
          'review.unverifiable',
          'Status "${o.review.status.id}" needs every cited source to have been read as primary text; not so for ${unread.map((r) => r.source).join(', ')}.',
          where: where,
        );
      }
    }
  }

  // Prerequisite cycles.
  final graph = {
    for (final o in c.outcomes)
      o.id: o.prerequisites.where(outcomeIds.contains).toList()
  };
  final state = <String, int>{}; // 1 visiting, 2 done
  bool cyclic(String id, List<String> path) {
    if (state[id] == 2) return false;
    if (state[id] == 1) {
      err(
          'outcome.cycle',
          'Prerequisite cycle: ${[
            ...path.skipWhile((p) => p != id),
            id
          ].join(' -> ')}');
      return true;
    }
    state[id] = 1;
    for (final n in graph[id] ?? const <String>[]) {
      if (cyclic(n, [...path, id])) {
        state[id] = 2;
        return true;
      }
    }
    state[id] = 2;
    return false;
  }

  for (final id in graph.keys) {
    cyclic(id, []);
  }

  return ValidationReport(issues, packId: c.id, packVersion: c.version);
}

void _checkReview(ReviewInfo r, String where,
    void Function(String, String, {String? where}) err) {
  if (r.status.requiresNamedReviewer) {
    final named = r.history
        .where((h) =>
            h.result == r.status &&
            h.reviewer.trim().isNotEmpty &&
            h.role.trim().isNotEmpty)
        .toList();
    if (named.isEmpty) {
      err('review.unsupported',
          'Status "${r.status.id}" needs a review history entry with a named reviewer, role and date.',
          where: where);
    }
  }
  for (final h in r.history) {
    if (!_isoDate.hasMatch(h.date))
      err('review.date', 'Review date "${h.date}" must be YYYY-MM-DD.',
          where: where);
  }
}

/// Pack-versus-curriculum checks. Called by [validatePack] when a curriculum is supplied.
void validateAlignment(ContentPack pack, Curriculum? curriculum,
    void Function(ValidationIssue) add) {
  void err(String code, String msg, {String? where}) =>
      add(ValidationIssue(Severity.error, code, msg, where: where));
  void warn(String code, String msg, {String? where}) =>
      add(ValidationIssue(Severity.warning, code, msg, where: where));

  final a = pack.manifest.alignment;
  final referenced = <String>{
    for (final l in pack.lessons)
      for (final m in l.modes.values) ...m.outcomes,
    for (final e in pack.exercises.values) ...e.outcomes,
  };

  if (a == null) {
    if (referenced.isNotEmpty)
      err('alignment.missing',
          'Lessons or exercises name outcomes but the manifest has no "alignment" block.');
    return;
  }

  _checkReview(a.review, 'pack alignment', err);

  if (curriculum == null) {
    warn('alignment.unchecked',
        'The pack declares alignment to "${a.curriculumId}" but no curriculum was supplied; outcome references were not checked.');
    return;
  }
  if (curriculum.id != a.curriculumId) {
    err('alignment.curriculum',
        'Pack aligns to "${a.curriculumId}" but the curriculum supplied is "${curriculum.id}".');
    return;
  }
  if (curriculum.version != a.curriculumVersion) {
    warn('alignment.version',
        'Pack was written against curriculum ${a.curriculumVersion}; supplied version is ${curriculum.version}.');
  }

  for (final l in pack.lessons) {
    for (final e in l.modes.entries) {
      final stage = curriculum.stageForMode(e.key.id);
      for (final id in e.value.outcomes) {
        final where = 'lesson ${l.id} (${e.key.id})';
        final o = curriculum.outcomeById[id];
        if (o == null) {
          err('ref.outcome', 'Unknown curriculum outcome "$id".', where: where);
        } else if (stage != null && o.stage != stage.id) {
          err('alignment.stage',
              'Outcome "$id" belongs to stage "${o.stage}" but mode "${e.key.id}" serves "${stage.id}".',
              where: where);
        }
      }
      if (e.value.outcomes.isEmpty) {
        warn('alignment.lesson',
            'Lesson has no outcomes for mode "${e.key.id}".',
            where: 'lesson ${l.id}');
      }
    }
  }
  for (final e in pack.exercises.values) {
    for (final id in e.outcomes) {
      if (!curriculum.outcomeById.containsKey(id))
        err('ref.outcome', 'Unknown curriculum outcome "$id".',
            where: 'exercise ${e.id}');
    }
  }

  // A pack cannot claim more review than its outcomes have had.
  final packStatus = a.review.status;
  if (packStatus == ReviewStatus.educatorReviewed ||
      packStatus == ReviewStatus.approved) {
    final weaker = referenced
        .map((id) => curriculum.outcomeById[id])
        .whereType<LearningOutcome>()
        .where(
            (o) => o.review.status.index < ReviewStatus.educatorReviewed.index)
        .map((o) => o.id)
        .toList();
    if (weaker.isNotEmpty) {
      err('alignment.review',
          'Pack status "${packStatus.id}" is higher than that of outcome(s): ${weaker.join(', ')}.');
    }
  }
}
