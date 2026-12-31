import 'package:phonics_engine/phonics_engine.dart';

import '../curriculum/curriculum_models.dart';
import 'json_node.dart';

/// Highest content schema this build can read.
const int supportedSchemaVersion = 1;

/// Stable identifier pattern for every content entity: lowercase ASCII words
/// separated by `.`, `-` or `_`. Display names are never used as identifiers.
final RegExp contentIdPattern = RegExp(r'^[a-z0-9]+([._-][a-z0-9]+)*$');

enum LearningMode {
  preschool('preschool'),
  grade1('grade1');

  const LearningMode(this.id);
  final String id;

  static LearningMode? fromId(String id) {
    for (final m in values) {
      if (m.id == id) return m;
    }
    return null;
  }
}

class LicenseInfo {
  const LicenseInfo({
    required this.spdx,
    required this.holder,
    required this.source,
    required this.redistributable,
    this.attribution,
    this.notes,
  });

  factory LicenseInfo.fromJson(JsonNode n) => LicenseInfo(
        spdx: n.string('spdx'),
        holder: n.string('holder'),
        source: n.string('source'),
        redistributable: n.optBool('redistributable') ?? false,
        attribution: n.optString('attribution'),
        notes: n.optString('notes'),
      );

  /// SPDX identifier, or `LicenseRef-...` / `proprietary` for custom terms.
  final String spdx;
  final String holder;

  /// Where the material came from, for example `original` or a URL.
  final String source;
  final bool redistributable;
  final String? attribution;
  final String? notes;
}

class CurriculumInfo {
  const CurriculumInfo({
    required this.series,
    required this.edition,
    required this.grade,
    required this.official,
  });

  factory CurriculumInfo.fromJson(JsonNode n) => CurriculumInfo(
        series: n.string('series'),
        edition: n.string('edition'),
        grade: n.optInt('grade') ?? 0,
        official: n.optBool('official') ?? false,
      );

  /// Textbook series id, or `original-demo` for the bundled development pack.
  final String series;
  final String edition;

  /// 0 for pre-school, 1 for Grade 1.
  final int grade;

  /// True only for packs authorised by the rights holder to represent a textbook.
  final bool official;
}

enum AssetKind { audio, image }

class AssetRef {
  const AssetRef({
    required this.id,
    required this.path,
    required this.kind,
    required this.sha256,
    this.mime,
    this.license,
    this.durationMs,
    this.audio,
  });

  factory AssetRef.fromJson(JsonNode n) {
    final kindName = n.string('kind');
    final kind = AssetKind.values.where((k) => k.name == kindName).firstOrNull;
    if (kind == null) n.child('kind').fail('unknown asset kind "$kindName"');
    return AssetRef(
      id: n.string('id'),
      path: n.string('path'),
      kind: kind,
      sha256: n.string('sha256'),
      mime: n.optString('mime'),
      durationMs: n.optInt('durationMs'),
      audio: n.optChild('audio') == null
          ? null
          : AudioMeta.fromJson(n.child('audio')),
      license: n.optChild('license') == null
          ? null
          : LicenseInfo.fromJson(n.child('license')),
    );
  }

  final String id;
  final String path;
  final AssetKind kind;
  final String sha256;
  final String? mime;
  final int? durationMs;

  /// Per-asset license; falls back to the pack license when absent.
  final LicenseInfo? license;

  /// Production metadata for audio assets (speaker, accent, status, what it says).
  final AudioMeta? audio;
}

enum ItemKind { letter, syllable, word, phrase }

/// A visual stand-in until real artwork is added. Packs may use an image asset
/// or an emoji so demo content stays original and license-free.
class Illustration {
  const Illustration({this.imageAsset, this.emoji});

  factory Illustration.fromJson(JsonNode n) => Illustration(
        imageAsset: n.optString('image'),
        emoji: n.optString('emoji'),
      );

  final String? imageAsset;
  final String? emoji;
}

/// A teachable unit: a letter/sound, syllable, word or phrase.
class LexiconItem {
  const LexiconItem({
    required this.id,
    required this.kind,
    required this.text,
    this.audioAsset,
    this.illustration,
    this.sequenceId,
    this.meaning,
  });

  factory LexiconItem.fromJson(JsonNode n) {
    final kindName = n.string('kind');
    final kind = ItemKind.values.where((k) => k.name == kindName).firstOrNull;
    if (kind == null) n.child('kind').fail('unknown item kind "$kindName"');
    return LexiconItem(
      id: n.string('id'),
      kind: kind,
      text: n.string('text'),
      audioAsset: n.optString('audio'),
      sequenceId: n.optString('sequence'),
      meaning: n.optString('meaning'),
      illustration: n.optChild('illustration') == null
          ? null
          : Illustration.fromJson(n.child('illustration')),
    );
  }

