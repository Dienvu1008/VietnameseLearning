import '../content/json_node.dart';

/// Highest curriculum schema this build can read.
const int supportedCurriculumSchemaVersion = 1;

/// How far a statement has been checked. The order is the order of trust.
///
/// Nothing in this project is `educatorReviewed` or `approved` unless a named
/// reviewer is recorded in a [ReviewEntry]; the validator enforces that.
enum ReviewStatus {
  /// Written by the project, not checked against a source.
  draft('draft'),

  /// Checked against a primary or authoritative source by the authors.
  researchVerified('research_verified'),

  /// Prepared for a Vietnamese literacy educator, not yet seen by one.
  educatorReviewRequired('educator_review_required'),

  /// A named educator reviewed it.
  educatorReviewed('educator_reviewed'),

  /// Accepted for real teaching use by the content owner after review.
  approved('approved');

  const ReviewStatus(this.id);
  final String id;

  static ReviewStatus? fromId(String id) {
    for (final s in values) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// True only when a human expert has looked at it.
  bool get requiresNamedReviewer =>
      this == educatorReviewed || this == approved;
}

class ReviewEntry {
  const ReviewEntry(
      {required this.reviewer,
      required this.role,
      required this.date,
      required this.result,
      this.notes});

  factory ReviewEntry.fromJson(JsonNode n) {
    final result = ReviewStatus.fromId(n.string('result'));
    if (result == null)
      n.child('result').fail('unknown review status "${n.string('result')}"');
    return ReviewEntry(
      reviewer: n.string('reviewer'),
      role: n.string('role'),
      date: n.string('date'),
      result: result,
      notes: n.optString('notes'),
    );
  }

  final String reviewer;
  final String role;
  final String date;
  final ReviewStatus result;
  final String? notes;
}

class ReviewInfo {
  const ReviewInfo({required this.status, this.history = const []});

  factory ReviewInfo.fromJson(JsonNode n) {
    final status = ReviewStatus.fromId(n.string('status'));
    if (status == null)
      n.child('status').fail('unknown review status "${n.string('status')}"');
    return ReviewInfo(status: status, history: [
      for (final h in n.optList('history')) ReviewEntry.fromJson(h)
    ]);
  }

  static const draft = ReviewInfo(status: ReviewStatus.draft);

  final ReviewStatus status;
  final List<ReviewEntry> history;
}

/// A document the curriculum is based on.
class CurriculumSource {
  const CurriculumSource({
    required this.id,
    required this.title,
    required this.authority,
    required this.researchedOn,
    required this.retrieval,
    required this.interpretation,
    this.number,
    this.date,
    this.url,
    this.amendedBy = const [],
    this.notes,
  });

  factory CurriculumSource.fromJson(JsonNode n) {
    const retrievals = {
      'primary_text_read',
      'identified_text_not_retrieved',
      'secondary_only'
    };
    final retrieval = n.string('retrieval');
    if (!retrievals.contains(retrieval))
      n.child('retrieval').fail('expected one of $retrievals');
    return CurriculumSource(
      id: n.string('id'),
      title: n.string('title'),
      authority: n.string('authority'),
      number: n.optString('number'),
      date: n.optString('date'),
      url: n.optString('url'),
      amendedBy: n.strings('amendedBy'),
      researchedOn: n.string('researchedOn'),
      retrieval: retrieval,
      interpretation: n.string('interpretation'),
      notes: n.optString('notes'),
    );
  }

  final String id;
  final String title;
  final String authority;
  final String? number;
  final String? date;
  final String? url;
  final List<String> amendedBy;
  final String researchedOn;

  /// `primary_text_read`, `identified_text_not_retrieved` or `secondary_only`.
  /// Only `primary_text_read` lets an outcome be `researchVerified`.
  final String retrieval;

  /// How this project reads the document. Explicit so a reviewer can disagree.
  final String interpretation;
  final String? notes;
}

class SourceRef {
  const SourceRef({required this.source, this.section, this.note});

  factory SourceRef.fromJson(JsonNode n) => SourceRef(
      source: n.string('source'),
      section: n.optString('section'),
      note: n.optString('note'));

  final String source;
  final String? section;
  final String? note;
}

class EducationStage {
  const EducationStage(
      {required this.id,
      required this.title,
      required this.ageBand,
      required this.modes});

  factory EducationStage.fromJson(JsonNode n) => EducationStage(
        id: n.string('id'),
        title: n.string('title'),
        ageBand: n.string('ageBand'),
        modes: n.strings('modes'),
      );

  final String id;
  final String title;

  /// For example `5-6 years` or `Grade 1 (6-7 years)`.
  final String ageBand;

