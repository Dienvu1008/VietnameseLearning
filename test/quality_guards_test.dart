import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vietnamese_learning/app/licenses.dart';

/// Guards for requirements that are easy to break by accident: the app works
/// offline, collects no analytics, and ships the licenses it must ship.
void main() {
  group('offline and privacy', () {
    const forbiddenPackages = [
      'http',
      'dio',
      'firebase_core',
      'firebase_analytics',
      'firebase_crashlytics',
      'supabase',
      'supabase_flutter',
      'sentry_flutter',
      'google_mobile_ads',
      'amplitude_flutter',
      'mixpanel_flutter',
      'speech_to_text', // may send audio to a cloud service (ADR-0007)
      'web_socket_channel',
    ];

    test(
      'pubspec does not depend on networking, analytics or cloud packages',
      () {
        final text = File('pubspec.yaml').readAsStringSync();
        final deps = RegExp(
          r'^  ([a-z0-9_]+):',
          multiLine: true,
        ).allMatches(text).map((m) => m.group(1)!).toSet();
        expect(deps.intersection(forbiddenPackages.toSet()), isEmpty);
        for (final pkg in [
          'packages/phonics_engine/pubspec.yaml',
          'packages/learning_core/pubspec.yaml',
        ]) {
          final d = RegExp(r'^  ([a-z0-9_]+):', multiLine: true)
              .allMatches(File(pkg).readAsStringSync())
              .map((m) => m.group(1)!)
              .toSet();
          expect(
            d.intersection(forbiddenPackages.toSet()),
            isEmpty,
            reason: pkg,
          );
        }
      },
    );

    test('no source file opens network connections', () {
      final offenders = <String>[];
      final dirs = [
        Directory('lib'),
        Directory('packages/phonics_engine/lib'),
        Directory('packages/learning_core/lib'),
      ];
      final pattern = RegExp(
        r'HttpClient|package:http/|WebSocket\.connect|Socket\.connect|RawSocket|dart:html',
      );
      for (final d in dirs) {
        for (final f
            in d
                .listSync(recursive: true)
                .whereType<File>()
                .where((f) => f.path.endsWith('.dart'))) {
          if (pattern.hasMatch(f.readAsStringSync())) offenders.add(f.path);
        }
      }
      expect(offenders, isEmpty);
    });

    test('Android release manifest asks only for the microphone', () {
      final manifest = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();
      final permissions = RegExp(r'uses-permission android:name="([^"]+)"')
          .allMatches(manifest)
          .map((m) => m.group(1))
          .toList();
      expect(permissions, ['android.permission.RECORD_AUDIO']);
      expect(manifest, contains('android:allowBackup="false"'));
    });
  });

  group('repository setup', () {
    test('the app analysis excludes the independent packages', () {
      // Packages have their own dependency sets and are analysed by their own CI job.
      expect(
        File('analysis_options.yaml').readAsStringSync(),
        contains('packages/**'),
      );
    });
  });

  group('licenses', () {
    test(
      'the Noto Sans OFL text from the Sketch package is registered',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        registerExtraLicenses();
        final entries = await LicenseRegistry.licenses.toList();
        final text = entries
            .where((e) => e.packages.any((p) => p.contains('Noto Sans')))
            .expand((e) => e.paragraphs)
            .map((p) => p.text)
            .join('\n');
        expect(text, contains('SIL OPEN FONT LICENSE'));
      },
    );
  });
}
