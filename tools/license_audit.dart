// Lists every package the app depends on, with the license type found in its LICENSE file.
// Usage (from the repository root, after `flutter pub get`):
//   dart run tools/license_audit.dart > docs/LICENSES.generated.md
import 'dart:convert';
import 'dart:io';

String classify(String text) {
  final t = text.toLowerCase();
  if (t.contains('apache license') && t.contains('version 2.0'))
    return 'Apache-2.0';
  if (t.contains('mozilla public license')) return 'MPL-2.0';
  if (t.contains('gnu lesser general public')) return 'LGPL';
  if (t.contains('gnu general public')) return 'GPL';
  if (t.contains('permission is hereby granted, free of charge')) return 'MIT';
  if (t.contains('redistribution and use in source and binary forms')) {
    return t.contains('neither the name') || t.contains('endorse or promote')
        ? 'BSD-3-Clause'
        : 'BSD-2-Clause';
  }
  if (t.contains('isc license') ||
      t.contains('permission to use, copy, modify, and/or distribute'))
    return 'ISC';
  if (t.contains('unlicense') || t.contains('public domain'))
    return 'Unlicense/Public domain';
  return 'UNKNOWN (review manually)';
}

void main(List<String> args) {
  final config = jsonDecode(
    File('.dart_tool/package_config.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final lockSources = _lockSources();
  final rows = <(String, String, String, String)>[];
  for (final p
      in (config['packages']! as List<Object?>).cast<Map<String, Object?>>()) {
    final name = p['name']! as String;
    if (name == 'vietnamese_learning') continue;
    final root = Uri.parse(p['rootUri']! as String);
    final dir = root.isAbsolute
        ? Directory.fromUri(root)
        : Directory.fromUri(Directory('.dart_tool').uri.resolveUri(root));
    String license = 'NO LICENSE FILE';
    for (final n in [
      'LICENSE',
      'LICENSE.md',
      'LICENSE.txt',
      'license',
      'COPYING',
    ]) {
      final f = File('${dir.path}/$n');
      if (f.existsSync()) {
        license = classify(f.readAsStringSync());
        break;
      }
    }
    final source = lockSources[name] ?? 'path/sdk';
    rows.add((name, license, source, (p['languageVersion'] ?? '') as String));
  }
  rows.sort((a, b) => a.$1.compareTo(b.$1));
  final byLicense = <String, int>{};
  for (final r in rows) {
    byLicense[r.$2] = (byLicense[r.$2] ?? 0) + 1;
  }
  stdout.writeln('| Package | License | Source |');
  stdout.writeln('|---|---|---|');
  for (final r in rows) {
    stdout.writeln('| ${r.$1} | ${r.$2} | ${r.$3} |');
  }
  if (args.contains('--check')) {
    // Copyleft, unknown, or missing licenses (outside the SDK and this repo) fail the check.
    final bad = rows
        .where(
          (r) =>
              r.$2.startsWith('GPL') ||
              r.$2.startsWith('LGPL') ||
              r.$2.startsWith('UNKNOWN') ||
              (r.$2 == 'NO LICENSE FILE' && r.$3 != 'path/sdk'),
        )
        .toList();
    if (bad.isNotEmpty) {
      stderr.writeln(
        'License check failed: ${bad.map((b) => '${b.$1} (${b.$2})').join(', ')}',
      );
      exit(1);
    }
  }
  stdout.writeln();
  stdout.writeln(
    'Totals: ${byLicense.entries.map((e) => '${e.key}: ${e.value}').join(', ')}',
  );
}

/// Package -> where it comes from, read from pubspec.lock (hosted, git, path or sdk).
Map<String, String> _lockSources() {
  final out = <String, String>{};
  String? current;
  for (final line in File('pubspec.lock').readAsLinesSync()) {
    final pkg = RegExp(r'^  ([A-Za-z0-9_]+):').firstMatch(line);
    if (pkg != null) current = pkg.group(1);
    final src = RegExp(r'^    source: (\w+)').firstMatch(line);
    if (src != null && current != null) {
      out[current] = switch (src.group(1)) {
        'hosted' => 'pub.dev',
        'git' => 'git',
        _ => 'path/sdk',
      };
    }
  }
  return out;
}
