import 'package:flutter/widgets.dart';

import 'app_state.dart';
import 'services.dart';

/// Makes [AppServices] and [AppState] available to the widget tree.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState stateOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope missing above this widget');
    return scope!.notifier!;
  }

  static AppServices servicesOf(BuildContext context) =>
      stateOf(context).services;
}

extension AppScopeContext on BuildContext {
  AppState get appState => AppScope.stateOf(this);
  AppServices get services => AppScope.servicesOf(this);
}
