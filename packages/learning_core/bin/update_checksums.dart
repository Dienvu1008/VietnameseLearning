import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

/// Rewrites the "sha256" of every asset in PACK_DIR/manifest.json from the files on disk.
/// Usage: `dart run learning_core:update_checksums PACK_DIR`
Future<void> main(List<String> args) async {
  if (args.length != 1) {
    stderr.writeln('Usage: update_checksums PACK_DIR');
    exit(64);
  }
  final dir = args.first;
  final manifestFile = File('$dir/manifest.json');
  var text = await manifestFile.readAsString();
  final json = jsonDecode(text) as Map<String, Object?>;
  var changed = 0;
  for (final a in (json['assets'] as List<Object?>? ?? const [])) {
    final asset = a! as Map<String, Object?>;
    final id = asset['id']! as String;
    final file = File('$dir/${asset['path']}');
    if (!file.existsSync()) {
      stderr.writeln('Missing file for $id: ${asset['path']}');
      exit(66);
    }
    final hash = sha256.convert(await file.readAsBytes()).toString();
    final pattern = RegExp(
        '("id"\\s*:\\s*"${RegExp.escape(id)}"[^}]*?"sha256"\\s*:\\s*")[0-9a-fA-F]*(")');
    final updated =
        text.replaceFirstMapped(pattern, (m) => '${m[1]}$hash${m[2]}');
    if (updated != text) changed++;
    text = updated;
  }
  await manifestFile.writeAsString(text);
  stdout.writeln('Updated $changed checksum(s) in ${manifestFile.path}');
}
