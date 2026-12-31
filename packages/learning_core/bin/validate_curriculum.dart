import 'dart:io';

import 'package:learning_core/learning_core.dart';
import 'package:learning_core/learning_core_io.dart';

/// Usage: `dart run learning_core:validate_curriculum CURRICULUM_DIR...`
Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    stderr.writeln('Usage: validate_curriculum CURRICULUM_DIR...');
    exit(64);
  }
  var failed = false;
  for (final dir in args) {
    if (!Directory(dir).existsSync()) {
      stderr.writeln('Directory not found: $dir');
      exit(66);
    }
    final report = await validateCurriculum(DirectoryContentSource(dir));
    stdout.writeln(report.format());
    if (!report.isValid) failed = true;
  }
  exit(failed ? 1 : 0);
}
