import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/licenses.dart';
import 'app/bootstrap.dart';
import 'app/app_state.dart';
import 'ui/strings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerExtraLicenses();
  AppState? state;
  Object? error;
  try {
    state = await bootstrap();
  } catch (e) {
    error = e;
  }
  if (state == null) {
    runApp(_StartupError(error: error));
    return;
  }
  runApp(VietnameseLearningApp(state: state));
}

class _StartupError extends StatelessWidget {
  const _StartupError({this.error});

  final Object? error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              S.loadError,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24),
            ),
          ),
        ),
      ),
    );
  }
}
