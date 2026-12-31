import 'dart:convert';

import 'package:phonics_engine/phonics_engine.dart';

import 'content_models.dart';
import 'content_source.dart';
import 'json_node.dart';

/// A fully loaded, immutable content pack with id lookups.
class ContentPack {
  ContentPack._({
    required this.manifest,
    required this.items,
    required this.sequences,
    required this.exercises,
    required this.readings,
    required this.lessons,
    required this.lessonFileOf,
    required this.duplicateIds,
  });

  final ContentPackManifest manifest;
  final Map<String, LexiconItem> items;
  final Map<String, SequenceDef> sequences;
  final Map<String, ExerciseDef> exercises;
  final Map<String, ReadingDef> readings;

  /// Lessons ordered by [LessonDef.order].
  final List<LessonDef> lessons;
  final Map<String, String> lessonFileOf;

  /// Ids that were defined more than once, as `kind:id`. The loader keeps the
  /// first definition; the validator reports these as errors.
  final List<String> duplicateIds;

  String get id => manifest.id;
  String get version => manifest.version;

  AssetRef? asset(String id) {
    for (final a in manifest.assets) {
      if (a.id == id) return a;
    }
    return null;
  }

  LessonDef? lesson(String id) {
    for (final l in lessons) {
      if (l.id == id) return l;
    }
    return null;
  }

  /// Lessons available in [mode], in teaching order.
  List<LessonDef> lessonsFor(LearningMode mode) => [
        for (final l in lessons)
          if (l.supports(mode)) l,
      ];

  /// Parses an item's text into syllables, or `null` when it is not a word-like item.
  Word? wordOf(String itemId) {
    final item = items[itemId];
    if (item == null || item.kind == ItemKind.letter) return null;
    final r = parseWord(item.text);
    return r.word;
  }

  /// Loads a pack from [source]. Structural problems throw a
  /// [ContentFormatException] or [ContentSourceException]; semantic problems
  /// (broken references, bad syllables) are reported by `validatePack`.
  static Future<ContentPack> load(ContentSource source) async {
    final manifestJson = await _readJson(source, 'manifest.json');
    final versionNode = manifestJson.child('schemaVersion');
    if (versionNode.value is! int) versionNode.fail('expected an integer');
    final version = versionNode.value! as int;
    if (version > supportedSchemaVersion || version < 1) {
      throw UnsupportedContentVersion(version);
    }
    final manifest = ContentPackManifest.fromJson(manifestJson);
    final duplicates = <String>[];

    Map<String, T> index<T>(
        String kind, Iterable<T> all, String Function(T) idOf) {
      final map = <String, T>{};
      for (final e in all) {
        final id = idOf(e);
        if (map.containsKey(id)) {
          duplicates.add('$kind:$id');
        } else {
          map[id] = e;
        }
      }
      return map;
    }

    final lexicon = await _readJson(source, manifest.lexiconFile);
    final items = index<LexiconItem>(
      'item',
      [for (final n in lexicon.list('items')) LexiconItem.fromJson(n)],
      (e) => e.id,
    );

    final sequenceList = <SequenceDef>[];
    for (final f in manifest.sequencesFiles) {
      final j = await _readJson(source, f);
      sequenceList.addAll(
          [for (final n in j.list('sequences')) SequenceDef.fromJson(n)]);
    }
    final exerciseList = <ExerciseDef>[];
    for (final f in manifest.exerciseFiles) {
      final j = await _readJson(source, f);
      exerciseList.addAll(
          [for (final n in j.list('exercises')) ExerciseDef.fromJson(n)]);
    }
    final readingList = <ReadingDef>[];
    for (final f in manifest.readingFiles) {
      final j = await _readJson(source, f);
      readingList
          .addAll([for (final n in j.list('readings')) ReadingDef.fromJson(n)]);
    }
    final lessonList = <LessonDef>[];
    final lessonFileOf = <String, String>{};
    for (final f in manifest.lessonFiles) {
      final j = await _readJson(source, f);
      final lesson = LessonDef.fromJson(j);
      lessonFileOf.putIfAbsent(lesson.id, () => f);
      lessonList.add(lesson);
    }
    final lessons = index<LessonDef>('lesson', lessonList, (e) => e.id)
        .values
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    index<AssetRef>('asset', manifest.assets, (e) => e.id);

    return ContentPack._(
      manifest: manifest,
      items: items,
      sequences: index<SequenceDef>('sequence', sequenceList, (e) => e.id),
      exercises: index<ExerciseDef>('exercise', exerciseList, (e) => e.id),
      readings: index<ReadingDef>('reading', readingList, (e) => e.id),
      lessons: lessons,
      lessonFileOf: lessonFileOf,
      duplicateIds: duplicates,
    );
  }
}

class UnsupportedContentVersion implements Exception {
  const UnsupportedContentVersion(this.version);

  final int version;

  @override
  String toString() => 'Content schema version $version is not supported '
      '(this build supports 1..$supportedSchemaVersion). Update the app or the pack.';
}

Future<JsonNode> _readJson(ContentSource source, String path) async {
  final text = await source.readString(path);
  try {
    return JsonNode.root(jsonDecode(text), path);
  } on FormatException catch (e) {
    throw ContentFormatException(path, 'invalid JSON: ${e.message}');
  }
}
