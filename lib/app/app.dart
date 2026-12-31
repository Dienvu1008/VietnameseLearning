import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../features/home/home_screen.dart';
import '../features/home/mode_selection_screen.dart';
import '../ui/strings.dart';
import '../ui/theme.dart';
import 'app_scope.dart';
import 'app_state.dart';

class VietnameseLearningApp extends StatelessWidget {
  const VietnameseLearningApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: S.appTitle,
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        locale: const Locale('vi'),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale('vi'), Locale('en')],
        home: const _Root(),
      ),
    );
  }
}

/// Chooses the first screen from the persisted state.
class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final state = context.appState;
    if (!state.isLoaded)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (state.learner == null) return const ModeSelectionScreen();
    return const HomeScreen();
  }
}
