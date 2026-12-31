import 'dart:convert';
import 'dart:io';

import 'package:learning_core/learning_core.dart';

const demoPackDir = '../../content/packs/demo_original';

/// Reads the demo pack into memory so tests can mutate files freely.
Map<String, Object> readDemoPackFiles() {
  final root = Directory(demoPackDir);
  final files = <String, Object>{};
  for (final e in root.listSync(recursive: true).whereType<File>()) {
    final rel = e.path.substring(root.path.length + 1).replaceAll('\\', '/');
    files[rel] =
        rel.endsWith('.json') ? e.readAsStringSync() : e.readAsBytesSync();
  }
  return files;
}

MemoryContentSource demoSource() => MemoryContentSource(readDemoPackFiles());

/// Applies [edit] to a JSON file of the demo pack and returns the new source.
MemoryContentSource mutated(
    String file, void Function(Map<String, Object?> json) edit) {
  final files = readDemoPackFiles();
  final json = jsonDecode(files[file]! as String) as Map<String, Object?>;
  edit(json);
  files[file] = jsonEncode(json);
  return MemoryContentSource(files);
}

Future<ContentPack> loadDemo() => ContentPack.load(demoSource());

List<Object?> listAt(Map<String, Object?> json, String key) =>
    json[key]! as List<Object?>;

Map<String, Object?> mapAt(Object? o) => (o! as Map).cast<String, Object?>();
