import 'inventory_exception.dart';
import 'reminder_models.dart';

/// Pure recurrence / schedulability / attention rules for reminders.
///
/// No I/O. Times are wall-clock local [DateTime] values (isUtc == false).
abstract final class ReminderPolicy {
  /// First morning strictly after [instant] at the product morning hour.
  static DateTime nextMorningAfter(
    DateTime instant, {
    int hour = ReminderDefaults.morningHour,
    int minute = ReminderDefaults.morningMinute,
  }) {
    final local = _asLocal(instant);
    final sameDayMorning = DateTime(
      local.year,
      local.month,
      local.day,
      hour,
      minute,
    );
    if (local.isBefore(sameDayMorning)) {
      return sameDayMorning;
    }
    final tomorrow = local.add(const Duration(days: 1));
    return DateTime(
      tomorrow.year,
      tomorrow.month,
      tomorrow.day,
      hour,
      minute,
    );
  }

  /// First due after a full [intervalDays] from [anchorAt], aligned to morning.
  static DateTime firstDueAfterActivation({
    required DateTime anchorAt,
    required int intervalDays,
    int hour = ReminderDefaults.morningHour,
    int minute = ReminderDefaults.morningMinute,
  }) {
    _requirePositiveInterval(intervalDays);
    final local = _asLocal(anchorAt);
    final afterInterval = DateTime(
      local.year,
      local.month,
      local.day + intervalDays,
      local.hour,
      local.minute,
      local.second,
      local.millisecond,
      local.microsecond,
    );
    return nextMorningAfter(afterInterval, hour: hour, minute: minute);
  }

  /// Next grid slot ≥ [from] on the morning grid anchored by [firstDue].
  ///
  /// Skips past slots without producing a burst. Does not mutate frequency.
  /// Snooze no longer skips grid slots (V4-RAP-04-C1): presentation deferral
  /// is handled in [nextDue].
  static DateTime nextDueOnGrid({
    required DateTime firstDue,
    required int intervalDays,
    required DateTime from,
    DateTime? snoozeUntil,
    int hour = ReminderDefaults.morningHour,
    int minute = ReminderDefaults.morningMinute,
  }) {
    _requirePositiveInterval(intervalDays);
    var cursor = _asLocal(firstDue);
    final threshold = _asLocal(from);
    while (cursor.isBefore(threshold)) {
      cursor = _addCalendarDays(cursor, intervalDays, hour: hour, minute: minute);
    }
    // [snoozeUntil] ignored for grid arithmetic (kept in signature for call sites).
    return cursor;
  }

  /// Effective next OS fire: active snooze resume, else next grid morning.
  static DateTime? nextDue({
    required DateTime anchorAt,
    required int intervalDays,
    required bool enabled,
    required bool effectivelySchedulable,
    DateTime? snoozeUntil,
    required DateTime now,
    int hour = ReminderDefaults.morningHour,
    int minute = ReminderDefaults.morningMinute,
  }) {
    if (!effectivelySchedulable || !enabled) return null;
    final localNow = _asLocal(now);
    if (snoozeUntil != null) {
      final snooze = _asLocal(snoozeUntil);
      if (snooze.isAfter(localNow)) return snooze;
    }
    final first = firstDueAfterActivation(
      anchorAt: anchorAt,
      intervalDays: intervalDays,
      hour: hour,
      minute: minute,
    );
    return nextDueOnGrid(
      firstDue: first,
      intervalDays: intervalDays,
      from: now,
      hour: hour,
      minute: minute,
    );
  }

  /// Same-day snooze deadline: [now] + [snoozeMinutes], refused if next day.
  static DateTime snoozeUntilFromMinutes({
    required DateTime now,
    required int snoozeMinutes,
  }) {
    if (snoozeMinutes < 1) {
      throw const InventoryException(InventoryErrorCode.invalidReminderSnooze);
    }
    if (!isSnoozeMinutesAllowed(now: now, snoozeMinutes: snoozeMinutes)) {
      throw const InventoryException(InventoryErrorCode.invalidReminderSnooze);
    }
    final local = _asLocal(now);
    return local.add(Duration(minutes: snoozeMinutes));
  }

  /// Whether [snoozeMinutes] from [now] stays on the same civil day.
  static bool isSnoozeMinutesAllowed({
    required DateTime now,
    required int snoozeMinutes,
  }) {
    if (snoozeMinutes < 1) return false;
    final local = _asLocal(now);
    final until = local.add(Duration(minutes: snoozeMinutes));
    return until.year == local.year &&
        until.month == local.month &&
        until.day == local.day;
  }

  /// Stock product is schedulable when enabled, active, and level > 0.
  static bool isEffectivelySchedulable({
    required bool enabled,
    required bool targetActive,
    bool stockLevelPositive = true,
  }) =>
      enabled && targetActive && stockLevelPositive;