  final String id;
  final ItemKind kind;
  final String text;
  final String? audioAsset;
  final Illustration? illustration;
  final String? sequenceId;
  final String? meaning;
}

enum StepAppearance { highlight, reveal }

class AudioClipRef {
  const AudioClipRef({required this.assetId, this.startMs = 0, this.endMs});

  factory AudioClipRef.fromJson(JsonNode n) => AudioClipRef(
        assetId: n.string('asset'),
        startMs: n.optInt('startMs') ?? 0,
        endMs: n.optInt('endMs'),
      );

  final String assetId;
  final int startMs;
  final int? endMs;
}

class StepDef {
  const StepDef({
    required this.id,
    required this.targets,
    this.label,
    this.durationMs,
    this.atMs,
    this.audio,
  });

  factory StepDef.fromJson(JsonNode n) {
    final targets = <SpanTarget>[];
    for (final t in n.list('targets')) {
      final partName = t.optString('part') ?? 'syllable';
      final part = SyllablePart.fromName(partName);
      if (part == null)
        t.child('part').fail('unknown syllable part "$partName"');
      final syl = t.optInt('syllable');
      targets.add(syl == null
          ? const SpanTarget.word()
          : SpanTarget(syllable: syl, part: part));
    }
    return StepDef(
      id: n.string('id'),
      label: n.optString('label'),
      targets: targets,
      durationMs: n.optInt('durationMs'),
      atMs: n.optInt('atMs'),
      audio: n.optChild('audio') == null
          ? null
          : AudioClipRef.fromJson(n.child('audio')),
    );
  }

  final String id;
  final String? label;
  final List<SpanTarget> targets;

  /// How long the step stays active when no marker or audio length is known.
  final int? durationMs;

  /// Marker position in the sequence timeline (and in [SequenceDef.audio]).
  final int? atMs;
  final AudioClipRef? audio;
}

/// Parameters for generating steps from the syllable structure instead of
/// writing them by hand.
class StepGenerator {
  const StepGenerator(
      {required this.parts, this.finalWord = true, this.durationMs});

  factory StepGenerator.fromJson(JsonNode n) {
    final parts = <SyllablePart>[];
    for (final p in n.list('parts')) {
      final part = SyllablePart.fromName(p.asString);
      if (part == null) p.fail('unknown syllable part "${p.asString}"');
      parts.add(part);
    }
    return StepGenerator(
      parts: parts,
      finalWord: n.optBool('finalWord') ?? true,
      durationMs: n.optInt('durationMs'),
    );
  }

  final List<SyllablePart> parts;
  final bool finalWord;
  final int? durationMs;
}

class SequenceDef {
  const SequenceDef({
    required this.id,
    required this.itemId,
    required this.appearance,
    this.steps = const [],
    this.generator,
    this.audio,
    this.note,
  });

  factory SequenceDef.fromJson(JsonNode n) {
    final appearanceName = n.optString('appearance') ?? 'reveal';
    final appearance = StepAppearance.values
        .where((a) => a.name == appearanceName)
        .firstOrNull;
    if (appearance == null)
      n.child('appearance').fail('unknown appearance "$appearanceName"');
    return SequenceDef(
      id: n.string('id'),
      itemId: n.string('item'),
      appearance: appearance,
      note: n.optString('note'),
      audio: n.optString('audio'),
      steps: [for (final s in n.optList('steps')) StepDef.fromJson(s)],
      generator: n.optChild('generate') == null
          ? null
          : StepGenerator.fromJson(n.child('generate')),
    );
  }

  final String id;
  final String itemId;
  final StepAppearance appearance;
  final List<StepDef> steps;
  final StepGenerator? generator;

  /// One recording for the whole sequence; step [StepDef.atMs] are markers in it.
  final String? audio;

  /// Methodology note: records which teaching approach this sequence follows.
  final String? note;
}

enum ExerciseType {
  multipleChoice,
  matching,
  ordering,
  missingLetter,
  wordCompletion,
  typing,
  handwriting,
}

/// Text, audio and/or picture shown to the child.
class Medium {
  const Medium({this.text, this.audioAsset, this.illustration});

  factory Medium.fromJson(JsonNode n) => Medium(
        text: n.optString('text'),
        audioAsset: n.optString('audio'),
        illustration: n.optChild('illustration') == null
            ? null
            : Illustration.fromJson(n.child('illustration')),
      );

