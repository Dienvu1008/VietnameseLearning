import 'dart:io';

import 'package:learning_core/learning_core.dart';
import 'package:learning_core/learning_core_io.dart';

/// Usage: `dart run learning_core:curriculum_report CURRICULUM_DIR PACK_DIR... [--out FILE]`
///
/// Lists which curriculum outcomes the packs cover and where the gaps are.
Future<void> main(List<String> args) async {
  final outFlag = args.indexOf('--out');
  final out =
      outFlag >= 0 && outFlag + 1 < args.length ? args[outFlag + 1] : null;
  final dirs = [
    for (var i = 0; i < args.length; i++)
      if (!args[i].startsWith('--') && !(outFlag >= 0 && i == outFlag + 1))
        args[i],
  ];
  if (dirs.length < 2) {
    stderr.writeln(
        'Usage: curriculum_report CURRICULUM_DIR PACK_DIR... [--out FILE]');
    exit(64);
  }
  final curriculum = await loadCurriculum(DirectoryContentSource(dirs.first));
  final packs = [
    for (final d in dirs.skip(1))
      await ContentPack.load(DirectoryContentSource(d))
  ];
  final report = buildCoverage(curriculum, packs);
  final md = report.toMarkdown();
  if (out == null) {
    stdout.write(md);
  } else {
    File(out).writeAsStringSync(md);
    stdout.writeln('Wrote $out');
  }
}
