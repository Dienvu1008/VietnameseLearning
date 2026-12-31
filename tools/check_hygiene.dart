// Repository hygiene gate: no signing keys, secrets or recordings in the tree or its history.
// Usage: dart run tools/check_hygiene.dart
import 'dart:convert';
import 'dart:io';

final _forbiddenNames = RegExp(
  r'(\.jks|\.keystore|\.pfx|\.p12|\.pem|\.pepk)$|(^|/)(key\.properties|\.env|google-services\.json|GoogleService-Info\.plist|local\.properties)$',
);

// A real recording must never be committed. Pack audio under content/ is allowed.
final _recordingPath = RegExp(r'(^|/)recordings/');

final _secretPatterns = <String, RegExp>{
  'private key block': RegExp(
    r'-----BEGIN (RSA |EC |DSA |OPENSSH |ENCRYPTED )?PRIVATE KEY-----',
  ),
  'AWS access key': RegExp(r'AKIA[0-9A-Z]{16}'),
  'GitHub token': RegExp(r'gh[pousr]_[A-Za-z0-9]{36,}'),
  'Google API key': RegExp(r'AIza[0-9A-Za-z_\-]{35}'),
  'Slack token': RegExp(r'xox[baprs]-[0-9A-Za-z\-]{10,}'),
  // A password written into a file: a quoted literal, or a .properties line
  // with a value. Reading it from a property or the environment is fine.
  'keystore password literal': RegExp(
    r'(storePassword|keyPassword)\s*=\s*["\x27][^"\x27$]+["\x27]',
  ),
  'keystore password in properties file': RegExp(
    r'^\s*(storePassword|keyPassword)=\S+',
    multiLine: true,
  ),
};

Future<String> _git(List<String> args) async {
  final r = await Process.run('git', args, stdoutEncoding: utf8);
  if (r.exitCode != 0)
    throw StateError('git ${args.join(' ')} failed: ${r.stderr}');
  return r.stdout as String;
}

Future<void> main() async {
  final problems = <String>[];

  final tracked = (await _git(['ls-files']))
      .split('\n')
      .where((l) => l.isNotEmpty)
      .toList();
  for (final f in tracked) {
    if (_forbiddenNames.hasMatch(f)) problems.add('tracked forbidden file: $f');
    if (_recordingPath.hasMatch(f)) problems.add('tracked recording path: $f');
  }

  // History: any commit that ever added such a file.
  final history = (await _git([
    'log',
    '--all',
    '--name-only',
    '--pretty=format:',
  ])).split('\n').toSet();
  for (final f in history) {
    if (f.isEmpty) continue;
    if (_forbiddenNames.hasMatch(f))
      problems.add('history contains forbidden file: $f');
    if (_recordingPath.hasMatch(f))
      problems.add('history contains recording path: $f');
  }

  const skipExt = [
    '.png',
    '.ico',
    '.jar',
    '.wav',
    '.ttf',
    '.otf',
    '.lock',
    '.g.dart',
  ];
  for (final f in tracked) {
    if (skipExt.any(f.endsWith)) continue;
    // This file and the docs that describe the patterns legitimately mention them.
    if (f == 'tools/check_hygiene.dart') continue;
    final file = File(f);
    if (!file.existsSync()) continue;
    String text;
    try {
      text = file.readAsStringSync();
    } catch (_) {
      continue; // binary
    }
    _secretPatterns.forEach((name, re) {
      if (re.hasMatch(text)) problems.add('possible $name in $f');
    });
  }

  if (problems.isEmpty) {
    stdout.writeln(
      'Hygiene OK: ${tracked.length} tracked files, ${history.length} paths in history.',
    );
    return;
  }
  stderr.writeln('Hygiene problems:');
  for (final p in problems) {
    stderr.writeln('  - $p');
  }
  exit(1);
}