  final String? text;
  final String? audioAsset;
  final Illustration? illustration;

  bool get isEmpty =>
      text == null && audioAsset == null && illustration == null;
}

class Choice {
  const Choice({required this.id, required this.medium});

  final String id;
  final Medium medium;
}

class ExerciseDef {
  const ExerciseDef({
    required this.id,
    required this.type,
    required this.itemIds,
    required this.prompt,
    this.difficulty = 1,
    this.outcomes = const [],
    this.choices = const [],
    this.correctChoices = const [],
    this.pairs = const [],
    this.pieces = const [],
    this.text,
    this.blankStart,
    this.blankEnd,
    this.expected,
    this.caseSensitive = false,
    this.guide = const [],
    this.handwritingMode,
  });

  factory ExerciseDef.fromJson(JsonNode n) {
    final typeName = n.string('type');
    final type =
        ExerciseType.values.where((t) => t.name == typeName).firstOrNull;
    if (type == null) n.child('type').fail('unknown exercise type "$typeName"');
    final blank = n.optChild('blank');
    return ExerciseDef(
      id: n.string('id'),
      type: type,
      itemIds: n.strings('items'),
      difficulty: n.optInt('difficulty') ?? 1,
      outcomes: n.strings('outcomes'),
      prompt: n.optChild('prompt') == null
          ? const Medium()
          : Medium.fromJson(n.child('prompt')),
      choices: [
        for (final c in n.optList('choices'))
          Choice(id: c.string('id'), medium: Medium.fromJson(c)),
      ],
      correctChoices: n.strings('correct'),
      pairs: [
        for (final p in n.optList('pairs'))
          (Medium.fromJson(p.child('left')), Medium.fromJson(p.child('right'))),
      ],
      pieces: n.strings('pieces'),
      text: n.optString('text'),
      blankStart: blank?.integer('start'),
      blankEnd: blank?.integer('end'),
      expected: n.optString('expected'),
      caseSensitive: n.optBool('caseSensitive') ?? false,
      handwritingMode: n.optString('writing'),
      guide: [
        for (final stroke in n.optList('guide'))
          [
            for (final pt in stroke.items)
              if (pt.items.length == 2 && pt.items.every((v) => v.value is num))
                (pt.items[0].value! as num, pt.items[1].value! as num)
              else
                pt.fail('expected [x, y]'),
          ],
      ]
          .map((s) => [for (final p in s) (p.$1.toDouble(), p.$2.toDouble())])
          .toList(),
    );
  }

  final String id;
  final ExerciseType type;

  /// Lexicon items this exercise practises (the "skills" progress is tracked on).
  final List<String> itemIds;
  final int difficulty;

  /// Curriculum outcome ids this exercise provides evidence for.
  final List<String> outcomes;
  final Medium prompt;

  // multipleChoice
  final List<Choice> choices;
  final List<String> correctChoices;

  // matching: (left, right); the correct partner of pairs[i].left is pairs[i].right
  final List<(Medium, Medium)> pairs;

  // ordering: pieces in their correct order
  final List<String> pieces;

  // missingLetter / wordCompletion: [text] with the range [blankStart, blankEnd) hidden
  final String? text;
  final int? blankStart;
  final int? blankEnd;

  // typing / handwriting
  final String? expected;
  final bool caseSensitive;

  /// Handwriting `trace` guide: strokes of normalized (0..1) points.
  final List<List<(double, double)>> guide;

  /// `trace` (follow a guide, checked) or `free` (self-checked by the child or parent).
  final String? handwritingMode;

  /// Text with the blank removed (missing-letter exercises).
  String? get blankAnswer =>
      text == null || blankStart == null || blankEnd == null
          ? null
          : text!.substring(blankStart!, blankEnd!);
}

enum ReadingKind { sentence, passage }

class ReadingSentence {
  const ReadingSentence(
      {required this.id, required this.text, this.audioAsset});

  final String id;
  final String text;
  final String? audioAsset;
}

class ReadingDef {
  const ReadingDef({
    required this.id,
    required this.title,
    required this.kind,
    required this.sentences,
    this.itemIds = const [],
    this.illustration,
  });

