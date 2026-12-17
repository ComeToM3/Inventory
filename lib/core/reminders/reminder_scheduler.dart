import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../domain/inventory_engine.dart';
import '../domain/inventory_name.dart';
import '../domain/reminder_models.dart';
import '../domain/reminder_policy.dart';

/// Android local reminder planning (V4-04-C2 / V4-RAP-04-C3).
///
/// Business truth remains SQLite via [InventoryEngine] / [ReminderPolicy].
/// OS alarms are armed through a native one-alarm-per-reminder chain
/// (`ReminderAlarmReceiver`) so every admissible interval recurs without a
/// finite horizon and without requiring Flutter to be running.
///
/// V4-RAP-04-C3: when attention is still pending, reconcile may restore the
/// shade entry **silently** (no sensory alert). Sensory alerts are produced
/// only by the native alarm-fire path (new due or snooze resume).
///
/// `flutter_local_notifications` is retained only for transitional cleanup of
/// pre-C2 plugin schedules and optional permission UX parity.
/// Removal condition: once no active install carries pre-V4-04-C2 plugin alarms.
class ReminderScheduler {
  ReminderScheduler({
    FlutterLocalNotificationsPlugin? plugin,
    InventoryEngine? engine,
    MethodChannel? channel,
    MethodChannel? eventsChannel,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _channel = channel ?? const MethodChannel(_channelName),
       _eventsChannel =
           eventsChannel ?? const MethodChannel(_eventsChannelName) {
    _engine = engine;
  }

  static const _channelName = 'io.github.cometom3.inventory/reminders';
  /// V4-RAP-04-C3: HIGH + vibration + default sound (v1/v2 channels retired natively).
  static const channelId = 'inventory_reminders_v3';

  static const _eventsChannelName =
      'io.github.cometom3.inventory/reminder_events';

  final FlutterLocalNotificationsPlugin _plugin;
  final MethodChannel _channel;
  final MethodChannel _eventsChannel;
  InventoryEngine? _engine;
  var _initialized = false;

  /// Opens the Action fiche for [reminderId]; acknowledgement is handled by
  /// the fiche open path (V4-RAP-04-C2 A).
  void Function(String reminderId)? onOpenReminderFromNotification;

  void attachEngine(InventoryEngine engine) {
    _engine = engine;
  }

  Future<void> initialize() async {
    if (_initialized) return;
    // Keep plugin init so cancelAll can clear legacy ScheduledNotification* rows.
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(
      const InitializationSettings(android: android),
      onDidReceiveNotificationResponse: (_) {},
    );
    if (Platform.isAndroid) {
      await _channel.invokeMethod<void>('ensureChannel');
      _eventsChannel.setMethodCallHandler(_onNativeEvent);
    }
    _initialized = true;
  }

  Future<Object?> _onNativeEvent(MethodCall call) async {
    if (call.method == 'interventionApplied') {
      await applyPendingNativeInterventions();
      return null;
    }
    if (call.method != 'openedFromNotification') return null;
    final args = call.arguments;
    String? reminderId;
    if (args is Map) {
      reminderId = args['reminderId'] as String?;
    } else if (args is String) {
      reminderId = args;
    }
    if (reminderId == null || reminderId.isEmpty) return null;
    onOpenReminderFromNotification?.call(reminderId);
    return null;
  }

  /// Drains durable native notification interventions into SQLite (if needed)
  /// then reconciles OS schedules. Safe to call on every boot / live signal.
  Future<void> applyPendingNativeInterventions() async {
    final engine = _engine;
    if (engine == null) return;
    if (!Platform.isAndroid && !kDebugMode) return;
    if (!_initialized) await initialize();
    final raw =
        await _channel.invokeMethod<List<Object?>>('drainPendingInterventions');
    if (raw == null || raw.isEmpty) return;
    final reconcile = <String>{};
    for (final row in raw.whereType<Map>()) {
      final kind = row['kind'] as String?;
      final reminderId = row['reminderId'] as String?;
      if (kind == null || reminderId == null || reminderId.isEmpty) continue;
      final sqliteApplied = row['sqliteApplied'] == true;
      try {
        switch (kind) {
          case 'vu':
            // Skip re-ack when native SQLite bridge already applied, or when
            // the drained occurrence is older than the stored acknowledgement.
            if (!sqliteApplied) {
              final occMs = row['occurrenceEpochMillis'];
              final existing = await engine.getReminder(reminderId);
              final ackAt = existing?.acknowledgedOccurrenceAt;
              final drainedOcc = occMs is num
                  ? DateTime.fromMillisecondsSinceEpoch(occMs.toInt())
                  : null;
              final already =
                  ackAt != null &&
                  drainedOcc != null &&
                  !drainedOcc.isAfter(ackAt);
              if (!already) {
                await engine.acknowledgeReminderAttention(reminderId);
              }
            }
            reconcile.add(reminderId);
          case 'snooze':
            if (!sqliteApplied) {
              final untilMs = row['snoozeUntilEpochMillis'];
              final minutes = row['snoozeMinutes'];
              if (untilMs is num) {
                await engine.applyReminderSnoozeUntil(
                  reminderId,
                  DateTime.fromMillisecondsSinceEpoch(untilMs.toInt()),
                );
              } else if (minutes is num) {
                await engine.snoozeReminder(
                  reminderId,
                  snoozeMinutes: minutes.toInt(),
                );
              }
            }
            reconcile.add(reminderId);
          case 'consult':
            // Navigation / fiche open performs acknowledgement (C2 A).
            break;
        }
      } catch (_) {
        // Keep going; reconcile still refreshes OS projection from SQLite.
        reconcile.add(reminderId);
      }
    }
    for (final id in reconcile) {
      await reconcileReminder(id);
    }
  }

  /// Cold-start pending reminder from the Android launch intent (cleared once).
  Future<String?> consumePendingNotificationReminderId() async {
    if (!Platform.isAndroid) return null;
    if (!_initialized) await initialize();
    final id = await _eventsChannel.invokeMethod<String>('consumePending');
    if (id == null || id.isEmpty) return null;
    return id;
  }

  Future<bool> requestPermissionIfNeeded() async {
    if (!Platform.isAndroid) return false;
    if (!_initialized) await initialize();
    final granted = await _channel.invokeMethod<bool>('requestPermission');
    return granted ?? false;
  }

  /// Snapshot of contextual presentation capabilities (V4-RAP-04-C6).
  Future<Map<String, Object?>> presentationCapabilities() async {
    if (!Platform.isAndroid) return const {};
    if (!_initialized) await initialize();
    final raw =
        await _channel.invokeMethod<Map<Object?, Object?>>(
          'getPresentationCapabilities',
        );
    if (raw == null) return const {};
    return raw.map((key, value) => MapEntry(key.toString(), value));
  }

  Future<bool> openOverlaySettings() async {
    if (!Platform.isAndroid) return false;
    if (!_initialized) await initialize();
    return await _channel.invokeMethod<bool>('openOverlaySettings') ?? false;
  }

  Future<bool> openFullScreenIntentSettings() async {
    if (!Platform.isAndroid) return false;
    if (!_initialized) await initialize();
    return await _channel.invokeMethod<bool>('openFullScreenIntentSettings') ??
        false;
  }

  Future<bool> openNotificationSettings() async {
    if (!Platform.isAndroid) return false;
    if (!_initialized) await initialize();
    return await _channel.invokeMethod<bool>('openNotificationSettings') ??
        false;
  }

  Future<bool> openChannelSettings() async {
    if (!Platform.isAndroid) return false;
    if (!_initialized) await initialize();
    return await _channel.invokeMethod<bool>('openChannelSettings') ?? false;
  }

  Future<bool> openDndSettings() async {
    if (!Platform.isAndroid) return false;
    if (!_initialized) await initialize();
    return await _channel.invokeMethod<bool>('openDndSettings') ?? false;
  }

  Future<bool> openBatterySettings() async {
    if (!Platform.isAndroid) return false;
    if (!_initialized) await initialize();
    return await _channel.invokeMethod<bool>('openBatterySettings') ?? false;
  }

  /// Non-métier presentation trial (same native surfaces as real attention).
  Future<Map<String, Object?>> startPresentationTrial() async {
    if (!Platform.isAndroid) return const {};
    if (!_initialized) await initialize();
    await requestPermissionIfNeeded();
    final raw =
        await _channel.invokeMethod<Map<Object?, Object?>>(
          'startPresentationTrial',
        );
    if (raw == null) return const {};
    return raw.map((key, value) => MapEntry(key.toString(), value));
  }

  /// Deferred non-métier trial via a real alarm (exact when allowed).
  Future<Map<String, Object?>> startDeferredPresentationTrial({
    int delaySeconds = 75,
  }) async {
    if (!Platform.isAndroid) return const {};
    if (!_initialized) await initialize();
    await requestPermissionIfNeeded();
    final raw =
        await _channel.invokeMethod<Map<Object?, Object?>>(
          'startDeferredPresentationTrial',
          {'delaySeconds': delaySeconds},
        );
    if (raw == null) return const {};
    return raw.map((key, value) => MapEntry(key.toString(), value));
  }

  Future<void> cancelPresentationTrial() async {
    if (!Platform.isAndroid) return;
    if (!_initialized) await initialize();
    await _channel.invokeMethod<void>('cancelPresentationTrial');
  }

  Future<bool> openExactAlarmSettings() async {
    if (!Platform.isAndroid) return false;
    if (!_initialized) await initialize();
    return await _channel.invokeMethod<bool>('openExactAlarmSettings') ?? false;
  }

  Future<bool> openUsageAccessSettings() async {
    if (!Platform.isAndroid) return false;
    if (!_initialized) await initialize();
    return await _channel.invokeMethod<bool>('openUsageAccessSettings') ??
        false;
  }

  Future<void> handle(ReminderScheduleRequest request) async {
    if (!_initialized) await initialize();
    if (request.cancelAll) {
      await cancelAll();
      return;
    }
    if (request.reconcileAll) {
      await reconcileAll();
      return;
    }
    for (final id in request.cancelIds) {
      await cancelReminder(id);
    }
    for (final id in request.reconcileIds) {
      await reconcileReminder(id);
    }
  }

  Future<void> cancelReminder(String reminderId) async {
    if (!_initialized) await initialize();
    if (!Platform.isAndroid && !kDebugMode) return;
    // Cancel legacy multi-slot ids from C1 horizon, then native entry.
    final base = ReminderPolicy.notificationIdFor(reminderId);
    for (var k = 0; k < 4; k++) {
      final id = k == 0 ? base : (base + k * 9973) & 0x7fffffff;
      await _plugin.cancel(id == 0 ? 1 : id);
    }
    await _channel.invokeMethod<void>('cancel', {'reminderId': reminderId});
  }

  Future<void> cancelAll() async {
    if (!_initialized) await initialize();
    await _plugin.cancelAll();
    if (Platform.isAndroid || kDebugMode) {
      await _channel.invokeMethod<void>('cancelAll');
    }
  }

  Future<void> reconcileReminder(String reminderId) async {
    final engine = _engine;
    if (engine == null) return;
    if (!_initialized) await initialize();

    final reminder = await engine.getReminder(reminderId);
    await cancelReminder(reminderId);
    if (reminder == null) return;

    final schedulable = await engine.isReminderEffectivelySchedulable(
      reminderId,
    );
    if (!schedulable || !reminder.enabled) return;

    final next = await engine.nextDueForReminder(reminderId);
    if (next == null) return;

    await _scheduleFromPolicy(reminder, next);
  }

  Future<void> reconcileAll() async {
    final engine = _engine;
    if (engine == null) return;
    if (!_initialized) await initialize();
    await cancelAll();
    final reminders = await engine.listReminders();
    for (final reminder in reminders) {
      final schedulable = await engine.isReminderEffectivelySchedulable(
        reminder.id,
      );
      if (!schedulable || !reminder.enabled) continue;
      final next = await engine.nextDueForReminder(reminder.id);
      if (next == null) continue;
      await _scheduleFromPolicy(reminder, next);
    }
  }

  /// Debug: autonomous recurrence using the same native fire→reschedule path.
  ///
  /// [period] shortens the interval for observation; it is not a calendar
  /// morning grid and must not be confused with multi-day business recurrence.
  Future<Map<String, Object>?> startAcceleratedRecurrenceDemo({
    Duration period = const Duration(seconds: 20),
    Duration initialDelay = const Duration(seconds: 15),
  }) async {
    assert(kDebugMode, 'Accelerated recurrence demo is debug-only');
    if (!kDebugMode) return null;
    if (!_initialized) await initialize();
    if (!Platform.isAndroid) return null;
    await requestPermissionIfNeeded();
    final result = await _channel.invokeMethod<Map<Object?, Object?>>(
      'startAcceleratedDemo',
      {
        'periodMillis': period.inMilliseconds,
        'initialDelayMillis': initialDelay.inMilliseconds,
      },
    );
    if (result == null) return null;
    return result.map((key, value) => MapEntry(key.toString(), value as Object));
  }

  Future<void> cancelAcceleratedRecurrenceDemo() async {
    if (!_initialized) await initialize();
    if (!Platform.isAndroid && !kDebugMode) return;
    await _channel.invokeMethod<void>('cancelAcceleratedDemo');
  }

  Future<List<Map<String, Object>>> listNativeSchedules() async {
    if (!_initialized) await initialize();
    if (!Platform.isAndroid) return const [];
    final raw = await _channel.invokeMethod<List<Object?>>('listScheduled');
    if (raw == null) return const [];
    return raw
        .whereType<Map<Object?, Object?>>()
        .map(
          (row) => row.map(
            (key, value) => MapEntry(key.toString(), value as Object),
          ),
        )
        .toList(growable: false);
  }

  /// Silently restores shade entries for current attention (no sensory alert).
  ///
  /// Used on app resume after a manual clear (contrat F) without re-arming
  /// alarms or producing a second heads-up.
  Future<void> restorePendingAttentionSilently() async {
    final engine = _engine;
    if (engine == null) return;
    if (!Platform.isAndroid && !kDebugMode) return;
    if (!_initialized) await initialize();
    final pending = await engine.listBellReminders();
    for (final entry in pending) {
      final next =
          await engine.nextDueForReminder(entry.reminder.id) ??
          entry.occurrenceDue;
      final args = await _nativeEntryArgs(entry.reminder, next);
      await _channel.invokeMethod<void>('presentSilently', args);
    }
  }

  Future<void> _scheduleFromPolicy(
    InventoryReminder reminder,
    DateTime nextDue,
  ) async {
    if (!Platform.isAndroid && !kDebugMode) return;

    final engine = _engine;
    final args = await _nativeEntryArgs(reminder, nextDue);
    final presentSilently =
        engine != null && await engine.reminderNeedsAttention(reminder.id);
    await _channel.invokeMethod<void>('upsert', {
      ...args,
      // Continuity without sensory spam (C3 / contrat F).
      'presentSilently': presentSilently,
    });
  }

  Future<Map<String, Object?>> _nativeEntryArgs(
    InventoryReminder reminder,
    DateTime nextDue,
  ) async {
    final engine = _engine;
    final presentation = engine == null
        ? null
        : await engine.reminderNotificationPresentation(reminder.id);
    final title = presentation == null
        ? 'Inventory'
        : InventoryName.display(presentation.title);
    final body = presentation == null
        ? 'Un rappel demande votre attention.'
        : InventoryName.display(presentation.body);

    final firstDue = ReminderPolicy.firstDueAfterActivation(
      anchorAt: reminder.anchorAt,
      intervalDays: reminder.intervalDays,
      hour: reminder.reminderHour,
      minute: reminder.reminderMinute,
    );
    final notifId = ReminderPolicy.notificationIdFor(reminder.id);
    final payload =
        'reminder_id=${reminder.id};target_kind=${reminder.targetKind.name};'
        'target_id=${reminder.targetId}';

    return {
      'reminderId': reminder.id,
      'notificationId': notifId,
      'title': title,
      'body': body,
      'payload': payload,
      'channelId': channelId,
      'firstDueEpochMillis': firstDue.millisecondsSinceEpoch,
      'intervalDays': reminder.intervalDays,
      'morningHour': reminder.reminderHour,
      'morningMinute': reminder.reminderMinute,
      'snoozeUntilEpochMillis': reminder.snoozeUntil?.millisecondsSinceEpoch,
      'nextFireEpochMillis': nextDue.millisecondsSinceEpoch,
      'tag': reminder.id,
    };
  }
}
