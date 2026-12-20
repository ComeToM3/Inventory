import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/backup/backup_contract.dart';
import '../../core/backup/restoration_recovery.dart';
import '../../core/database/inventory_database.dart';
import '../../core/domain/inventory_engine.dart';
import '../../core/domain/reminder_models.dart';
import '../../core/domain/reminder_policy.dart';
import '../../core/media/goods_document_store.dart';
import '../../core/media/goods_photo_store.dart';
import '../../core/profiles/inventory_profile.dart';
import '../../core/profiles/profile_registry.dart';
import '../../core/reminders/reminder_native_key.dart';
import '../../core/reminders/reminder_scheduler.dart';
import '../app_strings.dart';
import '../reminders/bell_reminder_source.dart';
import 'profile_session.dart';

enum ProfilePhase {
  starting,

  /// No inventory on the device: the user picks the first profile.
  choosing,

  /// The registry cannot be trusted: the user picks among present bases.
  unreadableRegistry,

  /// The active profile could not be opened; nothing was recreated.
  failed,
  ready,
}

enum ProfileActivation {
  activated,
  alreadyActive,

  /// Refused: a form is open in the active profile (D9).
  workInProgress,
  busy,

  /// Recorded as created but its base is gone: never recreated silently.
  missing,
  failed,
}

/// Registry, sessions and the single active profile (ENV-01).
///
/// Both profiles share the application and its mechanisms; each has its own
/// base, media root, preferences and backups. Switching keeps every session
/// open and only changes which one is shown. A failed activation leaves the
/// previous profile active and unchanged.
class ProfileController extends ChangeNotifier {
  ProfileController({
    required this.scheduler,
    ProfileRegistry? registry,
    this.fixedDatabase,
    @visibleForTesting this.openDatabase,
  }) : _registry = registry ?? ProfileRegistry() {
    scheduler.profileLabel = _notificationLabel;
  }

  final ReminderScheduler scheduler;
  final ProfileRegistry _registry;

  /// Test and smoke harness: a single Domestique session on a given base.
  final InventoryDatabase? fixedDatabase;

  /// Opens a profile base (tests); [InventoryDatabase.forProfile] otherwise.
  final InventoryDatabase Function(InventoryProfile profile)? openDatabase;

  final _sessions = <InventoryProfile, ProfileSession>{};
  var _created = <InventoryProfile>{};
  InventoryProfile? _active;
  var _phase = ProfilePhase.starting;
  var _available = <InventoryProfile>{};
  InventoryProfile? _missing;
  String? _openFailure;
  var _busy = false;
  String? _pendingReminderId;
  String? _pendingMessage;
  InventoryProfile? _pendingFor;
  RestorationRecoveryState? _recovery;
  bool Function()? _workProbe;
  late final BellReminderSource bellSource = _ProfileBellSource(this);

  ProfilePhase get phase => _phase;
  bool get busy => _busy;
  InventoryProfile? get active => _active;
  ProfileSession? get activeSession =>
      _active == null ? null : _sessions[_active];

  /// Open session of [profile], if that profile has already been opened.
  ProfileSession? sessionFor(InventoryProfile profile) => _sessions[profile];

  /// Profiles recorded as created on this device.
  Set<InventoryProfile> get createdProfiles => Set.unmodifiable(_created);

  /// Engines of every open profile (reminder surface of the bell).
  Iterable<InventoryEngine> get engines =>
      _sessions.values.map((session) => session.engine);

  /// Profiles that have a base on the device (recovery choices).
  Set<InventoryProfile> get available => _available;

  /// Profile whose base is missing in [ProfilePhase.failed], if any.
  InventoryProfile? get missing => _missing;

  /// Cause shown when opening failed before the inventory could be used.
  String? get openFailure => _openFailure;

  bool isCreated(InventoryProfile profile) =>
      _created.contains(profile) || _sessions.containsKey(profile);

  RestorationRecoveryState? get recovery => _recovery;
  bool get recoveryBlocking =>
      _recovery?.messageKind == RestorationRecoveryMessage.unreliable;

