import 'dart:io';

import 'package:learning_core/learning_core.dart';
import 'package:learning_core/learning_core_io.dart';

/// Usage: `dart run learning_core:validate_content PACK_DIR... [--curriculum DIR] [--require-audio] [--require-images] [--no-checksums]`
///
/// When a pack declares `alignment`, its curriculum is looked up in `CONTENT_ROOT/curricula/<id>`
/// (where `CONTENT_ROOT/packs/<pack>` is the pack directory) unless `--curriculum` says otherwise.
Future<void> main(List<String> args) async {
  final curriculumFlag = args.indexOf('--curriculum');
  final curriculumDir = curriculumFlag >= 0 && curriculumFlag + 1 < args.length
      ? args[curriculumFlag + 1]
      : null;
  final dirs = [
    for (var i = 0; i < args.length; i++)
      if (!args[i].startsWith('--') &&
          !(curriculumFlag >= 0 && i == curriculumFlag + 1))
        args[i],
  ];
  if (dirs.isEmpty) {
    stderr.writeln(
        'Usage: validate_content PACK_DIR... [--curriculum DIR] [--require-audio] [--require-images] [--no-checksums]');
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
    final source = DirectoryContentSource(dir);
    Curriculum? curriculum;
    try {
      final pack = await ContentPack.load(source);
      final alignment = pack.manifest.alignment;
      if (alignment != null) {
        final root = curriculumDir ??
            '$dir${Platform.pathSeparator}..${Platform.pathSeparator}..${Platform.pathSeparator}curricula${Platform.pathSeparator}${alignment.curriculumId}';
        if (Directory(root).existsSync())
          curriculum = await loadCurriculum(DirectoryContentSource(root));
      }
    } catch (_) {
      // validatePack reports unreadable packs itself.
    }
    final report =
        await validatePack(source, options: options, curriculum: curriculum);
    stdout.writeln(report.format());
    if (!report.isValid) failed = true;
  }
  exit(failed ? 1 : 0);
}
