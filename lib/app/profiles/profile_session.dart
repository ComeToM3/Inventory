import 'package:flutter/foundation.dart';

import '../../core/database/inventory_database.dart';
import '../../core/domain/inventory_engine.dart';
import '../../core/domain/inventory_models.dart';
import '../../core/profiles/inventory_profile.dart';
import '../../core/reminders/reminder_scheduler.dart';
import '../appearance/appearance_preferences.dart';
import '../environment/environment_preferences.dart';

/// One open profile: its own base, engine and preferences (ENV-01).
///
/// Sessions of every created profile stay open so that their reminders can
/// be listed and acted upon from the transversal bell (RAP-05); only the
/// active one is shown.
class ProfileSession {
  ProfileSession._({
    required this.profile,
    required this.database,
    required this.engine,
    required this.appearance,
    required this.environment,
  });

  final InventoryProfile profile;
  final InventoryDatabase database;
  final InventoryEngine engine;
  final AppearancePreferences appearance;
  final EnvironmentPreferences environment;

  String get id => profile.storageValue;

  /// Opens [profile]'s base — creating its file when absent: callers check
  /// presence first unless the profile is being created on purpose.
  static Future<ProfileSession> open(
    InventoryProfile profile, {
    required ReminderScheduler scheduler,
    InventoryDatabase? database,
  }) async {
    final db = database ?? InventoryDatabase.forProfile(profile);
    final appearance = AppearancePreferences(db, active: false);
    final environment = EnvironmentPreferences(db);
    try {
      final engine = InventoryEngine(
        db,
        onReminderSchedule: scheduler.handlerFor(profile.storageValue),
      );
      await appearance.load();
      await environment.load();
      final session = ProfileSession._(
        profile: profile,
        database: db,
        engine: engine,
        appearance: appearance,
        environment: environment,
      );
      await session.reviseEnvironmentStructure();
      await session.repriseAcquisitions();
      return session;
    } catch (_) {
      appearance.dispose();
      environment.dispose();
      await _closeQuietly(db);
      rethrow;
    }
  }

  /// A blank, unoriented base receives its profile's base structures once
  /// (ENV-02). A base already started keeps its orientation as it is.
  Future<bool> constituteIfBlank() async {
    if (environment.answered) return false;
    if (await engine.hasUserContent()) return false;
    final contexts = {profile.usageContext};
    for (final space in InventorySpace.environmentSpaces) {
      await engine.ensurePermanentRoot(space: space);
    }
    await environment.setContexts(contexts);
    await engine.constituteEnvironment(contexts);
    return true;
  }

  /// Base structures of an earlier version are placed in their orientation
  /// branches once (ENV-02); a failure leaves them as they are.
  Future<void> reviseEnvironmentStructure() async {
    try {
      await engine.reviseEnvironmentStructure(environment.contexts);
    } on Exception {
      debugPrint('Structures de base laissées en place.');
    }
  }

  /// Acquisitions not yet reprised from À acheter and the legacy purchase
  /// fields (V5-REF-07 §7.2). A failure changes nothing and is retried at
  /// the next opening.
  Future<void> repriseAcquisitions() async {
    try {
      await engine.runAcquisitionReprise();
    } on Exception {
      debugPrint('Reprise des acquisitions différée.');
    }
  }

  Future<void> close() async {
    appearance.dispose();
    environment.dispose();
    await _closeQuietly(database);
  }

  static Future<void> _closeQuietly(InventoryDatabase db) async {
    try {
      await db.close();
    } on Exception {
      debugPrint('Impossible de fermer la base locale.');
    }
  }
}