  /// The active session's screen reports whether a form is open (D9).
  void registerWorkProbe(bool Function() probe) => _workProbe = probe;

  void unregisterWorkProbe(bool Function() probe) {
    if (identical(_workProbe, probe)) _workProbe = null;
  }

  /// Reminder to open once [profile]'s session is shown.
  String? takePendingReminderId(InventoryProfile profile) {
    if (_pendingFor != profile) return null;
    final id = _pendingReminderId;
    _pendingReminderId = null;
    return id;
  }

  String? takePendingMessage(InventoryProfile profile) {
    if (_pendingFor != profile) return null;
    final message = _pendingMessage;
    _pendingMessage = null;
    return message;
  }

  void _setPending(
    InventoryProfile profile, {
    String? reminderId,
    String? message,
  }) {
    _pendingFor = profile;
    _pendingReminderId = reminderId;
    _pendingMessage = message;
  }

  /// No base left on the device: the user may explicitly start one.
  void startOver() {
    if (_busy || _available.isNotEmpty) return;
    _missing = null;
    _phase = ProfilePhase.choosing;
    notifyListeners();
  }

  String? _notificationLabel(String profileId) {
    if (_sessions.length < 2) return null;
    final profile = InventoryProfile.tryParse(profileId);
    return profile == null ? null : AppStrings.profileLabel(profile);
  }

  /// Label shown with reminders when both profiles exist.
  String? labelForReminders(String? profileId) =>
      profileId == null ? null : _notificationLabel(profileId);

