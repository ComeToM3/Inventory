import 'action_models.dart';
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
    this.acknowledgedOccurrenceAt,
    this.reminderHour = ReminderDefaults.morningHour,
    this.reminderMinute = ReminderDefaults.morningMinute,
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

  /// Last acknowledged due occurrence instant; null if never acknowledged.
  final DateTime? acknowledgedOccurrenceAt;

  /// Desired local wall-clock hour (0..23) and minute (0..59); default 08:00.
  final int reminderHour;
  final int reminderMinute;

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

/// One due, unacknowledged attention entry in the transversal bell (V4-RAP-04-C2).
///
/// Opening the Action fiche or explicit Vu acknowledges attention. [occurrenceDue]
/// is the calculated grid slot (not proof of OS notification delivery).
class BellReminderEntry {
  const BellReminderEntry({
    required this.reminder,
    required this.title,
    required this.subtitle,
    required this.space,
    required this.occurrenceDue,
    this.nodeId,
    this.actionId,
    this.actionOrigin,
    this.actionNotes,
    this.profileId,
  });

  /// Same entry attributed to [profile] (transversal bell, ENV-01).
  BellReminderEntry withProfile(String profile) => BellReminderEntry(
    reminder: reminder,
    title: title,
    subtitle: subtitle,
    space: space,
    occurrenceDue: occurrenceDue,
    nodeId: nodeId,
    actionId: actionId,
    actionOrigin: actionOrigin,
    actionNotes: actionNotes,
    profileId: profile,
  );

  /// Profile holding the reminder; null when a single base is listed.
  final String? profileId;

  /// Navigation token for the Actions tab (not an [InventorySpace] value).
  static const spaceActions = 'actions';

  final InventoryReminder reminder;
  final String title;
  final String subtitle;

  /// Navigation space: `goods` | `stock` | `to_buy` | [spaceActions].
  final String space;
  final String? nodeId;
  final String? actionId;

  /// Action origin when [space] is [spaceActions] (flag solid vs outlined).
  final ActionOrigin? actionOrigin;

  /// Optional précisions for the consultation sub-line (Actions only).
  final String? actionNotes;

  /// Latest calculated due ≤ now that still needs attention (unacknowledged).
  final DateTime occurrenceDue;
}

/// Product constants for reminder UX and scheduling (approved V4-04 / V4-RAP-04-C1).
/// Reminder settings validated with an Action fiche (FIC-04).
///
/// Written in the same transaction as the action. A null field keeps
/// the stored value of an existing reminder; a new reminder takes the
/// defaults (7 days, 08:00) for null fields and is created enabled.
class ActionReminderDraft {
  const ActionReminderDraft({
    this.intervalDays,
    this.reminderHour,
    this.reminderMinute,
  });

  final int? intervalDays;
  final int? reminderHour;
  final int? reminderMinute;
}

abstract final class ReminderDefaults {
  static const int initialIntervalDays = 7;
  static const int minIntervalDays = 1;
  static const int maxIntervalDays = 90;
  static const int morningHour = 8;
  static const int morningMinute = 0;

  /// Same-day snooze presets (minutes) — V4-RAP-04-C1.
  static const List<int> snoozePresetMinutes = [5, 10, 15, 30, 60];
  static const int initialSnoozeMinutes = 15;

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
