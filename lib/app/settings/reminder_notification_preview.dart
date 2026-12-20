import 'package:flutter/material.dart';

import '../app_strings.dart';
import 'reminders_settings_page.dart';

/// In-app preview of a representative Inventory reminder.
///
/// Mirrors métier composition (action title + associated good) without
/// claiming to reproduce the OEM notification shade.
class ReminderNotificationPreview extends StatelessWidget {
  const ReminderNotificationPreview({super.key, required this.caps});

  final Map<String, Object?> caps;

  static List<String> effects(Map<String, Object?> caps) {
    final notes = <String>[];
    if (caps['notificationsStatus'] == 'disabled') {
      notes.add(AppStrings.remindersPreviewHidden);
      return notes;
    }
    if (ReminderCapabilities.isInsufficient(caps['nativeBannerStatus'])) {
      notes.add(AppStrings.remindersPreviewBannerLimited);
    }
    if (caps['soundStatus'] == 'disabled') {
      notes.add(AppStrings.remindersPreviewSilent);
    }
    if (caps['vibrationStatus'] == 'disabled') {
      notes.add(AppStrings.remindersPreviewNoVibration);
    }
    if (ReminderCapabilities.isInsufficient(caps['exactAlarmStatus'])) {
      notes.add(AppStrings.remindersPreviewExactLimited);
    }
    if (ReminderCapabilities.isInsufficient(caps['backgroundStatus'])) {
      notes.add(AppStrings.remindersPreviewBackgroundLimited);
    }
    if (ReminderCapabilities.isInsufficient(caps['dndStatus'])) {
      notes.add(AppStrings.remindersPreviewDndLimited);
    }
    if (caps['lockscreenStatus'] != 'available') {
      notes.add(AppStrings.remindersPreviewLockscreenUnknown);
    }
    if (caps['persistentBannerStatus'] == 'disabled') {
      notes.add(AppStrings.remindersPreviewOverlayOff);
    }
    return notes;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hidden = caps['notificationsStatus'] == 'disabled';
    final notes = effects(caps);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.remindersPreviewTitle,
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 4),
        Text(
          AppStrings.remindersPreviewHelp,
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        Opacity(
          opacity: hidden ? 0.45 : 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.remindersPreviewApp,
                    style: theme.textTheme.labelSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppStrings.remindersPreviewAction,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    AppStrings.remindersPreviewGood,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    children: [
                      Text(
                        AppStrings.remindersPreviewConsult,
                        style: theme.textTheme.labelLarge,
                      ),
                      Text(
                        AppStrings.remindersPreviewSnooze,
                        style: theme.textTheme.labelLarge,
                      ),
                      Text(
                        AppStrings.remindersPreviewSeen,
                        style: theme.textTheme.labelLarge,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        if (notes.isNotEmpty) ...[
          const SizedBox(height: 8),
          for (final note in notes)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(note, style: theme.textTheme.bodySmall),
            ),
        ],
      ],
    );
  }
}