  Future<void> start() async {
    if (_busy) return;
    _busy = true;
    _phase = ProfilePhase.starting;
    _missing = null;
    _openFailure = null;
    notifyListeners();
    try {
      final fixed = fixedDatabase;
      if (fixed != null) {
        await _openSession(InventoryProfile.domestic, database: fixed);
        _created = {InventoryProfile.domestic};
        await _enter(InventoryProfile.domestic);
        return;
      }
      final state = await _registry.read();
      final existing = await _registry.existingBases();
      _available = existing;
      switch (state.status) {
        case ProfileRegistryStatus.absent:
          if (existing.isEmpty) {
            _phase = ProfilePhase.choosing;
            return;
          }
          // An install that predates profiles: its base is Domestique,
          // adopted as it is (no migration, no redistribution).
          final active = existing.contains(InventoryProfile.domestic)
              ? InventoryProfile.domestic
              : existing.first;
          await _openExisting(existing, active);
        case ProfileRegistryStatus.unreadable:
          _phase = existing.isEmpty
              ? ProfilePhase.choosing
              : ProfilePhase.unreadableRegistry;
          return;
        case ProfileRegistryStatus.valid:
          _created = {...state.created, ...existing};
          final active = state.active!;
          if (!existing.contains(active)) {
            _missing = active;
            _phase = ProfilePhase.failed;
            return;
          }
          await _openExisting(existing, active);
      }
    } on Exception catch (error) {
      debugPrint('Profils : ouverture impossible ($error).');
      _openFailure = migrationOpenFailure(error);
      await _closeAll();
      _phase = ProfilePhase.failed;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// First use: creates [profile] with its base structures (ENV-02).
  Future<void> choose(InventoryProfile profile) async {
    if (_busy || _phase == ProfilePhase.ready) return;
    _busy = true;
    notifyListeners();
    try {
      await _openSession(profile);
      _created = {..._created, profile};
      await _writeRegistry(profile);
      await _enter(profile);
    } on Exception catch (error) {
      debugPrint('Profils : ouverture impossible ($error).');
      _openFailure = migrationOpenFailure(error);
      await _closeAll();
      _phase = ProfilePhase.failed;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// After an unreadable registry or a missing active base: opens a base
  /// that is present, and records the profiles actually found.
  Future<void> openAvailable(InventoryProfile profile) async {
    if (_busy || !_available.contains(profile)) return;
    _busy = true;
    _missing = null;
    notifyListeners();
    try {
      await _openExisting(_available, profile);
    } on Exception catch (error) {
      debugPrint('Profils : ouverture impossible ($error).');
      _openFailure = migrationOpenFailure(error);
      await _closeAll();
      _phase = ProfilePhase.failed;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> _openExisting(
    Set<InventoryProfile> existing,
    InventoryProfile active,
  ) async {
    _created = {..._created, ...existing};
    await _openSession(active);
    for (final profile in existing) {
      if (profile == active) continue;
      try {
        await _openSession(profile);
      } on Exception {
        // The other profile stays closed; it is retried on activation.
        debugPrint('Profil ${profile.storageValue} non ouvert.');
      }
    }
    await _writeRegistry(active);
    await _enter(active);
  }

  /// Switches to [target], creating it on its first activation (D4).
  Future<ProfileActivation> activate(
    InventoryProfile target, {
    String? openReminderId,
  }) async {
    if (_busy) return ProfileActivation.busy;
    if (target == _active) return ProfileActivation.alreadyActive;
    if (_workProbe?.call() ?? false) return ProfileActivation.workInProgress;
    final previous = _active;
    _busy = true;
    notifyListeners();
    var opened = false;
    try {
      if (!_sessions.containsKey(target)) {
        final exists = await (await ProfileStorage.databaseFile(
          target,
        )).exists();
        if (!exists && _created.contains(target)) {
          return ProfileActivation.missing;
        }
        await _openSession(target);
        opened = true;
      }
      _created = {..._created, target};
      await _writeRegistry(target);
      _setPending(
        target,
        reminderId: openReminderId,
        message: AppStrings.profileActivated(target),
      );
      await _enter(target);
      // Notifications name their profile once both exist.
      if (opened) unawaited(scheduler.reconcileAll());
      return ProfileActivation.activated;
    } on Exception {
      _setPending(target);
      if (opened) {
        final session = _sessions.remove(target);
        scheduler.detachEngine(target.storageValue);
        await session?.close();
      }
      if (previous != null && _sessions.containsKey(previous)) {
        await _enter(previous);
      }
      return ProfileActivation.failed;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Consulter on a reminder of another profile activates it (D6).
  Future<ProfileActivation> openReminderInProfile(
    String profileId,
    String reminderId,
  ) async {
    final target = InventoryProfile.tryParse(profileId);
    if (target == null || !_sessions.containsKey(target)) {
      return ProfileActivation.missing;
    }
    return activate(target, openReminderId: reminderId);
  }

  /// Launch from a notification: its profile is activated first, then the
  /// reminder is opened by the session's screen.
  Future<void> routeLaunchReminder(String nativeKey) async {
    final parsed = ReminderNativeKey.parse(nativeKey);
    final target = parsed.profileId == null
        ? _active
        : InventoryProfile.tryParse(parsed.profileId!);
    if (target == null) return;
    if (target != _active) {
      await openReminderInProfile(target.storageValue, parsed.reminderId);
    }
    if (target == _active) _setPending(target, reminderId: parsed.reminderId);
  }

  Future<void> acknowledgeRecovery() async {
    final recovery = _recovery;
    final session = activeSession;
    if (recovery == null || session == null || recoveryBlocking) return;
    await RestorationRecovery(session.database).acknowledge(recovery);
    _recovery = null;
    notifyListeners();
  }

  /// Retry after an unreliable restoration state.
  Future<void> reinspectRecovery() async {
    final active = _active;
    if (active == null || _busy) return;
    _busy = true;
    notifyListeners();
    try {
      await _enter(active);
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Profiles without a base whose native schedules can only be stale. A
  /// base that exists but failed to open keeps its alarms.
  Iterable<InventoryProfile> get closedProfiles => InventoryProfile.values
      .where((p) => !_sessions.containsKey(p) && !_created.contains(p));

  Future<void> _openSession(
    InventoryProfile profile, {
    InventoryDatabase? database,
  }) async {
    if (_sessions.containsKey(profile)) return;
    final session = await ProfileSession.open(
      profile,
      scheduler: scheduler,
      database: database ?? openDatabase?.call(profile),
    );
    _sessions[profile] = session;
    scheduler.attachEngine(session.engine, profileId: session.id);
  }

  Future<void> _writeRegistry(InventoryProfile active) async {
    if (fixedDatabase != null) return;
    try {
      await _registry.write(active: active, created: _created);
    } on Exception {
      // Recoverable: the next start finds the same bases again.
      debugPrint('Registre des profils non écrit.');
    }
  }

  Future<void> _enter(InventoryProfile profile) async {
    final session = _sessions[profile]!;
    ProfileStorage.activate(profile);
    for (final other in _sessions.values) {
      if (other != session) other.appearance.makeInactive();
    }
    await session.appearance.makeActive();
    RestorationRecoveryState? recovery;
    try {
      recovery = await RestorationRecovery(session.database).inspect();
    } on Exception {
      recovery = const RestorationRecoveryState(
        status: RestorationJournalStatus.pending,
        operationId: 'unknown',
        messageKind: RestorationRecoveryMessage.unreliable,
      );
    }
    if (recovery == null) {
      try {
        await session.constituteIfBlank();
      } on Exception {
        debugPrint('Structures de base non constituées.');
      }
    }
    _recovery = recovery;
    _active = profile;
    _phase = ProfilePhase.ready;
    unawaited(GoodsPhotoStore().discardOrphanTemps());
    unawaited(GoodsDocumentStore().discardOrphanTemps());
  }

  Future<void> _closeAll() async {
    for (final session in _sessions.values) {
      scheduler.detachEngine(session.id);
      await session.close();
    }
    _sessions.clear();
    _active = null;
  }

  @override
  void dispose() {
    if (scheduler.profileLabel == _notificationLabel) {
      scheduler.profileLabel = null;
    }
    unawaited(_closeAll());
    super.dispose();
  }

  /// Closes every open session and waits until the bases are released.
  /// [dispose] cannot wait; tests that delete the files afterwards use this.
  Future<void> close() => _closeAll();
}

/// Maps a schema 26 refusal to the sentence shown at opening.
String? migrationOpenFailure(Object error) {
  final migration = switch (error) {
    SchemaMigrationException() => error,
    _ => null,
  };
  return switch (migration?.userMessage) {
    SchemaMigrationMessages.integrity => AppStrings.migrationBlockedIntegrity,
    SchemaMigrationMessages.restore => AppStrings.migrationBlockedRestore,
    SchemaMigrationMessages.space => AppStrings.migrationBlockedSpace,
    SchemaMigrationMessages.write => AppStrings.migrationBlockedWrite,
    SchemaMigrationMessages.copy => AppStrings.migrationBlockedCopy,
    _ => null,
  };
}

class _ProfileBellSource implements BellReminderSource {
  _ProfileBellSource(this._controller);

  final ProfileController _controller;

  Iterable<ProfileSession> get _sessions => [
    for (final profile in InventoryProfile.values)
      ?_controller._sessions[profile],
  ];

  @override
  Future<List<BellReminderEntry>> list() async {
    final out = <BellReminderEntry>[];
    for (final session in _sessions) {
      try {
        final entries = await session.engine.listBellReminders();
        out.addAll(entries.map((entry) => entry.withProfile(session.id)));
      } on Exception {
        debugPrint('Rappels du profil ${session.id} non lus.');
      }
    }
    final now = DateTime.now();
    out.sort(
      (a, b) => ReminderPolicy.compareDrawerOccurrences(
        a.occurrenceDue,
        b.occurrenceDue,
        now: now,
      ),
    );
    return List.unmodifiable(out);
  }

  @override
  Future<DateTime?> nextRelevanceAt() async {
    DateTime? next;
    for (final session in _sessions) {
      final at = await session.engine.nextBellRelevanceTransitionAt();
      if (at != null && (next == null || at.isBefore(next))) next = at;
    }
    return next;
  }

  @override
  InventoryEngine engineFor(BellReminderEntry entry) {
    final profile = entry.profileId == null
        ? null
        : InventoryProfile.tryParse(entry.profileId!);
    return (_controller._sessions[profile] ?? _controller.activeSession!)
        .engine;
  }

  @override
  String? profileLabelFor(BellReminderEntry entry) =>
      _controller.labelForReminders(entry.profileId);
}
