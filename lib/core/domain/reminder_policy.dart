import 'reminder_models.dart';

/// Pure recurrence / schedulability rules for reminders (V4-02 §4.5–4.7).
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
    // Calendar-day interval (not 24h×N), then next morning convention.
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
    final snooze = snoozeUntil == null ? null : _asLocal(snoozeUntil);

    // Advance past any morning slots strictly before [threshold].
    while (cursor.isBefore(threshold)) {
      cursor = _addCalendarDays(cursor, intervalDays, hour: hour, minute: minute);
    }
    if (snooze != null && cursor.isBefore(snooze)) {
      // Snooze skips grid slots that fall before the snooze morning.
      while (cursor.isBefore(snooze)) {
        cursor = _addCalendarDays(cursor, intervalDays, hour: hour, minute: minute);
      }
      // If snooze itself is a morning and ≥ threshold, deliver at snooze when
      // it lands on/after the next available slot; otherwise keep next grid.
      if (!snooze.isBefore(threshold) && !snooze.isAfter(cursor)) {
        return snooze;
      }
    }
    return cursor;
  }

  /// Effective next notification instant for a configured reminder.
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
      snoozeUntil: snoozeUntil,
      hour: hour,
      minute: minute,
    );
  }

  /// Snooze deadline: first morning strictly after now + duration.
  static DateTime snoozeUntilFromDuration({
    required DateTime now,
    required int snoozeDays,
    int hour = ReminderDefaults.morningHour,
    int minute = ReminderDefaults.morningMinute,
  }) {
    _requirePositiveInterval(snoozeDays);
    final local = _asLocal(now);
    final after = DateTime(
      local.year,
      local.month,
      local.day + snoozeDays,
      local.hour,
      local.minute,
      local.second,
      local.millisecond,
      local.microsecond,
    );
    return nextMorningAfter(after, hour: hour, minute: minute);
  }

  /// Stock product is schedulable when enabled, active, and level > 0.
  static bool isEffectivelySchedulable({
    required bool enabled,
    required bool targetActive,
    bool stockLevelPositive = true,
  }) =>
      enabled && targetActive && stockLevelPositive;

  /// Whether the reminder belongs in the bell (V4-05).
  ///
  /// Distinct from [nextDue]: after the first due morning is reached, the
  /// reminder stays relevant until snooze, disable, interval reset, suspension
  /// or deletion — even while OS planning already points at a *future* slot.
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

  /// Stable 31-bit positive notification id derived from reminder UUID.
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

  /// Calendar-day step at the morning wall-clock (DST-safe; not 24h×N).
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