  /// Learning modes of the app that serve this stage (`preschool`, `grade1`).
  final List<String> modes;
}

class LearningOutcome {
  const LearningOutcome({
    required this.id,
    required this.stage,
    required this.domain,
    required this.strand,
    required this.title,
    required this.description,
    required this.review,
    this.competencies = const [],
    this.prerequisites = const [],
    this.knowledgeUnits = const [],
    this.assessmentCriteria = const [],
    this.sourceRefs = const [],
    this.notes,
  });

  factory LearningOutcome.fromJson(JsonNode n) => LearningOutcome(
        id: n.string('id'),
        stage: n.string('stage'),
        domain: n.string('domain'),
        strand: n.string('strand'),
        title: n.string('title'),
        description: n.string('description'),
        competencies: n.strings('competencies'),
        prerequisites: n.strings('prerequisites'),
        knowledgeUnits: n.strings('knowledgeUnits'),
        assessmentCriteria: n.strings('assessmentCriteria'),
        sourceRefs: [
          for (final s in n.optList('sourceRefs')) SourceRef.fromJson(s)
        ],
        review: n.optChild('review') == null
            ? ReviewInfo.draft
            : ReviewInfo.fromJson(n.child('review')),
        notes: n.optString('notes'),
      );

  final String id;
  final String stage;
  final String domain;
  final String strand;

  /// Short, child-independent statement of what the learner can do.
  final String title;
  final String description;
  final List<String> competencies;

  /// Outcome ids that should be met first.
  final List<String> prerequisites;

  /// What is taught: for example `letters:c,a` or `tones:all`. Free text keys, used for coverage reports.
  final List<String> knowledgeUnits;
  final List<String> assessmentCriteria;
  final List<SourceRef> sourceRefs;
  final ReviewInfo review;
  final String? notes;
}

class CurriculumStrand {
  const CurriculumStrand(
      {required this.id, required this.domain, required this.title});

  factory CurriculumStrand.fromJson(JsonNode n) => CurriculumStrand(
      id: n.string('id'), domain: n.string('domain'), title: n.string('title'));

  final String id;
  final String domain;
  final String title;
}

class CurriculumDomain {
  const CurriculumDomain(
      {required this.id, required this.stage, required this.title});

  factory CurriculumDomain.fromJson(JsonNode n) => CurriculumDomain(
      id: n.string('id'), stage: n.string('stage'), title: n.string('title'));

  final String id;
  final String stage;
  final String title;
}

/// What a learner is expected to achieve. It says nothing about lessons: those
/// live in content packs, which reference outcome ids.
class Curriculum {
  Curriculum({
    required this.schemaVersion,
    required this.id,
    required this.version,
    required this.title,
    required this.review,
    required this.stages,
    required this.sources,
    required this.domains,
    required this.strands,
    required this.outcomes,
  });

  factory Curriculum.fromJson(JsonNode n) => Curriculum(
        schemaVersion: n.integer('schemaVersion'),
        id: n.string('id'),
        version: n.string('version'),
        title: n.string('title'),
        review: ReviewInfo.fromJson(n.child('review')),
        stages: [for (final s in n.list('stages')) EducationStage.fromJson(s)],
        sources: [
          for (final s in n.list('sources')) CurriculumSource.fromJson(s)
        ],
        domains: [
          for (final s in n.list('domains')) CurriculumDomain.fromJson(s)
        ],
        strands: [
          for (final s in n.list('strands')) CurriculumStrand.fromJson(s)
        ],
        outcomes: [
          for (final s in n.list('outcomes')) LearningOutcome.fromJson(s)
        ],
      );

  final int schemaVersion;
  final String id;
  final String version;
  final String title;
  final ReviewInfo review;
  final List<EducationStage> stages;
  final List<CurriculumSource> sources;
  final List<CurriculumDomain> domains;
  final List<CurriculumStrand> strands;
  final List<LearningOutcome> outcomes;

  late final Map<String, LearningOutcome> outcomeById = {
    for (final o in outcomes) o.id: o
  };
  late final Map<String, CurriculumSource> sourceById = {
    for (final s in sources) s.id: s
  };

  EducationStage? stageForMode(String mode) {
    for (final s in stages) {
      if (s.modes.contains(mode)) return s;
    }
    return null;
  }

  List<LearningOutcome> outcomesForStage(String stage) => [
        for (final o in outcomes)
          if (o.stage == stage) o,
      ];
}

class UnsupportedCurriculumVersion implements Exception {
  const UnsupportedCurriculumVersion(this.version);

  final int version;

  @override
  String toString() =>
      'Curriculum schema version $version is not supported (this build supports 1..$supportedCurriculumSchemaVersion).';
}
