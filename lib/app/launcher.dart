import 'package:flutter/material.dart';

import '../ui/strings.dart';
import '../ui/theme.dart';
import 'app.dart';
import 'app_state.dart';

/// Shows a splash on the very first frame and builds the real app once the
/// content pack, database and settings are ready. Doing the loading before
/// `runApp` made the window appear only after all of it was done.
class AppLauncher extends StatefulWidget {
  const AppLauncher({super.key, required this.bootstrap});

  final Future<AppState> Function() bootstrap;

  @override
  State<AppLauncher> createState() => _AppLauncherState();
}

class _AppLauncherState extends State<AppLauncher> {
  late Future<AppState> _future = widget.bootstrap();

  void _retry() {
    final next = widget.bootstrap();
    setState(() {
      _future = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppState>(
      future: _future,
      builder: (context, snap) {
        if (snap.hasData) return VietnameseLearningApp(state: snap.data!);
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          home: Scaffold(
            body: Center(
              child: snap.hasError
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            S.loadError,
                            key: ValueKey('load-error'),
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 24),
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            key: const ValueKey('load-retry'),
                            onPressed: _retry,
                            child: const Text(S.retry),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('📖', style: TextStyle(fontSize: 72)),
                        const SizedBox(height: 12),
                        Text(
                          S.appTitle,
                          key: const ValueKey('splash-title'),
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 24),
                        const CircularProgressIndicator(),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}
