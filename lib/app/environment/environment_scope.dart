import 'package:flutter/widgets.dart';

import '../../core/environment/environment_catalog.dart';
import 'environment_preferences.dart';

/// Provides [EnvironmentPreferences] to the widget tree. Absent (isolated
/// screens, tests): no orientation, hence no suggested place.
class EnvironmentScope extends InheritedNotifier<EnvironmentPreferences> {
  const EnvironmentScope({
    super.key,
    required EnvironmentPreferences controller,
    required super.child,
  }) : super(notifier: controller);

  static EnvironmentPreferences? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<EnvironmentScope>()?.notifier;

  static Set<UsageContext> contextsOf(BuildContext context) =>
      maybeOf(context)?.contexts ?? const {};
}
