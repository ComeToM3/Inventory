import 'package:flutter/widgets.dart';

import 'appearance_preferences.dart';
import 'chromatic_harmony.dart';

/// Provides [AppearancePreferences] to the widget tree.
class AppearanceScope extends InheritedNotifier<AppearancePreferences> {
  const AppearanceScope({
    super.key,
    required AppearancePreferences controller,
    required super.child,
  }) : super(notifier: controller);

  static AppearancePreferences of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AppearanceScope>();
    assert(scope != null, 'AppearanceScope introuvable.');
    return scope!.notifier!;
  }

  static AppearancePreferences? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<AppearanceScope>()
        ?.notifier;
  }

  static ResolvedAppearanceColors colorsOf(BuildContext context) {
    final prefs = maybeOf(context);
    if (prefs == null) {
      return ResolvedAppearanceColors.resolve(
        harmonyId: AppearanceDefaults.harmony,
      );
    }
    return prefs.colors;
  }
}
