import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../domain/inventory_engine.dart';
import '../domain/inventory_name.dart';
import '../domain/reminder_models.dart';
import '../domain/reminder_policy.dart';
import 'reminder_native_key.dart';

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
///
/// Profiles (ENV-01): one engine per open profile is attached. Every native
/// entry is keyed by [ReminderNativeKey], so cancellation, reconciliation and
/// interventions address one profile and never the other's reminders.
class ReminderScheduler {
  ReminderScheduler({
    FlutterLocalNotificationsPlugin? plugin,
    InventoryEngine? engine,
    MethodChannel? channel,
    MethodChannel? eventsChannel,
    @visibleForTesting bool? android,
  }) : _android = android ?? Platform.isAndroid,
       // A forced platform (tests) has no legacy plugin schedules.
       _plugin =
           plugin ?? (android == null ? FlutterLocalNotificationsPlugin() : null),
       _channel = channel ?? const MethodChannel(_channelName),
       _eventsChannel =
           eventsChannel ?? const MethodChannel(_eventsChannelName) {
    if (engine != null) attachEngine(engine);
  }

  static const _channelName = 'io.github.cometom3.inventory/reminders';
  /// V4-RAP-04-C3: HIGH + vibration + default sound (v1/v2 channels retired natively).
  static const channelId = 'inventory_reminders_v3';

  static const _eventsChannelName =
      'io.github.cometom3.inventory/reminder_events';

  /// Native reminder side present (Android; forced in tests).
  final bool _android;
  final FlutterLocalNotificationsPlugin? _plugin;
  final MethodChannel _channel;
  final MethodChannel _eventsChannel;
  final _engines = <String, InventoryEngine>{};
  var _initialized = false;

  /// Opens the Action fiche for a native key ([ReminderNativeKey]);
  /// acknowledgement is handled by the fiche open path (V4-RAP-04-C2 A).
  void Function(String nativeKey)? onOpenReminderFromNotification;

  /// Profile label shown in notifications, so that a reminder is
  /// identified by its profile outside the application.
  String? Function(String profileId)? profileLabel;

  void attachEngine(InventoryEngine engine, {String? profileId}) {
    _engines[profileId ?? ReminderNativeKey.legacyProfileId] = engine;
  }

  void detachEngine(String profileId) => _engines.remove(profileId);

  /// Engine hook for one profile's schedule requests.
  Future<void> Function(ReminderScheduleRequest) handlerFor(
    String profileId,
  ) =>
      (request) => handle(request, profileId: profileId);

