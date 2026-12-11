import 'inventory_exception.dart';

/// Presentation unit for free duration (stored always as days).
enum ReminderDurationUnit {
  days,
  weeks,
}

/// Stable association target for a reminder (node XOR action).
enum ReminderTargetKind {
  node,
  action,
}

/// Persisted periodic memory configuration (V4-04). Distinct from its target.
class InventoryReminder {
  const InventoryReminder({
    required this.id,
    required this.inventoryId,
    this.nodeId,
    this.actionId,
    required this.intervalDays,
    required this.enabled,
    required this.anchorAt,
    this.snoozeUntil,
    required this.createdAt,
    required this.updatedAt,
  }) : assert(
         (nodeId == null) != (actionId == null),
         'Exactly one of nodeId or actionId must be set',
       );

  final String id;
  final String inventoryId;
  final String? nodeId;
  final String? actionId;
  final int intervalDays;
  final bool enabled;

  /// Start of the current recurrence cycle (internal, not a business date).
  final DateTime anchorAt;

  /// One-shot deferral deadline (internal); null when no active snooze.
  final DateTime? snoozeUntil;
  final DateTime createdAt;
  final DateTime updatedAt;

  ReminderTargetKind get targetKind =>
      nodeId != null ? ReminderTargetKind.node : ReminderTargetKind.action;

  String get targetId => nodeId ?? actionId!;
}

/// Title / body for an Android reminder notification (V4-12).
///
/// Same labels as the bell entry: action title + associated goods name.
class ReminderNotificationPresentation {
  const ReminderNotificationPresentation({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;
}

/// One currently relevant reminder for the transversal bell (V4-05).
///
/// Presentation only — opening this entry must not mutate reminder state.
class BellReminderEntry {
  const BellReminderEntry({
    required this.reminder,
    required this.title,
    required this.subtitle,
    required this.space,
    this.nodeId,
    this.actionId,
  });

  /// Navigation token for the Actions tab (not an [InventorySpace] value).
  static const spaceActions = 'actions';

  final InventoryReminder reminder;
  final String title;
  final String subtitle;

  /// Navigation space: `goods` | `stock` | `to_buy` | [spaceActions].
  final String space;
  final String? nodeId;
  final String? actionId;
}

/// Product constants for reminder UX and scheduling (approved V4-04 / V4-05-C5).
abstract final class ReminderDefaults {
  static const int initialIntervalDays = 7;
  static const int initialSnoozeDays = 1;
  static const int morningHour = 8;
  static const int morningMinute = 0;

  /// Quick cycle on tree trailing tap (Stock-level style, V4-05-C5).
  static const List<int> quickCycleDays = [1, 3, 7, 14, 30];

  /// Next preset strictly greater than [current], else wrap to first.
  ///
  /// Custom intervals (e.g. 5, 10, 45) are preserved until the user taps;
  /// the next tap advances to the following preset without snapping first.
  static int nextQuickCycleDays(int current) {
    for (final days in quickCycleDays) {
      if (days > current) return days;
    }
    return quickCycleDays.first;
  }
}

/// Converts a free duration (value + unit) to stored day count.
int reminderDurationToDays(int value, ReminderDurationUnit unit) {
  if (value < 1) {
    throw const InventoryException(InventoryErrorCode.invalidReminderInterval);
  }
  return switch (unit) {
    ReminderDurationUnit.days => value,
    ReminderDurationUnit.weeks => value * 7,
  };
}

/// Splits stored days into a preferred (value, unit) for the duration control.
({int value, ReminderDurationUnit unit}) reminderDaysToDisplay(int days) {
  if (days < 1) {
    throw const InventoryException(InventoryErrorCode.invalidReminderInterval);
  }
  if (days % 7 == 0) {
    return (value: days ~/ 7, unit: ReminderDurationUnit.weeks);
  }
  return (value: days, unit: ReminderDurationUnit.days);
}
