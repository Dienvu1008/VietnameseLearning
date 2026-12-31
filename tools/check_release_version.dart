import 'dart:io';

/// Checks that the version in `pubspec.yaml` is a release version and, when a
/// tag is given, that the tag matches it.
///
/// Usage: `dart run tools/check_release_version.dart [--tag v0.2.0]`
///
/// Rules: `version: MAJOR.MINOR.PATCH+BUILD` (an optional `-pre.N` suffix is
/// allowed before the `+`); BUILD is a positive integer, which Android uses as
/// `versionCode` and so must increase with every store upload; the tag is
/// `v` plus the part before the `+`.
void main(List<String> args) {
  final tagIndex = args.indexOf('--tag');
  final tag = tagIndex >= 0 && tagIndex + 1 < args.length
      ? args[tagIndex + 1]
      : null;
  final pubspec = File('pubspec.yaml').readAsStringSync();
  final m = RegExp(
    r'^version:\s*(\S+)\s*$',
    multiLine: true,
  ).firstMatch(pubspec);
  if (m == null) _fail('pubspec.yaml has no version line.');
  final version = m.group(1)!;
  final parts = RegExp(r'^(\d+\.\d+\.\d+(?:-[0-9A-Za-z.]+)?)\+(\d+)$')
      .firstMatch(version);
  if (parts == null) {
    _fail('version "$version" must look like 1.2.3+4 (build number required).');
  }
  final name = parts.group(1)!;
  final build = int.parse(parts.group(2)!);
  if (build < 1) _fail('build number must be at least 1.');
  if (tag != null && tag != 'v$name') {
    _fail(
      'tag "$tag" does not match pubspec version "$version" (expected v$name).',
    );
  }
  stdout.writeln(
    'version $name, build $build${tag == null ? '' : ', tag $tag matches'}',
  );
}

Never _fail(String message) {
  stderr.writeln('release version check failed: $message');
  exit(1);
}