  factory ReadingDef.fromJson(JsonNode n) {
    final kindName = n.optString('kind') ?? 'passage';
    final kind =
        ReadingKind.values.where((k) => k.name == kindName).firstOrNull;
    if (kind == null) n.child('kind').fail('unknown reading kind "$kindName"');
    return ReadingDef(
      id: n.string('id'),
      title: n.string('title'),
      kind: kind,
      itemIds: n.strings('items'),
      illustration: n.optChild('illustration') == null
          ? null
          : Illustration.fromJson(n.child('illustration')),
      sentences: [
        for (final s in n.list('sentences'))
          ReadingSentence(
              id: s.string('id'),
              text: s.string('text'),
              audioAsset: s.optString('audio')),
      ],
    );
  }

  final String id;
  final String title;
  final ReadingKind kind;
  final List<ReadingSentence> sentences;
  final List<String> itemIds;
  final Illustration? illustration;

  String get fullText => sentences.map((s) => s.text).join(' ');
}

/// What a lesson contains for one learning mode. The same lesson can offer a
/// shorter, more guided path for pre-school and a fuller one for Grade 1.
class ModeActivities {
  const ModeActivities({
    this.learnItems = const [],
    this.exercises = const [],
    this.readings = const [],
    this.outcomes = const [],
  });

  factory ModeActivities.fromJson(JsonNode n) => ModeActivities(
        learnItems: n.strings('learn'),
        exercises: n.strings('exercises'),
        readings: n.strings('readings'),
        outcomes: n.strings('outcomes'),
      );

  final List<String> learnItems;
  final List<String> exercises;
  final List<String> readings;

  /// Curriculum outcome ids this lesson path addresses in this mode.
  final List<String> outcomes;
}

class LessonDef {
  const LessonDef({
    required this.id,
    required this.order,
    required this.title,
    required this.topicId,
    required this.topicTitle,
    required this.objectives,
    required this.modes,
  });

  factory LessonDef.fromJson(JsonNode n) {
    final modes = <LearningMode, ModeActivities>{};
    final modesNode = n.child('modes');
    for (final key in modesNode.keys) {
      final mode = LearningMode.fromId(key);
      if (mode == null) modesNode.fail('unknown learning mode "$key"');
      modes[mode] = ModeActivities.fromJson(modesNode.child(key));
    }
    final topic = n.child('topic');
    return LessonDef(
      id: n.string('id'),
      order: n.integer('order'),
      title: n.string('title'),
      topicId: topic.string('id'),
      topicTitle: topic.string('title'),
      objectives: n.strings('objectives'),
      modes: modes,
    );
  }

  final String id;
  final int order;
  final String title;
  final String topicId;
  final String topicTitle;
  final List<String> objectives;
  final Map<LearningMode, ModeActivities> modes;

  bool supports(LearningMode mode) => modes.containsKey(mode);

  /// Every item id a lesson touches in [mode] (learned, practised or read).
  Set<String> allItemIds(LearningMode mode, Map<String, ExerciseDef> exercises,
      Map<String, ReadingDef> readings) {
    final a = modes[mode];
    if (a == null) return {};
    return {
      ...a.learnItems,
      for (final e in a.exercises) ...?exercises[e]?.itemIds,
      for (final r in a.readings) ...?readings[r]?.itemIds,
    };
  }
}

class ContentPackManifest {
  const ContentPackManifest({
    required this.schemaVersion,
    required this.id,
    required this.version,
    required this.title,
    required this.language,
    required this.curriculum,
    required this.modes,
    required this.license,
    required this.toneMarkStyle,
    required this.assets,
    this.sounds = const {},
    this.alignment,
    required this.lexiconFile,
    required this.sequencesFiles,
    required this.exerciseFiles,
    required this.readingFiles,
    required this.lessonFiles,
  });

  factory ContentPackManifest.fromJson(JsonNode n) {
    final files = n.child('files');
    final modes = <LearningMode>[];
    for (final m in n.list('modes')) {
      final mode = LearningMode.fromId(m.asString);
      if (mode == null) m.fail('unknown learning mode "${m.asString}"');
      modes.add(mode);
    }
    final styleName = n.optString('toneMarkStyle') ?? 'modern';
    final style =
        ToneMarkStyle.values.where((s) => s.name == styleName).firstOrNull;
    if (style == null)
      n.child('toneMarkStyle').fail('unknown tone mark style "$styleName"');
    return ContentPackManifest(
      schemaVersion: n.integer('schemaVersion'),
      id: n.string('id'),
      version: n.string('version'),
      title: n.string('title'),
      language: n.string('language'),
      curriculum: CurriculumInfo.fromJson(n.child('curriculum')),
      modes: modes,
      license: LicenseInfo.fromJson(n.child('license')),
      toneMarkStyle: style,
      assets: [for (final a in n.optList('assets')) AssetRef.fromJson(a)],
      sounds: {
        for (final k in n.optChild('sounds')?.keys ?? const <String>[])
          k: n.child('sounds').string(k),
      },
      lexiconFile: files.string('lexicon'),
      sequencesFiles: files.strings('sequences'),
      exerciseFiles: files.strings('exercises'),
      readingFiles: files.strings('readings'),
      lessonFiles: files.strings('lessons'),
      alignment: n.optChild('alignment') == null
          ? null
          : PackAlignment.fromJson(n.child('alignment')),
    );
  }