  Future<void> initialize() async {
    if (_initialized) return;
    // Keep plugin init so cancelAll can clear legacy ScheduledNotification* rows.
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin?.initialize(
      const InitializationSettings(android: android),
      onDidReceiveNotificationResponse: (_) {},
    );
    if (_android) {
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
    if (_engines.isEmpty) return;
    if (!_android && !kDebugMode) return;
    if (!_initialized) await initialize();
    final raw =
        await _channel.invokeMethod<List<Object?>>('drainPendingInterventions');
    if (raw == null || raw.isEmpty) return;
    final reconcile = <({String profileId, String reminderId})>{};
    for (final row in raw.whereType<Map>()) {
      final kind = row['kind'] as String?;
      final nativeKey = row['reminderId'] as String?;
      if (kind == null || nativeKey == null || nativeKey.isEmpty) continue;
      final parsed = ReminderNativeKey.parse(nativeKey);
      final profileId = parsed.profileId ?? ReminderNativeKey.legacyProfileId;
      final reminderId = parsed.reminderId;
      final engine = _engines[profileId];
      if (engine == null) continue;
      final target = (profileId: profileId, reminderId: reminderId);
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
            reconcile.add(target);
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
            reconcile.add(target);
          case 'consult':
            // Navigation / fiche open performs acknowledgement (C2 A).
            break;
        }
      } catch (_) {
        // Keep going; reconcile still refreshes OS projection from SQLite.
        reconcile.add(target);
      }
    }
    for (final target in reconcile) {
      await reconcileReminder(target.reminderId, profileId: target.profileId);
    }
  }

  /// Cold-start pending reminder from the Android launch intent (cleared once).
  Future<String?> consumePendingNotificationReminderId() async {
    if (!_android) return null;
    if (!_initialized) await initialize();
    final id = await _eventsChannel.invokeMethod<String>('consumePending');
    if (id == null || id.isEmpty) return null;
    return id;
  }

  Future<bool> requestPermissionIfNeeded() async {
    if (!_android) return false;
    if (!_initialized) await initialize();
    final granted = await _channel.invokeMethod<bool>('requestPermission');
    return granted ?? false;
  }

  /// Snapshot of contextual presentation capabilities (V4-RAP-04-C6).
  Future<Map<String, Object?>> presentationCapabilities() async {
    if (!_android) return const {};
    if (!_initialized) await initialize();
    final raw =
        await _channel.invokeMethod<Map<Object?, Object?>>(
          'getPresentationCapabilities',
        );
    if (raw == null) return const {};
    return raw.map((key, value) => MapEntry(key.toString(), value));
  }

  Future<bool> openOverlaySettings() async {
    if (!_android) return false;
    if (!_initialized) await initialize();
    return await _channel.invokeMethod<bool>('openOverlaySettings') ?? false;
  }

  Future<bool> openFullScreenIntentSettings() async {
    if (!_android) return false;
    if (!_initialized) await initialize();
    return await _channel.invokeMethod<bool>('openFullScreenIntentSettings') ??
        false;
  }

  Future<bool> openNotificationSettings() async {
    if (!_android) return false;
    if (!_initialized) await initialize();
    return await _channel.invokeMethod<bool>('openNotificationSettings') ??
        false;
  }

  Future<bool> openChannelSettings() async {
    if (!_android) return false;
    if (!_initialized) await initialize();
    return await _channel.invokeMethod<bool>('openChannelSettings') ?? false;
  }

  Future<bool> openDndSettings() async {
    if (!_android) return false;
    if (!_initialized) await initialize();
    return await _channel.invokeMethod<bool>('openDndSettings') ?? false;
  }

  Future<bool> openBatterySettings() async {
    if (!_android) return false;
    if (!_initialized) await initialize();
    return await _channel.invokeMethod<bool>('openBatterySettings') ?? false;
  }

  /// Non-métier presentation trial (same native surfaces as real attention).
  Future<Map<String, Object?>> startPresentationTrial() async {
    if (!_android) return const {};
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
    if (!_android) return const {};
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
    if (!_android) return;
    if (!_initialized) await initialize();
    await _channel.invokeMethod<void>('cancelPresentationTrial');
  }

  Future<bool> openExactAlarmSettings() async {
    if (!_android) return false;
    if (!_initialized) await initialize();
    return await _channel.invokeMethod<bool>('openExactAlarmSettings') ?? false;
  }

  Future<bool> openUsageAccessSettings() async {
    if (!_android) return false;
    if (!_initialized) await initialize();
    return await _channel.invokeMethod<bool>('openUsageAccessSettings') ??
        false;
  }

  Future<void> handle(
    ReminderScheduleRequest request, {
    String? profileId,
  }) async {
    final profile = profileId ?? ReminderNativeKey.legacyProfileId;
    if (!_initialized) await initialize();
    if (request.cancelAll) {
      await cancelProfile(profile);
      return;
    }
    if (request.reconcileAll) {
      await reconcileProfile(profile);
      return;
    }
    for (final id in request.cancelIds) {
      await cancelReminder(id, profileId: profile);
    }
    for (final id in request.reconcileIds) {
      await reconcileReminder(id, profileId: profile);
    }
  }

  Future<void> cancelReminder(String reminderId, {String? profileId}) async {
    final profile = profileId ?? ReminderNativeKey.legacyProfileId;
    if (!_initialized) await initialize();
    if (!_android && !kDebugMode) return;
    if (profile == ReminderNativeKey.legacyProfileId) {
      // Legacy multi-slot ids from C1 horizon, and the unscoped entry
      // armed before profiles.
      final base = ReminderPolicy.notificationIdFor(reminderId);
      for (var k = 0; k < 4; k++) {
        final id = k == 0 ? base : (base + k * 9973) & 0x7fffffff;
        await _plugin?.cancel(id == 0 ? 1 : id);
      }
      await _channel.invokeMethod<void>('cancel', {'reminderId': reminderId});
    }
    await _channel.invokeMethod<void>('cancel', {
      'reminderId': ReminderNativeKey.scoped(profile, reminderId),
    });
  }

  /// Removes every native entry of [profileId] — and, for Domestique, the
  /// unscoped entries armed before profiles. The other profile's alarms and
  /// non-business entries (presentation trial) are left untouched.
  Future<void> cancelProfile(String profileId) async {
    if (!_initialized) await initialize();
    final legacy = profileId == ReminderNativeKey.legacyProfileId;
    if (legacy) await _plugin?.cancelAll();
    if (!_android) return;
    for (final entry in await listNativeSchedules()) {
      final key = entry['reminderId'];
      if (key is! String) continue;
      final owner = ReminderNativeKey.parse(key).profileId;
      if (owner == profileId ||
          (legacy && ReminderNativeKey.isLegacyBusinessKey(key))) {
        await _channel.invokeMethod<void>('cancel', {'reminderId': key});
      }
    }
  }

  Future<void> reconcileReminder(
    String reminderId, {
    String? profileId,
  }) async {
    final profile = profileId ?? ReminderNativeKey.legacyProfileId;
    final engine = _engines[profile];
    if (engine == null) return;
    if (!_initialized) await initialize();

    final reminder = await engine.getReminder(reminderId);
    await cancelReminder(reminderId, profileId: profile);
    if (reminder == null) return;

    final schedulable = await engine.isReminderEffectivelySchedulable(
      reminderId,
    );
    if (!schedulable || !reminder.enabled) return;

    final next = await engine.nextDueForReminder(reminderId);
    if (next == null) return;

    await _scheduleFromPolicy(profile, engine, reminder, next);
  }

  /// Rebuilds the OS projection of one profile from its own base.
  Future<void> reconcileProfile(String profileId) async {
    final engine = _engines[profileId];
    if (engine == null) return;
    if (!_initialized) await initialize();
    await cancelProfile(profileId);
    final reminders = await engine.listReminders();
    for (final reminder in reminders) {
      final schedulable = await engine.isReminderEffectivelySchedulable(
        reminder.id,
      );
      if (!schedulable || !reminder.enabled) continue;
      final next = await engine.nextDueForReminder(reminder.id);
      if (next == null) continue;
      await _scheduleFromPolicy(profileId, engine, reminder, next);
    }
  }

  /// Every attached profile, each from its own base.
  Future<void> reconcileAll() async {
    for (final profileId in List.of(_engines.keys)) {
      await reconcileProfile(profileId);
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
    if (!_android) return null;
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
    if (!_android && !kDebugMode) return;
    await _channel.invokeMethod<void>('cancelAcceleratedDemo');
  }

  Future<List<Map<String, Object>>> listNativeSchedules() async {
    if (!_initialized) await initialize();
    if (!_android) return const [];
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
    if (_engines.isEmpty) return;
    if (!_android && !kDebugMode) return;
    if (!_initialized) await initialize();
    for (final MapEntry(key: profileId, value: engine)
        in List.of(_engines.entries)) {
      final pending = await engine.listBellReminders();
      for (final entry in pending) {
        final next =
            await engine.nextDueForReminder(entry.reminder.id) ??
            entry.occurrenceDue;
        final args = await _nativeEntryArgs(
          profileId,
          engine,
          entry.reminder,
          next,
        );
        await _channel.invokeMethod<void>('presentSilently', args);
      }
    }
  }

  Future<void> _scheduleFromPolicy(
    String profileId,
    InventoryEngine engine,
    InventoryReminder reminder,
    DateTime nextDue,
  ) async {
    if (!_android && !kDebugMode) return;

    final args = await _nativeEntryArgs(profileId, engine, reminder, nextDue);
    final presentSilently = await engine.reminderNeedsAttention(reminder.id);
    await _channel.invokeMethod<void>('upsert', {
      ...args,
      // Continuity without sensory spam (C3 / contrat F).
      'presentSilently': presentSilently,
    });
  }

  Future<Map<String, Object?>> _nativeEntryArgs(
    String profileId,
    InventoryEngine engine,
    InventoryReminder reminder,
    DateTime nextDue,
  ) async {
    final presentation = await engine.reminderNotificationPresentation(
      reminder.id,
    );
    final title = presentation == null
        ? 'Inventory'
        : InventoryName.display(presentation.title);
    final rawBody = presentation == null
        ? 'Un rappel demande votre attention.'
        : InventoryName.display(presentation.body);
    final label = profileLabel?.call(profileId);
    final body = label == null ? rawBody : '$label · $rawBody';
    final key = ReminderNativeKey.scoped(profileId, reminder.id);

    final firstDue = ReminderPolicy.firstDueAfterActivation(
      anchorAt: reminder.anchorAt,
      intervalDays: reminder.intervalDays,
      hour: reminder.reminderHour,
      minute: reminder.reminderMinute,
    );
    final notifId = ReminderPolicy.notificationIdFor(key);
    final payload =
        'profile=$profileId;reminder_id=${reminder.id};'
        'target_kind=${reminder.targetKind.name};'
        'target_id=${reminder.targetId}';

    return {
      'reminderId': key,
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
      'tag': key,
    };
  }
}