  /// Whether the reminder has reached its first due (Actions sticky wording).
  ///
  /// Distinct from drawer attention ([needsAttention]). After the first due
  /// morning is reached, stays true until snooze, disable, interval reset,
  /// suspension or deletion — even while OS planning points at a future slot.
  static bool isBellRelevant({
    required DateTime anchorAt,
    required int intervalDays,
    required bool enabled,
    required bool effectivelySchedulable,
    DateTime? snoozeUntil,
    required DateTime now,
    int hour = ReminderDefaults.morningHour,
    int minute = ReminderDefaults.morningMinute,
  }) {
    if (!enabled || !effectivelySchedulable) return false;
    final localNow = _asLocal(now);
    if (snoozeUntil != null && localNow.isBefore(_asLocal(snoozeUntil))) {
      return false;
    }
    final first = firstDueAfterActivation(
      anchorAt: anchorAt,
      intervalDays: intervalDays,
      hour: hour,
      minute: minute,
    );
    return !first.isAfter(localNow);
  }

  /// Most recent calculated due slot ≤ [now] on the recurrence grid.
  ///
  /// Null if the first due is still in the future, or if disabled /
  /// unschedulable / currently snoozed.
  static DateTime? latestDueOccurrenceAt({
    required DateTime anchorAt,
    required int intervalDays,
    required bool enabled,
    required bool effectivelySchedulable,
    DateTime? snoozeUntil,
    required DateTime now,
    int hour = ReminderDefaults.morningHour,
    int minute = ReminderDefaults.morningMinute,
  }) {
    if (!enabled || !effectivelySchedulable) return null;
    final localNow = _asLocal(now);
    if (snoozeUntil != null && localNow.isBefore(_asLocal(snoozeUntil))) {
      return null;
    }
    final first = firstDueAfterActivation(
      anchorAt: anchorAt,
      intervalDays: intervalDays,
      hour: hour,
      minute: minute,
    );
    if (first.isAfter(localNow)) return null;
    var cursor = first;
    while (true) {
      final next = _addCalendarDays(
        cursor,
        intervalDays,
        hour: hour,
        minute: minute,
      );
      if (next.isAfter(localNow)) return cursor;
      cursor = next;
    }
  }

  /// Current attention: due occurrence not yet acknowledged (V4-RAP-04-C2).
  static bool needsAttention({
    required DateTime anchorAt,
    required int intervalDays,
    required bool enabled,
    required bool effectivelySchedulable,
    DateTime? snoozeUntil,
    DateTime? acknowledgedOccurrenceAt,
    required DateTime now,
    int hour = ReminderDefaults.morningHour,
    int minute = ReminderDefaults.morningMinute,
  }) {
    final occurrence = latestDueOccurrenceAt(
      anchorAt: anchorAt,
      intervalDays: intervalDays,
      enabled: enabled,
      effectivelySchedulable: effectivelySchedulable,
      snoozeUntil: snoozeUntil,
      now: now,
      hour: hour,
      minute: minute,
    );
    if (occurrence == null) return false;
    if (acknowledgedOccurrenceAt == null) return true;
    return occurrence.isAfter(_asLocal(acknowledgedOccurrenceAt));
  }

  /// Calendar-day age of an occurrence relative to [now]'s local date.
  ///
  /// 0 = today, 1 = yesterday, …. Null if [occurrenceDue] is on a future day.
  /// Age is informational only — not a membership filter (V4-RAP-04-C1 G).
  static int? drawerOccurrenceAgeDays({
    required DateTime occurrenceDue,
    required DateTime now,
  }) {
    final dueDay = _dateOnly(_asLocal(occurrenceDue));
    final today = _dateOnly(_asLocal(now));
    final age = today.difference(dueDay).inDays;
    if (age < 0) return null;
    return age;
  }

  /// Legacy J0–J2 helper retained for display utilities / older tests.
  ///
  /// **Not** a bell membership filter after V4-RAP-04-C2.
  static bool isDrawerOccurrenceVisible({
    required DateTime occurrenceDue,
    required DateTime now,
  }) {
    final age = drawerOccurrenceAgeDays(
      occurrenceDue: occurrenceDue,
      now: now,
    );
    return age != null && age >= 0 && age <= 2;
  }

  static DateTime _dateOnly(DateTime local) =>
      DateTime(local.year, local.month, local.day);

  /// Stable 31-bit positive notification id derived from reminder UUID.
  /// Drawer order: today's occurrences first, then most recent first.
  static int compareDrawerOccurrences(
    DateTime a,
    DateTime b, {
    required DateTime now,
  }) {
    final aToday = drawerOccurrenceAgeDays(occurrenceDue: a, now: now) == 0;
    final bToday = drawerOccurrenceAgeDays(occurrenceDue: b, now: now) == 0;
    if (aToday != bToday) return aToday ? -1 : 1;
    return b.compareTo(a);
  }

  static int notificationIdFor(String reminderId) {
    var hash = 0x811c9dc5;
    for (final unit in reminderId.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    if (hash == 0) return 1;
    return hash;
  }

  static DateTime _asLocal(DateTime value) =>
      value.isUtc ? value.toLocal() : value;

  static DateTime _addCalendarDays(
    DateTime morning,
    int days, {
    required int hour,
    required int minute,
  }) {
    return DateTime(
      morning.year,
      morning.month,
      morning.day + days,
      hour,
      minute,
    );
  }

  static void _requirePositiveInterval(int days) {
    if (days < 1) {
      throw StateError('intervalDays must be >= 1');
    }
  }
}