  final int schemaVersion;
  final String id;
  final String version;
  final String title;
  final String language;
  final CurriculumInfo curriculum;
  final List<LearningMode> modes;
  final LicenseInfo license;
  final ToneMarkStyle toneMarkStyle;
  final List<AssetRef> assets;

  /// Feedback sounds by role (correct, 	ryAgain, complete, 	ap) -> audio asset id.
  final Map<String, String> sounds;
  final String lexiconFile;
  final List<String> sequencesFiles;
  final List<String> exerciseFiles;
  final List<String> readingFiles;
  final List<String> lessonFiles;

  /// Link to a curriculum and the review state of this pack. Absent in older packs.
  final PackAlignment? alignment;
}

/// How a pack relates to a curriculum. This is **not** curriculum.official:
/// that says the rights holder authorised the content. Alignment says which
/// outcomes the content targets and how far it has been reviewed.
class PackAlignment {
  const PackAlignment(
      {required this.curriculumId,
      required this.curriculumVersion,
      required this.review});

  factory PackAlignment.fromJson(JsonNode n) => PackAlignment(
        curriculumId: n.string('curriculum'),
        curriculumVersion: n.string('curriculumVersion'),
        review: ReviewInfo.fromJson(n.child('review')),
      );

  final String curriculumId;
  final String curriculumVersion;
  final ReviewInfo review;
}

/// What an audio asset contains.
enum AudioContentType {
  letter,
  sound,
  syllable,
  word,
  phrase,
  sentence,
  passage,
  sequence,
  feedback
}

/// How far an audio asset has come in production. The last step needs a person
/// who speaks Vietnamese; automatic checks can never set it.
enum AudioProduction {
  planned('planned'),
  recorded('recorded'),
  edited('edited'),
  technicalQcPassed('technical_qc_passed'),
  linguisticallyReviewed('linguistically_reviewed');

  const AudioProduction(this.id);
  final String id;

  static AudioProduction? fromId(String id) {
    for (final p in values) {
      if (p.id == id) return p;
    }
    return null;
  }
}

/// Production metadata for one audio asset. Optional, so older packs still load.
class AudioMeta {
  const AudioMeta({
    required this.language,
    required this.contentType,
    required this.production,
    this.speakerId,
    this.accent = 'unspecified',
    this.quality = 'unknown',
    this.sampleRate,
    this.channels,
    this.encoding,
    this.synthetic = false,
    this.contentRefs = const [],
  });

  factory AudioMeta.fromJson(JsonNode n) {
    final typeName = n.string('contentType');
    final type =
        AudioContentType.values.where((t) => t.name == typeName).firstOrNull;
    if (type == null)
      n.child('contentType').fail('unknown audio content type "$typeName"');
    final prodName = n.optString('production') ?? 'planned';
    final prod = AudioProduction.fromId(prodName);
    if (prod == null)
      n.child('production').fail('unknown production status "$prodName"');
    return AudioMeta(
      language: n.string('language'),
      contentType: type,
      production: prod,
      speakerId: n.optString('speakerId'),
      accent: n.optString('accent') ?? 'unspecified',
      quality: n.optString('quality') ?? 'unknown',
      sampleRate: n.optInt('sampleRate'),
      channels: n.optInt('channels'),
      encoding: n.optString('encoding'),
      synthetic: n.optBool('synthetic') ?? false,
      contentRefs: n.strings('contentRefs'),
    );
  }

  final String language;
  final AudioContentType contentType;
  final AudioProduction production;
  final String? speakerId;

  /// `northern`, `central`, `southern` or `unspecified`. Which one a pack should
  /// use is an educational decision (see EDUCATIONAL_REVIEW_GUIDE.md).
  final String accent;

  /// `studio`, `home`, `synthetic` or `unknown`.
  final String quality;
  final int? sampleRate;
  final int? channels;
  final String? encoding;

  /// True for generated sound (tones). Never true for speech presented as human.
  final bool synthetic;

  /// Item ids, or `readingId/sentenceId`, that this recording says.
  final List<String> contentRefs;
}
