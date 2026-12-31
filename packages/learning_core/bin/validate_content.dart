import 'dart:io';

import 'package:learning_core/learning_core.dart';
import 'package:learning_core/learning_core_io.dart';

/// Usage: `dart run learning_core:validate_content PACK_DIR [--require-audio] [--require-images] [--no-checksums]`.
Future<void> main(List<String> args) async {
  final dirs = args.where((a) => !a.startsWith('--')).toList();
  if (dirs.isEmpty) {
    stderr.writeln(
        'Usage: validate_content <pack-dir>... [--require-audio] [--require-images] [--no-checksums]');
    exit(64);
  }
  final options = ValidatorOptions(
    requireAudio: args.contains('--require-audio'),
    requireImages: args.contains('--require-images'),
    verifyChecksums: !args.contains('--no-checksums'),
  );
  var failed = false;
  for (final dir in dirs) {
    if (!Directory(dir).existsSync()) {
      stderr.writeln('Directory not found: $dir');
      exit(66);
    }
    final report =
        await validatePack(DirectoryContentSource(dir), options: options);
    stdout.writeln(report.format());
    if (!report.isValid) failed = true;
  }
  exit(failed ? 1 : 0);
}
